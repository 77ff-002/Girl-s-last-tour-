extends "res://story/chapter_base.gd"
# Chapter 01 ("星空 / 战争" — Spacious Episode 1 exploration across Layer 1):
# 01 Tunnel -> 02 Exit -> 03 Bridge-end Starry Sky scenic ->
# X1 South-East Yard (scavenge Fuel drums) -> X2 North-East Yard (scavenge 6.5mm Rifle Ammo) ->
# X3 North-Mid Open Plaza (04/05 Tin-Can Shooting Range) -> 06 Weapons Graveyard ->
# 07 Giant Bomber Airplane (free camera, no forced closeup!) ->
# 09a/09b Exterior Airplane Supply Crate (discover -> open -> reveal rations -> lift!) ->
# 08 West Snowfield War & Food Talk.

const FUEL_CACHE_POS=Vector3(398.,152.,1168.)
const AMMO_CACHE_POS=Vector3(394.,152.,1044.)
const RANGE_CAMP_POS=Vector3(274.,152.,1068.)
const RANGE_POS=Vector3(274.,152.,1059.2)
const AIRPLANE_SUPPLY_POS=Vector3(246.,152.,1134.)

const RATION_DISCOVER_VOICE="ep01_09a"
const RATION_DISCOVER_CUES=[
 [0.85,2.65,1,"咦，小千，这边这个呢？"],
 [2.95,4.55,0,"嗯？是什么呀？"],
]
const RATION_OPEN_VOICE="ep01_09b"
const RATION_OPEN_CUES=[
 [1.25,2.35,0,"是军用口粮吗？"],
 [2.95,3.95,1,"哇啊——！"],
 [4.60,5.35,1,"好多啊！"],
 [6.05,6.60,0,"嗯！"],
 [8.05,9.35,0,"一、二、起！"],
]
const EXPLORE_VOICE="ep01_05"
const EXPLORE_CUES=[
 [1.05,2.15,1,"命中！"],
 [3.25,4.85,1,"小千也来打打看吗？"],
 [5.35,7.05,0,"不，我就算了。"],
 [8.00,9.50,1,"毕竟你枪法烂透了嘛。"],
 [10.10,11.35,0,"要你多嘴！"],
 [11.80,13.85,1,"小千不要带武器吗？"],
 [14.20,15.60,0,"要那种东西干嘛，不需要。"],
 [21.15,22.85,1,"明明这里到处都是啊。"],
 [23.30,24.80,0,"大多数都是垃圾吧。"],
 [25.60,28.85,0,"不过嘛……再多探索一下也好。"],
]
const WAR_CUES=[
 [2.20,2.60,1,"嗯？"],
 [3.85,8.45,0,"比如说有三个人，可食物只有两人份的时候……"],
 [8.95,11.35,0,"就只能拿起武器来争夺了啊。"],
 [12.95,14.70,0,"想必古今都是一样的。"],
 [16.50,17.45,1,"哦——"],
]

