extends RefCounted
var h
var c
var args=OS.get_cmdline_user_args()
var errors=0
var path=OS.get_executable_path().get_base_dir()+"/../Preview/"
func run(game):
 if "--lift" in args:
  await preload("res://check09.gd").new().drive(game)
  return
 h=game
 if "--shelter17" in args:
  h.rain_trip()
  await preload("res://qa17.gd").new().run(self)
  h.leave()
  return
 if "--rain" in args:
  await rain_check()
  return
 if "--shots" in args:
  h.day_trips()
  await save("trips")
  h.home()
 if "--trip19" in args:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://qa"))
 if "--basin26" in args:
  h.basin_trip()
  c=h.city
  h.set_physics_process(false)
  h.set_style(false)
  await basin_check()
  h.leave()
  return
 h.city_start(true,false,11,"--trip19" in args)
 c=h.city
 h.set_physics_process(false)
 h.set_style(false)
 h.ui.visible=false
 for j in 2:await h.get_tree().physics_frame
 for j in range(1,14):
  print("LINK ",j," ",c.graph.get_point_path(c.gates[j-1],c.gates[j]).size())
 if "--route38" in args:await preload("res://qa38.gd").new().run(self)
 elif "--incline37" in args:await preload("res://qa37.gd").new().run(self)
 elif "--climate27" in args:await climate_check()
 elif "--walk25" in args:await preload("res://qa25.gd").new().run(self)
 elif "--ride24" in args:await preload("res://qa24.gd").new().run(self)
 elif "--mount23" in args:await preload("res://qa23.gd").new().run(self)
 elif "--motion22" in args:await preload("res://qa22.gd").new().run(self)
 elif "--pair21" in args:await preload("res://qa21.gd").new().run(self)
 elif "--feel20" in args:await preload("res://qa20.gd").new().run(self)
 elif "--survey19" in args or "--trip19" in args:await preload("res://qa19.gd").new().run(self)
 elif "--walk18" in args:await preload("res://qa18.gd").new().run(self)
 elif "--cast17" in args:await preload("res://qa17.gd").new().run(self)
 elif "--works16" in args:await preload("res://qa16.gd").new().run(self)
 elif "--auto15" in args or "--drop15" in args or "--controls15" in args:await preload("res://qa15.gd").new().run(self)
 elif "--review" in args:await check14()
 elif "--flight" in args:await flight()
 elif "--palette" in args:await palette()
 elif "--shots" in args:await shots()
 elif "--follow" in args:await follow()
 else:await sweep()
 h.leave()
func basin_check():
 var prefix="a27_" if "--sky27" in args else "a26_"
 for j in 3:await h.get_tree().physics_frame
 frames(50)
 var w=h.stroll
 print("START26 ",h.player.position," ",w.follower," ",h.cam.position," ",c.at)
 if not (w.active and not h.driving and h.player.is_on_floor() and c.at==1 and c.trip.short_trip and w.yuuri.root.visible and w.chito.root.visible):errors+=1
 h.ui.visible=false
 if "--film26" in args and not h.silent_test:
  await film26()
  return
 if not h.silent_test:
  await save(prefix+"arrival")
  h.pitch=.57
  frames(9)
  await save(prefix+"up")
  h.pitch=.144
  h.player.rotation.y=.89
  frames(9)
  await save(prefix+"turn")
  h.player.rotation.y=.46
 key(KEY_W,true)
 frames(80)
 key(KEY_W,false)
 frames(23)
 print("SHALLOW26 ",h.player.position," ",w.follower)
 if not h.player.is_on_floor() or h.player.position.z>1444.8:errors+=1
 if not h.silent_test:await save(prefix+"shallow")
 tap(KEY_R)
 frames(32)
 print("BIKE26 ",h.bike.position," ",h.driving)
 if not h.driving or not h.player.is_on_floor() or absf(h.bike.position.y-152.)>.25:errors+=1
 print("BASIN26 ERRORS ",errors)
