extends RefCounted
# The ball on the ground: the plane, and what is built up from it out of platforms.

const World := preload("res://tests/world.gd")
const R := Ball.RADIUS

var run: SceneTree


func _init(runner: SceneTree) -> void:
	run = runner


func all() -> Array[Array]:
	return [["plane to deck", plane_to_deck.bind(1.0, 6.0, 0.6)], ["plane to high deck", plane_to_deck.bind(2.0, 8.0, 0.7)], ["plane over ramp foot", over_foot],
		["bulkhead holds", holds], ["bulkhead holds a corner", corner], ["bulkhead under a speed pad", shot_at], ["doorway", doorway], ["doorway shut", shut], ["deck stands", stands], ["start over", start_over], ["view over a wall", view]]


func piece(scene: String, set_to := {}, at := Vector3.ZERO) -> Node3D:
	var out: Node3D = (load("res://pieces/%s.tscn" % scene) as PackedScene).instantiate()
	for key: String in set_to:
		out.set(key, set_to[key])
	out.position = at
	return out


func world(pieces: Array, from: Vector3) -> World:
	var level := Ground.new()
	for p: Node3D in pieces:
		level.add_child(p)
	return World.new(run, level, from)


# From the plane up a ramp and onto a deck at full speed: no bump where they meet, and only a small hop at the top.
func plane_to_deck(rise: float, length: float, most: float) -> void:
	var w := world([piece("platforms/ramp", {"size": Vector2(4, length), "rise": rise}, Vector3(0, 0, -length / 2)), piece("platforms/deck", {"size": Vector2(8, 30)}, Vector3(0, rise, -length - 15))], Vector3(0, 0, 8))
	await w.go(60)
	var off := 0.0
	var hop := 0.0
	var end := 0.0
	for i in 1200:
		await w.step(1)
		# As far as its level landing goes.
		if w.ball.z > -length * 0.2:
			off = maxf(off, absf(w.ball.y - R))
		elif w.ball.z < -length:
			hop = maxf(hop, w.ball.y - R - rise)
			end = absf(w.ball.y - R - rise)
		if w.ball.z < -length - 25:
			break
	var there := w.ball.z < -length - 25
	w.free_world()
	run.result("plane to deck %.0f high" % rise, there and off < 0.03 and hop < most and end < 0.02, "strayed %.4f going on, hopped %.2f at the top, %.4f off the deck at the end" % [off, hop, end])


# Across a ramp's foot, which lies level with the plane, from the side.
func over_foot() -> void:
	var w := world([piece("platforms/ramp", {"size": Vector2(4, 12), "rise": 1.0}, Vector3(0, 0, -6))], Vector3(-7, 0, -1))
	var off := 0.0
	await w.go(60)
	for i in 360:
		await w.step(1, 1, 0)
		off = maxf(off, absf(w.ball.y - R))
	var over := w.ball.x > 4
	w.free_world()
	run.result("plane over ramp foot", over and off < 0.02, "strayed %.4f" % off)


# By itself the ball never gets over a wall 1 high or more, straight at it or along it.
func holds() -> void:
	var most := 0.0
	var over := false
	for high: float in [1.0, 2.0]:
		for way: Vector2 in [Vector2(0, -1), Vector2(1, -1)]:
			var w := world([piece("platforms/bulkhead", {"size": Vector3(80, high, 1)}, Vector3(0, 0, -6))], Vector3(-20, 0, 4))
			for i in 600:
				await w.step(1, way.x, way.y)
				most = maxf(most, w.ball.y - R)
			over = over or w.ball.z < -5.4
			w.free_world()
	run.result("bulkhead holds", not over and most < 0.6, "the ball climbed %.2f" % most)


# Where two walls meet there is no way out.
func corner() -> void:
	var side := piece("platforms/bulkhead", {"size": Vector3(10, 1, 1)}, Vector3(5, 0, 0))
	side.rotation.y = PI / 2
	var w := world([piece("platforms/bulkhead", {"size": Vector3(11, 1, 1)}, Vector3(0, 0, -5.5)), side], Vector3(0, 0, 0))
	for i in 600:
		await w.step(1, 1, -1)
	var at := w.ball
	w.free_world()
	run.result("bulkhead holds a corner", at.distance_to(Vector3(4, R, -4.5)) < 0.1, "stopped at %s" % at.snappedf(0.01))


# Shot at one 3 high the ball stays in.
func shot_at() -> void:
	var w := world([piece("platforms/bulkhead", {"size": Vector3(12, 3, 1)}, Vector3(0, 0, -8)), piece("launchers/booster")], Vector3(0, 0, 4))
	var most := 0.0
	for i in 600:
		await w.step(1)
		most = maxf(most, w.ball.y - R)
	var over := w.ball.z < -8
	w.free_world()
	run.result("bulkhead under a speed pad", not over, "the ball climbed %.2f" % most)


