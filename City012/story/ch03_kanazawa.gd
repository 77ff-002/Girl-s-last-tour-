extends "res://story/chapter_base.gd"
# Episode 3 ("Encounter / City / Streetlights") — Kanazawa, Collapsed Building,
# Fuel Depot, Relay Tower Elevator Repair, Mid-Ride Tilt & Map Scatter,
# Upper-Tier Streetlamp Ignition Cascade, Ration Sharing, Camera Gift & Farewell.
# Fully self-contained ChapterBase plugin: zero hardcoded EP03 IDs in story28/guide28/audio28!

const Sfx=preload("res://sfx_synth.gd")

const CIGARETTE_POS=Vector3(-816.8,152.07,1022.0)
const KANAZAWA_MEET_POS=Vector3(-796.4,152.0,970.4)
const LOOKOUT=Vector3(-816.8,152.07,1049.4)
const WARD_ENTRY=Vector3(-1031,152,966)
const DEPOT_POS=Vector3(-1012.0,152.0,966.0)
const TOWER_CTRL_POS=Vector3(-1130.4,152.05,887.5)
const UPPER_LAMPS_POS=Vector3(-1131.16,352.,929.86)
const UPPER_SHARE_POS=Vector3(-1105.61,352.,943.61)
const FAREWELL_WALK_END=Vector3(-1057.81,352.,946.08)

const REPAIR_PARTS=[
 {"id":"gear","name":"旧传动齿轮","pos":Vector3(-1152.7,152.05,913.)},
 {"id":"fuse","name":"继电器保险盒","pos":Vector3(-1119.35,152.05,918.)},
 {"id":"clamp","name":"钢缆锁扣","pos":Vector3(-1125.45,152.05,892.)},
]

# All 18 curated EP03 vocal beats with verbatim / anime-faithful timestamped subtitles.
# Speaker IDs: 0 = 千户, 1 = 尤莉, 2 = 金泽.
const BEATS=[
 {
  "id":"ep3_road_bridge",
  "pos":LOOKOUT,
  "radius":35.0,
  "voice":"ep03_01",
  "cues":[
   [0.0,2.3,1,"怎么样，找到桥了吗？"],
   [8.2,9.8,1,"看来没有啊。"],
   [10.2,12.8,0,"最好是能想办法过去。"],
  ],
 },
 {
  "id":"ep3_cigarette",
  "pos":CIGARETTE_POS,
  "radius":3.8,
  "wait_quiet":true,
  "voice":"ep03_02",
  "cues":[
   [0.2,1.3,1,"这是啥？"],
   [1.5,2.6,0,"香烟。"],
   [3.2,4.8,0,"火还没灭……"],
   [5.0,8.0,1,"这东西会自己着火么？"],
   [8.2,9.1,0,"不会啊。"],
   [10.4,11.6,0,"周围有人。"],
   [13.2,14.2,1,"小千！"],
  ],
 },
 {
  "id":"ep3_collapse",
  "pos":Vector3(-818.0,152.07,1004.0),
  "radius":7.0,
  "voice":"ep03_03",
  "cues":[],
 },
 {
  "id":"ep3_spot_kanazawa",
  "pos":Vector3(-804.0,152.0,982.0),
  "radius":24.0,
  "requires":"ep3_collapse",
  "wait_quiet":true,
  "voice":"ep03_04",
  "cues":[
   [1.7,3.3,0,"尤，你没事吧？"],
   [5.2,6.3,1,"也许吧……"],
   [6.5,7.8,0,"怎么了这是……"],
  ],
 },
 {
  "id":"ep3_kanazawa_cough",
  "pos":KANAZAWA_MEET_POS,
  "radius":7.0,
  "requires":"ep3_collapse",
  "wait_quiet":true,
  "voice":"ep03_05",
  "start_sec":9.8,
  "cues":[
   [10.2,16.0,2,"咳、咳咳……！"],
   [17.0,18.1,1,"你没事吧？"],
   [22.2,25.6,2,"抱歉……好久没见到人了，话都不会说了。"],
  ],
 },
 {
  "id":"ep3_kanazawa_bridge",
  "pos":KANAZAWA_MEET_POS,
  "radius":26.0,
  "requires":"ep3_kanazawa_cough",
  "wait_quiet":true,
  "voice":"ep03_06",
  "cues":[
   [0.2,1.6,0,"引爆器……"],
   [2.5,4.6,0,"炸倒大楼的是你吗？"],
   [4.7,6.8,2,"嗯，是我干的。"],
   [7.7,10.1,2,"因为想在这里建一座桥。"],
   [11.2,14.1,2,"没想到周围会有人。"],
  ],
 },
 {
  "id":"ep3_intro_ride",
  "pos":Vector3(-905.0,163.7,966.0),
  "radius":26.0,
  "requires":"ep3_kanazawa_bridge",
  "wait_quiet":true,
  "voice":"ep03_07",
  "cues":[
   [1.0,5.2,2,"说起来，还没问过你们的名字呢。"],
   [5.2,8.2,0,"我叫千户，她是尤莉。"],
   [8.5,10.6,2,"这样啊，请多关照。"],
   [11.0,12.7,1,"请多关照。"],
  ],
 },
 {
  "id":"ep3_spot_depot",
  "pos":Vector3(-980.0,152.0,966.0),
  "radius":24.0,
  "requires":"ep3_intro_ride",
  "wait_quiet":true,
  "voice":"ep03_08",
  "cues":[
   [0.3,2.0,1,"真的有啊！"],
   [2.2,5.2,2,"应该是这附近最后一个了吧。"],
   [5.4,8.2,0,"好气派的加油设施。"],
  ],
 },
 {
  "id":"ep3_depot_talk",
  "pos":WARD_ENTRY,
  "radius":14.0,
  "requires":"ep3_spot_depot",
  "wait_quiet":true,
  "voice":"ep03_09",
  "cues":[
   [0.3,7.5,0,"不过多亏金泽的地图，一下子就找到能加油的地方了，算是互帮互助吧。"],
   [9.1,12.6,1,"这附近住宅一样的建筑真多啊。"],
   [12.7,18.4,2,"通往上层的联络塔周围，曾经是人口密集的地方。"],
   [18.8,21.3,2,"但现在已经没有人了。"],
   [21.6,25.5,1,"那以前住在这里的人，建起了那座塔吗？"],
   [25.7,27.9,2,"不，应该不是吧。"],
   [28.2,32.8,2,"建造这座阶层都市的，是更久远以前的人类。"],
   [33.2,40.3,2,"我觉得我们的祖先，只不过是住进了古人建好的设施里罢了。"],
   [40.6,42.1,0,"原来如此……"],
  ],
 },
 {
  "id":"ep3_tower_arrive",
  "pos":Vector3(-1136.0,152.0,932.0),
  "radius":18.0,
  "requires":"ep3_depot_talk",
  "wait_quiet":true,
  "voice":"ep03_10",
  "cues":[
   [1.5,3.8,1,"哇——好大啊！"],
   [4.5,6.0,0,"好高……"],
   [7.2,11.7,1,"喂，上去以后，上面那层也要画地图吗？"],
   [12.0,13.5,2,"嗯。"],
   [14.0,17.6,1,"总觉得金泽挺开心的嘛，精神十足的样子。"],
   [18.0,19.7,2,"是吗。"],
  ],
 },
 {
  "id":"ep3_lift_check",
  "pos":Vector3(-1136.0,152.0,925.0),
  "radius":16.0,
  "requires":"ep3_tower_arrive",
  "wait_quiet":true,
  "voice":"ep03_11",
  "cues":[
   [0.3,4.3,2,"据说原本的升降机是装在塔内部的，"],
   [4.8,8.2,2,"但好像谁也不知道该怎么启动它。"],
   [8.7,11.4,2,"所以才造了这个。"],
   [13.2,16.9,2,"不过那恐怕也是至少一百年前的事了。"],
   [17.2,18.7,0,"好古老啊。"],
  ],
 },
 # Triggered on demand when boarding the repaired elevator (pos far out of passive range).
 {
  "id":"ep3_lift_ride",
  "pos":Vector3(-1136.0,9999.0,882.0),
  "radius":1.0,
  "voice":"ep03_12",
  "cues":[
   [1.4,4.2,0,"上升途中不会突然坏掉吧……"],
   [4.4,5.8,2,"谁知道呢。"],
   [6.0,7.6,1,"不会的吧。"],
   [7.8,9.6,2,"你还真是乐观啊。"],
   [9.8,12.7,0,"这家伙乐观过头，脑子里的螺丝都松了。"],
   [13.1,14.3,1,"嘿嘿——"],
  ],
 },
 {
  "id":"ep3_lift_malfunction",
  "pos":Vector3(-1136.0,9999.0,882.0),
  "radius":1.0,
  "voice":"ep03_13",
  "cues":[
   [0.5,2.5,1,"小千你咋了？"],
   [3.5,5.5,0,"没什么……"],
   [5.5,7.5,1,"不用硬是站起来啦。"],
   [7.5,9.0,0,"没事的啦。"],
   [11.5,13.5,2,"你怕高吗？"],
   [13.5,15.5,0,"为什么没有护栏网啊……"],
   [15.5,17.0,1,"多好的景色啊。"],
   [18.0,21.0,2,"大概是觉得浪费材料吧。"],
   [22.5,25.0,0,"万一电梯倾斜，掉下去了怎么办！"],
   [25.5,27.0,0,"这扶手根本拦不住！"],
   [27.5,30.0,1,"哪会那么容易倾斜的啊。"],
   [33.8,35.2,0,"真斜啦！！"],
   [36.0,37.5,0,"金泽快关掉！"],
  ],
 },
 {
  "id":"ep3_lift_ok",
  "pos":Vector3(-1136.0,9999.0,882.0),
  "radius":1.0,
  "voice":"ep03_14",
  "cues":[
   [0.5,3.0,2,"可能是轨道上卡了什么东西吧。"],
   [3.5,5.0,0,"没受伤吧？"],
   [5.0,6.6,1,"没事。"],
  ],
 },
 {
  "id":"ep3_maps_fall",
  "pos":Vector3(-1136.0,9999.0,882.0),
  "radius":1.0,
  "voice":"ep03_15",
  "cues":[
   [1.5,2.6,2,"我的地图！！"],
   [6.0,7.3,0,"笨蛋！！"],
  ],
 },
 {
  "id":"ep3_lamps_on",
  "pos":UPPER_LAMPS_POS,
  "radius":24.0,
  "requires":"ep3_maps_fall",
  "wait_quiet":true,
  "voice":"ep03_16",
  "cues":[
   [3.4,4.6,0,"是路灯……"],
   [4.9,6.0,0,"还能亮起来啊。"],
  ],
 },
 {
  "id":"ep3_share_food",
  "pos":UPPER_SHARE_POS,
  "radius":6.0,
  "requires":"ep3_lamps_on",
  "wait_quiet":true,
  "voice":"ep03_17",
  "cues":[
   [0.5,1.6,1,"金泽。"],
   [4.0,5.1,1,"这个给你。"],
   [6.0,7.5,1,"水果味的。"],
   [12.5,14.0,1,"就算没有意义，"],
   [14.5,16.6,1,"偶尔也会觉得活着挺好的。"],
   [18.0,19.6,2,"就这样的世界吗？"],
   [20.0,20.9,1,"大概吧。"],
   [21.0,23.6,1,"你看景色也这么漂亮。"],
   [28.5,29.4,2,"好吃。"],
   [29.5,30.4,1,"是吧。"],
   [33.0,34.4,1,"谢谢。"],
  ],
 },
 {
  "id":"ep3_camera_farewell",
  "pos":UPPER_SHARE_POS,
  "radius":22.0,
  "requires":"ep3_share_food",
  "wait_quiet":true,
  "voice":"ep03_18",
  "cues":[
   [0.0,4.1,2,"对了，就算是感谢你们分给我的食物。"],
   [5.5,6.6,2,"这是成影仪。"],
   [7.0,8.1,0,"就是照相机么？"],
   [8.5,10.0,2,"没错。"],
   [10.5,12.6,2,"拿去随便用吧。"],
   [13.0,14.2,0,"谢谢。"],
   [16.5,17.4,2,"再见了。"],
   [17.5,19.0,1,"你要去哪啊？"],
   [19.0,21.1,2,"我要去北边。"],
   [21.5,22.6,0,"是吗。"],
   [24.5,26.6,2,"重新再做地图吧。"],
  ],
 },
]

