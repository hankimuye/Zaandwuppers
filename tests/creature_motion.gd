extends SceneTree
## Inspect simulated movement without a GPU. Measure stance in world space so
## a planted foot cannot pass by staying fixed relative to a moving chest.
const STEP := 1.0 / 60.0
const Korrel := preload("res://campaign/korrel_view.gd")
const Keeper := preload("res://campaign/kiln_keeper_view.gd")
const Jumper := preload("res://campaign/zaandwupper_view.gd")
const Heavy := preload("res://campaign/logger_view.gd")
const Crab := preload("res://campaign/drulepuul_view.gd")
const Mogge := preload("res://campaign/mogge_view.gd")
const Moth := preload("res://campaign/kraolesketer_view.gd")
const Butterfly := preload("res://campaign/pinnevoegel_view.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _walk() -> void:
	var guard := Korrel.new()
	var keeper := Keeper.new()
	root.add_child(guard)
	root.add_child(keeper)
	guard.march(0)
	var start := guard._feet[0].global_position
	var planted := true
	var load_shift := 0.0
	for i in 41:
		var phase := i / 50.0
		guard.position.z = Korrel.STRIDE * 0.5 * phase
		guard.march(PI * phase)
		planted = planted and guard._feet[0].global_position.distance_to(start) < 0.001
		load_shift = minf(load_shift, guard._body.position.x)
	_check(planted and load_shift < -0.05, "Korrel shifts over a stationary supporting foot")
	# At the same point in a stride a light guard has sprung off its
	# toes, whereas the heavy thrower still has double support.
	guard.march(PI * 0.04)
	keeper.pose(0.5, Vector3.ONE, 0, 0, false, false)
	keeper.combat_step(Vector3.BACK * Keeper.HALF_STRIDE * 0.04, STEP)
	_check(guard._feet[1].global_position.y > 0.19 and
			is_equal_approx(keeper._feet[0].global_position.y, 0.19) and
			is_equal_approx(keeper._feet[1].global_position.y, 0.19), "Zaandkieper holds both feet down longer")
	keeper.pose(2.6, Vector3(1.07,0.87,1), 1, 0, true, true)
	var foot := keeper._feet[1].global_position
	var load_yaw := keeper._body.rotation.y
	keeper.pose(3.0, Vector3.ONE, 0, 0, false, false)
	_check(keeper._body.transform.is_equal_approx(Transform3D.IDENTITY), "neutral torso at lob release")
	keeper.pose(3.26, Vector3.ONE, 0, 0, false, false)
	_check(load_yaw * keeper._body.rotation.y < 0 and
			(foot - keeper._feet[1].global_position).slide(Vector3.UP).length() < 0.001,
			"Zaandkieper follows through over planted feet")
	guard.free()
	keeper.free()


func _land() -> void:
	var jumper := Jumper.new()
	root.add_child(jumper)
	var fists: Array[MeshInstance3D] = []
	var points: Array[PackedVector3Array] = []
	for joint in jumper._fists:
		var mesh := joint.get_child(0) as MeshInstance3D
		fists.append(mesh)
		points.append(mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	var lowest := INF
	var longest := 0.0
	for i in 61:
		var t := i * STEP
		jumper.animate(2.0 + 1.5 * t, Vector3.ZERO, 0, -1, t)
		for side in 2:
			longest = maxf(longest, jumper._forearms[side].basis.z.length())
			var pose := fists[side].global_transform
			for vertex in points[side]:
				lowest = minf(lowest, (pose * vertex).y)
	_check(lowest >= 0 and lowest < 0.04 and longest < 1.001, "Zaandwupper catches the landing without clipping or stretching")
	jumper.free()


func _strike() -> void:
	var guard := Heavy.new()
	root.add_child(guard)
	guard.animate(0, 0, Vector3.BACK * 2.45, 0, 0, 0)
	guard.animate(0.16, 0.392, Vector3.BACK * 2.45, 0, 0, 0)
	var planted := guard.paw_pose(0).origin
	guard.animate(0.26, 0.637, Vector3.BACK * 2.45, 0, 0, 0)
	_check(planted.is_equal_approx(guard.paw_pose(0).origin + Vector3.BACK * 0.245),
			"Ouwe logger holds a paw in place through the stride")
	guard.animate(1.3, 0.637, Vector3.ZERO, 1, 1, 0)
	var high := guard.body_pose().origin.y
	var impact := guard.paw_pose(1)
	guard.animate(1.385, 0.637, Vector3.ZERO, 1, 1, 0)
	var low := guard.body_pose().origin.y
	_check(high - low > 0.3 and impact.is_equal_approx(guard.paw_pose(1)), "chest sinks after both paws strike")
	guard.animate(1.65, 0.637, Vector3.ZERO, 1, 1, 0)
	_check(guard.body_pose().origin.y > low + 0.1 and impact.is_equal_approx(guard.paw_pose(1)),
			"Ouwe logger rebounds without moving the impact point")
	guard.free()


func _scuttle() -> void:
	var crab := Crab.new()
	root.add_child(crab)
	var supported := true
	for i in 120:
		var step := Vector3.RIGHT * STEP * 2.4
		crab.animate(i * STEP, i * TAU * step.length() / 0.71, step, 0, false, 0, Color.WHITE)
		var contacts := 0
		for leg in crab._shins:
			var tip := leg.transform * (Vector3.BACK * 0.502)
			contacts += int(tip.y < 0.003)
		supported = supported and contacts >= 3
	_check(supported, "Drulepuul has at least three toes planted while scuttling")
	crab.animate(2.9, 0, Vector3.ZERO, 1, false, 0, Color.WHITE)
	var raised := crab.hand.position.y
	crab.animate(2.9 + STEP, 0, Vector3.BACK * 8.5 * STEP, 0, true, 0, Color.WHITE)
	_check(crab.hand.position.y > raised - 0.08, "the heavy pincer does not snap down on the first rush tick")
	crab.free()


func _flight() -> void:
	var gnat := Mogge.new()
	var moth := Moth.new()
	var bird := Butterfly.new()
	root.add_child(gnat)
	root.add_child(moth)
	root.add_child(bird)
	gnat.animate(0.46, 0.35, 0, 0, 0, 0)
	var bank := gnat._wings[0].basis
	gnat.animate(0.46, -0.35, 0, 0, 0, 0)
	_check(not bank.is_equal_approx(gnat._wings[0].basis), "Mogge changes its inner stroke on a turn")
	var glide := moth.wing_pose(0).basis
	moth.animate(0.05, 0, 0, 0, 0, 0)
	_check(glide.z.angle_to(moth.wing_pose(0).basis.z) < 0.05, "Kraolesketer coasts between strong wingbeats")
	bird.animate(2.33, 0, 1, 0, 0)
	var fan := bird.wing_pose(0).basis
	bird.animate(2.33 + STEP, 0, 0, 0, 0)
	var turn := fan.get_rotation_quaternion().angle_to(bird.wing_pose(0).basis.get_rotation_quaternion())
	_check(turn < 0.53 and bird._silk.get_shader_parameter("fan") == 0.0,
			"Pinnevoegel finishes a stroke after the warning goes out")
	gnat.free()
	moth.free()
	bird.free()


func _run() -> void:
	_walk()
	_land()
	_strike()
	_scuttle()
	_flight()
	print("Creature motion ", failures, " failures")
	quit(1 if failures else 0)
