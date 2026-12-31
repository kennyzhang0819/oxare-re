@tool
class_name Deck
extends Slab
# A platform raised off the ground on more of the same, down to height 0. How high it is is how high it is put: whole
# numbers stack evenly.

var _tall := NAN


func _ready() -> void:
	set_notify_local_transform(Engine.is_editor_hint())
	super()


func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED and position.y != _tall:
		Made.again(self)


func _build() -> void:
	super()
	_tall = position.y
	var under := _tall - THICKNESS
	if under < 0.05:
		return
	var stand := StaticBody3D.new()
	stand.name = "Stand"
	stand.collision_layer = Layers.SOLID | Layers.SIGHT
	stand.collision_mask = 0
	stand.position.y = -_tall
	Made.child(self, stand)
	Made.shape(stand, Made.box(Vector3(size.x, under, size.y), 0.04), Transform3D(Basis.IDENTITY, Vector3(0, under / 2, 0)))
	var n := maxi(1, roundi(under / THICKNESS))
	var one := PlatformMesh.new(size.x, size.y).build().mesh()
	for k in n:
		Made.mesh(stand, one, Transform3D(Basis.from_scale(Vector3(1, under / n / THICKNESS, 1)), Vector3(0, under * (k + 1) / n, 0)))


func _get_configuration_warnings() -> PackedStringArray:
	return ["A Deck stands on the ground: put it 1 up or more. For one with nothing under it use a Slab."] if position.y < THICKNESS else []
