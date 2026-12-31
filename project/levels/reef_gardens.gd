@tool
extends Node3D
## Static, solid-colour reef colonies. One indexed surface for the whole shoreline.
const DEEP := Color("153442")
const JADE := Color("27726b")
const LIME := Color("adb684")
const CRIMSON := Color("981e39")
const SCARLET := Color("eb4030")
const PEACH := Color("ffaf74")
const AMBER := Color("ee8125")
const IVORY := Color("ffe6a5")
var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()
var _rng := RandomNumberGenerator.new()


# Build in unit coordinates. Scale the entire outcrop to fit the assigned ledge.
func add_cluster(at: Vector3, size: float, seed_value: int, yaw := NAN) -> void:
	var begin := _vertices.size()
	_rng.seed = seed_value
	if is_nan(yaw):
		yaw = _rng.randf_range(-PI, PI)
	_rock(Vector3.ZERO, 0.39, 0.33)
	for i in 5:
		var outer := Vector3.BACK.rotated(Vector3.UP, TAU * i / 5 + 0.1)
		_rock(outer * 0.32, _rng.randf_range(0.13, 0.22), _rng.randf_range(0.09, 0.22))
	var tall_fan := _rng.randf() < 0.4
	_staghorn(0.74 if tall_fan else 1.0)
	_fan(tall_fan)
	# Two irregular clumps, with different size classes within each.
	for side in [-1, 1]:
		var bearing: float = _rng.randf_range(-1.3, 1.3) + side*PI/2
		for i in _rng.randi_range(2, 4):
			var turn := bearing + i*0.49
			var out := Vector3.BACK.rotated(Vector3.UP, turn)
			_sponge(out * 0.24, out * _rng.randf_range(0.07, 0.19), _rng.randf_range(0.30, 0.56))
	var radius := 0.0
	var height := 0.0
	for i in range(begin, _vertices.size()):
		var p := _vertices[i]
		radius = maxf(radius, Vector2(p.x, p.z).length())
		height = maxf(height, p.y)
	var frame := Basis(Vector3.UP, yaw)
	var scale_by := size * minf(1.0 / height, 0.65 / radius)
	for i in range(begin, _vertices.size()):
		_vertices[i] = at + frame * (_vertices[i] * scale_by)
		_normals[i] = frame * _normals[i]


func finish() -> void:
	if _vertices.is_empty():
		return
	var model := MeshInstance3D.new()
	var surface := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_INDEX] = _indices
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://levels/reef_gardens.gdshader")
	model.mesh = surface
	model.material_override = paint
	add_child(model)
	_vertices.clear()
	_normals.clear()
	_colors.clear()
	_indices.clear()


func _point(p: Vector3, n: Vector3, tint: Color) -> void:
	_vertices.append(p)
	_normals.append(n.normalized())
	_colors.append(tint)


# Tilt normals toward the axis over the lip and back into each hollow
# sponge. Joined rings have equal vertex counts.
func _loop(p: Vector3, axis: Vector3, radius: float, n: int, tint: Color,
		slope := 0.0, join := true, roughness := 0.0) -> void:
	var x := axis.cross(Vector3.BACK).normalized()
	var z := x.cross(axis)
	var first := _vertices.size()
	for i in n:
		var a := TAU * i / n
		var radial := x * cos(a) + z * sin(a)
		var offset := radial * radius
		if roughness > 0.0:
			offset *= _rng.randf_range(1.0 - roughness, 1.0 + roughness)
			offset.y += _rng.randf_range(-0.02, 0.02)
		var normal := radial * cos(slope) + axis * sin(slope)
		_point(p + offset, normal, tint)
		if join:
			var j := first + i
			var k := first + (i + 1) % n
			_indices.append_array(PackedInt32Array([j-n, k-n, k, k, j, j-n]))


func _cap(p: Vector3, axis: Vector3, n: int, tint: Color) -> void:
	var top := _vertices.size()
	_point(p, axis, tint)
	for i in n:
		_indices.append_array(PackedInt32Array([top-n+i, top-n+(i+1)%n, top]))


func _rock(foot: Vector3, radius: float, h: float) -> void:
	# Battered slate in the splash zone, pale patches on its shoulders.
	var lean := Vector3(_rng.randf_range(-0.07, 0.07), 0.0, _rng.randf_range(-0.06, 0.06))
	var hue := DEEP.lerp(JADE, _rng.randf_range(0.25, 0.88))
	_loop(foot + Vector3.DOWN * 0.085, Vector3.UP, radius, 9, DEEP, 0.0, false, 0.17)
	_loop(foot + Vector3.UP*h*0.49, Vector3.UP, radius, 9, hue, 0.15, true, 0.17)
	_loop(foot + Vector3.UP*h*0.76 + lean*0.6, Vector3.UP, radius*0.83, 9, DEEP, 0.4, true, 0.13)
	_loop(foot + Vector3.UP*h*0.91 + lean, Vector3.UP, radius*0.68, 9, hue.lerp(LIME, 0.68), 0.93, true, 0.14)
	_cap(foot + Vector3.UP*h + lean, Vector3.UP, 9, hue)


