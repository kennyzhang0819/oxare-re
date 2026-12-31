@tool
class_name Room
extends Ground
# A puzzle on foot, at dusk. Its way out is a Halo.

const _DUSK := preload("res://styles/dusk.tres")
const _GRAVITY := 24.0


func look() -> Style:
	return _DUSK


func start_place() -> Transform3D:
	return _start.global_transform.orthonormalized() if _start else Transform3D.IDENTITY


func _gravity() -> void:
	PhysicsServer3D.area_set_param(get_world_3d().space, PhysicsServer3D.AREA_PARAM_GRAVITY, _GRAVITY)