func film26():
 var dest=path+"../Study/motion26/"
 DirAccess.make_dir_recursive_absolute(dest)
 for i in 510:
  if i<213:
   h.pitch=.217+.35*smoothstep(0.,155.,i)-.132*smoothstep(146.,212.,i)
   h.player.rotation.y=.69-.39*smoothstep(0.,199.,i)
  if i==213:
   h.pitch=.26
   h.player.rotation.y=.46
  frames(2)
  if i>=213 and i<319:
   var u=smoothstep(213.,319.,i)
   h.cam.position=Vector3(-262.-8.*u,123.2+u*2.,1441.-u*4.8)
   h.cam.look_at(Vector3(-315.,133.+8.*u,1401.))
   h.cam.fov=48.
  elif i>=319 and i<403:
   var u=smoothstep(319.,403.,i)
   h.cam.position=Vector3(-253.+1.7*u,122.18,1447.8-u)
   h.cam.look_at(Vector3(-257.3,121.58,1445.6))
   h.cam.fov=43.
  elif i>=403:
   var u=smoothstep(403.,509.,i)
   h.cam.position=Vector3(-254.8+1.2*u,121.23,1452.51+.65*u)
   h.cam.rotation=Vector3(.352+.037*u,.387+.11*u,0.)
   h.cam.fov=79.
  await RenderingServer.frame_post_draw
  h.get_viewport().get_texture().get_image().save_jpg(dest+"%04d.jpg"%i,.97)
  await h.get_tree().physics_frame
 print("FILM26 510")
func sweep():
 var n=0
 var space=h.get_world_3d().direct_space_state
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=BoxShape3D.new()
 q.shape.size=Vector3(2.48,1.98,2.48)
 q.exclude=[h.player.get_rid()]
 for id in c.runs.size():
  if id in [29,30]:
   c.incline.set_travel(1. if id==29 else 0.,0.)
   await h.get_tree().physics_frame
  var r=c.runs[id]
  var err=0
  var last=""
  for i in range(1,r.size()):
   var l=ceili(r[i-1].distance_to(r[i])/1.35)
   for j in l:
    var p=r[i-1].lerp(r[i],float(j)/l)
    if p.distance_to(c.last_center)>24:
     c.sync(p)
     await h.get_tree().physics_frame
    n+=1
    var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.69,p-Vector3.UP*.69,1,[h.player.get_rid()]))
    q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.63)
    var hit=space.intersect_shape(q,2)
    if not ray or hit:
     var name="missing"
     if hit:
      var a=hit[0]
      var owner=a.collider.shape_find_owner(a.shape)
      name=str(a.collider.shape_owner_get_owner(owner).get_path())
     if err<20 and (name!=last or err%8==0):print("BLOCK ",id," ",i," ",p," ",name)
     err+=1
     last=name
     errors+=1
  print("CHECK ",id," ",c.net.paths[id].kind," faults ",err)
 for i in c.gates.size():
  c.chosen=false
  c.goal=i
  c.navigate(c.vertices[c.gates[i]]+Vector3.UP*.79)
  print("GATE ",i," at ",c.at," next ",c.goal)
  if c.at!=i:errors+=1
 for id in c.runs.size():
  if not c.net.paths[id].spur:continue
  var branch=c.runs[id]
  var v=c.runs[id-1]
  c.goal=c.gates.find(c.vertex(branch[-1]))
  c.chosen=true
  c.navigate(v[-6])
  print("TURN ",id," ",c.turn_note)
  if not "转入支路" in c.turn_note:errors+=1
 for j in h.TRIPS.size():
  c.trip.short_trip=true
  c.seen.clear()
  c.depart(true,h.TRIPS[j])
  await park(h.checkpoint,Vector3.FORWARD.rotated(Vector3.UP,h.last_yaw))
  var ok=h.player.is_on_floor() and h.checkpoint.distance_to(h.player.position)<1.3
  if not ok:errors+=1
  print("TRIP ",j+1," ",c.kind," ",h.player.position," ",ok)
 print("SAMPLES ",n," errors ",errors)
func key(k,down):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=down
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func park(p,d):
 h.checkpoint=p
 h.last_yaw=atan2(-d.x,-d.z)
 h.reset()
 c.sync(p)
 await h.get_tree().physics_frame
 await h.get_tree().physics_frame
 for i in 19:h._physics_process(1./Engine.physics_ticks_per_second)
