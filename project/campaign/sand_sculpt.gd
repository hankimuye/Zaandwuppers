extends RefCounted
## Shared profile builder. Each species caches its own finished ArrayMeshes.
## Profiles run along local +Z. Each section gives distance, lateral offset, lift,
## half-width, half-height and the amount of light reaching the recess.
## IRIS is reserved for elongated eyes, separate from amber warning lights.
enum Finish { SAND, NACRE, SOCKET, AMBER, HEMP, BRASS, CLUMP, PLUME, IRIS }
# Repeated plates can keep their authored spans while still using the
# smoother normals. The meshes are generated once per species.
var _refine := true
var _points := PackedVector3Array()
var _normals := PackedVector3Array()
var _uv := PackedVector2Array()
var _finish := PackedVector2Array()
var _indices := PackedInt32Array()


func _finish_mesh(colours := PackedColorArray()) -> ArrayMesh:
	var arrays := _take_arrays()
	if not colours.is_empty():
		arrays[Mesh.ARRAY_COLOR] = colours
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# The climber binds its tail rings to a skeleton before creating the surface.
func _take_arrays() -> Array:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_TEX_UV2] = _finish
	arrays[Mesh.ARRAY_INDEX] = _indices
	_points = PackedVector3Array()
	_normals = PackedVector3Array()
	_uv = PackedVector2Array()
	_finish = PackedVector2Array()
	_indices = PackedInt32Array()
	return arrays


func _frame(at: Vector3, axis: Vector3, up := Vector3.UP) -> Transform3D:
	var z := axis.normalized()
	var x := up.cross(z).normalized()
	return Transform3D(Basis(x, z.cross(x), z), at)


# Split broad curved spans once, preserving the original profile and UV
# landmarks. Limit each tangent to avoid overshooting at a tip or a crease.
func _slope(left: float, right: float) -> float:
	return 2.0 * left * right / (left + right) if left * right > 0 else 0.0


func _between(rows: Array, i: int) -> Array:
	var a: Array = rows[i]
	var b: Array = rows[i + 1]
	var mid := []
	for k in 6:
		var step: float = b[k] - a[k]
		var outgoing := _slope(a[k] - rows[i - 1][k], step) if i > 0 else step
		var incoming := _slope(step, rows[i + 2][k] - b[k]) if i + 2 < rows.size() else step
		mid.append(0.5 * (a[k] + b[k]) + 0.125 * (outgoing - incoming))
	return mid


func _loft(sections: Array, frame := Transform3D.IDENTITY, finish := Finish.SAND, sides := 16) -> void:
	var base := _points.size()
	# Leave tiny fittings and already dense profiles at their authored count.
	var curved := _refine and sides >= 10 and sections.size() >= 4 and sections.size() <= 10 \
			and finish in [Finish.SAND, Finish.NACRE, Finish.PLUME, Finish.IRIS]
	for i in sections.size():
		var row: Array = sections[i]
		var along := float(i) / (sections.size() - 1)
		_section(row, frame, finish, sides, along)
		if curved and i + 1 < sections.size():
			var next: Array = sections[i + 1]
			var run: float = next[0] - row[0]
			var span := maxf(maxf(row[3], row[4]), maxf(next[3], next[4]))
			if (run > 0.09 and span >= 0.08) or finish == Finish.IRIS:
				_section(_between(sections, i), frame, finish, sides, (i + 0.5) / (sections.size() - 1))
	var last := _points.size() - sides
	for start in range(base, last + 1, sides):
		for j in sides:
			var n := start + j
			var next := start + (j + 1) % sides
			var tangent := _points[next] - _points[start + (j + sides - 1) % sides]
			# Equal weight to both adjacent slopes even beside narrow bevels.
			var path := Vector3.ZERO
			if start < last:
				path += (_points[n + sides] - _points[n]).normalized()
			if start > base:
				path += (_points[n] - _points[n - sides]).normalized()
				_indices.append_array(PackedInt32Array([n-sides, n, next, n-sides, next, next-sides]))
			_normals.append(tangent.cross(path).normalized())


func _section(row: Array, frame: Transform3D, finish: int, sides: int, along: float) -> void:
	for j in sides:
		var a := TAU * j / sides
		var x := cos(a)
		var y := sin(a)
		# Broad wind wear follows the length of the piece, independent of tessellation.
		var radius := 1.0
		if finish == Finish.SAND:
			radius += 0.026 * sin(4 * a + along * 2.6) + 0.012 * cos(6 * a - along * 2.9)
		var vertex := Vector3(row[1] + row[3] * x * radius, row[2] + row[4] * y * radius, row[0])
		_points.append(frame * vertex)
		_uv.append(Vector2(along, y if finish == Finish.IRIS else x))
		_finish.append(Vector2(finish, row[5]))


# Tapering, overlapping mussel valves. The growth lines follow each valve's own UVs.
func _mussel(hinge: Vector3, lip: Vector3, width: float, up := Vector3.UP) -> void:
	var length := hinge.distance_to(lip)
	_loft([[0, 0, 0, 0.002, 0.002, 0.46],
		[length*0.21, 0, width*0.19, width*0.61, width*0.29, 0.67],
		[length*0.47, 0, width*0.26, width*0.89, width*0.37, 0.95],
		[length*0.71, 0, width*0.2, width, width*0.30, 1],
		[length*0.89, 0, width*0.09, width*0.74, width*0.18, 1],
		[length, 0, 0, 0.002, 0.002, 1]], _frame(hinge, lip - hinge, up), Finish.NACRE, 12)
