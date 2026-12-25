extends RefCounted
# The rig uses +Z forward and a ground origin. Leg targets are in root space.
const K=preload("res://kit17.gd")
var root
var body
var head
var helmet
var motion=preload("res://motion22.gd").new()
var step_foot=0
var face
var hem
var bag
var locks=[]
var arms=[]
var legs=[]
var yu
var phase=0.
var blend=0.
var sprint=0.
var weight=0.
var glance=0.
var air=0.
var step=false
var turn=0.
var stride=1.5
var last_speed=0.
var floor_heights=[0.,0.]
var slope=[0.,0.]
var shade
var landing=0.
var prev_y=0.
var vy=0.
var peak_fall=0.
var jump_kick=0.
var land_time=9.
var land_dur=.35
var land_power=0.
var land_crouch=0.
var was_grounded=true
var point=0.
var rest=0.
var warm=0.
var wave_back=0.
var adjust_pose=0.
var lean=0.
var pack_swing=0.
var parcel=0.
var freeze=0.
var speech=0.
var stand=1.
var watch=0.
var interest_pitch=0.
# Story & action animation state (0 when inactive -> zero impact on GAIT25!).
# Canon: Chito picks up rations; ONLY Yuuri handles & shoots the Type 38 Rifle!
var has_rifle=false
var carry_w=0.
var grab_t=-1.
var grab_yaw=0.
var aim_w=0.
var aim_pitch=0.
var aim_yaw=0.
var recoil=0.
var muzzle_t=0.
var bolt_t=-1.
var reload_t=-1.
var sway_x=0.
var sway_y=0.
var pickup_t=-1.
var pickup_yaw=0.
var sky_gaze=0.
var cheer_t=0.
var crouch_w=0.
var sit_w=0.
var rifle_node
var flash_node
var muzzle_light
var hand_ration
var _grip_r=Vector3.ZERO
var _grip_l=Vector3.ZERO

func build(parent,second):
 yu=second
 var key="y" if yu else "c"
 root=K.node(parent,Vector3.ZERO,"YuuriWalking" if yu else "ChitoWalking")
 body=K.node(root,Vector3.ZERO,"Hips")
 K.mount(body,key+"_walk")
 hem=K.mount(root,key+"_hem")
 bag=K.mount(body,key+"_bag",Vector3(0,.216,-.188))
 head=K.node(body,Vector3(0,.634 if yu else .609,.02),"Neck")
 var skin=K.mount(head,key+"_head")
 face=skin.mesh.surface_get_material(0).duplicate()
 skin.material_override=face
 helmet=K.mount(head,key+"_cap")
 for j in 2:
  var s=j*2-1
  if not yu:
   var braid=K.mount(body,"c_tail",Vector3(s*.12,.41,.17))
   braid.scale.x=s
   locks.append(braid)
  var upper=K.mount(body,"c_plain" if not yu and j==0 else key+"_upper")
  var hand=K.mount(body,key+"_mitt")
  hand.scale.x=s
  arms.append([upper,K.mount(body,key+"_lower"),hand])
  legs.append([K.mount(root,key+"_thigh"),K.mount(root,key+"_shin"),K.mount(root,key+"_boot")])
 # Small ambient contact patch, also present in districts with sun shadows disabled.
 shade=MeshInstance3D.new()
 shade.mesh=PlaneMesh.new()
 shade.mesh.size=Vector2(.89,.71)
 shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=StandardMaterial3D.new()
 var tex=GradientTexture2D.new()
 tex.gradient=Gradient.new()
 tex.gradient.colors=PackedColorArray([Color(.035,.047,.061,.36),Color(.035,.047,.061,0)])
 tex.fill=GradientTexture2D.FILL_RADIAL
 tex.fill_from=Vector2(.5,.5)
 tex.fill_to=Vector2(1.,.5)
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.albedo_texture=tex
 mat.render_priority=115
 shade.material_override=mat
 root.add_child(shade)
 if yu:
  _build_rifle_prop()
 else:
  _build_ration_prop()

func _build_rifle_prop():
 # Mount the REAL Sculta Type 38 Rifle mesh split off the Kettenkrad rack (matching toon shading & ink outline!).
 rifle_node=Node3D.new()
 rifle_node.name="Arisaka38"
 body.add_child(rifle_node)
 var rmesh=K.mount(rifle_node,"rifle_hand")
 rmesh.name="RifleMesh"
 flash_node=MeshInstance3D.new()
 var fm=SphereMesh.new()
 fm.radius=.068
 fm.height=.22
 flash_node.mesh=fm
 flash_node.position=Vector3(0.,.035,.91)
 flash_node.rotation.x=PI*.5
 var fmat=StandardMaterial3D.new()
 fmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 fmat.albedo_color=Color(1.,.90,.55)
 fmat.emission_enabled=true
 fmat.emission=Color(1.,.78,.32)
 fmat.emission_energy_multiplier=4.5
 flash_node.material_override=fmat
 flash_node.visible=false
 rifle_node.add_child(flash_node)
 muzzle_light=OmniLight3D.new()
 muzzle_light.position=Vector3(0.,.06,.94)
 muzzle_light.light_color=Color(1.,.80,.42)
 muzzle_light.light_energy=0.
 muzzle_light.omni_range=7.5
 muzzle_light.visible=false
 rifle_node.add_child(muzzle_light)
 rifle_node.visible=false

func muzzle_world_pos()->Vector3:
 if rifle_node and rifle_node.visible:
  return rifle_node.to_global(Vector3(0.,.035,.90))
 return root.position+Vector3.UP*1.35

