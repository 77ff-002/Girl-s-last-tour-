extends RefCounted
const Walker=preload("res://walker18.gd")
const K=preload("res://kit17.gd")
const Sfx=preload("res://sfx_synth.gd")
var brain=preload("res://companion21.gd").new()
var chito=Walker.new()
var yuuri=Walker.new()
var h
var parent
var parked
var space
var capsule=CapsuleShape3D.new()
var sphere=SphereShape3D.new()
var trace=PhysicsShapeQueryParameters3D.new()
var track=[]
var remain=0.
var pace=0.
var offset=Vector3.ZERO
var side=Vector3.ZERO
var follower=Vector3.ZERO
var velocity=Vector3.ZERO
var moving=false
var cam_arm=4.3
var shoulder=0.
var elevation=0.
var age=0.
var active=false
var inside=false
var start_eye
var mounting=preload("res://mount23.gd").new()
var landing=[]
var hide_until_landed=false
var basin_view=false
var land_slow=0.
var step_chito_3d:AudioStreamPlayer3D
var step_yuuri_3d:AudioStreamPlayer3D
var wade_chito_3d:AudioStreamPlayer3D
var wade_yuuri_3d:AudioStreamPlayer3D
var splash_3d:AudioStreamPlayer3D
var wade_sound:AudioStreamPlayer3D:
 get:return wade_chito_3d
var step_snow_wavs=[]
var step_solid_wavs=[]
var land_snow_wav
var land_solid_wav
var last_step_idx=-1
var control_yuuri=false
var swap_t=1.
var swap_from=Vector3.ZERO

func active_walker():
 return yuuri if control_yuuri else chito

func set_control_yuuri(enable:bool):
 if not active or control_yuuri==enable:return
 swap_from=h.cam.global_position
 swap_t=0.
 var new_leader=yuuri if enable else chito
 var new_partner=chito if enable else yuuri
 var lp=new_leader.root.position
 var pp=new_partner.root.position
 control_yuuri=enable
 h.player.position=lp+Vector3.UP*.925
 h.player.velocity=Vector3.ZERO
 velocity=Vector3.ZERO
 follower=pp
 offset=Vector3.ZERO
 track=[pp,lp]
 remain=pp.distance_to(lp)
 brain.reset()

func setup(host):
 h=host
 space=h.get_world_3d().direct_space_state
 parent=K.node(h.world,Vector3.ZERO,"OnFoot")
 chito.build(parent,false)
 yuuri.build(parent,true)
 capsule.radius=.276
 capsule.height=1.58
 sphere.radius=.173
 trace.exclude=[h.player.get_rid()]
 trace.collision_mask=3
 parked=StaticBody3D.new()
 parked.name="ParkedBike"
 parent.add_child(parked)
 parked.collision_layer=0
 parked.collision_mask=0
 for row in [[Vector3(1.36,1.35,2.27),Vector3(0,.73,-.33)],[Vector3(.62,1.29,.91),Vector3(0,.69,1.18)]]:
  var col=CollisionShape3D.new()
  col.shape=BoxShape3D.new()
  col.shape.size=row[0]
  col.position=row[1]
  parked.add_child(col)
 if not h.silent_test:
  for vi in 4:
   step_snow_wavs.append(Sfx.make_footstep_wav(vi,true))
   step_solid_wavs.append(Sfx.make_footstep_wav(vi,false))
  land_snow_wav=Sfx.make_land_wav(true)
  land_solid_wav=Sfx.make_land_wav(false)
  step_chito_3d=_make_3d_sfx(-18.5,4.2,26.)
  step_yuuri_3d=_make_3d_sfx(-20.5,4.2,26.)
  wade_chito_3d=_make_3d_sfx(-12.5,5.0,32.,Sfx.make_wade_step_wav())
  wade_yuuri_3d=_make_3d_sfx(-14.5,5.0,32.,Sfx.make_wade_step_wav())
  splash_3d=_make_3d_sfx(-9.5,6.0,38.,Sfx.make_water_splash_wav())
 parent.visible=false

func _make_3d_sfx(vol_db:float,unit_sz:float,max_d:float,stream:AudioStream=null)->AudioStreamPlayer3D:
 var p=AudioStreamPlayer3D.new()
 if stream:p.stream=stream
 p.volume_db=vol_db
 p.unit_size=unit_sz
 p.max_distance=max_d
 p.max_db=-2.
 p.panning_strength=1.55
 p.attenuation_filter_cutoff_hz=7200.
 parent.add_child(p)
 return p

