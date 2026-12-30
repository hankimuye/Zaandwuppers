@tool
extends RefCounted
## Bronze-backed reliefs. The mounting plane is local Z = 0, facing +Z.
## Each motif shares one mesh at every scale, from the fork to the last turn.
const BRONZE := Color("98542b")
const GOLD := Color("edac49")
const LIGHT := Color("ffe5a2")
const RUST := Color("6e3126")
const TEAL := Color("106469")
const NAVY := Color("10293b")
const SPOKES := 13
static var _plates := {}


func place(host: Node3D, at: Vector3, yaw: float, radius: float, spiral: bool) -> void:
	if not _plates.has(spiral):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		if spiral:
			_ammonite(tool)
		else:
			_scallop(tool)
		tool.deindex()
		tool.set_smooth_group(-1)
		if not spiral:
			_hinge(tool)
		_bezel(tool, spiral)
		tool.generate_normals()
		tool.index()
		var enamel := StandardMaterial3D.new()
		enamel.vertex_color_use_as_albedo = true
		enamel.vertex_color_is_srgb = true
		enamel.roughness = 0.52
		tool.set_material(enamel)
		_plates[spiral] = tool.commit()
	var plaque := MeshInstance3D.new()
	plaque.mesh = _plates[spiral]
	plaque.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * radius), at)
	host.add_child(plaque)


func _bezel(tool: SurfaceTool, spiral: bool) -> void:
	var inlay := RUST if spiral else TEAL
	var field := NAVY if spiral else Color("0b3436")
	var profile := [
		[0, 0, field], [0.96, 0, BRONZE], [1.0, 0.04, GOLD],
		[1.0, 0.09, LIGHT], [0.982, 0.108, GOLD], [0.946, 0.108, BRONZE],
		[0.934, 0.084, inlay], [0.855, 0.084, GOLD], [0.843, 0.10, LIGHT],
		[0.825, 0.10, BRONZE], [0.81, 0.067, field], [0.0, 0.067, field]]
	for i in 64:
		var a := Basis(Vector3.BACK, i * TAU / 64)
		var b := Basis(Vector3.BACK, (i + 1) * TAU / 64)
		for j in profile.size() - 1:
			var p := Vector3(profile[j][0], 0, profile[j][1])
			var q := Vector3(profile[j+1][0], 0, profile[j+1][1])
			tool.set_color(profile[j][2])
			if p.x > 0:
				for v in [a*p, a*q, b*p]:
					tool.add_vertex(v)
			if q.x > 0:
				for v in [a*q, b*q, b*p]:
					tool.add_vertex(v)
		if i % 2 == 0:
			var size := 0.048 if i % 8 == 0 else 0.024
			var stud := Vector3(0.895, 0, 0.085)
			for face in 4:
				tool.set_color(LIGHT if face < 2 else GOLD)
				var edge := Vector3.RIGHT * size
				for v in [stud + edge.rotated(Vector3.BACK, face * PI/2), stud + Vector3.BACK * 0.028,
						stud + edge.rotated(Vector3.BACK, (face + 1) * PI/2)]:
					tool.add_vertex(a * v)


func _quad(tool: SurfaceTool, k: int, u: int, v: int) -> void:
	for id in [k, k+u, k+v, k+v, k+u, k+u+v]:
		tool.add_index(id)


# The chamber ribs bend over the whorl, growing broader at the mouth.
func _ammonite(tool: SurfaceTool) -> void:
	var centre := Vector3(-0.145, 0.093, 0.068)
	for i in 241:
		var t := i / 240.0 - 1.0
		var angle := TAU * 2.18 * t - 0.53
		var radial := Vector3(cos(angle), sin(angle), 0)
		var radius := 0.625 * exp(t * 2.68)
		for j in 9:
			var bend := PI - j * PI/8
			var rib := 0.5 + 0.5 * cos(TAU * (i/6.0 + 0.185 * sin(bend)))
			var tube := radius * (0.487 + 0.043 * rib)
			var p := radial * (radius + tube * cos(bend))
			p.z = 0.74 * tube * sin(bend)
			var colour := Color("cc5324").lerp(Color("ffd268"), rib)
			if i >= 239:
				colour = LIGHT
			tool.set_color(RUST.lerp(colour, minf(1, sin(bend) * 1.7)))
			tool.add_vertex(centre + p)
			if i < 240 and j < 8:
				_quad(tool, i*9 + j, 9, 1)
	var mouth := 240 * 9
	tool.set_color(RUST)
	tool.add_vertex(centre + Vector3(0.625 * cos(-0.53), 0.625 * sin(-0.53), 0))
	for j in 8:
		for index in [mouth+9, mouth+j+1, mouth+j]:
			tool.add_index(index)


# Radial flutes spread from a narrow hinge. The scalloped lip and the
# transverse growth bands follow the same curved rim.
func _scallop(tool: SurfaceTool) -> void:
	for i in SPOKES * 6 + 1:
		var s := 2.0 * i / (SPOKES * 6) - 1.0
		var flute := 0.5 - 0.5 * cos(i * TAU / 6.0)
		var blade := Vector3(0.762 * sin(s*1.32), 0.73 + 0.575 * cos(s*1.71), 0)
		for j in 17:
			var t := j / 16.0
			var p := Vector3(0.093 * s, -0.585, 0.068)
			p += blade * t * (0.982 + 0.031 * flute)
			p.x += s * t * (0.18 - 0.22 * t)
			var arch := sin(PI * t)
			p.z += (0.184 - 0.125 * s*s) * arch + (0.014 + 0.056 * t) * flute
			if j == 16 or absf(s) == 1.0:
				p.z = 0.068
			var blue := Color("168e98").lerp(Color("87ffeb"), flute)
			blue = blue.lightened(0.18) if j in [8, 12] else blue
			if j == 16 or j < 2:
				blue = LIGHT
			tool.set_color(blue)
			tool.add_vertex(p)
			if i < SPOKES * 6 and j < 16:
				_quad(tool, i*17 + j, 1, 17)


# The two ears are chased into the enamel behind the base of the shell.
func _hinge(tool: SurfaceTool) -> void:
	for side in [-1.0, 1.0]:
		var ear := [Vector3(0.087, -0.54, 0.07), Vector3(0.35, -0.315, 0.07),
				Vector3(0.322, -0.475, 0.093), Vector3(0.37, -0.565, 0.09),
				Vector3(0.355, -0.59, 0.072), Vector3(0.087, -0.59, 0.072)]
		var ridge := Vector3(0.192, -0.52, 0.124)
		var colours := [TEAL, Color("50d6be"), TEAL, LIGHT, GOLD, BRONZE]
		for j in ear.size():
			var a: Vector3 = ear[j]
			var b: Vector3 = ear[(j+1) % ear.size()]
			tool.set_color(colours[j])
			for v in [a, b, ridge] if side > 0 else [a, ridge, b]:
				tool.add_vertex(v * Vector3(side, 1, 1))