func follow():
 Engine.physics_ticks_per_second=20
 var length=0.
 for id in c.runs.size():
  var row=c.net.paths[id]
  var r=c.runs[id]
  if "--only" in args and not str(id) in args:continue
  var continuous="--through" in args
  if continuous and row.spur:continue
  if not continuous or id==0 or id==7:await park(r[0],r[1]-r[0])
  key(KEY_W,true)
  var ok=true
  for i in range(1,r.size()):
   var p=r[i]
   var delta=p-r[i-1]
   for j in 120:
    var d=p-h.player.position
    d.y=0
    if d.length()<1.25 or d.dot(delta)<0:break
    h.player.rotation.y=atan2(-d.x,-d.z)
    h._physics_process(.05)
    if j==119 or absf(h.player.position.y-p.y)>6. or h.player.position.distance_to(p)>17.:
     ok=false
     print("STUCK ",id," ",i," at ",h.player.position," target ",p)
     break
   if not ok:break
   length+=delta.length()
  key(KEY_W,false)
  if not ok:errors+=1
  print("DRIVE ",id," ",row.kind," ",ok)
 print("FOLLOW ",length," errors ",errors)
func save(name):
 for i in 5:await h.get_tree().process_frame
 await RenderingServer.frame_post_draw
 h.get_viewport().get_texture().get_image().save_png(path+name+".png")
 await h.get_tree().physics_frame
func shots():
 c.goal=13
 c.guided=true
 c.navigate(h.player.position)
 h.atlas()
 await save("map")
 h.field()
 h.ui.visible=false
 for id in c.runs.size():
  var t=c.net.paths[id].kind
  if t=="turn":continue
  if "--only" in args and not str(id) in args:continue
  var r=c.runs[id]
  var f={"duct":.065,"pipe":.4,"truss":.11,"snow":.36,"fracture":.66,"tower":.26,"field":.52,"tube":.46,"gear":.29,"dawn":.85,"vista":.15,"boards":.56,"shaft":.44,"ring":.22}.get(t,.45)
  var i=mini(r.size()-2,roundi(f*(r.size()-1)))
  await park(r[i],r[i+1]-r[i])
  c.navigate(h.player.position)
  for k in 14:c.air.update(.8,h.player.position,c.at,false,0.)
  h._physics_process(.0167)
  print(t," ",h.player.position," ",c.air.report)
  await save(t)


