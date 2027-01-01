extends RefCounted
# All prop sockets and the limb solver use metres in pelvis space, local +Z forward.
const K=preload("res://kit17.gd")
const SEAT=Transform3D(Basis(Vector3.UP,PI),Vector3(-.303,.993,-.946))
var body
var head
var face_material
var coat
var bag
var map
var camera
var panels=[]
var remote
var press=0.
var glint
var limbs=[]
var cords=[]
var seat=0.
var foot=Vector3.ZERO
var yaw=-PI*.5
var stride=0.
var gait=0.
var running=0.
var clock=0.
var action=""
var next="map"
var age=0.
var delay=1.4
var waiting=true
var trail=[]
var flash
var boarding=false
var detour=[]
var approach_time=0.
# Walk & mount animation dynamics (zero mesh changes).
var _bike=null
var _pelvis_y=.88
var _turn_rate=0.
var _speed_smooth=0.
var _accel_lean=0.
var _mount_pad=Vector3(-1.19,0.,-1.36)
var _mount_yaw=0.
var _mount_side=-1.
var _mounting_in=false
var _seat_settle=1.
var _land_settle=1.
var _prev_seat=0.
# Episode 3 story choreography hooks (0 / false outside EP03 setpieces -> zero QA impact).
var panic_reach=0.
var cough=0.
var camera_gifted=false
var farewell_walk=false
var farewell_target=Vector3.ZERO

func build(world):
 body=K.node(world,Vector3.ZERO,"Kanazawa")
 body.visible=false
 K.mount(body,"k41_coat")
 coat=K.mount(body,"k41_tail")
 head=K.mount(body,"k41_head",Vector3(0,.806,.033))
 face_material=head.mesh.surface_get_material(0)
 K.mount(head,"k41_eyes")
 bag=K.mount(body,"k41_bag")
 camera=K.mount(body,"k41_camera")
 remote=K.mount(body,"k41_switch")
 map=K.node(body)
 for suffix in ["","1","2","3"]:panels.append(K.mount(map,"k41_map"+suffix))
 glint=MeshInstance3D.new()
 glint.mesh=SphereMesh.new()
 glint.mesh.radius=.021
 glint.mesh.height=.042
 glint.mesh.material=StandardMaterial3D.new()
 glint.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glint.mesh.material.albedo_color=Color(2.,2.,2.)
 camera.add_child(glint)
 glint.position=Vector3(.037,.037,.034)
 flash=OmniLight3D.new()
 flash.light_color=Color(.92,.96,1)
 flash.omni_range=3.2
 flash.position=Vector3(.05,.03,.09)
 flash.visible=false
 camera.add_child(flash)
 var cord=CylinderMesh.new()
 cord.height=1.
 cord.top_radius=.0036
 cord.bottom_radius=.0036
 cord.radial_segments=6
 cord.rings=0
 cord.material=StandardMaterial3D.new()
 cord.material.albedo_color=Color("2d261e")
 for i in 2:
  var row=[]
  for key in ["arm","sleeve","glove","thigh","leg","boot"]:
   row.append(K.mount(body,"k41_"+key))
  limbs.append(row)
  for j in 6:
   var seg=MeshInstance3D.new()
   seg.mesh=cord
   body.add_child(seg)
   cords.append(seg)

func cue(kind):
 action=kind
 age=0.
 next="photo" if kind=="map" else "map"

func bone(mesh,a,b,length_m):
 var d=b-a
 var rot=Basis(Quaternion(Vector3.UP,d.normalized()))
 mesh.transform=Transform3D(rot.scaled_local(Vector3(1,d.length()/length_m,1)),a)

func joint(a,b,pole,l1,l2):
 var d=b-a
 var max_reach=l1+l2-.008
 var span=clampf(d.length(),.01,max_reach)
 var u=d.normalized() if d.length()>.001 else Vector3.DOWN
 var mid=(span*span+l1*l1-l2*l2)/(2.*span)
 var perp=pole.slide(u)
 if perp.length_squared()<.0001:perp=Vector3.FORWARD.slide(u)
 return a+u*mid+perp.normalized()*sqrt(maxf(.0001,l1*l1-mid*mid))

