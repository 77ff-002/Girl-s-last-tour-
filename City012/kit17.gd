extends RefCounted
# One mesh per moving assembly, with the paint type stored in vertex alpha.
static var library={}
static var light_state=Vector3.ZERO
static var sun_dir=Vector3.UP
static var materials=[]
static func load_parts():
 if not library.is_empty():return
 read_pack("res://cast17.citybin")
 read_pack("res://kanazawa41.citybin")
static func read_pack(path):
 var f=FileAccess.open(path,FileAccess.READ)
 var ink=ShaderMaterial.new()
 ink.shader=preload("res://art/ink17.gdshader")
 for k in f.get_32():
  var key=f.get_buffer(f.get_32()).get_string_from_utf8()
  var count=f.get_32()
  var size=f.get_32()
  var dat=f.get_buffer(f.get_32()).decompress(count*28+size*4,FileAccess.COMPRESSION_DEFLATE)
  var stream=dat.slice(0,count*24).to_float32_array()
  var verts=PackedVector3Array()
  var normals=PackedVector3Array()
  var colors=PackedColorArray()
  verts.resize(count)
  normals.resize(count)
  colors.resize(count)
  for i in count:
   var a=i*6
   var j=count*24+i*4
   verts[i]=Vector3(stream[a],stream[a+1],stream[a+2])
   normals[i]=Vector3(stream[a+3],stream[a+4],stream[a+5])
   colors[i]=Color8(dat[j],dat[j+1],dat[j+2],dat[j+3])
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=verts
  arrays[Mesh.ARRAY_NORMAL]=normals
  arrays[Mesh.ARRAY_COLOR]=colors
  arrays[Mesh.ARRAY_INDEX]=dat.slice(count*28).to_int32_array()
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://art/cast17.gdshader")
  if key not in ["link","mainspring"]:mat.next_pass=ink
  mesh.surface_set_material(0,mat)
  library[key]=mesh
  if key=="y_coat" or key=="c_coat":split_seat(key,arrays,mat)
  elif key=="baggage":split_baggage(arrays,mat)
  materials.append(mat)
 print("CAST17 ",library.size()," Sculta meshes")

# Split the Sculta Type 38 rifle (v[6904..7279]) cleanly off the Kettenkrad baggage rack
# so Yuuri can physically remove it from the vehicle and hold the exact same model in her hands!
static func split_baggage(arrays,mat):
 const SPLIT_V=6904
 var idx:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
 var pack_idx=PackedInt32Array()
 var rack_idx=PackedInt32Array()
 for j in range(0,idx.size(),3):
  var a=idx[j]
  var b=idx[j+1]
  var c=idx[j+2]
  if a>=SPLIT_V and b>=SPLIT_V and c>=SPLIT_V:
   rack_idx.append(a);rack_idx.append(b);rack_idx.append(c)
  else:
   pack_idx.append(a);pack_idx.append(b);pack_idx.append(c)
 var pack_arr=arrays.duplicate()
 pack_arr[Mesh.ARRAY_INDEX]=pack_idx
 var pack_mesh=ArrayMesh.new()
 pack_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,pack_arr)
 pack_mesh.surface_set_material(0,mat)
 library["baggage"]=pack_mesh
 var rack_arr=arrays.duplicate()
 rack_arr[Mesh.ARRAY_INDEX]=rack_idx
 var rack_mesh=ArrayMesh.new()
 rack_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,rack_arr)
 rack_mesh.surface_set_material(0,mat)
 library["rifle_rack"]=rack_mesh
 # Build hand-space Type 38 rifle mesh: trigger/grip at (0,0,0), barrel along +Z (muzzle ~+0.87m), top sights along +Y!
 var src_v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
 var src_n:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
 var pivot=Vector3(-.454,.88,-1.21)
 var fwd_src=Vector3(0.,.9980,.0632).normalized()
 var up_src=Vector3(0.,-.0632,.9980).normalized()
 var left_src=up_src.cross(fwd_src).normalized()
 var rot=Basis(left_src,up_src,fwd_src).transposed()
 var hv=PackedVector3Array()
 var hn=PackedVector3Array()
 hv.resize(src_v.size())
 hn.resize(src_n.size())
 for i in src_v.size():
  hv[i]=rot*(src_v[i]-pivot)
  hn[i]=(rot*src_n[i]).normalized()
 var hand_arr=arrays.duplicate()
 hand_arr[Mesh.ARRAY_VERTEX]=hv
 hand_arr[Mesh.ARRAY_NORMAL]=hn
 hand_arr[Mesh.ARRAY_INDEX]=rack_idx
 var hand_mesh=ArrayMesh.new()
 hand_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,hand_arr)
 hand_mesh.surface_set_material(0,mat)
 library["rifle_hand"]=hand_mesh
