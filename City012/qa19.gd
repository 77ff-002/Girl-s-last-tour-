extends RefCounted
var h
var c
var q
var space
var sweep=PhysicsShapeQueryParameters3D.new()
func run(t):
 q=t
 h=t.h
 c=t.c
 space=h.get_world_3d().direct_space_state
 if "--survey19" in t.args:await survey()
 elif "--treksweep" in t.args:await t.sweep()
 elif "--trekpilot" in t.args:await pilot_run()
 else:await journey_checks()
func clear(p,yaw,size):
 sweep.shape.size=size
 sweep.transform=Transform3D(Basis(Vector3.UP,yaw),p+Vector3.UP*(.16+size.y*.5))
 return space.intersect_shape(sweep,1).is_empty()
func ground(p):
 var a=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.4,p-Vector3.UP*.4,1,[h.player.get_rid()]))
 return a and a.normal.y>.88 and absf(a.position.y-p.y)<.128
func test_site(gate,angle,dist,width,depth):
 var r=Basis(Vector3.UP,angle)
 var center=gate-r.z*dist
 if not clear(center,angle,Vector3(width,2.97,depth)):return false
 if not clear((gate+center)*.5,angle,Vector3(1.25,1.8,dist)):return false
 for x in [-.45,0.,.45]:
  for z in [-.42,0.,.42]:
   if not ground(center+r*Vector3(x*width,0,z*depth)):return false
 for j in int(dist):
  if not ground(gate-r.z*j):return false
 for e in c.path_edges:
  var point=Geometry3D.get_closest_point_to_segment(center,c.vertices[e[0]],c.vertices[e[1]])
  if point.distance_to(center)<sqrt(width*width+depth*depth)*.5+1.62:return false
 return true
func survey():
 sweep.shape=BoxShape3D.new()
 sweep.exclude=[h.player.get_rid()]
 var stops=[]
 for g in c.gates:stops.append(c.vertices[g])
 stops.append(Vector3(731,152,1120))
 for row in [[3,49],[8,58],[11,47],[14,30],[16,112],[20,20],[22,29],[27,48],[28,92],[32,30],[35,45],[38,130],[39,21]]:
  stops.append(c.runs[row[0]][row[1]])
 for i in stops.size():
  var g=stops[i]
  c.sync(g)
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  var found=[]
  for size in [[5.4,5.],[4.,3.4],[2.,1.3],[1.,.8]]:
   for d in [10.,8.,13.,6.,17.,5.,4.,3.]:
    for angle in [0,90,-90,180,45,-45,135,-135,30,-30,60,-60,120,-120,150,-150]:
     if test_site(g,deg_to_rad(angle),d,size[0],size[1]):found.append([size[0],d,angle])
    if found.size()>4:break
   if found:break
  print("SITE ",i," ",g," ",found.slice(0,6))


var errors=0
func check(label,ok):
 print("CHECK19 ",label," ",ok)
 if not ok:errors+=1
func shot(label):
 if not h.silent_test:await q.save("a19_"+label)
func walk(point):
 q.key(KEY_W,true)
 for i in 420:
  var d=(point-h.player.position).slide(Vector3.UP)
  if d.length()<.17:break
  h.player.rotation.y=atan2(-d.x,-d.z)
  q.frames(1)
 q.key(KEY_W,false)
 q.frames(15)
func find_item(key):
 for it in h.journey.ruins.items:
  if it.key==key:return it
 return null
func visit(it):
 var dir=-it.front
 # Park across the entrance, then dismount on the side facing the cache.
 await q.park(it.gate,dir.rotated(Vector3.UP,-PI*.5))
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(60)
 h.player.rotation.y=atan2(it.front.x,it.front.z)
 h.pitch=-.145
 q.frames(2)
func pilot_run():
 var j=h.journey
 await q.park(Vector3(738,152,1120),Vector3.LEFT)
 c.chosen=true
 c.goal=0
 Engine.physics_ticks_per_second=20
 q.key(KEY_SHIFT,true)
 q.tap(KEY_P)
 var stops=0
 for i in 62000:
  if i%250==0:await h.get_tree().physics_frame
  h._physics_process(.05)
  if not c.pilot.active:
   print("STOP19 ",c.goal," ",h.message," ",j.display()," ",h.player.position)
   if c.goal==13:break
   if stops>7 or c.goal not in [3,5,6,9,11,12]:
    errors+=1
    break
   var st=find_item("station9" if c.goal==9 else "pump"+str(c.goal))
   if st.kind=="station":j.choose("pump")
   else:j.finish(st)
   stops+=1
   q.tap(KEY_P)
 q.key(KEY_SHIFT,false)
 check("summit",h.player.position.distance_to(c.vertices[c.gates[13]])<2. and stops>=3)
 print("DRIVE19 ERRORS ",errors)
