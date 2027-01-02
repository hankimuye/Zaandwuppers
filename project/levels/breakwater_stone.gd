@tool
extends "res://levels/lock_fittings.gd"
## Sea defences, oyster tiles and sheltered arches. Batch the fixed trim together.
const LIP := Color("fbedd0")
const REEF := Color("cb5236")
const POOL := Color("12908f")
const SLATE := Color("174359")
var _sea_surface := ShaderMaterial.new()
var _limits := StaticBody3D.new()


func _sea(sea_cut := Vector4.ZERO) -> void:
	# A horizon strip just inside the far clip, beyond the furthest lighthouse.
	var mist := MeshInstance3D.new()
	var horizon := CylinderMesh.new()
	horizon.top_radius = 268
	horizon.bottom_radius = 268
	horizon.cap_top = false
	horizon.cap_bottom = false
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://levels/breakwater_horizon.gdshader")
	horizon.material = haze
	mist.mesh = horizon
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mist)
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	var ocean := MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(940, 940)
	var foam := _sea_surface
	foam.shader = preload("res://levels/lock_water.gdshader")
	foam.set_shader_parameter("sea_cut", sea_cut)
	sheet.material = foam
	ocean.mesh = sheet
	ocean.position.y = -1.6
	ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ocean)
	for side in [-1, 1]:
		_beacon(Vector3(66 * side, 17.5, -57), 3.65)
		_beacon(Vector3(65 * side, 8.5, 37), 2.64)
		_beacon(Vector3(34 * side, 10.5, 67), 3.12)
		_beacon(Vector3(24 * side, 16, -62), 2.9)
		# Interlocking basalt blocks below the outer crest.
		for i in 32:
			var top := 0.1 + 0.85 * cos(i * 3.2)
			var base := Vector3((64.8 + sin(i * 4.7)) * side, top, -56 + i * 3.72)
			_slat(base, Vector3(6, 4.4, 4.75), SLATE, 0.41 * side, sin(i), i * 0.29)
			_slat(base + Vector3(4 * side, -1.65, 1), Vector3(4, 3.6, 4), SHALE, -0.5, i)
		for j in 3:
			var top := Vector3((91 + j * 13) * side, 5 + j * 2, -15 + 19 * j)
			_beacon(top, 2.5)
			_ring(top - Vector3.UP * (top.y + 1), 17, 4, SLATE)


# Only the outer edges adjoining open sea need a player jump stop.
func _rim(a: Vector3, b: Vector3) -> void:
	_guardrail(a, b, SLATE)
	_jump_limit(_limits, (a + b) / 2 + Vector3.UP * 16,
			(b - a).abs() + Vector3(0.18, 32, 0.18))


func _strip(a: Vector3, b: Vector3, tint: Color) -> void:
	var across := a.direction_to(b).cross(Vector3.UP)
	for side in [-1, 1]:
		var inset: Vector3 = across * side * 2.58 + Vector3.UP * 0.013
		_beam(a + inset, b + inset, 0.39, 0.023, tint)
		inset += across * side * 0.31
		_beam(a + inset, b + inset, 0.086, 0.024, BRASS)


func _rose(center: Vector3, radius: float, tint: Color) -> void:
	for i in 64:
		var a := TAU * i / 64
		var ray := Vector3.BACK.rotated(Vector3.UP, a)
		var spot := center + ray * radius + Vector3.UP * 0.028
		_slat(spot, Vector3(radius * 0.094, 0.018, 0.34), tint if i % 4 else BRASS, 0, 0, a)
		if i % 4 == 0:
			_slat(spot - ray * 0.49, Vector3(0.26, 0.02, 0.26), tint, 0, 0, a + PI / 4)


func _portal(base: Vector3, radius: float, paint: Color, yaw := 0.0) -> void:
	var along := EAST.rotated(Vector3.UP, yaw)
	var out := Vector3.BACK.rotated(Vector3.UP, yaw)
	for s in [-1, 1]:
		var foot: Vector3 = base + along * s * radius
		_block(foot + Vector3.UP * 2.25, Vector3(1.34, 4.5, 1.34), SAND, true)
		for y in [0.4, 1.1, 3.85, 4.4]:
			_slat(foot + Vector3.UP * y, Vector3(1.52, 0.32, 1.52), paint)
			_slat(foot + Vector3.UP * (y - 0.18), Vector3(1.56, 0.08, 1.56), BRASS)
		_lantern(foot + out * 0.82 + Vector3.UP * 3.1)
	var spring := base + Vector3.UP * 4.5
	_arch(spring, radius, 1.25, yaw)
	for i in range(-10, 11):
		var angle := PI * i / 21
		var at := spring + (sin(angle) * along + cos(angle) * Vector3.UP) * (radius + 0.54)
		_slat(at, Vector3((radius + 0.54) * 0.15, 0.57, 1.38), paint, -angle, 0, yaw)
		# Keep the curved crown solid for water and boosted jumps.
		var block := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3((radius + 0.5) * 0.155, 1.04, 1.23)
		block.shape = shape
		block.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, -angle),
				at.lerp(spring, 0.05))
		add_child(block)


func _buttress(x: int, y: int, z: int, width: int, depth: int, height: int, paint: Color) -> void:
	_wall(x, z, width, depth, height, paint, y)
	for s in [-1, 1]:
		var face := Vector3(x, y, z + s * (depth * 0.5 + 0.32))
		for k in [-1, 1]:
			var end: Vector3 = face + EAST * k * (width * 0.5 - 0.7)
			_slat(end + Vector3.UP * height * 0.5, Vector3(1.04, height, 0.72), SLATE)
			for h in [0.36, height - 0.74]:
				_slat(end + Vector3.UP * h, Vector3(1.16, 0.52, 0.86), BRASS)
		_banner(face + Vector3.UP * (height - 0.48), minf(width * 0.33, 2.5), paint, s)
	for i in range(-width / 2 + 1, width / 2, 2):
		_slat(Vector3(x + i, y + height + 0.54, z), Vector3(1.18, 1.12, depth), SAND)


# A chamber inside the ribbed lip of a giant shell, open to the south.
func _hollow() -> void:
	var root := Vector3(0, 0, -49)
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 25:
		var t := row / 24.0
		for i in 89:
			var a := PI * i / 88
			var rib := 0.5 + 0.5 * cos(22 * a)
			var scale := (1.0 - 0.54 * t) * (1.0 + rib * 0.073)
			var p := Vector3(5.2 * cos(a) * scale, 6.7 * sin(a) * scale, -7.8 * t)
			p.z += 0.42 * rib + sin(a) * 0.54
			var tone := COPPER.lerp(LIP, 0.56 + 0.31 * rib - 0.21 * sin(t * TAU))
			if row in [1, 5, 17]:
				tone = POOL if row == 5 else BRASS
			shell.set_color(tone)
			shell.add_vertex(p)
			var n := row * 89 + i
			if row and i:
				for index in [n - 90, n - 89, n, n - 90, n, n - 1]:
					shell.add_index(index)
	shell.generate_normals()
	var finish := StandardMaterial3D.new()
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	finish.vertex_color_use_as_albedo = true
	shell.set_material(finish)
	var vault := MeshInstance3D.new()
	vault.mesh = shell.commit()
	vault.position = root
	add_child(vault)
	var collision := CollisionShape3D.new()
	collision.shape = vault.mesh.create_trimesh_shape()
	collision.shape.backface_collision = true
	collision.position = root
	add_child(collision)
	_rock_block(-3, 3, -58, -56, 4, SLATE)
	_rose(Vector3(0, 0, -53), 1.8, POOL)
