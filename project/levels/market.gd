@tool
extends "res://levels/courtyard.gd"
## Reusable market stalls, ironbound chests and batched metalwork.
const MASONRY := preload("res://levels/quay_stone.gdshader")
const OAK := Color("71482e")
const OIL := Color("452d23")
const IRON := Color("363c3b")
const BRASS := Color("c48c49")
const SALT := Color("d9b781")
const VERDIGRIS := Color("426d69")
const COPPER := Color("a35934")
const CANVAS := [Color("923f2a"), Color("c89456"), Color("23555c")]
var _trim := []
var _buckets := []
var _bands := []


# The two tile pieces meet edge to edge on the shortened riser. Only
# the downhill lip projects, keeping the top landing clear.
func _tread(base: Vector3, heading: Vector3, span: Vector3, height: float,
		masonry: Color, tile: Color) -> void:
	const CAP := 0.07
	const LIP := 0.025
	var riser := Vector3.UP * (height - CAP)
	_slat(base + riser * 0.5, span + riser, masonry)
	# A contrasting edge keeps the individual steps legible looking down.
	const EDGE := 0.055
	var depth := span.dot(heading.abs())
	var tread := Vector3.UP * CAP + heading.cross(Vector3.UP).abs() * 0.05
	var top := base + Vector3.UP * (height - CAP * 0.5)
	_slat(top + heading * (EDGE * 0.5), span + tread - heading.abs() * EDGE,
			tile.lerp(masonry, 0.18))
	var nose := top - heading * ((depth - EDGE + LIP) * 0.5)
	_slat(nose, span + tread - heading.abs() * (depth - EDGE - LIP),
			tile.lerp(masonry, 0.56))


func _chest(x: float, z: float) -> void:
	# Dark iron fittings distinguish fixed cargo chests from breakable crates.
	_block(Vector3(x, 0.65, z), Vector3(2.5, 1.3, 1.6), OIL, true)
	for i in 5:
		_slat(Vector3(x, 0.15 + 0.232 * i, z), Vector3(2.52, 0.222, 1.62),
				OAK.lightened(0.03 * (i % 3)))
	for i in range(-2, 3):
		_slat(Vector3(x + 0.508 * i, 1.28, z), Vector3(0.5, 0.06, 1.65), OAK.lightened(0.15))
	for s in [-1, 1]:
		var strap: float = x + s * 0.92
		_slat(Vector3(strap, 0.66, z), Vector3(0.14, 1.34, 1.67), IRON)
		for y in [0.15, 0.98, 1.23]:
			_slat(Vector3(strap, y, z), Vector3(0.056, 0.056, 1.70), BRASS, PI / 4)
	for y in [0.09, 1.1]:
		_slat(Vector3(x, y, z), Vector3(2.54, 0.112, 1.65), IRON)
	_slat(Vector3(x, 1.01, z), Vector3(0.23, 0.47, 1.69), BRASS)
	_slat(Vector3(x, 0.92, z), Vector3(0.12, 0.1, 1.72), IRON)


func _stall(side: int, z: float, paint: Color, wall_x := 0.0) -> void:
	var edge := wall_x * side if wall_x != 0.0 else 12.0
	var x := side * (edge - 1.1)
	_block(Vector3(x, 0.59, z), Vector3(2.2, 1.18, 6.4), OIL, true)
	for i in range(-10, 11):
		_slat(Vector3((edge - 2.2) * side, 0.6, z + 0.303 * i), Vector3(0.06, 1.11, 0.294),
				OAK.lightened(0.022 * posmod(i * 3, 5)))
	_slat(Vector3(x, 1.15, z), Vector3(2.34, 0.09, 6.52), Color("99643c"))
	_slat(Vector3((edge - 2.25) * side, 0.16, z), Vector3(0.11, 0.16, 6.44), OIL)
	for s in [-1, 1]:
		var post := Vector3(side * (edge - 2.09), 2.31, z + s * 3.04)
		_block(post, Vector3(0.18, 2.26, 0.18), OIL, true)
		_slat(post + Vector3.UP * 0.77, Vector3(0.14, 0.14, 1.08), OAK, 0, s * 0.73)
		_slat(post + Vector3(-side * 0.06, 0.89, 0), Vector3(2.29, 0.1, 0.13), OAK)
		_slat(post + Vector3.UP * 0.51, Vector3(0.21, 0.14, 0.21), BRASS)
	_slat(Vector3((edge - 2.95) * side, 3.15, z), Vector3(0.21, 0.17, 6.76), OIL)
	# A sloping tensioned sail with a narrow weathered hem.
	for i in 5:
		var t := (i + 0.5) / 5.0
		var y := 3.26 + 0.96 * t * t
		var pitch := atan(1.92 * t / 3.33)
		_slat(Vector3(side * (edge - 3.25 + 3.33 * t), y, z), Vector3(0.68 / cos(pitch), 0.07, 6.62),
				paint, side * pitch)
	_slat(Vector3((edge - 3.24) * side, 3.09, z), Vector3(0.06, 0.35, 6.62), paint)
	_slat(Vector3((edge - 3.24) * side, 2.97, z), Vector3(0.07, 0.035, 6.64), SALT)
	for i in range(-2, 3):
		var width := 0.74 + 0.12 * posmod(i + side + int(z), 3)
		var p := Vector3(side * (edge - 1.53 + 0.14 * (i % 2)), 1.2, z + i * 1.07)
		_pail(p, width, OAK if i % 2 else COPPER, -side * PI / 2)