func palette():
 var prefix="before_" if "--original" in args else "after_"
 if "--day26" in args:prefix="b26_" if "--old26" in args else "a26_"
 if "--sky27" in args:prefix="b27_" if "--old27" in args else "a27_"
 var rows=[
  ["west27",4,.6,1,1,0.,Vector3(188,536,1615),Vector3(-385,197,1355)],
  ["sky27",4,.6,1,0,0.,Vector3(188,536,1615),Vector3(-385,197,1355)],
  ["high27",4,.6,1,1,0.,Vector3(41,536,1512),Vector3(-347,209,1335)],
  ["well",4,.6,1,0,0.,Vector3(-258,121.46,1454),Vector3(-285,177,1384)],
  ["falls",4,.6,1,0,0.,Vector3(-260,122.4,1451),Vector3(-305,132,1394)],
  ["islet",4,.6,1,0,0.,Vector3(-260,121.35,1454),Vector3(-246,161,1394)],
  ["walkway",4,.6,1,0,0.,Vector3(-249,139,1400),Vector3(-306,133,1414)],
  ["shore",4,.6,1,0,0.,Vector3(-257,121.86,1454),Vector3(-274,146,1394)],
  ["look",4,.6,1,0,0.,Vector3(-257,121.23,1450),Vector3(-290,179,1384)],
  ["pool",4,.6,1,0,0.,Vector3(-400,122.68,1448),Vector3(-411,140,1394)],
  ["deck",4,.6,1,0,0.,Vector3(-278,123.21,1446),Vector3(-333,147,1394)],
  ["wind",4,.6,1,0,0.,Vector3(-265,122,1428),Vector3(-281,146,1394)],
  ["works26",4,.6,1,0,0.,Vector3(-278,154.15,1321),Vector3(-395,165,1345)],
  ["road26",5,.47,1,0,0.],
  ["town",8,.42,1,0,0.],
  ["under",16,.53,1,0,0.],
  ["cores",18,.36,1,0,0.],
  ["street",11,.58,1,0,0.],
  ["power",4,.6,1,0,0.,Vector3(-271,122.8,1431),Vector3(-429,129,1437)],
  ["uplift",15,.6,1,0,0.,Vector3(1200,356,-360),Vector3(1200,366,-155)],
  ["ramp",29,.80,1,1,0.],
  ["exitlook",29,.961,1,1,0.],
  ["upfield",15,.6,1,0,0.,Vector3(1195,359,-200),Vector3(1200,411,-290)],
  ["launch",15,.6,1,0,0.,Vector3(1200,354,-330),Vector3(1200,361,-194)],
  ["open",15,.6,1,0,0.,Vector3(1200,586,-250),Vector3(1200,359,-191)],
  ["motor",11,.17,1,0,0.],
  ["loom",12,.23,1,0,0.],
  ["mist",4,.6,1,0,0.,Vector3(-271,122.35,1453),Vector3(-436,137,1437)],
  ["dynamo",4,.6,1,0,0.,Vector3(-283,122.61,1451),Vector3(-395,128,1453)],
  ["dock",4,.6,1,0,0.,Vector3(-288,123.6,1472),Vector3(-435,135,1449)],
  ["threshold",15,.6,1,0,0.,Vector3(1193,354,-410),Vector3(1200,356,-221)],
  ["aircraft",15,.6,1,0,0.,Vector3(1206,354,-372),Vector3(1199,354,-391)],
  ["dyke",4,.6,1,0,0.,Vector3(-252,122.4,1445),Vector3(-391,127,1436)],
  ["spill",4,.6,1,0,0.,Vector3(-150,238,1650),Vector3(-421,105,1410)],
  ["park",4,.6,3,0,0.,Vector3(-272,154,1383),Vector3(-330,142,1470)],
  ["runway",15,.6,1,0,0.,Vector3(1200,354,-137),Vector3(1200,360,-340)],
  ["air",15,.6,1,0,0.,Vector3(1279,414,-85),Vector3(1190,358,-321)],
  ["hangar",15,.6,1,0,0.,Vector3(1201,354,-348),Vector3(1200,356,-407)],
  ["out",15,.6,1,0,0.,Vector3(1195,355,-409),Vector3(1200,357,-255)],
  ["reed",14,.33,1,0,0.],
  ["fleet",3,.47,1,0,0.],
  ["sun",29,1.-.01,1,1,0.,Vector3(720,542.2,-1180),Vector3(980,550,-1180)],
  ["girl",3,.45,1,0,0.],
  ["driver",3,.45,1,0,0.],
  ["pair",3,.45,1,0,0.],
  ["deep",10,.48,1,0,0.],
  ["roof",20,.23,1,0,0.],
  ["emerge",29,.91,1,1,0.],
  ["glance",30,0.,1,1,0.],
  ["side",30,0.,1,1,0.],
  ["away",30,.22,1,1,0.],

  ["gap",6,.66,1,0,0.0],
  ["yard",3,.36,1,0,0.0],
  ["snowbank",3,.36,3,0,0.0],
  ["factory",16,.45,1,0,0.0],
  ["viaduct",34,.45,1,0,1.25],
  ["works",34,.27,1,0,0.85],
  ["pier",12,.45,2,0,0.0],
  ["ridge",38,.45,3,0,0.0],
  ["midnight",22,.4,1,2,0.0],
  ["evening",30,.16,1,1,0.0],
  ["mono",6,.66,1,0,0.0],
  ["aerial",3,.36,1,0,0.0,Vector3(154,275,980),Vector3(-212,152,995)],
  ["basin",34,.45,1,0,0.0,Vector3(1180,637,-540),Vector3(915,522,-518)],
  ["portal",12,.19,1,0,0.0,Vector3(-527,355,5),Vector3(-520,355,44)],
  ["inner",12,.2,1,0,0.0,Vector3(-512,355,53),Vector3(-475,354,60)],
  ["arch",34,.45,1,0,0.0,Vector3(1219,593,-521),Vector3(1207,590,-449)],
  ["river",38,.45,1,0,0.0,Vector3(-520,810,-908),Vector3(-445,783,-1135)],
  ["coil",38,.45,1,0,0.0,Vector3(-1050,965,-1410),Vector3(-596,870,-1227)],
  ["plane",3,.36,1,0,0.0,Vector3(-490,248,944),Vector3(175,143,1080)],
  ["mills",34,.45,1,0,0.0,Vector3(811,614,-706),Vector3(1078,535,-504)],
  ["banks",12,.45,1,0,0.0,Vector3(-100,448,210),Vector3(540,345,55)],
  ["edge",38,.45,1,0,0.0,Vector3(-475,876,-760),Vector3(-400,776,-1165)],
  ["port",36,.55,1,0,0.0,Vector3(467,759,-858),Vector3(900,687,-1034)],
  ["turns",38,.45,1,0,0.0,Vector3(-764,1068,-1225),Vector3(-556,948,-1390)],
  ["tiers",38,.45,1,0,0.0,Vector3(-2020,900,1630),Vector3(-660,453,240)]
 ]
 for row in rows:
  if "--only" in args and not row[0] in args:continue
  h.set_style(row[0]=="mono")
  var r=c.runs[row[1]]
  var i=roundi(row[2]*(r.size()-1))
  if row[0] in ["side","glance","away","emerge","sun","evening"]:c.air.preview_sunset()
  else:c.air.set_light(row[4])
  c.air.preset=row[3]
  await park(r[i],r[i+1]-r[i])
  c.navigate(h.player.position)
  h.look=row[5]
  if row[0]=="side":key(KEY_X,true)
  h.pitch=-.18
  h._physics_process(.0167)
  if row[0]=="side":
   for step in 85:h._physics_process(.01667)
  if row[0] in ["girl","driver","pair"]:
   h.elapsed=2.3
   h.riders.animate(h.elapsed,true,0,0)
   var index=1 if row[0]=="girl" else 0
   var body=h.riders.crew[index][0]
   var target=body.global_position+Vector3.UP*.5
   h.cam.position=target+body.global_basis*Vector3(.43,.035,1.24)
   if row[0]=="pair":
    target=h.bike.global_position+Vector3.UP*1.18
    h.cam.position=target+h.bike.global_basis*Vector3(2.8,.41,.69)
   h.cam.look_at(target)
   h.cam.fov=47.
  if row.size()>6:
   h.cam.position=row[6]
   h.cam.look_at(row[7])
   if row[0]=="well":h.cam.fov=91.
   if row[0]=="islet":h.cam.fov=80.
  for k in 18:c.air.update(.8,h.cam.position,c.at,false,0.)
  print(prefix,row[0]," ",h.cam.position," ",c.air.report," roof ",c.air.shelter," ",c.kind)
  await save(prefix+row[0])
  if row[0]=="side":key(KEY_X,false)