func _build_ration_prop():
 # Physical 3D ration prop attached to Chito's right hand during pickup animation!
 hand_ration=load("res://props/Rations.glb").instantiate()
 hand_ration.scale=Vector3.ONE*.85
 hand_ration.position=Vector3(0.,-.04,.06)
 hand_ration.visible=false
 arms[0][2].add_child(hand_ration)

func trigger_pickup(yaw_rad):
 pickup_t=0.
 pickup_yaw=yaw_rad

func trigger_grab_rifle(yaw_rad):
 grab_t=0.
 grab_yaw=yaw_rad

func trigger_fire():
 recoil=1.
 muzzle_t=.068
 bolt_t=-.20 # Bolt-cycle animation kicks in 0.20s after shot!

func trigger_reload():
 reload_t=0.
 bolt_t=-1.

func add_sway(dx:float,dy:float):
 sway_x=clampf(sway_x+dx*.42,-.048,.048)
 sway_y=clampf(sway_y+dy*.38,-.036,.036)

func trigger_cheer(dur=2.0):
 cheer_t=maxf(cheer_t,dur)

func reset(p,yaw):
 motion=preload("res://motion22.gd").new()
 step_foot=0
 root.position=p
 root.rotation=Vector3(0,yaw,0)
 phase=.24 if yu else .83
 blend=0.
 sprint=0.
 turn=0.
 air=0.
 landing=0.
 prev_y=p.y
 vy=0.
 peak_fall=0.
 jump_kick=0.
 land_time=9.
 land_dur=.35
 land_power=0.
 land_crouch=0.
 was_grounded=true
 last_speed=0.
 glance=0.
 rest=0.
 warm=0.
 adjust_pose=0.
 point=0.
 wave_back=0.
 pack_swing=0.
 parcel=0.
 lean=0.
 freeze=0.
 stand=1.
 watch=0.
 interest_pitch=0.
 has_rifle=false
 carry_w=0.
 grab_t=-1.
 grab_yaw=yaw
 aim_w=0.
 aim_pitch=0.
 aim_yaw=yaw
 recoil=0.
 muzzle_t=0.
 bolt_t=-1.
 reload_t=-1.
 sway_x=0.
 sway_y=0.
 pickup_t=-1.
 pickup_yaw=yaw
 sky_gaze=0.
 cheer_t=0.
 crouch_w=0.
 sit_w=0.
 if rifle_node:rifle_node.visible=false
 if flash_node:flash_node.visible=false
 if muzzle_light:muzzle_light.visible=false
 if hand_ration:hand_ration.visible=false
 floor_heights.fill(0.)
 slope.fill(0.)

func trigger_jump():
 jump_kick=1.
 land_power=0.
 land_time=9.
 land_crouch=0.
 peak_fall=0.

func trigger_land(impact_speed):
 land_power=clampf((impact_speed-2.5)/12.,.20,.85)
 land_dur=lerpf(.24,.46,land_power)
 land_time=0.
 landing=maxf(landing,.30+.55*land_power)
 step=true
 step_foot=0

func link(mesh,a,b,length,up=false):
 var d=b-a
 # Derive the upright sleeve frame without the singular twist at -Y.
 var basis=Basis(Quaternion(Vector3.DOWN,d.normalized()))
 if up:basis=basis*Basis(Vector3.RIGHT,PI)
 mesh.transform=Transform3D(basis.scaled_local(Vector3(1.,d.length()/length,1.)),a)

