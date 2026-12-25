extends RefCounted
# Data-driven Story Director, Scenic Camera + Giant Title Card, Voice/Subtitle Queue,
# Ration Pickup Animation Props, and On-Foot Type 38 Rifle Aiming & Physical Tin Can Shooting.

var h
var root
var disabled=false
var triggered={}
var camp_built=false
var manual_sky_override=false

# Subtitle & optional voice queue (voice file optional; subtitle + lip-sync work out of the box).
var queue=[]
var cur_speaker=-1
var line_t=0.
var line_dur=0.
var voice_player
var sfx_gun
var sfx_bolt
var sfx_reload
var sfx_dry
var sfx_ding
var sfx_pick

# Scenic camera takeover & giant title card ("星空" etc.).
var scenic=null
var scenic_t=0.
var scenic_start_xf:Transform3D
var scenic_start_fov=65.
var scenic_cam_pos=Vector3.ZERO
var scenic_look_pt=Vector3.ZERO
var sky_gaze=0.

# On-foot Type 38 rifle state (Canon: rifle is racked on Kettenkrad; ONLY Yuuri takes & fires it!).
const MAG_CAP=5
var yuuri_armed=false
var bike_rifle=null
var aiming=false
var aim_toggle=false
var aim_blend=0.
var mag=5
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
var spark_node
var spark_t=0.
var tracer_node
var tracer_t=0.
var shells=[]

# Interactive world props (Episode 1 snowfield camp: ration pickup + 5 shootable tin cans).
const CAMP_POS=Vector3(382.,152.,1108.)
const RANGE_POS=Vector3(382.,152.,1099.2)
var ration_node=null
var ration_pos=Vector3.ZERO
var ration_taken=false
var ration_hide_t=-1.
var rations_count=0
var cans=[]
var cans_hit=0
var can_prompt_pos=Vector3.ZERO

# UI nodes (created inside field(), cleanly independent of removed permanent HUD).
var sub_bg
var sub_lbl
var title_main
var title_sub
var title_line
var skip_lbl
var prompt_bg
var prompt_lbl
var aim_ui
var aim_parts=[]
var hit_marks=[]
var aim_tip
var ammo_lbl
var hit_flash=0.

# Data-driven story trigger table: preset subtitle lines intentionally left empty
# until the user supplies voice clips & exact lines.
const BEATS=[
 {
  "id":"ep1_starry_sky",
  "pos":Vector3(400.,152.,1105.),
  "radius":12.,
  "scenic":{
   "title":"星  空",
   "sub":"EPISODE 01  ·  STARRY SKY",
   "dur":7.6,
   "sky_gaze":true,
   "cam_back":4.6,
   "cam_side":.55,
   "cam_height":1.48,
   "look_pitch_deg":32.,
  },
  "lines":[],
 },
]

func apply_chapter_sky(instant:bool=false):
 if disabled or manual_sky_override or not h or not h.city:return
 # Chapter 1 (Layer 1, y < 270m): starry night sky stays active throughout the entire chapter!
 if h.player.position.y<270.:
  var air=h.city.air
  if air.manual!=air.Light.NIGHT:
   air.set_light(air.Light.NIGHT)
  if instant:
   air.sun_angle=-.31
   air.night=1.
   air.amber=0.
   air.wash=0.
   air.sky.set_shader_parameter("night",1.)
   air.sky.set_shader_parameter("wash",0.)
   h.style.screen.set_shader_parameter("wash",0.)
   h.style.screen.set_shader_parameter("night",true)

func setup(host):
 h=host
 disabled="--map-check" in OS.get_cmdline_user_args() and not ("--story28" in OS.get_cmdline_user_args())
 bike_rifle=h.bike.find_child("BikeRifle",true,false) if h.bike else null
 root=Node3D.new()
 root.name="Story28"
 h.world.add_child(root)
 if not h.silent_test:
  voice_player=AudioStreamPlayer.new()
  voice_player.volume_db=-3.
  root.add_child(voice_player)
  sfx_gun=AudioStreamPlayer.new()
  sfx_gun.stream=_make_gun_wav()
  sfx_gun.volume_db=-4.
  root.add_child(sfx_gun)
  sfx_bolt=AudioStreamPlayer.new()
  sfx_bolt.stream=_make_bolt_wav()
  sfx_bolt.volume_db=-9.
  root.add_child(sfx_bolt)
  sfx_reload=AudioStreamPlayer.new()
  sfx_reload.stream=_make_reload_wav()
  sfx_reload.volume_db=-8.
  root.add_child(sfx_reload)
  sfx_dry=AudioStreamPlayer.new()
  sfx_dry.stream=_make_dry_wav()
  sfx_dry.volume_db=-9.
  root.add_child(sfx_dry)
  sfx_ding=AudioStreamPlayer.new()
  sfx_ding.stream=_make_ding_wav()
  sfx_ding.volume_db=-6.
  root.add_child(sfx_ding)
  sfx_pick=AudioStreamPlayer.new()
  sfx_pick.stream=_make_pick_wav()
  sfx_pick.volume_db=-10.
  root.add_child(sfx_pick)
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
 # Glowing muzzle-to-impact bullet tracer streak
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
 # Brass shell casing pool (ejected on bolt pull!)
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