func flight_check(label,ok):
 if not ok:errors+=1
 print("VEHICLE ",label," ",ok," driver ",h.player.position," bike ",h.bike.position," camera ",h.cam.position)

func tap(k):
 key(k,true)
 key(k,false)

func frames(count):
 for j in count:h._physics_process(1./60.)

func land_and_wait():
 tap(KEY_G)
 frames(1)
 await h.get_tree().physics_frame
 frames(2)
 await h.get_tree().physics_frame
 for i in 2400:
  if not h.dropping:break
  frames(1)
  if i%10==0:await h.get_tree().physics_frame
 frames(18)

func flight():
 h.ui.visible=true
 await park(Vector3(-390,1082,-1440),Vector3.RIGHT)
 var start=h.bike.position
 var home=h.checkpoint
 tap(KEY_G)
 key(KEY_E,true)
 frames(70)
 key(KEY_E,false)
 key(KEY_W,true)
 frames(36)
 key(KEY_W,false)
 frames(12)
 flight_check("takeoff",h.flying and h.driving and h.bike.position.y-start.y>20 and h.bike.position.x-start.x>9)
 flight_check("crew",h.bike.visible and h.riders.crew[0][0].visible and h.riders.crew[1][0].visible and h.cam.position.distance_to(h.bike.position)<9 and h.bike.position.distance_to(h.player.position)<.81)
 var hover=h.bike.position
 frames(45)
 flight_check("hover",h.bike.position.distance_to(hover)<.01 and h.checkpoint==home)
 key(KEY_Q,true)
 key(KEY_D,true)
 key(KEY_CTRL,true)
 frames(50)
 key(KEY_Q,false)
 key(KEY_D,false)
 key(KEY_CTRL,false)
 frames(3)
 var aim=h.bike.position
 flight_check("fine",aim.y<hover.y-.5 and aim.distance_to(hover)<1.8 and absf(aim.z-hover.z)>.6)
 tap(KEY_TAB)
 flight_check("map",h.state=="atlas" and c.nav.size()==2 and c.nav[0].distance_to(h.player.position)<.05)
 tap(KEY_TAB)
 await land_and_wait()
 var landed=h.bike.position
 flight_check("touchdown",not h.flying and h.driving and h.player.is_on_floor() and absf(landed.x-aim.x)<.12 and absf(landed.z-aim.z)<.12 and absf(landed.y-start.y)<.35)
 key(KEY_W,true)
 frames(62)
 key(KEY_W,false)
 key(KEY_CTRL,true)
 frames(30)
 key(KEY_CTRL,false)
 flight_check("drive",h.bike.position.x-landed.x>1.5 and h.player.is_on_floor())
 tap(KEY_E)
 frames(8)
 flight_check("dismount",not h.driving)
 tap(KEY_G)
 frames(3)
 flight_check("summon",h.flying and h.driving)
 key(KEY_SHIFT,true)
 key(KEY_E,true)
 frames(68)
 key(KEY_SHIFT,false)
 key(KEY_E,false)
 frames(1)
 flight_check("boost",h.bike.position.y-start.y>246.)
 h.player.position=Vector3(1136,690,-450)
 h.fly_yaw=2.07
 h.fly_pitch=-.36
 h.orbit=-.8
 c.goal=11
 c.guided=true
 c.air.manual=0
 c.air.preset=1
 frames(3)
 for j in 18:c.air.update(.8,h.player.position,-1,false,0.)
 h.timer=0.
 if not h.silent_test:
  await save("fly")
  h.ui.visible=false
  h.orbit=-1.08
  h.zoom=17
  h.flight_pose(0.)
  await save("fly_side")
  h.ui.visible=true
 h.player.position=Vector3(0,-2200,0)
 frames(1)
 await land_and_wait()
 flight_check("void",h.flying and h.player.position.y< -2199.)
 tap(KEY_R)
 await h.get_tree().physics_frame
 frames(23)
 flight_check("rescue",not h.flying and h.player.is_on_floor() and h.player.position.distance_to(h.checkpoint)<1.4)
 tap(KEY_G)
 h.player.position=Vector3(754,590,-1180)
 h.fly_yaw=-PI/2
 frames(3)
 await land_and_wait()
 flight_check("distant",not h.flying and h.player.is_on_floor() and absf(h.bike.position.y-540.)<1.5 and absf(h.bike.position.x-754)<.15)
 frames(15)
 flight_check("record",h.checkpoint.distance_to(h.bike.position)<1.5)
 tap(KEY_G)
 h.player.position=Vector3(1070,990,-540)
 h.fly_yaw=-.54
 frames(3)
 await land_and_wait()
 flight_check("off_route",not h.flying and h.player.is_on_floor() and absf(h.bike.position.x-1070)<.15 and absf(h.bike.position.z+540)<.15)
 print("FLIGHT ERRORS ",errors)



