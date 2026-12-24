extends RefCounted
var h
var c
var q
var r
var snow
var fail=0
var plaza=Vector3(350,682,-1136)
func check(name,ok):
 print("CHECK24 ",name," ",ok)
 if not ok:fail+=1
func cam(eye,look,lens=33.):
 h.cam.position=h.bike.to_global(eye)
 h.cam.look_at(h.bike.to_global(look))
 h.cam.fov=lens
func lens(which):
 match which:
  "y":cam(Vector3(-.54,1.52,-3.68),Vector3(0,1.24,-.97),34.)
  "close":cam(Vector3(-.16,1.64,-3.03),Vector3(0,1.435,-1.),35.)
  "c":cam(Vector3(1.45,1.79,2.21),Vector3(0,1.22,.49),32.)
  "dialog":cam(Vector3(3.68,1.69,-.48),Vector3(0,1.16,-.3),31.)
  "side":cam(Vector3(3.46,1.7,-1.85),Vector3(0,1.10,-.21),35.)
  "front":cam(Vector3(2.34,1.88,1.2),Vector3(0,1.22,-.32),33.)
  "tracks":cam(Vector3(-3.43,3.07,3.42),Vector3(.0,.08,-7.81),40.)
  "up":cam(Vector3(1.61,5.5,4.8),Vector3(0,0,-10.),39.)
func shot(tag,which):
 if h.silent_test:return
 lens(which)
 await q.save("a24_"+tag)
func tick(n):
 q.frames(n)
 h.riders.animate(h.elapsed,h.driving,h.speed,h.rudder,h)
func wait_action(id,delay,limit=2400):
 for j in limit:
  q.frames(1)
  if r.action==id and r.timer>=delay:
   tick(0)
   print("ACT24 ",id," ",r.timer," ",h.speed)
   return true
 print("MISS24 ",id," last ",r.action," ",h.speed," ",h.player.position)
 return false
func run(t):
 q=t
 h=q.h
 c=h.city
 snow=c.air.snow
 r=h.riders.ride
 c.air.preset=3
 c.air.manual=0
 await q.park(plaza,Vector3.FORWARD)
 if "--film24" in q.args:
  await film()
  return
 tick(151)
 var reach=1.23*pow(2.85,7)*8.5
 print("FIELD24 camera ",h.cam.far," outer ",reach," slots ",snow.cloud[0].multimesh.instance_count)
 check("far field",reach>h.cam.far and snow.cloud[0].multimesh.instance_count==64000)
 await shot("storm","default")
 check("snow",wait_action("catch",2.24))
 await shot("catch","y")
 await shot("palm","close")
 await shot("both","side")
 print("PALM24 ",r.catch," ",r.chat," ",r.cheer," ",r.tell," ",r.listen)
 check("flake",h.riders.flake.visible and h.riders.flake.global_position.distance_to(h.riders.arms[3 if r.side>0 else 2][2].global_position)<.08)
 check("mitten",r.catch>.85 and r.cheer>.79)
 check("stretch",wait_action("stretch",1.42,3300))
 await shot("stretch","y")
 check("doze",wait_action("nap",2.05,4000))
 await shot("nap","y")
 check("eyes",r.calm>.95)
 q.tap(KEY_B)
 tick(68)
 check("talk",r.tell>.71 and r.calm<.1)
 await shot("talk","dialog")
 await shot("chat","y")
 tick(188)
 check("reply",r.listen>.6)
 await shot("reply","dialog")
 await shot("nod","c")
 c.air.preset=1
 tick(595)
 check("visor",wait_action("rub",1.26,3900))
 await shot("hat","c")
 c.air.preset=3
 await q.park(plaza+Vector3.BACK*19.,Vector3.FORWARD)
 tick(408)
 q.key(KEY_W,true)
 q.key(KEY_SHIFT,true)
 var start=h.bike.position
 var peak=0.
 var feet=0.
 var seen=false
 var pt=null
 var saved=0.
 for j in 451:
  tick(1)
  for k in 2:
   var grip=h.riders.fork.to_global(Vector3(.365 if k else -.365,.086,-.141))
   peak=maxf(peak,h.riders.arms[k][2].global_position.distance_to(grip))
  feet=maxf(feet,absf(h.riders.knees[0].rotation.x-h.riders.knees[1].rotation.x))
  if j==80:
   pt=h.bike.position-h.bike.basis.z*.95+h.bike.basis.x*.525
   saved=pressure(pt)
  if not seen and r.hold>.86:
   seen=true
   await shot("wind","y")
   await shot("driving","side")
  if j==199:await shot("move","default")
 q.key(KEY_W,false)
 q.key(KEY_SHIFT,false)
 var dist=start.distance_to(h.bike.position)
 print("RIDE24 grip ",peak," boots ",feet," metres ",dist," pages ",snow.marks.pages.size()," old ",saved," now ",pressure(pt))
 check("gloves",peak<.002)
 check("legs",feet>.11)
 check("wind",seen)
 check("old tracks",saved>.35 and pressure(pt)>=saved-.01 and dist>53.)
 await shot("tracks","tracks")
 await shot("long","up")
 q.key(KEY_CTRL,true)
 tick(21)
 check("brace",r.guard>.65)
 await shot("brake","y")
 q.key(KEY_CTRL,false)
 tick(295)
 await q.park(plaza+Vector3.BACK*19.,Vector3.FORWARD)
 tick(96)
 check("return",pressure(pt)>=saved-.01)
 q.tap(KEY_E)
 tick(98)
 check("off",not h.driving and r.seat_age==0. and r.action=="")
 q.tap(KEY_E)
 tick(175)
 check("on",h.driving and r.seat_age>.4)
 q.tap(KEY_G)
 tick(24)
 check("flight",h.flying and r.seat_age==0.)
 print("RIDE24 ERRORS ",fail)
