extends RefCounted
var q
var c
var h
var w
var fail=0
var prefix="a21_"
var plaza=Vector3(350,682,-1136)
func check(label,ok):
 print("CHECK21 ",label," ",ok)
 if not ok:fail+=1
func shot(tag,from,to,lens=39.):
 if h.silent_test:return
 h.cam.position=from
 h.cam.look_at(to)
 h.cam.fov=lens
 await q.save(prefix+tag)
func park(p,dir=Vector3.FORWARD):
 await q.park(p,dir)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(52 if h.journey else 64)
 w=h.stroll
 check("on foot",not h.driving and w.active)
func portrait():
 var a=w.chito
 var b=w.yuuri
 for actor in [a,b]:
  var o=actor.root.position
  var d=actor.root.basis
  var x=1. if not actor.yu else -1.
  var k="y" if actor.yu else "c"
  print("RIG21 ",k," hip ",actor.body.position," head ",actor.root.to_local(actor.head.global_position)," knee ",actor.legs[0][1].position," foot ",actor.legs[0][2].position)
  await shot(k,o+d.x*3.26*x+Vector3.UP*.92,o+Vector3.UP*.89,36.)
 var mid=a.root.position.lerp(b.root.position,.5)
 await shot("front",mid+Vector3(1.,1.16,-3.86),mid+Vector3.UP*.88,38.)
 await shot("back",mid+Vector3(-2.75,1.48,3.57),mid+Vector3.UP*.95,35.)
func run(test):
 q=test
 h=q.h
 c=h.city
 if "--old21" in q.args:prefix="b21_"
 c.air.preset=1
 c.air.manual=0
 if "--film21" in q.args:
  await film()
  return
 if h.journey:
  await supplies()
  print("SUPPLIES21 ERRORS ",fail)
  return
 await park(plaza)
 q.key(KEY_W,true)
 q.frames(146)
 q.key(KEY_W,false)
 q.frames(82)
 await portrait()
 if prefix=="b21_":return
 for actor in [w.chito,w.yuuri]:
  check("relaxed legs",absf(actor.legs[0][1].position.z)<.067)
  check("balanced head",absf(actor.root.to_local(actor.head.global_position).z-actor.body.position.z)<.045)
 await outings()
 print("WALK21 ERRORS ",fail)
func log_state(tag):
 print("STATE21 ",tag," ",w.brain.mode," ",w.brain.status," ",w.brain.waiting," ",w.follower," ",w.chito.root.position," ",w.brain.goal)
func toggle():
 q.key(KEY_SHIFT,true)
 q.tap(KEY_B)
 q.key(KEY_SHIFT,false)
func outings():
 var brain=w.brain
 var bike=h.bike.position
 check("parked vehicle blocks path",not brain.safe_leg(w,bike+Vector3.RIGHT*2.,bike-Vector3.RIGHT*2.))
 q.key(KEY_W,true)
 q.frames(242)
 q.key(KEY_W,false)
 q.frames(142)
 log_state("ahead")
 h.ui.visible=true
 q.frames(2)
 if not h.silent_test:await q.save("a21_status")
 h.ui.visible=false
 check("leads and waits",brain.mode=="lead" and brain.waiting>0. and w.follower.z<w.chito.root.position.z-2.)
 var toward=(w.chito.root.position-w.follower).normalized()
 check("looks back",w.yuuri.root.basis.z.dot(toward)>.92)
 await shot("wait",w.follower+Vector3(2.,1.18,3.2),w.follower+Vector3.UP*.96,35.)
 q.tap(KEY_B)
 q.frames(158)
 check("recall",not brain.busy() and w.follower.distance_to(w.chito.root.position)<2.)
 toggle()
 q.key(KEY_W,true)
 q.frames(410)
 q.key(KEY_W,false)
 q.frames(55)
 check("stay close",brain.close and not brain.busy() and w.follower.distance_to(w.chito.root.position)<2.)
 toggle()
 await park(plaza)
 q.key(KEY_W,true)
 q.frames(251)
 q.key(KEY_W,false)
 check("no repeated lead",not brain.busy())
 await park(plaza+Vector3.BACK*31.)
 q.key(KEY_W,true)
 q.frames(251)
 log_state("turn")
 check("out front",brain.mode=="lead")
 q.key(KEY_W,false)
 q.key(KEY_S,true)
 q.key(KEY_SHIFT,true)
 q.frames(85)
 q.key(KEY_SHIFT,false)
 q.key(KEY_S,false)
 q.frames(128)
 check("reverse sprint",not brain.busy() and w.follower.distance_to(w.chito.root.position)<2.)
 await park(c.places[13].to_global(Vector3(16,0,3)),Vector3.RIGHT)
 var origin=w.follower
 q.frames(475)
 log_state("summit")
 check("found journal",brain.key=="灯旁的手记" and brain.waiting>0. and w.follower.distance_to(origin)>2.)
 await shot("lamp",w.follower+Vector3(3.4,1.48,3.5),w.follower.lerp(brain.focus,.36)+Vector3.UP*.7,35.)
 q.frames(500)
 check("returns",not brain.busy() and w.follower.distance_to(w.chito.root.position)<2.)
 check("remembered",brain.observed.has("灯旁的手记"))
 await park(plaza)
 q.frames(816)
 log_state("pause")
 check("independent idle",brain.mode in ["sky","visit"])
 toggle()
 q.frames(182)
 check("cancel outing",brain.close and not brain.busy() and w.follower.distance_to(w.chito.root.position)<2.)
