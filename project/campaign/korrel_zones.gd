extends Area3D
## Only water traces query these two shapes. Local +Z faces the player.
const SIDES := 16
const EYE_LINE := Vector3(0.90, 0.58, 0.51)
const WEAK_MULTIPLIER := 2
enum Zone { BODY, HEAD, BASE, BELLY }
var _weak: int
var _kind := Zone.HEAD


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = false
	_build()


func _build() -> void:
	# The two hulls meet at the same ring, just below the eyes.
	_zone([Vector3(0.015, 0.45, 0.35), Vector3(0.35, 0.62, 0.53),
			Vector3(0.52, 0.65, 0.55), EYE_LINE])
	_weak = _zone([EYE_LINE, Vector3(1.10, 0.52, 0.44),
			Vector3(1.29, 0.35, 0.30), Vector3(1.41, 0.09, 0.08)])


func _zone(rings: Array[Vector3]) -> int:
	# Each ring gives height, half-width and half-depth in metres.
	var points := PackedVector3Array()
	for ring in rings:
		for i in SIDES:
			var angle := TAU * i / SIDES
			points.append(Vector3(ring.y * cos(angle), ring.x, ring.z * sin(angle)))
	var hull := ConvexPolygonShape3D.new()
	hull.points = points
	var id := create_shape_owner(self)
	shape_owner_add_shape(id, hull)
	return id


func zone(index: int) -> Zone:
	return _kind if shape_find_owner(index) == _weak else Zone.BODY
