extends "res://story/chapter_base.gd"
# Chapter 02 ("泡澡 / 日记 / 洗衣" — Episode 2 across Snow Blizzard, Layer 1 Power Plant & Sunlit Dam):
# 01-03 Blizzard Snow Road -> 04 Broken Hot-Water Pipe ("是热水！") -> Interactive Pipe Bath ->
# Interactive Warehouse Campfire (book-burning warmth & overnight rest -> Blizzard clears to Sunny Morning!) ->
# 05-08 Dam Overlook & Steel Stairs -> 09-10 Sunlit Shallow Water ->
# 11 Sky/Ocean Talk -> Voice-Triggered Faint Dam Rainbow + Scenic Gaze ->
# Interactive Fish Pickup & 12 Fish Discussion ("这个……是鱼啊。").
# NOTE: All Episode 2 props live strictly inside Ep02Props (zero destructive edits to base map models).

const Sfx=preload("res://sfx_synth.gd")
const UiChalk=preload("res://ui_chalk28.gd")

# Exact world coordinates (places[1] Dam origin = (-400, 120.4, 1394)):
const EP2_START_POS=Vector3(-18.,152.1,1149.)
const BATH_POS=Vector3(-269.32,152.64,1209.0)
const CAMP_POS=Vector3(-269.0,152.35,1255.0)
const DAM_EDGE_POS=Vector3(-272.,152.,1391.)
const STAIRS_TOP_POS=Vector3(-250.,152.,1371.)
const BASIN_ENTRY_POS=Vector3(-250.,120.2,1432.)
const RAINBOW_SPOT_POS=Vector3(-258.,120.2,1445.)
# Open sunlit sky OUTWARD past the dam spill-over edge (+Z / South-Southwest), framing the vast sky rainbow!
const RAINBOW_LOOK_POS=Vector3(-322.,182.,1659.)
const STORY_FISH_POS=Vector3(-264.0,120.28,1442.0)

const FISH_VOICE="ep02_12"
const FISH_CUES=[
 [0.95,3.05,0,"这个……是鱼啊。"],
 [3.45,4.45,1,"鱼？"],
 [5.05,6.70,0,"看起来已经死了呢。"],
 [7.20,8.65,1,"鱼到底是什么呀？"],
 [8.95,11.45,0,"是生活在水里的生物哦。"],
 [12.05,14.70,0,"以前大海里好像有很多很多。"],
 [15.30,19.85,0,"我还以为除了人类以外的生物，都已经没有活下来的了呢。"],
]

const BEATS=[
 # 01. Entering the Episode 2 Blizzard along Layer 1 west snow road
 {
  "id":"ep2_blizzard_start",
  "pos":Vector3(-44.,152.,1148.),
  "radius":34.,
  "weather":5, # Weather.BLIZZARD
  "voice":"ep02_01",
  "cues":[
   [0.35,1.45,0,"呐，尤。"],
   [1.55,2.40,1,"什么呀？"],
   [3.00,4.75,0,"这里到底是哪里啊……"],
   [5.45,9.10,1,"谁知道呢，放眼望去全是一片白茫茫的呢。"],
  ],
 },
 # 02. Driving deeper through the howling blizzard
 {
  "id":"ep2_want_warm",
  "pos":Vector3(-155.,152.,1121.5),
  "radius":28.,
  "wait_quiet":true,
  "voice":"ep02_02",
  "cues":[
   [0.25,2.05,0,"诗人倒是挺悠闲的嘛。"],
   [2.85,6.85,0,"我这边可是拼了命在找能躲避寒冷的地方呢。"],
  ],
 },
 # 03. Turning south into 第 72 地上发电所
 {
  "id":"ep2_find_shelter",
  "pos":Vector3(-262.,152.,1154.),
  "radius":26.,
  "wait_quiet":true,
  "voice":"ep02_03",
  "cues":[
   [4.05,8.20,0,"差不多……真的得找个能休息的地方了。"],
   [8.30,9.20,1,"嗯……"],
  ],
 },
 # 04. Spotting the steaming broken hot-water pipe ("破管旁")
 {
  "id":"ep2_hot_water",
  "pos":Vector3(-272.,152.,1205.),
  "radius":14.,
  "voice":"ep02_04",
  "cues":[
   [1.20,2.45,0,"是热水！"],
   [2.85,4.75,1,"热水——！"],
  ],
 },
 # 05. Arriving at the sunlit dam overlook after the storm clears
 {
  "id":"ep2_dam_arrive",
  "pos":Vector3(-272.,152.,1368.),
  "radius":18.,
  "clear_day":true,
  "dam_surge":true,
  "surge_delay":13.4,
  "voice":"ep02_05",
  "cues":[
   [0.95,2.40,0,"大概就是这附近吧。"],
   [2.75,5.75,1,"不过话说回来，天气真好啊——"],
   [6.85,9.25,0,"最近这阵子一直都是大晴天呢。"],
   [10.50,13.55,0,"所以……差不多也该来了吧。"],
   [13.95,15.65,1,"来？什么要来了？"],
  ],
 },
 # 06. Standing by the dam guardrail looking out over the collected water
 {
  "id":"ep2_dam_pool",
  "pos":DAM_EDGE_POS,
  "radius":14.,
  "requires":"ep2_dam_arrive",
  "wait_quiet":true,
  "dam_surge":true,
  "surge_delay":0.,
  "voice":"ep02_06",
  "cues":[
   [0.25,2.75,0,"前几天开始天气就暖和了不少嘛，"],
   [2.85,4.45,0,"应该攒了不少水才对。"],
  ],
 },
 # 07. Watching the 9 giant circular outflows rush down
 {
  "id":"ep2_dam_drain",
  "pos":DAM_EDGE_POS,
  "radius":18.,
  "requires":"ep2_dam_pool",
  "wait_quiet":true,
  "dam_surge":true,
  "surge_delay":0.,
  "voice":"ep02_07",
  "cues":[
   [0.25,2.95,1,"为什么会一下子涌出这么多水啊？"],
   [3.20,7.65,0,"好像是因为很久以前都市的排水系统还保留着运转功能之类的。"],
  ],
 },
 # 08. Approaching the top of the 32m steel stairway ("向水面下行的钢梯")
 {
  "id":"ep2_dam_stairs",
  "pos":STAIRS_TOP_POS,
  "radius":12.,
  "requires":"ep2_dam_arrive",
  "wait_quiet":true,
  "voice":"ep02_08",
  "cues":[
   [0.20,3.05,0,"总之现在最重要的是，确保饮用水。"],
   [3.75,5.20,1,"要走着下去吗？"],
   [5.45,7.35,0,"因为那家伙可下不去嘛。"],
  ],
 },
 # 09. Stepping off the stairs into the sunlit shallow blue water
 {
  "id":"ep2_water_blue",
  "pos":BASIN_ENTRY_POS,
  "radius":10.,
  "voice":"ep02_09",
  "cues":[
   [0.25,2.35,1,"到处都是一片湛蓝呢，小千！"],
   [2.45,4.35,1,"感觉就像待在天空中一样。"],
  ],
 },
 # 10. Wading further out toward the islet
 {
  "id":"ep2_water_watch",
  "pos":Vector3(-254.,120.2,1438.),
  "radius":11.,
  "requires":"ep2_water_blue",
  "wait_quiet":true,
  "voice":"ep02_10",
  "cues":[
   [0.20,1.75,0,"注意脚下啊，"],
   [1.85,4.45,0,"说不定会冲来什么尖锐的东西。"],
  ],
 },
 # 11. Sky & Ocean conversation -> Yuuri spots the RAINBOW beside the dam!
 {
  "id":"ep2_rainbow_talk",
  "pos":RAINBOW_SPOT_POS,
  "radius":14.,
  "requires":"ep2_water_watch",
  "wait_quiet":true,
  "dam_rainbow":true,
  "rainbow_delay":23.0,
  "voice":"ep02_11",
  "cues":[
   [1.80,4.75,1,"呐，小千，天空为什么是蓝色的呀？"],
   [5.10,8.75,0,"以前的人好像说过，是因为映出了大海的蓝色什么的。"],
   [9.15,9.95,1,"大海？"],
   [10.15,14.30,0,"就是比这片水洼宽广得多、也深得多的，积满水的地方哦。"],
   [15.30,19.65,0,"听说在我们脚下很深很深的地方，现在或许还有，又或许已经没有了。"],
   [20.30,23.85,0,"以前的人们好像就生活在大海旁边来着……"],
   [23.95,26.25,1,"快看！快看快看，小千！"],
   [26.35,27.65,0,"所以我才让你好好听人说话啊！"],
   [28.15,30.85,0,"笨蛋，别突然跑起来啊！"],
   [30.95,32.10,1,"哇——！"],
  ],
 },
]