func _wall(more := {}) -> Array:
	var wall := piece("platforms/bulkhead", {"size": Vector3(14, 2, 1)}, Vector3(0, 0, -4))
	var door := piece("platforms/doorway", more, Vector3(2, 0, 0))
	wall.add_child(door)
	return [wall, door]


# The ball and a cell before it go through, and beside it the wall stands.
func doorway() -> void:
	var made := _wall({"opening": 2.0})
	var cell: Cell = piece("interactables/cell", {}, Vector3(2, 0, 0))
	var w := world([made[0], cell], Vector3(2, 0, 3))
	await w.go(60)
	var clear := absf(w.ray(Vector3(0, 0.5, -4), Vector3.RIGHT, 9) - 0.7) < 0.02 and w.ray(Vector3(1.1, 0.5, -4), Vector3.RIGHT, 1.8) == INF
	var beside := w.ray(Vector3(-3, 0.5, 0), Vector3.FORWARD, 9)
	for i in 960:
		if w.ball.z < -6:
			break
		await w.step(1)
	var ball := w.ball.snappedf(0.01)
	var pushed := cell.global_position.snappedf(0.01)
	var through := ball.z < -5.5 and pushed.z < ball.z
	w.free_world()
	run.result("doorway", clear and absf(beside - 3.5) < 0.02 and through, "open where it is drawn %s, the ball and a cell through it %s, at %s and %s" % [clear, through, ball, pushed])


# A Shutter of its size fills it.
func shut() -> void:
	var made := _wall()
	var gate: Shutter = piece("machines/shutter", {"size": Vector2(3, 2)})
	made[1].add_child(gate)
	var w := world([made[0]], Vector3(2, 0, 3))
	var kept := true
	for side: float in [0.6, 2.0, 3.4]:
		w.ball = Vector3(side, R, 0)
		for i in 240:
			await w.step(1)
		kept = kept and w.ball.z > -4
	gate.feed(self, 1)
	w.ball = Vector3(2, R, 0)
	for i in 360:
		await w.step(1)
	var through := w.ball.z < -5
	w.free_world()
	run.result("doorway shut", kept and through, "held the ball %s, let it through with light %s" % [kept, through])


# Its sides are solid from the ground up, whatever its height.
func stands() -> void:
	var gaps := PackedFloat64Array()
	for high: float in [1.0, 2.0, 3.5]:
		var w := world([piece("platforms/deck", {"size": Vector2(6, 6)}, Vector3(0, high, 0))], Vector3(0, high, 0))
		await w.go(90)
		var y := 0.2
		while y < high - 0.2:
			var off := w.ray(Vector3(0, y, 8), Vector3.FORWARD, 9) - 5
			if absf(off) > 0.05:
				gaps.push_back(y)
			y += 0.1
		if absf(w.ball.y - R - high) > 0.02:
			gaps.push_back(high)
		w.free_world()
	run.result("deck stands", gaps.is_empty(), "solid all the way down" if gaps.is_empty() else "open at %s" % gaps)


# Starting over puts a cell pushed off a deck back up on it, and the ball where it began, whatever star it has.
func start_over() -> void:
	var cell: Cell = piece("interactables/cell", {}, Vector3(0, 2, 0))
	var w := world([piece("platforms/deck", {"size": Vector2(6, 6)}, Vector3(0, 2, 0)), cell, piece("interactables/star", {}, Vector3(8, 0, 0))], Vector3(8, 0, 5))
	await w.go(60)
	var home := w.ball
	cell.linear_velocity = Vector3(0, 0, -7)
	for i in 420:
		await w.step(1)
	var down := cell.global_position.y
	w.level.put_back()
	w.node.fell_out()
	await w.go(60)
	var got := w.level.got
	var off := cell.global_position.distance_to(Vector3(0, 2, 0))
	var back := w.ball.distance_to(home)
	w.free_world()
	run.result("start over", got == 1 and down < 1.2 and off < 0.1 and back < 0.1, "cell down at %.2f, then %.2f from where it began, ball %.2f" % [down, off, back])


# With its back to a wall the ball is still seen, and in the open the view is as ever.
func view() -> void:
	var w := world([piece("platforms/bulkhead", {"size": Vector3(20, 3, 1)}, Vector3(0, 0, 2))], Vector3(0, 0, 0.8))
	var eye := ChaseCamera.new()
	eye.ball = w.node
	eye.looks_over = true
	w.level.add_child(eye)
	await w.go(240)
	await run.process_frame
	var ray := PhysicsRayQueryParameters3D.create(eye.global_position, w.ball, Layers.SIGHT)
	var hidden := not w.level.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	var up := eye.global_position.y - w.ball.y
	w.ball = Vector3(0, R, -20)
	await w.go(360)
	await run.process_frame
	var usual := eye.global_position.y - w.ball.y
	w.free_world()
	run.result("view over a wall", not hidden and up > 3.5 and absf(usual - Settings.camera_height) < 0.05, "%.2f up by a wall, %.2f in the open" % [up, usual])