const INTERACTIONS={
 "ep3_spot_depot":["ep3_refuel"],
 "ep3_lift_check":["ep3_lift_repaired"],
}

# Persistent chapter state
var cigarette_seen=false
var parts_collected={}   # {"gear":true, ...}
var lift_repaired=false
var lamps_lit=false
var camera_received=false
var ch03_done=false

# Runtime setpiece state
var _props_built=false
var acting=preload("res://story/acting52.gd").new()
var _cig_root:Node3D
var _cig_smoke=[]
var _part_nodes={}
var _ctrl_node:Node3D
var _ctrl_beacon:MeshInstance3D
var _repair_sparks=[]
var _repair_spark_t=-1.

# Elevator drama runtime state
var _lift_stage=0        # 0=idle, 1=ep03_12, 2=ep03_13, 3=tilted/ep03_14, 4=maps/ep03_15, 5=blackout, 6=done
var _lift_wait=0.
var _snap_fired=false
var _tilt_cur=0.
var _tilt_target=0.
var _tilt_vel=0.
var _tilt_clock=0.
var _lift_sparks=[]
var _lift_spark_t=-1.
var _maps_root:Node3D
var _falling_maps=[]
var _maps_spawned=false
var _maps_timer=0.
var _sky_phase=-1        # 0=day, 1=dusk, 2=night

# Streetlamp sequential ignition state
var _lamps_indexed=false
var _lamp_groups=[]      # sorted Array of {"dist":float,"lights":[],"bulbs":[],"halos":[],"lit":false,"flicker":0.,"orig_e":[]}
var _lamps_wave_active=false
var _lamps_wave_t=0.
var _lamps_lit_count=0
var _skyline_beacons=[]

# Farewell & camera gift choreography
var share_film
var share_result=""
var share_path=OS.get_executable_path().get_base_dir().path_join("cutscenes/share61.ogv")
var _farewell_started=false
var _farewell_t=0.
var _clock=0.

# Spatial EP03 SFX players
var _sfx_wrench:AudioStreamPlayer3D
var _sfx_snap:AudioStreamPlayer3D
var _sfx_maps:AudioStreamPlayer3D
var _sfx_dock:AudioStreamPlayer3D
var _dock_age=-1.
var _sfx_lamp:AudioStreamPlayer3D

func setup(host,story_dir,root_node):
 super.setup(host,story_dir,root_node)
 if not h.silent_test:
  _sfx_wrench=_make_sfx(Sfx.make_wrench_wav(),-4.5,14.,70.)
  _sfx_snap=_make_sfx(Sfx.make_cable_snap_wav(),-1.5,35.,160.)
  var paper=Sfx.load_pcm("res://bgm/sfx_maps63.wav")
  _sfx_maps=_make_sfx(paper if paper else Sfx.make_paper_flutter_wav(),-6.,5.,62.)
  _sfx_maps.attenuation_filter_cutoff_hz=6800.
  _sfx_maps.attenuation_filter_db=-10.
  var dock=Sfx.load_pcm("res://bgm/sfx_dock63.wav")
  if dock:_sfx_dock=_make_sfx(dock,-11.,5.,45.)
  _sfx_lamp=_make_sfx(Sfx.make_lamp_switch_wav(),-7.5,24.,120.)

func _make_sfx(stream:AudioStream,vol_db:float,unit_sz:float,max_d:float)->AudioStreamPlayer3D:
 var a=AudioStreamPlayer3D.new()
 a.stream=stream
 a.volume_db=vol_db
 a.unit_size=unit_sz
 a.max_distance=max_d
 a.max_db=0.
 a.panning_strength=1.45
 root.add_child(a)
 return a

func _play_sfx(a:AudioStreamPlayer3D,pos:Vector3,pitch:float=1.):
 if not a or h.silent_test:return
 a.global_position=pos
 a.pitch_scale=pitch
 a.play()

func chapter_id()->String:
 return "ch03"

func voice_dir()->String:
 return "ep03"

func get_beats()->Array:
 return BEATS

func get_interactions()->Dictionary:
 return INTERACTIONS

func get_playlist()->Array:
 return ["bgm_main","bgm_silence","bgm_end"]

func is_done()->bool:
 return ch03_done

# Development chapter bookmarks use safe deck points, not the actor,
# control box or the unreachable Y=9999 elevator trigger placeholders.
func preview_landing(i):
 match i:
  0:return [Vector3(-815,152.07,1051),.35,LOOKOUT]
  1:return [Vector3(-820.4,152.07,1027),0.,Vector3(-818,152.07,1023)]
  2:return [BEATS[i].pos,0.,null]
  3,4,5:return [Vector3(-807.6,152.07,985),-.6,Vector3(-801,152.07,976.8)]
  9:return [Vector3(-1136,152,941),0.,null]
  10:return [BEATS[i].pos,0.,null]
  11,12,13,14:return [h.city.lower,PI,null]
  15:return [UPPER_LAMPS_POS,-2.4,null]
  16,17:return [UPPER_SHARE_POS+Vector3(-5.,0.,-1.4),-1.83,UPPER_SHARE_POS]
 return [BEATS[i].pos,PI*.5,null]

func preview_start(i):
 _ensure_props()
 var c=h.city
 if i>=4 and i<=5:
  c.breach.guest.appear(h)
  c.breach.guest.align_body(h.bike)
 if i>=8 and h.bag:h.bag.fuel_pct=100.
 if i>=11 and i<=14:
  c.begin_lift()
  _lift_stage=i-10
  c.lift_phase=[0.,.23,.49,.49][i-11]
  c.lift_rate_scale=.42 if i==11 else .22
  c.lift_story_locked=true
  if i>=13:
   _snap_fired=true
   c.lift_paused_by_story=true
   _tilt_cur=.34
   _tilt_target=.34
   c.lift_tilt_rad=.34
  c.ride_tick(0.)
 if i==15:_set_all_lamps_state(false)
 if i>=16:
  c.breach.guest.seat=0.
  c.breach.guest.foot=UPPER_SHARE_POS+Vector3(1.7,0.,-.4)
  _set_all_lamps_state(true)
 dir_ref.trigger_beat(BEATS[i])

func _qa_bypass()->bool:
 if not h or not h.city:return true
 if h.city.trip.short_trip:return true
 var args=OS.get_cmdline_user_args()
 return ("--ep41" in args) or ("--dev44" in args)

func _ch03_active()->bool:
 if not dir_ref or not h or not h.city:return false
 if dir_ref.disabled or _qa_bypass():return false
 if ch03_done:return false
 if dir_ref.reached("ep3_road_bridge"):return true
 if dir_ref.ch02!=null and (dir_ref.ch02.is_done() or dir_ref.ch02.fish_picked):return true
 var p=h.player.position
 return p.x<-540. and p.y>=140. and p.y<=380.

func _kanazawa_pos()->Vector3:
 if h and h.city and h.city.breach and h.city.breach.guest:
  var kb=h.city.breach.guest.body
  if is_instance_valid(kb) and kb.visible:
   return kb.global_position
 return KANAZAWA_MEET_POS

func _parts_count()->int:
 return parts_collected.size()

