extends RefCounted
var errors=0
func test(label,ok):
 print("CHECK54 ",label," ",ok)
 if not ok:errors+=1
func run(h):
 h.set_physics_process(false)
 h.city_start(true)
 var q=preload("res://qa12.gd").new()
 q.h=h
 q.c=h.city
 var c=h.city
 var a=c.air
 var path=OS.get_executable_path().get_base_dir()+"/../Study/Tone56/"
 var scene=c.lower_city.parent
 test("scenery",scene.visible and scene.get_child_count()>0 and scene.find_children("*","CollisionObject3D",true,false).is_empty())
 await h.get_tree().physics_frame
 h.ui.visible=false
 a.set_weather(1)
 if not h.silent_test:
  DirAccess.make_dir_recursive_absolute(path)
  for shot in [
    ["bank",Vector3(-180,335,1445),Vector3(-1110,64,1445),0],
    ["edge",Vector3(84,425,1452),Vector3(-889,91,1452),0],
    ["eastward",Vector3(-721,298,1487),Vector3(172,38,1450),0],
    ["edge_dusk",Vector3(84,425,1452),Vector3(-889,91,1452),1],
    ["edge_night",Vector3(84,425,1452),Vector3(-889,91,1452),2],
    ["edge_snow",Vector3(84,425,1452),Vector3(-889,91,1452),0,3],
    ["skyline",Vector3(237,159,1393),Vector3(408,178,1920),0],
    ["distant",Vector3(-2330,265,907),Vector3(-3100,245,1395),0],
    ["west",Vector3(-3830,720,840),Vector3(-4930,320,1420),0],
    ["link",Vector3(-3400,822,2400),Vector3(-3490,129,864),0],
    ["westdeck",Vector3(-4450,719,1702),Vector3(-5050,546,1360),0],
    ["weststreet",Vector3(-2898,247,1411),Vector3(-3391,176,916),0],
    ["westend",Vector3(-5690,1100,-656),Vector3(-6650,415,-1030),0],
    ["south",Vector3(1470,164,1421),Vector3(1059,-547,2120),0],
    ["slant",Vector3(1302,244,1655),Vector3(663,-191,1591),0],
    ["drop",Vector3(785,214,1480),Vector3(509,-569,1810),0],
    ["basin",Vector3(-145,253,1700),Vector3(-421,87,1432),0],
    ["sunset",Vector3(705,543,-1180),Vector3(1900,593,-1206),4],
    ["bridge",Vector3(30,161,1119),Vector3(-310,193,1630),2]]:
   h.cam.global_position=shot[1]
   h.cam.look_at(shot[2])
   h.cam.fov=57 if shot[0].begins_with("edge") or shot[0]=="bank" else 66
   a.set_light(shot[3])
   a.set_weather(shot[4] if shot.size()>4 else 1)
   a.update(15.,shot[1],1,false,0.)
   for i in 3:await h.get_tree().process_frame
   await RenderingServer.frame_post_draw
   var prefix="before_" if "--reference56" in OS.get_cmdline_user_args() else ""
   h.get_viewport().get_texture().get_image().save_jpg(path+prefix+shot[0]+".jpg",.97)
 # Sample surfaces on both sides of the old X cutoff, the connector and western plateau.
 for point in [Vector3(-2925,150,925),Vector3(-3100,150,1090),Vector3(-3600,149.6,940),Vector3(-4450,540,1250),Vector3(-5080,680,1150),Vector3(-6140,147.165,-540),Vector3(-6210,150,-560),Vector3(-7250,150,-1460)]:
  c.sync(point,true)
  await h.get_tree().physics_frame
  var floor_ray=PhysicsRayQueryParameters3D.create(point+Vector3.UP*.75,point-Vector3.UP*.75,1,[h.player.get_rid()])
  var contact=h.get_world_3d().direct_space_state.intersect_ray(floor_ray)
  test("original surface "+str(point),not contact.is_empty() and absf(contact.position.y-point.y)<.1)
 test("panoramas",a.pano_tex.size()>=3)
 var gap=Vector3(900,159,1820)
 c.sync(gap,true)
 await h.get_tree().physics_frame
 var ray=PhysicsRayQueryParameters3D.create(gap,gap-Vector3.UP*5500.,1,[h.player.get_rid()])
 test("sea removed",h.get_world_3d().direct_space_state.intersect_ray(ray).is_empty())
 h.player.position=gap
 test("no invisible landing",h.landing_point()==null)
 h.gear.sync_pose(gap-Vector3.UP*.79,0.)
 h.air_time=.01
 h.dropping=true
 var bottom=gap.y
 var start=h.checkpoint
 for j in 1800:
  q.frames(1)
  bottom=minf(bottom,h.player.position.y)
  if h.player.position.distance_to(start)<2.:break
 print("FALL54 lowest ",bottom," returned to ",h.player.position)
 test("reset after falling",bottom< -740. and h.player.position.distance_to(start)<2.)
 h.unload_world()
 test("lower pass released",h.style.screen.get_shader_parameter("depth54")==0.)
 print("LOWER54 ERRORS ",errors)
 h.leave()
