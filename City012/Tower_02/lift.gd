extends Node3D
## Attach to a Node3D parent of RelayTower.glb. Distances in metres.
@export_range(0.0, 740.0, 0.1) var height_m := 740.0
@onready var cabin := find_child("LiftCar", true, false) as Node3D
@onready var cables := find_child("LiftLines", true, false) as Node3D
var motion: Tween

func _ready() -> void:
 set_height_m(height_m)

func set_height_m(value: float) -> void:
 height_m = clampf(value, 0.0, 740.0)
 cabin.position.y = height_m
 cables.position.y = height_m + 4.24
 cables.scale.y = 750.0 - cables.position.y

func travel_to(target_m: float, seconds: float = 95.0) -> void:
 if motion and motion.is_valid():
  motion.kill()
 motion = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 motion.tween_method(set_height_m, height_m, clampf(target_m, 0.0, 740.0), maxf(seconds, 0.01))
