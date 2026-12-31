@tool
class_name Ground
extends Level
# A level that stands on an endless plane at height 0, in the rain, with nothing to fall off. The ball rolls on the plane
# and on the platforms built up from it.

const _LOOK := preload("res://styles/ground.tres")


# Whether a node is in a level like this.
static func holds(n: Node) -> bool:
	while n:
		if n is Ground:
			return true
		n = n.get_parent()
	return false


func look() -> Style:
	return _LOOK


# Loose things back to where they began: one can be stuck in a corner, and nothing here falls.
func put_back() -> void:
	for prop: Prop in find_children("*", "Prop", true, false):
		prop.start_over()


# The plane, besides the platforms.
func _weld() -> void:
	super()
	_floor.collision_layer |= Layers.SIGHT
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	ground.collision_layer = Layers.FLOOR
	ground.collision_mask = 0
	Made.shape(ground, WorldBoundaryShape3D.new())
	Made.child(self, ground)


func _add_bottom() -> void:
	pass