func _make_gun_wav():
 # Layered Type 38 6.5mm rifle crack: sharp supersonic snap + deep chest punch + cold snow-valley echo!
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=16500
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=3838
 var lp=0.
 for i in n:
  var t=float(i)/22050.
  var snap=rng.randf_range(-1.,1.)*exp(-t*58.)*1.25
  var crack=rng.randf_range(-1.,1.)*exp(-t*21.)*.82
  var boom=sin(TAU*(155.-95.*minf(t*11.,1.))*t)*exp(-t*16.)*.95
  var sub=sin(TAU*62.*t)*exp(-t*12.)*.42
  var echo=rng.randf_range(-1.,1.)*exp(-maxf(0.,t-.05)*5.2)*smoothstep(.02,.08,t)*.28
  lp=lerpf(lp,echo,.22)
  var v=clampf((snap+crack+boom+sub+lp)*1.05,-1.,1.)
  buf.encode_s16(i*2,int(v*29000.))
 s.data=buf
 return s

func _make_bolt_wav():
 # Two-beat mechanical metallic bolt pull ("ka-chik") + push lock ("clack")
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=9200
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=3811
 for i in n:
  var t=float(i)/22050.
  var v=0.
  for hit in [[.01,1480.,36.],[.11,1120.,28.],[.24,1850.,34.],[.31,940.,42.]]:
   var dt_h=t-hit[0]
   if dt_h>=0.:
    var env=exp(-dt_h*hit[2])
    v+=(sin(TAU*hit[1]*dt_h)*.45+rng.randf_range(-1.,1.)*.55)*env*.55
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*22000.))
 s.data=buf
 return s

func _make_reload_wav():
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=24000
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=3899
 for i in n:
  var t=float(i)/22050.
  var v=0.
  for hit in [[.06,1250.,32.],[.48,1620.,40.],[.62,1750.,42.],[.76,1880.,42.],[.96,980.,28.]]:
   var dt_h=t-hit[0]
   if dt_h>=0.:
    var env=exp(-dt_h*hit[2])
    v+=(sin(TAU*hit[1]*dt_h)*.48+rng.randf_range(-1.,1.)*.52)*env*.52
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*22000.))
 s.data=buf
 return s

func _make_dry_wav():
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=2200
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=11
 for i in n:
  var t=float(i)/22050.
  var v=(sin(TAU*2100.*t)*.4+rng.randf_range(-1.,1.)*.6)*exp(-t*75.)*.7
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*20000.))
 s.data=buf
 return s

func _make_ding_wav():
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=13230
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var t=float(i)/22050.
  var env=minf(t*320.,1.)*exp(-t*8.5)
  var v=(sin(TAU*1680.*t)+.55*sin(TAU*2690.*t)+.35*sin(TAU*4120.*t))*.42*env
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*22000.))
 s.data=buf
 return s

func _make_pick_wav():
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=4410
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var t=float(i)/22050.
  var env=minf(t*180.,1.)*exp(-t*24.)
  var v=(sin(TAU*520.*t)+.4*sin(TAU*780.*t))*.45*env
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*18000.))
 s.data=buf
 return s

