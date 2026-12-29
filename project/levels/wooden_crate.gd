@tool
extends StaticBody3D
## The origin is the middle of the base. Only the intact crate is solid.
const TIMBER := Color("884532")
const PLANK := Color("b76b42")
const BRACE := Color("be9163")
const NAIL := Color("452e2a")
const PIECES := 10
const LIFE := 1.15
const GRAVITY := 19.0
const SOAK_REQUIRED := 6

var broken := false
var soak_points := 0
var _size: float
var _wood := MultiMesh.new()
var _elapsed := 0.0


func setup(size: float) -> void:
	add_to_group(&"water_target")
	_size = size
	collision_layer = 1
	var box := BoxShape3D.new()
	box.size = Vector3.ONE * size
	var collider := CollisionShape3D.new()
	collider.position.y = size * 0.5
	collider.shape = box
	add_child(collider)

	# All boards and hardware share one draw call and a single unit cube.
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.roughness = 0.95
	var cube := BoxMesh.new()
	cube.material = paint
	_wood.transform_format = MultiMesh.TRANSFORM_3D
	_wood.use_colors = true
	_wood.mesh = cube
	_wood.instance_count = 1 + 4 * 12 + 4
	var visual := MultiMeshInstance3D.new()
	visual.multimesh = _wood
	add_child(visual)
	_build()


func splash_center() -> Vector3:
	return to_global(Vector3.UP * _size * 0.5)


func soak(power: int) -> bool:
	if broken or power <= 0:
		return false
	soak_points += mini(power, SOAK_REQUIRED - soak_points)
	if soak_points == SOAK_REQUIRED:
		break_apart()
		return true
	_build()
	return false


func _build() -> void:
	var wet := float(soak_points) / SOAK_REQUIRED
	var oak := PLANK.lerp(Color("542f2c"), wet)
	_wood.mesh.material.roughness = 0.95 - 0.72 * wet
	_wood.visible_instance_count = 0
	_board(Vector3(0, 0.5, 0), Vector3.ONE, TIMBER.darkened(0.55 * wet))
	for face in 4:
		var turn := Basis(Vector3.UP, face * PI * 0.5)
		for i in 4:
			var pos := Vector3((i - 1.5) * 0.204, 0.5, 0.504)
			_board(turn * pos, Vector3(0.192, 0.81, 0.02), oak.lightened(0.07 * (i % 2)), turn)
		# The brace sags from its lower fastening. A split opens in the boards behind it.
		var sag := wet * wet * 0.16
		_board(turn * Vector3(sag * 0.4, 0.5 - sag * 0.4, 0.528), Vector3(1.14, 0.11, 0.028),
				BRACE.darkened(0.38 * wet), turn * Basis(Vector3.BACK, PI / 4 - sag))
		if soak_points >= 3:
			var tip := Vector3(-0.18, 0.90, 0.515)
			for angle in [0.43, -0.35, 0.55]:
				var tilt := Basis(Vector3.BACK, angle)
				var step := tilt * Vector3.DOWN * 0.23 * wet
				_board(turn * (tip + step * 0.5), Vector3(0.045 * wet, step.length() + 0.01, 0.004),
						Color("301b1b"), turn * tilt)
				tip += step
		for x in [-0.45, 0.45]:
			for y in [0.05, 0.95]:
				_board(turn * Vector3(x, y, 0.503), Vector3(0.036, 0.036, 0.012), NAIL, turn)
	for i in 4:
		_board(Vector3((i - 1.5) * 0.205, 1, 0), Vector3(0.193, 0.02, 0.82), oak)


func _board(at: Vector3, dimensions: Vector3, color: Color, axes := Basis.IDENTITY) -> void:
	var i := _wood.visible_instance_count
	_wood.set_instance_transform(i, Transform3D(axes.scaled_local(dimensions * _size), at * _size))
	_wood.set_instance_color(i, color)
	_wood.visible_instance_count += 1


func break_apart() -> void:
	if broken:
		return
	broken = true
	collision_layer = 0
	collision_mask = 0
	advance(0.0)


## Session time keeps the spray of harmless boards still while paused.
func advance(delta: float) -> bool:
	if not broken:
		return false
	_elapsed += delta
	if _elapsed >= LIFE:
		hide()
		return true
	_wood.visible_instance_count = 0
	var shrink := 1.0 - smoothstep(0.72, LIFE, _elapsed)
	for i in PIECES:
		var angle := i * TAU / PIECES
		var out := Vector3(sin(angle), 0, cos(angle))
		var speed := 2.5 + (i * 7 % 5) * 0.62
		var start := _size * (0.25 + 0.21 * (i % 3))
		var impact := sqrt(speed * speed + 2.0 * GRAVITY * start)
		var flight := (speed + impact) / GRAVITY
		var t := minf(_elapsed, flight)
		var bounce := clampf(_elapsed - flight, 0.0, 0.46 * impact / GRAVITY)
		var rise := start + t * (speed - 0.5 * GRAVITY * t)
		rise += bounce * (0.23 * impact - 0.5 * GRAVITY * bounce)
		var radius := 0.28 * _size + (1.4 + 0.36 * (i % 4)) * (t + 0.4 * bounce)
		var at := out * radius + Vector3.UP * (rise + 0.04 * _size)
		var spin := (i % 2 * 2 - 1) * (t * 10.0 + bounce * 3.0)
		var axes := Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, spin)
		var board := Vector3(0.48 + 0.12 * (i % 3), 0.08, 0.16)
		_board(at / _size, board * shrink, BRACE if i % 3 == 0 else PLANK, axes)
	return false
