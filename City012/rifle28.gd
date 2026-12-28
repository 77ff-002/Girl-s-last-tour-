extends RefCounted
# Self-contained Type 38 Bolt-Action Rifle gameplay subsystem:
# Kettenkrad rack take/return (Yuuri only), over-the-shoulder aiming camera,
# critically damped recoil spring, tracers/sparks/brass shell physics, reload, and aiming HUD.

const Sfx=preload("res://sfx_synth.gd")
const UiChalk=preload("res://ui_chalk28.gd")
const MAG_CAP=5

var h
var dir_ref
var root
var bike_rifle=null

var armed=false
var aiming=false
var aim_toggle=false
var aim_blend=0.
var mag=0
var fire_cd=0.
var bolt_sfx_t=-1.
var shell_eject_t=-1.
var reload_t=-1.
var cam_rec_p=0.
var cam_rec_y=0.
var cam_rec_vp=0.
var cam_shake=0.
var bloom=0.
var hit_marker_t=0.
var hit_flash=0.

var sfx_gun
var sfx_bolt
var sfx_reload
var sfx_dry
var sfx_ding
var spark_node
var spark_t=0.
var tracer_node
var tracer_t=0.
var shells=[]

var aim_ui
var aim_clock=0.
var aim_boil=0
var aim_on_target=false
var aim_gap=10.

class ChalkAimCanvas extends Control:
 var rifle
 func _draw():
  if rifle:rifle._draw_aim_ui(self)

func setup(host,story_dir,root_node):
 h=host
 dir_ref=story_dir
 root=root_node
 bike_rifle=h.bike.find_child("BikeRifle",true,false) if h.bike else null
 if not h.silent_test:
  sfx_gun=_add_sfx(Sfx.make_gun_wav(),-2.5,14.,95.)
  sfx_bolt=_add_sfx(Sfx.make_bolt_wav(),-8.5,6.5,35.)
  sfx_reload=_add_sfx(Sfx.make_reload_wav(),-7.5,6.5,35.)
  sfx_dry=_add_sfx(Sfx.make_dry_wav(),-8.5,6.0,30.)
  sfx_ding=_add_sfx(Sfx.make_ding_wav(),-3.5,16.,100.)
 _build_vfx()

func _add_sfx(stream:AudioStream,vol_db:float,unit_sz:float=9.,max_d:float=60.)->AudioStreamPlayer3D:
 var a=AudioStreamPlayer3D.new()
 a.stream=stream
 a.volume_db=vol_db
 a.unit_size=unit_sz
 a.max_distance=max_d
 a.max_db=1.
 a.panning_strength=1.55
 a.attenuation_filter_cutoff_hz=7500.
 root.add_child(a)
 return a

func _play_at_muzzle(a:AudioStreamPlayer3D,pitch:float=1.):
 if not a or h.silent_test:return
 if h.stroll and h.stroll.active:
  a.global_position=h.stroll.yuuri.muzzle_world_pos()
 elif h.player:
  a.global_position=h.player.global_position+Vector3.UP*1.15
 a.pitch_scale=pitch
 a.play()