# Clamped cubic Hermite spline for smooth vault trajectories (matches mount23.gd feel).
func _sample_curve(keys,t):
 for k in range(1,keys.size()):
  if keys[k][0]<t:continue
  var a=keys[k-1]
  var b=keys[k]
  var l=keys[maxi(0,k-2)]
  var r=keys[mini(keys.size()-1,k+1)]
  var dt=b[0]-a[0]
  var u=clampf((t-a[0])/dt,0.,1.)
  var m=(b[1]-l[1])*dt/(b[0]-l[0])
  var n=(r[1]-a[1])*dt/(r[0]-a[0])
  if l==a:m=Vector3.ZERO
  if b==r:n=Vector3.ZERO
  var p=a[1].lerp(b[1],u*u*(3.-2.*u))+u*(1.-u)*((1.-u)*m-u*n)
  return p.clamp(a[1].min(b[1]),a[1].max(b[1]))
 return keys[-1][1]

func _compute_pelvis_y()->float:
 # Natural inverted-pendulum walk bob: LOWEST at heel-strike (stride=0,PI), HIGHEST over mid-stance (PI/2,3*PI/2).
 var step_wave=-cos(stride*2.)
 var walk_drop=.022*gait+.026*running
 var walk_bob=(.016*gait+.022*running)*step_wave
 var land_dip=-.062*sin(PI*clampf(_land_settle,0.,1.))*(1.-clampf(_land_settle,0.,1.))
 var seat_dip=-.024*sin(PI*clampf(_seat_settle,0.,1.))*(1.-clampf(_seat_settle,0.,1.))
 var stand_y=.88-walk_drop+walk_bob+.004*sin(clock*2.4)+land_dip
 return lerpf(stand_y,.88+seat_dip,smoothstep(.82,1.,seat))

