extends Node3D
## Visual water only. The session has already resolved the shot and its impact.
const Pistol := preload("res://player/water_pistol.gd")
const LIFE := 0.20
const EMISSION := 5.0 / 60.0
const STEPS := 24
const MIST := 16
const SPLASH := 16
const BLUE := Color("087fdb")
const AQUA := Color("38e5ff")
const FOAM := Color("daffff")
const TINTS := [BLUE, AQUA, FOAM]
var _pulses: Array[Pulse] = []
var _water := ImmediateMesh.new()
var _paint := StandardMaterial3D.new()
var _drops := MultiMesh.new()
var _count := 0


class Pulse:
	var slot: int
	var width: float
	var impact: Vector3
	var normal: Vector3
	var flight: float
	var local_path: Vector3
	var time := 0.0
	var emitted := 0.0
	var eye: Vector3
	var first_tip: Vector3
	var last_tip: Vector3
	var last_target: Vector3
	var detached := false
	var depth_ratio: float

	func _init(start: Vector3, point: Vector3, surface: Vector3, strength: int,
			aim: Transform3D, weapon: int) -> void:
		slot = weapon
		width = 1.0 if strength == 1 else 1.55
		impact = point
		normal = surface
		eye = aim.origin
		first_tip = start - eye
		last_tip = first_tip
		last_target = point
		var path := point - start
		flight = clampf(path.length() / 46.0, 0.042, LIFE - EMISSION)
		depth_ratio = 1.0 + path.length() / 0.24
		local_path = aim.basis.transposed() * path

	func step(delta: float, nozzle: Vector3, aim: Transform3D, weapon: int) -> void:
		time += delta
		if slot == Pistol.RIFLE:
			# The pressure pulse has already hit. Leave both ends in world space.
			return
		var shift := eye.distance_to(aim.origin)
		eye = aim.origin
		if detached:
			return
		var path := aim.basis * local_path
		# Never stretch a jet across a switch, teleport or abrupt camera cut.
		if weapon != slot or shift > 0.4 or path.angle_to(last_target - eye - last_tip) > 0.5:
			emitted = maxf(emitted, delta)
			detached = true
			return
		# Keep the spray on the near side of a struck surface during a turn.
		var approach := -normal.dot(path)
		if approach > 0.0:
			path *= clampf(normal.dot(nozzle - impact) / approach, 0.0, 1.0)
		last_tip = nozzle - eye
		last_target = nozzle + path
		emitted = time
		detached = emitted >= EMISSION - 0.00001

	# The first-person nozzle sits just 17 cm from the eye. Space the visible
	# water in perspective so the entire bend stays readable near the gun.
	func fraction(age: float) -> float:
		var u := age / flight
		return u / (u + (1.0 - u) * depth_ratio)

	# Keep the head on the accepted shot. Ease the younger water into the new
	# direction instead of tracing each individual mouse event as a sharp kink.
	func position_at(age: float, released_at := -1.0) -> Vector3:
		var birth := time - age if released_at < 0.0 else released_at
		var progress := clampf(birth / maxf(emitted, 0.00001), 0.0, 1.0)
		var weight := progress * progress
		var start := eye + first_tip.lerp(last_tip, weight)
		var target := impact.lerp(last_target, weight)
		return start.lerp(target, fraction(age)) + Vector3.UP * (4.9 * age * (flight - age))


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_paint.vertex_color_use_as_albedo = true
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	var jet := MeshInstance3D.new()
	jet.mesh = _water
	jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(jet)
	var bead := SphereMesh.new()
	bead.radius = 1.0
	bead.height = 2.0
	bead.radial_segments = 8
	bead.rings = 4
	bead.material = _paint
	_drops.transform_format = MultiMesh.TRANSFORM_3D
	_drops.use_colors = true
	_drops.mesh = bead
	# At the rotary gun's fastest cadence only two pulses overlap per lane.
	_drops.instance_count = 2 * (MIST + SPLASH)
	_drops.visible_instance_count = 0
	var mist := MultiMeshInstance3D.new()
	mist.multimesh = _drops
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mist)
	hide()


func show_shot(start: Vector3, point: Vector3, normal: Vector3, strength: int,
		aim: Transform3D, slot: int) -> void:
	_pulses.append(Pulse.new(start, point, normal, strength, aim, slot))
	show()


