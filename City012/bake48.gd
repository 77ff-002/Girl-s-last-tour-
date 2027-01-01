extends RefCounted
# Offline only. Export transformed geometry after the same cutouts, splices and
# instancing used by the playable build. Do not make a second city loader.
var file
var total=0
func emit(mesh,tr):
 if not mesh:return
 for surface in mesh.get_surface_count():
  if mesh.surface_get_primitive_type(surface)!=Mesh.PRIMITIVE_TRIANGLES:continue
  var a=mesh.surface_get_arrays(surface)
  var v=a[Mesh.ARRAY_VERTEX]
  if v==null or v.size()<3:continue
  var idx=a[Mesh.ARRAY_INDEX]
  var uv=a[Mesh.ARRAY_TEX_UV]
  var use_uv=uv!=null and uv.size()==v.size() and uv[0].x>256.
  file.store_32(v.size())
  file.store_32(idx.size() if idx!=null else 0)
  file.store_32(int(use_uv))
  file.store_buffer((tr*v).to_byte_array())
  if idx!=null:file.store_buffer(idx.to_byte_array())
  if use_uv:file.store_buffer(uv.to_byte_array())
  total+=v.size()
func run(h):
 h.set_physics_process(false)
 h.city_start(true)
 var dest=OS.get_executable_path().get_base_dir()+"/../Study/Ep48/"
 DirAccess.make_dir_recursive_absolute(dest)
 file=FileAccess.open(dest+"scene.bin",FileAccess.WRITE)
 for item in h.world.find_children("*","MeshInstance3D",true,false):
  if h.bike.is_ancestor_of(item) or not item.is_visible_in_tree():continue
  if item.get_aabb().size.length()<1.8:continue
  emit(item.mesh,item.global_transform)
 for item in h.world.find_children("*","MultiMeshInstance3D",true,false):
  var mm=item.multimesh
  if not item.is_visible_in_tree() or not mm or not mm.mesh or mm.mesh.get_aabb().size.length()<2.2:continue
  for j in mm.instance_count:emit(mm.mesh,item.global_transform*mm.get_instance_transform(j))
 file.close()
 # Include approaches that extend beyond the district platform polygon.
 var roads={}
 for p in h.city.vertices:
  var id=h.city.data.layers[h.city.cartography.survey.layer_at(p.y)].id
  if not roads.has(id):roads[id]=[]
  roads[id].append([p.x,p.z])
 file=FileAccess.open(dest+"roads.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(roads))
 file.close()
 print("ATLAS48 vertices ",total)
 h.leave()
