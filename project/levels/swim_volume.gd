@tool
extends Node3D
## Only enclosed, traversable water is swimmable. The sea backdrop is scenery.
const SURFACE := preload("res://levels/swim_surface.gdshader")
var bounds: AABB
var surface: MeshInstance3D


func setup(low: Vector3, high: Vector3, show_surface := true):
	bounds = AABB(low, high - low)
	add_to_group(&"swimmable")
	if show_surface:
		var sheet := PlaneMesh.new()
		sheet.size = Vector2(bounds.size.x, bounds.size.z)
		var water := ShaderMaterial.new()
		water.shader = SURFACE
		sheet.material = water
		surface = MeshInstance3D.new()
		surface.mesh = sheet
		surface.position = Vector3(bounds.get_center().x, high.y, bounds.get_center().z)
		surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(surface)
	return self


func contains(point: Vector3) -> bool:
	return bounds.has_point(to_local(point))


func waterline() -> float:
	return to_global(bounds.end).y
