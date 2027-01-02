extends AnimatableBody3D
## A single solid minute hand over the open shaft. Local +Z points at VI.
## The tip drifts within reach until the rider is fully aboard, then sweeps
## clockwise to XII. Nothing below the walkable brass edge supports a fall.
const REACH := 28.0
const WIDTH := 5.2
const SWEEP := 14.0
const EASE := 1.5
const BOARD := 26.65
const BRASS := Color("ea9839")
const BLUE := Color("12356c")
const LIGHT := Color("ffd777")
const JADE := Color("37e3d8")
var boarded := false
var docked := false
var _time := 0.0
var _departure := 0.0


func _ready() -> void:
	sync_to_physics = false
	collision_layer = 1
	collision_mask = 0
	var foot := CollisionShape3D.new()
	var deck := BoxShape3D.new()
	deck.size = Vector3(WIDTH, 0.6, REACH)
	foot.shape = deck
	foot.position = Vector3(0, -0.3, REACH * 0.5)
	add_child(foot)
	if DisplayServer.get_name() != "headless":
		_engrave()


func _angle(t: float) -> float:
	# A constant central speed with a short, gentle stop at both ends.
	var distance := t - EASE * 0.5
	if t < EASE:
		distance = t * t / (2 * EASE)
	elif t > SWEEP - EASE:
		var left := maxf(SWEEP - t, 0.0)
		distance = SWEEP - EASE - left * left / (2 * EASE)
	return lerpf(_departure, -PI, distance / (SWEEP - EASE))


func predict(at: Vector3, seconds: float) -> Vector3:
	if not boarded or docked:
		return at
	return at.rotated(Vector3.UP, _angle(_time + seconds) - rotation.y)


func advance(delta: float, player: CharacterBody3D) -> void:
	if docked:
		return
	# A rider may retreat to the start in the first few seconds. Return
	# the hand to the south landing instead of stranding them there.
	if boarded and player.is_on_floor() and player.global_position.z >= REACH:
		boarded = false
		_time = 0.0
	var feet := to_local(player.global_position)
	var riding := player.is_on_floor() and absf(feet.y) < 0.08 and absf(feet.x) <= WIDTH / 2 \
			and feet.z >= 0 and feet.z < REACH and absf(player.global_position.z) < REACH
	if not boarded and riding and feet.z <= BOARD:
		boarded = true
		_departure = rotation.y
		_time = 0.0
	_time += delta
	rotation.y = _angle(_time) if boarded else 0.042 * sin(_time * 1.15)
	docked = boarded and _time >= SWEEP
	if riding:
		# Transfer just the contact point's displacement. In particular don't
		# turn the camera, carry a jump or apply tangential velocity twice.
		player.move_and_collide(to_global(feet) - player.global_position)


func _engrave() -> void:
	# All trim shares one draw call and the actual collision footprint.
	var parts := []
	parts.append([Vector3(0,-0.33,14), Vector3(WIDTH,0.54,28), BRASS, 0.0])
	parts.append([Vector3(0,-0.045,14), Vector3(4.85,0.077,28), BLUE, 0.0])
	for side in [-1,1]:
		for x in [2.46, 2.12, 1.94]:
			var strip := Vector3(0.23 if x > 2.4 else 0.064, 0.078, 28)
			parts.append([Vector3(x*side,-0.03,14), strip, JADE if x > 2.4 else LIGHT, 0.0])
		for i in 28:
			var size := Vector3(0.5 if i%5 == 2 else 0.24, 0.08, 0.09)
			parts.append([Vector3(1.71*side,-0.03,i+0.5), size, BRASS, 0.0])
	for z in [2, 8, 14, 20, 26]:
		for j in 3:
			var size: float = [1.82,1.58,0.96][j]
			parts.append([Vector3(0, -0.025+j*0.004,z), Vector3(size,0.08,size),
					[LIGHT,BLUE,JADE][j], PI/4])
	for i in 4:
		parts.append([Vector3(0,-0.03,5+i*6), Vector3(0.11,0.08,4.0), BRASS, 0.0])
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = BoxMesh.new()
	batch.instance_count = parts.size()
	for i in parts.size():
		var p: Array = parts[i]
		var basis_at := Basis(Vector3.UP, p[3]).scaled_local(p[1])
		batch.set_instance_transform(i, Transform3D(basis_at, p[0]))
		batch.set_instance_color(i, p[2])
	var blade := MultiMeshInstance3D.new()
	blade.multimesh = batch
	var enamel := StandardMaterial3D.new()
	enamel.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	enamel.vertex_color_use_as_albedo = true
	blade.material_override = enamel
	blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(blade)
