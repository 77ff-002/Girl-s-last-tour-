extends RefCounted
var h
var q
var c
var w
var a
var b
var fail=0
var start=Vector3(350,682,-1136)
func check(tag,ok):
 print("CHECK22 ",tag," ",ok)
 if not ok:fail+=1
func park():
 await q.park(start,Vector3.FORWARD)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(70)
 w=h.stroll
 a=w.chito
 b=w.yuuri
 check("on foot",w.active and not h.driving)
func run_keys(down):
 q.key(KEY_W,down)
 q.key(KEY_SHIFT,down)
func camera(eye,aim,lens):
 h.cam.position=eye
 h.cam.look_at(aim)
 h.cam.fov=lens
func shot(tag,side=0.):
 if h.silent_test:return
 var mid=a.root.position.lerp(b.root.position,.46)
 camera(mid+Vector3(-1.45,1.14,-3.98),mid+Vector3.UP*.86,39.)
 if tag=="hat":camera(mid+Vector3(-1.67,1.39,-3.08),mid+Vector3.UP*1.245,30.)
 if side!=0.:
  var pos=a.root.position if side>0. else b.root.position
  camera(pos+Vector3(2.51*side,1.02,-2.06),pos+Vector3.UP*.865,37.)
 if tag=="back":camera(mid+Vector3(.24,1.56,3.67),mid+Vector3.UP*.85,38.)
 await q.save("a22_"+tag)
func run(test):
 h=test.h
 q=test
 c=h.city
 c.air.preset=1
 c.air.manual=0
 await park()
 if "--film22" in q.args:
  await film()
  return
 run_keys(true)
 q.frames(102)
 await shot("run")
 var s=h.player.position
 run_keys(false)
 var footfalls=[]
 var peak=0.
 var second=0.
 var first=0.
 var low=10.
 var wiggle=0.
 var contact_gap=0.
 for i in 168:
  q.frames(1)
  var m=a.motion
  if m.contact>=0:footfalls.append(m.contact)
  if i<50:
   low=minf(low,a.body.position.y)
   first=maxf(first,m.dip)
   second=maxf(second,b.motion.brace)
   if m.stop>.9:
    var gap=minf(a.legs[0][2].position.y,a.legs[1][2].position.y)-.11
    contact_gap=maxf(gap,contact_gap)
  peak=maxf(peak,m.hat)
  wiggle=maxf(wiggle,b.motion.laugh)
  if i%6==0 and i<85:print("FRAME22 ",i," ",snappedf(m.time,.01)," ",snappedf(m.stop,.01)," ",snappedf(b.last_speed,.01)," ",snappedf(b.motion.time,.01)," ",snappedf(m.hat,.01)," ",snappedf(b.motion.laugh,.01))
  if i==16:
   await shot("brake")
   await shot("side",1.)
  if i==24:await shot("back")
  if i==29:
   await shot("balance")
   await shot("yu",-1.)
  if i==82:
   await shot("hat")
   await shot("cap",1.)
   await shot("laugh",-1.)
  if i==94:await shot("look")
  if i==155:await shot("rest")
 print("CONTACT22 ",footfalls," root travel ",h.player.position.distance_to(s)," support gap ",contact_gap," lowest ",low)
 check("plant recover",footfalls.size()==3 and footfalls[0]!=footfalls[1] and footfalls[0]==footfalls[2])
 check("brake",first>.9 and low<.726 and a.motion.start_count==1)
 check("follower",second>.8 and b.motion.start_count==1)
 check("hat",peak>.92)
 check("laugh",wiggle>.9)
 check("halt unchanged",h.player.position.distance_to(s)<.56)
 check("ground contact",contact_gap<.05)
 check("rest",a.stand>.98 and b.stand>.98 and a.motion.stop==0. and b.motion.laugh<.01)
 q.frames(149)
 await shot("stretch")
 check("stretch",b.motion.stretch>.85)
 q.frames(191)
 await shot("cuff")
 check("cuff",a.motion.cuff>.9)
 q.key(KEY_W,true)
 q.frames(79)
 q.key(KEY_W,false)
 q.frames(65)
 check("walk stop",a.motion.start_count==1)
 run_keys(true)
 q.frames(78)
 q.key(KEY_SHIFT,false)
 q.frames(38)
 check("shift release",a.motion.start_count==1)
 q.key(KEY_SHIFT,true)
 q.frames(55)
 run_keys(false)
 q.frames(18)
 check("second stop",a.motion.stop>.9)
 q.key(KEY_S,true)
 q.frames(8)
 check("interrupt",a.motion.stop<.08 and w.velocity.z>1.8)
 q.key(KEY_S,false)
 q.frames(35)
 q.tap(KEY_R)
 q.frames(10)
 check("reset",h.driving and not w.active)
 await together()
 if "--sweep22" in q.args:await phases()
 print("MOTION22 ERRORS ",fail)
