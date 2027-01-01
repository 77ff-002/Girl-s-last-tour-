extends RefCounted
func run(h):
 h.set_physics_process(false)
 h.set_process(false)
 h.ui.visible=false
 h.story.chapter.snap_to_daytime()
 h.city.air.set_light(0)
 h.city.air.set_weather(1)
 var out=OS.get_executable_path().get_base_dir()+"/../Preview/"
 var shots=[
  [248,204,1143,248,150,1142],
  [398,155,1157,398,151,1170],
  [395,155,1054,394,151,1042],
  [275,154,1074,274,151,1057],
  [260,155,1123,241,151,1140],
  [335,156,1116,277,152,1121],
  [306,157,1118,319,151,1086]]
 for i in shots.size():
  var a=shots[i]
  var pt=Vector3(a[3],a[4],a[5])
  h.city.sync(pt)
  for j in 8:h.city.air.update(.5,pt,0,false,0.)
  for j in 3:await h.get_tree().physics_frame
  if i==1:h.story.chapter._build_fuel_cache()
  if i==2:h.story.chapter._build_ammo_cache()
  if i==3:h.story.chapter._build_range()
  if i==4:h.story.chapter._build_airplane_supply()
  h.cam.global_position=Vector3(a[0],a[1],a[2])
  h.cam.look_at(pt)
  h.cam.fov=56
  for j in 4:await h.get_tree().process_frame
  await RenderingServer.frame_post_draw
  var tag="old" if "--bare" in OS.get_cmdline_user_args() else "new"
  h.get_viewport().get_texture().get_image().save_png(out+"field_"+tag+str(i)+".png")
 h.leave()