func rain_assert(label,ok):
 print("CONCERT ",label," ",ok)
 if not ok:errors+=1
func rain_check():
 await save("rain_menu")
 h.rain_trip()
 c=h.city
 var show=h.concert
 var original=h.player.position
 rain_assert("ready",h.state=="concert" and c.trip.short_trip and show.score.playing)
 print("DURATION ",show.score.stream.get_length()," beats ",show.beats.size())
 if "--listen" in args:
  var limit=Time.get_ticks_msec()+145000
  var moments=[3.4,6.5,12.6,18.6,29.,47.,61.,83.,102.,120.,126.]
  var next=0
  while h.concert and Time.get_ticks_msec()<limit:
   await h.get_tree().process_frame
   if h.concert and next<moments.size() and show.clock>=moments[next]:
    print("LIVE ",next," ",show.clock," ",show.score.get_playback_position())
    await save("live%d"%next)
    next+=1
  rain_assert("uninterrupted",next==moments.size() and h.state=="play")
  print("CONCERT ERRORS ",errors)
  h.leave()
  return
 for k in 10:await h.get_tree().process_frame
 print("AUDIO CLOCK ",show.clock)
 tap(KEY_SPACE)
 var time=show.clock
 await h.get_tree().process_frame
 rain_assert("pause",show.paused and show.score.stream_paused and time==show.clock)
 for t in [1.9,4.534,9.45,12.56,13.796,18.75,23.75,26.1,31.75,34.9,39.15,46.4,59.25,82.3,126.45]:
  show.show_at(t)
  show.controls.visible=false
  await save("rain%d"%int(t))
 tap(KEY_SPACE)
 show.show_at(28.)
 tap(KEY_2)
 rain_assert("tap",show.voices[1].playing and show.manual[1]>=28.)
 tap(KEY_TAB)
 rain_assert("cut",show.manual_camera==1)
 tap(KEY_R)
 rain_assert("restart",show.clock<.3 and not show.paused)
 tap(KEY_ESCAPE)
 rain_assert("back",h.state=="play" and h.world.visible and h.player.position.distance_to(original)<.1 and h.concert==null)
 for k in 15:await h.get_tree().physics_frame
 tap(KEY_F)
 rain_assert("reenter",h.state=="concert")
 if h.concert:
  h.concert.score.seek(129.61)
  for k in 160:
   await h.get_tree().process_frame
   if not h.concert:break
  rain_assert("complete",h.state=="play" and h.concert==null)
 print("CONCERT ERRORS ",errors)
 h.leave()