const BEATS=[
 # 01. Underground dark pipe tunnel (50ms waveform-verified!)
 {
  "id":"ep1_tunnel",
  "pos":Vector3(722.,152.,1120.),
  "radius":14.,
  "voice":"ep01_01",
  "cues":[
   [1.20,5.25,1,"好暗……好暗……好暗！"],
   [7.90,11.25,1,"好——暗——啊——"],
   [12.25,13.00,0,"吵死了。"],
   [14.15,14.75,1,"抱歉嘛。"],
   [16.60,17.30,0,"算了。"],
  ],
 },
 # 02. Emerging from the tunnel mouth onto the open-air exit truss bridge
 {
  "id":"ep1_exit_tunnel",
  "pos":Vector3(500.,154.,1165.),
  "radius":18.,
  "voice":"ep01_02",
  "cues":[
   [5.80,7.35,1,"哇啊——"],
   [16.35,18.05,1,"好厉害！"],
   [18.55,20.65,1,"好亮啊，小千！"],
   [28.55,29.70,0,"原来是夜晚啊。"],
   [30.35,31.35,1,"嗯——"],
  ],
 },
 # 03. Bridge end: first full view of the starry sky over the Layer 1 snowfield + original anime "星 空" font & shooting stars!
 {
  "id":"ep1_starry_sky",
  "pos":Vector3(400.,152.,1105.),
  "radius":13.,
  "voice":"ep01_03",
  "cues":[
   [0.70,4.30,1,"我都不知道，原来夜晚这么明亮啊。"],
   [5.65,8.35,0,"因为一直都在漆黑的地下洞里啊。"],
   [8.65,10.45,0,"眼睛变得对光线更敏感了。"],
   [11.10,14.80,1,"那等太阳升起来后会变成什么样啊？"],
   [16.20,17.05,0,"会被晒死。"],
   [17.30,20.35,1,"呜哇啊啊啊——！"],
   [20.40,21.55,0,"吵死了！"],
   [22.65,23.10,1,"哦。"],
   [28.35,29.60,1,"哈啊——"],
  ],
  "scenic":{
   "style":"starry_anime",
   "title":"星  空",
   "dur":12.5,
   "ease_in":2.6,
   "ease_out":2.2,
   "title_in0":2.0,
   "title_in1":3.6,
   "title_out0":8.6,
   "title_out1":10.3,
   "sky_gaze":true,
   "cam_back":4.6,
   "cam_side":.55,
   "cam_height":1.48,
   "look_pitch_deg":32.,
  },
 },
 # 06. Snowfield military ruins & tank/artillery graveyard (between X3 shooting range and giant airplane)
 {
  "id":"ep1_weapons_field",
  "pos":Vector3(286.,152.5,1116.),
  "radius":20.,
  "wait_quiet":true,
  "voice":"ep01_06",
  "cues":[
   [0.80,1.90,1,"机关枪。"],
   [4.10,5.00,1,"炮弹。"],
   [6.45,7.25,1,"坦克！"],
   [7.55,8.15,0,"嗯？"],
   [18.85,21.65,1,"呐，你说坦克好不好吃啊？"],
   [22.10,23.15,0,"你咬一口试试看嘛。"],
   [25.55,26.95,1,"啊————"],
   [27.00,28.75,0,"你真要咬啊！"],
   [28.80,31.15,1,"啊——唔！"],
  ],
 },
 # 07. Approaching the real giant bomber airplane wreck (free camera, NO forced closeup!)
 {
  "id":"ep1_airplane",
  "pos":Vector3(258.,152.2,1122.),
  "radius":20.,
  "wait_quiet":true,
  "voice":"ep01_07",
  "cues":[
   [0.90,1.35,1,"啊……"],
   [4.35,5.10,1,"好厉害！"],
   [5.30,6.25,1,"是飞机啊！"],
   [7.10,8.45,1,"哇啊——"],
   [12.20,13.45,1,"它飞过吗？"],
   [13.80,14.85,0,"从前飞过吧。"],
   [15.75,16.95,1,"我也好想飞飞看啊。"],
   [17.00,17.75,0,"不可能吧。"],
   [17.85,19.35,1,"小千肯定也想飞吧？"],
   [19.60,21.10,0,"不，一点也不。"],
  ],
 },
 # 09a. Discovering the closed military crate right outside the bomber airplane ("咦，小千，这边这个呢？")
 {
  "id":"ep1_crate_spot",
  "pos":AIRPLANE_SUPPLY_POS,
  "radius":11.5,
  "requires":"ep1_airplane",
  "wait_quiet":true,
  "voice":RATION_DISCOVER_VOICE,
  "cues":RATION_DISCOVER_CUES,
 },
 # 08. War & food conversation far west along the quiet snowfield (tons of breathing room after airplane!)
 {
  "id":"ep1_food_war",
  "pos":Vector3(168.,152.5,1063.),
  "radius":24.,
  "requires":"ep1_airplane",
  "wait_quiet":true,
  "voice":"ep01_08",
  "cues":WAR_CUES,
 },
]

const CH1_PLAYLIST=["bgm_main","bgm_silence","bgm_end"]