func advance(delta: float, nozzle: Vector3, aim: Transform3D, slot: int) -> void:
	_water.clear_surfaces()
	_count = 0
	for i in range(_pulses.size() - 1, -1, -1):
		var pulse := _pulses[i]
		pulse.step(delta, nozzle, aim, slot)
		if pulse.time >= LIFE - 0.00001:
			_pulses.remove_at(i)
			continue
		if pulse.slot == Pistol.RIFLE:
			_pressure(pulse)
		else:
			_stream(pulse)
			_mist(pulse)
		if pulse.time >= pulse.flight and not pulse.normal.is_zero_approx():
			_splash(pulse)
	_drops.visible_instance_count = _count
	visible = not _pulses.is_empty()


# Two crossing strips keep the straight jet visible from other players' angles.
# The bright core breaks into a short curl of droplets around the centre line.
func _pressure(pulse: Pulse) -> void:
	var start := pulse.eye + pulse.first_tip
	var path := pulse.impact - start
	var side := path.cross(pulse.first_tip).normalized()
	var up := side.cross(path).normalized()
	var fade := 1.0 - smoothstep(0.04, LIFE, pulse.time)
	var radius := minf(0.045, 0.003 + path.length() * 0.0016)
	for edge: Vector3 in [side, up]:
		_water.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _paint)
		for j in [-1,0,1]:
			_water.surface_set_color(AQUA if j else FOAM)
			_water.surface_add_vertex(start + edge * 0.002 * j * fade)
			_water.surface_add_vertex(pulse.impact + edge * radius * j * fade)
		_water.surface_end()
	for i in MIST:
		var t := (i+0.5) / MIST
		var spin := t*TAU*2.0 + pulse.time*14.0
		var curl := side*cos(spin) + up*sin(spin)
		var width := lerpf(0.001,radius,t)
		_drop(start + path*t + curl*width*(2.5+30.0*pulse.time), width*fade, i)


func _stream(pulse: Pulse) -> void:
	var tail := pulse.time - pulse.emitted
	var head := minf(pulse.time, pulse.flight)
	if head <= tail:
		return
	# Build a tapered strip facing the eye along the sampled water.
	var start := pulse.position_at(tail)
	var last_side := Vector3.ZERO
	_water.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _paint)
	for i in STEPS + 1:
		var f := float(i) / STEPS
		var age := lerpf(tail, head, f)
		var point := pulse.position_at(age)
		var tangent := pulse.position_at(minf(head, age + 0.001)) - start
		var side := tangent.cross(pulse.eye - point).normalized()
		if side.dot(last_side) < 0:
			side = -side
		last_side = side
		var radius := (0.00135 + 0.0028 * point.distance_to(pulse.eye)) * pulse.width
		radius *= 1.0 - 0.72 * smoothstep(0.82, 1.0, f)
		if tail > 0.0:
			radius *= 0.33 + 0.67 * smoothstep(0.0, 0.19, f)
		radius *= 1.0 - 0.8 * smoothstep(0.7, 1.0, pulse.time / LIFE)
		_water.surface_set_color(BLUE)
		_water.surface_add_vertex(point - side * radius)
		_water.surface_set_color(AQUA)
		_water.surface_add_vertex(point + side * radius)
		start = point
	_water.surface_end()


func _mist(pulse: Pulse) -> void:
	# Slower droplets fall behind the jet and drift apart after the tail passes.
	for i in MIST:
		var birth := EMISSION * (i + 0.5) / MIST
		var age := (pulse.time - birth) * (0.74 + (i % 5) * 0.055)
		if birth > pulse.emitted or age <= 0.0 or age >= pulse.flight:
			continue
		var drift := Vector3(cos(i * 2.4), sin(i * 2.4), sin(i * 1.7))
		var point := pulse.position_at(age, birth)
		var depth := point.distance_to(pulse.eye)
		point += drift * depth * (0.006 + age * 0.38) + Vector3.DOWN * (1.9 * age * age)
		_drop(point, (0.00048 + depth * 0.0022) * pulse.width, i)


func _splash(pulse: Pulse) -> void:
	var age := pulse.time - pulse.flight
	var fade := 1.0 - age / (LIFE - pulse.flight)
	for i in SPLASH:
		var offset := Vector3(cos(i * 2.4), sin(i * 2.4), sin(i * 4.1))
		var velocity := (offset.slide(pulse.normal) + pulse.normal * 0.6) * (2.1 + i % 4)
		var point := pulse.impact + velocity * age + Vector3.DOWN * (4.9 * age * age)
		_drop(point, (0.019 + (i % 4) * 0.009) * pulse.width * fade, i)


func _drop(point: Vector3, radius: float, i: int) -> void:
	_drops.set_instance_transform(_count, Transform3D(Basis.from_scale(Vector3.ONE * radius), point))
	_drops.set_instance_color(_count, TINTS[i % TINTS.size()])
	_count += 1
