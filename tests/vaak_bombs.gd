extends SceneTree
## Real sphere sweeps and sight lines. Only the player placements are staged.
const King := preload("res://campaign/klaas_vaak.gd")
const Bomb := preload("res://campaign/vaak_bomb.gd")
const Pistol := preload("res://player/water_pistol.gd")
const STEP := 1.0 / 60.0
var checks := 0
var failures := 0
var actor := CharacterBody3D.new()
var boss := King.new()
var bomb := Bomb.new()


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _wall(at: Vector3, size: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	wall.add_child(collider)
	wall.position = at
	root.add_child(wall)
	return wall


func _throw(offset: float, douse := false) -> int:
	actor.position = Vector3(offset, 0, 0)
	await physics_frame
	bomb.launch(Vector3(0, 5, -11), Vector3.ZERO, boss.get_rid())
	var hits := 0
	var damage := 0
	for tick in 150:
		if tick == 16 and douse:
			_check(bomb.intercept(actor.position), "water can intercept a flying bomb")
		var result := bomb.advance(STEP, actor)
		if result > 0:
			hits += 1
			damage += result
	_check(hits <= 1 and not bomb.visible and not bomb._target.collision_layer,
			"at most one hit and no stale water target at %.1f m" % offset)
	return damage


func _run() -> void:
	_wall(Vector3(0, -0.5, 0), Vector3(80, 1, 80))
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.8
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.9
	actor.add_child(collider)
	actor.collision_layer = 4
	root.add_child(actor)
	root.add_child(bomb)
	boss.position = Vector3(0, 0, -14)
	root.add_child(boss)
	_check(await _throw(0) == 40, "direct impact")
	var near := await _throw(2)
	var far := await _throw(4.5)
	_check(near < 40 and near > far and far > 0, "falloff at 2 m and 4.5 m, %d then %d" % [near, far])
	_check(await _throw(5.6) == 0, "outside the 5.5 m blast")
	var cover := _wall(Vector3(1.5, 2, 0), Vector3(0.35, 4, 4))
	_check(await _throw(3) == 0, "pillar blocks splash at 3 m")
	cover.free()
	_check(await _throw(0, true) == 0, "no splash after interception")

	actor.position = Vector3(0, 0, -7)
	boss.set_difficulty(1)
	for i in 120:
		boss.advance(STEP, actor)
	_check(boss.visible and not boss.splashable() and not boss.sand.visible, "visible, dormant king")
	boss.awaken()
	await physics_frame
	var gun := Pistol.new(actor, 1, 1)
	for target: Vector3 in [boss.head_center(), boss.splash_center()]:
		var aim := Basis.looking_at(target - actor.position - Pistol.EYE)
		var hit := gun._stream(actor.position + Pistol.EYE, aim, 10, 0)
		var zone := King.Zones.Zone.HEAD if target == boss.head_center() else King.Zones.Zone.BODY
		_check(hit.collider == boss._zones and hit.collider.zone(hit.shape) == zone,
				"pistol reaches zone %d" % zone)
	var hits := 0
	for i in 240:
		boss.advance(STEP, actor)
		hits += int(boss.sand.advance(STEP, actor) > 0)
	_check(hits == 1 and boss.sand.visible, "a second throw follows the first hit")
	boss.soak(56)
	boss.advance(STEP, actor)
	_check(boss.sleeping and not boss.splashable() and not boss.sand.visible
			and boss.sand.advance(STEP, actor) == 0, "sleep cancels remaining sand")
	print("Klaas Vaak ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
