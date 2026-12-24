extends RefCounted
func run(h):
 h.city_start(true)
 var c=h.city
 h.set_physics_process(false)
 h.ui.visible=false
 h.set_style(false)
 for row in [["span",Vector3(867,541.6,-1180),Vector3(1110,543,-1180),1,-1],["pier",Vector3(766,541.7,-1183),Vector3(1100,544,-1178),1,-1],["sun",Vector3(720,541.56,-1180),Vector3(1050,548,-1180),1,-1],["exit",Vector3(620,545,-1180),Vector3(730,541,-1178),1,-1],["road",Vector3(676,545,-1180),Vector3(786,542,-1151),1,-1],["below",Vector3(731,542,-1172),Vector3(774,520,-1110),1,-1],["drive",Vector3(711,543,-1180),Vector3(780,535,-1180),1,-1]]:
  h.bike.position=Vector3(718,540.04,-1180) if row[0]=="drive" else Vector3(727,540.04,-1176.7)
  if row[0] in ["span","pier"]:h.bike.position=Vector3(row[1].x+6,540.04,row[1].z+3.5)
  h.bike.rotation=Vector3(0,PI/2,0)
  h.cam.position=row[1]
  h.cam.look_at(row[2])
  h.cam.fov=66
  c.sync(row[1])
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  c.air.manual=row[4]
  c.air.preset=row[3]
  for j in 18:c.air.update(1.,row[1],-1,false,0.)
  for j in (68 if row[3] in [2,3] else 7):await h.get_tree().process_frame
  await RenderingServer.frame_post_draw
  print(row[0]," ",c.air.report," ",c.air.wet," ",c.air.frost)
  h.get_viewport().get_texture().get_image().save_png(OS.get_executable_path().get_base_dir()+"/../Preview/"+row[0]+".png")
 h.leave()

func roads(h):
 h.city_start(true)
 h.set_physics_process(false)
 var c=h.city
 var space=h.get_world_3d().direct_space_state
 var query=PhysicsShapeQueryParameters3D.new()
 query.shape=BoxShape3D.new()
 query.shape.size=Vector3(2.6,2.45,2.6)
 query.exclude=[h.player.get_rid()]
 var faults=0
 var count=0
 for e in (c.edges if DisplayServer.get_name()=="headless" else []):
  var a=c.vertices[e[0]]
  var b=c.vertices[e[1]]
  var n=ceili(a.distance_to(b)/2.)
  var errors=0
  for j in n+1:
   var p=a.lerp(b,float(j)/n)
   if p.distance_to(c.last_center)>23:
    c.sync(p)
    await h.get_tree().physics_frame
    await h.get_tree().physics_frame
   var cast=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.55,p-Vector3.UP*.55,1,[h.player.get_rid()]))
   query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.77)
   var check=space.intersect_shape(query,1)
   count+=1
   if not cast or check:
    if errors==0:print("BLOCK ",e," at ",p," ",check[0].collider.get_path() if check else "no floor")
    errors+=1
  faults+=errors
 for x in range(720,932,2):
  var pos=Vector3(x,540,-1180)
  if pos.distance_to(c.last_center)>20:
   c.sync(pos)
   await h.get_tree().physics_frame
   await h.get_tree().physics_frame
  for side in [-4,0,4]:
   var p=pos+Vector3(0,0,side)
   query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.77)
   if not space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.55,p-Vector3.UP*.55,1,[h.player.get_rid()])) or space.intersect_shape(query,1):
    print("SPAN BLOCK ",p)
    faults+=1
 print("ROAD ",count," errors ",faults)
 for pair in c.net.exits:
  var pos=c.pt(pair[0])
  var side=c.pt(pair[1])
  c.sync(pos+side*15.)
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  for j in range(6,34):
   var p=pos+side*j-Vector3.UP*clampf((j-7.)/9.,0.,2.)
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.55,p-Vector3.UP*.55,1,[h.player.get_rid()]))
   query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.77)
   if not hit or space.intersect_shape(query,1):
    print("EXIT BAD ",pair," ",j)
    break

 print("EXITS ",c.net.exits.size())
 var path=c.graph.get_point_path(c.gates[0],c.gates[3])
 print("TRANSFER ",path.has(c.lower)," ",path.has(c.upper_port))
 c.graph.disconnect_points(c.vertex(c.lower),c.vertex(c.upper_port))
 print("BYPASS ",c.graph.get_point_path(c.gates[0],c.gates[3]).size())
 c.graph.connect_points(c.vertex(c.lower),c.vertex(c.upper_port))
 for i in range(14):
  var p=c.vertices[c.gates[i]]
  h.checkpoint=p
  h.reset()
  c.sync(p)
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  for j in 25:h._physics_process(.01667)
  print("SITE ",i," ",h.player.is_on_floor())
 h.leave()

