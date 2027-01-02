extends "res://campaign/sand_attack.gd"
## The ground wave is centred on the two planted forepaws. Only the moving
## front can hit. A player who clears it can land inside the ring safely.
const Dust := preload("res://campaign/logger_wave_view.gd")
const REACH := 5.2
const START := 0.85
const HEIGHT := 0.45
const HIT := 38
const SPREAD := 0.35
const FADE := 0.68
const SAMPLES := Dust.SECTORS
var _dust := Dust.new()
var _age := 0.0
var _landed := false
var _passed := false
var _limits := PackedFloat32Array()
var _ray := PhysicsRayQueryParameters3D.new()


func _ready() -> void:
	hide()
	add_child(_dust)
	_ray.collision_mask = 1 | 2
	_ray.hit_from_inside = true


func _obstruction(offset: Vector3) -> float:
	_ray.from = global_position + Vector3.UP * 0.20
	_ray.to = _ray.from + offset
	var contact := get_world_3d().direct_space_state.intersect_ray(_ray)
	if contact.is_empty():
		return INF
	return _ray.from.distance_to(contact.position)


# The mesh samples cover for the silhouette. Damage uses a separate exact
# check in the player's direction, including destructible crates.
func _outline() -> void:
	_limits.resize(SAMPLES)
	for i in SAMPLES:
		var angle := TAU * i / SAMPLES
		var distance := _obstruction(Vector3(sin(angle), 0, cos(angle)) * REACH)
		_limits[i] = minf(distance, REACH)
	_dust.set_limits(_limits)


# Match the visible edge in logger_wave.gdshader. A crate that breaks
# after impact must not let invisible sand through on this same wave.
func _visible_reach(flat: Vector3) -> float:
	var sector := fposmod(atan2(flat.x, flat.z) * SAMPLES / TAU, SAMPLES)
	var index := floori(sector) % SAMPLES
	var left := _limits[index]
	var right := _limits[(index + 1) % SAMPLES]
	if absf(left - right) > 0.6:
		return minf(left, right)
	return lerpf(left, right, sector - floorf(sector))


func launch(_origin: Vector3, target: Vector3, _sender: RID) -> void:
	global_transform = Transform3D(Basis.IDENTITY, target)
	_landed = false
	_passed = false
	_age = 0.0
	_outline()
	warn(0.0)
	reset_physics_interpolation()
	_release()


func warn(progress: float) -> void:
	_dust.warn(progress, REACH)


func touchdown() -> void:
	_landed = true
	cue.emit(&"slam")
	_outline()


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible or not _landed:
		return 0
	_age += delta
	if _age >= FADE:
		hide()
		return 0
	var radius := lerpf(START, REACH, minf(_age / SPREAD, 1.0))
	_dust.burst(_age, radius, REACH)
	if _passed:
		return 0
	var offset := player.global_position - global_position
	var flat := offset.slide(Vector3.UP)
	_passed = _age >= SPREAD or flat.length() <= radius
	if flat.length() > radius or offset.y > HEIGHT or offset.y < -0.18:
		return 0
	if flat.length() > _visible_reach(flat):
		return 0
	return HIT if _obstruction(flat) == INF else 0
