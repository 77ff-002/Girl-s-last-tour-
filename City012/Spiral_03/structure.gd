extends Node3D
## Static collision uses the structural meshes only. Install before entering the zone.
func _ready() -> void:
 for part in find_children("*", "MeshInstance3D", true, false):
  var n := str(part.name)
  if n.begins_with("08_") or n.ends_with("_stain") or n.ends_with("_lamp"):
   continue
  if n.begins_with("05_") and n.ends_with("_slab"):
   continue
  part.create_trimesh_collision()