func _is_snow_ground(pos:Vector3)->bool:
 if not h or not h.city:return false
 var snow=h.city.air.snow
 if not snow.legacy_sheet:return snow.fixed.depth_at(pos)>.007
 var k=h.city.kind
 if k in ["snow","grave","flurry","last","boards"]:return true
 if h.city.at in [11,12,13]:return true
 if h.city.at==1 and pos.y>148. and pos.z<1382.:return true
 return false

func _pick_step_wav(snow_surf:bool)->AudioStreamWAV:
 var bank=step_snow_wavs if snow_surf else step_solid_wavs
 if bank.is_empty():return null
 var idx=randi()%bank.size()
 if bank.size()>1 and idx==last_step_idx:
  idx=(idx+1)%bank.size()
 last_step_idx=idx
 return bank[idx]

func play_step(actor,is_yuuri:bool):
 if h.silent_test:return
 var pl=step_yuuri_3d if is_yuuri else step_chito_3d
 if not pl:return
 var boot_p=actor.legs[actor.step_foot][2].global_position if actor.legs.size()>actor.step_foot else actor.root.global_position
 var snow_surf=_is_snow_ground(boot_p)
 var wav=_pick_step_wav(snow_surf)
 if not wav:return
 pl.global_position=boot_p
 pl.stream=wav
 var base_db=(-20.5 if is_yuuri else -18.5)+(3.8*actor.sprint)
 pl.volume_db=base_db+randf_range(-1.4,1.0)
 pl.pitch_scale=randf_range(.92,1.08)+(actor.sprint*.05)+(0.04 if is_yuuri else 0.0)
 pl.play()

func play_jump_push(pos:Vector3):
 if h.silent_test or not step_chito_3d:return
 var snow_surf=_is_snow_ground(pos)
 var wav=_pick_step_wav(snow_surf)
 if not wav:return
 step_chito_3d.global_position=pos
 step_chito_3d.stream=wav
 step_chito_3d.volume_db=-22.5
 step_chito_3d.pitch_scale=randf_range(1.06,1.16)
 step_chito_3d.play()

func _dam_water():
 return h.dam_water() if h else null

func floor_at(p,up=.54,down=.56):
 return space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*up,p-Vector3.UP*down,1,[h.player.get_rid()]))

func clearance(p,mask=3):
 trace.shape=capsule
 trace.collision_mask=mask
 trace.motion=Vector3.ZERO
 trace.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.924)
 return space.intersect_shape(trace,1).is_empty()

func free_line(a,b,mask=3):
 if a.distance_squared_to(b)<.000001:return true
 trace.shape=capsule
 trace.collision_mask=mask
 trace.transform=Transform3D(Basis.IDENTITY,a+Vector3.UP*.924)
 trace.motion=b-a
 return space.cast_motion(trace)[0]>.998

func landing_at(p,origin,mask=3):
 var hit=floor_at(p)
 if not hit or hit.normal.y<.71 or absf(hit.position.y-p.y)>.42:return null
 var q=hit.position
 if not clearance(q,mask) or not free_line(origin,q,mask):return null
 return q

func start():
 basin_view=false
 var bike=h.bike
 var flipped=h.gear!=null and h.gear.overturned
 parked.transform=Transform3D(Basis(Vector3.UP,h.player.rotation.y+PI),bike.position) if flipped else bike.transform
 var f=bike.basis.z.slide(Vector3.UP)
 if f.length()<.2:f=-h.player.basis.z
 f=f.normalized()
 var right=f.cross(Vector3.UP)
 for s in [-1.,1.]:
  side=right*s
  var port=signf(side.dot(bike.basis.x))
  if not flipped and (not mounting.room(self,port,0) or not mounting.room(self,port,1)):continue
  for back in [0.,.56,-.61]:
   var p=landing_at(bike.position+side*1.42+f*back,bike.position,1)
   if p==null:continue
   for delta in [-f*1.12,-f*.83+side*.35,-f*1.39+side*.26,-f*.78-side*.23]:
    var b=landing_at(p+delta,p,1)
    if b==null:continue
    start_eye=h.cam.position if h.detail_view==0 and h.zoom<3 else null
    h.detail_view=0
    h.driving=false
    h.speed=0.
    h.shape()
    h.player.position=p+Vector3.UP*.925
    h.player.velocity=Vector3.ZERO
    h.player.rotation.y+=h.look
    h.look=0.
    h.pitch=-.08
    h.zoom=0
    h.player.collision_mask=3
    parked.transform=bike.transform
    parked.collision_layer=2
    active=true
    inside=false
    shoulder=0.
    elevation=0.
    cam_arm=4.75
    age=0.
    landing=[p,b]
    place(p,b,atan2(f.x,f.z))
    mounting.dismount(self)
    parent.visible=false
    return true
 return false