func _build_vfx():
 spark_node=MeshInstance3D.new()
 var sm=SphereMesh.new()
 sm.radius=.10
 sm.height=.20
 spark_node.mesh=sm
 var smat=StandardMaterial3D.new()
 smat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 smat.albedo_color=Color(1.,.92,.58)
 smat.emission_enabled=true
 smat.emission=Color(1.,.78,.28)
 smat.emission_energy_multiplier=4.5
 spark_node.material_override=smat
 spark_node.visible=false
 root.add_child(spark_node)

 tracer_node=MeshInstance3D.new()
 var tm=BoxMesh.new()
 tm.size=Vector3(.018,.018,1.)
 tracer_node.mesh=tm
 var tmat=StandardMaterial3D.new()
 tmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 tmat.albedo_color=Color(1.,.94,.70)
 tmat.emission_enabled=true
 tmat.emission=Color(1.,.86,.45)
 tmat.emission_energy_multiplier=5.0
 tracer_node.material_override=tmat
 tracer_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 tracer_node.visible=false
 root.add_child(tracer_node)

 shells.clear()
 var brass_mat=StandardMaterial3D.new()
 brass_mat.albedo_color=Color("d9b25f")
 brass_mat.metallic=.85
 brass_mat.roughness=.25
 var cyl_s=CylinderMesh.new()
 cyl_s.top_radius=.007
 cyl_s.bottom_radius=.008
 cyl_s.height=.052
 cyl_s.radial_segments=8
 for i in 5:
  var sh=MeshInstance3D.new()
  sh.mesh=cyl_s
  sh.material_override=brass_mat
  sh.visible=false
  root.add_child(sh)
  shells.append({"node":sh,"vel":Vector3.ZERO,"avel":Vector3.ZERO,"t":0.,"floor_y":0.})

func field():
 # Unified hand-drawn chalk aiming crosshair, hit-marker, and double-loop chalk ammo oval.
 if is_instance_valid(aim_ui):
  aim_ui.queue_free()
 aim_ui=ChalkAimCanvas.new()
 aim_ui.name="ChalkAimHud"
 aim_ui.rifle=self
 aim_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 aim_ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
 aim_ui.visible=false
 h.ui.add_child(aim_ui)

func dispose():
 if is_instance_valid(aim_ui):
  aim_ui.queue_free()
  aim_ui=null
 dir_ref=null
 h=null
 root=null

func is_aiming()->bool:
 return aim_blend>.02

func near_bike_rack()->bool:
 if h.driving or h.flying or not h.bike or not h.stroll or not h.stroll.active:return false
 if h.stroll.chito.pickup_t>=0. or h.stroll.age<.84:return false
 return h.player.position.distance_to(h.bike.position)<3.8

func can_take()->bool:
 return not armed and near_bike_rack()

func can_return()->bool:
 return armed and near_bike_rack()

func _set_bike_rifle_visible(vis:bool):
 if not is_instance_valid(bike_rifle) and h.bike:
  bike_rifle=h.bike.find_child("BikeRifle",true,false)
 if is_instance_valid(bike_rifle):
  bike_rifle.visible=vis

func take_as_yuuri():
 if armed or not h.stroll or not h.stroll.active:return
 armed=true
 aiming=false
 aim_toggle=false
 _set_bike_rifle_visible(false)
 var to_bike=(h.bike.position-h.stroll.yuuri.root.position).slide(Vector3.UP)
 var yaw=atan2(to_bike.x,to_bike.z) if to_bike.length()>.05 else h.stroll.yuuri.root.rotation.y
 h.stroll.yuuri.has_rifle=true
 h.stroll.yuuri.trigger_grab_rifle(yaw)
 h.stroll.set_control_yuuri(true)
 dir_ref.play_pick()

func return_to_bike():
 if not armed:return
 armed=false
 aiming=false
 aim_toggle=false
 _set_bike_rifle_visible(true)
 if h.stroll and h.stroll.active:
  var to_bike=(h.bike.position-h.stroll.yuuri.root.position).slide(Vector3.UP)
  var yaw=atan2(to_bike.x,to_bike.z) if to_bike.length()>.05 else h.stroll.yuuri.root.rotation.y
  h.stroll.yuuri.has_rifle=false
  h.stroll.yuuri.aim_w=0.
  h.stroll.yuuri.trigger_grab_rifle(yaw)
  h.stroll.set_control_yuuri(false)
 dir_ref.play_pick()
 if dir_ref.chapter:dir_ref.chapter.on_rifle_returned()

func return_immediate():
 if not armed:return
 armed=false
 aiming=false
 aim_toggle=false
 aim_blend=0.
 _set_bike_rifle_visible(true)
 if h.stroll:
  h.stroll.yuuri.has_rifle=false
  h.stroll.yuuri.aim_w=0.
  h.stroll.control_yuuri=false

