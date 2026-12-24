extends RefCounted
var q
var h
var c
var a
var failures=0
func run(test):
 q=test
 h=q.h
 c=q.c
 a=q.args
 if "--auto15" in a:await tour()
 elif "--controls15" in a:await controls()
 else:await drop()
 print("QA15 ERRORS ",failures)

func check(label,ok):
 print("CHECK ",label," ",ok," @ ",h.player.position," ",h.message)
 if not ok:failures+=1
func arg(k,n):
 return int(a[a.find(k)+1]) if k in a else n
func tour():
 var hz=arg("--hz",20)
 Engine.physics_ticks_per_second=hz
 var first=arg("--from",0)
 var last=arg("--to",13)
 var t=c.pilot
 c.chosen=true
 c.goal=first
 c.trip.short_trip=true
 await q.park(c.vertices[c.gates[first]] if first>0 else Vector3(738,152,1120),Vector3.LEFT)
 if "--direct" in a:c.goal=last
 print("START ",h.player.position," to ",c.vertices[c.gates[c.goal]]," ",c.names[c.goal]," ",c.road_point)
 q.key(KEY_SHIFT,not "--direct" in a)
 q.tap(KEY_P)
 q.key(KEY_SHIFT,"--fast" in a)
 check("enabled",t.active and t.touring==("--direct" not in a))
 var visits=0
 var km=0.
 var lift_count=0
 var p=h.player.position
 var longest=0.
 var quiet=0
 for i in 7000*hz:
  if not t.active:break
  if i%330==0:await h.get_tree().physics_frame
  var lifting=c.lifting
  h._physics_process(1./hz)
  if c.lifting and not lifting:lift_count+=1
  if not c.lifting:
   var total=p.distance_to(h.player.position)
   km+=total/1000.
   longest=maxf(longest,total)
   quiet=quiet+1 if total<.002 else 0
  p=h.player.position
  if quiet>hz*10:break
  if t.visited.size()!=visits:
   print("AT ",t.visited[-1]," ",p," ",km,"km ",i/hz,"s")
   visits=t.visited.size()
   if t.visited[-1]==last:break
 q.key(KEY_SHIFT,false)
 var expected=[last] if "--direct" in a else range(first+1 if first>0 else first,last+1)
 check("visit order",t.visited==expected)
 check("lift count",lift_count==(1 if mini(first,last)<3 and maxi(first,last)>=3 else 0))
 print("END ",t.visited," p=",p," target=",t.path[t.cursor] if not t.path.is_empty() else "-"," goal=",c.goal," speed=",h.speed," state=",t.state_text," ",h.message," air=",h.air_time," lifts=",lift_count," max_step=",longest,"km=",km)
 check("target",t.visited.has(last) and absf(h.speed)<.03)
 if last==13 or "--direct" in a:check("stop",t.completed and not t.active)
 Engine.physics_ticks_per_second=60


func block(p,size):
 var solid=StaticBody3D.new()
 var collision=CollisionShape3D.new()
 collision.shape=BoxShape3D.new()
 collision.shape.size=size
 solid.position=p
 solid.add_child(collision)
 h.add_child(solid)
 return solid

func photo(label):
 if not h.silent_test:
  h.ui.visible=true
  h.timer=0.
  c.hud_tick()
  await q.save(label)
func controls():
 c.chosen=true
 c.goal=0
 var start=Vector3(738,152,1120)
 var t=c.pilot
 await q.park(start,Vector3.LEFT)
 q.tap(KEY_P)
 q.frames(140)
 check("normal pilot",t.active and not t.touring and h.speed>6.)
 await photo("pilot15")
 q.key(KEY_D,true)
 q.frames(2)
 q.key(KEY_D,false)
 check("steer takeover",not t.active and h.speed>5.)
 q.tap(KEY_P)
 q.frames(50)
 q.tap(KEY_P)
 q.frames(100)
 check("P brake",not t.active and absf(h.speed)<.001)
 q.tap(KEY_P)
 q.frames(60)
 q.key(KEY_CTRL,true)
 q.frames(30)
 q.key(KEY_CTRL,false)
 check("Ctrl brake",not t.active and absf(h.speed)<.001)
 q.tap(KEY_P)
 q.frames(45)
 q.tap(KEY_G)
 q.frames(3)
 check("fly takeover",h.flying and not t.active)
 q.tap(KEY_P)
 check("no flight start",not t.active)
 q.tap(KEY_R)
 await q.park(start,Vector3.LEFT)
 q.tap(KEY_TAB)
 if not h.silent_test:await q.save("atlas15")
 q.tap(KEY_P)
 q.frames(40)
 check("map hotkey",h.state=="play" and t.active and h.speed>1.)
 q.tap(KEY_TAB)
 c.select_goal(4)
 q.frames(60)
 check("change target",not t.active and c.goal==4 and h.speed==0.)
 q.tap(KEY_TAB)
 c.drive_button()
 q.frames(50)
 check("map button",t.active and t.destination==4 and h.state=="play")
 q.tap(KEY_P)
 q.frames(50)
 c.goal=0
 c.chosen=true
 await q.park(start,Vector3.LEFT)
 var wall=block(Vector3(718,153,1120),Vector3(1.,2.,7.))
 await h.get_tree().physics_frame
 q.tap(KEY_P)
 q.frames(300)
 check("obstacle",not t.active and h.speed==0. and h.player.position.x>719.35 and h.player.position.x<722.)
 wall.queue_free()
 await h.get_tree().physics_frame
 q.tap(KEY_P)
 q.frames(1500)
 check("single arrival",t.completed and not t.active and h.speed==0. and absf(h.player.position.x-607.)<.6)
 q.tap(KEY_E)
 q.tap(KEY_P)
 check("no pedestrian start",not t.active and not h.driving)
 q.tap(KEY_E)
 await q.park(Vector3(-382,1082,-1432),Vector3.RIGHT)
 q.tap(KEY_P)
 check("reject off road",not t.active)
 for j in h.TRIPS.size():
  c.trip.short_trip=true
  c.seen.clear()
  c.depart(true,h.TRIPS[j])
  await q.park(h.checkpoint,Vector3.FORWARD.rotated(Vector3.UP,h.last_yaw))
  q.tap(KEY_P)
  check("short trip start "+str(j),t.active)
  q.frames(140)
  check("short trip "+str(j),t.active or t.completed)
  t.stop(h)
