@tool
class_name Figure
extends Node3D
# Who the player is, as drawn: a little ball with two eyes, and nothing more. All it feels shows in how it squashes, hops and
# looks about, moved by hand every frame from how fast it goes, whether it stands on something and whether it pushes. It
# looks along -z; its origin is on the ground under it.

const PEACH := preload("res://hero/peach.tres")
const EYE := preload("res://hero/eye.tres")

const _R := 0.31
# Its eyes on it, as angles: how far aside and how high; and half their width and height.
const _ASIDE := 0.37
const _HIGH := 0.0
const _EYE := Vector2(0.032, 0.054)
# How far it goes on one hop, slowly and at a run, and how high that is.
const _HOP := Vector2(0.7, 1.7)
const _HOP_HIGH := Vector2(0.06, 0.2)
const _RUN := 6.5
# Seconds between blinks, and how long one takes.
const _BLINKS := 3.4
const _BLINK := 0.15

# How it moves, set by whoever moves it: its speed in its own space, and what it is doing.
var speed := Vector3.ZERO
var grounded := true
var pushing := false

var _phase := 0.0
var _time := 0.0
var _air := 0.0
var _push := 0.0
# How much taller than round it is, on a spring, and how fast that changes.
var _tall := 0.0
var _tall_speed := 0.0
var _lean := Vector3.ZERO
# Where it looks, in angles aside and up from straight ahead.
var _look := Vector2.ZERO
var _way_was := 0.0

var _body: Node3D
var _eyes: Array[MeshInstance3D] = []


func _ready() -> void:
	Made.clear(self)
	_body = Node3D.new()
	Made.child(self, _body)
	Made.mesh(_body, Model.shared("figure ball", func(m: Model) -> void: m.add(Surf.ball(_R, 48, 32), PEACH)))
	_eyes.clear()
	for i in 2:
		_eyes.append(Made.mesh(_body, Model.shared("figure eye", func(m: Model) -> void:
			m.add(Surf.ball(1, 20, 14), EYE)
			# A glint, high on it.
			m.add(Surf.ball(1, 10, 8), Paint.LIGHT, Transform3D(Basis.from_scale(Vector3(0.3, 0.24, 0.3)), Vector3(0.22, 0.42, -0.85)))), Transform3D.IDENTITY, false))
	_way_was = global_rotation.y if is_inside_tree() else 0.0
	move(0)


# It has come down on something, at this speed.
func land(fast: float) -> void:
	_tall_speed -= clampf(fast * 0.75, 0, 7)


func move(delta: float) -> void:
	_time += delta
	var flat := Vector3(speed.x, 0, speed.z)
	var fast := clampf(flat.length() / _RUN, 0, 1.2)
	_air = move_toward(_air, 0.0 if grounded else 1.0, delta * 9)
	_push = move_toward(_push, 1.0 if pushing else 0.0, delta * 8)
	var going := smoothstep(0.02, 0.25, fast) * (1 - _air) * (1 - _push)
	_phase = fposmod(_phase + flat.length() * delta / lerpf(_HOP.x, _HOP.y, minf(fast, 1)), 1) if going > 0 else 0.0
	# Up and down in one hop: long in the air and short on the ground, where it is flat.
	var arc := 4 * _phase * (1 - _phase)
	var hop := arc * lerpf(_HOP_HIGH.x, _HOP_HIGH.y, minf(fast, 1)) * going
	var to := going * lerpf(-0.17, 0.07, smoothstep(0, 0.45, arc)) * minf(fast * 1.6, 1)
	to += _air * clampf(absf(speed.y) * 0.03 - 0.02, 0, 0.2)
	to += 0.018 * sin(_time * 2.3) * (1 - going)
	# Small steps, or the stiff spring runs away when a frame takes long.
	var steps := clampi(ceili(delta * 120), 1, 12)
	for s in steps:
		var part := minf(delta / steps, 1.0 / 60)
		_tall_speed += ((to - _tall) * 420 - _tall_speed * 17) * part
		_tall = clampf(_tall + _tall_speed * part, -0.42, 0.32)
	_lean = _lean.lerp(flat / _RUN, 1 - exp(-11 * delta))
	var tall := 1 + _tall
	# As it gets taller it gets thinner; against a cage it is pressed flat.
	var wide := 1 / sqrt(tall)
	var tip := Basis(Vector3.RIGHT, _lean.z * 0.22) * Basis(Vector3.BACK, -_lean.x * 0.22)
	_body.transform = Transform3D(tip * Basis.from_scale(Vector3(wide * (1 + 0.07 * _push), tall * (1 + 0.05 * _push), wide * (1 - 0.13 * _push))), Vector3(0, _R * tall + hop, -0.03 * _push))
	_see(delta, fast)


# Its eyes go ahead into a turn, up with a jump and down as it falls, and about by themselves when it rests.
func _see(delta: float, fast: float) -> void:
	var way := global_rotation.y if is_inside_tree() else 0.0
	var turning := angle_difference(_way_was, way) / delta if delta > 0 else 0.0
	_way_was = way
	var idle := (1 - minf(fast * 4, 1)) * (1 - _air)
	var glance := Vector2(roundf(1.4 * sin(_time * 0.71) * sin(_time * 0.37 + 1)) * 0.3, 0.07 * sin(_time * 0.53)) * idle
	var to := glance + Vector2(clampf(turning * 0.07, -0.45, 0.45), clampf(speed.y * 0.05, -0.35, 0.3) * _air)
	_look = _look.lerp(to, 1 - exp(-14 * delta))
	var since := fmod(_time, _BLINKS)
	var shut := sin(PI * since / _BLINK) if since < _BLINK and _time > _BLINKS else 0.0
	var open := (1 - 0.92 * shut) * (1 - 0.5 * _push) * (1 + 0.14 * _air)
	for i in 2:
		var on := Basis(Vector3.UP, _ASIDE * (1 - 2 * i) + _look.x) * Basis(Vector3.RIGHT, _HIGH + _look.y)
		_eyes[i].transform = Transform3D(on * Basis.from_scale(Vector3(_EYE.x * (1 + 0.15 * shut), _EYE.y * open, 0.013)), on * Vector3(0, 0, -_R * 0.992))