func supplies():
 var j=h.journey
 await park(Vector3(738,152,1120),Vector3.LEFT)
 q.key(KEY_W,true)
 q.frames(32)
 check("moving search",j.interest!=null and w.velocity.length()>1.8)
 q.key(KEY_W,false)
 q.tap(KEY_B)
 q.frames(120)
 check("recall search",j.interest==null and not j.visited.has("box14"))
 toggle()
 q.frames(480)
 check("close blocks search",not j.interest and not j.visited.has("box14"))
 toggle()
 j.fuel=950.
 var initial=j.bag.duplicate()
 q.frames(155)
 check("retry after recall",j.interest!=null and j.interest.key=="box14")
 q.frames(290)
 log_state("loot")
 check("arrived at box",j.wait>0. and j.visited.has("box14"))
 q.frames(302)
 check("carrying",j.carrying!=null)
 if not h.silent_test:await q.save("a21_parcel")
 q.frames(340)
 check("low fuel prioritised",j.bag==[initial[0],initial[1],initial[2]+1] and j.taken.get("rest_box14")==[1,1,0])
 q.frames(570)
 check("no duplicate",not j.interest and j.bag[2]==initial[2]+1)
 var food={"key":"test","kind":"box","loot":[1,0,0]}
 var water={"key":"testwater","kind":"box","loot":[0,1,0]}
 j.meal=16.
 j.water=80.
 check("food priority",j.urgency(food)>j.urgency(water))
 j.meal=80.
 j.water=10.
 check("water priority",j.urgency(food)<j.urgency(water))

func film():
 if h.silent_test:return
 var dest=q.path+"../Study/motion21/"
 DirAccess.make_dir_recursive_absolute(dest)
 await park(plaza)
 q.key(KEY_W,true)
 q.frames(142)
 q.key(KEY_W,false)
 q.frames(66)
 for i in 570:
  if i==90:q.key(KEY_W,true)
  if i==211:q.key(KEY_W,false)
  if i==304:q.tap(KEY_B)
  if i==366:
   await park(c.places[13].to_global(Vector3(16,0,3)),Vector3.RIGHT)
   q.frames(144)
  q.frames(2)
  var a=w.chito.root.position
  var b=w.follower
  var mid=a.lerp(b,.5)
  var eye=Vector3.ZERO
  var lens=36.
  if i<90:
   var u=smoothstep(0.,90.,i)
   eye=mid+Vector3(.52-1.69*u,1.07,-4.05+.17*u)
  elif i<182:
   eye=mid+Vector3(-1.91,1.19,-4.11)
   lens=39.
  elif i<260 or (i>=304 and i<366):
   eye=mid+Vector3(6.56,1.43,1.52)
   lens=33.
  elif i<304:
   mid=b
   eye=b+Vector3(1.94,1.2,3.48)
   lens=34.
  elif i<487:
   mid=b
   eye=b+Vector3(3.12,1.44,-3.52)
   lens=37.
  else:
   mid=b.lerp(w.brain.focus,.34)-Vector3.UP*.13
   eye=b+Vector3(3.51,1.42,3.47)
   lens=35.
  h.cam.position=eye
  h.cam.look_at(mid+Vector3.UP*.89)
  h.cam.fov=lens
  await RenderingServer.frame_post_draw
  h.get_viewport().get_texture().get_image().save_jpg(dest+"%04d.jpg"%i,.96)
  await h.get_tree().physics_frame
 print("FILM21 570")