# Hand-drawn chalk bottom-right control pill during Bath / Campfire interactive vignettes.
class VignetteHint extends Control:
 var chalk_font:Font
 var line_text:String=""
 var show_now:bool=false
 var fade_a:float=0.
 var clock:float=0.
 var boil_idx:int=0

 func _ready():
  set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  mouse_filter=Control.MOUSE_FILTER_IGNORE
  visible=false

 func set_hint(txt:String,active:bool):
  line_text=txt
  show_now=active

 func tick(dt:float):
  clock+=dt
  boil_idx=int(floor(clock*UiChalk.BOIL_FPS))
  var goal=1. if (show_now and line_text!="") else 0.
  fade_a=move_toward(fade_a,goal,dt*(3.4 if goal>fade_a else 5.2))
  visible=fade_a>.01
  if visible:queue_redraw()

 func _draw():
  if chalk_font==null or fade_a<=.01 or line_text=="":return
  var vp=get_viewport_rect().size
  var tw=chalk_font.get_string_size(line_text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
  var rx=tw*.5+24.
  var ry=20.
  var c=Vector2(vp.x-rx-42.,vp.y-52.)
  var ov1=UiChalk.make_sketch_oval(c,rx,ry,-.018,boil_idx,61.3,0)
  var ov2=UiChalk.make_sketch_oval(c+Vector2(1.5,-1.2),rx*1.04,ry*1.06,.012,boil_idx,69.7,1)
  UiChalk.draw_chalk_stroke(self,ov1,1.65,fade_a*.86,.18,boil_idx,61.3,UiChalk.CHALK_WARM)
  UiChalk.draw_chalk_stroke(self,ov2,1.15,fade_a*.48,.10,boil_idx,69.7,UiChalk.CHALK_WHITE)
  UiChalk.draw_chalk_text(self,chalk_font,Vector2(c.x-tw*.5,c.y+7.),line_text,20,fade_a*.96,UiChalk.CHALK_WHITE)

const CH2_PLAYLIST=["bgm_main","bgm_silence","bgm_eyes","bgm_end"]

var props_root:Node3D
var props_built=false

# Removable Episode 2 props (all under props_root — zero base model changes!).
var bath_rim_props:Node3D
var towel_c:MeshInstance3D
var towel_y:MeshInstance3D
var bath_light:OmniLight3D
var camp_books=[]
var camp_embers:CPUParticles3D
var camp_flare_light:OmniLight3D
var story_fish_node:Node3D
var sfx_fire:AudioStreamPlayer3D
var hint_ui:VignetteHint

# Progression & interactive vignette state ("", "bath", "camp").
var scene_mode=""
var scene_t=0.
var transitioning=false
var saved_exit_c=Vector3.ZERO
var saved_exit_y=Vector3.ZERO
var saved_yaw=0.
var bath_done=false
var film
var film_result=""
var film_path=OS.get_executable_path().get_base_dir().path_join("cutscenes/bath36.ogv")
var bath_splash_cd=0.
var camp_done=false
var parked_pose34:Transform3D
var staged34=false
var diary34:Node3D
var bike_was_visible=true
var camp_stoke_count=0
var camp_flare=0.
var chito_react_t=0.
var rainbow_gaze_done=false
var fish_picked=false
var fish_hide_t=-1.
var ep2_done=false
var ep2_done_wait=-1.
var clock=0.
var bliz_silenced=false
var dam_arrived_t=-1.
var played_rainbow_bgm=false
var prev_bgm_vignette=""

func chapter_id()->String:
 return "ep02"

func voice_dir()->String:
 return "ep02"

func get_beats()->Array:
 return BEATS

func get_interactions()->Dictionary:
 return {
  "ep2_hot_water":["bath_end","camp_end"],
  "ep2_rainbow_talk":["fish_talk"],
 }

func get_playlist()->Array:
 return CH2_PLAYLIST

func is_done()->bool:
 return ep2_done

func field():
 if is_instance_valid(hint_ui):
  hint_ui.queue_free()
 hint_ui=VignetteHint.new()
 hint_ui.name="Ep02VignetteHint"
 hint_ui.chalk_font=h.font
 h.ui.add_child(hint_ui)

func is_in_vignette()->bool:
 return scene_mode!="" or transitioning

func _dam_water():
 return h.dam_water() if h else null

func save_state(out:Dictionary):
 out["bath"]=bath_done
 out["camp"]=camp_done
 out["fish"]=fish_picked
 out["end"]=ep2_done

func load_state(data:Dictionary):
 bath_done=bool(data.get("bath",false))
 camp_done=bool(data.get("camp",false))
 fish_picked=bool(data.get("fish",false))
 ep2_done=bool(data.get("end",false))
 if dir_ref:
  if bath_done:dir_ref.advance("bath_end")
  if camp_done:dir_ref.advance("camp_end")
  if fish_picked or ep2_done:dir_ref.advance("fish_talk")
  if dir_ref.triggered.has("ep2_blizzard_start") and not dir_ref.reached("camp_end") and h and h.city:
   h.city.air.set_weather(h.city.air.Weather.BLIZZARD)
  if dir_ref.reached("ep2_blizzard_start"):
   dir_ref.manual_sky_override=true
  if dir_ref.reached("ep2_dam_arrive"):
   dir_ref.trigger_dam_surge(0.,true)

func collect_callouts(want:Dictionary):
 if can_enter_bath():
  want["bath"]={"pos":BATH_POS+Vector3(0.,.52,0.),"items":[{"key":"F","label":"泡个热水澡"}],"seed":6.1}
 if can_enter_camp():
  want["campfire"]={"pos":CAMP_POS+Vector3(0.,.62,0.),"items":[{"key":"F","label":"围火取暖"}],"seed":6.7}
 if can_pickup_story_fish():
  want["fish"]={"pos":STORY_FISH_POS+Vector3(0.,.46,0.),"items":[{"key":"F","label":"捞起水里的鱼"}],"seed":7.9}
 elif can_catch_live_fish():
  want["fish"]={"pos":live_fish_prompt_pos()+Vector3(0.,.46,0.),"items":[{"key":"F","label":"徒手抓鱼"}],"seed":7.9}

func resolve_route_goal(p:Vector3)->Dictionary:
 var ep2_on=dir_ref!=null and (dir_ref.reached("ep2_blizzard_start") or ep2_done or (dir_ref.chapter and dir_ref.chapter.is_done()))
 if p.y>=270. or (not ep2_on and p.x>=50.):return {}
 if ep2_done or fish_picked:
  if h and h.city and not h.city.chosen:return {"all_done":true}
  return {}
 if not dir_ref.reached("ep2_blizzard_start") and p.x>-40.:
  return {"pos":Vector3(-44.,152.,1148.),"label":"风雪前路","direct":false}
 if not dir_ref.reached("ep2_find_shelter") and p.z<1185.:
  return {"pos":Vector3(-262.,152.,1154.),"label":"第 72 地上发电所入口","direct":false}
 if not dir_ref.reached("ep2_hot_water") and p.z<1220.:
  return {"pos":Vector3(-272.,152.,1205.),"label":"破管热水","direct":p.distance_to(Vector3(-272.,152.,1205.))<45.}
 if not dir_ref.reached("bath_end") and not bath_done and p.z<1235.:
  return {"pos":BATH_POS,"label":"破管热水浴","direct":p.distance_to(BATH_POS)<45.}
 if not dir_ref.reached("camp_end") and not camp_done and p.z<1310.:
  return {"pos":CAMP_POS,"label":"仓库篝火 · 避风过夜","direct":p.distance_to(CAMP_POS)<65.}
 if not dir_ref.reached("ep2_dam_arrive") and p.y>140.:
  return {"pos":Vector3(-272.,152.,1368.),"label":"水坝高台","direct":p.distance_to(Vector3(-272.,152.,1368.))<130.}
 if not dir_ref.reached("ep2_dam_pool") and p.y>140.:
  return {"pos":DAM_EDGE_POS,"label":"坝顶护栏","direct":true}
 if not dir_ref.reached("ep2_dam_stairs") and p.y>140.:
  return {"pos":STAIRS_TOP_POS,"label":"下行钢梯","direct":true}
 if p.y>132. and not dir_ref.reached("ep2_water_blue"):
  return {"pos":BASIN_ENTRY_POS,"label":"顺钢梯走下浅水区","direct":true}
 if not dir_ref.reached("ep2_water_blue"):
  return {"pos":BASIN_ENTRY_POS,"label":"走进浅水","direct":true}
 if not dir_ref.reached("ep2_rainbow_talk"):
  return {"pos":RAINBOW_SPOT_POS,"label":"浅水区 · 水坝彩虹","direct":true}
 if not fish_picked:
  return {"pos":STORY_FISH_POS,"label":"捞起水里的鱼","direct":true}
 return {}

func update_bgm(dt:float,bgm)->bool:
 # Sync gentle BGM fades directly with Pipe Bath / Warehouse Campfire visual transitions!
 if scene_mode!=prev_bgm_vignette:
  if scene_mode=="bath":
   bgm.cue("bgm_silence",-16.0,3.2,1.4,.9,true)
  elif scene_mode=="camp":
   bgm.cue("bgm_end",-16.0,3.2,1.4,.9,true)
  elif prev_bgm_vignette=="bath":
   bgm.fade_to_silence(2.8,8.0)
  elif prev_bgm_vignette=="camp":
   bgm.fade_to_silence(2.6,10.0)
  prev_bgm_vignette=scene_mode
 if scene_mode=="bath" or scene_mode=="camp":
  return true
 var trig=dir_ref.triggered if dir_ref else {}
 var in_ep2=trig.has("ep2_blizzard_start") or scene_mode!="" or (h and h.player and h.player.position.x<-15.)
 if not in_ep2:
  return false
 var is_blizzard=h and h.city and h.city.air and h.city.air.preset==h.city.air.Weather.BLIZZARD
 if is_blizzard:
  # Original EP02 Blizzard: pure howling snowstorm wind & engine, zero BGM!
  if not bliz_silenced:
   bliz_silenced=true
   if bgm.is_playing_or_breathing():
    bgm.fade_to_silence(4.5,12.0)
  return true
 if trig.has("ep2_dam_arrive") and dam_arrived_t<0.:
  dam_arrived_t=0.
 if dam_arrived_t>=0.:
  dam_arrived_t+=dt
 var dw=_dam_water()
 if trig.has("ep2_rainbow_talk") and dw and dw.rainbow_active and not played_rainbow_bgm:
  played_rainbow_bgm=true
  bgm.cue("bgm_eyes",-12.5,3.2,3.5,1.4,true)
  return true
 if bgm.is_silent() and bgm.quiet_cd<=0.:
  if dam_arrived_t>=5.0 or not trig.has("ep2_dam_arrive"):
   bgm.play_next_from(CH2_PLAYLIST,-14.5,3.6)
 return true

func dispose():
 if is_instance_valid(film):
  film.free()
  film=null
 if is_instance_valid(hint_ui):
  hint_ui.queue_free()
  hint_ui=null
 if is_instance_valid(sfx_fire) and sfx_fire.playing:
  sfx_fire.stop()
 super.dispose()

func _ensure_props():
 if props_built or not is_instance_valid(root):return
 props_built=true
 props_root=Node3D.new()
 props_root.name="Ep02Props"
 root.add_child(props_root)

 # 1. Bath rim resting props (shown only while Chito & Yuuri are soaking inside the warm pipe trough!).
 bath_rim_props=Node3D.new()
 bath_rim_props.name="BathRimProps"
 bath_rim_props.position=Vector3(-270.30,152.76,1208.55)
 bath_rim_props.visible=false
 for j in 2:
  var cap=preload("res://kit17.gd").mount(bath_rim_props,"c_cap" if j==0 else "y_cap")
  var bounds=cap.get_aabb()
  cap.rotation.y=-1.32 if j==0 else -1.86
  cap.position=Vector3(-.026,.082-bounds.position.y,.90*j)
 var towel_m=BoxMesh.new()
 towel_m.size=Vector3(.214,.054,.282)
 var tmat=StandardMaterial3D.new()
 tmat.albedo_color=Color("e6e2d6")
 tmat.roughness=.95
 var folded=MeshInstance3D.new()
 folded.mesh=towel_m
 folded.position=Vector3(.002,.109,.45)
 folded.rotation.y=.18
 folded.material_override=tmat
 bath_rim_props.add_child(folded)
 props_root.add_child(bath_rim_props)

 bath_light=OmniLight3D.new()
 bath_light.position=BATH_POS+Vector3(0.,.65,0.)
 bath_light.light_color=Color("b6e4ec")
 bath_light.light_energy=0.
 bath_light.omni_range=7.5
 props_root.add_child(bath_light)

 # 2. Warehouse Campfire: weathered book stack (Episode 2 book-burning moment) + floating warm embers + flare light.
 camp_books.clear()
 var book_cols=[Color("8e6a50"),Color("6f7a68"),Color("9a8668"),Color("6a5c54"),Color("b59b78")]
 var book_base=Vector3(-270.05,152.04,1255.15)
 for i in book_cols.size():
  var bm=MeshInstance3D.new()
  var box=BoxMesh.new()
  box.size=Vector3(.24,.045,.17)
  bm.mesh=box
  var mat=StandardMaterial3D.new()
  mat.albedo_color=book_cols[i]
  mat.roughness=.88
  bm.material_override=mat
  bm.position=book_base+Vector3(sin(float(i)*1.3)*.025,float(i)*.046+.024,cos(float(i)*1.7)*.025)
  bm.rotation.y=float(i)*.26-.35
  props_root.add_child(bm)
  var pages=MeshInstance3D.new()
  var block=BoxMesh.new()
  block.size=Vector3(.242,.033,.171)
  pages.mesh=block
  var ivory=StandardMaterial3D.new()
  ivory.albedo_color=Color("b8a682")
  pages.material_override=ivory
  bm.add_child(pages)
  camp_books.append(bm)

 camp_embers=CPUParticles3D.new()
 camp_embers.name="CampfireEmbers"
 camp_embers.position=CAMP_POS+Vector3(0.,.22,0.)
 camp_embers.amount=17
 camp_embers.lifetime=2.4
 camp_embers.preprocess=1.8
 camp_embers.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
 camp_embers.emission_sphere_radius=.32
 camp_embers.direction=Vector3(0.,1.,0.)
 camp_embers.spread=26.
 camp_embers.gravity=Vector3(.05,.45,0.)
 camp_embers.initial_velocity_min=.55
 camp_embers.initial_velocity_max=1.35
 var em_mesh=QuadMesh.new()
 em_mesh.size=Vector2(.017,.032)
 var em_mat=StandardMaterial3D.new()
 em_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 em_mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 em_mat.albedo_color=Color("ffb552")
 em_mesh.material=em_mat
 camp_embers.mesh=em_mesh
 camp_embers.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 props_root.add_child(camp_embers)

 camp_flare_light=OmniLight3D.new()
 camp_flare_light.position=CAMP_POS+Vector3(0.,.75,0.)
 camp_flare_light.light_color=Color("ff9f46")
 camp_flare_light.light_energy=0.
 camp_flare_light.omni_range=15.
 props_root.add_child(camp_flare_light)

 if not h.silent_test:
  sfx_fire=AudioStreamPlayer3D.new()
  sfx_fire.stream=Sfx.make_campfire_wav()
  sfx_fire.position=CAMP_POS+Vector3(0.,.35,0.)
  sfx_fire.unit_size=5.5
  sfx_fire.max_distance=34.
  sfx_fire.panning_strength=1.45
  sfx_fire.volume_db=-80.
  props_root.add_child(sfx_fire)

 # 3. Story shallow-water fish floating gleamingly near the sunlit islet for Episode 2 fish pickup & discussion!
 story_fish_node=Node3D.new()
 story_fish_node.name="Ep02StoryFish"
 story_fish_node.position=STORY_FISH_POS
 story_fish_node.visible=not fish_picked
 var fbody=MeshInstance3D.new()
 var sm=SphereMesh.new()
 sm.radius=.085
 sm.height=.46
 sm.radial_segments=10
 sm.rings=6
 fbody.mesh=sm
 fbody.scale=Vector3(.52,1.,1.)
 fbody.rotation=Vector3(PI*.5,0.,PI*.42) # Resting gently on its side in the crystal-clear shallows!
 var fmat=StandardMaterial3D.new()
 fmat.albedo_color=Color("8bc0d4")
 fmat.roughness=.26
 fmat.metallic=.32
 fbody.material_override=fmat
 story_fish_node.add_child(fbody)
 var ftail=MeshInstance3D.new()
 var tm=PrismMesh.new()
 tm.size=Vector3(.024,.15,.13)
 ftail.mesh=tm
 ftail.position=Vector3(0.,0.,-.24)
 ftail.rotation=Vector3(-PI*.5,0.,PI*.42)
 ftail.material_override=fmat
 story_fish_node.add_child(ftail)
 props_root.add_child(story_fish_node)

# ---------- Beat Hook (Weather Transitions) ----------

func on_beat_triggered(beat:Dictionary):
 if not h or not h.city:return
 var air=h.city.air
 if beat.has("weather"):
  if dir_ref:dir_ref.manual_sky_override=true
  air.set_light(air.Light.DAY)
  air.set_weather(int(beat.weather))
 if bool(beat.get("clear_day",false)):
  if dir_ref:dir_ref.manual_sky_override=true
  air.set_weather(air.Weather.CLEAR)
  air.set_light(air.Light.DAY)

# ---------- Interactive Checks (Used by guide28.gd & story28.gd) ----------

func can_enter_bath()->bool:
 if is_in_vignette() or h.driving or not h.stroll or not h.stroll.active:return false
 if dir_ref and (dir_ref.yuuri_armed or dir_ref.is_scenic()):return false
 return not bath_done and not dir_ref.reached("bath_end") and h.player.position.distance_to(BATH_POS)<4.2

func can_enter_camp()->bool:
 if is_in_vignette() or h.driving or not h.stroll or not h.stroll.active:return false
 if dir_ref and (dir_ref.yuuri_armed or dir_ref.is_scenic()):return false
 return not camp_done and not dir_ref.reached("camp_end") and h.player.position.distance_to(CAMP_POS)<4.4

func _nearest_live_fish()->Dictionary:
 var dw=_dam_water()
 if not dw:return {}
 var best={}
 var best_d=2.6
 var p=h.player.position
 for f in dw.fish_list:
  if f.caught or not is_instance_valid(f.node):continue
  var fp:Vector3=f.node.global_position
  var d=Vector2(p.x-fp.x,p.z-fp.z).length()
  if absf(p.y-fp.y)<2.2 and d<best_d:
   best_d=d
   best=f
 return best

func can_pickup_story_fish()->bool:
 if fish_picked or not props_built or not is_instance_valid(story_fish_node):return false
 if is_in_vignette() or h.driving or not h.stroll or not h.stroll.active:return false
 if dir_ref and (dir_ref.yuuri_armed or dir_ref.is_scenic()):return false
 return Vector2(h.player.position.x-STORY_FISH_POS.x,h.player.position.z-STORY_FISH_POS.z).length()<3.3 and absf(h.player.position.y-STORY_FISH_POS.y)<2.4

func can_catch_live_fish()->bool:
 if is_in_vignette() or h.driving or not h.stroll or not h.stroll.active:return false
 if dir_ref and (dir_ref.yuuri_armed or dir_ref.is_scenic()):return false
 return not _nearest_live_fish().is_empty()

func live_fish_prompt_pos()->Vector3:
 var f=_nearest_live_fish()
 if f.is_empty():return Vector3.ZERO
 return f.node.global_position

func handle_interact()->bool:
 if is_in_vignette():
  vignette_action()
  return true
 if can_enter_bath():
  _start_bath()
  return true
 if can_enter_camp():
  _start_camp()
  return true
 if can_pickup_story_fish():
  _pickup_story_fish()
  return true
 if can_catch_live_fish():
  _catch_live_fish()
  return true
 return false

# ---------- Interactive Setpiece #1: Cozy Pipe Bath ("泡澡") ----------

func _make_head_towel(parent_head:Node3D)->MeshInstance3D:
 var m=MeshInstance3D.new()
 m.name="BathHeadTowel"
 var box=BoxMesh.new()
 box.size=Vector3(.21,.055,.17)
 m.mesh=box
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("f2efe6")
 mat.roughness=.95
 m.material_override=mat
 m.position=Vector3(0.,.245,.01)
 parent_head.add_child(m)
 return m

func _set_bath_attire(soaking:bool):
 if not h or not h.stroll:return
 var c=h.stroll.chito
 var y=h.stroll.yuuri
 if c.helmet:c.helmet.visible=not soaking
 if y.helmet:y.helmet.visible=not soaking
 if c.bag:c.bag.visible=not soaking
 if y.bag:y.bag.visible=not soaking
 if bath_rim_props:bath_rim_props.visible=soaking
 if soaking:
  bike_was_visible=h.bike.visible
  if h.bike.global_position.distance_to(BATH_POS)<5.:h.bike.visible=false
 else:
  h.bike.visible=bike_was_visible
 if soaking:
  if not is_instance_valid(towel_c) and c.head:towel_c=_make_head_towel(c.head)
  if not is_instance_valid(towel_y) and y.head:towel_y=_make_head_towel(y.head)
  if is_instance_valid(towel_c):towel_c.visible=true
  if is_instance_valid(towel_y):towel_y.visible=true
 else:
  if is_instance_valid(towel_c):towel_c.visible=false
  if is_instance_valid(towel_y):towel_y.visible=false

func _start_bath():
 _ensure_props()
 if dir_ref and dir_ref.guide:dir_ref.guide.pulse("bath")
 transitioning=true
 saved_exit_c=Vector3(-271.25,152.0,1208.75)
 saved_exit_y=Vector3(-271.25,152.0,1209.95)
 saved_yaw=h.player.rotation.y
 if dir_ref.voice_player:dir_ref.voice_player.stop()
 if dir_ref.bark_player:dir_ref.bark_player.stop()
 dir_ref.clip_playing=false
 dir_ref.cur_clip_key=""
 dir_ref.cur_text=""
 dir_ref.pending_bark_t=-1.
 dir_ref.pending_bark_key=""
 film_result=""
 if dir_ref.title_fx:
  dir_ref.title_fx.begin_transition(Color(.04,.05,.06,1.),.32,.45,.84,_show_bath)
 else:_show_bath()

func _show_bath():
 transitioning=false
 scene_t=0.
 if not h.silent_test or "--film36" in OS.get_cmdline_user_args():
  film=preload("res://story/film36.gd").new()
  film.closed.connect(_film_closed)
  if film.begin(h,film_path):
   scene_mode="film"
   return
  film.queue_free()
  film=null
  film_result="missing"
  push_warning("Bath video unavailable, using interactive scene instead.")
 _bath_fallback()

func _bath_fallback():
 scene_mode="bath"
 bath_splash_cd=0.
 _set_bath_attire(true)
 if h.stroll:
  h.stroll.chito.shade.visible=false
  h.stroll.yuuri.shade.visible=false
 var dw=_dam_water()
 if dw:
  for z in [-.55,.55]:dw.emit_ripple(BATH_POS+Vector3(0.,0.,z),1.1)

func _film_closed(reason:String):
 film_result=reason
 film=null
 if reason=="error":
  _bath_fallback()
  return
 _exit_bath()

func _exit_bath():
 if transitioning or scene_mode not in ["bath","film"]:return
 transitioning=true
 bath_done=true
 dir_ref.advance("bath_end")
 if dir_ref and dir_ref.bgm:dir_ref.bgm.fade_to_silence(1.2,8.0)
 if scene_mode=="film" and dir_ref.title_fx:
  # Start at black, so a frame of the previous camera never flashes between the two cuts.
  dir_ref.title_fx.begin_transition(Color.BLACK,.05,.14,.69,_finish_bath_restore)
  dir_ref.title_fx.tick_dawn(.06)
 elif dir_ref and dir_ref.title_fx:
  dir_ref.title_fx.begin_transition(Color(.92,.97,.99,1.),.34,.44,.88,func():
   _finish_bath_restore()
  )
 else:
  _finish_bath_restore()

func _finish_bath_restore():
 if scene_mode=="bath":_set_bath_attire(false)
 transitioning=false
 scene_mode=""
 if bath_light:bath_light.light_energy=0.
 if h.stroll and h.stroll.active:
  h.player.position=saved_exit_c+Vector3.UP*.925
  h.player.rotation.y=saved_yaw
  h.stroll.place(saved_exit_c,saved_exit_y,PI*.5)
 if h.bag:
  h.bag.hunger=minf(100.,h.bag.hunger+8.)
  h.bag.thirst=minf(100.,h.bag.thirst+10.)
 h.say("泡完热水澡了 · 前方仓库有避风篝火",3.4)

# ---------- Interactive Setpiece #2: Warehouse Campfire ("仓库篝火") ----------

func _open_diary():
 if not is_instance_valid(diary34):
  diary34=Node3D.new()
  props_root.add_child(diary34)
  diary34.name="OpenJournal"
  for side in [-1,1]:
   var leaf=Node3D.new()
   diary34.add_child(leaf)
   leaf.rotation.z=side*.30
   for k in 2:
    var item=MeshInstance3D.new()
    var sheet=BoxMesh.new()
    sheet.size=Vector3(.17,.012,.239) if k==0 else Vector3(.165,.021,.229)
    item.mesh=sheet
    item.position=Vector3(.085*side,.015*k,0)
    var material=StandardMaterial3D.new()
    material.albedo_color=Color("57382c") if k==0 else Color("b5a284")
    item.material_override=material
    leaf.add_child(item)
   for i in 8:
    var stroke=MeshInstance3D.new()
    var mark=BoxMesh.new()
    mark.size=Vector3(.091+.025*sin(i*1.72),.0017,.004)
    stroke.mesh=mark
    stroke.position=Vector3(side*.082,.0258,.083-i*.023)
    var ink=StandardMaterial3D.new()
    ink.albedo_color=Color("665041")
    stroke.material_override=ink
    leaf.add_child(stroke)
 diary34.visible=true
 diary34.position=Vector3(-270.018,152.496,1254.45)
 diary34.rotation=Vector3(.68,1.17,0.)

# Only the visual vehicle moves. Physics stays at the original parking point.
func _park_for_cut():
 _open_diary()
 if not staged34:
  parked_pose34=h.bike.transform
  staged34=true
 h.bike.transform=Transform3D(Basis(Vector3.UP,-.05),Vector3(-272.07,152.067,1255.25))

func _start_camp():
 _ensure_props()
 if dir_ref and dir_ref.guide:dir_ref.guide.pulse("campfire")
 transitioning=true
 saved_exit_c=Vector3(-271.4,152.0,1255.0)
 saved_exit_y=Vector3(-271.4,152.0,1256.2)
 saved_yaw=h.player.rotation.y
 if dir_ref and dir_ref.title_fx:
  dir_ref.title_fx.begin_transition(Color(.06,.04,.03,1.),.38,.52,.98,func():
   transitioning=false
   _park_for_cut()
   scene_mode="camp"
   scene_t=0.
   camp_flare=.35
   if h.stroll:
    h.stroll.chito.sit_w=1.
    h.stroll.yuuri.sit_w=1.
  )
 else:
  transitioning=false
  _park_for_cut()
  scene_mode="camp"
  scene_t=0.

func _exit_camp_morning():
 if transitioning or scene_mode!="camp":return
 transitioning=true
 camp_done=true
 dir_ref.advance("camp_end")
 if dir_ref and dir_ref.bgm:dir_ref.bgm.fade_to_silence(1.8,10.0)
 if dir_ref and dir_ref.title_fx:
  # Overnight sleep transition: soft dark night -> warm bright morning clear sky!
  dir_ref.title_fx.begin_transition(Color(.03,.05,.08,1.),.72,1.18,2.45,func():
   _finish_camp_morning()
  )
 else:
  _finish_camp_morning()

func _finish_camp_morning():
 if is_instance_valid(diary34):diary34.visible=false
 if staged34:
  h.bike.transform=parked_pose34
  staged34=false
 transitioning=false
 scene_mode=""
 camp_flare=0.
 if camp_flare_light:camp_flare_light.light_energy=0.
 if h.stroll and h.stroll.active:
  h.stroll.chito.sit_w=0.
  h.stroll.yuuri.sit_w=0.
  h.stroll.chito.warm=0.
  h.stroll.yuuri.warm=0.
  h.player.position=saved_exit_c+Vector3.UP*.925
  h.player.rotation.y=PI
  h.stroll.place(saved_exit_c,saved_exit_y,0.)
 # Blizzard clears completely overnight into a radiant sunny morning for the Dam!
 if h.city:
  var air=h.city.air
  if dir_ref:dir_ref.manual_sky_override=true
  air.set_weather(air.Weather.CLEAR)
  air.set_light(air.Light.DAY)
  air.blizzard=0.
  air.frost=0.
  air.sun_angle=.77
  air.az=.94
  air.night=0.
  air.amber=0.
  air.wash=1.
  air.update(.05,h.player.position,1,false,0.)
 if h.bag:
  h.bag.hunger=minf(100.,h.bag.hunger+15.)
  h.bag.thirst=minf(100.,h.bag.thirst+15.)
 h.say("暴风雪停了，迎来了大晴天 · 驶向南侧水坝",3.8)

# ---------- Vignette Controls (F = Cozy Action, Space = Finish / Rest) ----------

func vignette_action():
 if transitioning or scene_mode=="":return
 if scene_mode=="bath":
  if bath_splash_cd>0.:return
  bath_splash_cd=.65
  var dw=_dam_water()
  if dw:
   dw.emit_ripple(BATH_POS+Vector3(randf_range(-.3,.3),0.,randf_range(-.45,.45)),1.35)
   dw.emit_splash(BATH_POS+Vector3(0.,0.,randf_range(-.3,.3)),12,1.0,.68)
  if h.stroll:
   h.stroll.yuuri.trigger_cheer(1.4)
   if not h.silent_test and h.stroll.wade_sound:
    h.stroll.wade_sound.global_position=BATH_POS
    h.stroll.wade_sound.pitch_scale=randf_range(1.05,1.24)
    h.stroll.wade_sound.volume_db=-9.5
    h.stroll.wade_sound.play()
 elif scene_mode=="camp":
  camp_stoke_count+=1
  camp_flare=1.25
  chito_react_t=1.8
  # Remove one weathered book from the top of the stack (up to 3) like Yuuri feeding pages into the fire!
  var b_idx=camp_books.size()-camp_stoke_count
  if b_idx>=1 and b_idx<camp_books.size() and is_instance_valid(camp_books[b_idx]):
   camp_books[b_idx].visible=false
  if h.stroll:
   h.stroll.yuuri.trigger_cheer(1.6)
  if dir_ref:dir_ref.play_pick()

func vignette_exit():
 if transitioning or scene_mode=="":return
 if scene_mode=="film" and is_instance_valid(film):
  film.finish("skip")
 elif scene_mode=="bath":
  _exit_bath()
 elif scene_mode=="camp":
  _exit_camp_morning()

# ---------- Interactive Setpiece #3: Fish Pickup & Discussion ----------

func _pickup_story_fish():
 fish_picked=true
 fish_hide_t=.42
 if dir_ref and dir_ref.guide:dir_ref.guide.pulse("fish")
 var to_f=(STORY_FISH_POS-h.stroll.chito.root.position).slide(Vector3.UP)
 var yaw=atan2(to_f.x,to_f.z) if to_f.length()>.05 else h.stroll.chito.root.rotation.y
 h.stroll.chito.trigger_pickup(yaw)
 h.stroll.yuuri.trigger_cheer(2.4)
 var dw=_dam_water()
 if dw:dw.on_footstep(STORY_FISH_POS,1.,false)
 if not h.silent_test and h.stroll and h.stroll.wade_sound:
  h.stroll.wade_sound.global_position=STORY_FISH_POS
  h.stroll.wade_sound.pitch_scale=1.08
  h.stroll.wade_sound.play()
 if h.bag:h.bag.add_item("fish",1)
 if dir_ref:
  dir_ref.play_pick()
  dir_ref.play_interaction("fish_talk",FISH_VOICE,FISH_CUES,0.)
 h.say("捞起了 浅水鱼 ×1（按 N 打开背包查看）",3.0)

func _catch_live_fish():
 var f=_nearest_live_fish()
 if f.is_empty():return
 f.caught=true
 if dir_ref and dir_ref.guide:dir_ref.guide.pulse("fish")
 var fp:Vector3=f.node.global_position
 var to_f=(fp-h.stroll.chito.root.position).slide(Vector3.UP)
 var yaw=atan2(to_f.x,to_f.z) if to_f.length()>.05 else h.stroll.chito.root.rotation.y
 h.stroll.chito.trigger_pickup(yaw)
 h.stroll.yuuri.trigger_cheer(1.8)
 var dw=_dam_water()
 if dw:dw.on_footstep(fp,1.,true,4.5)
 if h.bag:h.bag.add_item("fish",1)
 if dir_ref:dir_ref.play_pick()
 if not fish_picked and dir_ref and not dir_ref.clip_playing:
  fish_picked=true
  if is_instance_valid(story_fish_node):story_fish_node.visible=false
  dir_ref.play_interaction("fish_talk",FISH_VOICE,FISH_CUES,0.)
 h.say("徒手抓到了一条 浅水鱼！",2.4)

# ---------- Vignette Pose & Camera ----------

func pose_vignette(dt:float):
 if scene_mode in ["","film"] or not h or not h.stroll or not h.stroll.active:return
 var c=h.stroll.chito
 var y=h.stroll.yuuri
 c.root.visible=true
 y.root.visible=true
 if scene_mode=="bath":
  # Sit cozily neck-deep inside the steaming 1.94m x 2.92m hot-water pipe trough!
  var bob_c=sin(clock*1.45)*.012
  var bob_y=sin(clock*1.32+1.6)*.014
  var cp=Vector3(-269.34,151.50+bob_c,1208.35)
  var yp=Vector3(-269.28,151.48+bob_y,1209.68)
  c.root.position=cp
  c.root.rotation=Vector3(0.,-.08,0.)
  y.root.position=yp
  y.root.rotation=Vector3(0.,PI+.10,0.)
  c.body.position=Vector3(0.,.805,0.)
  y.body.position=Vector3(0.,.845,0.)
  c.head.rotation=Vector3(-.05+.04*sin(clock*.9),sin(clock*.55)*.18,.04*sin(clock*1.1))
  y.head.rotation=Vector3(-.10+.05*sin(clock*.8+1.),sin(clock*.62+2.)*.24,.06*sin(clock*1.25))
  c.face.set_shader_parameter("smile",.62)
  y.face.set_shader_parameter("smile",.86)
  c.face.set_shader_parameter("lid",.22+.18*sin(clock*.7))
  y.face.set_shader_parameter("lid",.18+.22*sin(clock*.6+1.))
  c.shade.visible=false
  y.shade.visible=false
  if bath_light:
   bath_light.light_energy=lerpf(bath_light.light_energy,3.2+.35*sin(clock*2.2),1.-exp(-dt*5.))
  # Periodic gentle warm bath ripples.
  var dw=_dam_water()
  if dw and int(floor(clock*1.3))!=int(floor((clock-dt)*1.3)):
   dw.emit_ripple(BATH_POS+Vector3(randf_range(-.35,.35),0.,randf_range(-.65,.65)),.45)
 elif scene_mode=="camp":
  # Cozy seated pose facing the crackling warehouse campfire!
  var cp=Vector3(-270.35,152.02,1254.35)
  var yp=Vector3(-269.95,152.02,1256.25)
  var c_yaw=atan2(CAMP_POS.x-cp.x,CAMP_POS.z-cp.z)
  var y_yaw=atan2(CAMP_POS.x-yp.x,CAMP_POS.z-yp.z)
  c.sit_w=1.
  y.sit_w=1.
  c.warm=.92
  y.warm=.88
  c.root.position=cp
  c.root.rotation=Vector3(0.,c_yaw,0.)
  y.root.position=yp
  y.root.rotation=Vector3(0.,y_yaw,0.)
  c.tick(h.stroll,cp,yp,dt,h.elapsed,true)
  y.tick(h.stroll,yp,cp,dt,h.elapsed,true)
  c.sit_w=1.
  y.sit_w=1.
  c.warm=.92
  y.warm=.88
  if chito_react_t>0.:
   # Chito glances sharply over at Yuuri in exasperation when Yuuri tosses a book page into the fire!
   c.head.rotation.y=lerp_angle(c.head.rotation.y,.85,clampf(chito_react_t,0.,1.))
   c.face.set_shader_parameter("smile",0.)
   y.face.set_shader_parameter("smile",.92)

func apply_camera(dt:float)->bool:
 if scene_mode in ["","film"]:return false
 var goal_pos:Vector3
 var goal_look:Vector3
 var goal_fov=54.
 if scene_mode=="bath":
  var ang=.23+.14*sin(scene_t*.16)
  goal_look=BATH_POS+Vector3(.06,.13,0.)
  goal_pos=goal_look+Vector3(-2.29,1.31+.09*cos(scene_t*.22),sin(ang)*2.91)
  goal_fov=52.
 else:
  var ang=.102*sin(scene_t*.14)-.03
  goal_look=CAMP_POS+Vector3(-.88,.485,0.)
  goal_pos=goal_look+Vector3(3.84,1.03+.09*cos(scene_t*.20),ang*4.)
  goal_fov=42.
 # The ordinary follow camera resets its rotation every tick. Use the continuous
 # shot directly, under the existing fade, so that it cannot pull us off axis.
 h.cam.global_transform=Transform3D(Basis.IDENTITY,goal_pos).looking_at(goal_look,Vector3.UP)
 h.cam.fov=goal_fov
 h.light.visible=false
 return true

# ---------- Per-Frame Update ----------

func update(dt:float):
 clock+=dt
 if not h or h.state!="play":return
 if not props_built and h.player.position.distance_to(CAMP_POS)<260.:
  _ensure_props()

 bath_splash_cd=maxf(0.,bath_splash_cd-dt)
 chito_react_t=maxf(0.,chito_react_t-dt)
 camp_flare=move_toward(camp_flare,0.,dt*.65)

 if camp_flare_light:
  var flk=sin(clock*13.)*.18+cos(clock*21.)*.12
  camp_flare_light.light_energy=(camp_flare*7.5+(1.8 if scene_mode=="camp" else 0.))*(1.+flk)

 if scene_mode!="":
  scene_t+=dt
  pose_vignette(dt)

 # Update bottom-right chalk prompt during Pipe Bath / Warehouse Campfire vignettes!
 if is_instance_valid(hint_ui):
  if scene_mode=="bath" and not transitioning:
   hint_ui.set_hint("F 拍打热水    ·    Space 起身离开",true)
  elif scene_mode=="camp" and not transitioning:
   hint_ui.set_hint("F 添柴（烧书取暖）    ·    Space 休息至天明",true)
  else:
   hint_ui.set_hint("",false)
  hint_ui.tick(dt)

 # 3D spatialized crackling campfire audio anchored at the warehouse fire ring.
 if sfx_fire and not h.silent_test:
  var d_fire=h.player.position.distance_to(CAMP_POS)
  if d_fire<34. and h.state=="play":
   if not sfx_fire.playing:sfx_fire.play()
   var duck=-4.5 if (dir_ref and dir_ref.clip_playing) else 0.
   sfx_fire.volume_db=-8.5+camp_flare*3.+duck
  else:
   sfx_fire.volume_db=-80.
   if sfx_fire.playing:sfx_fire.stop()

 # Gentle bobbing shimmer on the story shallow-water fish until picked up!
 if is_instance_valid(story_fish_node) and story_fish_node.visible:
  story_fish_node.position.y=STORY_FISH_POS.y+sin(clock*2.2)*.012
  story_fish_node.rotation.y=sin(clock*.7)*.14
 if fish_hide_t>=0.:
  fish_hide_t-=dt
  if fish_hide_t<=0. and is_instance_valid(story_fish_node):
   story_fish_node.visible=false
   fish_hide_t=-1.

 # Right as Yuuri marvels ("哇——！"), turn the camera smoothly OUTWARD over the sunlit water toward the open-sky rainbow!
 if not rainbow_gaze_done and dir_ref and dir_ref.cur_clip_key=="ep02_11" and dir_ref.clip_clock>=29.8 and not dir_ref.is_scenic():
  rainbow_gaze_done=true
  dir_ref.trigger_dam_rainbow(0.)
  dir_ref.start_scenic({
   "target_pos":RAINBOW_LOOK_POS,
   "dur":8.4,
   "ease_in":1.8,
   "ease_out":1.6,
   "sky_gaze":true,
   "cam_back":4.8,
   "cam_side":.85,
   "cam_height":1.28,
   "drift_up":14.0,
  })

 # Wrap up Episode 2 V1 cleanly once the fish discussion finishes!
 if not ep2_done and fish_picked and dir_ref and not dir_ref.clip_playing and not dir_ref.is_scenic():
  if ep2_done_wait<0.:
   ep2_done_wait=1.2
  else:
   ep2_done_wait-=dt
   if ep2_done_wait<=0.:
    ep2_done=true
    h.say("第二集 · 泡澡 / 日记 / 洗衣  完",4.2)
