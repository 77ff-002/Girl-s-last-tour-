extends RefCounted
var q
var h
var w
var errors=0
var peak=0.
var steady=0.
func check(label,ok):
 print("PAIR18 ",label," ",ok)
 if not ok:errors+=1

func snap(label):
 if not h.silent_test:await q.save("a18_"+label)
func lens(label,x,z,y=1.1):
 var p=w.chito.root.position.lerp(w.follower,.45)
 var basis=w.chito.root.basis
 h.cam.position=p+basis.x*x+basis.z*z+Vector3.UP*y
 h.cam.look_at(p+Vector3.UP*.86)
 h.cam.fov=40.
 await snap(label)

func run(test):
 q=test
 h=q.h
 var c=h.city
 if "--film18" in q.args:
  await film()
  return
 var r=c.runs[8]
 await q.park(r[64],r[65]-r[64])
 c.air.preset=1
 c.air.manual=0
 c.air.update(6.,h.player.position,c.at,false,0.)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(60)
 w=h.stroll
 check("dismount",not h.driving and w and w.active and w.parent.visible and not h.riders.crew[1][0].visible)
 if not w or not w.active:return
 await snap("start")
 await lens("idle",.74,4.04)
 q.frames(97)
 await lens("stretch",-.6,4.)
 q.frames(132)
 await lens("adjust",.87,4.11)
 q.key(KEY_W,true)
 for j in 228:
  q.frames(1)
  if j==86:
   await snap("walk")
   await lens("front",1.47,4.22)
   await lens("side",4.2,.8)
  if j==113:q.key(KEY_SHIFT,true)
  if j==165:
   await snap("run")
   await lens("dash",1.2,4.3,.83)
  if j==182:await lens("stride",3.97,1.83)
  var gap=w.follower.distance_to(w.chito.root.position)
  peak=maxf(peak,gap)
  if j>136:steady=maxf(steady,w.yuuri.sprint)
 check("run",w.chito.sprint>.85 and steady>.85 and peak<3.5)
 print("PEAK ",peak," RUN ",steady," ARM ",w.cam_arm)
 q.key(KEY_SHIFT,false)
 q.key(KEY_W,false)
 q.frames(112)
 check("idle",w.chito.blend<.04 and w.yuuri.blend<.04 and w.follower.distance_to(w.chito.root.position)<2.2)
 q.tap(KEY_K)
 q.frames(2)
 check("POV",not w.chito.root.visible)
 q.tap(KEY_K)
 q.tap(KEY_Q)
 q.frames(10)
 check("orbit",w.chito.root.visible)
 q.key(KEY_W,true)
 for i in 160:
  h.player.rotation.y+=PI/160.
  q.frames(1)
 q.key(KEY_W,false)
 q.frames(80)
 check("turn",w.follower.distance_to(w.chito.root.position)<2.5)
 q.tap(KEY_R)
 q.frames(20)
 check("reset",h.driving and h.player.collision_mask==1 and not w.parent.visible)
 q.tap(KEY_E)
 q.frames(45)
 q.tap(KEY_E)
 await seat()
 check("return",h.driving and not w.active and h.riders.crew[1][0].visible)
 if "--walkroutes" in q.args:await route_checks()
 print("WALK18 ERRORS ",errors)


func seat():
 for frame in 240:
  q.frames(1)
  if h.driving:return
 print("BOARD18 missed ",h.message," ",h.player.position," ",w.follower)