func place(p,b,yaw):
 brain.reset()
 track=[b,p]
 remain=b.distance_to(p)
 pace=0.
 velocity=Vector3.ZERO
 land_slow=0.
 moving=false
 follower=b
 offset=Vector3.ZERO
 chito.reset(p,yaw)
 yuuri.reset(b,yaw)
 control_yuuri=false
 swap_t=1.
 hide_until_landed=false

func stop():
 if not active:return
 brain.reset()
 if h.journey:h.journey.cancel()
 if h.story:h.story.return_rifle_immediate()
 control_yuuri=false
 swap_t=1.
 active=false
 parked.collision_layer=0
 h.player.collision_mask=1
 parent.visible=false
 track.clear()
 if h.riders:
  mounting.clear(self)
  h.riders.animate(h.elapsed,true,0.,0.)

func recenter():
 h.player.rotation.y=active_walker().root.rotation.y-PI
 h.pitch=-.08
 h.zoom=0

func on_land(impact_speed):
 var aw=active_walker()
 aw.trigger_land(impact_speed)
 if impact_speed>9.5:
  land_slow=clampf((impact_speed-8.5)/12.,.12,.32)
 var dw=_dam_water()
 var in_w=dw!=null and dw.is_in_water(aw.root.position)
 if in_w:
  dw.on_footstep(aw.root.position,1.,true,impact_speed)
 if not h.silent_test:
  if in_w and splash_3d:
   splash_3d.global_position=aw.root.global_position
   splash_3d.pitch_scale=clampf(1.08-.025*impact_speed,.76,1.12)
   splash_3d.volume_db=lerpf(-12.5,-6.5,clampf(impact_speed/12.,0.,1.))
   splash_3d.play()
  elif step_chito_3d:
   var lp=aw.root.global_position
   step_chito_3d.global_position=lp
   step_chito_3d.stream=land_snow_wav if _is_snow_ground(lp) else land_solid_wav
   step_chito_3d.pitch_scale=clampf(1.04-.022*impact_speed,.78,1.06)
   step_chito_3d.volume_db=lerpf(-17.5,-11.5,clampf(impact_speed/11.,0.,1.))
   step_chito_3d.play()

func motion(dir,fast,dt):
 if age<.84 or mounting.requested:
  moving=false
  velocity=Vector3.ZERO
  return Vector3.ZERO
 land_slow=maxf(0.,land_slow-dt)
 moving=not dir.is_zero_approx()
 var speed=velocity.length()
 var limit=4.53 if fast else 2.18
 if land_slow>0.:
  limit=lerpf(limit,minf(limit,1.6),clampf(land_slow*2.5,0.,1.))
 var grounded=h.player.is_on_floor()
 if not grounded:
  var air_rate=5.8 if moving else 1.2
  velocity=velocity.move_toward(dir*limit if moving else Vector3.ZERO,dt*air_rate)
  return velocity
 var opposed=velocity.dot(dir)<-.08
 var rate=lerpf(19.5,11.8,smoothstep(1.2,3.9,speed))
 if dir.is_zero_approx():rate=25.5
 elif opposed:rate=29.
 elif speed>limit:rate=21.
 velocity=velocity.move_toward(dir*limit,dt*rate)
 return velocity