func pose(dt,blast):
 clock+=dt
 age+=dt
 _seat_settle=minf(1.,_seat_settle+dt*2.7)
 _land_settle=minf(1.,_land_settle+dt*3.1)
 var t=clock
 var active=not waiting and (seat>.99 or (seat<.01 and gait<.25))
 if not active:
  delay=1.3
  if action!="":age=maxf(age,5.1-minf(.82,age*.72))
 elif action=="":
  delay-=dt
  if delay<=0.:cue(next)
 if age>5.1 and action!="":
  action=""
  delay=3.1+sin(t)*1.5
 var use=smoothstep(.1,1.16,age)*(1.-smoothstep(4.23,5.09,age))
 var photo=use if action=="photo" else 0.
 var read=use if action=="map" else 0.
 var peek=smoothstep(1.4,2.2,age)*(1.-smoothstep(2.8,3.6,age))*photo
 var breathe=sin(t*2.4)
 var nod=sin(t*1.22)
 var sway=cos(stride)*gait
 var bounce=-cos(stride*2.)*gait
 var climb_w=sin(PI*clampf(seat,0.,1.))
 var seat_settle_pulse=sin(PI*clampf(_seat_settle,0.,1.))*(1.-clampf(_seat_settle,0.,1.))
 var land_settle_pulse=sin(PI*clampf(_land_settle,0.,1.))*(1.-clampf(_land_settle,0.,1.))
 # Head: counter-stabilizes stride sway, looks down at rail/step during climb, glances into turns.
 var climb_head_x=.24*sin(PI*smoothstep(.04,.72,seat))+.07*seat_settle_pulse+.09*land_settle_pulse+.36*panic_reach
 var climb_head_y=_mount_side*-.28*sin(PI*smoothstep(.06,.76,seat))
 head.rotation=Vector3(
  .04+.024*nod+.32*read-.08*photo+.15*blast-.035*running+climb_head_x-.018*bounce,
  .21*sin(.75*t)*(1.-use)*(1.-climb_w)*(1.-panic_reach)+.087*read*nod+.13*peek+clampf(_turn_rate*.18,-.28,.28)*(1.-seat)+climb_head_y,
  .032*nod-.022*sway-.05*photo+_mount_side*.07*climb_w
 )
 var blink=smoothstep(.989,.999,sin(t*1.67+.42*sin(.91*t)))*(1.-panic_reach)
 var aim=Vector2(2.6*sin(t*1.12),.7*nod)
 aim=aim.lerp(Vector2(5.*sin(age*3.3),-4.2),read).lerp(Vector2(-2.,0.),photo).lerp(Vector2(0.,-6.),panic_reach)
 face_material.set_shader_parameter("lid",1.-maxf(blink,blast))
 face_material.set_shader_parameter("glance44",aim)
 face_material.set_shader_parameter("finder44",smoothstep(.78,.99,photo))
 face_material.set_shader_parameter("smile",.42*seat*(1.-use)*(1.-panic_reach))
 # Coat tail folds cleanly as he sits and sways softly with stride.
 coat.scale.y=1.-smoothstep(.35,.96,seat)*.87
 coat.rotation=Vector3(-.08*gait-.12*running-.14*climb_w+.04*bounce,0.,-.045*sway)
 # Messenger bag & hanging chest camera: flush to chest when walking, tucked clear of BikeRifle & Yuuri when boarding/seated.
 var bag_bob=.014*bounce+.018*climb_w+.016*seat_settle_pulse
 var seat_tuck=smoothstep(.15,.85,seat)
 bag.position=Vector3(.226-.082*seat_tuck,.031+.088*seat_tuck+bag_bob,-.082-.085*seat_tuck+.032*sway)
 bag.rotation=Vector3(.16*sway+.08*seat_tuck+.10*climb_w,.045*nod-.05*sway,.04*sin(2.*t)+.04*gait*sin(stride))
 var lens=Vector3(-.016-.024*climb_w,.290+.008*breathe-.010*bounce,.168-.014*read+.008*absf(sway)-.014*climb_w)
 camera.visible=not camera_gifted
 camera.position=lens.lerp(Vector3(-.088+.021*peek,.765,.216),photo)
 camera.rotation=Vector3(.08*(1.-photo)+.06*sway-.08*photo+.05*climb_w,.13*peek,.05*sway)
 flash.visible=not camera_gifted and photo>.98 and age>=2.37 and age<2.46
 map.visible=read>.01
 glint.visible=flash.visible
 head.rotation.x+=.33*cough
 if cough>.1:face_material.set_shader_parameter("lid",1.-cough)
 remote.visible=waiting
 remote.position=Vector3(-.018,.228+.03*blast,.362)
 remote.position=remote.position.lerp(Vector3(.085,.115,.264),cough)
 remote.rotation=Vector3(.18,.03,.05-.21*press)
 var fold=smoothstep(.29,.99,read)
 map.position=Vector3(.245*(1.-read),.09+.289*read+.009*breathe,.104+smoothstep(.02,.71,read)*.301)
 map.rotation=Vector3(-.76+.41*read,.035*nod,.04*nod)
 # Equal-width paper leaves hinge about their shared creases.
 var angle=1.29*(1.-fold)
 for j in 4:
  var s=1. if j%2==0 else -1.
  panels[j].rotation.y=-s*angle
  panels[j].position.x=(float(j)-1.5)*(.106*cos(angle)-.02014*sin(angle))
 var stance_frac=lerpf(.54,.34,running)
 var reach_z=lerpf(.285,.355,running)
 var ground_y=-_pelvis_y+.106
 var mounting=seat>.005 and seat<.995
 for i in 2:
  var s=2.*i-1.
  var leg=limbs[i]
  # Smooth catenary neck strap anchored inside the collar sides.
  var anchor=Vector3(.086*s,.572,.054)
  var end=camera.transform*Vector3(s*.066,.05,0)
  var span=anchor.distance_to(end)
  var slack=maxf(0.,.305-span)
  var ctrl=(anchor+end)*.5
  ctrl.x=lerpf(ctrl.x+s*.006,ctrl.x*.78,photo)
  ctrl.y-=lerpf(.024,.032+slack*.38,photo)
  ctrl.z=lerpf(maxf(anchor.z,end.z)+.014,lerpf(anchor.z,end.z,.48)+.042,photo)
  for j in 6:
   var u0=float(j)/6.
   var u1=float(j+1)/6.
   var a=anchor.bezier_interpolate(ctrl,ctrl,end,u0)
   var b=anchor.bezier_interpolate(ctrl,ctrl,end,u1)
   var seg=cords[i*6+j]
   seg.visible=not camera_gifted and read<.38
   if seg.visible:
    bone(seg,a,b,.94)
    seg.position=(a+b)*.5
  # === LEG GAIT (True linear stance / heel-strike / toe-off / swing clearance) ===
  var hip=Vector3(.111*s,0,0)
  var cycle=fposmod(stride/TAU+float(i)*.5,1.)
  var foot_z=0.
  var foot_y=0.
  var boot_pitch=0.
  if cycle<stance_frac:
   # Grounded stance phase: constant linear backward velocity -> zero foot sliding!
   var u_st=cycle/stance_frac
   foot_z=lerpf(reach_z,-reach_z,u_st)
   var heel_in=1.-smoothstep(0.,.24,u_st)
   var toe_push=smoothstep(.74,1.,u_st)
   foot_y=.034*toe_push+.018*heel_in
   boot_pitch=-.28*heel_in+.34*toe_push
  else:
   # Swing phase: clean knee-lift arc clearing the ground, preparing heel for next strike.
   var sw=(cycle-stance_frac)/(1.-stance_frac)
   foot_z=-cos(sw*PI)*reach_z
   var lift_arc=sin(sw*PI)
   foot_y=(.135+.110*running)*lift_arc
   boot_pitch=lerpf(.30,-.26,smoothstep(.15,.85,sw))
  var ankle_walk=Vector3(.112*s,ground_y+foot_y*gait,foot_z*gait)
  var ankle_seat=Vector3(.135*s,-.41,.418+.017*sin(t*1.47+i))
  var ankle=ankle_walk
  var foot_pitch=boot_pitch*gait
  var foot_yaw=.075*s
  if seat>=.995:
   ankle=ankle_seat
   foot_pitch=.17+.03*seat_settle_pulse
  elif mounting:
   # Sequential two-leg climb over the Kettenkrad side rail:
   # Facing inward (+X when _mount_side<0), LEFT leg (i=1) is bench-side and steps in FIRST (0.12..0.52);
   # RIGHT leg (i=0) stays planted pushing off, then swings high over the rail SECOND (0.42..0.86)!
   var lead_leg=(i==1) if _mount_side<0. else (i==0)
   var leg_u=smoothstep(.12,.52,seat) if lead_leg else smoothstep(.42,.86,seat)
   var over_rail=sin(PI*leg_u)
   var tuck_pos=Vector3(.145*s,-.26,.28) if lead_leg else Vector3(.175*s,-.22,.24)
   ankle=ankle_walk.lerp(ankle_seat,leg_u).lerp(tuck_pos,over_rail*.72)
   foot_pitch=lerpf(foot_pitch,.17,leg_u)+.34*over_rail
   foot_yaw=lerpf(foot_yaw,.085*s,leg_u)+_mount_side*.10*over_rail
  var leg_dir=ankle-hip
  if leg_dir.length()>.786:ankle=hip+leg_dir.normalized()*.786
  var knee_pole=Vector3(s*(.085+.12*climb_w),0.,1.)
  var knee=joint(hip,ankle,knee_pole,.402,.396)
  bone(leg[3],hip,knee,.402)
  bone(leg[4],knee,ankle,.396)
  leg[5].position=ankle
  leg[5].rotation=Vector3(foot_pitch,foot_yaw,0.)
  # === ARMS (Exact contralateral swing derived directly from leg_fwd + world-locked non-crossed rail handholds!) ===
  var shoulder=Vector3(.198*s,.461,0)
  var leg_fwd=clampf(foot_z/maxf(.01,reach_z),-1.,1.)
  var arm_fwd=-leg_fwd*gait
  var fwd_w=maxf(0.,arm_fwd)
  var back_w=maxf(0.,-arm_fwd)
  var elbow_bias=Vector3(s*(.32+.16*gait),-.78,-1.).lerp(Vector3(s*.71,-1.,.03),photo)
  # Walking pendulum: natural relaxed elbows, left sleeve clears the satchel cleanly.
  var walk_x=(.272+.022*i)*s+s*(.020*fwd_w+.040*land_settle_pulse)
  var walk_y=-.072+.065*fwd_w+.032*back_w-.03*land_settle_pulse
  var walk_z=.035+.215*arm_fwd+.035*land_settle_pulse
  # Running jog: compact ~90 deg bent elbows pumping forward-up & smoothly past the ribs (no locked straight arms!).
  var run_x=(.248+.018*i)*s+s*.018*back_w
  var run_y=.115+.115*fwd_w-.035*back_w
  var run_z=.115+.165*fwd_w-.195*back_w
  var wrist=Vector3(lerpf(walk_x,run_x,running),lerpf(walk_y,run_y,running),lerpf(walk_z,run_z,running))
  var grip_walk=Vector3(-s*.015,-.113,.024+.045*fwd_w)
  var grip_run=Vector3(-s*.025,.025+.04*fwd_w,.095+.025*fwd_w)
  var grip=grip_walk.lerp(grip_run,running)
  wrist=wrist.lerp(Vector3(.165*s,.128,.29),seat)
  grip=grip.lerp(Vector3(-s*.062,-.045,.09),seat)
  if mounting and _bike!=null and is_instance_valid(_bike):
   # Correct uncrossed handholds when facing inward:
   # When _mount_side<0 (facing +X): LEFT hand (i=1) -> front cowling (-0.78), RIGHT hand (i=0) -> rear rail (-1.30)!
   var front_hand=(i==1) if _mount_side<0. else (i==0)
   var grab_w=smoothstep(.04,.16,seat)*(1.-smoothstep(.48,.70,seat)) if front_hand else smoothstep(.04,.18,seat)*(1.-smoothstep(.72,.90,seat))
   if grab_w>.01:
    var rail_z=-.78 if front_hand else -1.30
    var rail_y=.91 if front_hand else .89
    var rail_world=_bike.to_global(Vector3(_mount_side*.58,rail_y,rail_z))
    var rail_local=body.to_local(rail_world)
    var to_rail=rail_local-shoulder
    if to_rail.length()>.52:rail_local=shoulder+to_rail.normalized()*.52
    wrist=wrist.lerp(rail_local,grab_w)
    grip=grip.lerp(Vector3(-s*.02,-.085,.055),grab_w)
    elbow_bias=elbow_bias.lerp(Vector3(s*.68,-.35,-.72),grab_w)
  if read>0.:
   var page=map.transform*Vector3(s*lerpf(.029,.202,fold),-.039,0)
   wrist=wrist.lerp(page+Vector3(s*.048,-.056,-.044),read)
   grip=grip.lerp(Vector3(-s*.048,.086,.02),read)
  if photo>0. and not camera_gifted:
   wrist=wrist.lerp(camera.position+Vector3(s*.124,-.062,-.018),photo)
   grip=grip.lerp(Vector3(-s*.046,.095,.016),photo)
  if panic_reach>.01:
   # Desperately lunging forward over the tilted elevator railing after his falling maps!
   wrist=wrist.lerp(Vector3(.17*s,.38+.04*sin(t*14.+float(i)*2.),.52),panic_reach)
   grip=grip.lerp(Vector3(-s*.02,-.03,.12),panic_reach)
   elbow_bias=elbow_bias.lerp(Vector3(s*.45,-.65,-.45),panic_reach)
  if waiting:
   wrist=remote.position+Vector3(.106*s,-.017,-.021)
   grip=Vector3(-s*.077,.042,.035)
   if i:
    wrist.y+=.16-.088*press
    grip=Vector3(-.093,-.052,.025)
  if waiting and cough>0.:
   var target=Vector3(-.048,.652,.274) if not i else Vector3(.126,.104,.255)
   wrist=wrist.lerp(target,cough if i else smoothstep(.0,.70,cough))
   grip=grip.lerp(Vector3(.026,.085,-.034),cough)
  var elbow=joint(shoulder,wrist,elbow_bias,.295,.275)
  bone(leg[0],shoulder,elbow,.295)
  bone(leg[1],elbow,wrist,.275)
  bone(leg[2],wrist,wrist+grip,.119)