func drop():
 var start=Vector3(-390,1082,-1440)
 await q.park(start,Vector3.RIGHT)
 var y=h.player.position.y
 q.tap(KEY_G)
 q.key(KEY_E,true)
 q.frames(120)
 q.key(KEY_E,false)
 q.frames(2)
 var high=h.player.position.y
 q.tap(KEY_G)
 q.frames(1)
 await h.get_tree().physics_frame
 q.frames(2)
 check("release",not h.flying and h.dropping and high-h.player.position.y<.05)
 var duration=0.
 var peak=0.
 var largest=0.
 var prev=h.player.position.y
 var accel=0.
 var entry=0.
 var kick=0.
 for i in 1200:
  q.frames(1)
  duration+=1./60.
  largest=maxf(largest,prev-h.player.position.y)
  prev=h.player.position.y
  if i==57:
   accel=-h.player.velocity.y/h.air_time
   if not h.silent_test:await photo("fall15")
   q.tap(KEY_E)
   check("locked in air",h.driving and absf(accel-9.81)<.02)
  peak=maxf(peak,-h.player.velocity.y)
  if h.player.is_on_floor():
   entry=h.impact
   kick=h.suspension_kick
   break
  if i%12==0:await h.get_tree().physics_frame
 var height=high-y
 print("DROP ",height,"m in ",duration,"s peak=",peak," step=",largest," entry=",entry," kick=",kick," gravity=",accel)
 check("continuous",absf(duration-sqrt(2.*height/9.81))<.09 and largest<1. and peak>25. and entry>25. and kick>.3 and not h.dropping and absf(prev-y)<.05)
 q.frames(2)
 var compression=h.gear.sprung.y-y+.79
 q.frames(50)
 print("SUSPENSION ",compression," -> ",h.gear.sprung.y-y+.79)
 check("settled",compression<-.02 and absf(h.gear.sprung.y-y+.79)<.014)
 q.tap(KEY_G)
 q.key(KEY_E,true)
 q.frames(50)
 q.key(KEY_E,false)
 q.tap(KEY_G)
 q.frames(1)
 await h.get_tree().physics_frame
 q.frames(49)
 q.tap(KEY_G)
 q.frames(45)
 check("resume flight",h.flying and h.air_time==0. and h.player.position.y-y>7.)
 q.tap(KEY_R)
 # A physical platform with a sharp edge. Drive off it using W, release and brake mid-air.
 var ledge=block(start+Vector3(-2,15.75,0),Vector3(18,.5,7))
 await q.park(start+Vector3.UP*16.,Vector3.RIGHT)
 q.key(KEY_W,true)
 for i in 240:
  q.frames(1)
  if h.air_time>.03:break
 var takeoff=h.player.position
 var vx=h.player.velocity.x
 q.key(KEY_W,false)
 q.key(KEY_CTRL,true)
 check("edge",h.air_time>.02 and vx>6.)
 duration=0.
 largest=0.
 var nose=0.
 prev=takeoff.y
 for i in 240:
  q.frames(1)
  duration+=1./60.
  largest=maxf(largest,prev-h.player.position.y)
  prev=h.player.position.y
  if i==55:
   nose=h.bike.basis.z.y
   if not h.silent_test:await photo("ledge15")
  if h.player.is_on_floor():break
 var runout=h.player.position.x-takeoff.x
 print("LEDGE ",takeoff," vx=",vx," in ",duration,"s x=",runout," nose=",nose," step=",largest)
 check("momentum",absf(runout-vx*duration)<.3 and runout>9. and duration>1.5 and largest<.4 and nose<-.04 and absf(prev-y)<.1)
 q.frames(60)
 q.key(KEY_CTRL,false)
 check("brake after landing",h.player.is_on_floor() and h.speed==0.)
 ledge.queue_free()