func leg(scene,j,dt,hip,grounded):
 var s=j*2-1
 var cycle=fposmod(phase+j*.5,1.)
 # Flat contact is driven by distance. Enter and leave swing at -stride,
 # so a planted boot has zero world speed at both ends of support.
 # Yuuri walks with a lazier stance and runs with a longer bounding lope.
 var stance=lerpf(.522 if yu else .505,.245 if yu else .273,sprint)
 var swing=clampf((cycle-stance)/(1.-stance),0.,1.)
 var arc=sin(PI*swing)
 var reach=stride*stance*.5
 var forward=reach-cycle*stride
 if cycle>stance:
  var drive_bias=.08 if yu else .04
  forward=reach*(2.*smoothstep(0.,1.,swing)-1.)-stride*(1.-stance)*swing*(1.-swing)*(1.-2.*swing+drive_bias*sprint)
 # Add a real rear heel-kick during running swing so legs fold naturally instead of marching stiffly.
 var kick_phase=sin(PI*smoothstep(.04,.58,swing))
 var lift_base=lerpf(.104 if yu else .088,.315 if yu else .278,sprint)
 var lift=arc*arc*lift_base*(1.+.55*cos(PI*swing))+kick_phase*kick_phase*(.125 if yu else .105)*sprint
 # Roll off the toe, tuck the heel, then extend to a light heel strike.
 var toe=lerpf(.34 if yu else .39,.66 if yu else .62,sprint)
 var roll=toe*smoothstep(stance-.108,stance,cycle)*(1.-smoothstep(.08,.61,swing))
 roll+=(.42+(.52 if yu else .46)*sprint)*sin(PI*smoothstep(0.,.62,swing))
 roll-=(.26 if yu else .22)*(smoothstep(.61,.91,swing)+1.-smoothstep(0.,.092,cycle))
 var stance_w=(.136-.024*blend) if yu else (.116-.036*blend)
 stance_w+=.038*land_crouch*land_power+.045*crouch_w+.048*sit_w
 var stand_z=s*(.052 if yu else .038)+s*.045*land_crouch*land_power
 var foot=Vector3(s*stance_w,0.,lerpf(stand_z,forward,blend*(1.-.45*land_crouch)))
 if sit_w>.001:
  foot=foot.lerp(Vector3(s*.185,0.,.44+.03*s),sit_w)
 var rise_air=clampf(vy/6.5,0.,1.)
 var fall_air=clampf(-vy/10.,0.,1.)
 var air_z=lerpf(.165*s-.06,-.06*s-.05,fall_air)+(.14*s if j==1 else -.18*s)*rise_air
 foot.z=lerpf(foot.z,air_z,air)
 roll*=blend*(1.-.7*land_crouch)*(1.-sit_w)
 lift*=blend*(1.-.85*land_crouch)*(1.-sit_w)
 if motion.stop>.0:
  var pose=motion.shoe(j,foot,roll)
  foot=pose[0]
  roll=pose[1]
  lift=lerpf(lift,pose[2],motion.stop)
 roll+=motion.stretch*.23
 # Shift the ankle around the sole contact point, including the boot yaw.
 var boot_yaw=s*(.135 if yu else .056)
 var sole=Vector3(0,-.11,.143 if roll>=0. else -.083)
 var pivot=(sole-sole.rotated(Vector3.RIGHT,roll)).rotated(Vector3.UP,boot_yaw)
 pivot*=blend*(1.-motion.stop)*(1.-air)*(1.-smoothstep(.0,.38,swing)* (1.-smoothstep(.63,1.,swing)))
 foot.x+=pivot.x
 foot.z+=pivot.z
 var sample=scene.floor_at(root.transform*foot,.48,.62) if grounded else {}
 var target=0.
 var angle=0.
 if sample and absf(sample.position.y-root.position.y)<.35:
  target=sample.position.y-root.position.y
  angle=atan2(sample.normal.dot(root.basis.z),sample.normal.y)
 floor_heights[j]=move_toward(floor_heights[j],target,dt*2.7)
 slope[j]=move_toward(slope[j],angle,dt*4.)
 roll+=slope[j]+air*(.42*fall_air-.32*rise_air+.12)
 var tuck=(.082 if yu else .068)*arc*arc*blend*(1.-swing)*(1.-motion.stop)
 var tiptoe=maxf(0.,sin(roll-slope[j])*.143)*(1.-blend*(1.-motion.stop))
 var air_lift=(.11+.15*rise_air*(1. if j==1 else .35)-.05*fall_air)*air
 foot.y=floor_heights[j]+.11+lift+air_lift+pivot.y+tuck+tiptoe
 var pelvic=cos(TAU*(phase-.025))*blend*(1.-motion.stop)
 var hip_drop=(.014 if yu else .009)+( .010 if yu else .007)*sprint
 var start=hip+Vector3(.101*s,-hip_drop*s*sin(TAU*phase)*blend,-(.031 if yu else .024)*s*pelvic)
 var v=foot-start
 var reserve=pow(.35+(.027 if yu else 0.),2)-v.length_squared()*.25
 # Ease into extension rather than snapping the knee straight.
 var bend=sqrt(.00088+.5*(reserve+sqrt(reserve*reserve+.000022)))
 # Separate relaxed stance from the bent support leg in a stride.
 var relaxed=.042+.009*s*weight+clampf(floor_heights[j],-.02,.05)*.7
 bend=lerpf(bend,relaxed,stand*(1.-motion.stop)*(1.-crouch_w)*(1.-sit_w))
 var knee_out=s*((.072 if yu else .042)+.11*land_crouch*land_power+.095*crouch_w+.065*sit_w)
 var knee=start+v*.5+Vector3(knee_out,0,1).slide(v.normalized()).normalized()*bend
 var parts=legs[j]
 link(parts[0],start,knee,.35)
 link(parts[1],knee,foot,.334)
 parts[2].position=foot
 parts[2].rotation=Vector3(lerpf(roll,-.48,sit_w),boot_yaw,0)

