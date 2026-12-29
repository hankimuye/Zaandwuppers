extends SceneTree
## Exercise the placed vats and drinks with the live courtyard controls.
var failures := 0
var session


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)


func _fire(count: int) -> void:
	session.eyes.rotation = Vector3(1.0, 0, 0)
	await _ticks(16)
	for i in count:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		root.push_input(click)
		click.pressed = false
		root.push_input(click)
		await _ticks(14)


func _aim(vat, distance := 1.05) -> void:
	session.player.global_position = vat.global_position + vat.global_basis.z * distance + Vector3.UP * 0.01
	session.eyes.look_at(vat.global_position + Vector3.UP * vat.water_y)


func _refill(vat, distance := 1.05) -> void:
	_aim(vat, distance)
	await _ticks(18)
	_press(KEY_E)
	await _ticks(2)


func _visit(drink: Node3D) -> void:
	session.player.global_position = drink.global_position - Vector3.UP * 0.73
	await _ticks(4)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	for korrel in session.korrels:  # Isolate supplies from incoming sand.
		korrel.soak(korrel.SOAK_REQUIRED)
	var vats: Node = session.get_node("Encounter/Vats")
	var small = vats.get_node("Small")
	var medium = vats.get_node("Medium")
	var large = vats.get_node("Large")
	var pistol = session.pistol
	var full_height: float = small.water_y
	await _refill(small)
	_check(pistol.water == 12 and small.remaining == 3, "full pistol leaves all three shots")
	await _fire(2)
	await _refill(small)
	_check(pistol.water == 12 and small.remaining == 1 and small.water_y < full_height,
			"top-up lowers the surface and leaves one shot in the small vat")
	await _fire(12)
	_aim(small)
	await _ticks(18)
	var dipped: bool = pistol.submerged
	_aim(medium)  # Change vats between contact and the next simulation tick.
	_press(KEY_E)
	await _ticks(2)
	_check(dipped and pistol.water == 0 and small.remaining == 1 and medium.remaining == 6,
			"contact with the small vat cannot authorise a refill from another")
	session.drowsiness = 40
	await _refill(small)
	_check(pistol.water == 1 and small.remaining == 0 and session.drowsiness == 40,
			"last shot goes to the empty pistol without changing drowsiness")
	await _refill(small)
	_check(pistol.water == 1 and small.remaining == 0 and session.overlay._message == "Empty vat",
			"repeating E on a dry vat reports it is empty and gives no water")
	await _refill(medium)
	_check(pistol.water == 7 and medium.remaining == 0, "medium vat adds six shots")
	await _refill(large, 1.16)
	_check(pistol.water == 12 and large.remaining == 7, "large vat keeps seven unused shots")
	for i in 2:
		await _fire(12)
		await _refill(session.station)
		_check(pistol.water == 12 and large.remaining == 7,
				"renewable refill %d leaves other supplies untouched" % (i + 1))
	await _fire(2)

	var first: Node3D = session.supplies.get_node("Drink20")
	session.drowsiness = 0
	await _visit(first)
	_check(first.visible and session.drowsiness == 0, "an awake player leaves the drink in place")
	session.drowsiness = 85
	await _ticks(4)
	_check(not first.visible and session.drowsiness == 65, "small drink removes 20 points only once")
	await _visit(session.supplies.get_node("Drink40"))
	_check(session.drowsiness == 25, "medium drink removes 40 points")
	session.drowsiness = 90
	await _visit(session.supplies.get_node("Drink60"))
	_check(session.drowsiness == 30 and pistol.water == 10, "large drink removes 60 points and leaves water alone")

	_press(KEY_R)
	await scene_changed
	session = current_scene
	vats = session.get_node("Encounter/Vats")
	_check(vats.get_node("Small").remaining == 3 and vats.get_node("Medium").remaining == 6
			and vats.get_node("Large").remaining == 12, "retry restores every vat")
	_check(session.supplies.get_node("Drink20").visible and session.supplies.get_node("Drink40").visible
			and session.supplies.get_node("Drink60").visible, "retry restores all recovery packs")
	session.drowsiness = 10
	await _visit(session.supplies.get_node("Drink20"))
	_check(session.drowsiness == 0, "a drink cannot push drowsiness below zero")
	print("ZA-04A supplies failures: ", failures)
	quit(0 if failures == 0 else 1)