# The seated Sculta export stores separate watertight pieces in order.
# Keep the original triangle lists for the shelter and split only the bike rig.
static func split_seat(key,arrays,mat):
 var y=key=="y_coat"
 var prefix="y_" if y else "c_"
 var parts={"upper_seat":[[0,5161 if y else 2049]]}
 if y:
  parts.lap=[[5161,5275],[5536,6022],[6846,6960],[7221,7707]]
  parts.left=[[5275,5536],[6022,6846]]
  parts.right=[[6960,7221],[7707,8531]]
 else:parts.lap=[[2049,5107]]
 var idx=arrays[Mesh.ARRAY_INDEX]
 for part in parts:
  var chosen=PackedInt32Array()
  for span in parts[part]:
   for j in range(0,idx.size(),3):
    if idx[j]>=span[0] and idx[j]<span[1]:
     chosen.append(idx[j])
     chosen.append(idx[j+1])
     chosen.append(idx[j+2])
  var copy=arrays.duplicate()
  copy[Mesh.ARRAY_INDEX]=chosen
  var group=ArrayMesh.new()
  group.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,copy)
  group.surface_set_material(0,mat)
  library[prefix+part]=group
static func node(parent,p=Vector3.ZERO,label=""):
 var n=Node3D.new()
 if label!="":n.name=label
 if parent!=null:parent.add_child(n)
 n.position=p
 return n
static func mount(parent,key,p=Vector3.ZERO):
 load_parts()
 var child=MeshInstance3D.new()
 child.name=key
 child.mesh=library[key]
 parent.add_child(child)
 child.position=p
 child.visibility_range_end=96.
 return child
static func lighting(mood,dir,lamp,frost=0.):
 light_state=mood
 sun_dir=dir
 for mat in materials:
  mat.set_shader_parameter("day",mood)
  mat.set_shader_parameter("frost",frost)
  mat.set_shader_parameter("light_dir",dir)
  mat.set_shader_parameter("lamp_power",float(lamp))

static func instantiate():
 var rig=node(null,Vector3.ZERO,"Kettenkrad")
 mount(rig,"chassis")
 mount(rig,"baggage")
 var bike_rifle=mount(rig,"rifle_rack")
 bike_rifle.name="BikeRifle"
 var fork=node(rig,Vector3(0,1.08,.970),"Fork")
 mount(fork,"fork")
 mount(node(fork,Vector3.ZERO,"Slider"),"slider")
 mount(node(fork,Vector3(0,-.755,.345),"Wheel"),"tyre")
 mount(node(fork,Vector3.ZERO,"Spring"),"mainspring")
 for k in 2:
  var p=["Port","Starboard"][k]
  var s=1. if k else -1.
  mount(node(rig,Vector3.ZERO,p+"Shoe"),"link")
  for j in 6:
   var holder=node(rig,Vector3(.523*s,.309,.697-.325*j),p+"Roller"+str(j))
   var wheel=mount(holder,["drive","spider","dish","spider","dish","idler"][j])
   if k==0:wheel.rotation.y=PI
 return rig
