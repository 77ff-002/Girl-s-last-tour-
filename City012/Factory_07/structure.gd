extends Node3D

func _ready() -> void:
 for part in find_children("*", "MeshInstance3D", true, false):
  var n := str(part.name)
  if n.begins_with("04_Orbits") or n.begins_with("03_LiveTank") or n.begins_with("04_Distance") or n.ends_with("_lamp") or n.ends_with("_silk"):
   continue
  part.create_trimesh_collision()
