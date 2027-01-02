extends Node3D
## A walk-through refill, visible from every approach. Its ripple stays on
## the ground so the pickup's location is clear on ramps and upper decks.
const PROFILE := [Vector2(0, -0.39), Vector2(0.18, -0.35), Vector2(0.3, -0.25),
		Vector2(0.35, -0.11), Vector2(0.34, 0), Vector2(0.28, 0.13),
		Vector2(0.14, 0.33), Vector2(0.05, 0.5), Vector2(0, 0.65)]
const STEPS := 24
var _gem := MeshInstance3D.new()


func _ready() -> void:
	var water := StandardMaterial3D.new()
	water.vertex_color_use_as_albedo = true
	water.roughness = 0.15
	water.emission_enabled = true
	water.emission = Color("00669e")
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	shell.set_material(water)
	var stride := PROFILE.size()
	for i in STEPS:
		var angle := TAU * i / STEPS
		for j in stride:
			var p: Vector2 = PROFILE[j]
			var colour := Color("0566da").lerp(Color("32f5ff"), absf(p.y + 0.05) * 1.5)
			if i % 8 in [1, 2] and j in [4, 5]:
				colour = Color("f6ffff")
			shell.set_color(colour)
			shell.add_vertex(Vector3(p.x * cos(angle), p.y, p.x * sin(angle)))
			if j > 0:
				var a := i * stride + j
				var b := (a + stride) % (STEPS * stride)
				if j > 1:
					for k in [a - 1, b - 1, a]:
						shell.add_index(k)
				if j < stride - 1:
					for k in [a, b - 1, b]:
						shell.add_index(k)
	shell.generate_normals()
	_gem.mesh = shell.commit()
	add_child(_gem)
	var ring := MeshInstance3D.new()
	var ripple := TorusMesh.new()
	ripple.inner_radius = 0.44
	ripple.outer_radius = 0.5
	var foam := StandardMaterial3D.new()
	foam.albedo_color = Color("4deaff")
	foam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ripple.material = foam
	ring.mesh = ripple
	ring.position.y = 0.035
	add_child(ring)
	advance(0.0)


func advance(time: float) -> void:
	_gem.position.y = 0.94 + 0.09 * sin(time * 2.4)
	_gem.rotation.y = time * 0.64