func save_state(out:Dictionary):
 out["ep3_cig"]=cigarette_seen
 out["ep3_parts"]=parts_collected.keys()
 out["ep3_repaired"]=lift_repaired
 out["ep3_lamps"]=lamps_lit
 out["ep3_cam"]=camera_received
 out["ep3_done"]=ch03_done

func load_state(data:Dictionary):
 cigarette_seen=bool(data.get("ep3_cig",false)) or dir_ref.reached("ep3_cigarette")
 if dir_ref.reached("ep3_road_bridge"):
  dir_ref.manual_sky_override=false
  h.city.breach.story_gated=_ch03_active() and not dir_ref.reached("ep3_kanazawa_bridge")
 parts_collected.clear()
 for k in data.get("ep3_parts",[]):
  parts_collected[str(k)]=true
 lift_repaired=bool(data.get("ep3_repaired",false)) or dir_ref.reached("ep3_lift_repaired")
 lamps_lit=bool(data.get("ep3_lamps",false)) or dir_ref.reached("ep3_lamps_on")
 camera_received=bool(data.get("ep3_cam",false)) or dir_ref.reached("ep3_camera_farewell")
 ch03_done=bool(data.get("ep3_done",false)) or dir_ref.reached("ep3_camera_farewell")
 if dir_ref.reached("ep3_maps_fall"):_lift_stage=6
 if camera_received and h and h.city and h.city.breach:
  h.city.breach.guest.camera_gifted=true
 _sync_props_visibility()
 if lamps_lit and _lamps_indexed:
  _set_all_lamps_state(true)

func dispose():
 if is_instance_valid(share_film):
  share_film.free()
  share_film=null
 acting.release(self)
 acting=null
 if is_instance_valid(_cig_root):_cig_root.queue_free()
 if is_instance_valid(_ctrl_node):_ctrl_node.queue_free()
 if is_instance_valid(_maps_root):_maps_root.queue_free()
 for k in _part_nodes:
  if is_instance_valid(_part_nodes[k]):_part_nodes[k].queue_free()
 for sp in _repair_sparks:
  if is_instance_valid(sp.node):sp.node.queue_free()
 for sp in _lift_sparks:
  if is_instance_valid(sp.node):sp.node.queue_free()
 for b in _skyline_beacons:
  if is_instance_valid(b):b.queue_free()
 _cig_smoke.clear()
 _part_nodes.clear()
 _repair_sparks.clear()
 _lift_sparks.clear()
 _falling_maps.clear()
 _lamp_groups.clear()
 _skyline_beacons.clear()
 _sfx_wrench=null
 _sfx_snap=null
 _sfx_maps=null
 _sfx_dock=null
 _sfx_lamp=null
 super.dispose()

# ---------- Props: Smoking Cigarette Butt, 3 Tower Repair Parts, Control Panel, Upper Streetlamps ----------

func _ensure_props():
 if _props_built or not h or not h.city:return
 _props_built=true
 _build_cigarette()
 _build_repair_parts()
 _build_control_box()
 _index_upper_lamps()
 _sync_props_visibility()

func _ground_at(p:Vector3)->Vector3:
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*4.,p-Vector3.UP*6.,1,[h.player.get_rid()]))
 return hit.position if hit else p

func _build_cigarette():
 _cig_root=Node3D.new()
 _cig_root.name="Ep03Cigarette"
 _cig_root.position=_ground_at(CIGARETTE_POS)+Vector3.UP*.02
 root.add_child(_cig_root)
 # Tiny white paper tube + tan filter + glowing orange ember tip
 var body_m=MeshInstance3D.new()
 var cm=CylinderMesh.new()
 cm.top_radius=.011
 cm.bottom_radius=.011
 cm.height=.14
 body_m.mesh=cm
 var bmat=StandardMaterial3D.new()
 bmat.albedo_color=Color("ece8dd")
 body_m.material_override=bmat
 body_m.rotation=Vector3(0.,.42,PI*.48)
 _cig_root.add_child(body_m)
 var filter_m=MeshInstance3D.new()
 var fm=CylinderMesh.new()
 fm.top_radius=.012
 fm.bottom_radius=.012
 fm.height=.048
 filter_m.mesh=fm
 var fmat=StandardMaterial3D.new()
 fmat.albedo_color=Color("c88c4b")
 filter_m.material_override=fmat
 filter_m.position=Vector3(-.055,0.,.022)
 filter_m.rotation=Vector3(0.,.42,PI*.48)
 _cig_root.add_child(filter_m)
 var ember=MeshInstance3D.new()
 var em=SphereMesh.new()
 em.radius=.014
 em.height=.028
 ember.mesh=em
 var emat=StandardMaterial3D.new()
 emat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 emat.albedo_color=Color(1.,.48,.16)
 emat.emission_enabled=true
 emat.emission=Color(1.,.42,.12)
 emat.emission_energy_multiplier=3.2
 ember.material_override=emat
 ember.position=Vector3(.068,.006,-.028)
 _cig_root.add_child(ember)
 # Soft vertical white smoke wisps rising from the still-lit butt
 var smat=StandardMaterial3D.new()
 smat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 smat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 smat.albedo_color=Color(.92,.95,.98,.32)
 smat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 var sq=QuadMesh.new()
 sq.size=Vector2(.14,.14)
 for i in 7:
  var p_n=MeshInstance3D.new()
  p_n.mesh=sq
  p_n.material_override=smat.duplicate()
  p_n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  _cig_root.add_child(p_n)
  _cig_smoke.append({"node":p_n,"phase":float(i)/7.})

func _build_repair_parts():
 var mat_brass=StandardMaterial3D.new()
 mat_brass.albedo_color=Color("b68b4a")
 mat_brass.metallic=.65
 mat_brass.roughness=.36
 var mat_steel=StandardMaterial3D.new()
 mat_steel.albedo_color=Color("627079")
 mat_steel.metallic=.72
 mat_steel.roughness=.32
 var mat_crate=StandardMaterial3D.new()
 mat_crate.albedo_color=Color("4b5752")
 mat_crate.roughness=.78
 var mat_glow=StandardMaterial3D.new()
 mat_glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat_glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 mat_glow.albedo_color=Color(1.,.86,.56,.46)
 mat_glow.emission_enabled=true
 mat_glow.emission=Color(.99,.67,.24)
 mat_glow.emission_energy_multiplier=1.35
 for part in REPAIR_PARTS:
  var holder=Node3D.new()
  holder.name="Ep03Part_"+part.id
  holder.position=_ground_at(part.pos)
  root.add_child(holder)
  if part.id=="gear":
   var cyl=MeshInstance3D.new()
   var m=CylinderMesh.new()
   m.top_radius=.24;m.bottom_radius=.24;m.height=.11;m.radial_segments=12
   cyl.mesh=m;cyl.material_override=mat_brass
   cyl.position=Vector3(0.,.14,0.);cyl.rotation=Vector3(.35,.2,0.)
   holder.add_child(cyl)
   for j in 12:
    var tooth=MeshInstance3D.new()
    tooth.mesh=BoxMesh.new()
    tooth.mesh.size=Vector3(.069,.097,.089)
    tooth.material_override=mat_brass
    var rot=Basis(Vector3.UP,j*TAU/12.)
    tooth.transform=Transform3D(rot,rot.z*.262)
    cyl.add_child(tooth)
   var hub=MeshInstance3D.new()
   var hm=CylinderMesh.new()
   hm.top_radius=.09;hm.bottom_radius=.09;hm.height=.18
   hub.mesh=hm;hub.material_override=mat_steel
   hub.position=Vector3(0.,.15,0.);hub.rotation=Vector3(.35,.2,0.)
   holder.add_child(hub)
  elif part.id=="fuse":
   var box=MeshInstance3D.new()
   var bm=BoxMesh.new()
   bm.size=Vector3(.42,.26,.30)
   box.mesh=bm;box.material_override=mat_crate
   box.position=Vector3(0.,.14,0.);box.rotation.y=.48
   holder.add_child(box)
   var dial=MeshInstance3D.new()
   var dm=BoxMesh.new()
   dm.size=Vector3(.18,.10,.06)
   dial.mesh=dm;dial.material_override=mat_brass
   dial.position=Vector3(0.,.28,0.);dial.rotation.y=.48
   holder.add_child(dial)
  else:
   var bar=MeshInstance3D.new()
   var b2=BoxMesh.new()
   b2.size=Vector3(.48,.14,.22)
   bar.mesh=b2;bar.material_override=mat_steel
   bar.position=Vector3(0.,.10,0.);bar.rotation.y=-.36
   holder.add_child(bar)
   var bolt=MeshInstance3D.new()
   var bm2=CylinderMesh.new()
   bm2.top_radius=.08;bm2.bottom_radius=.08;bm2.height=.26
   bolt.mesh=bm2;bolt.material_override=mat_brass
   bolt.position=Vector3(.12,.14,0.)
   holder.add_child(bolt)
  # Subtle warm discovery glint ring so players easily spot the mechanical parts on concrete
  var ring=MeshInstance3D.new()
  var rm=TorusMesh.new()
  rm.inner_radius=.32;rm.outer_radius=.38
  ring.mesh=rm;ring.material_override=mat_glow
  ring.position=Vector3(0.,.06,0.)
  ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  holder.add_child(ring)
  _part_nodes[part.id]=holder

