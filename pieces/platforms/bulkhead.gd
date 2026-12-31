@tool
class_name Bulkhead
extends StaticBody3D
# A wall made like platforms laid one on another: pairs of thin plates with a black core between them, set back, and iron
# fins across it. A Doorway put under it as a child cuts a way through. Its origin is the middle of its underside, and it
# runs along its longer side.

# About how high one platform of it is.
const _COURSE := 1.0
const _PLATE := 0.2
const _IN := 0.14
const _FIN := Vector2(0.07, 0.1)
const _FINS_APART := 1.0

## Length (x), height (y) and thickness (z). Whole heights stack like platforms do.
@export var size := Vector3(8, 2, 1):
	set(v):
		size = v.max(Vector3.ONE * 0.5)
		Made.again(self)


func _ready() -> void:
	_build()


func _build() -> void:
	Made.clear(self)
	for part in _parts():
		var one := Vector3(part.y - part.x, size.y, size.z)
		var at := Vector3((part.x + part.y) / 2, 0, 0)
		Made.mesh(self, Model.shared("bulkhead %s" % one, draw.bind(one)), Transform3D(Basis.IDENTITY, at))
		Made.shape(self, Made.box(one, 0.04), Transform3D(Basis.IDENTITY, at + Vector3(0, size.y / 2, 0)))


# From where to where it stands along x, between its doorways.
func _parts() -> Array[Vector2]:
	var doors: Array[Vector2] = []
	for n in get_children():
		if n is Doorway:
			doors.append(Vector2(n.position.x - n.width / 2, n.position.x + n.width / 2))
	doors.sort()
	var out: Array[Vector2] = []
	var from := -size.x / 2
	for door in doors:
		if door.x - from > 0.05:
			out.append(Vector2(from, door.x))
		from = maxf(from, door.y)
	if size.x / 2 - from > 0.05:
		out.append(Vector2(from, size.x / 2))
	return out


# A block of it standing at the origin, any size: a Deck stands on one too.
static func draw(m: Model, block: Vector3) -> void:
	var n := Machined.steps(block.y, _COURSE)
	var high := block.y / n
	var plate := Surf.rounded_box(Vector3(block.x, _PLATE, block.z), 0.07, 3)
	var core := Vector3(block.x - 2 * _IN, high - 2 * _PLATE + 0.02, block.z - 2 * _IN)
	var fin := Surf.box(Vector3(_FIN.x, core.y, _FIN.y))
	for k in n:
		var low := k * high
		m.put(plate, Paint.RIM, Vector3(0, low + _PLATE / 2, 0))
		m.put(plate, Paint.RIM, Vector3(0, low + high - _PLATE / 2, 0))
		m.put(Surf.box(core), Paint.BLACK, Vector3(0, low + high / 2, 0))
		for side in 4:
			var b := Basis(Vector3.UP, side * PI / 2)
			var along := core.x if side % 2 == 0 else core.z
			var out := (core.z if side % 2 == 0 else core.x) / 2 + _FIN.y / 2 - 0.02
			var fins := Machined.steps(along, _FINS_APART)
			for f in fins:
				m.add(fin, Paint.IRON, Transform3D(b, b * Vector3((f + 0.5) * along / fins - along / 2, 0, out) + Vector3(0, low + high / 2, 0)))
