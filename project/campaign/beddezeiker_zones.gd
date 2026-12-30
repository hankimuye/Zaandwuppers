extends "res://campaign/korrel_zones.gd"
## Water follows the visible plates. Only one weak surface can be exposed at a time.
const Roll := preload("res://campaign/beddezeiker_roll.gd")
var _shell: int
var _face: int
var _belly: int
var _ball: int
var _active := -1


func _build() -> void:
	_shell = _zone([Vector3(-0.49, 0.45, 0.67), Vector3(-0.16, 0.74, 0.95),
			Vector3(0.23, 0.70, 0.88), Vector3(0.49, 0.33, 0.48)])
	_face = _zone([Vector3(-0.27, 0.21, 0.17), Vector3(-0.12, 0.43, 0.29),
			Vector3(0.11, 0.44, 0.27), Vector3(0.28, 0.24, 0.14)])
	_belly = _zone([Vector3(-0.22, 0.26, 0.38), Vector3(-0.12, 0.46, 0.65),
			Vector3(0.12, 0.46, 0.65), Vector3(0.22, 0.34, 0.50)])
	var sphere := SphereShape3D.new()
	sphere.radius = Roll.RADIUS
	_ball = create_shape_owner(self)
	shape_owner_add_shape(_ball, sphere)
	shape_owner_set_transform(_ball, Transform3D(Basis.IDENTITY, Vector3.UP * sphere.radius))


func follow(face: Transform3D, belly: Transform3D, closed: bool, exposed: bool) -> void:
	# Change the set of collision shapes only at a transition.
	var active := _ball if closed else (_belly if exposed else _face)
	if active != _active:
		_active = active
		shape_owner_set_disabled(_ball, not closed)
		shape_owner_set_disabled(_shell, closed)
		shape_owner_set_disabled(_face, closed or exposed)
		shape_owner_set_disabled(_belly, not exposed)
		_kind = Zone.BELLY if exposed else Zone.HEAD
		_weak = _belly if exposed else _face
	if exposed:
		shape_owner_set_transform(_belly, belly)
		# The plates are underneath the soft underside while the animal lies on its back.
		shape_owner_set_transform(_shell, Transform3D(Basis.from_scale(Vector3(1, 0.76, 1)),
				Vector3.UP * 0.45))
	elif not closed:
		shape_owner_set_transform(_face, face)
		shape_owner_set_transform(_shell, Transform3D(Basis.IDENTITY, Vector3.UP * 0.74))
