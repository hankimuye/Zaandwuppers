extends Node3D
## One batch of displaced sand. The guard supplies distance down the committed
## line, the final heave and the eruption clock. No simulation or collision here.
const SAND := [Color("9a441e"), Color("cb6421"), Color("ed9436"), Color("ffc052"), Color("ffe292")]
const PITCH := 0.24
const SLICES := 25
const CROWN := 28
const SPRAY := 54
const ERUPTION := 80
const TRAIL := CROWN + SPRAY
const FAN := TRAIL + SLICES * 3
var _chips := MultiMesh.new()
var _clock := 0.0


func _ready() -> void:
	hide()
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_chips.transform_format = MultiMesh.TRANSFORM_3D
	_chips.use_colors = true
	_chips.mesh = _clod()
	_chips.instance_count = FAN + ERUPTION
	for i in _chips.instance_count:
		_chips.set_instance_color(i, SAND[(i * 3 + floori(i / 7.0)) % SAND.size()])
	_chips.set_instance_color(0, Color("632e20"))
	for i in SLICES:
		var index := TRAIL + i * 3
		_chips.set_instance_color(index, Color("422222"))
		_chips.set_instance_color(index + 1, SAND[1])
		_chips.set_instance_color(index + 2, SAND[2])
	var bank := MultiMeshInstance3D.new()
	bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bank.multimesh = _chips
	add_child(bank)


func _clod() -> ArrayMesh:
	var ochre := StandardMaterial3D.new()
	ochre.vertex_color_use_as_albedo = true
	ochre.vertex_color_is_srgb = true
	ochre.roughness = 1.0
	var stone := SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	stone.set_material(ochre)
	stone.set_smooth_group(-1)
	# The same asymmetric facets form the fissure, crust and airborne grit.
	var belt: Array[Vector3] = []
	for i in 7:
		var a := i * TAU / 7.0
		belt.append(Vector3(cos(a) * 0.5, sin(3 * a) * 0.11, sin(a) * 0.5))
	for i in 7:
		var next := (i + 1) % 7
		stone.add_vertex(Vector3(-0.1, 0.5, 0.08))
		stone.add_vertex(belt[i])
		stone.add_vertex(belt[next])
		stone.add_vertex(Vector3(0.09, -0.5, -0.07))
		stone.add_vertex(belt[next])
		stone.add_vertex(belt[i])
	stone.generate_normals()
	return stone.commit()


func reset(origin: Vector3, heading: Vector3) -> void:
	global_transform = Transform3D(Basis.looking_at(heading, Vector3.UP, true), origin)
	_clock = 0.0
	# A short run might expose only the first few stations when the spray
	# starts. Clear the old trail before the whole batch is shown again.
	for i in range(TRAIL, FAN):
		_chips.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	show()
	advance(0.0, 0.0, 0.0, -1.0)


func advance(delta: float, distance: float, tension: float, burst: float) -> void:
	if burst >= 1.0:
		_chips.visible_instance_count = 0
		hide()
		return
	if not visible:
		return
	_clock += delta
	_crease(distance, 1.0 - smoothstep(0.0, 0.98, burst))
	_mound(distance, tension, 1.0 - smoothstep(0.0, 0.24, burst))
	if burst >= 0.0:
		_chips.visible_instance_count = _chips.instance_count
		_eject(distance, burst)


func _put(i: int, p: Vector3, size: Vector3, turn: float, tilt := 0.0) -> void:
	var frame := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tilt)
	_chips.set_instance_transform(i, Transform3D(frame.scaled_local(size), p))


func _crease(distance: float, remaining: float) -> void:
	# Quantise only the cut left behind. Each chip stays at its world
	# station while the ground closes up a few metres behind the burrow.
	var newest := floori(distance / PITCH)
	var count := mini(newest + 1, SLICES)
	_chips.visible_instance_count = TRAIL + count * 3
	for i in count:
		var station := newest - i
		var z := station * PITCH
		var bend := sin(3.86 * station)
		var gap := maxf(0.001, remaining * (1.0 - smoothstep(2.1, SLICES * PITCH, distance - z)))
		var x := bend * 0.073 * gap
		var cut := TRAIL + i * 3
		var shape := Vector3(0.46 + 0.09 * bend, 0.042, 0.52) * gap
		_put(cut, Vector3(x, 0.012 * gap, z), shape, bend * 0.61)
		for j in 2:
			var side := j * 2 - 1
			var noise := sin(station * 2.73 + j * 7)
			var p := Vector3(x + side * (0.25 + 0.073 * noise) * gap, 0.018 * gap, z + noise * 0.04)
			var scale := Vector3(0.32, 0.24 + 0.11 * noise, 0.49) * gap
			_put(cut + 1 + j, p, scale, side * (0.56 + noise * 0.54), 0.29 * noise)


func _mound(z: float, heave: float, strength: float) -> void:
	var weight := maxf(0.001, strength)
	var pulse := heave * (1.0 + 0.11 * sin(_clock * 36.0))
	var lift := 0.27 + 0.28 * pulse
	_put(0, Vector3(0, 0.08 * weight, z), Vector3(1.0, lift * 2.0, 1.35) * weight, 0.2)
	for i in CROWN - 1:
		var theta := i * 2.4
		var side := cos(theta)
		var r := 0.16 + 0.104 * (i % 4)
		var h := lift * (1.24 - r * 1.99) + 0.048 * sin(theta + 23.0 * _clock)
		var at := Vector3(side * r, h * weight, z + 1.25 * sin(theta) * r)
		_put(i + 1, at, Vector3(0.34, 0.32 + 0.08 * heave, 0.40) * weight,
				theta + 0.58 * pulse, 0.4 * sin(theta + z * 6.0))
	for i in SPRAY:
		var t := fposmod(_clock * 2.81 + i * 0.618, 1.0)
		var side := (i % 2) * 2 - 1
		var x := side * (0.12 + t * (0.43 + 0.10 * cos(2.7 * i)))
		var y := lift * (1.0 - t) + t * (1.0 - t) * (1.65 + 0.7 * sin(i) + 1.45 * pulse)
		var size := maxf(0.001, weight * sin(PI * t) * (0.076 + 0.045 * sin(i * 2.9)))
		var at := Vector3(x, y * weight, z - t * 0.9 + 0.37 * cos(i))
		_put(CROWN + i, at, Vector3(size, size * 1.3, size), i, 5.0 * t)


func _eject(z: float, progress: float) -> void:
	# Two fans leave the face and the water target clear between them.
	for i in ERUPTION:
		var t := clampf(progress * (1.12 + 0.05 * (i % 7)) - (i % 5) * 0.029, 0.0, 1.0)
		var side := (i % 2) * 2 - 1
		var x := side * (0.36 + t * (1.21 + 0.57 * sin(i * 2.4)))
		var y := 4.0 * t * (1.0 - t) * (1.06 + 0.69 * cos(1.8 * i))
		var at := Vector3(x, y, z + (t + 0.28) * sin(i * 3.7))
		var size := maxf(0.001, (0.072 + 0.050 * sin(i)) * smoothstep(0.0, 0.10, t) * (1.0 - t * t))
		_put(FAN + i, at, Vector3(size, size * 1.74, size), i, 6.0 * t)
