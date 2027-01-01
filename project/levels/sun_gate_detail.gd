@tool
extends MultiMeshInstance3D
## Low relief confined to the entry, vault and mill wall. The stone behind
## the relief supplies all collision and shadows. One batch of coloured cuts.
const UMBER := Color("754333")
const CLAY := Color("b76e43")
const SAND := Color("e6ad76")
const LIME := Color("f6d69d")
const SHADE := Color("182e38")
const SEA := Color("23616a")
const PATINA := Color("39887c")
const BRASS := Color("be8040")
const LIGHT := Color("ffc366")
const AMBER := Color("ffe397")
var _parts := []
var _face := Transform3D.IDENTITY


func _ready() -> void:
	_procession()
	_portal(10.5, 0)
	_portal(54, PI)
	_vault()
	var stone := BoxMesh.new()
	var surface := StandardMaterial3D.new()
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 0.84
	stone.material = surface
	var batch := MultiMesh.new()
	batch.mesh = stone
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.instance_count = _parts.size()
	for i in _parts.size():
		batch.set_instance_transform(i, _parts[i][0])
		batch.set_instance_color(i, _parts[i][1])
	multimesh = batch
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_parts.clear()


func _cut(at: Vector3, size: Vector3, tint: Color, roll := 0.0, yaw := 0.0) -> void:
	var axes := Basis.from_euler(Vector3(0, yaw, roll)).scaled_local(size)
	_parts.append([_face * Transform3D(axes, at), tint])


# A jointed archivolt above the window or around the carved sun.
func _arc(at: Vector3, radius: float, band: float, half := false) -> void:
	for i in (12 if half else 24):
		var angle := (i + 0.5) * PI / 12
		var point := at + Vector3(cos(angle), sin(angle), 0) * radius
		_cut(point, Vector3(radius * 0.252, band, 0.072), BRASS if i % 2 else LIGHT, angle - PI/2)


func _procession() -> void:
	for side in [-1, 1]:
		# Two flush mosaic strips leave the centre clear at the starting line.
		var x: float = side * 2.26
		_cut(Vector3(x, 0.005, 43), Vector3(0.49, 0.01, 18), SEA)
		for edge in [-0.19, 0.19]:
			_cut(Vector3(x+edge, 0.012, 43), Vector3(0.05, 0.008, 18), LIGHT)
		for i in 30:
			_cut(Vector3(x, 0.014, 34.3 + i*0.6), Vector3(0.17, 0.01, 0.17),
					LIME if i%2 else PATINA, 0, PI/4)
	# Work in each wall's local plane. Recesses alternate with fluted piers.
	for side in [-1, 1]:
		_face = Transform3D(Basis(Vector3.UP, -side * PI/2), Vector3(side * 6, 0, 43))
		for y in [0.78, 5.94]:
			_cut(Vector3(0, y, 0.02), Vector3(18, 0.21, 0.12), SEA)
			_cut(Vector3(0, y+0.12, 0.04), Vector3(18, 0.056, 0.15), BRASS)
		for i in 5:
			var u := (i - 2) * 4.26
			_cut(Vector3(u, 3.4, 0.06), Vector3(0.76, 5.62, 0.20), CLAY)
			for k in [-1, 0, 1]:
				_cut(Vector3(u+k*0.23, 3.4, 0.18), Vector3(0.16, 4.68, 0.12), SAND)
			for y in [0.87, 5.87]:
				_cut(Vector3(u, y, 0.12), Vector3(0.97, 0.42, 0.33), LIME)
				_cut(Vector3(u, y, 0.15), Vector3(1.02, 0.16, 0.36), PATINA)
				_cut(Vector3(u, y, 0.33), Vector3(0.24, 0.24, 0.06), LIGHT, PI/4)
		for i in 4:
			_window((i - 1.5) * 4.26)


func _window(x: float) -> void:
	_cut(Vector3(x, 3.24, 0.02), Vector3(1.46, 2.12, 0.08), UMBER)
	_cut(Vector3(x, 3.31, 0.06), Vector3(1.28, 1.98, 0.07), SHADE)
	for i in range(-4, 5):
		var h := sqrt(0.41 - 0.0225*i*i)
		_cut(Vector3(x+i*0.15, 4.27+h/2, 0.06), Vector3(0.15, h, 0.054), SHADE)
	_arc(Vector3(x, 4.3, 0.14), 0.72, 0.22, true)
	for side in [-1, 1]:
		_cut(Vector3(x+side*0.72, 3.26, 0.12), Vector3(0.2, 2.1, 0.16), LIME)
		_cut(Vector3(x+side*0.60, 3.27, 0.14), Vector3(0.07, 2.13, 0.15), SEA)
		_cut(Vector3(x, 3.27, 0.11), Vector3(0.046, 0.53, 0.043), PATINA, side * PI/4)
	for i in [-2, -1, 1, 2]:
		_cut(Vector3(x+i*0.23, 3.28, 0.116), Vector3(0.042, 2.02, 0.04), PATINA)
	for y in [2.22, 4.29]:
		_cut(Vector3(x, y, 0.11), Vector3(1.83, 0.17, 0.34), SEA)
		_cut(Vector3(x, y+0.10, 0.13), Vector3(1.91, 0.06, 0.39), LIME)


