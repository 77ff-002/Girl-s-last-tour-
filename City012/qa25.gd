extends RefCounted
var h
var w
var q
var a
var b
var fail=0
var pre="a25_"
var plaza=Vector3(350,682,-1136)
func check(tag,ok):
 print("CHECK25 ",tag," ",ok)
 if not ok:fail+=1
func park(p=plaza,d=Vector3.FORWARD):
 await q.park(p,d)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(91)
 w=h.stroll
 a=w.chito
 b=w.yuuri
 check("walk",w.active and not h.driving)
func cam(pos,aim,lens=37.):
 h.cam.position=pos
 h.cam.look_at(aim)
 h.cam.fov=lens
func shot(tag,actor=null):
 if h.silent_test:return
 if actor:
  var p=actor.root.position
  var sign_x=signf((p-(a.root.position if actor==b else b.root.position)).x)
  cam(p+Vector3(3.22*sign_x,.97,0),p+Vector3.UP*.87,36.)
 await q.save(pre+tag)
func run(test):
 q=test
 h=q.h
 h.city.air.preset=1
 h.city.air.manual=0
 await park()
 if "--old25" in q.args:pre="b25_"
 if "--film25" in q.args:
  await film()
  return
 w.brain.close=true
 q.key(KEY_W,true)
 for fast in [false,true]:
  q.key(KEY_SHIFT,fast)
  q.frames(61)
  var peak=[0.,0.]
  var height=[10.,10.]
  var lean=[0.,0.]
  var drift=0.
  var poses=[null,null]
  var s="run" if fast else "walk"
  for n in 59:
   q.frames(1)
   for actor in [a,b]:
    var k=1 if actor.yu else 0
    var v=actor.root.to_local(actor.head.global_position)-actor.body.position
    peak[k]=maxf(peak[k],v.z)
    height[k]=minf(height[k],actor.body.position.y)
    lean[k]=maxf(lean[k],rad_to_deg(actor.body.rotation.x))
   for i in 2:
    var u=fposmod(a.phase+i*.5,1.)
    var pos=a.legs[i][2].to_global(Vector3(0,-.11,.143))
    if u>.092 and u<(.273 if fast else .505):
     if poses[i]!=null:drift=maxf(drift,pos.distance_to(poses[i]))
     poses[i]=pos
    else:poses[i]=null
   if n in [1,7,13,19]:
    await shot(s+str(n),a)
    if n==7:await shot(s+"y",b)
  print("GAIT25 ",s," neck ",peak," lean ",lean," low ",height," drift ",drift)
  if pre=="a25_":
   check(s+" upright",peak.max()<(.052 if fast else .026))
   check(s+" planted",drift<.01)
 q.key(KEY_SHIFT,false)
 q.key(KEY_W,false)
 if pre=="b25_":return
 w.brain.close=false
 await social()
 print("WALK25 ERRORS ",fail)

func test_box(at,size):
 var block=StaticBody3D.new()
 var col=CollisionShape3D.new()
 col.shape=BoxShape3D.new()
 col.shape.size=size
 block.add_child(col)
 h.world.add_child(block)
 block.position=at
 return block