func route_checks():
 var c=h.city
 c.trip.short_trip=true
 for i in h.TRIPS.size():
  c.depart(true,h.TRIPS[i])
  await q.park(h.checkpoint,Vector3.FORWARD.rotated(Vector3.UP,h.last_yaw))
  q.tap(KEY_E)
  await h.get_tree().physics_frame
  q.frames(62)
  check("start "+str(i),w.active and not h.driving and h.player.is_on_floor())
  if not w.active:continue
  var stopped=h.player.position
  var heading=(h.bike.position-h.player.position).slide(Vector3.UP)
  h.player.rotation.y=atan2(-heading.x,-heading.z)
  q.key(KEY_W,true)
  q.frames(39)
  q.key(KEY_W,false)
  q.frames(18)
  var pos=h.bike.to_local(h.player.position)
  print("SPACING ",i," driver ",pos," follower ",w.follower.distance_to(w.chito.root.position)," cam ",w.cam_arm)
  check("bike "+str(i),absf(pos.x)>.92 and h.player.position.distance_to(stopped)<.94)
  q.tap(KEY_E)
  await seat()
  check("board "+str(i),h.driving and not w.active)
 # Find the longest sustained incline in the actual street routes.
 var best=0.
 var point
 var direction
 for r in c.runs:
  for i in range(3,r.size()-4):
   var line=r[i+3]-r[i-2]
   if line.length()<14. or line.length()>90.:continue
   var grade=absf(line.normalized().y)
   if grade<.35 and grade>best:
    best=grade
    point=r[i-2] if line.y>0. else r[i+3]
    direction=line if line.y>0. else -line
 await q.park(point,direction)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(54)
 var height=h.player.position.y
 var misses=0
 var foot_error=0.
 q.key(KEY_W,true)
 for i in 170:
  q.frames(1)
  if not w.active or not h.player.is_on_floor():misses+=1
  if i==112:await snap("grade")
  for a in [w.chito,w.yuuri]:
   var ground=w.floor_at(a.root.position,.33,.33)
   if not ground:misses+=1
   else:foot_error=maxf(foot_error,absf(a.root.position.y-ground.position.y))
 q.key(KEY_W,false)
 q.frames(18)
 print("HILL ",point," rise ",h.player.position.y-height," misses ",misses," ground error ",foot_error)
 check("slope",misses==0 and foot_error<.095 and h.player.position.y-height>.4)
 await q.park(Vector3(350,682,-1136),Vector3.FORWARD)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(60)
 var origin=w.chito.root.position
 # Removable test walls close to both shoulders. Walk through and inspect actual collision bounds.
 var wall=StaticBody3D.new()
 h.world.add_child(wall)
 wall.position=origin
 for sign_x in [-1.,1.]:
  var col=CollisionShape3D.new()
  col.shape=BoxShape3D.new()
  col.shape.size=Vector3(.3,3.,5.)
  col.position=Vector3(.74*sign_x,1.5,-6.)
  wall.add_child(col)
 await h.get_tree().physics_frame
 q.key(KEY_W,true)
 var minimum=20.
 var hits=0
 var samples=0
 var worst=0.
 var last=w.follower
 for i in 330:
  q.frames(1)
  var local=w.follower-origin
  if local.z< -3.22 and local.z> -8.81:
   samples+=1
   if absf(local.x)>.327:hits+=1
  worst=maxf(worst,w.follower.distance_to(last))
  last=w.follower
  if i==170:
   check("narrow camera",w.elevation>.88 and w.chito.root.visible and w.yuuri.root.visible)
   await snap("narrow")
   h.player.rotation.y=PI/2
   q.key(KEY_W,false)
   for j in 10:
    q.frames(1)
    worst=maxf(worst,w.follower.distance_to(last))
    last=w.follower
   minimum=w.cam_arm
   h.player.rotation.y=0.
   q.key(KEY_W,true)
 q.key(KEY_W,false)
 q.frames(42)
 print("PASSAGE ",samples," outside ",hits," max step ",worst," arm ",minimum)
 check("tight",samples>120 and hits==0 and worst<.11 and minimum<.56 and w.cam_arm>3.6)
 wall.queue_free()
 q.tap(KEY_G)
 q.frames(4)
 check("flight",not w.active and not w.parent.visible and h.driving and h.flying)


func film():
 var c=h.city
 var r=c.runs[8]
 var serial=0
 for scene in 2:
  if scene==0:await q.park(r[64],r[65]-r[64])
  else:await q.park(Vector3(350,682,-1136),Vector3.FORWARD)
  c.air.preset=1
  c.air.manual=0
  for i in 18:c.air.update(.76,h.player.position,c.at,false,0.)
  h.light.visible=false
  h.pitch=-.18
  for n in (282 if scene==0 else 204):
   if scene==0:
    if n==21:q.tap(KEY_E)
    if n==43:q.key(KEY_W,true)
    if n==133:q.key(KEY_SHIFT,true)
    if n==229:q.key(KEY_SHIFT,false)
    if n==253:q.key(KEY_W,false)
   elif n==0:q.tap(KEY_E)
   q.frames(2)
   w=h.stroll
   if w and w.active and n%30==0:print("FRAME ",n," GAP ",w.remain," speed ",w.chito.last_speed)
   if scene==0 and n>=78 and n<226:
    var a=w.chito.root.position.lerp(w.follower,.45)
    var basis=w.chito.root.basis
    var angle=lerpf(.05,.38,smoothstep(78.,145.,n)) if n<151 else lerpf(1.74,1.18,smoothstep(151.,225.,n))
    h.cam.position=a+(basis.x*sin(angle)+basis.z*cos(angle))*4.06+Vector3.UP*(1.14 if n<151 else .82)
    h.cam.look_at(a+Vector3.UP*.86)
    h.cam.fov=41.
   if scene==1 and n>=27:
    var a=w.chito.root.position.lerp(w.follower,.47)
    var basis=w.chito.root.basis
    var angle=lerpf(-.25,.45,smoothstep(0.,204.,n))
    h.cam.position=a+(basis.x*sin(angle)+basis.z*cos(angle))*3.91+Vector3.UP*1.24
    h.cam.look_at(a+Vector3.UP*.87)
    h.cam.fov=39.
   await RenderingServer.frame_post_draw
   var frame=h.get_viewport().get_texture().get_image()
   frame.save_jpg(q.path+"../Study/motion18/%04d.jpg"%serial,.96)
   serial+=1
   await h.get_tree().physics_frame
 print("MOTION18 ",serial)

