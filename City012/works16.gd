extends RefCounted
# All source parts were modelled in Sculta-Pipe and validated before the bake.
# The unit meshes share the road material, so dusk light, wetness and frost still track the city.
func fit(c):
 if "--unfitted16" in OS.get_cmdline_user_args():return
 _assemble(c,"ironwork","Ironwork")
 if not "--bare" in OS.get_cmdline_user_args():_assemble(c,"field33","WarField")
 _assemble(c,"rooms34","UndergroundAndPlant")
 preload("res://enclosures35.gd").new().build(c)
func _assemble(c,key,label_root):
 var f=FileAccess.open("res://"+key+".citybin",FileAccess.READ)
 if not f:
  push_error("Missing assembly "+key)
  return
 var catalog=[]
 var names=[]
 var total=0
 var triangles=0
 var root=Node3D.new()
 root.name=label_root
 c.root.add_child(root)
 var plant=StaticBody3D.new()
 plant.name="Plant"
 root.add_child(plant)
 var by_catalog={
 "rooms34":{
  "locker":[[Vector3(0,.98,0),Vector3(2.72,1.96,.76)]],
  "receiver34":[[Vector3(0,4.4,0),Vector3(18.,4.86,4.85)]],
  "riser":[[Vector3(0,2.04,0),Vector3(1.87,4.1,.54)]],
  "stanchion":[[Vector3(0,4,0),Vector3(.94,8,.85)]],
  "catwalk":[[Vector3(0,.52,0),Vector3(2.62,1.05,.16)]],
 },
 "field33":{
  "mast":[[Vector3(-.33,1.48,0),Vector3(1.25,3.,.54)]],
  "ribs":[[Vector3(-1,.36,0),Vector3(4.65,.73,1.95)]],
  "reel":[[Vector3(0,.57,0),Vector3(1.2,1.14,1.1)]],
  "hull":[[Vector3(0,.81,0),Vector3(5.94,1.62,3.63)],[Vector3(.45,2.12,0),Vector3(2.42,1.04,2.34)]],
  "cross":[[Vector3(0,.71,0),Vector3(1.36,1.4,1.12)]],
  "lattice":[[Vector3(-1,2,0),Vector3(.76,4,1.05)],[Vector3(1.25,2,0),Vector3(.76,4,1.05)]],
  "radial":[[Vector3(0,1.27,-.33),Vector3(2.16,2.17,1.83)]],
  "pallet":[[Vector3(0,.61,0),Vector3(3.2,1.22,1.28)],[Vector3(-.61,1.54,0),Vector3(1.56,.64,1.24)]],
  "bowser":[[Vector3(0,1.21,0),Vector3(6.1,2.42,2.05)]],
 },
 "ironwork":{
  "collector":[[Vector3(0,1.432,-3),Vector3(44.56,2.86,1.31)]],
  "engine":[[Vector3(0,1.23,0),Vector3(4.14,2.46,1.91)]],
  "receiver":[[Vector3(0,3.13,0),Vector3(2.2,6.26,2.21)],[Vector3(0,.32,0),Vector3(3.54,.68,2.82)]],
  "overpass":[[Vector3(8.22,3.78,0),Vector3(2.8,7.85,1.17)],[Vector3(-8.22,3.78,0),Vector3(2.8,7.85,1.17)],[Vector3(0,8.79,0),Vector3(14.98,2.09,.81)]],
  "returnStack":[[Vector3(0,2.43,1.15),Vector3(4.89,4.89,2.41)],[Vector3(0,8.83,.83),Vector3(4.37,7.78,1.36)]]
 }
 }
 var boxes=by_catalog[key]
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
  if key=="ironwork":
   for correction in c.layout.grading.fixtures.get(str(k),[]):
    raw[int(correction[0])]+=correction[1]
  if key=="ironwork" and k in [665,1744,3505,4229,7083]:
   var court=PackedFloat32Array()
   for id in n:
    var off=id*12
    var x=raw[off+3]
    var z=raw[off+11]
    if x> -1157. and x< -1115. and z>879. and z<943.:
     if names[j] in ["girder","loom"]:continue
     if names[j] in ["valve","rib"]:
      raw[off+3]=-1156.
      raw[off+7]-=1.25
     if names[j]=="riser":
      raw[off+7]=176.
      raw[off+5]*=(349.-176.)/(349.-1.5)
    court.append_array(raw.slice(off,off+12))
   raw=court
   n=raw.size()/12
   if not n:continue
   mm.instance_count=n
  # The EP10 inclined machine replaces only the two pumps and fittings on the old blind shutter.
  if key=="ironwork" and names[j] in ["riser","pump","shoe","panel","girder"]:
   var keep=PackedFloat32Array()
   for id in n:
    var off=id*12
    if absf(raw[off+3]-709.3)<.55 and absf(raw[off+11]+1180.)<9.2 and absf(raw[off+7]-546.)<7.:continue
    # Three old road supports extend 185 m from the deck below. Terminate
    # them beneath the new pit rather than through the carrier.
    if absf(raw[off+3]-720.)<.15 and absf(raw[off+11]+1180.)<8.96:
     if names[j]=="riser" and absf(raw[off+7]-351.5)<.02:
      raw[off+5]*=(498.65-351.5)/185.56
     if names[j]=="girder" and absf(raw[off+7]-537.6)<.1:continue
    keep.append_array(raw.slice(off,off+12))
   raw=keep
   n=raw.size()/12
   if n==0:continue
   mm.instance_count=n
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
  if key=="field33":inst.visibility_range_end=0.
  inst.visibility_range_end_margin=11.
  root.add_child(inst)
  total+=n
 if f.get_position()!=f.get_length():push_error("Ironwork stream length mismatch")
 print("SCULTA ",catalog.size()," assemblies / ",triangles," unique triangles / ",total," instances / ",cells," batches / ",plant.get_child_count()," collision solids")


