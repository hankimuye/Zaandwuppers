extends "res://campaign/sand_guard.gd"
## A planted thrower. The wind-up tracks the player, the released ball cannot.
const Ball := preload("res://campaign/sandball.gd")
const Look := preload("res://campaign/zaandkieper_view.gd")
const SOAK_REQUIRED := 5
const WIND_UP := 1.8
const RELEASE := 3.0
const CYCLE := 4.0


func _init(view: Model = Look.new(), projectile: Ball = Ball.new()) -> void:
	super("Zaandkieper", view, projectile, SOAK_REQUIRED)


func _aim(player: CharacterBody3D) -> Vector3:
	return player.global_position + Vector3.UP * 0.08


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var before := _time
	_time += delta
	if before < WIND_UP and _time >= WIND_UP:
		var distant := notice_range > 0.0 and offset.length() > hunt.range_for(notice_range)
		var eyes := player.global_position + Vector3.UP * 1.55
		if distant or sand.visible or not _clear(global_position + Vector3.UP * 1.3, eyes):
			_time = WIND_UP - 0.2
		else:
			hunt.spotted(player.global_position)
	winding_up = _time >= WIND_UP and _time < RELEASE
	var target := _aim(player) if _time >= WIND_UP and before < RELEASE else player.global_position
	var crouch := smoothstep(WIND_UP, 2.5, _time) * (1.0 - smoothstep(2.78, RELEASE, _time))
	_zones.scale = Vector3(1.0 + crouch * 0.07, 1.0 - crouch * 0.13, 1.0)
	_model.pose(_time, _zones.scale, crouch, 0.0, winding_up, winding_up)
	if before < RELEASE and _time >= RELEASE:
		var hand := _model.release_point()
		if _clear(global_position + Vector3.UP, hand):
			sand.launch(hand, target, get_rid())
	if _time >= CYCLE:
		_time -= CYCLE + rest_adjustment
