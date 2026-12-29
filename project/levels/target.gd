extends StaticBody3D
## Floor origin. Both faces flash together on a confirmed splash.
const CENTRE := Vector3(0, 1.61, 0)
const CORAL := Color("e53e32")
const WET := Color("11d5e5")
const FLASH_SECONDS := 0.32

var _rings := StandardMaterial3D.new()
var _flash := 0.0
var last_power := 0


func _ready() -> void:
	collision_layer = 2
	add_to_group(&"practice_target")
	var trim := _paint(Color("10384c"))
	var cream := _paint(Color("fff3db"))
	var gold := _paint(Color("ffb22a"))
	_rings.albedo_color = CORAL
	var bands := [trim, cream, _rings, cream, _rings, cream, _rings, gold]
	var radii := [0.63, 0.592, 0.565, 0.46, 0.355, 0.25, 0.15, 0.083]
	for i in bands.size():
		_cylinder(self, CENTRE, radii[i], 0.11 + 0.008 * i, bands[i], i == 0)

	# The stand blocks water, but never scores a hit.
	var stand := StaticBody3D.new()
	stand.collision_layer = 1
	add_child(stand)
	_cylinder(stand, Vector3.UP * 0.065, 0.30, 0.13, trim, true)
	_cylinder(stand, Vector3.UP * 0.15, 0.24, 0.045, gold)
	_cylinder(stand, Vector3.UP * 0.56, 0.076, 0.86, trim, true)


func splash(power: int) -> void:
	last_power = power
	_flash = FLASH_SECONDS
	_rings.albedo_color = WET if power == 1 else Color("b764ff")


func advance(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
		var tint := WET if last_power == 1 else Color("b764ff")
		_rings.albedo_color = CORAL.lerp(tint, smoothstep(0.0, 0.16, _flash))


func _paint(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	return paint


func _cylinder(body: StaticBody3D, at: Vector3, radius: float, depth: float,
		paint: StandardMaterial3D, solid := false) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 40
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = depth
	mesh.material = paint
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position = at
	if body == self:
		visual.rotation.x = PI / 2
	body.add_child(visual)
	if solid:
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = depth
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.transform = visual.transform
		body.add_child(collider)
