extends "res://campaign/sand_attack.gd"
## Commit once. The line forecasts the actual capsule sweep, never a damage area.
const WARNING := 0.95
const SPEED := 8.5
const HIT := 15
const RUN_ON := 1.05
const STEP := 0.74
var direction := Vector3.ZERO
var wind := 0.0
var rushing := false
var _remaining := 0.0
var _chevrons: Array[Node3D] = []
var _paint := StandardMaterial3D.new()
@onready var _actor := get_parent() as CharacterBody3D


func _ready() -> void:
	hide()
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var border := StandardMaterial3D.new()
	border.albedo_color = Color("58262c")
	border.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 10:
		var mark := Node3D.new()
		add_child(mark)
		mark.position.z = (i + 1) * STEP
		_chevrons.append(mark)
		for side in [-1, 1]:
			for outline in [true, false]:
				var bar := MeshInstance3D.new()
				var mesh := BoxMesh.new()
				mesh.material = border if outline else _paint
				mesh.size = Vector3(0.57, 0.013, 0.23) if outline else Vector3(0.48, 0.014, 0.13)
				bar.mesh = mesh
				bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				bar.position = Vector3(side * 0.17, 0.027 if outline else 0.043, 0)
				bar.rotation.y = side * 0.58
				mark.add_child(bar)


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	var offset := target - origin
	offset.y = 0
	if offset.is_zero_approx():
		return
	direction = offset.normalized()
	_remaining = offset.length() + RUN_ON
	wind = 0.0
	rushing = false
	global_position = origin
	rotation.y = atan2(direction.x, direction.z)
	# Clip the preview to cover. Actual contact always uses current physics.
	var start := origin + Vector3.UP * 0.49
	var ray := PhysicsRayQueryParameters3D.create(start, start + direction * _remaining, 1 | 2, [sender])
	var obstacle := get_world_3d().direct_space_state.intersect_ray(ray)
	var extent := start.distance_to(obstacle.position) if not obstacle.is_empty() else _remaining
	for mark in _chevrons:
		mark.visible = mark.position.z < extent
	reset_physics_interpolation()
	show()


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	if wind < 1.0:
		wind = move_toward(wind, 1.0, delta / WARNING)
		_paint.albedo_color = Color("ffdc48").lerp(Color("ff5a37"), wind)
		for i in _chevrons.size():
			if _chevrons[i].visible:
				var pulse := maxf(0.0, 1.0 - absf(wind * 10.0 - i))
				_chevrons[i].scale.x = 0.72 + 0.46 * pulse
		return 0
	rushing = true
	var step := minf(SPEED * delta, _remaining)
	_remaining -= step
	var collision := _actor.move_and_collide(direction * step)
	if collision or _remaining <= 0.0:
		rushing = false
		hide()
		if collision and collision.get_collider() == player:
			return HIT
	return 0