func together():
 await park()
 q.key(KEY_W,true)
 q.frames(242)
 q.key(KEY_W,false)
 var answer=0.
 var nod=0.
 for i in 245:
  q.frames(1)
  nod=maxf(nod,a.motion.nod)
  if a.motion.reply>answer:
   answer=a.motion.reply
   if answer>.98 and not h.silent_test:
    var mid=a.root.position.lerp(b.root.position,.5)
    camera(mid+Vector3(3.28,1.78,4.11),mid+Vector3.UP*.935,44.)
    await q.save("a22_reply")
 check("acknowledge",answer>.93 and nod>.8)
 q.tap(KEY_B)
 q.frames(105)
 check("resume",a.motion.reply==0. and not w.brain.busy())
func phases():
 var worst=0.
 var span=0.
 var sides={}
 for duration in [48,53,58,63,67,72,77,82]:
  await park()
  run_keys(true)
  q.frames(duration)
  run_keys(false)
  for n in 91:
   q.frames(1)
   for actor in [a,b]:
    var m=actor.motion
    if m.stop>.9:
     var left=actor.legs[0][2].position.y-.11
     var right=actor.legs[1][2].position.y-.11
     worst=maxf(worst,minf(left,right))
     for parts in actor.legs:span=maxf(span,parts[0].position.distance_to(parts[2].position))
  sides[a.motion.foot]=true
  check("phase "+str(duration),a.motion.start_count==1 and b.motion.start_count==1)
 print("SWEEP22 support ",worst," reach ",span)
 check("both feet",sides.size()==2)
 check("steady",worst<.045)
func film():
 if h.silent_test:return
 var dest=q.path+"../Study/motion22/"
 DirAccess.make_dir_recursive_absolute(dest)
 for i in 752:
  if i==0 or i==360:run_keys(true)
  if i==51 or i==422:run_keys(false)
  if i==345 or i==516:await park()
  if i==517:q.key(KEY_W,true)
  if i==638:q.key(KEY_W,false)
  q.frames(2)
  var pos=a.root.position.lerp(b.root.position,.48)
  if i<79:
   camera(pos+Vector3(-1.65,1.21,-4.08),pos+Vector3.UP*.88,39.)
  elif i<126:
   camera(pos+Vector3(-1.76,1.38,-3.04),pos+Vector3.UP*1.235,31.)
  elif i<230:
   var u=smoothstep(126.,230.,i)
   camera(pos+Vector3(-1.21+.83*u,1.09,-3.86),pos+Vector3.UP*.935,38.)
  elif i<345:
   var u=smoothstep(230.,345.,i)
   camera(a.root.position+Vector3(-1.83+u,1.26,-2.37),a.root.position+Vector3.UP*1.18,32.)
  elif i>=394 and i<451:
   camera(pos+Vector3(-3.51,1.12,-2.81),pos+Vector3.UP*.86,37.)
  elif i>=653:
   camera(pos+Vector3(3.54,1.72,4.47),pos+Vector3.UP*.92,43.)
  elif i>=516:pass
  elif i>=451:
   camera(pos+Vector3(-.61,1.21,-3.85),pos+Vector3.UP*.88,37.)
  await RenderingServer.frame_post_draw
  h.get_viewport().get_texture().get_image().save_jpg(dest+"%04d.jpg"%i,.96)
  await h.get_tree().physics_frame
 print("FILM22 752")