func _pail(at: Vector3, width: float, paint: Color, yaw := 0.0) -> void:
	var frame := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * width), at)
	_buckets.append([frame.scaled_local(Vector3(1, 0.65, 1)).translated(Vector3.UP * width * 0.325), paint])
	for i in 3:
		var d: float = [1.03, 1.08, 0.94][i]
		var y: float = [0.57, 0.63, 0.66][i]
		var tone: Color = [IRON, BRASS, OIL][i]
		_bands.append([frame.translated_local(Vector3.UP * y).scaled_local(Vector3(d, 0.055, d)), tone])
	_bands.append([frame.translated_local(Vector3.UP * 0.10).scaled_local(Vector3(0.91, 0.054, 0.91)), IRON])
	_bands.append([frame.translated_local(Vector3.UP * 0.66).scaled_local(Vector3(1.04, 0.038, 1.04)), COPPER])
	# The handle bows forward to wrap around the tapered sides.
	var prev := Vector3(0.496, 0.52, 0)
	for i in range(1, 13):
		var a := PI * i / 12.0
		var p := Vector3(0.496 * cos(a), 0.52 - 0.32 * sin(a), 0.49 * sin(a))
		var basis := Basis.looking_at(p - prev, Vector3.UP)
		var size := Vector3(0.055, 0.055, prev.distance_to(p) + 0.008)
		_trim.append([frame * Transform3D(basis.scaled_local(size), (p + prev) / 2), IRON])
		prev = p


func _slat(at: Vector3, size: Vector3, paint: Color, roll := 0.0, pitch := 0.0, yaw := 0.0) -> void:
	var basis := Basis.from_euler(Vector3(pitch, yaw, roll))
	_trim.append([Transform3D(basis.scaled_local(size), at), paint])


func _drum(bottom: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 20
	return mesh


# One draw per kind of static detail. Only walls, posts and counters need physics.
func _batch(mesh: PrimitiveMesh, items: Array) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.material = material
	var data := MultiMesh.new()
	data.mesh = mesh
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = items.size()
	for i in items.size():
		data.set_instance_transform(i, items[i][0])
		data.set_instance_color(i, items[i][1])
	var node := MultiMeshInstance3D.new()
	node.multimesh = data
	add_child(node)
	items.clear()


# Retain the old gatehouse as a boarded entrance. The new exit backs onto
# solid masonry and faces the room along local +Z, on a cardinal axis.
func _side_exit(at: Vector3, yaw: float, paint: Color) -> void:
	var start: Vector3 = $ExitGate.position
	_block(start + Vector3(0, 1.5, 0.14), Vector3(2.8, 3, 0.28), OIL, true)
	for i in range(-3, 4):
		_slat(start + Vector3(i * 0.4, 1.5, -0.035), Vector3(0.38, 3, 0.08),
				OAK.lightened(0.03 * (i % 3)))
	for y in [0.35, 2.65]:
		_slat(start + Vector3(0, y, -0.11), Vector3(3.2, 0.22, 0.11), IRON)
		for x in [-1.47, 1.47]:
			_slat(start + Vector3(x, y, -0.18), Vector3(0.09, 0.09, 0.06), BRASS, PI/4)
	_slat(start + Vector3(0, 1.5, -0.20), Vector3(3.62, 0.23, 0.14), OIL, 0.72)

	$ExitGate.position = at
	$ExitGate.rotation.y = yaw
	var facing := Basis(Vector3.UP, yaw)
	for s in [-1, 1]:
		var pier := at + facing * Vector3(s * 2.15, 0, 0)
		_block(pier + facing * Vector3(0, 1.5, -1.08), (facing * Vector3(1.5, 3, 2.34)).abs(), paint, true)
		_slat(pier + facing * Vector3(0, 1.55, 0.1), Vector3(0.44, 2.9, 0.08), OIL, 0, 0, yaw)
		for y in [0.3, 2.7]:
			_slat(pier + facing * Vector3(0, y, 0.15), Vector3(0.3, 0.3, 0.08), BRASS, PI/4, 0, yaw)
	_block(at + facing * Vector3(0, 3.55, -1.14), (facing * Vector3(5.8, 1.1, 2.22)).abs(), paint, true)
	_slat(at + facing * Vector3(0, 3.83, -0.91), Vector3(6.08, 0.16, 2.64), BRASS, 0, 0, yaw)
	_slat(at + facing * Vector3(0, 4.12, -0.91), Vector3(6.26, 0.21, 2.67), OIL, 0, 0, yaw)