var h
var c
func start(p,d):
 h.checkpoint=p
 h.last_yaw=atan2(-d.x,-d.z)
 h.reset()
 c.sync(p)
 await h.get_tree().physics_frame
 await h.get_tree().physics_frame
 for j in 24:h._physics_process(1./60)
func key(k,down):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=down
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func drive(game):
 Engine.physics_ticks_per_second=20
 h=game
 h.city_start(true)
 h.set_physics_process(false)
 c=h.city
 var errors=0
 key(KEY_SHIFT,true)
 key(KEY_W,true)
 for e in ([] if "--lift" in OS.get_cmdline_user_args() else c.edges):
  var a=c.vertices[e[0]]
  var b=c.vertices[e[1]]
  var d=(b-a).normalized()
  await start(a+d*1.1,d)
  var last=a
  var stopped=0
  var ok=false
  for j in range(ceili(a.distance_to(b)*2.3)+200):
   h._physics_process(.05)
   var p=h.player.position
   if (p-b).dot(d)>-1.75:ok=true;break
   if last.distance_to(p)<.01:stopped+=1
   else:stopped=0
   if stopped>28 or p.distance_to(Geometry3D.get_closest_point_to_segment(p,a,b))>4:break
   last=p
  if not ok:errors+=1;print("STUCK ",e," ",a," -> ",b," at ",h.player.position)
  else:print("OK ",e)
 for i in [0,1,2,3,4,5,6,7,8,9,10,11,12]:
  var w=c.places[i]
  var p=c.vertices[c.gates[i]]
  var d=Vector3.FORWARD.rotated(Vector3.UP,w.rotation.y+w.facing)
  if i==0:d=-d
  await start(p,d)
  for j in 95:h._physics_process(.05)
  print("APPROACH ",i," ",(h.player.position-p).dot(d)," ",h.player.is_on_floor())
 key(KEY_W,false)
 key(KEY_SHIFT,false)
 await start(c.lower_route[0],Vector3.LEFT)
 key(KEY_W,true)
 var path=c.lower_route.slice(1,c.lower_route.size()-4)
 for j in range(1,13):
  var angle=j*PI/24.
  path.append(Vector3(-1110-26*sin(angle),152,940+26*cos(angle)))
 path.append(Vector3(-1136,152,889))
 for target in path:
  for step in 950:
   var delta=target-h.player.position
   delta.y=0
   if delta.length()<.53:break
   h.player.rotation.y=atan2(-delta.x,-delta.z)
   h._physics_process(.05)
   if step==949:print("BLOCKED ",target," ",h.player.position);errors+=1
 key(KEY_W,false)
 print("FROM RAVINE ",h.player.position," dock ",c.near_lift)
 if not c.near_lift:errors+=1

 c.handle(KEY_F)
 for j in 630:h._physics_process(.05)
 if h.player.position.distance_to(c.upper_port)>2:errors+=1
 print("UP ",h.player.position," ",h.player.is_on_floor())
 key(KEY_W,true)
 for j in 65:h._physics_process(.05)
 key(KEY_W,false)
 print("EXIT LIFT ",h.player.position," ",h.player.is_on_floor())
 await start(c.upper_port+Vector3(0,0,5),Vector3.FORWARD)
 c.handle(KEY_F)
 for j in 630:h._physics_process(.05)
 if h.player.position.distance_to(c.lower)>2:errors+=1
 print("LIFT ",not c.lifting," ",h.player.position," ",h.player.is_on_floor())
 print("END errors ",errors)
 h.leave()