func ground(h,p):
 var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.1,p-Vector3.UP*1.7,1,[h.player.get_rid()])
 var hit=h.get_world_3d().direct_space_state.intersect_ray(ray)
 return hit.position if hit and hit.normal.y>.56 else null

func appear(h):
 var start=Vector3(-796.4,152,970.4)
 var floor_pos=ground(h,start)
 foot=floor_pos if floor_pos!=null else start
 body.visible=true

func hull_blocks(h,a,b):
 var first=h.bike.to_local(a)
 var last=h.bike.to_local(b)
 first.y=0.
 last.y=0.
 return AABB(Vector3(-1.01,-1,-1.81),Vector3(2.02,2,3.82)).intersects_segment(first,last)!=null

func follow(h,dt):
 _bike=h.bike
 if farewell_walk:
  # Ep03 ending: Kanazawa walks calmly away down the illuminated arched lamp bridge into the night!
  seat=0.
  boarding=false
  var fgap=(farewell_target-foot).slide(Vector3.UP)
  var fdist=fgap.length()
  var fspd=clampf(fdist*1.4,0.,2.15) if fdist>.45 else 0.
  if fdist>.2:
   var aim=fgap.normalized()
   yaw=lerp_angle(yaw,atan2(aim.x,aim.z),1.-exp(-dt*6.))
   if fspd>.05:
    var q=ground(h,foot+aim*fspd*dt)
    foot=q if q!=null else foot+aim*fspd*dt
    stride+=fspd*dt*4.1
  gait=move_toward(gait,minf(1.,fspd*.65),dt*5.)
  running=move_toward(running,0.,dt*5.)
  align_body(h.bike)
  return
 var w=h.stroll
 var target=h.player.position-Vector3.UP*.9
 var exit=h.bike.to_global(Vector3(-1.19,0,-1.36))
 var on_board=h.driving
 if on_board:
  trail.clear()
  target=exit
 elif w and w.active:
  approach_time=0.
  if trail.is_empty() or trail.back().distance_to(target)>.45:
   trail.append(target)
   if trail.size()>44:trail.pop_front()
  while trail.size()>1 and (foot.distance_to(trail.front())<.79 or w.free_line(foot,trail[1])):
   trail.pop_front()
  if trail.size()>1:target=trail.front()
 # Walk round the parked hull before following the recorded footsteps.
 if seat==0. and not on_board and w and w.active:
  var local=h.bike.to_local(foot)
  if local.length()<5. and hull_blocks(h,foot,target) and detour.is_empty():
   var other=h.bike.to_local(target)
   var s=1. if local.x>0. else -1.
   var end=2.36 if local.z+other.z>0. else -2.28
   if local.x*other.x<0. and (target-foot).length()>3.25:
    for x in [s*1.34,-s*1.34]:
     var point=ground(h,h.bike.to_global(Vector3(x,0,end)))
     if point!=null and w.clearance(point):detour.append(point)
  if not hull_blocks(h,foot,target):detour.clear()
  while not detour.is_empty() and foot.distance_to(detour.front())<.38:detour.pop_front()
  if not detour.is_empty():target=detour.front()
 else:detour.clear()
 if on_board and seat==0.:
  approach_time+=dt
  var pos=h.bike.to_local(foot)
  if pos.x>-.95 and pos.z> -1.93:
   target=h.bike.to_global(Vector3(1.24 if pos.x>.0 and pos.z> -1.85 else -1.23,0,-2.14))
 var gap=(target-foot).slide(Vector3.UP)
 var dist=gap.length()
 var speed=0.
 var prev_yaw=yaw
 if seat>=.999 and not on_board:
  var landing=null
  for off in [Vector3(-1.33,0,-1.37),Vector3(0,0,-2.43),Vector3(1.44,0,-1.44)]:
   var pos=ground(h,h.bike.to_global(off))
   if pos!=null and w.clearance(pos) and pos.distance_to(w.follower)>.71:
    landing=pos
    break
  foot=landing if landing!=null else target
  _mount_pad=h.bike.to_local(foot)
  _mount_side=-1. if _mount_pad.x<=.25 else 1.
  _mount_yaw=h.bike.rotation.y+PI
  _mounting_in=false
  yaw=_mount_yaw
 if on_board and (foot.distance_to(exit)<.54 or approach_time>5. or seat>0. or dist>22. or h.flying or h.city.lifting):
  if seat==0.:
   _mount_pad=h.bike.to_local(foot)
   _mount_side=-1. if _mount_pad.x<=.25 else 1.
   _mount_yaw=yaw
   _mounting_in=true
  if dist>22. or h.flying or h.city.lifting:seat=1.
  seat=move_toward(seat,1.,dt*.96)
 elif seat>0.:
  _mounting_in=false
  seat=move_toward(seat,0.,dt*1.08)
 else:
  var stop=.24 if on_board or trail.size()>1 or not detour.is_empty() else 2.27
  if not on_board and detour.is_empty() and hull_blocks(h,foot,target) and dist<=3.25:stop=3.25
  speed=clampf((dist-stop)*3.4,0.,5.45)
  var aim=gap.normalized()
  if not on_board and w and w.active and detour.is_empty():
   var away=(foot-w.follower).slide(Vector3.UP)
   if away.length()<1.15:
    aim=(aim+away.normalized()*(1.15-away.length())*2.2).normalized()
    speed=maxf(speed,1.1)
  if dist>.25:
   var desired_yaw=atan2(aim.x,aim.z)
   # As he walks right up to the Kettenkrad boarding pad, start turning gently toward the side rail.
   if on_board and dist<.85:
    var to_seat=(h.bike.to_global(SEAT.origin)-foot).slide(Vector3.UP)
    if to_seat.length()>.1:desired_yaw=lerp_angle(desired_yaw,atan2(to_seat.x,to_seat.z),smoothstep(.85,.32,dist))
   yaw=lerp_angle(yaw,desired_yaw,1.-exp(-dt*7.5))
  if speed>.045:
   var prev=foot
   for angle in [0.,.68,-.68,1.32,-1.32]:
    var q=ground(h,foot+aim.rotated(Vector3.UP,angle)*speed*dt)
    if q==null or absf(q.y-foot.y)>.42:continue
    if not on_board and w.active and (hull_blocks(h,foot,q) or not w.clearance(q) or not w.free_line(foot,q)):continue
    foot=q
    break
   speed=(foot-prev).slide(Vector3.UP).length()/maxf(dt,.001)
   stride+=speed*dt*lerpf(4.25,2.75,smoothstep(1.8,4.6,speed))
  if not on_board and foot.distance_to(h.player.position)>21. and trail.size()>4:
   for q in trail:
    var pos=ground(h,q)
    if pos!=null and w.clearance(pos):foot=pos;break
 # Trigger soft cushion bounce on seat arrival and soft knee-catch on dismount landing.
 if _prev_seat<.999 and seat>=.999:_seat_settle=0.
 if _prev_seat>.001 and seat<=.001:_land_settle=0.
 _prev_seat=seat
 var target_turn=angle_difference(prev_yaw,yaw)/maxf(dt,.001)
 _turn_rate=lerpf(_turn_rate,clampf(target_turn,-4.,4.),1.-exp(-dt*9.))
 var accel=(speed-_speed_smooth)/maxf(dt,.001)
 _speed_smooth=lerpf(_speed_smooth,speed,1.-exp(-dt*10.))
 _accel_lean=lerpf(_accel_lean,clampf(accel*.018,-.06,.08),1.-exp(-dt*7.))
 boarding=on_board and seat<.999
 gait=move_toward(gait,minf(1.,speed*.77),dt*6.)
 running=move_toward(running,smoothstep(2.,4.,speed),dt*5.)
 # Sync body transform immediately so pose() sees the exact vault transform for world-locked rail handholds.
 align_body(h.bike)

