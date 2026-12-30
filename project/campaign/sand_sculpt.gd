extends RefCounted
## Shared profile builder. Each species caches its own finished ArrayMeshes.
## Profiles run along local +Z. Each section gives distance, lateral offset, lift,
## half-width, half-height and the amount of light reaching the recess.
enum Finish { SAND, NACRE, SOCKET, AMBER, HEMP, BRASS, CLUMP, PLUME }
var _points := PackedVector3Array()
var _normals := PackedVector3Array()
var _uv := PackedVector2Array()
var _finish := PackedVector2Array()
var _indices := PackedInt32Array()


func _finish_mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_TEX_UV2] = _finish
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_points.clear()
	_normals.clear()
	_uv.clear()
	_finish.clear()
	_indices.clear()
	return mesh


func _frame(at: Vector3, axis: Vector3, up := Vector3.UP) -> Transform3D:
	var z := axis.normalized()
	var x := up.cross(z).normalized()
	return Transform3D(Basis(x, z.cross(x), z), at)


func _loft(sections: Array, frame := Transform3D.IDENTITY, finish := Finish.SAND, sides := 16) -> void:
	var base := _points.size()
	for i in sections.size():
		var row: Array = sections[i]
		var along := float(i) / (sections.size() - 1)
		for j in sides:
			var a := TAU * j / sides
			var x := cos(a)
			var y := sin(a)
			var radius := 1.0
			if finish == Finish.SAND:
				# Worn ridges break up the outline without perturbing the joints.
				radius += 0.038 * sin(5 * a + along * 2.6) + 0.022 * cos(9 * a - i * 0.51)
			var vertex := Vector3(row[1] + row[3] * x * radius, row[2] + row[4] * y * radius, row[0])
			_points.append(frame * vertex)
			_uv.append(Vector2(along, x))
			_finish.append(Vector2(finish, row[5]))
	for i in sections.size():
		var start := base + i * sides
		for j in sides:
			var n := start + j
			var next := start + (j + 1) % sides
			var tangent := _points[next] - _points[start + (j + sides - 1) % sides]
			var path := _points[n if i == sections.size()-1 else n+sides] - _points[n if i == 0 else n-sides]
			_normals.append(tangent.cross(path).normalized())
			if i > 0:
				_indices.append_array(PackedInt32Array([n-sides, n, next, n-sides, next, next-sides]))


# Tapering, overlapping mussel valves. The growth lines follow each valve's own UVs.
func _mussel(hinge: Vector3, lip: Vector3, width: float, up := Vector3.UP) -> void:
	var length := hinge.distance_to(lip)
	_loft([[0, 0, 0, 0.002, 0.002, 0.46],
		[length*0.21, 0, width*0.19, width*0.61, width*0.29, 0.67],
		[length*0.47, 0, width*0.26, width*0.89, width*0.37, 0.95],
		[length*0.71, 0, width*0.2, width, width*0.30, 1],
		[length*0.89, 0, width*0.09, width*0.74, width*0.18, 1],
		[length, 0, 0, 0.002, 0.002, 1]], _frame(hinge, lip - hinge, up), Finish.NACRE, 12)