func clear_aim():
 aiming=false
 aim_toggle=false

func toggle_aim():
 if dir_ref.disabled or dir_ref.is_scenic() or h.driving or h.flying or not h.stroll or not h.stroll.active:return
 if not armed:
  if can_take():
   take_as_yuuri()
  return
 aim_toggle=not aim_toggle
 aiming=aim_toggle

func set_hold_aim(down:bool):
 if dir_ref.disabled or dir_ref.is_scenic() or h.driving or h.flying or not armed or not h.stroll or not h.stroll.active:
  clear_aim()
  return
 aiming=true if down else aim_toggle

func add_sway(dx:float,dy:float):
 if armed and h.stroll and h.stroll.active:
  h.stroll.yuuri.add_sway(dx,dy)

func start_reload()->bool:
 if dir_ref.disabled or dir_ref.is_scenic() or not armed or reload_t>=0. or mag>=MAG_CAP:return false
 if not h.stroll or not h.stroll.active:return false
 var reserve=h.bag.count_of("ammo") if h.bag else 99
 if reserve<=0:
  _play_at_muzzle(sfx_dry)
  return false
 reload_t=1.42
 fire_cd=1.45
 bolt_sfx_t=-1.
 shell_eject_t=-1.
 h.stroll.yuuri.trigger_reload()
 _play_at_muzzle(sfx_reload)
 return true

func _finish_reload():
 var need=MAG_CAP-mag
 if need<=0:return
 if h.bag:
  var avail=h.bag.count_of("ammo")
  var take=mini(need,avail)
  if take>0 and h.bag.consume_item("ammo",take):
   mag+=take
 else:
  mag=MAG_CAP

func _spawn_shell():
 if not h.stroll or not h.stroll.active or shells.is_empty():return
 var slot=shells[0]
 for s in shells:
  if s.t<=0.:
   slot=s
   break
 var b=h.stroll.yuuri.body.global_basis
 var pos=h.stroll.yuuri.rifle_node.to_global(Vector3(-.03,.05,.05)) if h.stroll.yuuri.rifle_node else h.stroll.yuuri.root.position+Vector3.UP*1.3
 slot.node.global_position=pos
 slot.node.rotation=Vector3(randf()*TAU,randf()*TAU,randf()*TAU)
 slot.node.visible=true
 slot.vel=-b.x*randf_range(1.6,2.3)+Vector3.UP*randf_range(1.2,1.9)-b.z*randf_range(.3,.7)
 slot.avel=Vector3(randf_range(-18.,18.),randf_range(-16.,16.),randf_range(-18.,18.))
 slot.floor_y=h.stroll.yuuri.root.position.y+.012
 slot.t=2.6

func _spawn_tracer(from_p:Vector3,to_p:Vector3):
 if not tracer_node:return
 var d=to_p-from_p
 var dist=clampf(d.length(),.5,65.)
 tracer_node.global_position=from_p+d*.5
 tracer_node.look_at(to_p,Vector3.UP)
 tracer_node.scale=Vector3(1.,1.,dist)
 tracer_node.visible=true
 tracer_t=.055

