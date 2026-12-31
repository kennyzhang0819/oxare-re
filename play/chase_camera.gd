class_name ChaseCamera
extends Camera3D
# The player's eye, fixed above and behind the ball so that it rides low in the view. The throttle pushes the ball the
# way this looks.

@export var ball: Ball

# How fast it swings round after a ball that is shot aside, and past what angle it leaves that to the player.
const _SWING := 8.0
const _BACK := deg_to_rad(135)
# How much wider it sees at speed, by how far past what the ball rolls at by itself, and how fast it opens up.
const _WIDE := 9.0
const _FULL := 8.0
const _OPENS := 5.0
# How fast it goes up to look over a wall and comes down again, how steep it can look then, and how much room it leaves
# round its line of sight.
const _LIFTS := 9.0
const _SINKS := 2.5
const _STEEPEST := deg_to_rad(84)
const _CLEAR := 0.18

# The way it looks: radians about the upright, 0 toward -z. And the way it did before the latest step.
var heading := 0.0
var _was := 0.0
# How far it still has to swing round.
var _due := 0.0

# Goes up and over whatever stands between it and the ball, for levels with walls.
var looks_over := false
# How much more steeply than usual it looks down to do so.
var _lift := 0.0
var _sight := PhysicsShapeQueryParameters3D.new()

@onready var _usual := fov


func _ready() -> void:
	var line := SphereShape3D.new()
	line.radius = _CLEAR
	_sight.shape = line
	_sight.collision_mask = Layers.SIGHT


func look(to: float) -> void:
	heading = to
	_was = to
	_due = 0


# Turns it at once, by the mouse.
func swing(by: float) -> void:
	heading += by
	_was += by


# Turns it over a physics step, by steering: drawn in between like everything that steps.
func turn(by: float) -> void:
	var more := _due * minf(_SWING * get_physics_process_delta_time(), 1)
	_due -= more
	_was = heading
	heading += by + more


# Has it swing round to look the way the ball was shot.
func follow(way: Vector3) -> void:
	var by := angle_difference(heading, atan2(-way.x, -way.z))
	_due = by if absf(by) < _BACK else 0.0


func _physics_process(delta: float) -> void:
	if looks_over:
		var need := _needed()
		_lift = lerpf(_lift, need, 1 - exp(-(_LIFTS if need > _lift else _SINKS) * delta))


# The least it has to go up by for a clear line to the ball.
func _needed() -> float:
	var usual := atan2(Settings.camera_height, Settings.camera_distance)
	if _sees(usual):
		return 0
	var lo := usual
	var hi := _STEEPEST
	if not _sees(hi):
		return 0
	for i in 5:
		var mid := (lo + hi) / 2
		if _sees(mid):
			hi = mid
		else:
			lo = mid
	return hi - usual


func _sees(steep: float) -> bool:
	var away := Vector2(Settings.camera_distance, Settings.camera_height).length()
	_sight.transform = Transform3D(Basis.IDENTITY, ball.global_position)
	_sight.motion = Basis(Vector3.UP, heading) * Vector3(0, sin(steep), cos(steep)) * away
	return get_world_3d().direct_space_state.cast_motion(_sight)[0] >= 1


func _process(delta: float) -> void:
	var past := (ball.linear_velocity.length() - Ball.FEEL.max_speed) / _FULL
	fov = lerpf(fov, _usual + _WIDE * clampf(past, 0, 1), minf(_OPENS * delta, 1))
	var yaw := lerpf(_was, heading, Engine.get_physics_interpolation_fraction())
	var at := ball.get_global_transform_interpolated().origin
	var arm := Vector2(Settings.camera_distance, Settings.camera_height).rotated(_lift)
	var back := arm.x
	global_position = at + Vector3(sin(yaw) * back, arm.y, cos(yaw) * back)
	# Pitched so the bottom edge of the view falls `cam_ball_gap` balls below the ball.
	var bottom := at.y - Ball.RADIUS * (1 + 2 * Ball.FEEL.cam_ball_gap)
	var pitch := atan2(bottom - global_position.y, back) + deg_to_rad(fov / 2)
	global_basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
