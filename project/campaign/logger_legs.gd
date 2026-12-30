extends "res://campaign/sand_sculpt.gd"
## Eroded legs and broad four-toed feet. A foot is a continuous surface,
## including the split between each pair of toes. +Z points forward.
const SPOKES := 64


func meshes() -> Dictionary:
	return {
		&"paw": _foot(false),
		&"hind": _foot(true),
		&"upper": _leg(false),
		&"shin": _leg(true),
	}


# Sections run down the leg. Each ring stores height, half width, depth
# and forward offset. Keep the sweeping cuts symmetric about the midline.
func _leg(shin: bool) -> ArrayMesh:
	var rings := [
		Vector4(0.37, 0.001, 0.001, -0.02), Vector4(0.28, 0.30, 0.28, -0.02),
		Vector4(0.12, 0.48, 0.44, 0.00), Vector4(-0.02, 0.54, 0.52, 0.03),
		Vector4(-0.17, 0.58, 0.54, 0.06), Vector4(-0.25, 0.59, 0.56, 0.06),
		Vector4(-0.31, 0.55, 0.52, 0.04), Vector4(-0.47, 0.50, 0.50, 0.02),
		Vector4(-0.64, 0.47, 0.47, 0.00), Vector4(-0.81, 0.46, 0.44, -0.03),
		Vector4(-0.96, 0.43, 0.42, -0.02), Vector4(-1.12, 0.385, 0.38, 0.00),
		Vector4(-1.25, 0.27, 0.26, 0.00), Vector4(-1.34, 0.001, 0.001, 0.00)]
	for ring: Vector4 in rings:
		var t := -ring.x
		var scale_x := 0.85 if shin else 1.0
		var scale_z := 0.88 if shin else 1.0
		var arc := 0.42 * smoothstep(-0.20, 1.02, t) + 0.27 * sin(t * PI)
		var dip := smoothstep(-0.22, 0.20, t) * (1.0 - smoothstep(0.79, 1.25, t))
		for j in SPOKES:
			var a := j * TAU / SPOKES
			var angle := absf(wrapf(a, -PI, PI))
			var flank := sin(angle)
			var ripple := 9.0 * (angle - arc * (0.79 if shin else 1.0))
			var edge := pow(0.5 + 0.5 * cos(ripple), 3.0) * dip * flank
			var pit := pow(0.5 - 0.5 * cos(ripple), 1.5) * dip * flank
			var lip := maxf(0.0, 1.0 - absf(t - 0.25) * 5.0)
			var depth := 1.0 + 0.11 * edge - 0.15 * pit + 0.03 * cos(5 * angle + 4 * t)
			var p := Vector3(ring.y * scale_x * sin(a), 0.0, ring.z * scale_z * cos(a)) * depth
			p.z += ring.w
			p.y = ring.x - dip * (0.14 * cos(a) + 0.085 * edge) - 0.055 * lip * edge
			var shade := 0.92 + 0.16 * edge - 0.38 * pit + 0.13 * lip
			shade *= 0.76 + 0.24 * smoothstep(-0.01, 0.14, p.z + 0.14)
			_sample(p, shade, a, t)
	return _surface()


func _foot(hind: bool) -> ArrayMesh:
	var rings := [
		Vector4(0.51, 0.001, 0.001, -0.15), Vector4(0.45, 0.24, 0.26, -0.15),
		Vector4(0.30, 0.36, 0.41, -0.14), Vector4(0.17, 0.395, 0.455, -0.135),
		Vector4(0.04, 0.427, 0.475, -0.09), Vector4(-0.10, 0.447, 0.495, -0.075),
		Vector4(-0.21, 0.478, 0.539, -0.04), Vector4(-0.32, 0.51, 0.563, 0.025),
		Vector4(-0.37, 0.54, 0.577, 0.037), Vector4(-0.38, 0.48, 0.53, 0.01),
		Vector4(-0.38, 0.001, 0.001, 0.00)]
	for ring: Vector4 in rings:
		var t := smoothstep(-0.30, 0.36, -ring.x)
		for j in SPOKES:
			var a := j * TAU / SPOKES
			var angle := absf(wrapf(a, -PI, PI))
			var front := 1.0 - smoothstep(1.16, 1.46, angle)
			# Six samples per toe across the front of the sole.
			var groove := angle * lerpf(12.0, SPOKES / 6.0, t)
			var cleft := pow(0.5 + 0.5 * cos(groove), 2.8) * front * pow(t, 2.35)
			var toe := pow(0.5 - 0.5 * cos(groove), 1.65) * t * front
			var side := sin(angle) * smoothstep(0.42, 0.97, angle)
			var sweep := angle * 9.0 + 1.1 + 3.7 * t
			var cut := side * pow(0.5 + 0.5 * cos(sweep), 1.7) * (1.0 - 0.84 * t)
			var edge := side * pow(0.5 - 0.5 * cos(sweep), 2.3) * (1.0 - 0.84 * t)
			var depth := 1.0 + 0.048 * toe - 0.20 * cut - 0.34 * cleft + 0.14 * edge
			var p := Vector3(sin(a) * ring.y * 1.055, 0, cos(a) * ring.z) * depth
			p.z += ring.w
			p.y = ring.x + (0.062 * cleft - 0.11 * edge * (1.0 - t)) * smoothstep(0.01, 0.24, ring.y)
			var shade := 0.96 + 0.08 * toe - 0.62 * cleft - 0.54 * cut + 0.08 * edge
			shade *= 0.70 + 0.30 * smoothstep(-0.39, -0.18, p.y)
			if hind:
				p *= Vector3(0.62, 0.70, 0.67)
				p.y += 0.006
			_sample(p, shade, a, t)
	return _surface()


func _sample(p: Vector3, shade: float, angle: float, along: float) -> void:
	_points.append(p)
	_uv.append(Vector2(along, angle / TAU))
	_finish.append(Vector2(Finish.SAND, shade))


func _surface() -> ArrayMesh:
	for n in _points.size():
		var j := n % SPOKES
		var next := n + 1 if j < SPOKES - 1 else n + 1 - SPOKES
		var prev := n - 1 if j > 0 else n - 1 + SPOKES
		var up := n - SPOKES if n >= SPOKES else n
		var down := n + SPOKES if n + SPOKES < _points.size() else n
		var across := _points[next] - _points[prev]
		var along := _points[down] - _points[up]
		_normals.append(along.cross(across).normalized())
		if n >= SPOKES:
			_indices.append_array(PackedInt32Array([up, next, n, up, next - SPOKES, next]))
	return _finish_mesh()