func field():
 # Subtitle bar (bottom center, clean cinema styling)
 sub_bg=h.panel(290,692,860,64,Color(.02,.045,.065,.76))
 sub_lbl=h.txt("",306,708,22,h.PAPER,828)
 sub_lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 sub_lbl.add_theme_constant_override("outline_size",4)
 sub_bg.visible=false
 sub_lbl.visible=false

 # Giant Scenic Title Card (e.g. "星  空")
 title_main=h.txt("",0,248,118,Color(.97,.98,1.,1.),1440)
 title_main.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 title_main.add_theme_constant_override("outline_size",12)
 title_main.add_theme_color_override("font_outline_color",Color(.02,.05,.09,.82))
 title_main.modulate.a=0.
 title_main.visible=false
 title_line=h.panel(560,404,320,2,Color(.95,.84,.58,.9))
 title_line.modulate.a=0.
 title_line.visible=false
 title_sub=h.txt("",0,420,20,Color(.88,.93,.98,.92),1440)
 title_sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 title_sub.add_theme_constant_override("outline_size",4)
 title_sub.modulate.a=0.
 title_sub.visible=false
 skip_lbl=h.txt("Space  跳过镜头",1160,758,16,Color(.82,.88,.92,.72),240)
 skip_lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 skip_lbl.visible=false

 # Clean contextual interaction prompt (e.g. "F  捡起干粮")
 prompt_bg=h.panel(575,584,290,44,Color(.025,.055,.08,.78))
 prompt_lbl=h.txt("",585,594,20,h.GOLD,270)
 prompt_lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 prompt_bg.visible=false
 prompt_lbl.visible=false

 # Minimalist dynamic aiming crosshair + diagonal X hit-marker + compact mag readout
 aim_ui=Control.new()
 aim_ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
 aim_ui.size=Vector2(1440,810)
 aim_ui.visible=false
 h.ui.add_child(aim_ui)
 aim_parts.clear()
 hit_marks.clear()
 var cx=720.
 var cy=405.
 for rect in [
  Rect2(cx-2.,cy-2.,4.,4.),
  Rect2(cx-19.,cy-1.,11.,2.),
  Rect2(cx+8.,cy-1.,11.,2.),
  Rect2(cx-1.,cy-19.,2.,11.),
  Rect2(cx-1.,cy+8.,2.,11.),
 ]:
  var r=ColorRect.new()
  r.position=rect.position
  r.size=rect.size
  r.color=Color(.96,.98,1.,.9)
  r.mouse_filter=Control.MOUSE_FILTER_IGNORE
  aim_ui.add_child(r)
  aim_parts.append(r)
 # 4 crisp diagonal hit-marker ticks (flash gold on target hit!)
 for diag in [[-10.,-10.,45.],[10.,-10.,-45.],[-10.,10.,-45.],[10.,10.,45.]]:
  var hm=ColorRect.new()
  hm.size=Vector2(10.,2.5)
  hm.pivot_offset=Vector2(5.,1.25)
  hm.position=Vector2(cx+diag[0]-5.,cy+diag[1]-1.25)
  hm.rotation_degrees=diag[2]
  hm.color=Color(1.,.84,.36,0.)
  hm.mouse_filter=Control.MOUSE_FILTER_IGNORE
  aim_ui.add_child(hm)
  hit_marks.append(hm)
 ammo_lbl=Label.new()
 ammo_lbl.position=Vector2(1140,708)
 ammo_lbl.size.x=260
 ammo_lbl.text="5 / 15"
 ammo_lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 ammo_lbl.add_theme_font_override("font",h.font)
 ammo_lbl.add_theme_font_size_override("font_size",28)
 ammo_lbl.add_theme_color_override("font_color",h.PAPER)
 ammo_lbl.add_theme_constant_override("outline_size",5)
 ammo_lbl.add_theme_color_override("font_outline_color",Color(.02,.04,.06,.82))
 ammo_lbl.mouse_filter=Control.MOUSE_FILTER_IGNORE
 aim_ui.add_child(ammo_lbl)
 aim_tip=Label.new()
 aim_tip.position=Vector2(920,752)
 aim_tip.size.x=480
 aim_tip.text="左键 开枪   ·   R 换弹   ·   Q / 右键 收枪"
 aim_tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 aim_tip.add_theme_font_override("font",h.font)
 aim_tip.add_theme_font_size_override("font_size",17)
 aim_tip.add_theme_color_override("font_color",Color(.92,.95,.98,.82))
 aim_tip.add_theme_constant_override("outline_size",4)
 aim_tip.add_theme_color_override("font_outline_color",Color(.02,.04,.06,.75))
 aim_tip.mouse_filter=Control.MOUSE_FILTER_IGNORE
 aim_ui.add_child(aim_tip)

func _ground_y(p:Vector3)->float:
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x,p.y+4.5,p.z),Vector3(p.x,p.y-6.,p.z),1,[h.player.get_rid()]))
 return hit.position.y if hit else p.y