func expect14(tag,ok):
 if not ok:errors+=1
 print("FIELD ",tag," ",ok)
func check14():
 var home=Vector3(720,540,-1180)
 await park(home,Vector3.FORWARD)
 var heading=h.player.rotation.y
 key(KEY_X,true)
 frames(72)
 var aim=-h.cam.basis.z
 var view=-h.player.basis.z
 expect14("look",aim.x>.985 and absf(view.dot(aim))<.06 and absf(heading-h.player.rotation.y)<.001)
 for tick in 3:await h.get_tree().process_frame
 for j in 2:
  var gaze=h.riders.crew[j][1].global_basis.z.normalized()
  print("EYES ",j," ",gaze)
  expect14("gaze"+str(j),gaze.x>.68)
 key(KEY_X,false)
 frames(72)
 expect14("return",-h.cam.basis.z.dot(view)>.95)
 c.STORE="user://qa/test11.json"
 c.fallback_store=c.STORE
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://qa"))
 for x in [542.,610.,680.,708.]:
  var mock=FileAccess.open(c.STORE,FileAccess.WRITE)
  mock.store_string(JSON.stringify({"version":12,"goal":11,"guided":true,"p":[x,542.,-1180.],"seen":[0,2,5],"chosen":true,"yaw":-PI/2}))
  mock.close()
  c.trip.short_trip=false
  c.seen.clear()
  c.depart(false)
  var q=h.checkpoint
  await h.get_tree().physics_frame
  frames(80)
  print("MIGRATE ",x," ",q," ",h.player.position)
  expect14("transfer",c.seen.has(5) and c.goal==11 and h.player.is_on_floor() and absf(h.player.position.y-q.y-.79)<.39 and h.player.position.distance_to(q)<2.3)
  c.persist()
  var saved=JSON.parse_string(FileAccess.get_file_as_string(c.STORE))
  expect14("revision",saved.get("alignment",0)==14)
  var persisted=h.checkpoint
  c.depart(false)
  expect14("stable",persisted.distance_to(h.checkpoint)<.005)
 c.trip.short_trip=true
 for item in [[Vector3(1200,352,-128),Vector3.FORWARD,176.],[Vector3(-272,152,1194),Vector3.BACK,151.]]:
  await park(item[0],item[1])
  key(KEY_W,true)
  var distance=0.
  for step in range(2900):
   h._physics_process(1./60.)
   distance=h.player.position.distance_to(item[0])
   if distance>item[2]:break
  key(KEY_W,false)
  print("APPROACH ",item[0]," to ",h.player.position," m ",distance)
  expect14("approach",distance>item[2] and absf(h.player.position.y-item[0].y)<1.8)
 await park(Vector3(1200,352,-211),Vector3.FORWARD)
 var space=h.get_world_3d().direct_space_state
 var clear_count=0
 for z in range(-295,-130,23):
  var pos=Vector3(1200,399,z)
  c.sync(Vector3(1200,540,z))
  await h.get_tree().physics_frame
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos,pos+Vector3.UP*208,1,[h.player.get_rid()]))
  if not hit:clear_count+=1
  else:print("SHAFT ",hit.position)
 print("OPEN SKY ",clear_count)
 expect14("sky",clear_count==8)
 print("REVIEW ERRORS ",errors)