func _build_control_box():
 _ctrl_node=Node3D.new()
 _ctrl_node.name="Ep03LiftControlBox"
 _ctrl_node.position=_ground_at(TOWER_CTRL_POS)
 root.add_child(_ctrl_node)
 var post=MeshInstance3D.new()
 var pm=BoxMesh.new()
 pm.size=Vector3(.48,1.35,.34)
 post.mesh=pm
 var pmat=StandardMaterial3D.new()
 pmat.albedo_color=Color("4a4742")
 pmat.roughness=.75
 post.material_override=pmat
 post.position=Vector3(0.,.68,0.)
 _ctrl_node.add_child(post)
 _ctrl_beacon=MeshInstance3D.new()
 var lm=SphereMesh.new()
 lm.radius=.085;lm.height=.17
 _ctrl_beacon.mesh=lm
 var lmat=StandardMaterial3D.new()
 lmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 lmat.albedo_color=Color(1.,.32,.18)
 lmat.emission_enabled=true
 lmat.emission=Color(1.,.28,.14)
 lmat.emission_energy_multiplier=2.8
 _ctrl_beacon.material_override=lmat
 _ctrl_beacon.position=Vector3(0.,1.18,.18)
 _ctrl_node.add_child(_ctrl_beacon)

func _index_upper_lamps():
 if _lamps_indexed or not h or not h.city or h.city.places.size()<3:return
 _lamps_indexed=true
 _lamp_groups.clear()
 var site=h.city.places[2]
 var dock_world=h.city.upper_port
 var lights=[]
 var bulbs=[]
 for l in site.find_children("*","OmniLight3D",true,false):
  if l.global_position.y>345.:
   lights.append(l)
 for m in site.find_children("*","MeshInstance3D",true,false):
  if not m.mesh:continue
  if m.global_position.y>353.5 and m.global_position.y<365.:
   var mat=m.material_override
   if mat is StandardMaterial3D and mat.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED:
    bulbs.append(m)
 # Group nearby bulb + light pairs into sequential distance rings from the elevator exit
 var buckets={}
 for b in bulbs:
  var d=dock_world.distance_to(b.global_position)
  var ring_idx=int(floor(d/14.))
  if not buckets.has(ring_idx):
   buckets[ring_idx]={"dist":d,"lights":[],"bulbs":[],"halos":[],"lit":true,"flicker":0.,"orig_e":[],"orig_c":[]}
  buckets[ring_idx].bulbs.append(b)
  var sm=b.material_override.duplicate()
  b.material_override=sm
  buckets[ring_idx].orig_c.append(sm.albedo_color)
  # Soft radial-gradient anime bokeh bloom halo billboard around each lamp head
  var halo=MeshInstance3D.new()
  var hm=QuadMesh.new()
  hm.size=Vector2(4.6,4.6)
  halo.mesh=hm
  var htex=GradientTexture2D.new()
  htex.width=64;htex.height=64
  htex.fill=GradientTexture2D.FILL_RADIAL
  htex.fill_from=Vector2(.5,.5)
  htex.fill_to=Vector2(1.,.5)
  htex.gradient=Gradient.new()
  htex.gradient.offsets=PackedFloat32Array([0.,.24,.58,1.])
  htex.gradient.colors=PackedColorArray([Color(1.,.99,.88,.72),Color(.82,.96,.92,.36),Color(.55,.86,.92,.11),Color(.4,.78,.88,0.)])
  var hmat=StandardMaterial3D.new()
  hmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  hmat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  hmat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  hmat.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
  hmat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
  hmat.albedo_texture=htex
  hmat.albedo_color=Color(1.,1.,1.,1.)
  hmat.render_priority=116
  halo.material_override=hmat
  halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  halo.position=Vector3(0.,-.18,0.)
  b.add_child(halo)
  buckets[ring_idx].halos.append(halo)
 for l in lights:
  var d=dock_world.distance_to(l.global_position)
  var ring_idx=int(floor(d/14.))
  if not buckets.has(ring_idx):
   buckets[ring_idx]={"dist":d,"lights":[],"bulbs":[],"halos":[],"lit":true,"flicker":0.,"orig_e":[],"orig_c":[]}
  buckets[ring_idx].lights.append(l)
  buckets[ring_idx].orig_e.append(l.light_energy)
 var keys=buckets.keys()
 keys.sort()
 for k in keys:
  _lamp_groups.append(buckets[k])
 # Distant nocturnal city viaduct beacon clusters waking up in the deep cyan-teal mist!
 var beacon_coords=[
  Vector3(-945,356,938),Vector3(-910,356,938),Vector3(-875,356,938),
  Vector3(-1000,358,780),Vector3(-1000,358,720),Vector3(-1000,358,660),
  Vector3(-1060,310,810),Vector3(-960,295,840),Vector3(-1090,322,760),
  Vector3(-920,382,780),Vector3(-840,395,860),Vector3(-1010,370,610),
 ]
 var bm=SphereMesh.new()
 bm.radius=1.45;bm.height=2.9
 for i in beacon_coords.size():
  var n=MeshInstance3D.new()
  n.mesh=bm
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  mat.albedo_color=Color(.95,.96,.78,.58) if i%3==0 else Color(.72,.94,.96,.52)
  n.material_override=mat
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  n.position=beacon_coords[i]
  n.visible=false
  root.add_child(n)
  _skyline_beacons.append(n)

func _set_lamp_group_power(grp:Dictionary,power:float):
 var p=clampf(power,0.,1.)
 for i in grp.lights.size():
  if is_instance_valid(grp.lights[i]):
   grp.lights[i].light_energy=grp.orig_e[i]*p*2.35
   grp.lights[i].omni_range=maxf(grp.lights[i].omni_range,18.)
   grp.lights[i].light_color=Color("d2f2e8")
 for i in grp.bulbs.size():
  if is_instance_valid(grp.bulbs[i]):
   var sm:StandardMaterial3D=grp.bulbs[i].material_override
   var lit_c=Color(.98,.99,.88).lerp(grp.orig_c[i],.35)
   sm.albedo_color=Color("263036").lerp(lit_c,p)
   sm.emission=lit_c
   sm.emission_energy_multiplier=2.2*p
 for halo in grp.halos:
  if is_instance_valid(halo):
   halo.visible=p>.04
   halo.scale=Vector3.ONE*lerpf(.55,1.15,p)
   halo.material_override.albedo_color.a=p

func _set_all_lamps_state(on:bool):
 for grp in _lamp_groups:
  grp.lit=on
  _set_lamp_group_power(grp,1. if on else 0.)
 for b in _skyline_beacons:
  if is_instance_valid(b):b.visible=on and _ch03_active()

func _sync_props_visibility():
 var active=_ch03_active()
 if is_instance_valid(_cig_root):
  _cig_root.visible=active and not cigarette_seen and not dir_ref.reached("ep3_collapse")
 var show_parts=active and dir_ref.reached("ep3_tower_arrive") and not lift_repaired
 for part in REPAIR_PARTS:
  var n=_part_nodes.get(part.id)
  if is_instance_valid(n):
   n.visible=show_parts and not parts_collected.has(part.id)
 if is_instance_valid(_ctrl_node):
  _ctrl_node.visible=active and dir_ref.reached("ep3_tower_arrive")
 if is_instance_valid(_ctrl_beacon):
  var lm:StandardMaterial3D=_ctrl_beacon.material_override
  if lift_repaired:
   lm.albedo_color=Color(.42,.95,.62)
   lm.emission=Color(.35,.92,.58)
  elif _parts_count()>=REPAIR_PARTS.size():
   lm.albedo_color=Color(1.,.86,.35)
   lm.emission=Color(1.,.78,.28)
  else:
   lm.albedo_color=Color(1.,.32,.18)
   lm.emission=Color(1.,.28,.14)

# ---------- Sky & Weather (Strict Anime EP03 Arc: Overcast Day -> Golden Sunset -> Misty Night) ----------

func apply_sky(instant:bool=false):
 if not _ch03_active() or not h or not h.city:return
 # Wait until the player actually leaves the Dam area before shifting into Episode 3's overcast sky.
 if not dir_ref.reached("ep3_road_bridge") and h.player.position.x>-480.:return
 var air=h.city.air
 var want_phase=0
 if dir_ref.reached("ep3_maps_fall") and h.player.position.y>=349.:
  want_phase=2 # Deep misty blue-teal night on upper tier!
 elif dir_ref.reached("ep3_tower_arrive"):
  want_phase=1 # Warm golden-amber sunset at relay tower & elevator!
 else:
  want_phase=0 # Cold pale overcast day at ravine, collapsed building & fuel depot!
 if want_phase!=_sky_phase or instant:
  _sky_phase=want_phase
  air.set_weather(air.Weather.CLEAR)
  if want_phase==0:
   air.set_light(air.Light.DAY)
  elif want_phase==1:
   air.set_light(air.Light.DUSK)
  else:
   air.set_light(air.Light.NIGHT)
  if instant:
   air.amber=1. if want_phase==1 else 0.
   air.night=1. if want_phase==2 else 0.
   air.sun_angle=.039 if want_phase==1 else (-.31 if want_phase==2 else .77)

# ---------- Interactions & Chalk Callouts ----------

func _find_nearby_part(p:Vector3)->Dictionary:
 if not _ch03_active() or lift_repaired or not dir_ref.reached("ep3_tower_arrive"):return {}
 var best={}
 var best_d=3.2
 for part in REPAIR_PARTS:
  if parts_collected.has(part.id):continue
  var d=p.distance_to(part.pos)
  if d<best_d:
   best_d=d
   best=part
 return best

