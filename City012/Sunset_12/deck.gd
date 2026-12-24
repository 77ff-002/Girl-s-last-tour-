extends Node3D
var body=StaticBody3D.new()
func part(pos,sz,a=0.0):
 var b=BoxShape3D.new()
 b.size=sz
 var c=CollisionShape3D.new()
 c.shape=b
 body.add_child(c)
 c.position=pos
 c.rotation.x=a
func _ready():
 add_child(body)
 part(Vector3(0,-.5,5),Vector3(50,1,30))
 part(Vector3(0,-10.5,56),Vector3(12,1,16))
 var angle=atan(10./28.)
 part(Vector3(0,-5-.5/cos(angle),34),Vector3(12,1,29.84),angle)
 for s in [-1,1]:
  part(Vector3(s*6.2,0,34),Vector3(.45,26,28))
  part(Vector3(s*3.35,-4.45,34),Vector3(.15,1.15,29.77),angle)
  part(Vector3(s*6.15,-7,56),Vector3(.3,7,16))
  part(Vector3(s*24.8,.65,5),Vector3(.35,1.3,30))
  part(Vector3(s*15.5,.75,20),Vector3(19,1.5,.25))
  part(Vector3(s*5.6,-8.8,49),Vector3(.63,2.4,.66))
 part(Vector3(0,-9,64),Vector3(12,2,.26))
 part(Vector3(0,1,-9.77),Vector3(50,2,.15))
 for m in find_children("*","MeshInstance3D",true,false):
  if m.name.begins_with("Horizon"):
   m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   var mat=StandardMaterial3D.new()
   mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   mat.disable_fog=true
   mat.albedo_color=Color(1,.97,.88) if m.name.ends_with("sun") else Color(.96,.28,.36)
   mat.emission_enabled=true
   mat.emission=mat.albedo_color
   mat.emission_energy_multiplier=6.0 if m.name.ends_with("sun") else .25
   m.material_override=mat