var fuel_built=false
var fuel_taken=false
var fuel_pos=Vector3.ZERO
var fuel_node=null
var fuel_hide_t=-1.

var ammo_built=false
var ammo_taken=false
var ammo_pos=Vector3.ZERO
var ammo_node=null
var ammo_hide_t=-1.

var range_built=false
var cans=[]
var cans_hit=0
var can_prompt_pos=Vector3.ZERO
var hit_bark_idx=0
var miss_bark_idx=0
var explore_triggered=false

var supply_built=false
var ration_node=null
var ration_pos=Vector3.ZERO
var ration_taken=false
var ration_lift_t=-1.
var ration_hide_t=-1.
var rations_count=0

var chapter_done=false
var dawn_started=false
var dawn_wait_t=-1.
var dawn_bgm_faded=false
var dawn_rest_t=0.
var played_exit_starry=false
var played_scenic_starry=false
var played_war_cue=false

func chapter_id()->String:
 return "ep01"

func voice_dir()->String:
 return "ep01"

func get_beats()->Array:
 return BEATS

func get_interactions()->Dictionary:
 return {
  "ep1_starry_sky":["range_talk"],
  "ep1_crate_spot":["ration_open"],
 }

func get_playlist()->Array:
 return CH1_PLAYLIST

func is_done()->bool:
 return chapter_done

func on_progress_advance(id:String):
 if dir_ref and end_order_idx>=0 and dir_ref.order.get(id,-1)>end_order_idx:
  chapter_done=true
  dawn_started=true

func save_state(out:Dictionary):
 out["day"]=chapter_done

func load_state(data:Dictionary):
 if data.get("day",false) or (dir_ref and dir_ref.reached("ep1_food_war")):
  dawn_started=true
  snap_to_daytime()

func begin_dawn():
 if not dir_ref or not dir_ref.title_fx:return
 dir_ref.title_fx.begin_dawn_flash(func():
  if not dir_ref or not dir_ref.reached_after(self):snap_to_daytime()
 )

func collect_callouts(want:Dictionary):
 if can_pickup_fuel():
  want["fuel"]={"pos":fuel_pos+Vector3(0.,.65,0.),"items":[{"key":"F","label":"捡起备用汽油"}],"seed":2.3}
 if can_pickup_ammo():
  want["ammo"]={"pos":ammo_pos+Vector3(0.,.45,0.),"items":[{"key":"F","label":"捡起步枪子弹"}],"seed":2.9}
 if can_pickup_ration():
  want["ration"]={"pos":ration_pos+Vector3(0.,.62,0.),"items":[{"key":"F","label":"打开补给箱"}],"seed":3.4}
 if can_reset_cans():
  want["cans"]={"pos":can_prompt_pos+Vector3(0.,.86,0.),"items":[{"key":"F","label":"重摆罐子"}],"seed":5.1}

func handle_interact()->bool:
 if pickup_fuel():
  if dir_ref and dir_ref.guide:dir_ref.guide.pulse("fuel")
  return true
 if pickup_ammo():
  if dir_ref and dir_ref.guide:dir_ref.guide.pulse("ammo")
  return true
 if pickup_ration():
  if dir_ref and dir_ref.guide:dir_ref.guide.pulse("ration")
  return true
 if can_reset_cans() and (not dir_ref or not dir_ref.rifle or (not dir_ref.rifle.can_return() and not dir_ref.rifle.can_take())):
  if dir_ref and dir_ref.guide:dir_ref.guide.pulse("cans")
  reset_cans()
  return true
 return false