# EP03 has a physical gate at each change of scene. Keep listening after
# driving out of a small trigger sphere, but never enqueue a later chapter
# action (refuel, board, share, gift) as a passive proximity event.
func check_route_events(p:Vector3):
 if not _ch03_active() or h.city.lifting or dir_ref.is_scenic():return
 var b=h.city.breach
 # A save taken during the blast can have a committed beat and an upright shell.
 if dir_ref.reached("ep3_collapse") and not b.fallen:b.trigger_blast()
 var quay=p.x< -776. and p.x> -837. and p.z>=959. and p.z<1071. and absf(p.y-152.)<6.
 if quay and b.fallen and dir_ref.reached("ep3_kanazawa_cough") and not b.joined and not b.guest.body.visible:
  b.guest.appear(h)
 if dir_ref.clip_playing:return
 if not dir_ref.reached("ep3_road_bridge"):
  if quay:
   _trigger_by_id("ep3_road_bridge")
  return
 if not dir_ref.reached("ep3_cigarette"):
  if quay and p.z<1016.:_trigger_by_id("ep3_cigarette")
  return
 if not dir_ref.reached("ep3_collapse"):
  if quay and p.z<=1011.:_trigger_by_id("ep3_collapse")
  return
 if not dir_ref.reached("ep3_spot_kanazawa"):
  if quay and b.fallen:_trigger_by_id("ep3_spot_kanazawa")
  return
 if not dir_ref.reached("ep3_kanazawa_bridge"):
  if p.distance_to(_kanazawa_pos())<(15. if h.driving else 4.):
   _trigger_by_id("ep3_kanazawa_bridge" if dir_ref.reached("ep3_kanazawa_cough") else "ep3_kanazawa_cough")
  return
 if not b.joined:b.join_party(h)
 if not dir_ref.reached("ep3_spot_depot"):
  if absf(p.z-966.)<=12. and p.x<=-860. and p.x>=-1035. and absf(p.y-152.)<18.:
   if not dir_ref.reached("ep3_intro_ride"):_trigger_by_id("ep3_intro_ride")
   elif p.x<=-955.:_trigger_by_id("ep3_spot_depot")
  return
 if not dir_ref.reached("ep3_refuel"):return
 if not dir_ref.reached("ep3_depot_talk"):
  if p.x<=-1025. and p.x>=-1150. and p.z>=880. and p.z<=1100. and absf(p.y-152.)<6.:
   _trigger_by_id("ep3_depot_talk")
  return
 if not dir_ref.reached("ep3_tower_arrive"):
  if absf(p.x+1136.)<7. and p.z<=948. and p.z>=877. and absf(p.y-152.)<5.:
   _trigger_by_id("ep3_tower_arrive")
  return
 if not dir_ref.reached("ep3_lift_check"):
  if p.distance_to(h.city.lower)<46.:_trigger_by_id("ep3_lift_check")
  return
 if dir_ref.reached("ep3_maps_fall") and not lamps_lit and p.distance_to(UPPER_LAMPS_POS)<16.:
  _trigger_by_id("ep3_lamps_on")

func refuel():
 if dir_ref.reached("ep3_refuel"):return
 dir_ref.advance("ep3_refuel")
 if h.bag:h.bag.fuel_pct=100.
 if h.journey:h.journey.fuel=h.journey.RANGE
 h.city.breach.guest.cue("map")
 h.say("汽油已加满，穿过住宅街去联络塔",3.5)

func collect_callouts(want:Dictionary):
 if not _ch03_active() or not h:return
 if dir_ref.clip_playing and not (dir_ref.reached("ep3_tower_arrive") and not lift_repaired):return
 var p=h.player.position
 # 1. Smoking cigarette butt on canyon quay
 if not cigarette_seen and not dir_ref.reached("ep3_collapse") and p.distance_to(CIGARETTE_POS)<18.:
  want["ep3_cig"]={"pos":CIGARETTE_POS+Vector3.UP*.55,"items":[{"key":"F","label":"查看烟头"}],"seed":8.1}
 # 2. Kanazawa after collapse
 var can_talk_k=dir_ref.reached("ep3_spot_kanazawa") and not dir_ref.reached("ep3_kanazawa_bridge")
 if can_talk_k:
  var kp=_kanazawa_pos()
  if p.distance_to(kp)<18.:
   var klbl="继续交谈" if dir_ref.reached("ep3_kanazawa_cough") else "与金泽交谈"
   want["ep3_kanazawa"]={"pos":kp+Vector3.UP*1.12,"items":[{"key":"F","label":klbl}],"seed":8.3}
 # 3. Fuel depot refueling & banter
 if dir_ref.reached("ep3_spot_depot") and not dir_ref.reached("ep3_refuel") and p.distance_to(DEPOT_POS)<20.:
  want["ep3_depot"]={"pos":DEPOT_POS+Vector3.UP*1.7,"items":[{"key":"F","label":"加油 · 核对地图"}],"seed":8.5}
 # 4. 3 Mechanical parts around Relay Tower base
 if dir_ref.reached("ep3_tower_arrive") and not lift_repaired:
  for idx in REPAIR_PARTS.size():
   var part=REPAIR_PARTS[idx]
   if parts_collected.has(part.id):continue
   if p.distance_to(part.pos)<20.:
    want["ep3_part_"+part.id]={"pos":part.pos+Vector3.UP*.75,"items":[{"key":"F","label":"拾取"+part.name}],"seed":8.7+float(idx)*.3}
  if p.distance_to(TOWER_CTRL_POS)<16.:
   var lbl="修复升降机" if _parts_count()==3 else "检修配电箱（%d/3）"%_parts_count()
   want["ep3_ctrl"]={"pos":TOWER_CTRL_POS+Vector3.UP*1.55,"items":[{"key":"F","label":lbl}],"seed":9.4}
 # 5. Upper-tier sharing rations / receiving camera under glowing lamps
 if dir_ref.reached("ep3_lamps_on") and not dir_ref.reached("ep3_share_food") and p.distance_to(UPPER_SHARE_POS)<22.:
  want["ep3_share"]={"pos":UPPER_SHARE_POS+Vector3.UP*1.55,"items":[{"key":"F","label":"与金泽分享干粮"}],"seed":9.7}
 elif dir_ref.reached("ep3_share_food") and not dir_ref.reached("ep3_camera_farewell") and not dir_ref.clip_playing and p.distance_to(UPPER_SHARE_POS)<24.:
  want["ep3_farewell"]={"pos":UPPER_SHARE_POS+Vector3.UP*1.55,"items":[{"key":"F","label":"接过成影仪"}],"seed":9.9}

func handle_interact()->bool:
 if is_instance_valid(share_film):return true
 if not _ch03_active() or not h:return false
 if dir_ref.clip_playing and not (dir_ref.reached("ep3_tower_arrive") and not lift_repaired):return false
 var p=h.player.position
 # 1. Inspect cigarette butt
 if not cigarette_seen and not dir_ref.reached("ep3_collapse") and p.distance_to(CIGARETTE_POS)<7.5:
  cigarette_seen=true
  dir_ref.play_pick(CIGARETTE_POS)
  if dir_ref.guide:dir_ref.guide.pulse("ep3_cig")
  _trigger_by_id("ep3_cigarette")
  _sync_props_visibility()
  return true
 # 2. Talk to Kanazawa by the collapsed building
 var can_talk_k=dir_ref.reached("ep3_spot_kanazawa") and not dir_ref.reached("ep3_kanazawa_bridge")
 if can_talk_k and p.distance_to(_kanazawa_pos())<10.5:
  if dir_ref.guide:dir_ref.guide.pulse("ep3_kanazawa")
  if not dir_ref.reached("ep3_kanazawa_cough"):
   _trigger_by_id("ep3_kanazawa_cough")
  else:
   _trigger_by_id("ep3_kanazawa_bridge")
  return true
 # 3. Refuel & talk at Fuel Depot
 if dir_ref.reached("ep3_spot_depot") and not dir_ref.reached("ep3_refuel") and p.distance_to(DEPOT_POS)<16.:
  if dir_ref.guide:dir_ref.guide.pulse("ep3_depot")
  refuel()
  return true
 # 4. Collect tower mechanical repair parts
 var near_part=_find_nearby_part(p)
 if not near_part.is_empty():
  if h.bag and not h.bag.add_item("lift_part",1):
   h.say("背包已满，请先腾出一个位置")
   return true
  parts_collected[near_part.id]=true
  if dir_ref.guide and dir_ref.guide.route_active:
   dir_ref.guide.route_active=false
   dir_ref.guide.route_mesh_node.visible=false
  dir_ref.play_pick(near_part.pos)
  if dir_ref.guide:dir_ref.guide.pulse("ep3_part_"+near_part.id)
  if h.stroll and h.stroll.active:
   var d=(near_part.pos-h.stroll.chito.root.position).slide(Vector3.UP)
   h.stroll.chito.trigger_pickup(atan2(d.x,d.z) if d.length()>.05 else h.stroll.chito.root.rotation.y)
  var cnt=_parts_count()
  if cnt>=REPAIR_PARTS.size():
   h.say("零件已齐，去升降台右侧的配电箱组装",4.5)
  else:
   h.say("拾取 %s（%d / 3）"%[near_part.name,cnt],3.0)
  _sync_props_visibility()
  return true
 # 5. Repair elevator at control box
 if dir_ref.reached("ep3_tower_arrive") and not lift_repaired and p.distance_to(TOWER_CTRL_POS)<7.5:
  return _try_repair_elevator()
 # 6. Share food with Kanazawa under glowing streetlamps
 if dir_ref.reached("ep3_lamps_on") and not dir_ref.reached("ep3_share_food") and p.distance_to(UPPER_SHARE_POS)<14.:
  if dir_ref.guide:dir_ref.guide.pulse("ep3_share")
  _trigger_by_id("ep3_share_food")
  return true
 # 7. Receive camera & farewell
 if dir_ref.reached("ep3_share_food") and not dir_ref.reached("ep3_camera_farewell") and not dir_ref.clip_playing and p.distance_to(UPPER_SHARE_POS)<18.:
  if dir_ref.guide:dir_ref.guide.pulse("ep3_farewell")
  _trigger_by_id("ep3_camera_farewell")
  return true
 return false

func handle_lift_interact()->bool:
 # Called by city.gd BEFORE begin_lift() when pressing F at the lower elevator dock.
 if not _ch03_active() or h.player.position.y>270.:return false
 if lift_repaired:return false
 if not dir_ref.reached("ep3_road_bridge"):return false
 return _try_repair_elevator()