func _build_ep1_camp():
 if camp_built:return
 camp_built=true
 var cy=_ground_y(CAMP_POS)
 var base_p=Vector3(CAMP_POS.x,cy,CAMP_POS.z)

 # Camp supply crate + warm glowing lantern so the ration & target range stand out at night!
 var crate=load("res://props/Case.glb").instantiate()
 crate.position=base_p+Vector3(-1.35,0.,.4)
 crate.rotation.y=.35
 root.add_child(crate)

 var lantern=load("res://props/Lantern.glb").instantiate()
 lantern.position=base_p+Vector3(-1.35,.52,.4)
 root.add_child(lantern)
 var glow=OmniLight3D.new()
 glow.position=base_p+Vector3(-1.35,1.15,.4)
 glow.light_color=Color("ffbe73")
 glow.light_energy=3.2
 glow.omni_range=15.
 root.add_child(glow)

 # Pickable 3D Ration ("干粮") resting on the snow beside the lantern crate!
 var rp=base_p+Vector3(-.35,0.,.75)
 rp.y=_ground_y(rp)
 ration_pos=rp
 ration_node=load("res://props/Rations.glb").instantiate()
 ration_node.position=rp+Vector3(0.,.02,0.)
 ration_node.rotation.y=-.4
 ration_node.scale=Vector3.ONE*1.15
 root.add_child(ration_node)

 # Shooting range table (~8.8m away): two crates + soft spotlight + 5 shootable physical tin cans!
 var ry=_ground_y(RANGE_POS)
 var rbase=Vector3(RANGE_POS.x,ry,RANGE_POS.z)
 can_prompt_pos=base_p+Vector3(-1.35,0.,.4)
 for sx in [-.75,.75]:
  var stand=load("res://props/Case.glb").instantiate()
  stand.position=rbase+Vector3(sx,0.,0.)
  stand.scale=Vector3(1.15,1.35,1.0)
  root.add_child(stand)
 var t_light=OmniLight3D.new()
 t_light.position=rbase+Vector3(0.,1.75,1.1)
 t_light.light_color=Color("ffd799")
 t_light.light_energy=2.4
 t_light.omni_range=9.
 root.add_child(t_light)

 # Build 5 shootable metallic tin cans lined up along the crates!
 cans.clear()
 cans_hit=0
 var can_mat=StandardMaterial3D.new()
 can_mat.albedo_color=Color("d5c7a8")
 can_mat.metallic=.55
 can_mat.roughness=.38
 for idx in 5:
  var cx_off=(float(idx)-2.)*.56
  var home=rbase+Vector3(cx_off,.80,0.)
  var cnode=Node3D.new()
  cnode.name="StoryCan_%d"%idx
  cnode.position=home
  var cup=load("res://props/TinCup.glb").instantiate()
  cup.scale=Vector3.ONE*1.45
  cnode.add_child(cup)
  var body_m=MeshInstance3D.new()
  var cyl=CylinderMesh.new()
  cyl.top_radius=.072
  cyl.bottom_radius=.072
  cyl.height=.19
  cyl.radial_segments=14
  body_m.mesh=cyl
  body_m.position=Vector3(0.,.095,0.)
  body_m.material_override=can_mat
  cnode.add_child(body_m)
  root.add_child(cnode)
  cans.append({
   "node":cnode,
   "home":home,
   "vel":Vector3.ZERO,
   "avel":Vector3.ZERO,
   "hit":false,
   "active":false,
   "rest_y":ry+.08,
  })

func reset_cans():
 cans_hit=0
 for c in cans:
  c.hit=false
  c.active=false
  c.vel=Vector3.ZERO
  c.avel=Vector3.ZERO
  c.node.position=c.home
  c.node.rotation=Vector3.ZERO
 if h.bag:h.bag.ensure_min_item("ammo",15)
 if sfx_pick and not h.silent_test:sfx_pick.play()

func enqueue_lines(rows):
 for r in rows:
  queue.append(r)

func _try_play_voice(key:String):
 if key=="" or not voice_player or h.silent_test:return
 for base_dir in ["user://voices/","res://voices/"]:
  for ext in [".ogg",".wav"]:
   var p=base_dir+key+ext
   if FileAccess.file_exists(p):
    var stream=null
    if ext==".ogg":
     stream=AudioStreamOggVorbis.load_from_file(p)
    else:
     var f=FileAccess.open(p,FileAccess.READ)
     if f:
      var w=AudioStreamWAV.new()
      w.data=f.get_buffer(f.get_length())
      stream=w
    if stream:
     voice_player.stream=stream
     voice_player.play()
     return

func speaking(idx:int)->float:
 if cur_speaker!=idx or line_t<=0.:return 0.
 var elapsed=line_dur-line_t
 return smoothstep(0.,.14,elapsed)*(1.-smoothstep(maxf(.2,line_dur-.35),line_dur,elapsed))*(.25+.55*absf(sin(12.2*elapsed)+.3*sin(24.1*elapsed)))

func is_scenic()->bool:
 return scenic!=null

func is_aiming()->bool:
 return aim_blend>.02

func skip_scenic():
 if scenic==null:return
 var total=float(scenic.get("dur",7.0))
 if scenic_t<total-1.05:
  scenic_t=total-1.05

func _start_scenic(cfg:Dictionary):
 scenic=cfg
 scenic_t=0.
 scenic_start_xf=h.cam.global_transform
 scenic_start_fov=h.cam.fov
 var anchor=h.bike.position if h.driving else h.player.position
 var fwd=(-h.player.basis.z).slide(Vector3.UP)
 if fwd.length()<.1:fwd=Vector3.LEFT
 fwd=fwd.normalized()
 var right=fwd.cross(Vector3.UP).normalized()
 var back_d=float(cfg.get("cam_back",5.6))
 var side_d=float(cfg.get("cam_side",2.2))
 var up_d=float(cfg.get("cam_height",.78))
 scenic_cam_pos=anchor-fwd*back_d+right*side_d+Vector3.UP*up_d
 # Keep scenic camera safely clear of any terrain wall
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(anchor+Vector3.UP*1.1,scenic_cam_pos,1,[h.player.get_rid()]))
 if hit:scenic_cam_pos=hit.position+(anchor+Vector3.UP*1.1-scenic_cam_pos).normalized()*.35
 var pitch_rad=deg_to_rad(float(cfg.get("look_pitch_deg",31.)))
 var look_dir=(fwd*cos(pitch_rad)+Vector3.UP*sin(pitch_rad)).normalized()
 scenic_look_pt=scenic_cam_pos+look_dir*60.
 if h.city and h.city.pilot.active:h.city.pilot.stop(h)

