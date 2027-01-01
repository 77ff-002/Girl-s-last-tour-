extends RefCounted
var failures=0
func check(label,ok):
 print("CHECK44 ",label," ",ok)
 if not ok:failures+=1

func record(h,label):
 if h.silent_test:return
 for i in 5:await h.get_tree().process_frame
 await RenderingServer.frame_post_draw
 var dir=OS.get_executable_path().get_base_dir()+"/../Study/Ep44/"
 DirAccess.make_dir_recursive_absolute(dir)
 h.get_viewport().get_texture().get_image().save_jpg(dir+label+".jpg",.96)

func run(h):
 var q=preload("res://qa12.gd").new()
 h.set_physics_process(false)
 h.city_start(true,true,2)
 q.h=h
 q.c=h.city
 var d=h.dev
 await q.park(h.checkpoint,Vector3.FORWARD.rotated(Vector3.UP,h.last_yaw))
 var p=h.player.position
 var bike=h.bike.transform
 var lens=h.cam.transform
 q.tap(KEY_F7)
 q.key(KEY_W,true)
 q.frames(100)
 q.key(KEY_W,false)
 check("survey",h.state=="survey44" and h.cam.position.distance_to(lens.origin)>10. and h.player.position==p and h.bike.transform==bike)
 q.tap(KEY_ESCAPE)
 check("return",h.state=="play" and h.cam.transform==lens)
 q.tap(KEY_F2)
 check("panel",h.state=="dev44")
 await record(h,"panel")
 if h.state!="dev44":h.leave();return
 d.coordinates[0].text="nan"
 d.submit(h)
 check("invalid",h.state=="dev44" and h.player.position==p)
 d.fill(Vector3(-820,183,1014))
 d.submit(h)
 check("xyz",h.flying and h.player.position.distance_to(Vector3(-820,183,1014))<.002)
 q.tap(KEY_F7)
 h.cam.position=Vector3(-820,170,1014)
 q.tap(KEY_G)
 check("warp",h.flying and h.player.position==Vector3(-820,170,1014))
 q.tap(KEY_F2)
 d.back(h)
 check("back",not h.flying and h.player.position.distance_to(p)<1.)
 q.tap(KEY_F2)
 d.flight(h)
 check("fly",h.flying)
 var st=h.story
 st.advance("bath_end")
 st.ch02.bath_done=true
 h.bag.add_item("fish",1)
 for i in h.TRIPS.size():
  q.tap(KEY_F2)
  var goal=h.city.trip_spawn(h.TRIPS[i])[0]
  d.travel(h,i)
  check("point "+str(i),h.bike.position.distance_to(goal)<.05 and h.story.ch02.bath_done and not h.flying)
 q.tap(KEY_F2)
 d.travel(h,2)
 await h.get_tree().physics_frame
 q.frames(10)
 q.tap(KEY_E)
 q.frames(135)
 check("on foot",not h.driving)
 p=h.player.position
 q.tap(KEY_F7)
 q.key(KEY_E,true)
 q.frames(40)
 q.key(KEY_E,false)
 q.tap(KEY_F7)
 check("walk survey",not h.driving and h.player.position==p)
 q.tap(KEY_F2)
 d.ask(h,false)
 await record(h,"confirm")
 q.tap(KEY_ESCAPE)
 check("cancel",h.state=="dev44" and h.story.ch02.bath_done)
 h.city.breach.switch_bridge(true)
 h.city.breach.joined=true
 var mark=h.checkpoint
 d.ask(h,false)
 d.restart(h,false)
 check("clear",h.state=="play" and h.city.trip.short_trip and not h.story.ch02.bath_done and h.story.furthest=="" and not h.city.breach.fallen and h.bike.position.distance_to(Vector3(738,152,1120))<.01 and h.checkpoint.distance_to(h.bike.position)<.1)
 check("bag reset",h.bag.count_of("fish")==0)
 q.tap(KEY_F2)
 d.ask(h,true)
 d.restart(h,true)
 check("restore",h.state=="play" and h.city.trip.short_trip and h.story.ch02.bath_done and h.city.breach.fallen and h.city.breach.joined and h.checkpoint.distance_to(mark)<.02)
 check("bag restore",h.bag.count_of("fish")==1)
 h.story.start_scenic({"dur":3.})
 q.tap(KEY_F2)
 q.tap(KEY_F7)
 check("scenic lock",h.state=="play" and h.story.is_scenic())
 h.city_start(true,false,0,true)
 h.journey.water=43.
 h.story.advance("bath_end")
 h.story.ch02.bath_done=true
 q.tap(KEY_F2)
 d.ask(h,false)
 d.restart(h,false)
 var disk=JSON.parse_string(FileAccess.get_file_as_string(h.city.STORE))
 check("trek reset",not h.city.trip.short_trip and disk.journey.water==43. and not disk.story.bath)
 q.tap(KEY_F2)
 d.ask(h,true)
 d.restart(h,true)
 disk=JSON.parse_string(FileAccess.get_file_as_string(h.city.STORE))
 check("trek restore",disk.journey.water==43. and disk.story.bath)
 print("DEV44 ERRORS ",failures)
 h.leave()