func align_body(bike):
 _bike=bike
 _pelvis_y=_compute_pelvis_y()
 var sway_x=-.026*sin(stride)*gait*(1.-seat)
 var stand_pos=foot+Vector3.UP*_pelvis_y+Basis(Vector3.UP,yaw)*Vector3(sway_x,0.,0.)
 var standing=Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,.25*cough),stand_pos-Vector3.UP*.068*cough)
 var sitting=bike.global_transform*SEAT
 var seat_dip=-.026*sin(PI*clampf(_seat_settle,0.,1.))*(1.-clampf(_seat_settle,0.,1.))
 sitting.origin+=bike.global_basis.y*seat_dip
 var u=clampf(seat,0.,1.)
 if u<=.001:
  body.global_transform=standing
 elif u>=.999:
  body.global_transform=sitting
 else:
  # Multi-phase grounded climb over the Kettenkrad fender/rail (low natural step-up, no levitation!).
  var pad_local=bike.to_local(foot)
  var p0=pad_local+Vector3(0.,_pelvis_y,0.)
  var side=_mount_side
  var step_x=side*maxf(.78,minf(1.06,absf(pad_local.x)*.86))
  var p1=Vector3(step_x,.79,lerpf(pad_local.z,-1.18,.42))
  var p2=Vector3(side*.56,1.09,lerpf(pad_local.z,-1.04,.70))
  var p3=Vector3(lerpf(side*.36,-.277,.82),1.02,-.96)
  var p4=SEAT.origin
  var pos_local=_sample_curve([[0.,p0],[.18,p1],[.46,p2],[.72,p3],[1.,p4]],u)
  var bike_yaw=bike.global_rotation.y
  var seat_yaw=bike_yaw+PI
  var face_in_yaw=bike_yaw+(PI*.55 if side<0. else -PI*.55)
  var cur_yaw=_mount_yaw
  if u<.26:
   cur_yaw=lerp_angle(_mount_yaw,face_in_yaw,smoothstep(0.,.26,u))
  else:
   cur_yaw=lerp_angle(face_in_yaw,seat_yaw,smoothstep(.24,.84,u))
  var vault_basis=Basis(Vector3.UP,cur_yaw)
  body.global_transform=Transform3D(vault_basis,bike.to_global(pos_local))
  var gather_lean=.30*sin(PI*smoothstep(.04,.60,u))
  var bank_roll=side*-.12*sin(PI*smoothstep(.16,.76,u))
  body.rotate_object_local(Vector3.RIGHT,gather_lean)
  body.rotate_object_local(Vector3.BACK,bank_roll)
  return
 # Subtle walking / seated body dynamics
 var u_s=smoothstep(0.,1.,u)
 var pitch_walk=.045*gait+.095*running+_accel_lean+.055*sin(PI*clampf(_land_settle,0.,1.))*(1.-clampf(_land_settle,0.,1.))
 var pitch_seat=.022*sin(clock*1.45)+.05*sin(PI*clampf(_seat_settle,0.,1.))*(1.-clampf(_seat_settle,0.,1.))+.44*panic_reach
 body.rotate_object_local(Vector3.UP,-.062*cos(stride)*gait*(1.-u_s))
 body.rotate_object_local(Vector3.RIGHT,lerpf(pitch_walk,pitch_seat,u_s))
 body.rotate_object_local(Vector3.BACK,(.048*cos(stride)*gait+clampf(-_turn_rate*.035,-.09,.09))*(1.-u_s)+.016*sin(clock*1.64)*u_s)
