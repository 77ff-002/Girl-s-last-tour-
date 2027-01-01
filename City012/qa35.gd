extends RefCounted
func run(h):
 h.set_physics_process(false)
 h.set_process(false)
 h.ui.visible=false
 h.story.chapter.snap_to_daytime()
 h.city.air.set_light(0)
 h.city.air.set_weather(0)
 var out=OS.get_executable_path().get_base_dir()+"/../Preview/"
 var shots=[
  [463,161,1148,482,156,1153],
  [472,208,1211,512,155,1157],
  [502,155.8,1165,480,155,1153],
  [485,155.1,1156,454,154,1134],
  [-249,183,1161,-272,154,1210],
  [-272,154.5,1176,-272,155,1207],
  [-272.2,153.69,1205,-269,153,1209],
  [-268,156,1236,-272,155,1210],
  [536,211,1199,547,155,1141],
  [459,163,1134,483,157,1152]]
 for i in shots.size():
  var a=shots[i]
  var pt=Vector3(a[3],a[4],a[5])
  var eye=Vector3(a[0],a[1],a[2])
  h.city.sync(pt)
  h.city.kind="pipe" if i==2 or i==3 else "bank"
  for j in 3:await h.get_tree().physics_frame
  for j in 12:h.city.air.update(.5,eye,1,false,0.)
  h.cam.global_position=eye
  h.cam.look_at(pt)
  h.cam.fov=59
  for j in 4:await h.get_tree().process_frame
  await RenderingServer.frame_post_draw
  var tag="old" if "--prior35" in OS.get_cmdline_user_args() else "new"
  h.get_viewport().get_texture().get_image().save_png(out+"site35_"+tag+str(i)+".png")
 h.leave()

# Probe the actual physics world. Keep the centre path clear across both doorways.
func verify(h):
 var space=h.get_world_3d().direct_space_state
 var hall=h.city.root.get_node("PassageAndBoilerHouse/HeatExchangeHall").get_child(0)
 var roof=true
 var sides=true
 var clear_lane=true
 var p=Vector3(-272.,154.6,1209.)
 var excluded=[h.player.get_rid()]
 for z in [-15.,0.,15.]:
  var mid=p+Vector3.BACK*z
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(mid,mid+Vector3.UP*10.,1,excluded))
  roof=roof and hit.get("collider")==hall
  for s in [-1,1]:
   var from=mid+Vector3(s*10.5,1.,0.)
   hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(from,from+Vector3.RIGHT*s*4.,1,excluded))
   sides=sides and hit.get("collider")==hall
 for x in [-1.,0.,1.]:
  var a=p+Vector3.RIGHT*x
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(a-Vector3.BACK*22.,a+Vector3.BACK*22.,1,excluded))
  if not hit.is_empty():
   clear_lane=false
   print("SITES35 obstruction ",hit.position," ",hit.collider.get_path())
 var sheltered=h.city.air.blizzard>.1 and h.style.screen.get_shader_parameter("blizzard")<.001
 print("SITES35 roof=",roof," walls=",sides," clear=",clear_lane," sheltered=",sheltered)
 return roof and sides and clear_lane and sheltered