func trigger_beat(beat:Dictionary):
 var id=str(beat.id)
 triggered[id]=true
 if beat.has("light") and h.city:
  h.city.air.set_light(int(beat.light))
 if beat.has("lines"):
  enqueue_lines(beat.lines)
 if beat.has("scenic"):
  _start_scenic(beat.scenic)

func _check_triggers():
 if disabled or h.flying or h.state!="play":return
 var p=h.player.position
 if not camp_built and p.distance_to(CAMP_POS)<130.:
  _build_ep1_camp()
 if scenic!=null:return
 for beat in BEATS:
  var id=str(beat.id)
  if triggered.has(id):continue
  var bp:Vector3=beat.pos
  if absf(p.y-bp.y)>14.:continue
  if Vector2(p.x-bp.x,p.z-bp.z).length()<=float(beat.radius):
   trigger_beat(beat)
   return

func _can_pickup_ration()->bool:
 if not camp_built or ration_taken or not is_instance_valid(ration_node):return false
 if h.driving or yuuri_armed or not h.stroll or not h.stroll.active or h.stroll.chito.pickup_t>=0.:return false
 return h.player.position.distance_to(ration_pos)<2.5

func _near_bike_rack()->bool:
 if h.driving or h.flying or not h.bike or not h.stroll or not h.stroll.active:return false
 if h.stroll.chito.pickup_t>=0. or h.stroll.age<.84:return false
 return h.player.position.distance_to(h.bike.position)<3.8

func _can_take_rifle()->bool:
 return not yuuri_armed and _near_bike_rack()

func _can_return_rifle()->bool:
 return yuuri_armed and _near_bike_rack()

func _can_reset_cans()->bool:
 if not camp_built or cans_hit<=0 or h.driving or not h.stroll or not h.stroll.active:return false
 return h.player.position.distance_to(can_prompt_pos)<2.7

func _set_bike_rifle_visible(vis:bool):
 if not is_instance_valid(bike_rifle) and h.bike:
  bike_rifle=h.bike.find_child("BikeRifle",true,false)
 if is_instance_valid(bike_rifle):
  bike_rifle.visible=vis

func take_rifle_as_yuuri():
 if yuuri_armed or not h.stroll or not h.stroll.active:return
 yuuri_armed=true
 aiming=false
 aim_toggle=false
 _set_bike_rifle_visible(false)
 var to_bike=(h.bike.position-h.stroll.yuuri.root.position).slide(Vector3.UP)
 var yaw=atan2(to_bike.x,to_bike.z) if to_bike.length()>.05 else h.stroll.yuuri.root.rotation.y
 h.stroll.yuuri.has_rifle=true
 h.stroll.yuuri.trigger_grab_rifle(yaw)
 h.stroll.set_control_yuuri(true)
 if sfx_pick and not h.silent_test:sfx_pick.play()

func return_rifle_to_bike():
 if not yuuri_armed:return
 yuuri_armed=false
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
 if sfx_pick and not h.silent_test:sfx_pick.play()

func return_rifle_immediate():
 if not yuuri_armed:return
 yuuri_armed=false
 aiming=false
 aim_toggle=false
 aim_blend=0.
 _set_bike_rifle_visible(true)
 if h.stroll:
  h.stroll.yuuri.has_rifle=false
  h.stroll.yuuri.aim_w=0.
  h.stroll.control_yuuri=false

func handle_interact()->bool:
 if disabled or scenic!=null:return false
 if _can_pickup_ration():
  ration_taken=true
  ration_hide_t=.40
  var to_item=(ration_pos-h.stroll.chito.root.position).slide(Vector3.UP)
  var yaw=atan2(to_item.x,to_item.z) if to_item.length()>.05 else h.stroll.chito.root.rotation.y
  h.stroll.chito.trigger_pickup(yaw)
  h.stroll.yuuri.trigger_cheer(2.4)
  aiming=false
  aim_toggle=false
  if sfx_pick and not h.silent_test:sfx_pick.play()
  rations_count+=1
  if h.bag:h.bag.add_item("ration",1)
  if h.journey:
   h.journey.bag[0]=mini(h.journey.BAG,h.journey.bag[0]+1)
  return true
 if _can_return_rifle():
  return_rifle_to_bike()
  return true
 if _can_take_rifle():
  take_rifle_as_yuuri()
  return true
 if _can_reset_cans():
  reset_cans()
  return true
 return false