# Follow the swept player path by arc length. Keep the unmodified centreline
# through sharp bends and drops, even when there's room to walk abreast.
func follow(p,dt):
 var distance=p.distance_to(track[-1])
 if distance>.001:
  remain+=distance
  track.append(p)
 if age<1.04:
  brain.tick(self,p,dt)
  return true
 if h.journey and h.journey.detour(self,p,dt):return true
 if brain.tick(self,p,dt):return true
 var loose=(not brain.close and brain.recent_recall<=0. and age>3.5 and velocity.length()<2.6 and brain.straight<.35 and brain.still<2.5)
 var target=(1.58 if loose else 1.04)+smoothstep(2.3,4.5,velocity.length())*.36
 var wanted=clampf((remain-target)*3.6+minf(distance/dt,5.),0.,5.65)
 if remain<.84:wanted=0.
 pace=move_toward(pace,wanted,dt*(16. if wanted<pace else 10.))
 var budget=minf(pace*dt,maxf(0.,remain-.82))
 # Follow vertical jumps and drops smoothly along the recorded arc instead of teleporting in 1 frame.
 if track.size()>1 and absf(track[0].y-track[1].y)>.08:
  var vert_rate=maxf(pace,5.6 if track[0].y>track[1].y else 4.8)
  budget=maxf(budget,minf(vert_rate*dt,maxf(0.,remain-.82)))
 while track.size()>1 and budget>.00001:
  var span=track[0].distance_to(track[1])
  var used=minf(budget,span)
  remain-=used
  budget-=used
  if span<=used+.00001:track.pop_front()
  else:track[0]=track[0].move_toward(track[1],used)
 var anchor=track[0]
 var tangent=(p-anchor).slide(Vector3.UP)
 var next_side=side
 if tangent.length()>.38:
  next_side=tangent.normalized().cross(Vector3.UP)
  if next_side.dot(side)<-.05:next_side=-next_side
  side=side.lerp(next_side,minf(1.,dt*4.)).normalized()
 var goal=Vector3.ZERO
 var floor_hit=floor_at(anchor,.36,.28)
 var on_floor=not floor_hit.is_empty() and absf(floor_hit.position.y-anchor.y)<.20
 if on_floor and age>.7:
  anchor=floor_hit.position
  var wide=.92 if age>1. else .65
  var dest=landing_at(anchor+side*wide,anchor)
  if dest!=null and tangent.length()>.2:
   # Look up to the leader before opening out. A blocked edge or an
   # upcoming door should close the formation while there's still room.
   var ahead=p+side*wide
   var edge=landing_at(ahead,p)
   if edge==null or not free_line(dest,edge):dest=null
   elif not floor_at(dest.lerp(edge,.5),.39,.39):dest=null
   else:
    var lane=brain.lane(self,p,anchor,edge,dt)
    if lane!=null:
     var beside=landing_at(lane,anchor)
     if beside!=null:dest=beside
  if dest!=null:
   var mid=floor_at(anchor.lerp(dest,.5),.27,.27)
   if mid and mid.normal.y>.7:goal=dest-anchor
  var rate=maxf(3.48,pace*1.22) if goal.is_zero_approx() else (2.45 if goal.length()<offset.length() else 1.46)
  if brain.lane_clear and goal.length()>1.07 and goal.length()>offset.length():rate=.91
  var desired=anchor+offset.move_toward(goal,dt*rate)
  var test=landing_at(desired,anchor)
  if test!=null and free_line(follower,test):
   offset=test-anchor
  else:offset=Vector3.ZERO
 else:offset=Vector3.ZERO
 follower=anchor+offset
 return on_floor


# Keep the authored ladder shot, and regroup on the destination side of the hatch.
func ladder():
 brain.reset()
 if h.journey:h.journey.cancel()
 parent.visible=false
 mounting.clear(self)
 if h.city.trip.climb!="":return
 var p=h.player.position-Vector3.UP*.9
 var ground=floor_at(p)
 if ground:p=ground.position
 var b=null
 for dir in [h.player.basis.x,-h.player.basis.x,h.player.basis.z,-h.player.basis.z]:
  b=landing_at(p+dir*.91,p)
  if b!=null:break
 place(p,b if b!=null else p,h.player.rotation.y+PI)
 hide_until_landed=b==null
 age=4.
 cam_arm=.41
 h.pitch=-.16
 side=h.player.basis.x

