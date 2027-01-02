extends Node3D
## Reuse the two-pearl scallop and double-damage mark from the campaign.
## Only the art moves. The ring marks the fixed pickup point on the floor.
const Art := preload("res://campaign/pickup_view.gd")
var _token := Art.new()


func setup(shield: bool) -> void:
	add_child(_token)
	_token.setup(2 if shield else 0, 0)
	_token.scale = Vector3.ONE * 1.16
	_token.position.y = 0.96
	# Lift the colours in shaded tunnels, without lighting the walls through them.
	for part: MeshInstance3D in _token.find_children("*", "MeshInstance3D", true, false):
		var paint: StandardMaterial3D = part.mesh.surface_get_material(0)
		paint.emission_enabled = true
		paint.emission = paint.albedo_color if not paint.vertex_color_use_as_albedo else Art.SHELLS[1]
		paint.emission_energy_multiplier = 0.31
	if not shield:
		# A raised gold rim and sun rays distinguish the token from gun pads.
		var gold := _ring(_token, 0.37, 0.467, Art.TRIM)
		gold.rotation.x = PI * 0.5
		var ray := PrismMesh.new()
		ray.size = Vector3(0.115, 0.126, 0.05)
		ray.material = gold.mesh.material
		for i in 12:
			var point := MeshInstance3D.new()
			point.mesh = ray
			point.rotation.z = TAU * i / 12
			point.position = point.basis.y * 0.512
			_token.add_child(point)
	_ring(self, 0.49, 0.55, Art.SHELLS[1] if shield else Art.TRIM).position.y = 0.035


func _ring(parent: Node3D, inner: float, outer: float, tint: Color) -> MeshInstance3D:
	var circle := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = inner
	torus.outer_radius = outer
	torus.rings = 36
	torus.ring_segments = 8
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.emission_enabled = true
	paint.emission = tint
	paint.emission_energy_multiplier = 0.7
	torus.material = paint
	circle.mesh = torus
	parent.add_child(circle)
	return circle


func advance(time: float, eye: Vector3) -> void:
	var direction := eye - global_position
	_token.position.y = 0.96 + 0.095 * sin(time * 2.4)
	# Keep both pearls readable while the token turns, even when seen from a bridge.
	_token.rotation = Vector3(-clampf(direction.y * 0.08, -0.5, 0.5),
			atan2(direction.x, direction.z) + 0.47 * sin(time * 1.7), 0.078 * sin(time))
