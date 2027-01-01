extends "res://campaign/sandball.gd"
## Oversized packed sand with two crossing bands, both shed on impact.
const SIZE := 1.32
var _bands := Node3D.new()


func _init(damage: int) -> void:
	super(damage, 0.22 * SIZE)


func _ready() -> void:
	super()
	_target.scale = Vector3.ONE * SIZE
	add_child(_bands)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.314
	rim.outer_radius = 0.365
	rim.rings = 24
	rim.ring_segments = 6
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("ffe67a")
	paint.emission_enabled = true
	paint.emission = Color("ffaf18")
	rim.material = paint
	for side in [-1, 1]:
		var circlet := MeshInstance3D.new()
		circlet.mesh = rim
		circlet.rotation.x = PI * 0.32
		circlet.rotation.z = side * PI * 0.27
		circlet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bands.add_child(circlet)


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	_bands.show()
	_view.scale = Vector3.ONE * SIZE
	super(origin, target, sender)


func advance(delta: float, player: CharacterBody3D) -> int:
	var damage := super(delta, player)
	if _burst and _bands.visible:
		_bands.hide()
		_view.scale = Vector3.ONE
	elif visible and not _burst:
		_bands.rotation.z += delta * 6.0
	return damage