func toggle_aim():
 if disabled or scenic!=null or h.driving or h.flying or not h.stroll or not h.stroll.active:return
 if not yuuri_armed:
  if _can_take_rifle():
   take_rifle_as_yuuri()
  return
 aim_toggle=not aim_toggle
 aiming=aim_toggle

func set_hold_aim(down:bool):
 if disabled or scenic!=null or h.driving or h.flying or not yuuri_armed or not h.stroll or not h.stroll.active:
  aiming=false
  aim_toggle=false
  return
 if down:
  aiming=true
 else:
  aiming=aim_toggle

func _find_aim_can(ray_origin:Vector3,ray_dir:Vector3)->Dictionary:
 var space=h.get_world_3d().direct_space_state
 var hit_w=space.intersect_ray(PhysicsRayQueryParameters3D.create(ray_origin,ray_origin+ray_dir*65.,1,[h.player.get_rid()]))
 var max_t=ray_origin.distance_to(hit_w.position) if hit_w else 65.
 var best_c={}
 var best_t=max_t
 for c in cans:
  var center:Vector3=c.node.global_position+Vector3(0.,.11,0.)
  var oc=center-ray_origin
  var proj=oc.dot(ray_dir)
  if proj<.8 or proj>best_t:continue
  var perp_sq=oc.length_squared()-proj*proj
  if perp_sq<=.26*.26:
   best_t=proj
   best_c=c
 return best_c

func add_aim_sway(dx:float,dy:float):
 if yuuri_armed and h.stroll and h.stroll.active:
  h.stroll.yuuri.add_sway(dx,dy)

func start_reload()->bool:
 if disabled or scenic!=null or not yuuri_armed or reload_t>=0. or mag>=MAG_CAP:return false
 if not h.stroll or not h.stroll.active:return false
 var reserve=h.bag.count_of("ammo") if h.bag else 99
 if reserve<=0:
  if sfx_dry and not h.silent_test:sfx_dry.play()
  return false
 reload_t=1.42
 fire_cd=1.45
 bolt_sfx_t=-1.
 shell_eject_t=-1.
 h.stroll.yuuri.trigger_reload()
 if sfx_reload and not h.silent_test:sfx_reload.play()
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
 # Pop briskly out to the right-up (negative X in +Z forward local frame is right!)
 slot.vel=-b.x*randf_range(1.6,2.3)+Vector3.UP*randf_range(1.2,1.9)-b.z*randf_range(.3,.7)
 slot.avel=Vector3(randf_range(-18.,18.),randf_range(-16.,16.),randf_range(-18.,18.))
 slot.floor_y=h.stroll.yuuri.root.position.y+.012
 slot.t=2.6

func _spawn_tracer(from_p:Vector3,to_p:Vector3):
 if not tracer_node:return
 var d=to_p-from_p
 var dist=clampf(d.length(),.5,65.)
 var mid=from_p+d*.5
 tracer_node.global_position=mid
 tracer_node.look_at(to_p,Vector3.UP)
 tracer_node.scale=Vector3(1.,1.,dist)
 tracer_node.visible=true
 tracer_t=.055

func fire()->bool:
 if disabled or scenic!=null or not yuuri_armed or not aiming or aim_blend<.45 or fire_cd>0. or reload_t>=0.:return false
 if h.driving or not h.stroll or not h.stroll.active:return false
 if mag<=0:
  if not start_reload() and sfx_dry and not h.silent_test:sfx_dry.play()
  return false
 mag-=1
 fire_cd=.86 # Authentic Type 38 bolt-action cadence
 bolt_sfx_t=.24
 shell_eject_t=.34
 bloom=1.
 # Crisp camera recoil spring punch + micro shake!
 cam_rec_vp+=.52
 cam_rec_p+=.028
 cam_rec_y+=randf_range(-.011,.011)
 cam_shake=.14
 h.stroll.yuuri.trigger_fire()
 if sfx_gun and not h.silent_test:
  sfx_gun.pitch_scale=randf_range(.96,1.04)
  sfx_gun.play()
 var origin=h.cam.global_position
 var dir=-h.cam.global_basis.z.normalized()
 var muzzle_p=h.stroll.yuuri.muzzle_world_pos()
 var space=h.get_world_3d().direct_space_state
 var hit_w=space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin+dir*65.,1,[h.player.get_rid()]))
 var target_can=_find_aim_can(origin,dir)
 var impact_p=hit_w.position if hit_w else (origin+dir*55.)
 if not target_can.is_empty():
  var c_pos:Vector3=target_can.node.global_position+Vector3(0.,.11,0.)
  impact_p=c_pos
  var was_hit=target_can.hit
  target_can.hit=true
  target_can.active=true
  # Hit-offset realistic spin & punchy ballistic launch!
  var hit_off=c_pos-origin
  var side_err=hit_off.cross(dir).y
  target_can.vel=dir*13.2+Vector3(randf_range(-1.2,1.2),randf_range(3.8,5.5),randf_range(-1.2,1.2))
  target_can.avel=Vector3(randf_range(-16.,16.),clampf(side_err*18.,-16.,16.),randf_range(-16.,16.))
  hit_flash=.22
  hit_marker_t=.20
  if sfx_ding and not h.silent_test:
   sfx_ding.pitch_scale=randf_range(.93,1.14)
   sfx_ding.play()
  if not was_hit:
   cans_hit+=1
 if spark_node and (not target_can.is_empty() or hit_w):
  spark_node.global_position=impact_p
  spark_node.visible=true
  spark_t=.095
 _spawn_tracer(muzzle_p,impact_p)
 return true

