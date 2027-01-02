@tool
extends Node3D
## A small version of the dial inlaid under the bell.
const RADIUS := 3.0
const GOLD := Color("ffcb5e")
const BLUE := Color("133152")
const AQUA := Color("49ffeb")
var _lit := StandardMaterial3D.new()
var _ticks := MultiMesh.new()
var _age := 0.0


func _ready() -> void:
	_lit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lit.albedo_color = GOLD
	var navy := StandardMaterial3D.new()
	navy.albedo_color = BLUE
	for i in 5:
		var disc := CylinderMesh.new()
		disc.top_radius = [RADIUS, 2.90, 2.18, 2.12, 0.31][i]
		disc.bottom_radius = disc.top_radius
		disc.radial_segments = 72
		disc.height = 0.02 + i * 0.008
		var face := MeshInstance3D.new()
		face.mesh = disc
		face.material_override = _lit if i % 2 == 0 else navy
		face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(face)
	var marks := MultiMeshInstance3D.new()
	_ticks.transform_format = MultiMesh.TRANSFORM_3D
	_ticks.mesh = BoxMesh.new()
	_ticks.instance_count = 62
	for i in 60:
		var angle := i * TAU / 60
		var size := Vector3(0.14, 0.01, 0.51) if i % 5 == 0 else Vector3(0.048, 0.01, 0.2)
		var radius := 2.55 if i % 5 == 0 else 2.70
		var axis := Basis(Vector3.UP, angle)
		_ticks.set_instance_transform(i, Transform3D(axis.scaled_local(size),
				axis.z * radius + Vector3.UP * 0.026))
	_hand(60, 1.42, 0.22, -PI / 3)
	_hand(61, 1.92, 0.14, PI / 3)
	marks.multimesh = _ticks
	marks.material_override = _lit
	marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(marks)


func _hand(index: int, length: float, width: float, angle: float) -> void:
	var axis := Basis(Vector3.UP, angle)
	_ticks.set_instance_transform(index, Transform3D(axis.scaled_local(Vector3(width, 0.01, length)),
			-axis.z * length * 0.5 + Vector3.UP * 0.03))


func contains(feet: Vector3) -> bool:
	var relative := to_local(feet)
	return absf(relative.y) <= 0.2 and Vector2(relative.x, relative.z).length_squared() <= RADIUS * RADIUS


func illuminate(delta: float, progress: float, struck: bool) -> void:
	_age += delta
	if not struck:
		_hand(60, 1.42, 0.22, lerpf(-PI / 3, 0, progress))
		_hand(61, 1.92, 0.14, lerpf(PI / 3, TAU, progress))
	_lit.albedo_color = AQUA if struck else GOLD.lerp(AQUA, 0.6 + 0.4 * cos(_age * 4))