func fire()->bool:
 if dir_ref.disabled or dir_ref.is_scenic() or not armed or not aiming or aim_blend<.45 or fire_cd>0. or reload_t>=0.:return false
 if h.driving or not h.stroll or not h.stroll.active:return false
 if mag<=0:
  if not start_reload():
   _play_at_muzzle(sfx_dry)
   h.say("没有子弹 · 按 Z 去东北空地捡 6.5mm 子弹",2.4)
  return false
 mag-=1
 fire_cd=.86 # Authentic Type 38 bolt-action cadence
 bolt_sfx_t=.24
 shell_eject_t=.34
 bloom=1.
 cam_rec_vp+=.52
 cam_rec_p+=.028
 cam_rec_y+=randf_range(-.011,.011)
 cam_shake=.14
 h.stroll.yuuri.trigger_fire()
 _play_at_muzzle(sfx_gun,randf_range(.96,1.04))
 var origin=h.cam.global_position
 var dir=-h.cam.global_basis.z.normalized()
 var muzzle_p=h.stroll.yuuri.muzzle_world_pos()
 var space=h.get_world_3d().direct_space_state
 var hit_w=space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin+dir*65.,1,[h.player.get_rid()]))
 var target_can=dir_ref.chapter.find_aim_can(origin,dir) if dir_ref.chapter else {}
 var impact_p=hit_w.position if hit_w else (origin+dir*55.)
 if not target_can.is_empty():
  impact_p=dir_ref.chapter.hit_can(target_can,origin,dir)
  hit_flash=.22
  hit_marker_t=.20
  if sfx_ding and not h.silent_test:
   sfx_ding.global_position=impact_p
   sfx_ding.pitch_scale=randf_range(.93,1.14)
   sfx_ding.play()
 if dir_ref.chapter:dir_ref.chapter.on_shot(not target_can.is_empty())
 if spark_node and (not target_can.is_empty() or hit_w):
  spark_node.global_position=impact_p
  spark_node.visible=true
  spark_t=.095
 _spawn_tracer(muzzle_p,impact_p)
 return true

func apply_camera(_dt:float):
 # Smooth over-the-right-shoulder aiming camera on Yuuri with recoil spring & micro shake.
 if aim_blend<=.01 or not armed or h.driving or not h.stroll or not h.stroll.active:return
 var p=h.stroll.yuuri.root.position
 var sh_x=sin(h.elapsed*73.)*cam_shake*.022
 var sh_y=cos(h.elapsed*89.)*cam_shake*.022
 var yaw=h.player.rotation.y+cam_rec_y+sh_x
 var pit=clampf(h.pitch+cam_rec_p+sh_y,-.95,1.05)
 var aim_basis=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pit)
 var pivot=p+Vector3.UP*1.42+aim_basis.x*.52
 var desired=pivot+aim_basis.z*(1.95+cam_rec_p*1.4)
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pivot,desired,3,[h.player.get_rid()]))
 if hit:desired=hit.position-aim_basis.z*.16
 var w=smoothstep(0.,1.,aim_blend)
 var q0=Quaternion(h.cam.global_basis.orthonormalized())
 var q1=Quaternion(aim_basis.orthonormalized())
 h.cam.global_position=h.cam.global_position.lerp(desired,w)
 h.cam.global_basis=Basis(q0.slerp(q1,w))
 h.cam.fov=lerpf(h.cam.fov,39.+cam_rec_p*35.,w)
 h.stroll.yuuri.root.visible=true