func _try_repair_elevator()->bool:
 if dir_ref.clip_playing:
  h.say("先听完金泽的话")
  return true
 if not dir_ref.reached("ep3_lift_check"):
  h.say("按 Z 查看当前剧情地点")
  return true
 if _parts_count()<REPAIR_PARTS.size():
  h.say("还缺 %d 件零件，按 Z 寻找"%[REPAIR_PARTS.size()-_parts_count()],3.)
  return true
 if h.player.position.distance_to(TOWER_CTRL_POS)>7.5:
  h.say("到升降台右侧的配电箱安装零件")
  return true
 if h.bag:h.bag.consume_item("lift_part",REPAIR_PARTS.size())
 lift_repaired=true
 dir_ref.advance("ep3_lift_repaired")
 _play_sfx(_sfx_wrench,TOWER_CTRL_POS+Vector3.UP*1.1)
 _spawn_repair_sparks(TOWER_CTRL_POS+Vector3.UP*1.1)
 if dir_ref.guide:dir_ref.guide.pulse("ep3_ctrl")
 h.say("升降台已通电，驾车上台按 F 上升",4.5)
 _sync_props_visibility()
 return true

func _trigger_by_id(id:String):
 for b in BEATS:
  if b.id==id:
   dir_ref.trigger_beat(b)
   return

# ---------- Chalk Route Guidance (Z key) ----------

func resolve_route_goal(p:Vector3)->Dictionary:
 if ch03_done:
  if h and h.city and not h.city.chosen:return {"all_done":true}
  return {}
 if not _ch03_active():return {}
 if not dir_ref.reached("ep3_road_bridge"):
  return {"pos":LOOKOUT,"label":"去断崖找桥","direct":false}
 if not cigarette_seen and not dir_ref.reached("ep3_collapse"):
  return {"pos":CIGARETTE_POS,"label":"查看烟头","direct":p.distance_to(CIGARETTE_POS)<42.}
 if not dir_ref.reached("ep3_collapse"):
  return {"pos":Vector3(-818.0,152.07,1004.0),"label":"前往断崖边","direct":p.distance_to(Vector3(-818.0,152.07,1004.0))<42.}
 if not dir_ref.reached("ep3_kanazawa_bridge"):
  var kp=_kanazawa_pos()
  return {"pos":kp,"label":"与金泽交谈","direct":p.distance_to(kp)<42.}
 if not dir_ref.reached("ep3_refuel"):
  return {"pos":DEPOT_POS,"label":"在油气站加油","direct":false}
 if not dir_ref.reached("ep3_depot_talk"):
  return {"pos":WARD_ENTRY,"label":"驶入住宅街","direct":false}
 if not dir_ref.reached("ep3_tower_arrive"):
  return {"pos":Vector3(-1136,152,932),"label":"穿过住宅区与暗廊，前往联络塔","direct":false}
 if not lift_repaired:
  if not dir_ref.reached("ep3_lift_check"):
   return {"pos":BEATS[10].pos,"label":"查看升降机","direct":true}
  for part in REPAIR_PARTS:
   if not parts_collected.has(part.id):
    return {"pos":part.pos,"label":"寻找"+part.name+"  %d/3"%_parts_count(),"direct":true}
  return {"pos":TOWER_CTRL_POS,"label":"安装零件并送电","direct":true}
 if not dir_ref.reached("ep3_maps_fall"):
  return {"pos":h.city.lower,"label":"搭乘升降台","direct":true}
 if not dir_ref.reached("ep3_lamps_on"):
  return {"pos":UPPER_LAMPS_POS,"label":"驶出二层灯桥","direct":false}
 if not dir_ref.reached("ep3_share_food"):
  return {"pos":UPPER_SHARE_POS,"label":"与金泽分享干粮","direct":p.distance_to(UPPER_SHARE_POS)<45.}
 if not dir_ref.reached("ep3_camera_farewell"):
  return {"pos":UPPER_SHARE_POS,"label":"与金泽道别","direct":p.distance_to(UPPER_SHARE_POS)<45.}
 return {}

# ---------- Beat Callbacks ----------

func try_play_film(beat:Dictionary)->bool:
 if beat.id!="ep3_share_food" or _qa_bypass():return false
 # Legacy animation tests exercise the fallback. The film has its own playback test.
 var args=OS.get_cmdline_user_args()
 if "--map-check" in args and "--share61" not in args:return false
 share_result=""
 share_film=preload("res://story/film36.gd").new()
 share_film.duration=42.
 share_film.closed.connect(_share_closed.bind(beat),CONNECT_ONE_SHOT)
 if share_film.begin(h,share_path):
  if h.city.pilot.active:h.city.pilot.stop(h)
  return true
 share_film.queue_free()
 share_film=null
 share_result="missing"
 return false

func _share_closed(reason:String,beat:Dictionary):
 share_film=null
 share_result=reason
 if reason=="error":
  # Replay the original voiced sequence without re-committing inventory or progress.
  dir_ref.play_clip(beat.voice,beat.cues)
  _act_share()

func _act_share():
 acting.begin_gift(self,false)
 if h.stroll and h.stroll.active:
  h.stroll.yuuri.trigger_cheer(2.0)

func on_beat_triggered(beat:Dictionary):
 if _qa_bypass():return
 var id=str(beat.id)
 match id:
  "ep3_cigarette":
   cigarette_seen=true
   _sync_props_visibility()
  "ep3_collapse":
   # Fire Kanazawa's building demolition right in sync with ep03_03 crisis screams!
   cigarette_seen=true
   if h.city and h.city.breach:
    h.city.breach.trigger_blast()
   if dir_ref.bgm:
    dir_ref.bgm.fade_to_silence(.6,10.)
   _sync_props_visibility()
  "ep3_road_bridge":
   dir_ref.manual_sky_override=false
   apply_sky(false)
   dir_ref.start_scenic({"target_pos":Vector3(-888,142,971),"cam_back":4.7,"cam_height":2.6,"cam_side":-1.2,"dur":7.8,"ease_in":1.2,"ease_out":1.4})
  "ep3_spot_kanazawa":
   acting.dust(self,0.)
  "ep3_kanazawa_cough":
   h.city.breach.guest.appear(h)
   h.city.breach.guest.align_body(h.bike)
   acting.dust(self,0.)
   # Bring the waiting man into view from the side of the approaching party.
   var guest=h.city.breach.guest
   var approach=(h.player.position-guest.foot).slide(Vector3.UP).normalized()
   guest.yaw=atan2(approach.x,approach.z)
   var focus=guest.foot+Vector3.UP*1.06
   var eye=focus+approach*3.1+approach.cross(Vector3.UP)*.84+Vector3.UP*.22
   var hit=h.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(focus,eye,1,[h.player.get_rid()]))
   dir_ref.start_scenic({"target_pos":focus,"dur":5.4,"ease_in":.95,"ease_out":1.1,"drift_up":.12})
   dir_ref.scenic_cam_pos=eye if not hit else hit.position+hit.normal*.2
  "ep3_depot_talk":
   if h.city.breach.joined:h.city.breach.guest.cue("map")
  "ep3_tower_arrive":
   apply_sky(false)
   dir_ref.start_scenic({"target_pos":Vector3(-1136,221,842),"cam_back":5.,"cam_side":1.4,"cam_height":1.6,"dur":6.4,"ease_in":1.4,"ease_out":1.6})
   _sync_props_visibility()
  "ep3_lift_check":
   _sync_props_visibility()
  "ep3_maps_fall":
   if dir_ref.bgm:dir_ref.bgm.fade_to_silence(.45,0.)
  "ep3_lamps_on":
   _begin_lamp_cascade()
  "ep3_share_food":
   if h.bag and h.bag.count_of("ration")>0:
    h.bag.consume_item("ration",1)
   if not is_instance_valid(share_film):_act_share()
  "ep3_camera_farewell":
   acting.begin_gift(self,true)
   _farewell_started=true
   _farewell_t=0.

# ---------- Setpiece VFX: Repair Sparks, Elevator Tilt Sparks & 48 Scattering 3D Maps ----------

func _spawn_repair_sparks(origin:Vector3):
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=Color(1.,.86,.45)
 mat.emission_enabled=true
 mat.emission=Color(1.,.72,.24)
 mat.emission_energy_multiplier=4.5
 var bm=BoxMesh.new()
 bm.size=Vector3(.04,.04,.16)
 var rng=RandomNumberGenerator.new()
 rng.seed=3011
 _repair_spark_t=0.
 for i in 16:
  var n=MeshInstance3D.new()
  n.mesh=bm
  n.material_override=mat
  n.position=origin
  root.add_child(n)
  var v=Vector3(rng.randf_range(-2.6,2.6),rng.randf_range(1.2,4.4),rng.randf_range(-2.6,2.6))
  _repair_sparks.append({"node":n,"vel":v,"life":rng.randf_range(.45,.95)})

func _spawn_lift_sparks(origin:Vector3):
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=Color(1.,.88,.52)
 mat.emission_enabled=true
 mat.emission=Color(1.,.65,.18)
 mat.emission_energy_multiplier=5.0
 var bm=BoxMesh.new()
 bm.size=Vector3(.06,.06,.26)
 var rng=RandomNumberGenerator.new()
 rng.seed=3013
 _lift_spark_t=0.
 for i in 24:
  var n=MeshInstance3D.new()
  n.mesh=bm
  n.material_override=mat
  n.position=origin+Vector3(rng.randf_range(-.8,.8),rng.randf_range(-.3,.5),rng.randf_range(-.8,.8))
  root.add_child(n)
  var v=Vector3(rng.randf_range(-5.5,5.5),rng.randf_range(1.5,6.5),rng.randf_range(-5.5,5.5))
  _lift_sparks.append({"node":n,"vel":v,"life":rng.randf_range(.7,1.45)})

