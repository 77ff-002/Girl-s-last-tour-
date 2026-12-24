extends SceneTree
var checks=0
var faults=0
var space
func _initialize():
 call_deferred("check")
func pt(t,r):
 return Vector3(cos(t*TAU/120)*r,t*460.0/3840,-sin(t*TAU/120)*r)
func probe(t,r,expected=true):
 var a=pt(t,r)
 var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(a+Vector3.UP*.55,a-Vector3.UP*.35))
 checks+=1
 if (not h.is_empty())!=expected:
  faults+=1
  if faults<6:print(t," ",r," ",h)
func check():
 var a=load("res://spiral/Spiral.tscn").instantiate()
 root.add_child(a)
 await physics_frame
 await physics_frame
 space=root.world_3d.direct_space_state
 var count=0
 var meshes=a.find_children("*","MeshInstance3D",true,false)
 for item in meshes:
  for j in item.mesh.get_surface_count():count+=item.mesh.surface_get_array_index_len(j)/3
 print("Meshes ",meshes.size()," triangles ",count," Bodies ",a.find_children("*","StaticBody3D",true,false).size())
 for i in range(2,3843):
  probe(i+.5,23.43 if i>=1903 and i<=1942 else 15.6)
 for t in [2.5,1902.5,1942.5,3842.5]:
  for j in range(121 if t<5 or t>3800 else 33):probe(t,15.6+j*.25)
  var q=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(t,16)+Vector3.UP*1.5,pt(t,23.4)+Vector3.UP*1.5))
  print("door ",t," open ",q.is_empty())
 for i in range(1907,1938):probe(i+.5,15.6,false)
 print("probes ",checks," errors ",faults)
 a.free()
 quit()
