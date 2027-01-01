extends RefCounted
# Immutable half-metre survey tiles. Tracks deform their vertices, never their bounds.
const WIDTH=48
const SIDE=96
var root:Node3D
var material:ShaderMaterial
var contacts={}
func build(h,marks):
 var f=FileAccess.open("res://drifts59.citybin",FileAccess.READ)
 if not f or f.get_32()!=59:
  push_error("Invalid fixed snow survey")
  return
 root=Node3D.new()
 root.name="FixedSnow"
 h.world.add_child(root)
 material=ShaderMaterial.new()
 material.shader=preload("res://art/drifts59.gdshader")
 material.set_shader_parameter("paper",preload("res://art/paper.png"))
 marks.link(material)
 for i in f.get_32():
  var id=Vector2i(f.get_32(),f.get_32())
  var n=f.get_32()
  var k=f.get_32()
  var size=f.get_32()
  var data=f.get_buffer(f.get_32()).decompress(size,FileAccess.COMPRESSION_DEFLATE)
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=data.slice(0,12*n).to_vector3_array()
  arrays[Mesh.ARRAY_TEX_UV]=data.slice(12*n,20*n).to_vector2_array()
  var end=20*n+4*k
  arrays[Mesh.ARRAY_INDEX]=data.slice(20*n,end).to_int32_array()
  contacts[id]=data.slice(end)
  var piece=MeshInstance3D.new()
  piece.mesh=ArrayMesh.new()
  piece.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  piece.material_override=material
  piece.extra_cull_margin=.55
  piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  root.add_child(piece)

# Height gate excludes other floors at identical map coordinates.
func depth_at(p:Vector3)->float:
 var x=roundi(p.x*2.)
 var z=roundi(p.z*2.)
 var u=posmod(x,SIDE)
 var v=posmod(z,SIDE)
 var id=Vector2i((x-u)>>1,(z-v)>>1)
 if not contacts.has(id):return 0.
 var a:PackedByteArray=contacts[id]
 var offset=(v*SIDE+u)*4
 if absf(p.y-.05*a.decode_u16(offset))>.58:return 0.
 return .001*a.decode_u16(offset+2)