func _spawn_scattering_maps():
 if _maps_spawned:return
 _maps_spawned=true
 _maps_timer=0.
 if is_instance_valid(_maps_root):_maps_root.queue_free()
 _maps_root=Node3D.new()
 _maps_root.name="Ep03ScatteredMaps"
 root.add_child(_maps_root)
 _falling_maps.clear()
 var origin=h.bike.global_position+Vector3(-0.35,1.15,-0.95)
 if acting.mode=="lift":origin=acting.man.bag.global_position+Vector3.UP*.18
 elif h.city and h.city.breach and is_instance_valid(h.city.breach.guest.bag):
  origin=h.city.breach.guest.bag.global_position+Vector3.UP*.15
 _play_sfx(_sfx_maps,origin)
 var rng=RandomNumberGenerator.new()
 rng.seed=3015
 var qm=QuadMesh.new()
 qm.size=Vector2(.50,.36)
 qm.subdivide_width=3
 qm.subdivide_depth=3
 var editions=[]
 for i in 4:
  var style=ShaderMaterial.new()
  style.shader=preload("res://art/map_leaf51.gdshader")
  style.set_shader_parameter("paper",Color("f5ebd4").lerp(Color("e2d3b2"),float(i)/3.))
  style.set_shader_parameter("edition",float(i)*1.8)
  editions.append(style)
 for i in 48:
  var mat=editions[i%4]
  var sheet=MeshInstance3D.new()
  sheet.mesh=qm
  sheet.material_override=mat
  sheet.scale=Vector3(rng.randf_range(.78,1.32),rng.randf_range(.78,1.26),1.)
  sheet.visible=false
  sheet.position=origin+Vector3(rng.randf_range(-.35,.35),rng.randf_range(.1,.45),rng.randf_range(-.2,.45))
  sheet.rotation=Vector3(rng.randf()*TAU,rng.randf()*TAU,rng.randf()*TAU)
  sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  _maps_root.add_child(sheet)
  # Burst upward & outward across the open sunset chasm right through the player's view!
  var delay=rng.randf_range(0.,.75)
  var v=Vector3(rng.randf_range(-4.8,-0.6),rng.randf_range(1.6,4.6),rng.randf_range(1.2,5.6))
  var spin=Vector3(rng.randf_range(-4.5,4.5),rng.randf_range(-3.8,3.8),rng.randf_range(-5.2,5.2))
  _falling_maps.append({"node":sheet,"delay":delay,"vel":v,"spin":spin,"wob":rng.randf()*TAU,"life":rng.randf_range(10.,15.)})

func _begin_lamp_cascade():
 if lamps_lit:return
 lamps_lit=true
 _lamps_wave_active=true
 _lamps_wave_t=0.
 _lamps_lit_count=0
 # Scenic overlook pan across the arched viaduct bridge as the streetlamps awaken!
 dir_ref.start_scenic({
  "target_pos":Vector3(-1058.0,354.5,946.1),
  "cam_back":7.5,
  "cam_side":-2.8,
  "cam_height":2.4,
  "drift_up":.6,
  "dur":8.4,
  "ease_in":1.4,
  "ease_out":1.6,
 })

# ---------- Per-Frame Chapter Update ----------

func update(dt:float):
 _clock+=dt
 _ensure_props()
 var active=_ch03_active()
 if active and h.city.pilot.active and dir_ref.reached("ep3_road_bridge") and not dir_ref.reached("ep3_refuel") and h.player.position.distance_to(DEPOT_POS)<10.:
  h.city.pilot.stop(h,"油气站 · 听完后按 F 加油",true)
 # Gate Kanazawa's breach trigger ONLY during active story Chapter 3 (never during short_trip / --ep41!).
 if h and h.city and h.city.breach:
  var want_gate=active and not h.city.breach.joined
  h.city.breach.story_gated=want_gate
  # Keep upper-deck streetlamps dark in Chapter 3 until ep3_lamps_on ignites them!
  if _lamps_indexed and not lamps_lit and not _lamps_wave_active:
   if active and (dir_ref.reached("ep3_maps_fall") or h.player.position.y>260.):
    for grp in _lamp_groups:
     if grp.lit:
      grp.lit=false
      _set_lamp_group_power(grp,0.)
   elif not active:
    for grp in _lamp_groups:
     if not grp.lit:
      grp.lit=true
      _set_lamp_group_power(grp,1.)
 # Cigarette smoke wisp animation
 if is_instance_valid(_cig_root) and _cig_root.visible:
  for s in _cig_smoke:
   s.phase=fmod(s.phase+dt*.42,1.)
   var u=s.phase
   var n:MeshInstance3D=s.node
   n.position=Vector3(.068+sin(_clock*2.2+u*5.)*.035*u,.02+u*.68,-.028+cos(_clock*1.8+u*4.)*.025*u)
   n.scale=Vector3.ONE*lerpf(.38,1.55,u)
   n.material_override.albedo_color.a=sin(u*PI)*.34
 # Repair sparks animation
 if _repair_spark_t>=0.:
  _repair_spark_t+=dt
  var any_r=false
  for sp in _repair_sparks:
   if not is_instance_valid(sp.node):continue
   if _repair_spark_t<sp.life:
    any_r=true
    sp.vel.y-=9.8*dt
    sp.node.position+=sp.vel*dt
   else:
    sp.node.queue_free()
  if not any_r:
   _repair_sparks.clear()
   _repair_spark_t=-1.
 # Elevator sparks animation
 if _lift_spark_t>=0.:
  _lift_spark_t+=dt
  var any_l=false
  for sp in _lift_sparks:
   if not is_instance_valid(sp.node):continue
   if _lift_spark_t<sp.life:
    any_l=true
    sp.vel.y-=11.5*dt
    sp.node.position+=sp.vel*dt
   else:
    sp.node.queue_free()
  if not any_l:
   _lift_sparks.clear()
   _lift_spark_t=-1.
 # Fluttering scattered maps physics
 if _maps_spawned and not _falling_maps.is_empty():
  _maps_timer+=dt
  var any_m=false
  var center=Vector3.ZERO
  var sheets=0
  for mp in _falling_maps:
   if not is_instance_valid(mp.node):continue
   var t_m=_maps_timer-mp.delay
   if t_m<0.:
    any_m=true
    continue
   if t_m<mp.life:
    mp.node.visible=true
    any_m=true
    var gust_x=-2.2-1.4*sin(_clock*.9+mp.wob)
    var gust_z=1.1*cos(_clock*.7+mp.wob*1.3)
    mp.vel.x=lerpf(mp.vel.x,gust_x,dt*1.1)
    mp.vel.z=lerpf(mp.vel.z,gust_z,dt*1.1)
    mp.vel.y=lerpf(mp.vel.y,-3.6+.85*sin(_clock*4.8+mp.wob),dt*1.6)
    mp.node.position+=mp.vel*dt
    center+=mp.node.global_position
    sheets+=1
    mp.node.rotation+=mp.spin*dt*(.4+.6*absf(sin(_clock*3.2+mp.wob)))
   else:
    mp.node.visible=false
  if sheets and _sfx_maps and _sfx_maps.playing:
   # The sound travels with the visible paper, away from the cabin.
   _sfx_maps.global_position=_sfx_maps.global_position.lerp(center/sheets,1.-exp(-dt*10.))
   var v=dir_ref.clip_clock
   var duck=0.
   for span in [Vector2(1.48,2.52),Vector2(3.44,4.79),Vector2(6.15,7.33)]:
    duck=maxf(duck,smoothstep(span.x-.14,span.x,v)*(1.-smoothstep(span.y,span.y+.23,v)))
   _sfx_maps.volume_db=-6.-7.*duck-42.*dir_ref.title_fx.dawn_alpha
  if not any_m and is_instance_valid(_maps_root):
   _maps_root.queue_free()
   _falling_maps.clear()
 # Sequential streetlamp ignition cascade
 if _lamps_wave_active:
  _lamps_wave_t+=dt
  var all_done=true
  for i in _lamp_groups.size():
   var grp=_lamp_groups[i]
   var start_t=.35+float(i)*.26
   var age=_lamps_wave_t-start_t
   if age<0.:
    all_done=false
    continue
   if not grp.lit:
    grp.lit=true
    _lamps_lit_count+=1
    if i<6 and not grp.bulbs.is_empty() and is_instance_valid(grp.bulbs[0]):
     _play_sfx(_sfx_lamp,grp.bulbs[0].global_position,.92+float(i)*.03)
   # Brief cold-start fluorescent flicker before locking at full luminous glow
   var p=1.
   if age<.28:
    all_done=false
    p=clampf(.35+.65*absf(sin(age*42.)),0.,1.)*smoothstep(0.,.22,age)
   _set_lamp_group_power(grp,p)
  for j in _skyline_beacons.size():
   var b=_skyline_beacons[j]
   if is_instance_valid(b):
    b.visible=_lamps_wave_t>(1.2+float(j)*.18)
  if all_done and _lamps_wave_t>5.5:
   _lamps_wave_active=false
 # Elevator Chapter 3 dramatic ride choreography
 _update_elevator_drama(dt)
 _mix_lift_cut(dt)
 # Camera gift & Kanazawa walk-away farewell choreography
 _update_farewell(dt)
 if active or acting.mode!="" or (h.city.lifting and h.city.breach.joined):acting.tick(self,dt)