func _sponge(base: Vector3, bend: Vector3, height: float) -> void:
	var radius := _rng.randf_range(0.038, 0.07)
	var start := base + Vector3.UP * 0.06
	var end := base + Vector3.UP * height + bend
	var axis := start.direction_to(end)
	var tint := AMBER.lerp(SCARLET, _rng.randf() * 0.65)
	_loop(start, axis, radius, 8, CRIMSON, 0.0, false)
	_loop(start.lerp(end, 0.52) - bend*0.17, axis, radius*1.14, 8, tint, 0.1)
	_loop(end - axis*radius*0.35, axis, radius*0.88, 8, tint.lightened(0.18), 0.0)
	_loop(end, axis, radius, 8, IVORY, 0.47)
	_loop(end + axis*radius*0.05, axis, radius*0.72, 8, IVORY, 2.45)
	_loop(end - axis*radius*0.55, axis, radius*0.65, 8, Color("451c2a"), PI)
	_cap(end - axis*radius, axis, 8, Color("240f23"))


# Round the end of each polyp with a pale collar and a short cap.
func _sprig(start: Vector3, end: Vector3, r: float, tint: Color, tip: Color) -> void:
	var axis := start.direction_to(end)
	_loop(start, axis, r, 5, tint, 0.0, false)
	_loop(end, axis, r*0.72, 5, tip, 0.64)
	_cap(end + axis*r*0.48, axis, 5, tip)


func _staghorn(growth: float) -> void:
	var root := Vector3(-0.08, 0.2, 0)
	var fork := root + Vector3(-0.015, 0.19, 0)
	_loop(root, Vector3.UP, 0.112, 8, Color("60213a"), 0.15, false)
	_loop(fork, Vector3.UP, 0.082, 8, CRIMSON, 0.68)
	_cap(fork + Vector3.UP*0.05, Vector3.UP, 8, SCARLET)
	for i in 7:
		var a := (i - 3.1) * 0.455 + _rng.randf_range(-0.1, 0.1)
		var length := _rng.randf_range(0.41, 0.65) * growth
		_antler(fork, a, length, _rng.randf_range(-0.47, 0.47))


func _antler(fork: Vector3, angle: float, length: float, sway: float) -> void:
	var p := fork
	var joints := PackedVector3Array()
	for i in 6:
		joints.append(p)
		var t := i * 0.2
		var a := angle * (1.0 - t * 0.77) + _rng.randf_range(-0.28, 0.28)
		var axis := Vector3(sin(a), cos(a), sway).normalized()
		var radius := lerpf(0.049, 0.018, t)
		var tint := CRIMSON.lerp(SCARLET, minf(t*1.5, 1.0)).lerp(PEACH, t*t*t)
		_loop(p, axis, radius, 6, tint, t*0.49, i > 0)
		p += axis * (length / 5.0) if i < 5 else axis * radius*0.5
	_cap(p, Vector3.UP, 6, PEACH)
	# Alternating transverse shoots at the four interior joints.
	for i in range(1, 5):
		var start := joints[i]
		var side := 1.0 if i%2 else -1.0
		var step := Vector3(0.08*side, _rng.randf_range(0.045, 0.11), _rng.randf_range(-0.135, 0.135))
		var elbow := start + step
		_sprig(start, elbow, 0.025, SCARLET, SCARLET)
		_sprig(elbow, elbow + Vector3(0.02*side, 0.075, step.z*0.19), 0.017, SCARLET, PEACH)
		_sprig(elbow, elbow + Vector3(0.068*side, 0.038, -0.025), 0.015, SCARLET, PEACH)


func _fan(tall: bool) -> void:
	# The finer, nearly planar fan leans away from the crimson antlers.
	var center := Vector3(0.185, 0.22, 0.0)
	var span := Vector3(0.38, 0, 0.925)
	var tilt := Vector3(0.33, 0.936, -0.136)
	var tint := Color("bd448d") if tall else AMBER
	var tip := Color("ffbfbd") if tall else PEACH
	var old := PackedVector3Array()
	for i in 12:
		var angle := (i-5.5) * 0.205
		var ray := span * sin(angle) + tilt * cos(angle)
		var streak := tint.lerp(tip, _rng.randf())
		var reach := _rng.randf_range(0.41, 0.5) * (1.45 if tall else 1.0)
		var row := PackedVector3Array()
		for j in 6:
			var t := j * 0.2
			var p := center + ray*reach*t
			p += span * (0.023*sin(i*3.0+j*2.7)*t)
			p += Vector3.UP * 0.083*t*t
			row.append(p)
			_loop(p, ray, 0.017-0.01*t, 4, CRIMSON.lerp(streak, t), t*0.41, j>0)
		_cap(row[5] + ray*0.012, ray, 4, IVORY)
		if i > 0:
			for j in range(2, 5):
				var to := j + (i+j)%2
				_sprig(row[j], old[to], 0.0065, tint, streak)
		old = row
