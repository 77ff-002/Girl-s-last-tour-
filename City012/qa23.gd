extends RefCounted
var q
var h
var c
var w
var failures=0
var plaza=Vector3(350,682,-1136)
var prefix="a23_"
func test(label,ok):
 print("CHECK23 ",label," ",ok)
 if not ok:failures+=1
func cam(offset,target,lens):
 h.cam.position=h.bike.to_global(offset)
 h.cam.look_at(h.bike.to_global(target))
 h.cam.fov=lens
func snap(tag):
 if h.silent_test:return
 if tag=="hop":cam(Vector3(3.52,2.14,-3.65),Vector3(.53,1.24,-.89),36.)
 elif tag in ["grip","saddle"]:cam(Vector3(3.22,2.03,2.1),Vector3(.38,1.29,.41),37.)
 elif tag in ["hop","tail"]:cam(Vector3(3.02,2.04,-3.75),Vector3(.41,1.31,-.89),37.)
 else:cam(Vector3(4.81,1.75,-1.39),Vector3(.41,1.17,-.18),38.)
 await q.save(prefix+tag)
func reset():
 await q.park(plaza,Vector3.FORWARD)
 q.frames(36)
func run(t):
 q=t
 h=t.h
 c=h.city
 c.air.preset=1
 c.air.manual=0
 await reset()
 if "--film23" in q.args:
  await film()
  return
 if "--old23" in q.args:
  prefix="b23_"
  await snap("seat")
  q.tap(KEY_E)
  q.frames(17)
  await snap("exit")
  q.frames(9)
  await snap("hop")
  q.frames(57)
  await snap("down")
  q.tap(KEY_E)
  q.frames(1)
  await snap("return")
  print("BASE23 ",h.driving)
  return

 await snap("seat")
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 w=h.stroll
 var last=h.cam.position
 var gap=0.
 var reach=0.
 var missing=0
 for n in 95:
  q.frames(1)
  for i in 2:
   var a=w.chito if not i else w.yuuri
   if a.root.is_visible_in_tree()==h.riders.crew[i][0].is_visible_in_tree():missing+=1
   for parts in a.legs:
    var d=parts[0].position.distance_to(parts[2].position)
    if d>reach:
     reach=d
     if reach>.78:print("LEG23 exit ",n," ",i," ",d)
  if n==10:await snap("grip")
  if n==26:await snap("exit")
  if n==33:await snap("rise")
  if n==47:await snap("hop")
  if n==53:await snap("land")
 await snap("down")
 test("dismount",w.active and not h.driving and not w.mounting.exiting(w))
 test("bags",w.chito.bag.scale.x>.99 and w.yuuri.bag.scale.x>.99)
 q.frames(1)
 last=h.cam.position
 q.tap(KEY_E)
 var n=0
 var anchor=h.bike.position
 while n<260 and not h.driving:
  n+=1
  q.frames(1)
  if n==1:test("delayed",w.mounting.boarding and not h.driving)
  if h.driving:break
  if w.mounting.boarding:
   for i in 2:
    var a=w.chito if not i else w.yuuri
    if a.root.is_visible_in_tree()==h.riders.crew[i][0].is_visible_in_tree():missing+=1
    for parts in a.legs:
     var d=parts[0].position.distance_to(parts[2].position)
     if d>reach:
      reach=d
      if reach>.78:print("LEG23 board ",n," ",i," ",d)
   if h.silent_test:gap=maxf(gap,h.cam.position.distance_to(last))
   last=h.cam.position
  if n==18:await snap("step")
  if n==32:await snap("push")
  if n==39:await snap("return")
  if n==57:await snap("tail")
  if n==68:await snap("saddle")
 print("BOARD23 ",n," frames, duplicates ",missing," leg span ",reach," cam ",gap," note ",h.message)
 test("mounted",h.driving and not w.active and n>60 and n<190)
 test("one model",missing==0)
 test("stationary",anchor.distance_to(h.bike.position)<.04)
 test("settle",h.elapsed-h.riders.sat_at[0]<.69 and h.elapsed-h.riders.sat_at[1]<.69)
 test("seats",h.riders.crew[0][0].is_visible_in_tree() and h.riders.crew[1][0].is_visible_in_tree())
 q.frames(6)
 await snap("done")
 test("leg extension",reach<.87)
 test("camera",gap<.15)
 await edge_cases()
 print("MOUNT23 ERRORS ",failures)

func board():
 q.tap(KEY_E)
 for i in 420:
  q.frames(1)
  if h.driving:return true
 print("MISSED23 ",h.message," ",w.mounting.requested," ",w.mounting.boarding," ",h.bike.to_local(h.player.position)," ",h.bike.to_local(w.follower))
 return false