func _update_elevator_drama(dt:float):
 if not _ch03_active() or not h or not h.city or not lift_repaired:return
 var c=h.city
 var kg=c.breach.guest if c.breach else null
 # If player is riding UP in Chapter 3 and hasn't finished the elevator sequence yet:
 if c.lifting and not c.down and (_lift_stage<6 or c.lift_story_locked):
  c.lift_story_locked=true
  if _lift_stage==0:
   _lift_stage=1
   _snap_fired=false
   _tilt_cur=0.
   _tilt_target=0.
   _tilt_vel=0.
   c.lift_rate_scale=.42
   _trigger_by_id("ep3_lift_ride")
  elif _lift_stage==1:
   c.lift_rate_scale=.42
   if not dir_ref.clip_playing and c.lift_phase>.22:
    _lift_stage=2
    c.lift_rate_scale=.22
    _trigger_by_id("ep3_lift_malfunction")
  elif _lift_stage==2:
   # Hold gently near mid-height (~258m) until ep03_13 reaches the exact snap moment (t=32.4s)!
   c.lift_rate_scale=0. if c.lift_phase>=.55 else .22
   if not _snap_fired and (not dir_ref.clip_playing or (dir_ref.cur_clip_key=="ep03_13" and dir_ref.clip_clock>=32.4)):
    _snap_fired=true
    c.lift_paused_by_story=true
    _tilt_target=.34 # ~19.5 degrees dramatic tilt!
    c.lift_shake=1.0
    var spark_p=h.bike.global_position+Vector3(1.8,4.0,0.)
    _play_sfx(_sfx_snap,spark_p)
    _spawn_lift_sparks(spark_p)
    if dir_ref.bgm:dir_ref.bgm.fade_to_silence(.45,10.)
   if _snap_fired and not dir_ref.clip_playing:
    _lift_stage=3
    _lift_wait=1.2
  elif _lift_stage==3:
   c.lift_paused_by_story=true
   _lift_wait-=dt
   if _lift_wait<=0. and not dir_ref.reached("ep3_lift_ok"):
    _trigger_by_id("ep3_lift_ok")
   elif dir_ref.reached("ep3_lift_ok") and not dir_ref.clip_playing:
    _lift_stage=4
    _lift_wait=1.0
  elif _lift_stage==4:
   c.lift_paused_by_story=true
   _lift_wait-=dt
   if _lift_wait<=0. and not dir_ref.reached("ep3_maps_fall"):
    _trigger_by_id("ep3_maps_fall")
   if dir_ref.cur_clip_key=="ep03_15" and dir_ref.clip_clock>=.85:
    if not _maps_spawned:_spawn_scattering_maps()
    if kg:kg.panic_reach=move_toward(kg.panic_reach,1.,dt*3.2)
   if dir_ref.reached("ep3_maps_fall") and not dir_ref.clip_playing:
    if not _maps_spawned:_spawn_scattering_maps()
    # Even if the voice asset is absent, let the paper burst read first.
    if _maps_timer>=1.2:
     _lift_stage=5
     dir_ref.title_fx.begin_transition(Color.BLACK,.16,.36,.72,_land_after_maps,true)
  # Stay with the falling sheets all the way into the cut.
  if _maps_spawned and _maps_timer>0.:
   var t=_maps_timer
   var blend=smoothstep(.0,1.15,t)
   var eye=h.bike.position+Vector3(-2.75,2.25,4.15)
   var target=h.bike.position+Vector3(-.5-1.7*t,1.6-1.5*maxf(0.,t-1.2),1.+.52*t)
   var shot=Transform3D(Basis.IDENTITY,eye).looking_at(target,Vector3.UP)
   h.cam.global_transform=h.cam.global_transform.interpolate_with(shot,blend)
  # Smooth damped spring for elevator cabin tilt & shudder
  _tilt_clock+=dt
  var k_s=28.
  var d_s=5.2
  var acc=(_tilt_target-_tilt_cur)*k_s-_tilt_vel*d_s
  _tilt_vel+=acc*dt
  _tilt_cur+=_tilt_vel*dt
  var sway=sin(_tilt_clock*2.8)*.022 if absf(_tilt_target)>.05 else 0.
  c.lift_tilt_rad=_tilt_cur+sway
  c.lift_shake=move_toward(c.lift_shake,.08 if absf(_tilt_target)>.05 else 0.,dt*1.35)
 elif not c.lifting and _lift_stage>0 and _lift_stage<6:
  # Safety cleanup if player exited lift unexpectedly
  c.lift_tilt_rad=0.
  c.lift_shake=0.
  c.lift_paused_by_story=false
  c.lift_story_locked=false
  c.lift_rate_scale=1.
  if kg:kg.panic_reach=0.
  _lift_stage=6 if dir_ref.reached("ep3_maps_fall") else 0

func _mix_lift_cut(dt:float):
 if _dock_age>=0.:
  _dock_age+=dt
  # The latch catches during black. The air returns ahead of the engine.
  dir_ref.scene_wind_db=-42.*(1.-smoothstep(.04,.72,_dock_age))
  var drive=clampf(absf(h.speed)/3.,0.,1.)
  dir_ref.scene_motor_db=-42.*(1.-smoothstep(.28,1.85,_dock_age))*(1.-drive)
  if _dock_age>=2.1:_dock_age=-1.
 elif _lift_stage in [4,5] and h.city.lifting and dir_ref.reached("ep3_maps_fall"):
  var remaining=dir_ref.cur_clip_dur-dir_ref.clip_clock
  var fade=1. if _lift_stage==5 else 1.-smoothstep(.12,.72,remaining)
  dir_ref.scene_motor_db=lerpf(-21.,-42.,fade)
  dir_ref.scene_wind_db=lerpf(5.*smoothstep(.1,1.9,_maps_timer),-42.,fade)

func _land_after_maps():
 if _lift_stage!=5 or not h or not h.city:return
 var c=h.city
 if not c.lifting or c.down or not c.lift_story_locked:return
 _lift_stage=6
 _tilt_cur=0.
 _tilt_target=0.
 _tilt_vel=0.
 c.lift_tilt_rad=0.
 c.lift_shake=0.
 h.hold=false
 c.breach.guest.panic_reach=0.
 if _sfx_maps:_sfx_maps.stop()
 if is_instance_valid(_maps_root):_maps_root.queue_free()
 _falling_maps.clear()
 _maps_spawned=false
 # Complete the normal docking path, including checkpoint, physics and save.
 c.lift_phase=1.
 c.ride_tick(0.)
 # The vehicle uses +Z as forward. Leave the party facing the lamp bridge
 # after the cut, in the same direction as the restored checkpoint.
 if h.gear:h.gear.sync_pose(c.upper_port,h.last_yaw+PI)
 if acting.mode=="lift":acting.release(self)
 dir_ref.apply_chapter_sky(true)
 _dock_age=0.
 _play_sfx(_sfx_dock,c.upper_port+Vector3(1.4,.22,-.8))

func _update_farewell(dt:float):
 if not _farewell_started or ch03_done or not h or not h.city:return
 _farewell_t+=dt
 var b=h.city.breach
 var kg=b.guest if b else null
 # At t=11.5s of ep03_18 ("拿去随便用吧"): Kanazawa hands over his camera!
 if not camera_received and ((dir_ref.cur_clip_key=="ep03_18" and dir_ref.clip_clock>=11.2) or _farewell_t>=11.5):
  camera_received=true
  if h.bag:h.bag.add_item("camera",1)
  dir_ref.play_pick(h.player.global_position+Vector3.UP*1.1)
  if kg:kg.camera_gifted=true
  h.say("获得装备：金泽的成影仪（按 C 可随时拍照）",4.5)
 # At t=17.0s ("再见了…我要去北边，重新再做地图吧"): Kanazawa steps away down the glowing lamp bridge!
 if kg and not kg.farewell_walk and ((dir_ref.cur_clip_key=="ep03_18" and dir_ref.clip_clock>=17.0) or _farewell_t>=17.5):
  if kg.seat>.1:
   var drop=h.bike.to_global(Vector3(-1.35,0.,-1.35))
   var fl=kg.ground(h,drop)
   kg.foot=fl if fl!=null else drop
   kg.seat=0.
   if is_instance_valid(b.rack):b.rack.position=Vector3.ZERO
  kg.farewell_target=FAREWELL_WALK_END
  kg.farewell_walk=true
 # Complete farewell cleanly once voice finishes + Kanazawa walks away into the mist
 if _farewell_t>=32.0 or (not dir_ref.clip_playing and _farewell_t>=27.5):
  ch03_done=true
  _farewell_started=false
  if kg:
   kg.farewell_walk=false
   kg.panic_reach=0.
  if b:
   b.leave_party()
  if dir_ref.bgm:
   dir_ref.bgm.fade_to_silence(5.5,16.0)
  _sync_props_visibility()

# ---------- Anime-Faithful Episode 3 OST Spotting ----------

func update_bgm(_dt:float,bgm)->bool:
 if not _ch03_active():return false
 # Keep silence during building demolition roar, elevator snap/panic, and quiet night lamp ignition
 if dir_ref.cur_clip_key in ["ep03_03","ep03_13","ep03_14","ep03_16"]:
  return true
 if _lift_stage==2 and _snap_fired:
  return true
 # Let the dialogue, paper and docking transient clear before the existing cue.
 if _lift_stage in [3,4,5]:return true
 if _dock_age>=0.:
  if _dock_age<1.55:return true
  if bgm.is_silent() and bgm.quiet_cd<=0.:
   bgm.cue("bgm_silence",-14.8,3.2,3.0,1.2,false)
  return true
 # Tender bittersweet farewell theme during camera handoff & Kanazawa's departure
 if _farewell_started:
  if bgm.cur_key!="bgm_end":
   bgm.cue("bgm_end",-14.0,3.2,2.8,1.0,true)
  return true
 # Warm road trip & sunset tower exploration
 if dir_ref.reached("ep3_kanazawa_bridge") and not dir_ref.reached("ep3_maps_fall"):
  if bgm.is_silent() and bgm.quiet_cd<=0.:
   bgm.play_next_from(["bgm_main","bgm_eyes","bgm_silence"],-14.6,3.5)
  return true
 return false
