extends RefCounted
# Chapter 01 ("星空 / 战争" — Episode 1 canon sequence):
# 01 Tunnel dark -> 02 Tunnel exit -> 03 Bridge-end Starry Sky scenic ->
# 04/05 Snowfield tin-can shooting range -> 06 Weapons graveyard ->
# 07 Real giant bomber airplane wreck scenic -> 08 War & food talk ->
# 09 Military ration cache discovery right outside the airplane wreck!

const RANGE_CAMP_POS=Vector3(376.,152.,1105.)
const RANGE_POS=Vector3(376.,152.,1096.2)
# Exact world coordinates of the real 63.6m x 42.7m bomber airplane model on Layer 1 snowfield:
const AIRPLANE_LOOK_POS=Vector3(248.,156.2,1154.)
const AIRPLANE_SUPPLY_POS=Vector3(252.,152.,1131.5)

const RATION_VOICE="ep01_09"
const RATION_CUES=[
 [0.7,2.7,1,"咦，小千，这边这个呢？"],
 [2.9,4.6,0,"嗯？是什么呀？"],
 [9.6,10.7,0,"嗯……"],
 [11.3,12.5,1,"嗯？！"],
 [13.8,15.5,0,"是军用口粮吗？"],
 [15.7,17.1,1,"哇啊——！"],
 [17.2,18.5,1,"好多啊！"],
 [18.6,19.7,0,"嗯！"],
 [20.6,22.3,0,"一、二、起！"],
]
const EXPLORE_VOICE="ep01_05"
const EXPLORE_CUES=[
 [1.0,2.2,1,"命中！"],
 [3.1,5.0,1,"小千也来打打看吗？"],
 [5.2,7.2,0,"不，我就算了。"],
 [7.8,9.7,1,"毕竟你枪法烂透了嘛。"],
 [9.9,11.4,0,"要你多嘴！"],
 [11.6,13.9,1,"小千不要带武器吗？"],
 [14.0,15.8,0,"要那种东西干嘛，不需要。"],
 [20.8,23.0,1,"明明这里到处都是啊。"],
 [23.1,25.0,0,"大多数都是垃圾吧。"],
 [25.3,29.0,0,"不过嘛……再多探索一下也好。"],
]
const WAR_CUES=[
 [2.0,2.7,1,"嗯？"],
 [3.6,8.5,0,"比如说有三个人，可食物只有两人份的时候……"],
 [8.6,11.8,0,"就只能拿起武器来争夺了啊。"],
 [12.0,14.8,0,"想必古今都是一样的。"],
 [16.1,17.8,1,"哦——"],
]