func resolve_route_goal(p:Vector3)->Dictionary:
 if chapter_done or p.y>=270. or not h or not h.city or h.city.chosen:return {}
 if not dir_ref.reached("ep1_tunnel") and p.x>708.:
  return {"pos":Vector3(722.,152.,1120.),"label":"隧道深处","direct":true}
 if not dir_ref.reached("ep1_exit_tunnel") and p.x>508.:
  return {"pos":Vector3(500.,154.,1165.),"label":"隧道出口","direct":false}
 if not dir_ref.reached("ep1_starry_sky"):
  return {"pos":Vector3(400.,152.,1105.),"label":"星空桥尽头","direct":false}
 if not dir_ref.reached("range_talk") and not fuel_taken:
  var fp=fuel_pos if fuel_built else FUEL_CACHE_POS
  return {"pos":fp,"label":"东南空地 · 备用汽油","direct":true}
 if not dir_ref.reached("range_talk") and not ammo_taken:
  var ap=ammo_pos if ammo_built else AMMO_CACHE_POS
  return {"pos":ap,"label":"东北空地 · 步枪子弹","direct":true}
 if not dir_ref.reached("range_talk") and not explore_triggered:
  if not dir_ref.yuuri_armed and h.bike and p.distance_to(RANGE_CAMP_POS)<38.:
   return {"pos":h.bike.position if not h.driving else RANGE_CAMP_POS,"label":"中北空地 · 雪原靶场" if h.driving else "履带车取枪","direct":true}
  if dir_ref.yuuri_armed and p.distance_to(RANGE_POS)<42.:
   return {"pos":RANGE_POS,"label":"罐子靶场","direct":true}
  return {"pos":RANGE_CAMP_POS,"label":"中北空地 · 雪原靶场","direct":true}
 if not dir_ref.reached("ep1_weapons_field"):
  return {"pos":Vector3(286.,152.5,1116.),"label":"武器墓场","direct":p.distance_to(Vector3(286.,152.5,1116.))<60.}
 if not dir_ref.reached("ep1_airplane"):
  return {"pos":Vector3(258.,152.2,1122.),"label":"巨型飞机残骸","direct":p.distance_to(Vector3(258.,152.2,1122.))<55.}
 if not dir_ref.reached("ration_open") and not ration_taken:
  var rp=ration_pos if supply_built else AIRPLANE_SUPPLY_POS
  return {"pos":rp,"label":"飞机外补给箱","direct":p.distance_to(rp)<44.}
 if not dir_ref.reached("ep1_food_war"):
  return {"pos":Vector3(168.,152.5,1063.),"label":"雪原前路","direct":false}
 return {}

func update_bgm(dt:float,bgm)->bool:
 if dawn_rest_t>0.:dawn_rest_t=maxf(0.,dawn_rest_t-dt)
 if chapter_done and not dawn_bgm_faded:
  dawn_bgm_faded=true
  dawn_rest_t=24.0
  # Extended 11.5s graceful farewell after Dawn White Flash so music lingers into bright morning air!
  bgm.fade_to_silence(11.5,24.0)
 if dawn_rest_t>0. and (not dir_ref or not dir_ref.reached_after(self)):
  return true
 var is_starry_scenic=dir_ref!=null and dir_ref.is_scenic() and dir_ref.scenic!=null and str(dir_ref.scenic.get("style",""))=="starry_anime"
 if is_starry_scenic:
  if bgm.cur_key=="bgm_starry":
   bgm.target_db=-10.2
  elif not played_scenic_starry:
   played_scenic_starry=true
   played_exit_starry=true
   bgm.cue("bgm_starry",-10.2,1.8,2.4,.6,true)
  return true
 if not h or not h.player or h.player.position.y>=270.:
  return false
 var trig=dir_ref.triggered if dir_ref else {}
 var px=h.player.position.x
 var in_tunnel=px>515. and not trig.has("ep1_exit_tunnel") and not played_exit_starry
 if in_tunnel:
  # Original EP01 Dark Underground Tunnel: 100% silent musically (pure engine pipe echo!).
  return true
 if (trig.has("ep1_exit_tunnel") or px<=515.) and not played_exit_starry and not trig.has("ep1_weapons_field"):
  played_exit_starry=true
  bgm.cue("bgm_starry",-10.8,2.0,2.4,.6,true)
  return true
 if trig.has("ep1_food_war") and not played_war_cue:
  played_war_cue=true
  if bgm.is_silent():
   bgm.cue("bgm_end",-14.8,3.4,3.4,1.5,false)
  return true
 if bgm.is_silent() and bgm.quiet_cd<=0.:
  var armed_now=dir_ref!=null and dir_ref.yuuri_armed
  if not armed_now:
   bgm.play_next_from(CH1_PLAYLIST,-14.5,3.6)
 return true