func edge_cases():
 await reset()
 var block=StaticBody3D.new()
 h.world.add_child(block)
 block.global_transform=h.bike.global_transform
 for s in [1.,-1.]:
  var col=CollisionShape3D.new()
  col.shape=BoxShape3D.new()
  col.shape.size=Vector3(.36,3.,6.)
  col.position=Vector3(s*1.43,1.5,0.)
  block.add_child(col)
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  q.tap(KEY_E)
  q.frames(88)
  if s>0.:
   test("wall other side",w.active and w.mounting.sides[0]<0.)
   test("wall return",board())
   q.frames(25)
  else:test("both blocked",h.driving and not w.active)
 block.queue_free()
 await h.get_tree().physics_frame
 await reset()
 q.tap(KEY_E)
 q.frames(35)
 q.tap(KEY_E)
 q.frames(18)
 test("queued",w.mounting.requested and not h.driving)
 q.frames(175)
 test("queued done",h.driving and not w.active)
 q.frames(20)
 q.tap(KEY_E)
 q.frames(85)
 q.key(KEY_W,true)
 q.frames(76)
 q.key(KEY_W,false)
 q.frames(20)
 test("walk round",board())
 q.frames(25)
 q.tap(KEY_E)
 q.frames(92)
 q.tap(KEY_K)
 q.frames(8)
 test("first person",w.inside and not w.chito.root.visible)
 test("first person board",board())
 q.frames(20)
 q.tap(KEY_E)
 q.frames(86)
 var origin=h.bike.position
 q.tap(KEY_E)
 q.key(KEY_W,true)
 q.frames(44)
 test("wait for passengers",h.bike.position.distance_to(origin)<.02 and w.mounting.boarding)
 q.frames(127)
 test("drive away",h.driving and h.bike.position.distance_to(origin)>.5)
 q.key(KEY_W,false)
 await reset()
 q.frames(26)
 q.tap(KEY_E)
 q.frames(95)
 q.tap(KEY_E)
 q.frames(31)
 q.tap(KEY_R)
 q.frames(22)
 test("reset mid climb",h.driving and not w.active and not w.mounting.boarding and not w.parent.visible and w.parked.collision_layer==0)
 q.tap(KEY_E)
 q.frames(86)
 q.tap(KEY_E)
 q.frames(37)
 q.tap(KEY_G)
 q.frames(8)
 test("flight mid climb",h.flying and h.driving and not w.active and not w.parent.visible)
 q.tap(KEY_R)
 q.frames(40)
 await reset()
 q.tap(KEY_E)
 q.frames(876)
 print("AWAY23 ",w.brain.mode," ",w.follower.distance_to(w.chito.root.position))
 test("away",w.brain.busy())
 test("recall and board",board())
 var best=0.
 var point
 var d
 for r in c.runs:
  for i in range(3,r.size()-4):
   var line=r[i+3]-r[i-2]
   if line.length()<14. or line.length()>90.:continue
   var grade=absf(line.normalized().y)
   if grade<.35 and grade>best:
    best=grade
    point=r[i-2] if line.y>0. else r[i+3]
    d=line if line.y>0. else -line
 await q.park(point,d)
 q.tap(KEY_E)
 q.frames(110)
 test("slope exit",w.active and h.player.is_on_floor())
 test("slope return",board())
func film():
 if h.silent_test:return
 var dest=q.path+"../Study/motion23/"
 DirAccess.make_dir_recursive_absolute(dest)
 for i in 436:
  if i in [19,239]:q.tap(KEY_E)
  if i in [110,331]:q.key(KEY_W,true)
  if i in [132,351]:q.key(KEY_W,false)
  if i in [146,362]:q.tap(KEY_E)
  if i==221:await reset()
  q.frames(2)
  if i<91:
   var u=smoothstep(.0,91.,i)
   cam(Vector3(4.67,1.61,-2.43+u*2.2),Vector3(.42,1.17,-.18),37.)
  elif i<155:
   cam(Vector3(4.06,1.62,2.64),Vector3(.42,1.04,-.12),38.)
  elif i<221:
   cam(Vector3(4.81,1.73,-1.62),Vector3(.41,1.19,-.19),36.)
  elif i<290:
   cam(Vector3(3.95,1.84,-3.79),Vector3(.44,1.27,-.83),37.)
  if i%20==0:print("FRAME23 ",i," ",h.driving," ",h.cam.position)
  await RenderingServer.frame_post_draw
  h.get_viewport().get_texture().get_image().save_jpg(dest+"%04d.jpg"%i,.96)
  await h.get_tree().physics_frame
 print("FILM23 436 ",h.driving)

