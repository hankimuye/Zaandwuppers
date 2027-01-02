extends SceneTree
## Inspect the live rigs without running a level or requiring a GPU.
const GuardView := preload("res://campaign/sand_guard_view.gd")
const VIEWS := ["korrel", "drulepuul", "apien", "mogge", "kraolesketer", "zaandwupper",
		"kiln_keeper", "logger", "inkel", "funnel_skipper", "pinnevoegel", "beddezeiker",
		"oorwurm", "skallebieter", "vaak"]
# Loose regression limits, with room for the Skallebieter's nineteen segments.
const MAX_VISIBLE_PARTS := 160
const MAX_VISIBLE_TRIANGLES := 80000
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


# Check each mesh once, including hidden lids and other alternate pose pieces.
func _triangles(mesh: Mesh) -> int:
	var count := 0
	for i in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(i)
		if a[Mesh.ARRAY_NORMAL] == null or a[Mesh.ARRAY_INDEX] == null:
			return -1
		var points: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		if points.is_empty() or points.size() != normals.size() \
				or indices.is_empty() or indices.size() % 3 != 0:
			return -1
		for j in points.size():
			if not points[j].is_finite() or not normals[j].is_finite() or normals[j].is_zero_approx():
				return -1
		for j in indices:
			if j < 0 or j >= points.size():
				return -1
		for channel in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
			if a[channel] != null:
				for uv: Vector2 in a[channel]:
					if not uv.is_finite():
						return -1
		count += indices.size() / 3
	return count


func _finite_pose(parts: Array[Node]) -> bool:
	for part: MeshInstance3D in parts:
		if not part.global_transform.is_finite():
			return false
	return true


func _inspect(id: String) -> void:
	var model := load("res://campaign/%s_view.gd" % id)
	if not model:
		_check(false, id + " missing view")
		return
	var a: GuardView = model.new()
	var b: GuardView = model.new()
	root.add_child(a)
	root.add_child(b)
	if id == "drulepuul":
		a.animate(0, 0, Vector3.ZERO, 0, false, 0, Color.WHITE)
	var shared := a._meshes.has(&"eyes")
	for key in a._meshes:
		shared = shared and a._meshes[key] == b._meshes.get(key)
	_check(shared and a._sand != b._sand, id + " shared sculpts, individual materials")

	var parts := a.find_children("*", "MeshInstance3D", true, false)
	var eyes := a._open.get_child(0) as MeshInstance3D if a._open.get_child_count() else null
	var checked := {}
	var renders_sand := false
	var visible := 0
	var triangles := 0
	for part: MeshInstance3D in parts:
		var mesh := part.mesh
		if not mesh:
			_check(false, "%s empty mesh at %s" % [id, a.get_path_to(part)])
			continue
		if not checked.has(mesh):
			checked[mesh] = _triangles(mesh)
			if checked[mesh] <= 0:
				_check(false, "%s invalid geometry at %s" % [id, a.get_path_to(part)])
		# Count each visible repetition, even if a single mesh drives all legs.
		if part.is_visible_in_tree():
			renders_sand = renders_sand or part.material_override == a._sand
			visible += 1
			triangles += checked[mesh]
	_check(visible <= MAX_VISIBLE_PARTS and triangles > 0 and triangles <= MAX_VISIBLE_TRIANGLES,
			"%s idle, %d visible parts, %d triangles" % [id, visible, triangles])
	_check(eyes and eyes.is_visible_in_tree() and eyes.mesh == a._meshes.get(&"eyes")
			and renders_sand and a._sand.shader and _finite_pose(parts),
			id + " awake pose")

	b.set_wetness(0.0)
	a.dampen(0.5, 1)
	a.advance_hit(0.06)
	_check(a._sand.get_shader_parameter("wet") == 0.5 and _finite_pose(parts), id + " wet hit")
	a.doze()
	if id == "apien":
		a.tumble(1.5)
	else:
		a.settle(1.5)
	_check(not a._open.is_visible_in_tree() and _finite_pose(parts)
			and a._sand.get_shader_parameter("wet") == 1.0
			and b._open.is_visible_in_tree() and b._sand.get_shader_parameter("wet") == 0.0,
			id + " only the soaked creature sleeps")
	a.free()
	b.free()


func _run() -> void:
	for id in VIEWS:
		_inspect(id)
	print("Creature meshes ", VIEWS.size(), " species, ", failures, " failures")
	quit(1 if failures else 0)