const BEATS=[
 # 01. Underground dark pipe tunnel
 {
  "id":"ep1_tunnel",
  "pos":Vector3(722.,152.,1120.),
  "radius":14.,
  "voice":"ep01_01",
  "cues":[
   [1.0,3.8,1,"黑……黑……好黑……"],
   [4.4,5.6,1,"好——黑——啊——"],
   [8.0,11.3,0,"吵死了。"],
   [12.1,13.3,1,"抱歉嘛。"],
   [14.0,15.1,0,"算了。"],
   [16.4,17.5,1,"哦——"],
  ],
 },
 # 02. Emerging from the tunnel mouth onto the open-air exit truss bridge
 {
  "id":"ep1_exit_tunnel",
  "pos":Vector3(500.,154.,1165.),
  "radius":18.,
  "voice":"ep01_02",
  "cues":[
   [5.6,7.6,1,"哇啊——"],
   [16.3,18.0,1,"好厉害！"],
   [18.2,20.5,1,"好亮啊，小千！"],
   [20.6,21.5,0,"嗯。"],
   [28.1,30.1,0,"原来是夜晚啊。"],
   [30.2,31.8,1,"嗯——"],
  ],
 },
 # 03. Bridge end: first full view of the starry sky over the Layer 1 snowfield
 {
  "id":"ep1_starry_sky",
  "pos":Vector3(400.,152.,1105.),
  "radius":13.,
  "voice":"ep01_03",
  "cues":[
   [0.7,4.6,1,"我都不知道，原来夜晚这么明亮啊。"],
   [5.6,8.5,0,"因为一直都在漆黑的地下洞里啊。"],
   [8.6,10.6,0,"眼睛变得对光线更敏感了。"],
   [11.0,14.9,1,"那等太阳升起来后会变成什么样啊？"],
   [16.0,17.2,0,"会被晒死。"],
   [17.3,20.4,1,"呜哇啊啊啊——！"],
   [20.4,21.4,0,"吵死了！"],
   [21.5,22.3,1,"哦。"],
   [28.0,30.5,1,"哈啊——"],
  ],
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
 },
 # 05 fallback: if player skips the tin-can range and drives straight west, pick up the weapon-exploration talk cleanly
 {
  "id":"ep1_explore_talk",
  "pos":Vector3(350.,152.3,1106.),
  "radius":16.,
  "wait_quiet":true,
  "voice":EXPLORE_VOICE,
  "start_sec":11.5,
  "cues":EXPLORE_CUES,
 },
 # 06. Snowfield military ruins & tank/artillery graveyard
 {
  "id":"ep1_weapons_field",
  "pos":Vector3(320.,153.1,1119.),
  "radius":18.,
  "wait_quiet":true,
  "voice":"ep01_06",
  "cues":[
   [0.7,2.2,1,"机关枪。"],
   [3.8,5.2,1,"炮弹。"],
   [6.2,7.5,1,"坦克！"],
   [7.6,8.4,0,"嗯？"],
   [18.6,21.7,1,"呐，你说坦克好不好吃啊？"],
   [21.8,23.4,0,"你咬一口试试看嘛。"],
   [25.3,26.8,1,"啊————"],
   [26.8,28.8,0,"你真要咬啊！"],
   [28.8,31.2,1,"啊——唔！"],
  ],
 },
 # 07. Approaching the real giant bomber airplane wreck on the snowfield
 {
  "id":"ep1_airplane",
  "pos":Vector3(272.,152.3,1122.),
  "radius":19.,
  "voice":"ep01_07",
  "cues":[
   [0.6,1.5,1,"啊……"],
   [4.0,5.1,1,"好厉害！"],
   [5.2,6.5,1,"是飞机啊！"],
   [6.8,8.5,1,"哇啊——"],
   [12.0,13.6,1,"它飞过吗？"],
   [13.7,15.1,0,"从前飞过吧。"],
   [15.6,17.0,1,"我也好想飞飞看啊。"],
   [17.0,17.8,0,"不可能吧。"],
   [17.9,19.4,1,"小千肯定也想飞吧？"],
   [19.5,21.1,0,"不，一点也不。"],
  ],
  "scenic":{
   "title":"飞  机",
   "sub":"EPISODE 01  ·  THE BOMBER",
   "dur":6.8,
   "target_pos":AIRPLANE_LOOK_POS,
   "cam_back":5.4,
   "cam_side":2.1,
   "cam_height":1.55,
   "drift_up":1.1,
  },
 },
 # 08. War & food conversation right outside the bomber airplane (waits for 07 to finish cleanly)
 {
  "id":"ep1_food_war",
  "pos":AIRPLANE_SUPPLY_POS,
  "radius":26.,
  "requires":"ep1_airplane",
  "wait_quiet":true,
  "voice":"ep01_08",
  "cues":WAR_CUES,
 },
 # 08 road fallback: if player loots the rations right away and drives west, play 08 cleanly down the snow road
 {
  "id":"ep1_food_war_road",
  "skip_if":"ep1_food_war",
  "also_mark":"ep1_food_war",
  "pos":Vector3(210.,152.,1084.),
  "radius":22.,
  "requires":"ep1_airplane",
  "wait_quiet":true,
  "voice":"ep01_08",
  "cues":WAR_CUES,
 },
]

var h
var dir_ref
var root
var range_built=false
var supply_built=false
var ration_node=null
var ration_pos=Vector3.ZERO
var ration_taken=false
var ration_hide_t=-1.
var rations_count=0
var cans=[]
var cans_hit=0
var can_prompt_pos=Vector3.ZERO
var hit_bark_idx=0
var miss_bark_idx=0
var explore_triggered=false

func setup(host,story_dir,root_node):
 h=host
 dir_ref=story_dir
 root=root_node

func get_beats()->Array:
 return BEATS

func apply_sky(instant:bool=false):
 if not h or not h.city:return
 # Chapter 1 (Layer 1, y < 270m): starry night sky stays active throughout the chapter.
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

func _ground_y(p:Vector3)->float:
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x,p.y+4.5,p.z),Vector3(p.x,p.y-6.,p.z),1,[h.player.get_rid()]))
 return hit.position.y if hit else p.y

func _build_range():
 if range_built:return
 range_built=true
 var cy=_ground_y(RANGE_CAMP_POS)
 var base_p=Vector3(RANGE_CAMP_POS.x,cy,RANGE_CAMP_POS.z)

 # Warm camp lantern & crate marking the Episode 1 tin-can shooting spot (NO rations here!).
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
 glow.light_energy=3.0
 glow.omni_range=14.
 root.add_child(glow)

 # Shooting range table (~8.8m away): two crates + soft spotlight + 5 shootable physical tin cans.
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