func journey_checks():
 var j=h.journey
 h.ui.visible=true
 c.air.preset=1
 c.air.manual=0
 check("split",h.journey!=null and c.STORE=="user://qa/trek19.json")
 q.frames(42)
 q.tap(KEY_F3)
 q.frames(3)
 q.tap(KEY_F4)
 check("coordinates",h.bearing.enabled and h.bearing.last_report.contains(h.bearing.xyz(h.player.position)))
 print("XYZ ",h.bearing.last_report)
 await shot("coordinates")
 q.tap(KEY_TAB)
 q.tap(KEY_F4)
 check("map",h.state=="atlas" and c.map_note.text.contains("F4"))
 await shot("map")
 q.tap(KEY_TAB)
 q.tap(KEY_F3)
 q.tap(KEY_N)
 check("inventory",h.state=="supplies")
 await shot("pack")
 q.tap(KEY_ESCAPE)
 var first_sum=j.free_slots()
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(152)
 print("START discovery ",j.scouting," ",h.stroll.follower)
 await shot("start")
 q.frames(308)
 if j.wait>0.:await shot("scout")
 q.frames(330)
 await shot("parcel")
 q.frames(360)
 check("brings one",j.free_slots()==first_sum-1 and j.taken.has("rest_box14"))
 check("idle",is_equal_approx(j.fuel,4650.) and absf(j.meal-81.)<.02)
 check("catch up",h.stroll.follower.distance_to(h.player.position)<2.7)
 q.tap(KEY_E)
 for frame in 240:
  q.frames(1)
  if h.driving:break
 check("boarding",h.driving)
 q.frames(45)
 var initial=j.fuel
 q.key(KEY_W,true)
 q.frames(85)
 q.key(KEY_W,false)
 q.key(KEY_CTRL,true)
 q.frames(63)
 q.key(KEY_CTRL,false)
 check("road use",j.fuel<initial and j.meal<81. and j.water<75.)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(72)
 check("first on foot",not h.driving)
 var prompted=0
 var visits=0
 for it in j.ruins.items:
  if not it.lid or it.key in ["mill","train","sub"]:continue
  await visit(it)
  if h.driving:
   check("dismount "+it.key,false)
   continue
  h.ui.visible=true
  if it.key in ["box1","box3","box6","box9","box14","box12","box15","box5","box4","box25","box11"]:await shot(it.key)
  if it.key in ["box3","box14","box9","box1"]:
   q.frames(135)
   print("SCOUT19 ",it.key," ",j.scouting," ",j.wait," ",h.stroll.follower)
   if j.scouting:
    prompted+=1
    if it.key=="box3":await shot("seeking")
    for f in 280:
     q.frames(1)
     if j.wait>0.:break
    check("investigate "+it.key,j.wait>0.)
    q.frames(42)
    if it.key=="box3":await shot("signal")
    q.tap(KEY_B)
    q.frames(308)
    check("rejoin "+it.key,not j.interest and h.stroll.follower.distance_to(h.player.position)<2.5)
  else:q.frames(9)
  var goal=it.pos+it.front*1.38
  if it.pos.distance_to(it.gate)>7.:
   var approach=1.02 if it.key in ["box3","box9"] else .84
   await walk(it.pos+it.front*3.3+it.front.cross(Vector3.UP)*approach)
  await walk(goal)
  j.scan()
  print("WALK19 ",it.key," gap ",h.player.position.distance_to(it.pos)," near ",j.nearby.key if j.nearby else "none"," ",h.player.position)
  if it.key in ["box3","box6","box9","box14","box12","box5","box1","box4"]:
   h.player.rotation.y=atan2(it.front.x,it.front.z)
   h.pitch=-.25
   q.frames(30)
   await shot("in"+it.key)
  check("walk "+it.key,j.reachable(it))
  if it.key=="box3":
   j.bag=[0,0,0]
   q.tap(KEY_F)
   q.frames(90)
   check("loot",j.taken.has(it.key) and j.bag[2]==1)
   await shot("looted")
   j.meal=22.
   j.water=18.
   j.fuel=110.
   q.tap(KEY_N)
   j.use(1)
   check("hydrate",j.water>60.)
   j.use(2)
   check("not near bike",j.fuel==110.)
   q.tap(KEY_N)
   await walk(find_item("pump3").pos+it.front*1.12)
   q.tap(KEY_F)
   check("pump",j.fuel==6500.)
  if it.key=="box9":
   await walk(find_item("station9").pos+it.front*1.19)
   q.tap(KEY_F)
   check("battery",h.state=="supplies" and j.battery)
   await shot("station")
   j.choose("bell")
   check("bell",j.station=="bell" and j.bell.size()==3)
   j.choose("pump")
   check("one choice",j.station=="bell")
   j.playback()
   check("echo",j.bell==[7,2,9,-3,-5,2])
  if it.key=="box1":
   await walk(find_item("water1").pos+it.front*1.17)
   q.tap(KEY_F)
   check("tap",j.water==100.)
  visits+=1
 check("curious",prompted>=2)
 print("VISITS ",visits)


 for k in ["train","mill","sub"]:
  var it=find_item(k)
  await q.park(it.pos+Vector3.BACK*3,Vector3.FORWARD)
  if not h.stroll.active:
   h.driving=false
   h.shape()
   h.stroll.active=true
   h.stroll.parked.collision_layer=0
   h.stroll.age=4.
   h.bike.visible=false
  var point=it.pos+Vector3(1.12 if k!="sub" else -.96,.942,1.42)
  h.player.position=point
  h.stroll.place(point-Vector3.UP*.91,point-Vector3.UP*.91+Vector3.BACK,PI)
  h.player.rotation.y=0.
  h.pitch=-.33
  q.frames(36)
  print("INTERIOR19 ",k," ",h.player.position," ",j.reachable(it))
  check("interior "+k,j.reachable(it) and h.player.is_on_floor())
  await shot(k)
  if k=="mill":
   j.bag=[0,1,0]
   q.tap(KEY_F)
   q.frames(90)
   j.use(3)
   check("cook",j.flour==1 and j.bag[0]==4)
   j.use(0)
   check("eat",j.meal>25.)
   h.field()
 h.bike.visible=true
 await q.park(Vector3(738,152,1120),Vector3.LEFT)
 j.fuel=0.
 q.tap(KEY_P)
 check("empty",not c.pilot.active)
 q.key(KEY_W,true)
 q.frames(110)
 q.key(KEY_W,false)
 check("limp",h.speed>0. and h.speed<2.)
 j.bag[2]=1
 j.use(2)
 check("can",j.fuel==2100. and j.bag[2]==0)
 h.field()
 q.tap(KEY_G)
 q.frames(60)
 q.tap(KEY_F4)
 print("AIR19 ",h.bearing.last_report)
 check("flight",h.flying and j.fuel==2100. and h.bearing.last_report.contains("飞行"))
 q.tap(KEY_R)
 q.frames(30)
 check("reset preserves",j.taken.has("box3") and j.station=="bell")
 c.persist()
 var disk=JSON.parse_string(FileAccess.get_file_as_string(c.STORE))
 print("SAVED19 ",disk.journey)
 check("saved",disk.journey.station=="bell")
 j.station=""
 j.taken.clear()
 j.fuel=1.
 c.depart(false)
 check("reload",j.taken.has("box3") and j.station=="bell" and absf(j.fuel-disk.journey.fuel)<.0001 and j.bag==disk.journey.bag.map(func(value):return int(value)) and j.taken.has("rest_box14") and j.flour==1)
 print("RESTORED19 ",j.bag," ",j.station," ",j.fuel," ",j.flour)
 var old_bag=j.bag.duplicate()
 j.bag=[5,4,0]
 j.finish(find_item("box0"))
 check("partial",j.taken.has("rest_box0") and j.free_slots()==0 and j.valid(find_item("box0")))
 j.bag=old_bag
 j.finish(find_item("box0"))
 check("remaining",not j.valid(find_item("box0")) and j.bag[1]==1 and j.bag[0]==3)
 var spent=j.free_slots()
 j.finish(find_item("box0"))
 check("no duplicate",spent==j.free_slots())
 j.open_bag()
 j.journal()
 await shot("journal")
 j.journal(0)
 j.open_bag()
 h.field()
 var saved=FileAccess.get_file_as_string(c.STORE)
 h.menu()
 await shot("pause")
 h.load_area(10)
 h.home()
 await shot("home")
 h.journey_menu()
 await shot("menu")
 h.city_start(true)
 check("free",h.journey==null and h.city.STORE=="user://ramble12.json")
 q.frames(35)
 q.tap(KEY_F3)
 q.tap(KEY_F4)
 h.city.persist()
 check("independent",saved==FileAccess.get_file_as_string("user://qa/trek19.json"))
 check("free coords",h.bearing.last_report.contains("漫游"))
 print("JOURNEY19 ERRORS ",errors)