func _tick_cans(dt:float):
 for c in cans:
  if not c.active:continue
  c.vel.y-=18.5*dt
  var p:Vector3=c.node.position+c.vel*dt
  if p.y<=c.rest_y:
   p.y=c.rest_y
   if absf(c.vel.y)>.9:
    c.vel.y=-c.vel.y*.42
    c.vel.x*=.72
    c.vel.z*=.72
    c.avel*=.76
   else:
    c.vel.y=0.
    c.vel.x=move_toward(c.vel.x,0.,dt*9.)
    c.vel.z=move_toward(c.vel.z,0.,dt*9.)
    c.avel=c.avel.move_toward(Vector3.ZERO,dt*18.)
    if c.vel.length()<.05 and c.avel.length()<.1:c.active=false
  c.node.position=p
  c.node.rotation+=c.avel*dt

func _tick_subtitles(dt:float):
 if line_t>0.:
  line_t-=dt
  if line_t<=0.:
   cur_speaker=-1
 if line_t<=0. and not queue.is_empty():
  var row=queue.pop_front()
  cur_speaker=int(row[0])
  var text=str(row[1])
  line_dur=float(row[2])
  line_t=line_dur
  var vkey=str(row[3]) if row.size()>3 else ""
  _try_play_voice(vkey)
  if is_instance_valid(sub_lbl):
   var who="尤莉" if cur_speaker==1 else "千户"
   sub_lbl.text=who+"   "+text
   sub_lbl.add_theme_color_override("font_color",h.GOLD if cur_speaker==1 else h.PAPER)
 if is_instance_valid(sub_bg) and is_instance_valid(sub_lbl):
  var show_sub=line_t>0. and h.state=="play"
  sub_bg.visible=show_sub
  sub_lbl.visible=show_sub

func _tick_scenic(dt:float):
 var want_gaze=0.
 if scenic!=null:
  scenic_t+=dt
  var dur=float(scenic.get("dur",7.6))
  var ease_in=1.45
  var ease_out=1.25
  if scenic.get("sky_gaze",false):
   want_gaze=smoothstep(.2,1.1,scenic_t)*(1.-smoothstep(dur-ease_out,dur,scenic_t))
  # Smoothly bring Kettenkrad to a gentle stop during scenic view
  if h.driving and h.gear:
   h.speed=move_toward(h.speed,0.,dt*9.5)
  # Giant Title Card alpha envelope ("星  空")
  var t_alpha=smoothstep(.85,1.85,scenic_t)*(1.-smoothstep(dur-ease_out-.6,dur-ease_out+.2,scenic_t))
  var title_txt=str(scenic.get("title",""))
  if is_instance_valid(title_main) and title_txt!="":
   title_main.text=title_txt
   title_main.visible=t_alpha>.005
   title_main.modulate.a=t_alpha
   title_line.visible=t_alpha>.005
   title_line.modulate.a=t_alpha*.85
   title_sub.text=str(scenic.get("sub",""))
   title_sub.visible=t_alpha>.005 and title_sub.text!=""
   title_sub.modulate.a=t_alpha*.88
  if is_instance_valid(skip_lbl):
   skip_lbl.visible=scenic_t>.8 and scenic_t<dur-ease_out
  if scenic_t>=dur:
   scenic=null
   if is_instance_valid(title_main):
    title_main.visible=false
    title_line.visible=false
    title_sub.visible=false
   if is_instance_valid(skip_lbl):skip_lbl.visible=false
 sky_gaze=lerpf(sky_gaze,want_gaze,1.-exp(-dt*4.5))