func apply_sky(instant:bool=false):
 if not h or not h.city or chapter_done:return
 # Chapter 1 (Layer 1, y < 270m): starry night sky stays active until Chapter 1 finishes!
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

func snap_to_daytime():
 chapter_done=true
 if not h or not h.city:return
 var air=h.city.air
 air.set_weather(air.Weather.CLEAR)
 air.set_light(air.Light.DAY)
 air.sun_angle=.77
 air.az=.94
 air.night=0.
 air.amber=0.
 air.wash=1.
 air.sky.set_shader_parameter("night",0.)
 air.sky.set_shader_parameter("dusk",0.)
 air.sky.set_shader_parameter("wash",1.)
 h.style.screen.set_shader_parameter("night",false)
 h.style.screen.set_shader_parameter("wash",1.)
 air.update(.05,h.player.position,h.city.at,false,0.)

func _ground_y(p:Vector3)->float:
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x,p.y+5.5,p.z),Vector3(p.x,p.y-7.5,p.z),1,[h.player.get_rid()]))
 return hit.position.y if hit else p.y

func _add_beacon(pos:Vector3,col:Color,energy:float,range_m:float):
 var l=OmniLight3D.new()
 l.position=pos
 l.light_color=col
 l.light_energy=energy
 l.omni_range=range_m
 root.add_child(l)

# ---------- X1 South-East Yard: Scavenge Backup Fuel Drum ----------

func _build_fuel_cache():
 if fuel_built:return
 fuel_built=true
 var gy=_ground_y(FUEL_CACHE_POS)
 var base_p=Vector3(FUEL_CACHE_POS.x,gy,FUEL_CACHE_POS.z)

 var crate=load("res://props/Case.glb").instantiate()
 crate.position=base_p+Vector3(-1.1,0.,-.35)
 crate.rotation.y=.42
 root.add_child(crate)

 var lantern=load("res://props/Lantern.glb").instantiate()
 lantern.position=base_p+Vector3(-1.1,.52,-.35)
 root.add_child(lantern)
 _add_beacon(base_p+Vector3(-1.1,1.35,-.35),Color("ffbc6d"),3.6,24.)

 # Decorative background drums + 1 pickable backup fuel drum.
 var d1=load("res://props/Drum.glb").instantiate()
 d1.position=base_p+Vector3(-.45,0.,-1.15)
 d1.rotation.y=.8
 root.add_child(d1)
 var d2=load("res://props/Drum.glb").instantiate()
 d2.position=base_p+Vector3(.55,.34,-1.05)
 d2.rotation=Vector3(PI*.5,.45,0.)
 root.add_child(d2)

 var fp=base_p+Vector3(.25,0.,.35)
 fp.y=_ground_y(fp)
 fuel_pos=fp
 fuel_node=load("res://props/Drum.glb").instantiate()
 fuel_node.position=fp
 fuel_node.scale=Vector3.ONE*.72
 root.add_child(fuel_node)

func can_pickup_fuel()->bool:
 if not fuel_built or fuel_taken or not is_instance_valid(fuel_node):return false
 if h.driving or dir_ref.yuuri_armed or not h.stroll or not h.stroll.active or h.stroll.chito.pickup_t>=0.:return false
 return h.player.position.distance_to(fuel_pos)<2.7

func pickup_fuel()->bool:
 if not can_pickup_fuel():return false
 fuel_taken=true
 fuel_hide_t=.38
 var to_item=(fuel_pos-h.stroll.chito.root.position).slide(Vector3.UP)
 var yaw=atan2(to_item.x,to_item.z) if to_item.length()>.05 else h.stroll.chito.root.rotation.y
 h.stroll.chito.trigger_pickup(yaw)
 h.stroll.yuuri.trigger_cheer(2.0)
 dir_ref.rifle.clear_aim()
 dir_ref.play_pick()
 if h.bag:
  h.bag.add_item("fuel",1)
  h.bag.fuel_pct=minf(100.,h.bag.fuel_pct+25.)
 if h.journey:
  h.journey.fuel=minf(1.,h.journey.fuel+.35)
 h.say("获得了 备用汽油罐 ×1（按 N 打开背包查看）",2.6)
 return true