func arm(j,t,adjust):
 var s=j*2-1
 var a=arms[j]
 var cycle=(phase+j*.5)*TAU
 var lag=(.22 if yu else .14)+(.26 if yu else .20)*sprint
 var wave=cos(cycle-lag)*blend
 var trailing=sin(cycle-(.46 if yu else .36))*blend
 # Chito runs with compact, bent elbows pumping neatly; Yuuri swings wider and looser.
 var swing_walk=.54 if yu else .34
 var swing_run=.58 if yu else .46
 var reach=(-.025 if yu else -.048)-(.09 if yu else .12)*blend-(.11 if yu else .19)*sprint-wave*(swing_walk+swing_run*sprint)+.038*sin(t*(1.85 if yu else 2.25)+j)
 # Dynamic elbow flexion: folds tighter on forward drive, relaxes on backswing.
 var flex_walk=.09 if yu else .21
 var flex_run=.76 if yu else 1.12
 var bend=(.11 if yu else .15)+flex_walk*blend+flex_run*sprint+(.12+(.28 if yu else .36)*sprint)*maxf(0.,-wave)-(.08+.18*sprint)*maxf(0.,wave)+(.15 if yu else .10)*trailing
 if yu:
  reach-=.065*trailing
 var fall_open=air*(.52+.38*clampf(peak_fall/12.,0.,1.))
 var open=(.135 if yu else .055)+fall_open+.24*land_crouch*land_power
 reach+=.22*jump_kick-.14*air*clampf(-vy/10.,0.,1.)+.16*land_crouch*land_power
 bend+=.18*jump_kick+.20*air+.18*land_crouch
 if yu:
  open+=(.145+.095*sprint)*blend+.68*adjust+.05*maxf(0.,wave)*sprint
  reach+=.28*adjust
  if j==1:
   reach=lerpf(reach,1.16,point)
   bend=lerpf(bend,.24,point)
 else:
  open+=.045*sprint+.04*maxf(0.,wave)*sprint
  if j==1:
   reach+=.77*adjust
   bend+=1.79*adjust
 var brace=motion.brace
 reach=lerpf(reach,.31+.31*s*motion.wobble,brace)
 bend=lerpf(bend,.36,brace)
 open=lerpf(open,(1.12 if yu else .86)-s*.34*motion.wobble,brace)
 open=lerpf(open,2.51+motion.shoulder*.14*s,motion.stretch)
 reach=lerpf(reach,.13,motion.stretch)
 bend=lerpf(bend,.14,motion.stretch)
 # Add shoulder protraction/elevation and natural inward cross-body arm drive during running.
 var shoulder=Vector3(.177*s,.329+(.012+.016*sprint)*trailing,.003-(.014+.018*sprint)*wave)
 var elbow_flare=s*(.085 if yu else .058)+s*.032*sprint*maxf(0.,wave)
 var elbow=shoulder+Vector3(elbow_flare,-.217,0).rotated(Vector3.RIGHT,-reach).rotated(Vector3.BACK,s*open)
 var cross_in=-s*(.038 if yu else .074)*sprint*maxf(0.,-wave)*(1.-brace)*(1.-motion.stretch)
 var hand=elbow+Vector3(.01*s+cross_in,-.242,0).rotated(Vector3.RIGHT,-reach-bend).rotated(Vector3.BACK,s*open)
 if not yu and j==1:hand.x-=.124*adjust
 # Chito warms her hands against her collar. Yuuri offers a mitten to catch flakes.
 if yu and j==1:
  var palm=Vector3(.24,.374+.027*sin(t*2.4),.339)
  var loaded=Vector3(.218,.223,.271)
  hand=hand.lerp(palm,warm).lerp(loaded,parcel)
  hand=hand.lerp(Vector3(.39+.054*sin(t*8.),.708,.168),wave_back)
 elif not yu:
  hand=hand.lerp(Vector3(s*(.061+.009*cos(t*9.)),.417+.017*sin(t*7.+j),.254),warm)
 hand=motion.pose_hand(j,hand)
 var custom=maxf(motion.cuff,maxf(motion.hat,motion.laugh) if j==1 else motion.reply)
 var action_ik=0.
 if yu and crouch_w>.005:
  # Curious squat-inspect pose: right hand reaches down & pokes gently, left hand rests on knee!
  var cr_h=Vector3(.13+.025*sin(t*3.1),-.04+.035*cos(t*2.6),.34) if j==1 else Vector3(-.18,.03,.23)
  hand=hand.lerp(cr_h,crouch_w)
  action_ik=maxf(action_ik,crouch_w)
 if yu and sit_w>.005:
  # Relaxed seated pose: both hands braced comfortably beside/behind hips on the ground!
  var sit_h=Vector3(s*.25,-.17,-.11+.015*sin(t*1.2+j))
  hand=hand.lerp(sit_h,sit_w)
  action_ik=maxf(action_ik,sit_w)
 if not yu and pickup_t>=0.:
  var bend_w=smoothstep(0.,.36,pickup_t)*(1.-smoothstep(.54,.96,pickup_t))
  var hold_w=smoothstep(.46,.80,pickup_t)*(1.-smoothstep(1.12,1.42,pickup_t))
  var stow_w=smoothstep(1.06,1.26,pickup_t)*(1.-smoothstep(1.30,1.46,pickup_t))
  var pk_w=maxf(bend_w,maxf(hold_w,stow_w))
  if pk_w>.001:
   var target_h=hand
   if j==0:
    var reach_dn=Vector3(-.08,-.10,.34)
    var lift_up=Vector3(-.05,.35,.32)
    var pack_pt=Vector3(-.18,.15,-.04)
    target_h=hand.lerp(reach_dn,bend_w).lerp(lift_up,hold_w).lerp(pack_pt,stow_w)
   else:
    var brace_l=Vector3(.16,.07,.22)
    var cup_l=Vector3(.08,.31,.29)
    target_h=hand.lerp(brace_l,bend_w*.85).lerp(cup_l,hold_w*.9)
   hand=hand.lerp(target_h,clampf(pk_w,0.,1.))
   action_ik=maxf(action_ik,pk_w)
 if yu and (carry_w>.01 or aim_w>.01 or grab_t>=0.):
  # Yuuri's Type 38 rifle IK: casual carry -> smooth cheek-weld aim with mouse inertia,
  # subtle breathing sway, post-shot bolt-cycle pull, and 5-round stripper-clip reload!
  var walk_bob_h=.018*sin(phase*TAU*2.)*blend
  var carry_r=Vector3(-.17,.22+walk_bob_h,.20)
  var carry_l=Vector3(.13,.29+walk_bob_h,.37)
  var pivot_sh=Vector3(-.08,.44,.05)
  var kick=recoil*.072
  var br_x=sin(t*1.55)*.0045*(1.+.8*blend)
  var br_y=cos(t*2.45)*.0052*(1.+.8*blend)
  var aim_rot=Basis(Vector3.RIGHT,-aim_pitch-recoil*.17+sway_y+br_y)*Basis(Vector3.UP,-sway_x+br_x)
  var aim_r=pivot_sh+aim_rot*(Vector3(-.065,.025,.165-kick))
  var aim_l=pivot_sh+aim_rot*(Vector3(-.005,.010,.475-kick))
  var rifle_r=carry_r.lerp(aim_r,aim_w)
  var rifle_l=carry_l.lerp(aim_l,aim_w)
  var rw=maxf(carry_w,aim_w)
  # Separate hand override for bolt-cycle & stripper-clip reload while left hand cradles the rifle steadily!
  var hand_r=rifle_r
  var hand_l=rifle_l
  var rifle_roll=0.
  if reload_t>=0.:
   var tilt_w=smoothstep(0.,.22,reload_t)*(1.-smoothstep(1.18,1.44,reload_t))
   rifle_roll=.48*tilt_w
   rifle_r=rifle_r.lerp(Vector3(-.12,.34,.22),tilt_w*.75)
   rifle_l=rifle_l.lerp(Vector3(.08,.38,.44),tilt_w*.75)
   hand_l=rifle_l
   # Right hand: open bolt -> dip to ammo pouch -> feed clip into breech -> slam bolt forward!
   var open_w=smoothstep(.10,.26,reload_t)*(1.-smoothstep(.32,.46,reload_t))
   var pouch_w=smoothstep(.38,.58,reload_t)*(1.-smoothstep(.64,.82,reload_t))
   var feed_w=smoothstep(.76,.92,reload_t)*(1.-smoothstep(1.06,1.20,reload_t))
   var close_w=smoothstep(1.14,1.28,reload_t)*(1.-smoothstep(1.32,1.44,reload_t))
   hand_r=rifle_r.lerp(rifle_r+Vector3(-.08,.07,-.06),open_w).lerp(Vector3(-.22,.14,.06),pouch_w).lerp(rifle_r+Vector3(-.01,.09,.10),feed_w).lerp(rifle_r+Vector3(-.07,.06,.03),close_w)
  elif bolt_t>=0.:
   # Authentic Type 38 bolt cycle: right hand lifts bolt, pulls back (ejects brass!), pushes forward!
   var lift_w=smoothstep(0.,.10,bolt_t)*(1.-smoothstep(.42,.54,bolt_t))
   var pull_w=smoothstep(.12,.26,bolt_t)*(1.-smoothstep(.30,.44,bolt_t))
   rifle_roll=.16*lift_w
   hand_r=rifle_r+Vector3(-.07*lift_w,.055*lift_w,-.095*pull_w)
  if grab_t>=0.:
   var gw=smoothstep(0.,.25,grab_t)*(1.-smoothstep(.45,.72,grab_t))
   rifle_r=rifle_r.lerp(Vector3(-.10,.48,.42),gw)
   rifle_l=rifle_l.lerp(Vector3(.08,.42,.38),gw*.7)
   hand_r=rifle_r
   hand_l=rifle_l
   rw=maxf(rw,gw)
  _grip_r=rifle_r
  _grip_l=rifle_l
  hand=hand.lerp(hand_r if j==0 else hand_l,rw)
  action_ik=maxf(action_ik,rw)
  if j==1 and rifle_node:
   rifle_node.set_meta("roll",rifle_roll)
 if (yu and (j==1 or action_ik>.01)) or not yu:
  var v=hand-shoulder
  var pole_dir=Vector3(s*(.64 if yu else .55),-1.,-.26)
  if yu and (carry_w>.05 or aim_w>.05):
   pole_dir=Vector3(-.46,-.84,-.20) if j==0 else Vector3(.22,-1.,-.12)
  var pole=pole_dir.slide(v.normalized()).normalized()
  var bent=shoulder+v*.5+pole*sqrt(maxf(.0004,.239*.239-v.length_squared()*.25))
  elbow=elbow.lerp(bent,maxf(action_ik,maxf(custom,maxf(warm,maxf(wave_back,parcel)))))
 link(a[0],shoulder,elbow,.221,true)
 link(a[1],elbow,hand,.219,true)
 a[2].position=hand
 var wrist_lag=(.16 if yu else .09)*trailing
 a[2].rotation=Vector3(-reach-bend-wrist_lag,s*(.28 if yu else .18)+cross_in*2.2,s*open)
 if not yu or j==1:
  a[2].rotation.x=lerp_angle(a[2].rotation.x,-1.74 if yu else -2.44,warm)
  a[2].rotation.x=lerp_angle(a[2].rotation.x,-2.94,wave_back)
  a[2].rotation.x=lerp_angle(a[2].rotation.x,-.42,parcel)
 if yu and (carry_w>.01 or aim_w>.01):
  var rw2=maxf(carry_w,aim_w)
  a[2].rotation.x=lerp_angle(a[2].rotation.x,-1.55-aim_pitch*aim_w,rw2)
  a[2].rotation.y=lerp_angle(a[2].rotation.y,0.,rw2)
 if custom>.0:
  a[2].rotation.x=lerp_angle(a[2].rotation.x,-1.81 if motion.cuff>0. else -2.69,custom)
  a[2].rotation.z=lerpf(a[2].rotation.z,-.38*s,custom)
 if yu and j==1 and rifle_node:
  rifle_node.visible=has_rifle and maxf(carry_w,aim_w)>.10
  if rifle_node.visible:
   var rdir=(_grip_l-_grip_r).normalized()
   var r_up=Vector3.UP.slide(rdir).normalized()
   var r_right=r_up.cross(rdir).normalized()
   var rb=Basis(r_right,r_up,rdir)
   var r_roll=float(rifle_node.get_meta("roll",0.))
   if absf(r_roll)>.001:rb=rb*Basis(Vector3.BACK,r_roll)
   rifle_node.transform=Transform3D(rb,_grip_r+rdir*.05)
   if flash_node:
    flash_node.visible=muzzle_t>0.
    if flash_node.visible:
     var sc=.78+muzzle_t*10.
     flash_node.scale=Vector3(sc,sc,sc*1.45)
   if muzzle_light:
    muzzle_light.visible=muzzle_t>0.
    muzzle_light.light_energy=clampf(muzzle_t*72.,0.,4.5)
 if not yu and j==0 and hand_ration:
  hand_ration.visible=pickup_t>=.40 and pickup_t<=1.24
 if not yu:
  var hair=locks[j]
  hair.position.x=s*.119+.075*sin(head.rotation.y)
  hair.position.z=.178-.019*stand-.017*s*sin(head.rotation.y)
  hair.rotation.x=.016+.047*cos(t*2.3+j)-(.24+.22*sprint)*blend*(.6+.4*sin(phase*TAU*2.))-.38*air*clampf(-vy/10.,0.,1.)+.28*land_crouch*land_power
  hair.rotation.z=s*.04+.08*sin(2.4*t+j)+(.14+.10*sprint)*wave-.08*turn+.26*motion.wobble+s*.18*air*clampf(-vy/10.,0.,1.)
  hair.rotation.x+=.22*motion.dip-.16*motion.bounce