func social():
 await park()
 var brain=w.brain
 q.key(KEY_W,true)
 var looked=0.
 var answered=0.
 var side_by_side=0
 var count=0
 for i in 487:
  q.frames(1)
  var d=b.root.position-a.root.position
  if i<172 and absf(d.z)<.29 and absf(d.x)>.71:side_by_side+=1
  if i<172 and brain.exchange>.85:looked=maxf(looked,absf(b.glance))
  if i<172 and brain.exchange>0. and brain.exchange<.85:answered=maxf(answered,absf(a.glance))
  if brain.status=="走在前面":count+=1
  if i==141:
   var mid=a.root.position.lerp(w.follower,.5)
   cam(mid+Vector3(-1.19,1.13,-3.93),mid+Vector3.UP*.895)
   await shot("pair")
  if i==383:
   var mid=a.root.position.lerp(w.follower,.5)
   cam(mid+Vector3(4.49,1.4,-4.53),mid+Vector3.UP*.88)
   await shot("ahead")
 print("SIDE25 ",side_by_side," gaze ",looked," answer ",answered," guiding ",count)
 check("level",side_by_side>30)
 check("exchange",looked>.32 and answered>.3)
 check("keep leading",count>36)
 check("no flat warning",brain.last_edge==null)
 q.key(KEY_W,false)
 await park()
 q.key(KEY_W,true)
 q.frames(131)
 q.key(KEY_W,false)
 q.frames(32)
 h.player.rotation.y=1.32
 q.frames(95)
 print("WATCH25 ",brain.status," ",brain.gaze)
 check("interest",brain.watching and brain.gaze!=null)
 for actor in [a,b]:
  var axis=actor.head.global_basis.z
  check("shared gaze",brain.gaze!=null and axis.dot((brain.gaze-actor.head.global_position).normalized())>.86)
 var mid=a.root.position.lerp(w.follower,.5)
 a.root.visible=true
 b.root.visible=true
 cam(mid+Vector3(-1.11,1.42,-3.67),mid+Vector3.UP*.9)
 await shot("watch")
 await park()
 # Route around a small obstacle between Yuuri and an observation point.
 var origin=w.follower
 var dest=origin+Vector3.FORWARD*4.+Vector3.LEFT*2.7
 var obstacle=test_box(origin.lerp(dest,.52)+Vector3.UP,.86*Vector3(1,2,1))
 await h.get_tree().physics_frame
 check("blocked",not brain.safe_leg(w,origin,dest))
 check("detour",brain.route(w,a.root.position,dest) and brain.via!=null)
 obstacle.queue_free()
 await h.get_tree().physics_frame
 var cover=test_box(a.root.position+Vector3(-3.2,3.36,0),Vector3(3.2,.24,4.2))
 h.city.air.preset=3
 await h.get_tree().physics_frame
 q.frames(352)
 print("COVER25 ",brain.mode," ",brain.goal," ",w.follower," ",brain.waiting," ",brain.wave)
 check("shelter",brain.mode=="cover" and brain.waiting>0. and brain.roof(w,w.follower))
 var beckon=brain.wave
 for i in 83:
  q.frames(1)
  beckon=beckon or brain.wave
 check("invitation",beckon)
 q.tap(KEY_B)
 q.frames(113)
 check("recall",not brain.busy() and w.follower.distance_to(a.root.position)<2.)
 cover.queue_free()
 await h.get_tree().physics_frame
 h.city.air.preset=1
 var deck=test_box(plaza+Vector3.UP*4.8,Vector3(14,.4,13))
 await h.get_tree().physics_frame
 await park(plaza+Vector3.UP*5.)
 q.key(KEY_W,true)
 q.frames(124)
 q.key(KEY_W,false)
 print("EDGE25 ",brain.warning," ",brain.last_edge," ",a.root.position)
 check("warn",brain.warning>0. and brain.pointing and h.player.is_on_floor())
 q.frames(21)
 mid=a.root.position.lerp(w.follower,.5)
 cam(mid+Vector3(-3.98,1.78,-3.36),mid+Vector3.UP*.64,40.)
 await shot("edge")
 deck.queue_free()
 await h.get_tree().physics_frame

func film():
 if h.silent_test:return
 var dest=q.path+"../Study/motion25/"
 DirAccess.make_dir_recursive_absolute(dest)
 var serial=0
 for scene in ["steps","together","watch","lamp"]:
  var length=244
  if scene=="steps":
   w.brain.close=true
   q.key(KEY_W,true)
   q.frames(55)
  if scene=="together":
   w.brain.close=false
   await park()
   q.key(KEY_W,true)
   length=291
  if scene=="watch":
   await park()
   q.key(KEY_W,true)
   q.frames(137)
   q.key(KEY_W,false)
   q.frames(24)
   length=125
  if scene=="lamp":
   await park(h.city.places[13].to_global(Vector3(16,0,3)),Vector3.RIGHT)
   q.frames(137)
   length=192
  print("SHOT25 ",scene," ",serial)
  for i in length:
   if scene=="steps":
    if i==91:q.key(KEY_SHIFT,true)
    if i==194:
     q.key(KEY_SHIFT,false)
     q.key(KEY_W,false)
   if scene=="together" and i==213:q.key(KEY_W,false)
   if scene=="watch":h.player.rotation.y=1.32*smoothstep(0.,24.,float(i))
   q.frames(2)
   a.root.visible=true
   b.root.visible=true
   var mid=a.root.position.lerp(w.follower,.5)
   if scene=="steps":
    if i<78:cam(mid+Vector3(3.67,1.03,-.42),mid+Vector3.UP*.86,34.)
    elif i<138:cam(mid+Vector3(1.21,1.12,-4.24),mid+Vector3.UP*.86,36.)
    elif i<197:cam(mid+Vector3(4.11,1.01,-.76),mid+Vector3.UP*.88,33.)
    else:cam(mid+Vector3(-1.43,1.26,-4.12),mid+Vector3.UP*.92,38.)
   elif scene=="together":
    if i<98:cam(mid+Vector3(-.91,1.13,-3.77),mid+Vector3.UP*.885,36.)
    elif i<164:cam(mid+Vector3(.11,1.68,4.9),mid+Vector3.UP*.95,42.)
    elif i<231:cam(mid+Vector3(4.55,1.43,-3.13),mid+Vector3.UP*.93,33.)
    else:cam(mid+Vector3(-3.39,1.35,4.05),mid+Vector3.UP*.94,36.)
   elif scene=="watch":
    cam(mid+Vector3(-1.13,1.31,-3.35),mid+Vector3.UP*.96,36.)
   else:
    if i<94:cam(w.follower+Vector3(2.16,1.26,-3.8),w.follower+Vector3.UP*.996,37.)
    else:cam(w.follower+Vector3(3.5,1.42,3.47),w.follower.lerp(w.brain.focus,.44)+Vector3.UP*.63,36.)
   await RenderingServer.frame_post_draw
   h.get_viewport().get_texture().get_image().save_jpg(dest+"%04d.jpg"%serial,.96)
   serial+=1
   await h.get_tree().physics_frame
 print("FILM25 ",serial)