func pressure(p):
 if p==null:return -1.
 var k=Vector2i(floori(p.x/16.),floori(p.z/16.))
 if not snow.marks.records.has(k):return 0.
 var img=snow.marks.records[k][0].image
 return img.get_pixel(floori(p.x*16.)&255,floori(p.z*16.)&255).r
func film():
 if h.silent_test:return
 var dest=q.path+"../Study/motion24/"
 DirAccess.make_dir_recursive_absolute(dest)
 var serial=0
 for scene in ["catch","chat","stretch","nap","hat","drive"]:
  var length=116
  if scene=="catch":wait_action("catch",.055)
  if scene=="chat":
   q.tap(KEY_B)
   length=158
  if scene=="stretch":
   wait_action("stretch",.05,4200)
   length=103
  if scene=="nap":
   wait_action("nap",.47,4200)
   length=110
  if scene=="hat":
   c.air.preset=1
   tick(583)
   wait_action("rub",.04,4800)
   length=91
  if scene=="drive":
   c.air.preset=3
   await q.park(plaza+Vector3.BACK*19.,Vector3.FORWARD)
   tick(408)
   q.key(KEY_W,true)
   q.key(KEY_SHIFT,true)
   length=295
  print("CLIP24 ",serial," ",scene," ",r.action)
  for i in length:
   if scene=="drive":
    if i==209:
     q.key(KEY_W,false)
     q.key(KEY_SHIFT,false)
     q.key(KEY_CTRL,true)
    if i==254:q.key(KEY_CTRL,false)
   tick(2)
   var u=smoothstep(0.,float(length),float(i))
   if scene=="catch":cam(Vector3(-.48+.74*u,1.51,-3.38),Vector3(.0,1.27,-1.),36.)
   elif scene=="chat":
    if i<96:cam(Vector3(3.64,1.63,-1.4+u*2.),Vector3(0,1.16,-.29),32.)
    else:cam(Vector3(2.06,1.73,2.48),Vector3(.0,1.19,.23),29.)
   elif scene=="stretch":cam(Vector3(-1.25+1.51*u,1.5,-3.59),Vector3(0,1.21,-.97),36.)
   elif scene=="nap":cam(Vector3(.23-.74*u,1.53,-3.05),Vector3(0,1.36,-.97),32.)
   elif scene=="hat":lens("c")
   elif i<62:pass
   elif i<161:lens("y")
   elif i<210:lens("side")
   elif i<247:lens("y")
   else:lens("tracks")
   await RenderingServer.frame_post_draw
   h.get_viewport().get_texture().get_image().save_jpg(dest+"%04d.jpg"%serial,.96)
   serial+=1
   await h.get_tree().physics_frame
 print("FILM24 ",serial)
