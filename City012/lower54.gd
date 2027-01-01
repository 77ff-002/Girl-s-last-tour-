extends RefCounted
# Only original city surfaces participate in physics. The scenery below has no bodies.
# These sparse overrides replace legacy sea cells before building meshes and colliders.
static func read_trim(count):
 var stream=FileAccess.open("res://trim54.citybin",FileAccess.READ)
 if stream.get_32()!=count:
  push_error("Stale island bounds. Rebuild with Tools/trim54.py")
  return {}
 var out={}
 for j in stream.get_32():
  var id=stream.get_32()
  var n=stream.get_32()
  var size=stream.get_32()
  var clipped=stream.get_32()
  var payload=stream.get_buffer(stream.get_32())
  out[id]=[n,size,clipped,payload]
 return out

var mat:ShaderMaterial
var parent:Node3D
func build(h):
 var data=FileAccess.open("res://lower54.citybin",FileAccess.READ)
 mat=ShaderMaterial.new()
 mat.shader=preload("res://art/lower54.gdshader")
 mat.set_shader_parameter("paper",preload("res://art/paper.png"))
 var unit=BoxMesh.new()
 unit.size=Vector3.ONE
 unit.material=mat
 var drum=CylinderMesh.new()
 drum.radial_segments=12
 drum.rings=0
 drum.height=1.
 drum.top_radius=.5
 drum.bottom_radius=.5
 drum.material=mat
 parent=Node3D.new()
 parent.name="LowerCity54"
 h.world.add_child(parent)
 for i in data.get_32():
  var count=data.get_32()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=drum if data.get_32()!=0 else unit
  mm.use_colors=true
  mm.instance_count=count
  mm.buffer=data.get_buffer(64*count).to_float32_array()
  var cell=MultiMeshInstance3D.new()
  cell.multimesh=mm
  cell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  parent.add_child(cell)
 h.style.screen.set_shader_parameter("depth54",1.)

func dispose(h):
 h.style.screen.set_shader_parameter("depth54",0.)
 mat=null
 parent=null

func update(air,haze,glow,horizon):
 mat.set_shader_parameter("mist_col",horizon)
 mat.set_shader_parameter("wash",air.wash)
 mat.set_shader_parameter("climate",Vector4(air.amber,air.night,haze,glow))