# ---------- X2 North-East Yard: Scavenge 6.5mm Rifle Ammo ----------

func _build_ammo_cache():
 if ammo_built:return
 ammo_built=true
 var gy=_ground_y(AMMO_CACHE_POS)
 var base_p=Vector3(AMMO_CACHE_POS.x,gy,AMMO_CACHE_POS.z)

 var crate_bg=load("res://props/Case.glb").instantiate()
 crate_bg.position=base_p+Vector3(-1.25,0.,-.4)
 crate_bg.rotation.y=-.32
 crate_bg.scale=Vector3(1.15,1.15,1.15)
 root.add_child(crate_bg)

 var lantern=load("res://props/Lantern.glb").instantiate()
 lantern.position=base_p+Vector3(-1.25,.60,-.4)
 root.add_child(lantern)
 _add_beacon(base_p+Vector3(-1.25,1.40,-.4),Color("ffd180"),3.6,24.)

 var pack=load("res://props/Pack.glb").instantiate()
 pack.position=base_p+Vector3(-.35,0.,-.95)
 pack.rotation.y=.65
 root.add_child(pack)

 var ap=base_p+Vector3(.35,0.,.35)
 ap.y=_ground_y(ap)
 ammo_pos=ap
 ammo_node=load("res://props/Case.glb").instantiate()
 ammo_node.position=ap
 ammo_node.scale=Vector3(.62,.52,.62)
 ammo_node.rotation.y=.25
 root.add_child(ammo_node)

func can_pickup_ammo()->bool:
 if not ammo_built or ammo_taken or not is_instance_valid(ammo_node):return false
 if h.driving or dir_ref.yuuri_armed or not h.stroll or not h.stroll.active or h.stroll.chito.pickup_t>=0.:return false
 return h.player.position.distance_to(ammo_pos)<2.7

func pickup_ammo()->bool:
 if not can_pickup_ammo():return false
 ammo_taken=true
 ammo_hide_t=.38
 var to_item=(ammo_pos-h.stroll.chito.root.position).slide(Vector3.UP)
 var yaw=atan2(to_item.x,to_item.z) if to_item.length()>.05 else h.stroll.chito.root.rotation.y
 h.stroll.chito.trigger_pickup(yaw)
 h.stroll.yuuri.trigger_cheer(2.2)
 dir_ref.rifle.clear_aim()
 dir_ref.play_pick()
 # Load 5 rounds directly into the Type 38 mag if empty + 10 reserve rounds in Backpack (15 total!).
 var to_bag=15
 if dir_ref.rifle and dir_ref.rifle.mag==0:
  dir_ref.rifle.mag=5
  to_bag=10
 if h.bag:
  h.bag.add_item("ammo",to_bag)
 h.say("获得了 6.5mm 步枪弹 ×15（可前往中北空地打靶）",2.8)
 return true

# ---------- X3 North-Mid Open Plaza: Tin-Can Shooting Range ----------

func _build_range():
 if range_built:return
 range_built=true
 var cy=_ground_y(RANGE_CAMP_POS)
 var base_p=Vector3(RANGE_CAMP_POS.x,cy,RANGE_CAMP_POS.z)

 var crate=load("res://props/Case.glb").instantiate()
 crate.position=base_p+Vector3(-1.35,0.,.4)
 crate.rotation.y=.35
 root.add_child(crate)

 var lantern=load("res://props/Lantern.glb").instantiate()
 lantern.position=base_p+Vector3(-1.35,.52,.4)
 root.add_child(lantern)
 _add_beacon(base_p+Vector3(-1.35,1.25,.4),Color("ffbe73"),3.4,22.)

 var ry=_ground_y(RANGE_POS)
 var rbase=Vector3(RANGE_POS.x,ry,RANGE_POS.z)
 can_prompt_pos=base_p+Vector3(-1.35,0.,.4)
 for sx in [-.75,.75]:
  var stand=load("res://props/Case.glb").instantiate()
  stand.position=rbase+Vector3(sx,0.,0.)
  stand.scale=Vector3(1.15,1.35,1.0)
  root.add_child(stand)
 _add_beacon(rbase+Vector3(0.,1.75,1.1),Color("ffd799"),2.5,11.)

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

