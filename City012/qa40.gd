extends RefCounted
var failures=0
func check(label,ok):
 print("CHECK40 ",label," ",ok)
 if not ok:failures+=1

func lifetime(h):
 var refs=[]
 for i in 10:
  h.city_start(true,true,9)
  for k in 3:await h.get_tree().physics_frame
  for obj in [h.city,h.story,h.city.incline,h.story.ch02,h.story.guide,h.story.rifle,h.story.chapter,h.city.trip]:
   refs.append(weakref(obj))
  for k in 30:h._physics_process(1./60.)
  h.unload_world()
  h.home()
  for k in 12:await h.get_tree().process_frame
  var left=refs.filter(func(r):return r.get_ref()!=null).size()
  print("RETAINED40 ",i+1," ",left," / ",refs.size()," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
  check("release "+str(i+1),left==0)

func controls(h):
 h.city_start(true,true,9)
 var q=preload("res://qa12.gd").new()
 q.h=h
 q.c=h.city
 var c=h.city
 var m=c.incline
 var st=h.story
 check("story enabled",not st.disabled)
 await q.park(m.TOP+m.DROP,Vector3.RIGHT)
 check("drive",h.camera_director.owner_mode=="drive" and m.dock_at(h)==1)
 var guided=c.guided
 q.tap(KEY_I)
 check("map guide",c.guided!=guided and not st.guide.route_active)
 q.tap(KEY_I)
 q.tap(KEY_F)
 q.frames(155)
 q.tap(KEY_F)
 var p=h.player.position
 for k in [KEY_N,KEY_E,KEY_G,KEY_R,KEY_I,KEY_Z,KEY_TAB]:
  q.tap(k)
  check("locked "+str(k),h.state=="play" and m.brake and m.carry and h.driving and not h.flying and not st.guide.route_active and c.guided==guided)
 q.frames(12)
 check("hold carrier",p.distance_to(h.player.position)<.001 and h.camera_director.owner_mode=="carrier")
 q.tap(KEY_F)
 q.frames(810)
 check("sunset",m.dock_at(h)==0 and c.air.interlayer() and h.camera_director.owner_mode=="drive")
 q.tap(KEY_Z)
 check("story guide",st.guide.route_active and c.guided==guided)
 await q.park(c.lower,Vector3.FORWARD)
 q.tap(KEY_F)
 q.frames(40)
 q.tap(KEY_F)
 q.tap(KEY_N)
 check("tower hold",c.lifting and h.hold and h.state=="play" and h.camera_director.owner_mode=="tower")
 q.tap(KEY_F)
 q.frames(1720)
 check("tower release",not c.lifting and h.player.position.distance_to(c.upper_port)<1.5 and h.camera_director.owner_mode=="drive")
 st.start_scenic({"dur":4.5})
 q.frames(12)
 q.tap(KEY_N)
 check("scenic lock",h.state=="play" and h.camera_director.owner_mode=="scenic")
 q.tap(KEY_SPACE)
 q.frames(130)
 check("scenic release",not st.is_scenic() and h.camera_director.owner_mode=="drive")
 q.tap(KEY_N)
 check("bag restored",h.state=="bag")
 q.tap(KEY_ESCAPE)
 q.tap(KEY_G)
 q.frames(3)
 check("flight",h.flying and h.camera_director.owner_mode=="flight")
 q.tap(KEY_R)
 q.frames(30)
 check("reset",not h.flying and h.camera_director.owner_mode=="drive")

func supplies(h):
 h.city_start(true,false,0,true)
 var q=preload("res://qa12.gd").new()
 q.h=h
 q.c=h.city
 var t=preload("res://qa19.gd").new()
 t.h=h
 t.q=q
 t.c=h.city
 var it=t.find_item("box1")
 var tap=t.find_item("water1")
 var hall=h.world.find_child("HeatExchangeHall",true,false)
 check("hall collision",is_instance_valid(hall) and hall.get_child(0).collision_layer==1)
 await t.visit(it)
 t.walk(it.pos+it.front*3.3+it.front.cross(Vector3.UP)*.84)
 t.walk(it.pos+it.front*1.38)
 check("box access",h.journey.reachable(it))
 t.walk(tap.pos+tap.front*1.17)
 check("water access",h.journey.reachable(tap))
 q.tap(KEY_F)
 check("refill",h.journey.water==100.)
 # Save and re-enter with a new director and journey in the isolated QA profile.
 var goal=h.story.furthest
 var before=h.journey.snapshot()
 h.city.persist()
 var store=h.city.STORE
 h.city_start(false,false,0,true)
 check("reload",store=="user://qa/trek19.json" and h.city.STORE==store and h.story.furthest==goal and absf(h.journey.water-before.water)<.001)

func run(h):
 h.set_physics_process(false)
 if "--lifetime" in OS.get_cmdline_user_args():await lifetime(h)
 else:
  await controls(h)
  await supplies(h)
 print("AUDIT40 ERRORS ",failures)
 h.leave()