func apply_camera(dt:float):
 # 1. Forced Scenic Focus Camera (highest priority during story scenic beats!)
 if scenic!=null:
  var dur=float(scenic.get("dur",7.6))
  var ease_in=1.45
  var ease_out=1.25
  var w=smoothstep(0.,ease_in,scenic_t)*(1.-smoothstep(dur-ease_out,dur,scenic_t))
  # Subtle slow upward drift while gazing at the stars for genuine cinema feel
  var drift_t=clampf((scenic_t-ease_in)/maxf(.1,dur-ease_in-ease_out),0.,1.)
  var goal_pos=scenic_cam_pos+Vector3(0.,-.18*drift_t,0.)
  var goal_look=scenic_look_pt+Vector3(0.,4.2*drift_t,0.)
  var goal_xf=Transform3D(Basis.IDENTITY,goal_pos).looking_at(goal_look,Vector3.UP)
  var cur_xf=h.cam.global_transform
  var base_xf=scenic_start_xf if scenic_t<ease_in else cur_xf
  var q0=Quaternion(base_xf.basis.orthonormalized())
  var q1=Quaternion(goal_xf.basis.orthonormalized())
  var blended_pos=base_xf.origin.lerp(goal_xf.origin,w)
  var blended_rot=Basis(q0.slerp(q1,w))
  h.cam.global_transform=Transform3D(blended_rot,blended_pos)
  h.cam.fov=lerpf(scenic_start_fov if scenic_t<ease_in else h.cam.fov,56.,w)
  return

 # 2. Smooth Over-The-Right-Shoulder Aiming Camera on Yuuri with recoil spring & micro shake!
 if aim_blend>.01 and yuuri_armed and not h.driving and h.stroll and h.stroll.active:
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
 if disabled:return
 if h.driving or h.flying or h.state!="play" or not h.stroll or not h.stroll.active:
  if yuuri_armed and h.state!="bag":return_rifle_immediate()
  aiming=false
  aim_toggle=false
 if not yuuri_armed:
  aiming=false
  aim_toggle=false
 var aim_goal=1. if aiming and reload_t<0. else 0.
 aim_blend=lerpf(aim_blend,aim_goal,1.-exp(-dt*13.))
 if absf(aim_blend-aim_goal)<.004:aim_blend=aim_goal
 fire_cd=maxf(0.,fire_cd-dt)
 hit_flash=maxf(0.,hit_flash-dt)
 hit_marker_t=maxf(0.,hit_marker_t-dt)
 bloom=lerpf(bloom,0.,1.-exp(-dt*9.))
 # Critically damped camera recoil spring recovery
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
   if sfx_bolt and not h.silent_test:sfx_bolt.play()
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
 if ration_hide_t>=0.:
  ration_hide_t-=dt
  if ration_hide_t<=0. and is_instance_valid(ration_node):
   ration_node.visible=false
   ration_hide_t=-1.
 if h.stroll and h.stroll.active:
  h.stroll.yuuri.aim_w=aim_blend
  h.stroll.yuuri.aim_pitch=clampf(h.pitch,-.95,1.05)
  h.stroll.yuuri.aim_yaw=h.player.rotation.y+PI
 apply_chapter_sky(false)
 _check_triggers()
 _tick_scenic(dt)
 _tick_subtitles(dt)
 _tick_cans(dt)

 # Update contextual prompt & dynamic aiming crosshair / hit-marker / mag UI
 if is_instance_valid(prompt_bg) and is_instance_valid(prompt_lbl):
  var ptxt=""
  if scenic==null and not aiming and h.state=="play":
   if _can_pickup_ration():ptxt="F   捡起干粮"
   elif _can_return_rifle():ptxt="F   把枪放回车上"
   elif _can_take_rifle():ptxt="F   尤莉从车上取枪"
   elif _can_reset_cans():ptxt="F   重新摆好罐子"
  prompt_bg.visible=ptxt!=""
  prompt_lbl.visible=ptxt!=""
  if ptxt!="":prompt_lbl.text=ptxt
 if is_instance_valid(aim_ui):
  var show_aim=(aim_blend>.22 or reload_t>=0.) and yuuri_armed and h.state=="play" and scenic==null
  aim_ui.visible=show_aim
  if show_aim:
   var on_target=not _find_aim_can(h.cam.global_position,-h.cam.global_basis.z.normalized()).is_empty()
   var col=Color(1.,.82,.35,1.) if (on_target or hit_flash>0.) else Color(.95,.98,1.,.88)
   var move_sp=h.stroll.velocity.length() if h.stroll else 0.
   var gap=8.+clampf(move_sp*2.2,0.,8.)+bloom*15.+(1.-aim_blend)*14.
   var cx=720.
   var cy=405.
   if aim_parts.size()==5:
    aim_parts[0].color=col
    aim_parts[1].position=Vector2(cx-gap-11.,cy-1.)
    aim_parts[2].position=Vector2(cx+gap,cy-1.)
    aim_parts[3].position=Vector2(cx-1.,cy-gap-11.)
    aim_parts[4].position=Vector2(cx-1.,cy+gap)
    for r in aim_parts:
     r.color=col
     r.visible=aim_blend>.25
   var hm_a=clampf(hit_marker_t/.20,0.,1.)
   for hm in hit_marks:
    hm.color=Color(1.,.84,.36,hm_a)
   if is_instance_valid(ammo_lbl):
    var reserve=h.bag.count_of("ammo") if h.bag else 0
    ammo_lbl.text="换弹中…" if reload_t>=0. else "%d / %d"%[mag,reserve]
    ammo_lbl.add_theme_color_override("font_color",Color(1.,.55,.45,1.) if mag==0 and reload_t<0. else h.PAPER)