func _portal(z: float, yaw: float) -> void:
	_face = Transform3D(Basis(Vector3.UP, yaw), Vector3(0, 0, z))
	_cut(Vector3(0, 0.01, 0.33), Vector3(3.63, 0.02, 0.68), SEA)
	for d in [0.1, 0.54]:
		_cut(Vector3(0, 0.021, d), Vector3(3.61, 0.008, 0.074), LIGHT)
	for side in [-1, 1]:
		var x: float = side * 1.97
		_cut(Vector3(x, 1.85, 0.054), Vector3(0.47, 3.7, 0.16), UMBER)
		_cut(Vector3(x, 1.85, 0.14), Vector3(0.36, 3.58, 0.11), SEA)
		for dx in [-0.13, 0.13]:
			_cut(Vector3(x+dx, 1.85, 0.20), Vector3(0.04, 3.4, 0.08), BRASS)
		for y in [0.24, 3.50]:
			_cut(Vector3(x, y, 0.13), Vector3(0.61, 0.45, 0.33), LIME)
			_cut(Vector3(x, y, 0.18), Vector3(0.67, 0.12, 0.35), BRASS)
		_lamp(x, 2.24)
	_cut(Vector3(0, 3.77, 0.10), Vector3(4.62, 0.17, 0.29), SHADE)
	_cut(Vector3(0, 3.91, 0.1), Vector3(4.82, 0.15, 0.41), LIME)
	for i in range(-5, 6):
		_cut(Vector3(i*0.39, 3.76, 0.25), Vector3(0.17, 0.17, 0.07), LIGHT, PI/4)


func _lamp(x: float, y: float) -> void:
	var hub := Vector3(x, y, 0.38)
	_cut(Vector3(x, y, 0.14), Vector3(0.18, 0.48, 0.36), SHADE)
	_cut(hub, Vector3(0.32, 0.55, 0.29), AMBER)
	for side in [-1, 1]:
		_cut(hub + Vector3(0.135*side, 0, 0.16), Vector3(0.04, 0.6, 0.07), SHADE)
		_cut(hub + Vector3(0, 0.305*side, 0), Vector3(0.42, 0.095, 0.41), BRASS)
		_cut(hub + Vector3(0, 0.39*side, 0), Vector3(0.31, 0.09, 0.32), SHADE)
		_cut(hub + Vector3(0, 0.51*side, 0), Vector3(0.14, 0.16, 0.14), BRASS)
		_cut(hub + Vector3(0, 0, 0.16), Vector3(0.031, 0.38, 0.033), SEA, side*0.66)


func _vault() -> void:
	_face = Transform3D.IDENTITY
	for side in [-1, 1]:
		var x: float = side * 3.45
		_arc(Vector3(x, 2.17, 10.74), 0.63, 0.12)
		_cut(Vector3(x, 2.17, 10.73), Vector3(0.69, 0.69, 0.10), BRASS, PI/4)
		_cut(Vector3(x, 2.17, 10.80), Vector3(0.48, 0.48, 0.08), SEA, PI/4)
		_cut(Vector3(x, 2.17, 10.86), Vector3(0.25, 0.25, 0.06), LIGHT, PI/4)
		for y in [0.78, 3.60]:
			_cut(Vector3(x, y, 10.56), Vector3(3.03, 0.14, 0.16), SEA)
		_cut(Vector3(1.66*side, 2.2, 6.8), Vector3(0.09, 4.4, 0.22), PATINA)
		_cut(Vector3(1.38*side, 1.5, 8.6), Vector3(0.09, 3.0, 0.22), PATINA)
		_cut(Vector3(1.48*side, 1.72, 5.33), Vector3(0.11, 3.44, 0.17), BRASS)
	_face.origin.z = 5.28
	for side in [-1, 1]:
		_lamp(1.24*side, 2.16)
