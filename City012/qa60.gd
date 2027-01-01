extends RefCounted
const EYE=Vector3(-237.47,143.1,1439.02)
const HIT=Vector3(-240.69,120.11,1420.28)
func run(h):
 h.set_physics_process(false)
 h.city_start(true)
 var c=h.city
 h.ui.visible=false
 var w=c.places[1]
 var f=preload("res://qa41.gd").new()
 f.h=h
 var folder=OS.get_executable_path().get_base_dir()+"/../Study/Clip60/"
 if not h.silent_test:DirAccess.make_dir_recursive_absolute(folder)
 f.output=folder
 c.sync(HIT,false,true)
 for i in 4:await h.get_tree().physics_frame
 print("DAM60 ",w.position," local ",w.to_local(HIT))
 var ray=PhysicsRayQueryParameters3D.create(EYE,EYE+(HIT-EYE)*2,1,[h.player.get_rid()])
 var space=h.get_world_3d().direct_space_state
 var probe=space.intersect_ray(ray)
 var ok=not probe.is_empty() and probe.position.distance_to(HIT)<.03 and w.dam_water.is_in_water(probe.position)
 print("CHECK60 basin floor and wading ",ok)
 # The backdrop has no colliders, so a physics ray alone misses the defect.
 var clear=AABB(w.position+Vector3(-185,-1.3,-18),Vector3(370,33.3,136))
 var intrusions=0
 var count=0
 # In headless mode MultiMesh transforms can read back as identity.
 # Read the actual packed rows (3 x 4 transform, 4 colour values).
 var data=FileAccess.open("res://lower54.citybin",FileAccess.READ)
 var unit=AABB(-Vector3.ONE*.5,Vector3.ONE)
 for cell in data.get_32():
  var n=data.get_32()
  data.get_32()
  var rows=data.get_buffer(64*n).to_float32_array()
  for j in range(0,rows.size(),16):
   var tr=Transform3D(Vector3(rows[j],rows[j+4],rows[j+8]),Vector3(rows[j+1],rows[j+5],rows[j+9]),Vector3(rows[j+2],rows[j+6],rows[j+10]),Vector3(rows[j+3],rows[j+7],rows[j+11]))
   count+=1
   if (tr*unit).intersects(clear):intrusions+=1
 print("CHECK60 lower city intrusions ",intrusions," / ",count)
 ok=ok and count>0 and intrusions==0
 var steps=0
 for j in range(1,54):
  var stair=w.to_global(Vector3(150,31.6-31.89*j/54.,-17+j))
  var down=PhysicsRayQueryParameters3D.create(stair+Vector3.UP,stair-Vector3.UP,1,[h.player.get_rid()])
  var floor_hit=space.intersect_ray(down)
  if not floor_hit.is_empty() and floor_hit.position.distance_to(stair)<.1:steps+=1
 print("CHECK60 steel stair samples ",steps," / 53")
 ok=ok and steps==53
 print("CLIP60 ERRORS ",0 if ok else 1)
 if not ok:push_error("Spillway clearance or footing regression")
 c.air.set_light(0)
 c.air.set_weather(1)
 for i in 3:c.air.update(12.,EYE,-1,false,0.)
 for row in [["aim",EYE,HIT,65.],["wide",Vector3(-208,168,1458),Vector3(-253,132,1414),67.],["low",Vector3(-241,122,1432),Vector3(-241,122,1416),72.],["side",Vector3(-266,135,1429),Vector3(-240,126,1420),61.],["deck",Vector3(-245,158,1394),Vector3(-246,135,1418),65.]]:
  await f.shot(row[0],row[1],row[2],row[3])
 h.leave()
