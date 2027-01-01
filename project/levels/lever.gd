extends StaticBody3D
## One-shot mechanical controls. The campaign decides what a pulled handle releases.
const INK := Color("102541")
const GILT := Color("f5ac35")
const RED := Color("d54639")
const READY := Color("ffcd42")
const LIT := Color("50ffda")
const POST := Vector3(0, 1.12, 0)
@export_enum("Wheel", "Moon", "Star") var emblem := 0
@export var button := false
@export_multiline var hint := ""
@export var reward := -1

var pulled := false
var travel := 0.0
var _arm := Node3D.new()
var _light := StandardMaterial3D.new()


func _ready() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.82, 1.65, 0.46)
	var body := CollisionShape3D.new()
	body.position.y = 0.825
	body.shape = shape
	add_child(body)
	_light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_light.albedo_color = READY
	_box(self, Vector3(0, 0.1, 0), Vector3(1.13, 0.2, 0.8), INK)
	_box(self, Vector3(0, 0.22, 0), Vector3(1, 0.08, 0.7), GILT)
	_box(self, Vector3(0, 0.91, 0), Vector3(0.78, 1.35, 0.44), INK)
	for side in [-1, 1]:
		_box(self, Vector3(side * 0.38, 0.92, 0), Vector3(0.09, 1.31, 0.49), GILT)
		_box(self, Vector3(side * 0.29, 0.91, 0), Vector3(0.042, 1.18, 0.46), READY, true)
	_box(self, Vector3(0, 1.58, 0), Vector3(0.89, 0.1, 0.52), GILT)
	badge(self, Vector3(0, 2.04, 0))
	add_child(_arm)
	_arm.position = POST + Vector3(0, -0.22, 0.29)
	if button:
		_disc(self, Vector3(0, 0.9, 0), 0.285, 0.56, GILT)
		_disc(_arm, Vector3.ZERO, 0.225, 0.32, RED)
	else:
		_disc(self, _arm.position, 0.185, 0.19, GILT)
		_box(_arm, Vector3(0, 0.32, 0), Vector3(0.105, 0.64, 0.12), GILT)
		_box(_arm, Vector3(0, 0.64, 0), Vector3(0.58, 0.16, 0.18), RED)
		for s in [-1, 1]:
			_box(_arm, Vector3(0.25 * s, 0.64, 0), Vector3(0.06, 0.18, 0.20), READY, true)
		_arm.rotation.x = 0.34


# The matching indicators over the passage share this switch's lamp material.
func badge(host: Node3D, at: Vector3) -> void:
	var panel := Node3D.new()
	host.add_child(panel)
	panel.position = at
	_disc(panel, Vector3.ZERO, 0.46, 0.13, GILT)
	_disc(panel, Vector3.ZERO, 0.41, 0.16, INK)
	if emblem == 1:
		_disc(panel, Vector3.ZERO, 0.31, 0.18, READY, true)
		_disc(panel, Vector3(0.122, 0.061, 0), 0.26, 0.20, INK)
	elif emblem == 2:
		for i in 4:
			var spoke := _box(panel, Vector3.ZERO, Vector3(0.13, 0.67, 0.19), READY, true)
			spoke.rotation.z = i * PI / 4
	else:
		_box(panel, Vector3.ZERO, Vector3(0.46, 0.46, 0.18), READY, true).rotation.z = PI / 4
		_box(panel, Vector3.ZERO, Vector3(0.24, 0.24, 0.20), INK).rotation.z = PI / 4


func _part(host: Node3D, mesh: Mesh, at: Vector3, color: Color, lamp: bool) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	if lamp:
		part.material_override = _light
	else:
		var paint := StandardMaterial3D.new()
		paint.albedo_color = color
		paint.metallic = 0.25
		part.material_override = paint
	host.add_child(part)
	return part


func _box(host: Node3D, at: Vector3, size: Vector3, color: Color, lamp := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _part(host, mesh, at, color, lamp)


func _disc(host: Node3D, at: Vector3, radius: float, depth: float, color: Color, lamp := false) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.radial_segments = 24
	mesh.height = depth
	_part(host, mesh, at, color, lamp).rotation.x = PI / 2


func reachable(eye: Vector3, forward: Vector3) -> bool:
	var target := to_global(POST)
	var to := target - eye
	if to.length_squared() > 2.55 * 2.55 or forward.dot(to.normalized()) < 0.54:
		return false
	var ray := PhysicsRayQueryParameters3D.create(eye, target, 1 | 2 | 32, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func pull() -> void:
	pulled = true
	_light.albedo_color = LIT


func advance(delta: float) -> void:
	if not pulled or travel >= 1.0:
		return
	travel = move_toward(travel, 1.0, delta / 0.38)
	var t := smoothstep(0, 1, travel)
	if button:
		_arm.position.z = 0.29 - t * 0.15
	else:
		_arm.rotation.x = lerpf(0.34, PI - 0.34, t)
