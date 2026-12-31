@tool
class_name Doorway
extends Node3D
# A way through the Bulkhead it is a child of, between two dark posts that stand higher than the wall, to be seen from far
# off. A Shutter of the same width fits between them. Its origin is on the ground, where the Bulkhead's is.

const POST := 0.3
const _HIGHER := 0.3
const _OUT := 0.12

## The clear way between its posts. A Shutter in it has this size.
@export_range(1.5, 12, 0.5, "or_greater") var opening := 3.0:
	set(v):
		opening = v
		Made.again(self)

# What it takes out of the wall, posts and all.
var width: float:
	get: return opening + 2 * POST

@onready var _posts: StaticBody3D = $Posts


func _ready() -> void:
	set_notify_local_transform(Engine.is_editor_hint())
	_build()


func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		_recut()
	elif what == NOTIFICATION_UNPARENTED and Engine.is_editor_hint():
		_recut.call_deferred()


func _build() -> void:
	Made.clear(_posts)
	var wall := get_parent() as Bulkhead
	var by := wall.size if wall else Vector3(0, 2, 1)
	var post := Vector3(POST, by.y + _HIGHER, by.z + 2 * _OUT)
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * (opening + POST) / 2, post.y / 2, 0)
		Made.mesh(_posts, Model.shared("doorway post %s" % post, Machined.plates.bind(post, 1)), Transform3D(Basis.IDENTITY, at))
		Made.shape(_posts, Made.box(post, 0.04), Transform3D(Basis.IDENTITY, at))
	_recut()


# The wall is made after its doorways are, so while a level opens there is nothing to cut yet.
func _recut() -> void:
	if get_parent() is Bulkhead:
		Made.again(get_parent())


func _get_configuration_warnings() -> PackedStringArray:
	return [] if get_parent() is Bulkhead else ["A Doorway cuts the Bulkhead it is a child of. Drag it onto one in the Scene dock."]