func camera(p,dt):
 var leader=active_walker()
 var partner=chito if control_yuuri else yuuri
 var cam=h.cam
 var pivot=p+Vector3.UP*1.28
 cam.fov=clampf(62.+2.8*leader.sprint-h.zoom*.38,34.,74.)
 var wide=0.
 if basin_view:
  wide=1.-smoothstep(8.,24.,p.distance_to(Vector3(-257.,120.6,1445.)))
  cam.fov+=wide*(18.-h.zoom*.25)
 var lateral=(follower-p).dot(cam.basis.x)
 var behind=(follower-p).dot(cam.basis.z.slide(Vector3.UP).normalized())
 # Keep elevation telemetry updated for legacy QA, but NEVER let Yuuri shove/tilt the player's camera!
 var overlap=(1.-smoothstep(.19,.72,absf(lateral)))*smoothstep(.32,.84,behind)
 if age<.92 or inside:overlap=0.
 elevation=lerpf(elevation,overlap,1.-exp(-dt*6.8))
 shoulder=lerpf(shoulder,0.,1.-exp(-dt*6.))
 cam.rotation.x=clampf(h.pitch,-1.35,1.32)
 var range_m=clampf(4.75+.32*leader.sprint-h.zoom*.11+wide*1.6,2.1,7.2)
 # Lift pivot smoothly when gazing upward at starry sky or tall megacity towers so the boom never clips the snow!
 var sky_lift=maxf(0.,sin(cam.rotation.x))
 pivot.y+=sky_lift*(.42+wide*maxf(0.,range_m-.6)*.35)
 var ray=cam.basis.z*range_m
 if age<.76 and start_eye!=null:
  var blend=smoothstep(0.,.76,age)
  ray=(start_eye-pivot).lerp(ray,blend)
  cam.fov=lerpf(65.,62.,blend)
  cam_arm=maxf(cam_arm,ray.length())
 trace.shape=sphere
 trace.collision_mask=3
 trace.transform=Transform3D(Basis.IDENTITY,pivot)
 trace.motion=ray
 var travel=ray.length()
 var safe=space.cast_motion(trace)[0]
 var limit=maxf(.02,travel*safe-(.028 if safe<1. else 0.))
 cam_arm=minf(limit,cam_arm+dt*6.2)
 cam.position=pivot+ray.normalized()*cam_arm
 if swap_t<1.:
  swap_t=minf(1.,swap_t+dt/.55)
  cam.position=swap_from.lerp(cam.position,smoothstep(0.,1.,swap_t))
 if inside or cam_arm<.65:
  cam.position=p+Vector3.UP*1.42
  cam.fov=clampf(65.-h.zoom*.67,30.,76.)
  cam.rotation.x=h.pitch
  leader.root.visible=false
 else:leader.root.visible=true
 var local=cam.position-partner.root.position
 partner.root.visible=not hide_until_landed and (local.slide(Vector3.UP).length()>.58 or local.y>1.97)
 if leader.root.visible and partner.root.visible and behind>.20:
  var focus=p+Vector3.UP*1.38
  var nearest=Geometry3D.get_closest_point_to_segment(follower+Vector3.UP*1.42,cam.position,focus)
  if nearest.distance_to(follower+Vector3.UP*1.42)<.36 and cam_arm<2.8:
   partner.root.visible=false

func update(dt):
 if h.story and h.story.is_in_vignette():return
 if age==0.:h.riders.animate(h.elapsed,false,0.,0.)
 age+=dt
 parent.visible=true
 var p=h.player.position-Vector3.UP*.9
 var ground=h.player.is_on_floor()
 if ground:
  var floor_hit=floor_at(p,.37,.34)
  if floor_hit:p=floor_hit.position
 if h.player.is_on_wall() and ground:
  var n=h.player.get_wall_normal().slide(Vector3.UP).normalized()
  if velocity.dot(n)<0.:velocity=velocity.slide(n)
 var follows=follow(p,dt)
 if remain>.85:hide_until_landed=false
 if control_yuuri:
  yuuri.tick(self,p,follower,dt,h.elapsed,ground)
  chito.tick(self,follower,p,dt,h.elapsed,follows)
 else:
  chito.tick(self,p,follower,dt,h.elapsed,ground)
  if mounting.exiting(self):
   # Yuuri steps out facing away from the tail, then turns after both feet settle.
   yuuri.root.rotation.y=atan2(side.x,side.z)
  yuuri.tick(self,follower,p,dt,h.elapsed,follows)
 h.camera_director.walk(self,p,dt)
 if mounting.exiting(self):mounting.exit_tick(self)
 mounting.wait_for_pair(self,dt)
 var dw=_dam_water()
 var c_in_w=dw!=null and dw.is_in_water(chito.root.position)
 var y_in_w=dw!=null and dw.is_in_water(yuuri.root.position)
 if c_in_w:chito.shade.visible=false
 if y_in_w:yuuri.shade.visible=false
 if chito.step:
  if c_in_w:
   var c_boot=chito.legs[chito.step_foot][2].global_position
   dw.on_footstep(c_boot,chito.sprint,false)
   if not h.silent_test and wade_chito_3d:
    wade_chito_3d.global_position=c_boot
    wade_chito_3d.pitch_scale=randf_range(.90,1.10)+chito.sprint*.10
    wade_chito_3d.volume_db=lerpf(-13.5,-8.8,chito.sprint)
    wade_chito_3d.play()
  elif not h.silent_test:
   play_step(chito,false)
 if yuuri.step:
  if y_in_w:
   var y_boot=yuuri.legs[yuuri.step_foot][2].global_position
   dw.on_footstep(y_boot,yuuri.sprint,false)
   if not h.silent_test and wade_yuuri_3d:
    wade_yuuri_3d.global_position=y_boot
    wade_yuuri_3d.pitch_scale=randf_range(.96,1.16)+yuuri.sprint*.08
    wade_yuuri_3d.volume_db=lerpf(-15.5,-11.0,yuuri.sprint)
    wade_yuuri_3d.play()
  elif not h.silent_test:
   play_step(yuuri,true)


