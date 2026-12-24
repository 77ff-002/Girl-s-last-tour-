extends RefCounted
# All source parts were modelled in Sculta-Pipe and validated before the bake.
# The unit meshes share the road material, so dusk light, wetness and frost still track the city.
func fit(c):
 if "--unfitted16" in OS.get_cmdline_user_args():return
 var f=FileAccess.open("res://ironwork.citybin",FileAccess.READ)
 var catalog=[]
 var names=[]
 var total=0
 var triangles=0
 var root=Node3D.new()
 root.name="Ironwork"
 c.root.add_child(root)
 var plant=StaticBody3D.new()
 plant.name="Plant"
 root.add_child(plant)
 var boxes={
  "collector":[[Vector3(0,1.432,-3),Vector3(44.56,2.86,1.31)]],
  "engine":[[Vector3(0,1.23,0),Vector3(4.14,2.46,1.91)]],
  "receiver":[[Vector3(0,3.13,0),Vector3(2.2,6.26,2.21)],[Vector3(0,.32,0),Vector3(3.54,.68,2.82)]],
  "overpass":[[Vector3(8.22,3.78,0),Vector3(2.8,7.85,1.17)],[Vector3(-8.22,3.78,0),Vector3(2.8,7.85,1.17)],[Vector3(0,8.79,0),Vector3(14.98,2.09,.81)]],
  "returnStack":[[Vector3(0,2.43,1.15),Vector3(4.89,4.89,2.41)],[Vector3(0,8.83,.83),Vector3(4.37,7.78,1.36)]]
 }
 for k in f.get_32():
  var label=f.get_buffer(f.get_32()).get_string_from_utf8()
  var n=f.get_32()
  var stream=f.get_buffer(f.get_32()).decompress(n*20,FileAccess.COMPRESSION_DEFLATE)
  if stream.size()!=n*20:
   push_error("Invalid works geometry "+label)
   return
  var buf=[]
  buf.resize(Mesh.ARRAY_MAX)
  buf[Mesh.ARRAY_VERTEX]=stream.slice(0,n*12).to_vector3_array()
  buf[Mesh.ARRAY_TEX_UV]=stream.slice(n*12).to_vector2_array()
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buf)
  mesh.surface_set_material(0,c.pavement)
  catalog.append(mesh)
  names.append(label)
  triangles+=n/3
 var cells=f.get_32()
 for k in cells:
  var j=f.get_32()
  var layer=f.get_32()
  var n=f.get_32()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=catalog[j]
  mm.instance_count=n
  var raw=f.get_buffer(48*n).to_float32_array()
  mm.buffer=raw
  if boxes.has(names[j]):
   for id in n:
    # Packed rows are also available in headless physics checks.
    var i=id*12
    var tr=Transform3D(Vector3(raw[i],raw[i+4],raw[i+8]),Vector3(raw[i+1],raw[i+5],raw[i+9]),Vector3(raw[i+2],raw[i+6],raw[i+10]),Vector3(raw[i+3],raw[i+7],raw[i+11]))
    for box in boxes[names[j]]:
     var col=CollisionShape3D.new()
     var shape=BoxShape3D.new()
     shape.size=box[1]*tr.basis.get_scale().abs()
     col.shape=shape
     col.transform=Transform3D(tr.basis.orthonormalized(),tr*box[0])
     plant.add_child(col)
  var inst=MultiMeshInstance3D.new()
  inst.multimesh=mm
  inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  inst.visibility_range_end=[82.,189.,423.][layer]+mm.get_aabb().size.length()*.5
  inst.visibility_range_end_margin=11.
  root.add_child(inst)
  total+=n
 if f.get_position()!=f.get_length():push_error("Ironwork stream length mismatch")
 print("SCULTA ",catalog.size()," assemblies / ",triangles," unique triangles / ",total," instances / ",cells," batches / ",plant.get_child_count()," collision solids")