func verify27(tag,ok):
 print("CHECK27 ",tag," ",ok)
 if not ok:errors+=1
func climate_check():
 var air=c.air
 var pts=[
  [Vector3(188,536,1615),-1,"turn"],[Vector3(720,542,-1180),10,"vista"],
  [Vector3(820,352,-145),4,"rain"],[Vector3(350,682,-1136),11,"snow"],
  [Vector3(-257.,122.,1445.),1,"turn"],[Vector3(1200.,355.,-310.),5,"field"],
  [Vector3(738,152,1120),0,"duct"],[Vector3(-375.,1082.,-1437.),13,"last"],
  [Vector3(-1090.,321.,954.),2,"tower"]]
 var group=c.places[1].get_node("ShorelineFrame")
 var highest=-INF
 for index in group.multimesh.instance_count:
  var bound=group.multimesh.get_instance_transform(index)*group.multimesh.mesh.get_aabb()
  highest=maxf(highest,bound.end.y)
 print("HEIGHT27 ",highest)
 verify27("removed upper structures",not c.places[1].has_node("DischargeTerraces") and highest<16. and group.multimesh.instance_count==101)
 verify27("default",air.preset==1 and air.manual==0)
 var runs=0
 for light in [0,1,2]:
  for weather in [1,2,3,4,5]:
   var stable=true
   var expected=[.77,.039,-.31][light]
   for row in pts:
    c.kind=row[2]
    for k in 96:air.update(.25,row[0],row[1],row[2]=="tower",.7)
    var ok=air.manual==light and air.preset==weather and absf(air.sun_angle-expected)<.0001
    ok=ok and absf(air.az-(-.021 if light==1 else .94))<.0001 and air.prev_glow==0.
    ok=ok and absf(air.rainfall-float(weather==2))<.001 and absf(air.frost-float(weather in [3,5]))<.001 and absf(air.mist-float(weather==4))<.001
    if not ok:print("BAD27 ",row," expected ",light," ",weather," got ",air.report," ",air.az," ",air.sun_angle)
    stable=stable and ok
    runs+=1
   verify27("preset %d light %d"%[weather,light],stable)
   tap(KEY_Y)
  tap(KEY_T)
 print("SAMPLES27 ",runs)
 var initial=air.sun_angle
 for k in 72:air.update(0.25,pts[0][0],-1,false,0.)
 verify27("opt in cycle",air.manual==3 and initial!=air.sun_angle)
 tap(KEY_T)
 verify27("back to day",air.manual==0 and air.preset==1)
 c.kind="vista"
 for k in 100:air.update(0.25,pts[1][0],10,false,0.)
 verify27("ordinary crossing",air.prev_glow==0. and h.slot_weight(pts[1][0])==0.)
 key(KEY_SHIFT,true)
 tap(KEY_T)
 key(KEY_SHIFT,false)
 for k in 100:air.update(0.25,pts[1][0],10,false,0.)
 print("SLIT27 ",air.prev_glow," ",h.slot_weight(pts[1][0])," ",air.frost)
 verify27("preview",air.prev_glow>.99 and h.slot_weight(pts[1][0])>.99)
 for k in 36:air.update(0.25,pts[0][0],-1,false,0.)
 verify27("leave location",air.prev_glow>.99 and air.interlayer())
 tap(KEY_T)
 for k in 96:air.update(0.25,pts[1][0],10,false,0.)
 verify27("end preview",air.manual==0 and air.prev_glow==0.)
 h.city_start(true,true,9)
 c=h.city
 for i in 3:await h.get_tree().physics_frame
 frames(33)
 c.air.update(20.,h.player.position,c.at,false,0.)
 verify27("short trip starts below",c.trip.short_trip and not c.air.interlayer() and c.air.prev_glow==0. and h.player.position.y<506.)
 print("CLIMATE27 ERRORS ",errors)

