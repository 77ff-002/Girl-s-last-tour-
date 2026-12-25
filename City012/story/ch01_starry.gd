extends RefCounted
# Chapter 01 ("星空 / Starry Sky") story data & Layer 1 snowfield camp setpiece:
# starry sky chapter rule, Episode 1 scenic trigger, ration pickup, and 5 shootable tin cans.
# Future chapters (ch02_*.gd, ch03_*.gd) follow this exact plugin contract.

const CAMP_POS=Vector3(382.,152.,1108.)
const RANGE_POS=Vector3(382.,152.,1099.2)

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

var h
var dir_ref
var root
var camp_built=false
var ration_node=null
var ration_pos=Vector3.ZERO
var ration_taken=false
var ration_hide_t=-1.
var rations_count=0
var cans=[]
var cans_hit=0
var can_prompt_pos=Vector3.ZERO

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

func _build_camp():
 if camp_built:return
 camp_built=true
 var cy=_ground_y(CAMP_POS)
 var base_p=Vector3(CAMP_POS.x,cy,CAMP_POS.z)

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

 # Pickable 3D Ration ("干粮") resting on the snow beside the lantern crate.
 var rp=base_p+Vector3(-.35,0.,.75)
 rp.y=_ground_y(rp)
 ration_pos=rp
 ration_node=load("res://props/Rations.glb").instantiate()
 ration_node.position=rp+Vector3(0.,.02,0.)
 ration_node.rotation.y=-.4
 ration_node.scale=Vector3.ONE*1.15
 root.add_child(ration_node)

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

func can_pickup_ration()->bool:
 if not camp_built or ration_taken or not is_instance_valid(ration_node):return false
 if h.driving or dir_ref.yuuri_armed or not h.stroll or not h.stroll.active or h.stroll.chito.pickup_t>=0.:return false
 return h.player.position.distance_to(ration_pos)<2.5

func can_reset_cans()->bool:
 if not camp_built or cans_hit<=0 or h.driving or not h.stroll or not h.stroll.active:return false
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
 var to_item=(ration_pos-h.stroll.chito.root.position).slide(Vector3.UP)
 var yaw=atan2(to_item.x,to_item.z) if to_item.length()>.05 else h.stroll.chito.root.rotation.y
 h.stroll.chito.trigger_pickup(yaw)
 h.stroll.yuuri.trigger_cheer(2.4)
 dir_ref.rifle.clear_aim()
 dir_ref.play_pick()
 rations_count+=1
 if h.bag:h.bag.add_item("ration",1)
 if h.journey:
  h.journey.bag[0]=mini(h.journey.BAG,h.journey.bag[0]+1)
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

func update(dt:float):
 if not camp_built and not h.flying and h.state=="play" and h.player.position.distance_to(CAMP_POS)<130.:
  _build_camp()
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
