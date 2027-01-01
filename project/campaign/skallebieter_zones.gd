extends "res://campaign/korrel_zones.gd"
## Follow each articulated plate. Antennae, flailing legs and the tail are cosmetic.
const View := preload("res://campaign/skallebieter_view.gd")
var _rings: Array[int] = []


func _build() -> void:
	var plate := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	# The local Z axis runs along the spine.
	for ring in [Vector3(-0.39, 0.54, 0.46), Vector3(0, 0.86, 0.75), Vector3(0.39, 0.54, 0.46)]:
		for i in SIDES:
			var angle := TAU * i / SIDES
			points.append(Vector3(ring.y * cos(angle), ring.z * sin(angle), ring.x))
	plate.points = points
	for i in 8:
		var id := create_shape_owner(self)
		shape_owner_add_shape(id, plate)
		_rings.append(id)
	_weak = _zone([Vector3(-0.75, 0.36, 0.37), Vector3(-0.42, 0.91, 0.72),
			Vector3(0, 1.04, 0.82), Vector3(0.48, 0.88, 0.66), Vector3(0.78, 0.32, 0.26)])


func follow(view: View) -> void:
	for i in _rings.size():
		shape_owner_set_transform(_rings[i], view.ring_pose(i))
	shape_owner_set_transform(_weak, view.head_pose())