func update(dt:float):
 if h.driving or h.flying or h.state!="play" or not h.stroll or not h.stroll.active:
  if armed and h.state!="bag":return_immediate()
  clear_aim()
 if not armed:
  clear_aim()
 var aim_goal=1. if aiming and reload_t<0. else 0.
 aim_blend=lerpf(aim_blend,aim_goal,1.-exp(-dt*13.))
 if absf(aim_blend-aim_goal)<.004:aim_blend=aim_goal
 fire_cd=maxf(0.,fire_cd-dt)
 hit_flash=maxf(0.,hit_flash-dt)
 hit_marker_t=maxf(0.,hit_marker_t-dt)
 bloom=lerpf(bloom,0.,1.-exp(-dt*9.))
 # Critically damped camera recoil spring recovery.
 var rec_acc=-115.*cam_rec_p-19.*cam_rec_vp
 cam_rec_vp+=rec_acc*dt
 cam_rec_p+=cam_rec_vp*dt
 if absf(cam_rec_p)<.0002 and absf(cam_rec_vp)<.001:
  cam_rec_p=0.;cam_rec_vp=0.
 cam_rec_y=lerpf(cam_rec_y,0.,1.-exp(-dt*14.))
 cam_shake=maxf(0.,cam_shake-dt)
 if bolt_sfx_t>=0.:
  bolt_sfx_t-=dt
  if bolt_sfx_t<=0.:
   bolt_sfx_t=-1.
   _play_at_muzzle(sfx_bolt)
 if shell_eject_t>=0.:
  shell_eject_t-=dt
  if shell_eject_t<=0.:
   shell_eject_t=-1.
   _spawn_shell()
 if reload_t>=0.:
  reload_t-=dt
  if reload_t<=0.:
   reload_t=-1.
   _finish_reload()
 if spark_t>0.:
  spark_t-=dt
  if spark_t<=0. and spark_node:spark_node.visible=false
 if tracer_t>0.:
  tracer_t-=dt
  if tracer_t<=0. and tracer_node:tracer_node.visible=false
 for sh in shells:
  if sh.t<=0.:continue
  sh.t-=dt
  if sh.t<=0.:
   sh.node.visible=false
   continue
  sh.vel.y-=14.5*dt
  var sp:Vector3=sh.node.position+sh.vel*dt
  if sp.y<=sh.floor_y:
   sp.y=sh.floor_y
   if absf(sh.vel.y)>.4:
    sh.vel.y=-sh.vel.y*.38
    sh.vel.x*=.65;sh.vel.z*=.65;sh.avel*=.7
   else:
    sh.vel=Vector3.ZERO;sh.avel=Vector3.ZERO
  sh.node.position=sp
  sh.node.rotation+=sh.avel*dt
 if h.stroll and h.stroll.active:
  h.stroll.yuuri.aim_w=aim_blend
  h.stroll.yuuri.aim_pitch=clampf(h.pitch,-.95,1.05)
  h.stroll.yuuri.aim_yaw=h.player.rotation.y+PI

func update_ui():
 if not is_instance_valid(aim_ui):return
 var show_aim=(aim_blend>.22 or reload_t>=0.) and armed and h.state=="play" and not dir_ref.is_scenic()
 aim_ui.visible=show_aim
 if not show_aim:return
 aim_clock=h.elapsed
 aim_boil=int(floor(aim_clock*UiChalk.BOIL_FPS))
 aim_on_target=dir_ref.chapter!=null and not dir_ref.chapter.find_aim_can(h.cam.global_position,-h.cam.global_basis.z.normalized()).is_empty()
 var move_sp=h.stroll.velocity.length() if h.stroll else 0.
 aim_gap=9.+clampf(move_sp*2.2,0.,8.)+bloom*16.+(1.-aim_blend)*14.
 aim_ui.queue_redraw()