func _build_airplane_supply():
 if supply_built:return
 supply_built=true
 var sy=_ground_y(AIRPLANE_SUPPLY_POS)
 var base_p=Vector3(AIRPLANE_SUPPLY_POS.x,sy,AIRPLANE_SUPPLY_POS.z)

 # Military supply cache right outside the real giant bomber airplane wreck!
 var crate_a=load("res://props/Case.glb").instantiate()
 crate_a.position=base_p+Vector3(-.95,0.,.35)
 crate_a.rotation.y=.48
 crate_a.scale=Vector3(1.15,1.1,1.15)
 root.add_child(crate_a)

 var crate_b=load("res://props/Case.glb").instantiate()
 crate_b.position=base_p+Vector3(-1.85,0.,-.25)
 crate_b.rotation.y=-.25
 root.add_child(crate_b)

 var lantern=load("res://props/Lantern.glb").instantiate()
 lantern.position=base_p+Vector3(-.95,.58,.35)
 root.add_child(lantern)
 var beacon=OmniLight3D.new()
 beacon.position=base_p+Vector3(-.95,1.25,.35)
 beacon.light_color=Color("ffc87a")
 beacon.light_energy=3.6
 beacon.omni_range=18.
 root.add_child(beacon)

 # Pickable Military Rations ("军用口粮") resting beside the supply crates outside the airplane.
 var rp=base_p+Vector3(.15,0.,.25)
 rp.y=_ground_y(rp)
 ration_pos=rp
 ration_node=load("res://props/Rations.glb").instantiate()
 ration_node.position=rp+Vector3(0.,.02,0.)
 ration_node.rotation.y=-.35
 ration_node.scale=Vector3.ONE*1.25
 root.add_child(ration_node)

func can_pickup_ration()->bool:
 if not supply_built or ration_taken or not is_instance_valid(ration_node):return false
 if h.driving or dir_ref.yuuri_armed or not h.stroll or not h.stroll.active or h.stroll.chito.pickup_t>=0.:return false
 return h.player.position.distance_to(ration_pos)<2.7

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
 if h.bag:h.bag.ensure_min_item("ammo",15)
 dir_ref.play_pick()

func pickup_ration()->bool:
 if not can_pickup_ration():return false
 ration_taken=true
 ration_hide_t=.40
 # Ensure airplane discovery is considered seen if player approached directly from off-road.
 dir_ref.triggered["ep1_airplane"]=true
 var to_item=(ration_pos-h.stroll.chito.root.position).slide(Vector3.UP)
 var yaw=atan2(to_item.x,to_item.z) if to_item.length()>.05 else h.stroll.chito.root.rotation.y
 h.stroll.chito.trigger_pickup(yaw)
 h.stroll.yuuri.trigger_cheer(3.6)
 dir_ref.rifle.clear_aim()
 dir_ref.play_pick()
 rations_count+=2
 if h.bag:h.bag.add_item("ration",2)
 if h.journey:
  h.journey.bag[0]=mini(h.journey.BAG,h.journey.bag[0]+2)
 dir_ref.play_clip(RATION_VOICE,RATION_CUES)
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
   dir_ref.triggered["ep1_explore_talk"]=true
   dir_ref.play_clip(EXPLORE_VOICE,EXPLORE_CUES,0.)
  else:
   var key="ep01_hit_1" if hit_bark_idx%2==0 else "ep01_hit_2"
   hit_bark_idx+=1
   dir_ref.queue_bark(key,.22)
 elif h.player.position.distance_to(RANGE_POS)<28.:
  var key="ep01_miss_1" if miss_bark_idx%2==0 else "ep01_miss_2"
  miss_bark_idx+=1
  dir_ref.queue_bark(key,.26)

func on_rifle_returned():
 if cans_hit>=1 and not explore_triggered:
  explore_triggered=true
  dir_ref.triggered["ep1_explore_talk"]=true
  # Start cleanly at 2.9s ("小千也来打打看吗？"), skipping the opening "命中！" bark!
  dir_ref.play_clip(EXPLORE_VOICE,EXPLORE_CUES,2.9)

func update(dt:float):
 if not h.flying and h.state=="play":
  # Build within 42m so city.sync() (+-46m collision window) has guaranteed ground colliders loaded!
  if not range_built and h.player.position.distance_to(RANGE_CAMP_POS)<42.:
   _build_range()
  if not supply_built and h.player.position.distance_to(AIRPLANE_SUPPLY_POS)<42.:
   _build_airplane_supply()
 if ration_hide_t>=0.:
  ration_hide_t-=dt
  if ration_hide_t<=0. and is_instance_valid(ration_node):
   ration_node.visible=false
   ration_hide_t=-1.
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
