extends Node3D
func _ready() -> void:
 for part in find_children("*", "MeshInstance3D", true, false):
  var n := str(part.name)
  if n.begins_with("10_") or n.ends_with("_stain") or n.ends_with("_salt") or n.ends_with("_lamp"):
   continue
  if n.begins_with("08_") and n.ends_with("_glass"):
   continue
  part.create_trimesh_collision()