# ---------- Giant Airplane Exterior: Two-Phase Military Ration Crate ----------

func _build_airplane_supply():
 if supply_built:return
 supply_built=true
 var sy=_ground_y(AIRPLANE_SUPPLY_POS)
 var base_p=Vector3(AIRPLANE_SUPPLY_POS.x,sy,AIRPLANE_SUPPLY_POS.z)

 var crate_bg=load("res://props/Case.glb").instantiate()
 crate_bg.position=base_p+Vector3(-1.35,0.,-.35)
 crate_bg.rotation.y=-.25
 root.add_child(crate_bg)

 var lantern=load("res://props/Lantern.glb").instantiate()
 lantern.position=base_p+Vector3(-1.35,.52,-.35)
 root.add_child(lantern)
 _add_beacon(base_p+Vector3(-1.35,1.28,-.35),Color("ffc87a"),3.6,22.)

 # Closed military supply crate right outside the bomber wing; rations stay hidden inside until opened with F!
 var cp=base_p+Vector3(.15,0.,.25)
 cp.y=_ground_y(cp)
 ration_pos=cp
 var main_crate=load("res://props/Case.glb").instantiate()
 main_crate.position=cp
 main_crate.rotation.y=.35
 main_crate.scale=Vector3(1.12,1.02,1.12)
 root.add_child(main_crate)

 ration_node=load("res://props/Rations.glb").instantiate()
 ration_node.position=cp+Vector3(0.,.54,0.)
 ration_node.rotation.y=-.35
 ration_node.scale=Vector3.ONE*1.3
 ration_node.visible=false
 root.add_child(ration_node)

func can_pickup_ration()->bool:
 if not supply_built or ration_taken or not is_instance_valid(ration_node):return false
 if h.driving or dir_ref.yuuri_armed or not h.stroll or not h.stroll.active or h.stroll.chito.pickup_t>=0.:return false
 return h.player.position.distance_to(ration_pos)<2.8

func can_reset_cans()->bool:
 if not range_built or cans_hit<=0 or h.driving or not h.stroll or not h.stroll.active:return false
 return h.player.position.distance_to(can_prompt_pos)<2.7

func reset_cans():
 cans_hit=0
 for c in cans:
  c.hit=false
  c.active=false
  c.vel=Vector3.ZERO
  c.avel=Vector3.ZERO
  c.node.position=c.home
  c.node.rotation=Vector3.ZERO
 if h.bag and ammo_taken:h.bag.ensure_min_item("ammo",10)
 dir_ref.play_pick()

func pickup_ration()->bool:
 if not can_pickup_ration():return false
 ration_taken=true
 # Phase 2: Immediately reveal the packed military rations on the opened crate as "是军用口粮吗？哇啊——！好多啊！" plays!
 if is_instance_valid(ration_node):
  ration_node.visible=true
 ration_lift_t=8.05
 ration_hide_t=8.65
 var to_item=(ration_pos-h.stroll.chito.root.position).slide(Vector3.UP)
 var yaw=atan2(to_item.x,to_item.z) if to_item.length()>.05 else h.stroll.chito.root.rotation.y
 h.stroll.chito.root.rotation.y=yaw
 h.stroll.yuuri.trigger_cheer(4.5)
 dir_ref.rifle.clear_aim()
 dir_ref.play_pick()
 rations_count+=2
 if h.bag:h.bag.add_item("ration",2)
 if h.journey:
  h.journey.bag[0]=mini(h.journey.BAG,h.journey.bag[0]+2)
 dir_ref.play_interaction("ration_open",RATION_OPEN_VOICE,RATION_OPEN_CUES,0.)
 return true

func find_aim_can(ray_origin:Vector3,ray_dir:Vector3)->Dictionary:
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

