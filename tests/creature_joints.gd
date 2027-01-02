extends SceneTree
## Sample between key poses. A valid rest mesh alone cannot catch a detached
## elbow during a throw, a collapsing forearm or a flipping leg in mid-stride.
const Korrel := preload("res://campaign/korrel_view.gd")
const Jumper := preload("res://campaign/zaandwupper_view.gd")
const Keeper := preload("res://campaign/kiln_keeper_view.gd")
const Climber := preload("res://campaign/apien_view.gd")
const Roller := preload("res://campaign/beddezeiker_view.gd")
const STEP := 1.0 / 60.0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


# The positive Z end of each sculpted bone must meet its neighbour.
func _meets(part: Node3D, next: Node3D, length: float) -> bool:
	var tip := part.transform * (Vector3.BACK * length)
	return part.transform.is_finite() and part.basis.determinant() > 0.001 \
			and tip.distance_squared_to(next.position) < 0.000001


func _attached(upper: Array[Node3D], lower: Array[Node3D], tips: Array[Node3D], length: float) -> bool:
	for i in 2:
		if not _meets(upper[i], lower[i], length) or not _meets(lower[i], tips[i], length):
			return false
	return true


func _throw() -> void:
	var guard := Korrel.new()
	root.add_child(guard)
	var elbows := true
	var knees := true
	for frame in 181:
		var t := frame * STEP
		if t < 1:
			guard.march(t * TAU)
		elif t < 2.3:
			guard.animate(t, Vector3.ONE, 0, minf(1, t-1), maxf(0, t-2), 0.405)
		else:
			if frame == 138:
				guard.doze()
			guard.settle(t - 2.3)
		elbows = elbows and _attached(guard._arms, guard._wrists, guard._palms, 0.35)
		knees = knees and _attached(guard._legs, guard._shins, guard._feet, 0.25)
	_check(elbows, "Korrel keeps the throwing arm connected when soaked with its fist raised")
	_check(knees, "Korrel knees meet both feet through patrol, flight and rest")
	guard.free()


func _jump() -> void:
	var jumper := Jumper.new()
	root.add_child(jumper)
	var arms := true
	var legs := true
	var shortest := INF
	for frame in 181:
		var t := frame * STEP
		if frame <= 60:
			jumper.animate(t, Vector3.ZERO, t, -1, -1)
		elif frame <= 120:
			jumper.animate(t, Vector3.ZERO, 0, t-1, -1)
		else:
			jumper.animate(t, Vector3.ZERO, 0, -1, t-2)
		for arm in jumper._forearms:
			shortest = minf(shortest, arm.basis.z.length() * Jumper.ARM)
		arms = arms and _attached(jumper._arms, jumper._forearms, jumper._fists, Jumper.ARM)
		legs = legs and _attached(jumper._thighs, jumper._shins, jumper._feet, Jumper.LEG)
	_check(arms and legs, "Zaandwupper keeps elbows and knees connected from crouch to landing")
	_check(shortest >= Jumper.ARM - 0.001, "Zaandwupper forearms retain their length at takeoff")
	jumper.animate(4.0, Vector3.ZERO, 0, 0.41, -1)
	jumper.doze()
	for frame in 31:
		jumper.settle(frame * STEP)
		arms = arms and _attached(jumper._arms, jumper._forearms, jumper._fists, Jumper.ARM)
		legs = legs and _attached(jumper._thighs, jumper._shins, jumper._feet, Jumper.LEG)
	_check(arms and legs, "Zaandwupper can settle from a tucked jump")
	jumper.free()


func _walk() -> void:
	var keeper := Keeper.new()
	var roller := Roller.new()
	root.add_child(keeper)
	root.add_child(roller)
	var connected := true
	var previous := PackedVector3Array()
	var smooth := true
	for frame in 121:
		var t := frame * STEP
		keeper.pose(t, Vector3.ONE, 0, 0, false, false)
		keeper.combat_step(Vector3(sin(PI*t),0,cos(PI*t)) * STEP, STEP)
		connected = connected and _attached(keeper._thighs, keeper._shins, keeper._feet, 0.25)
		roller.animate(t, t*0.9, 0, 0, 0)
		for i in roller._feet.size():
			var up := roller._feet[i].basis.y.normalized()
			if frame == 0:
				previous.append(up)
			smooth = smooth and previous[i].dot(up) > 0.87
			previous[i] = up
	_check(connected, "Zaandkieper knees stay connected while changing direction")
	_check(smooth, "Beddezeiker shins do not flip between walking frames")
	keeper.free()
	roller.free()


func _climb() -> void:
	var a := Climber.new()
	var b := Climber.new()
	root.add_child(a)
	root.add_child(b)
	var last := b._tail.get_bone_count() - 1
	var before := b._tail.get_bone_pose(last)
	var joined := true
	var valid := true
	for frame in 121:
		var t := frame * STEP
		a.cling(t, Vector3(1,-2,4), Vector3.UP * STEP, maxf(0, t-1))
		for i in 2:
			var j := i * 4
			joined = joined and _meets(a._bones[j], a._bones[j+1], 1.0) \
					and _meets(a._bones[j+1], a._arms[i], 1.0) \
					and _meets(a._bones[j+2], a._bones[j+3], 1.0) \
					and _meets(a._bones[j+3], a._feet[i], 1.0)
		for ring in last + 1:
			var pose := a._tail.get_bone_pose(ring)
			valid = valid and pose.is_finite() and pose.basis.determinant() > 0.99
	_check(joined, "Druul apien keeps all four limbs attached during climbing and release")
	_check(valid and before.is_equal_approx(b._tail.get_bone_pose(last)) \
			and not before.is_equal_approx(a._tail.get_bone_pose(last)),
			"the climbing tail curls independently of another apien")
	a.free()
	b.free()


func _run() -> void:
	_throw()
	_jump()
	_walk()
	_climb()
	print("Creature joints ", failures, " failures")
	quit(1 if failures else 0)