func tick(scene,p,buddy,dt,t,grounded):
 var d=p-root.position
 vy=(p.y-prev_y)/maxf(dt,.0001)
 prev_y=p.y
 d.y=0.
 var speed=d.length()/maxf(dt,.0001)
 root.position=p
 var smooth=1.-exp(-dt*12.)
 if pickup_t>=0.:
  pickup_t+=dt
  if pickup_t>1.48:pickup_t=-1.
 if grab_t>=0.:
  grab_t+=dt
  if grab_t>.74:grab_t=-1.
 carry_w=move_toward(carry_w,1. if yu and has_rifle else 0.,dt*6.5)
 recoil=move_toward(recoil,0.,dt*5.8)
 muzzle_t=maxf(0.,muzzle_t-dt)
 if bolt_t>-1.:
  bolt_t+=dt
  if bolt_t>.56:bolt_t=-1.
 if reload_t>=0.:
  reload_t+=dt
  if reload_t>1.46:reload_t=-1.
 sway_x=lerpf(sway_x,0.,1.-exp(-dt*10.))
 sway_y=lerpf(sway_y,0.,1.-exp(-dt*10.))
 cheer_t=maxf(0.,cheer_t-dt)
 var st=scene.h.story
 sky_gaze=lerpf(sky_gaze,st.sky_gaze if st else 0.,1.-exp(-dt*5.))
 var is_player_ctrl=(yu and scene.control_yuuri) or (not yu and not scene.control_yuuri)
 var inspecting=yu and not scene.control_yuuri and scene.h.journey and scene.h.journey.wait>0.
 var free_pose_ok=yu and not scene.control_yuuri and grounded and speed<.16 and scene.brain.waiting>.15 and not scene.brain.recall and scene.brain.stand_wait<=0.
 crouch_w=move_toward(crouch_w,1. if free_pose_ok and scene.brain.act=="crouch" else 0.,dt*3.8)
 sit_w=move_toward(sit_w,1. if free_pose_ok and scene.brain.act=="sit" else 0.,dt*(2.6 if free_pose_ok and scene.brain.act=="sit" else 4.2))
 var joint_look=scene.brain.watching and not yu and not scene.control_yuuri and speed<.18
 var looking=(yu or joint_look) and not scene.control_yuuri and scene.brain.gaze!=null
 watch=move_toward(watch,1. if looking else 0.,dt*4.5)
 point=move_toward(point,1. if inspecting or (yu and not scene.control_yuuri and scene.brain.pointing) else 0.,dt*4.)
 if not yu and pickup_t>=0.:
  root.rotation.y=rotate_toward(root.rotation.y,pickup_yaw,dt*10.)
  turn=lerpf(turn,0.,smooth)
 elif yu and grab_t>=0.:
  root.rotation.y=rotate_toward(root.rotation.y,grab_yaw,dt*10.)
  turn=lerpf(turn,0.,smooth)
 elif yu and aim_w>.15:
  root.rotation.y=rotate_toward(root.rotation.y,aim_yaw,dt*18.)
  turn=lerpf(turn,0.,smooth)
 elif looking and speed<.18 and yu:
  var toward=scene.brain.gaze-p
  root.rotation.y=rotate_toward(root.rotation.y,atan2(toward.x,toward.z),dt*4.35)
  turn=lerpf(turn,0.,smooth)
 elif inspecting:
  var toward=scene.h.journey.interest.pos-p
  root.rotation.y=rotate_toward(root.rotation.y,atan2(toward.x,toward.z),dt*5.)
 elif not is_player_ctrl and speed<.18:
  var leader_yaw=scene.yuuri.root.rotation.y if scene.control_yuuri else scene.chito.root.rotation.y
  var near=buddy-p
  var aim=lerp_angle(leader_yaw,atan2(near.x,near.z),.72 if scene.control_yuuri else .39)
  root.rotation.y=rotate_toward(root.rotation.y,aim,dt*3.2)
  turn=lerpf(turn,0.,smooth)
 elif speed>.10:
  var travel=d
  if not is_player_ctrl and not scene.brain.busy() and scene.pace<.18 and not (scene.h.journey and scene.h.journey.interest):travel=(buddy-p).slide(Vector3.UP)
  var change=angle_difference(root.rotation.y,atan2(travel.x,travel.z))
  turn=lerpf(turn,clampf(change,-1.,1.),smooth)
  var rate=lerpf(10.,16.5,smoothstep(.62,2.35,absf(change)))
  root.rotation.y+=clampf(change,-dt*rate,dt*rate)
 else:turn=lerpf(turn,0.,smooth)
 if not grounded:
  peak_fall=maxf(peak_fall,-vy)
  if was_grounded and vy>2.2:trigger_jump()
 elif not was_grounded and (air>.10 or peak_fall>2.8):
  if land_time>.1:trigger_land(maxf(peak_fall,air*5.5))
  peak_fall=0.
 else:
  peak_fall=0.
 was_grounded=grounded
 jump_kick=move_toward(jump_kick,0.,dt*3.8)
 land_time+=dt
 if land_time<land_dur and land_power>0.:
  var down=smoothstep(0.,land_dur*.24,land_time)
  var up=1.-smoothstep(land_dur*.28,land_dur,land_time)
  land_crouch=down*up
 else:
  land_crouch=0.
 if grounded and air>.12:landing=maxf(landing,air)
 landing=move_toward(landing,0.,dt*3.4)
 air=move_toward(air,0. if grounded else 1.,dt*(11. if not grounded else 9.))
 var acceleration=clampf((speed-last_speed)*9.,-19.,18.)
 lean=lerpf(lean,acceleration*.0018,smooth)
 pack_swing=lerpf(pack_swing,lean,1.-exp(-dt*7.))
 last_speed=lerpf(last_speed,speed,smooth)
 blend=move_toward(blend,smoothstep(.06,1.48,last_speed)*(1.-air),dt*5.8)
 sprint=lerpf(sprint,smoothstep(2.42,4.28,last_speed)*blend,smooth)
 # Distinct natural cadences: Yuuri takes ~21% longer, lazier strides than Chito.
 stride=(1.39+.96*sprint) if not yu else (1.68+1.16*sprint)*(1.+.04*sin(t*1.15))
 var prev=floor(phase*2.)
 phase=fposmod(phase+d.length()*(1.-air)/stride,1.)
 step=prev!=floor(phase*2.) and grounded and blend>.3
 rest=rest+dt if speed<.12 and grounded else 0.
 var airsys=scene.h.city.air
 var cold=airsys.frost*(1.-airsys.shelter)
 freeze=lerpf(freeze,cold,1.-exp(-dt*2.))
 var takes=yu and scene.h.journey and scene.h.journey.carrying!=null
 parcel=move_toward(parcel,float(takes),dt*5.)
 var occupied=inspecting or looking or takes or (yu and (has_rifle or grab_t>=0. or (scene.h.journey and scene.h.journey.interest!=null)))
 motion.update(self,scene,speed,buddy,dt,grounded,occupied)
 step_foot=0 if phase<.5 else 1
 if motion.stop>.06:
  step=motion.contact>=0
  if step:step_foot=motion.contact
 var relaxed=grounded and not occupied and rest>.7 and motion.laugh<.02 and motion.hat<.02 and motion.stretch<.02 and motion.cuff<.02 and motion.reply<.02
 var cycle=fposmod(rest,19.7 if yu else 17.3)
 var start=6.91 if yu else 3.1
 var pose=smoothstep(start,start+.93,cycle)*(1.-smoothstep(start+2.4,start+3.36,cycle))
 warm=move_toward(warm,pose*freeze if relaxed else 0.,dt*4.2)
 var greeting=1. if yu and (scene.brain.wave or cheer_t>0.) else 0.
 if inspecting:
  var left=scene.h.journey.wait
  greeting=smoothstep(2.7,3.37,left)*(1.-smoothstep(4.38,4.98,left))
 wave_back=move_toward(wave_back,greeting,dt*5.)
 speech=scene.h.city.trip.speaking(1 if yu else 0)
 if st:speech=maxf(speech,st.speaking(1 if yu else 0))
 var beat=phase*TAU
 var idle=1.-blend
 var breathe=sin(t*(1.99 if yu else 2.38)+(1.35 if yu else 0.))
 stand=lerpf(stand,(1.-smoothstep(.0,.97,blend))*(1.-air)*(1.-landing),1.-exp(-dt*17.))
 weight=lerpf(weight,sin(t*.68+(2.7 if yu else .31)),1.-exp(-dt*3.2))
 var sway=(.68*weight+.22*sin(t*1.29+.54))*idle
 # Keep the neck over the pelvis through the entire stride. The loaded
 # leg compresses after touchdown, the free hip rises on push-off.
 var support=beat*2.-1.65
 var beat_y=lerpf(-cos(beat*2.-.31),-cos(support),sprint)
 var walk_bob=(-.026 if yu else -.019)*cos(beat*2.-.31)-(.008 if yu else .004)*sin(beat*2.)
 var run_bob=(-.058 if yu else -.046)*cos(support)+(.012 if yu else .009)*sin(support*2.)
 var bob=lerpf(walk_bob,run_bob,sprint)*blend
 var pk_crouch=smoothstep(0.,.36,pickup_t)*(1.-smoothstep(.54,.96,pickup_t)) if not yu and pickup_t>=0. else 0.
 var height=(.857 if yu else .807)+.002*breathe+bob-(.032 if yu else .028)*blend-(.038 if yu else .044)*sprint+.035*jump_kick-land_crouch*(.09+.13*land_power)-.035*landing*(1.-land_crouch)-pk_crouch*.24-crouch_w*.29-sit_w*.55
 var transfer=sin(beat+.11+.56*sprint)*blend
 var lat_shift=(.046-.014*sprint) if yu else (.027-.014*sprint)
 var hip=Vector3(.02*sway-lat_shift*transfer,height,.006*stand+.025*land_crouch*land_power+.06*pk_crouch+.05*crouch_w-.07*sit_w)
 # Subtle neck counter-poise while running keeps head naturally upright without rigid stiffness.
 head.position=Vector3(0,(.643 if yu else .618)-.23*bob,-.006-.014*sprint)
 body.position=hip
 var trunk=-.012+.006*breathe+lean+freeze*.006+warm*(.02 if yu else .078)-.07*jump_kick+.08*air*clampf(-vy/11.,0.,1.)+land_crouch*(.11+.20*land_power)+landing*.06*(1.-land_crouch)+pk_crouch*.56+aim_w*.07+crouch_w*.34-sit_w*.11
 trunk+=blend*((.018 if yu else .028)+(.052 if yu else .062)*sprint+(.018 if yu else .014)*sin(support-.31))
 var twist=(.135+.095*sprint) if yu else (.095+.082*sprint)
 var roll_body=(.056+.028*sprint) if yu else (.028+.022*sprint)
 body.rotation=Vector3(trunk,-twist*cos(beat-.24)*blend+.03*sway+(aim_w*.26 if yu else 0.),
   -.032*sway+roll_body*transfer-(.105 if yu else .084)*turn)
 bag.scale=Vector3.ONE
 hem.scale.y=1.
 bag.rotation.x=.033+(.065+.048*sprint)*blend*(1.+sin(beat*2.-.8-sprint))+pack_swing*1.7-.18*air*clampf(-vy/10.,0.,1.)+.26*land_crouch*land_power
 bag.position=Vector3(0,.234-(.016+.014*sprint)*blend*sin(beat*2.-.76-sprint)-.032*pack_swing+.025*air*clampf(-vy/10.,0.,1.)-.032*land_crouch*land_power,-.179-.01*blend)
 bag.rotation.z=-body.rotation.z*.74
 hip=motion.torso(self)
 hem.position=hip+Vector3(0,.018*sprint+.028*air,.042*blend)
 hem.rotation=Vector3(.095*motion.dip-(.13+.06*sprint)*blend-.055*beat_y*blend-.24*air*clampf(-vy/10.,0.,1.)+.22*land_crouch*land_power,(.15 if yu else .122)*cos(beat-.16)*blend,-(.042 if yu else .028)*transfer-.012*turn)
 hem.scale.z=1.+.085*blend+.15*sprint+.18*air+.12*land_crouch
 var local=root.basis.inverse()*(buddy-p)
 var check=smoothstep(.0,.6,cos(t*.82+(.36 if yu else 2.84)))*idle
 if not yu and idle>.6 and (scene.brain.wave or scene.brain.pointing) and local.z>0.:check=1.
 var exchange=scene.brain.exchange
 if exchange>0. and not looking:
  var delay=.0 if yu else .42
  var response=motion.pulse(1.56-exchange-delay,.0,.29,.63,1.09)
  check=maxf(check,response)
 var target=clampf(atan2(local.x,local.z),-.76,.76)
 var wander=(.19*sin(t*.95)+.09*cos(t*1.63))*blend*(1.-.45*sprint) if yu else .08*sin(t*1.4)
 if not looking:glance=lerpf(glance,(target*check+wander+turn*.3),dt*4.8)
 var pitch=0.
 if looking:
  var aim=root.basis.inverse()*(scene.brain.gaze-p-Vector3.UP*1.49)
  var angle=atan2(aim.x,aim.z)
  if joint_look:body.rotation.y+=.22*clampf(angle,-1.,1.)*watch
  var limit=.95 if joint_look else .71
  glance=lerp_angle(glance,clampf(angle,-limit,limit),smooth*watch)
  pitch=clampf(-atan2(aim.y,Vector2(aim.x,aim.z).length()),-.41,.34)
 interest_pitch=lerpf(interest_pitch,pitch,dt*6.)
 var age=fposmod(rest+(2. if yu else 0.),13.6 if yu else 15.6)
 var wanted=smoothstep(3.7,4.56,age)*(1.-smoothstep(5.,5.92,age))
 if yu and motion.react<3.55:wanted=0.
 adjust_pose=move_toward(adjust_pose,wanted*(1.-warm) if relaxed else 0.,dt*4.5)
 var adjust=adjust_pose*(1.-warm)*(1.-motion.reply)
 glance=lerp_angle(glance,target,clampf(dt*(speech*4.+wave_back*8.),0.,1.))
 head.rotation=Vector3(-.84*body.rotation.x+.012*breathe-.026+(.022 if yu else .016)*blend*sin(support-.35)+adjust*(-.24 if yu else .11),
   glance-body.rotation.y*(.54 if yu else .68),.046*sway+(.052 if yu else .032)*sin(t*1.35)+.071*check-(.042 if yu else .020)*transfer+.15*crouch_w*sin(t*1.1)+.07*sit_w*sin(t*.8))
 head.rotation.x+=interest_pitch+warm*(-.36 if yu else .31)+.056*speech+.22*air*clampf(-vy/11.,0.,1.)+.18*land_crouch*land_power
 if sky_gaze>.01:
  head.rotation.x=lerpf(head.rotation.x,-.50,sky_gaze)
  head.rotation.y=lerpf(head.rotation.y,0.,sky_gaze)
 if yu and aim_w>.01:
  head.rotation.x=lerpf(head.rotation.x,-aim_pitch*.80+.05-recoil*.06,aim_w)
  head.rotation.y=lerpf(head.rotation.y,-.24,aim_w)
  head.rotation.z=lerpf(head.rotation.z,-.11,aim_w)
 head.rotation.y*=1.-.78*warm
 motion.expression(self,local)
 face.set_shader_parameter("day",K.light_state)
 face.set_shader_parameter("light_dir",K.sun_dir)
 face.set_shader_parameter("lid",(1.-motion.blink)*smoothstep(.029,.091,absf(fposmod(t+(1.77 if yu else 0.),4.33)-3.71+.24*sin(t*.91))))
 face.set_shader_parameter("smile",maxf(motion.smile,.35*check+(.44*adjust if yu else 0.)+(.55 if yu and cheer_t>0. else 0.)+.28*sky_gaze+.32*sit_w+.22*crouch_w))
 face.set_shader_parameter("say",maxf(motion.mouth,maxf(speech,.47*adjust if yu else .0)))
 var hit=scene.floor_at(p,.41,.35) if grounded else {}
 shade.visible=not hit.is_empty()
 if hit:
  shade.position.y=hit.position.y-p.y+.019
  shade.basis=Basis(Quaternion(Vector3.UP,root.basis.inverse()*hit.normal))
 for j in 2:
  arm(j,t,adjust)
  leg(scene,j,dt,hip,grounded)

