extends Node3D
## Cosmetic jet and surface splash. Only a confirmed shot can start this effect.
const LIFETIME := 0.20
const DROPS := 16
const FOAM := 10
var _jet := MeshInstance3D.new()
var _drops: Array[MeshInstance3D] = []
var _time := LIFETIME
var _impact := Vector3.ZERO
var _normal := Vector3.ZERO
var _start := Vector3.ZERO
var _width := 1.0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("07afd8")
	water.emission_enabled = true
	water.emission = Color("069ce9")
	water.emission_energy_multiplier = 0.24
	var stream := CylinderMesh.new()
	stream.bottom_radius = 0.0028
	stream.top_radius = 0.026
	stream.height = 1.0
	stream.material = water
	_jet.mesh = stream
	_jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_jet)
	var bead := SphereMesh.new()
	bead.radius = 0.038
	bead.height = 0.076
	bead.radial_segments = 8
	bead.rings = 4
	bead.material = water
	var white := StandardMaterial3D.new()
	white.albedo_color = Color("c2fbff")
	for i in DROPS + FOAM:
		var drop := MeshInstance3D.new()
		if i % 2:
			drop.material_override = white
		drop.mesh = bead
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_drops.append(drop)
		add_child(drop)
	hide()


func show_shot(start: Vector3, point: Vector3, normal: Vector3, strength: int) -> void:
	_width = 0.54 if strength == 1 else 1.0
	_start = start
	_impact = point
	_normal = normal
	_time = 0.0
	show()
	advance(0.0)


func advance(delta: float) -> void:
	if not visible:
		return
	_time += delta
	if _time >= LIFETIME:
		hide()
		return
	var t := _time / LIFETIME
	var tail := _start.lerp(_impact, smoothstep(0.46, 0.84, t))
	var direction := _impact - tail
	_jet.visible = direction.length() > 0.01
	if _jet.visible:
		_jet.position = (tail + _impact) * 0.5
		_jet.basis = Basis(Quaternion(Vector3.UP, direction.normalized())).scaled_local(
				Vector3(_width, direction.length(), _width))
	# Foam breaks off the stream as it travels towards the impact.
	for i in FOAM:
		var foam := _drops[DROPS + i]
		foam.visible = _jet.visible
		var f := (i + 1.0) / (FOAM + 1)
		var trail := lerpf(f * f, f, t)
		foam.position = tail.lerp(_impact, trail)
		foam.position += Vector3(cos(i * 2.4), sin(i * 2.4), 0.0) * (0.008 + 0.16 * trail) * (1.0 - t) * _width
		foam.scale = Vector3.ONE * (0.06 + 0.85 * trail) * (1.0 - t) * _width
	for i in DROPS:
		var drop := _drops[i]
		drop.visible = not _normal.is_zero_approx()
		if drop.visible:
			var offset := Vector3(cos(i * 2.4), sin(i * 2.4), sin(i * 4.1))
			var velocity := (offset.slide(_normal) + _normal * 0.65) * (3.2 + i % 4)
			drop.position = _impact + velocity * _time * _width + Vector3.DOWN * (4.9 * _time * _time)
			drop.scale = Vector3.ONE * (1.0 - t) * (1.0 + i % 3 * 0.55) * _width
