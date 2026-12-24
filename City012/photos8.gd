extends "res://roadcheck.gd"
func run():
 h=load("res://Main.tscn").instantiate()
 root.add_child(h)
 h.silent_test=true
 h.set_style(false)
 await shot("title",true)
 h.city_start(true)
 h.set_physics_process(false)
 c=h.city
 for j in 3:await physics_frame
 for j in 30:h._physics_process(.0167)
 await shot("start",true)
 if c.fade:c.fade.kill()
 c.atlas()
 await shot("map",true)
 h.field()
 for a in [["city",Vector3(3375,1340,3114),Vector3(-470,420,0),0],["dusk",Vector3(1515,553.6,-265.1),Vector3(1610,556,-265),1],["water",Vector3(-489,133,754),Vector3(-404,139,868),0],["tower",Vector3(-1005,206,972),Vector3(-1136,272,843),0],["high",Vector3(376,754,-846),Vector3(315,686,-1190),0],["cross",Vector3(-724,205,1000),Vector3(-873,159,958),0]]:
  h.cam.position=a[1]
  h.cam.look_at(a[2])
  c.set_time(a[3])
  h.env.fog_density=.000075 if a[0]=="city" else .00092
  h.cam.fov=46 if a[0]=="city" else 66
  h.cam.near=.55
  h.style.screen.set_shader_parameter("clip",Vector2(.55,11500))
  await shot(a[0])
 h.cam.near=.075
 h.style.screen.set_shader_parameter("clip",Vector2(.075,11500))
 for a in [["bridge",Vector3(30,152,1120),PI/2],["ramp",Vector3(-1270,252,530),0.],["dam",Vector3(-528,152,1073),PI],["ravine",Vector3(-806,152,966),PI/2],["climb",Vector3(1330,612,-609),0.],["skyline",Vector3(568,682,-960),PI/2],["top",Vector3(-412,1082,-1440),-PI/2],["relay",Vector3(-1136,152,890),0.]]:
  h.checkpoint=a[1]
  h.last_yaw=a[2]
  c.sync(a[1])
  await physics_frame
  await physics_frame
  h.reset()
  for j in 40:h._physics_process(.01667)
  if c.fade:c.fade.kill()
  c.set_time(0)
  print(a[0]," ",h.player.is_on_floor())
  await shot(a[0])
  if a[0]=="bridge":await shot("roadUI",true)
 c.handle(KEY_F)
 for j in 1300:h._physics_process(.01667)
 await shot("lift",true)
 print("LIFT ",c.lifting)
 for a in h.audio.values():a.stop()
 await create_timer(.35).timeout
 h.free()
 await process_frame
 quit()
