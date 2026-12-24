extends SceneTree
var h
var c
func _initialize():call_deferred("run")
func shot(n,ui=false):
 if DisplayServer.get_name()=="headless":return
 h.ui.visible=ui
 for j in 4:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../City08_Preview/"+n+".png"))
 h.ui.visible=true
func run():
 h=load("res://Main.tscn").instantiate()
 root.add_child(h)
 h.silent_test=true
 h.set_style(false)
 h.city_start(true)
 c=h.city
 for j in 36:await physics_frame
 print("START ",h.player.position," ",h.player.is_on_floor())
 await shot("start",true)
 c.atlas()
 await shot("map",true)
 h.field()
 var before=h.player.position
 c.select_goal(3)
 print("NAV ",c.nav.size()," unchanged ",before==h.player.position)
 h.set_physics_process(false)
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
    await physics_frame
    await physics_frame
   var cast=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.55,p-Vector3.UP*.55,1,[h.player.get_rid()]))
   query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.77)
   var check=space.intersect_shape(query,1)
   count+=1
   if not cast or check:
    if errors==0:print("BLOCK ",e," at ",p," ",check[0].collider.get_path() if check else "no floor")
    errors+=1
  faults+=errors
 print("ROAD ",count," errors ",faults)
 for pair in c.net.exits:
  var pos=c.pt(pair[0])
  var side=c.pt(pair[1])
  c.sync(pos+side*15.)
  await physics_frame
  await physics_frame
  for j in range(6,34):
   var p=pos+side*j-Vector3.UP*clampf((j-7.)/9.,0.,2.)
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.55,p-Vector3.UP*.55,1,[h.player.get_rid()]))
   query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.77)
   if not hit or space.intersect_shape(query,1):
    print("EXIT BAD ",pair," ",j)
    break
 for i in 13:
  var w=c.places[i]
  var p=c.vertices[c.gates[i]]
  h.checkpoint=p
  h.last_yaw=w.rotation.y+w.facing
  c.sync(p)
  await physics_frame
  await physics_frame
  h.reset()
  for j in 32:h._physics_process(.01667)
  print("GATE ",i," ",h.player.position," ",h.player.is_on_floor())
  await shot("gate"+str(i))
  var eye=w.to_global(w.spawn+Vector3.UP*1.8)
  h.cam.position=eye
  h.cam.look_at(w.to_global(w.points[0][0])+Vector3.UP*1.5)
  await shot("walk"+str(i))
  h.cam.position=w.to_global(Vector3(74,66,114))
  h.cam.look_at(w.position+Vector3.UP*5)
  await shot("site"+str(i))
 print("END")
 for a in h.audio.values():a.stop()
 await create_timer(.25).timeout
 h.free()
 await process_frame
 quit()