func _draw_aim_ui(ctrl:Control):
 var vp=ctrl.size
 if vp.x<10.:vp=Vector2(1440.,810.)
 var cx=vp.x*.5
 var cy=vp.y*.5
 var col=UiChalk.CHALK_WARM if (aim_on_target or hit_flash>0.) else UiChalk.CHALK_WHITE

 # 1. Hand-drawn chalk 4-tick aiming reticle & fine center dot.
 if aim_blend>.25:
  var ra=smoothstep(.25,.65,aim_blend)
  var tick_l=13.
  var segs=[
   [Vector2(cx-aim_gap-tick_l,cy),Vector2(cx-aim_gap,cy),1.1],
   [Vector2(cx+aim_gap,cy),Vector2(cx+aim_gap+tick_l,cy),2.3],
   [Vector2(cx,cy-aim_gap-tick_l),Vector2(cx,cy-aim_gap),3.7],
   [Vector2(cx,cy+aim_gap),Vector2(cx,cy+aim_gap+tick_l),5.1],
  ]
  for s in segs:
   var pts=UiChalk.make_sketch_line(s[0],s[1],4,.75,aim_boil,s[2])
   UiChalk.draw_chalk_stroke(ctrl,pts,1.75,ra*.92,.22,aim_boil,s[2],col)
  ctrl.draw_circle(Vector2(cx,cy),2.1,Color(col.r,col.g,col.b,ra*.95))
  if aim_on_target:
   var lock_ov=UiChalk.make_sketch_oval(Vector2(cx,cy),aim_gap+5.,aim_gap+5.,0.,aim_boil,8.9,0)
   UiChalk.draw_chalk_stroke(ctrl,lock_ov,1.15,ra*.52,.18,aim_boil,8.9,UiChalk.CHALK_WARM)

 # 2. Hand-drawn diagonal X chalk hit-marker when a can is hit.
 var hm_a=clampf(hit_marker_t/.20,0.,1.)
 if hm_a>.02:
  var d0=6.5
  var d1=16.5+(1.-hm_a)*4.
  for sgn in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
   var hp=UiChalk.make_sketch_line(Vector2(cx,cy)+sgn*d0,Vector2(cx,cy)+sgn*d1,3,.6,aim_boil,14.+sgn.x*3.+sgn.y)
   UiChalk.draw_chalk_stroke(ctrl,hp,2.1,hm_a,.28,aim_boil,14.,UiChalk.CHALK_WARM)

 # 3. Bottom-right hand-drawn double-loop chalk Ammo Oval + 5 visual cartridge ticks + key hint.
 var oc=Vector2(vp.x-132.,vp.y-92.)
 var rx=84.
 var ry=27.
 var reserve=h.bag.count_of("ammo") if h.bag else 0
 var ammo_col=UiChalk.CHALK_WARN if (mag==0 and reload_t<0.) else (UiChalk.CHALK_WARM if reload_t>=0. else UiChalk.CHALK_WHITE)
 UiChalk.draw_soft_wash(ctrl,oc,rx+30.,ry+28.,Color(.020,.042,.062,.52),5)
 var l1=UiChalk.make_sketch_oval(oc,rx,ry,-.045,aim_boil,21.3,0)
 var l2=UiChalk.make_sketch_oval(oc+Vector2(1.5,-1.2),rx*1.05,ry*1.07,-.07,aim_boil,33.7,1)
 UiChalk.draw_chalk_stroke(ctrl,l1,1.85,.88,.20,aim_boil,21.3,ammo_col)
 UiChalk.draw_chalk_stroke(ctrl,l2,1.15,.48,.12,aim_boil,33.7,ammo_col)
 if reload_t>=0.:
  var rprog=1.-clampf(reload_t/1.42,0.,1.)
  UiChalk.draw_chalk_stroke(ctrl,UiChalk.slice_polyline(l1,rprog),2.6,.95,.32,aim_boil,41.,UiChalk.CHALK_WARM)

 var ammo_txt="换弹中…" if reload_t>=0. else "%d  /  %d"%[mag,reserve]
 var asz=25 if reload_t<0. else 20
 var aw=h.font.get_string_size(ammo_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,asz).x
 var asc=h.font.get_ascent(asz)
 var dsc=h.font.get_descent(asz)
 UiChalk.draw_chalk_text(ctrl,h.font,Vector2(oc.x-aw*.5,oc.y+(asc-dsc)*.5-1.),ammo_txt,asz,.96,ammo_col)

 # 5 tiny chalk cartridge ticks directly beneath the oval.
 for bi in MAG_CAP:
  var bx=oc.x+(float(bi)-2.)*16.
  var by=oc.y+35.
  var filled=bi<mag
  var bp=UiChalk.make_sketch_line(Vector2(bx,by-5.),Vector2(bx,by+5.),3,.35,aim_boil,50.+float(bi))
  UiChalk.draw_chalk_stroke(ctrl,bp,2.5 if filled else 1.1,.92 if filled else .26,.22 if filled else .04,aim_boil,50.+float(bi),UiChalk.CHALK_WARM if filled else UiChalk.CHALK_MUTE)

 var tip_s="左键 开枪  ·  R 换弹  ·  Q/右键 收枪"
 var tw=h.font.get_string_size(tip_s,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
 UiChalk.draw_chalk_text(ctrl,h.font,Vector2(vp.x-tw-44.,vp.y-26.),tip_s,16,.84,UiChalk.CHALK_MUTE)