func hit_can(c:Dictionary,origin:Vector3,dir:Vector3)->Vector3:
 var c_pos:Vector3=c.node.global_position+Vector3(0.,.11,0.)
 var was_hit=c.hit
 c.hit=true
 c.active=true
 var side_err=(c_pos-origin).cross(dir).y
 c.vel=dir*13.2+Vector3(randf_range(-1.2,1.2),randf_range(3.8,5.5),randf_range(-1.2,1.2))
 c.avel=Vector3(randf_range(-16.,16.),clampf(side_err*18.,-16.,16.),randf_range(-16.,16.))
 if not was_hit:
  cans_hit+=1
 return c_pos

func on_shot(did_hit:bool):
 if did_hit:
  if cans_hit==3 and not explore_triggered:
   explore_triggered=true
   dir_ref.play_interaction("range_talk",EXPLORE_VOICE,EXPLORE_CUES,0.)
  else:
   var key="ep01_hit_1" if hit_bark_idx%2==0 else "ep01_hit_2"
   hit_bark_idx+=1
   dir_ref.queue_bark(key,.22)
 elif h.player.position.distance_to(RANGE_POS)<30.:
  var key="ep01_miss_1" if miss_bark_idx%2==0 else "ep01_miss_2"
  miss_bark_idx+=1
  dir_ref.queue_bark(key,.26)

func on_rifle_returned():
 if cans_hit>=1 and not explore_triggered:
  explore_triggered=true
  dir_ref.play_interaction("range_talk",EXPLORE_VOICE,EXPLORE_CUES,2.9)

func update(dt:float):
 if not h.flying and h.state=="play":
  # Build within 42m so city.sync() (+-46m collision window) has guaranteed ground colliders loaded!
  if not fuel_built and h.player.position.distance_to(FUEL_CACHE_POS)<42.:
   _build_fuel_cache()
  if not ammo_built and h.player.position.distance_to(AMMO_CACHE_POS)<42.:
   _build_ammo_cache()
  if not range_built and h.player.position.distance_to(RANGE_CAMP_POS)<42.:
   _build_range()
  if not supply_built and h.player.position.distance_to(AIRPLANE_SUPPLY_POS)<42.:
   _build_airplane_supply()

 if fuel_hide_t>=0.:
  fuel_hide_t-=dt
  if fuel_hide_t<=0. and is_instance_valid(fuel_node):
   fuel_node.visible=false
   fuel_hide_t=-1.
 if ammo_hide_t>=0.:
  ammo_hide_t-=dt
  if ammo_hide_t<=0. and is_instance_valid(ammo_node):
   ammo_node.visible=false
   ammo_hide_t=-1.
 # Sync Chito's lift-up motion right when "一、二、起！" plays at t=7.3s of ep01_09b!
 if ration_lift_t>=0.:
  ration_lift_t-=dt
  if ration_lift_t<=0.:
   ration_lift_t=-1.
   if h.stroll and h.stroll.active and not h.driving:
    var to_item=(ration_pos-h.stroll.chito.root.position).slide(Vector3.UP)
    var yaw=atan2(to_item.x,to_item.z) if to_item.length()>.05 else h.stroll.chito.root.rotation.y
    h.stroll.chito.trigger_pickup(yaw)
 if ration_hide_t>=0.:
  ration_hide_t-=dt
  if ration_hide_t<=0. and is_instance_valid(ration_node):
   ration_node.visible=false
   ration_hide_t=-1.

 # End of Episode 1: after the final dialogue (ep1_food_war) finishes, pause briefly then trigger Dawn White Flash -> Daytime!
 if not dawn_started and dir_ref and dir_ref.triggered.has("ep1_food_war") and not dir_ref.clip_playing and not dir_ref.is_scenic() and h.state=="play":
  if dawn_wait_t<0.:
   dawn_wait_t=1.1
  else:
   dawn_wait_t-=dt
   if dawn_wait_t<=0.:
    dawn_started=true
    dawn_wait_t=-1.
    dir_ref.begin_dawn_transition()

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
