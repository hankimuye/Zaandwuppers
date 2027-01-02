extends "res://player/motor.gd"
## Host physics only. Even the listen server's own camera lives in the view.
const Gun := preload("res://player/water_pistol.gd")
const SLOTS := [Gun.STARTER, Gun.BLASTER, Gun.TWIN, Gun.LAUNCHER, Gun.ROTARY, Gun.ROCKET, Gun.RIFLE]
const SOAK := 5
const FIRE := 0
const USE := -1
const JUMP := -2
const RUN := 1
const CROUCH := 2
const REPEAT := 4
const RISE := 8
const PITCH := deg_to_rad(85.0)
var peer: int
var nickname: String
var hero: int
var outfit: int
var colour: int
var life := 0
var born := 0
var score := 0
var soak := SOAK
var shield := 0
var double_time := 0.0
var protection := 0.0
var respawn := 0.0
var gun: Gun
var aim := Vector2.ZERO
var axis := Vector2.ZERO
var flags := 0
var seen := -1
var last_order := 0
var orders: Array[Dictionary] = []
var payment := 0


func spawn(at: Vector3, epoch: int, tick: int, yaw := 0.0) -> void:
	life += 1
	born = tick
	velocity = Vector3.ZERO
	position = at
	reset_physics_interpolation()
	aim = Vector2(yaw, 0)
	rotation.y = aim.x
	_eyes.rotation.x = 0.0
	_eyes.position.y = STANDING_EYE
	_capsule.shape = _standing
	_capsule.position.y = _standing.height * 0.5
	crawling = false
	swimming = false
	underwater = false
	air = AIR_SECONDS
	_can_boost = false
	_takeoff_y = NAN
	collision_layer = 4
	protection = 1.75
	respawn = 0.0
	soak = 0
	shield = 0
	double_time = 0.0
	axis = Vector2.ZERO
	flags = 0
	seen = -1
	orders.clear()
	gun = Gun.new(self, epoch, life, true, true)


func receive_soak(amount: int) -> void:
	var absorbed := mini(amount, shield)
	shield -= absorbed
	soak += amount - absorbed
	if soak >= SOAK:
		_knockout()


func _knockout() -> void:
	soak = SOAK
	shield = 0
	double_time = 0.0
	collision_layer = 0
	respawn = 2.0
	orders.clear()


static func valid_aim(angle: Vector2) -> bool:
	return angle.is_finite() and absf(angle.y) <= PITCH and absf(angle.x) <= PI + 0.001


static func basis_for(angle: Vector2) -> Basis:
	return Basis(Vector3.UP, angle.x) * Basis(Vector3.RIGHT, angle.y)


func walk(delta: float, tick: int) -> void:
	protection = maxf(0.0, protection - delta)
	double_time = move_toward(double_time, 0.0, delta)
	if double_time < 0.00001:
		double_time = 0.0
	# Expire a dropped release packet and stop an unattended rotary gun.
	if tick - seen > 24:
		flags = 0
		axis = Vector2.ZERO
	var jump := false
	for order in orders:
		if order.action == JUMP:
			jump = true
	rotation.y = aim.x
	_eyes.rotation.x = aim.y
	simulate(axis, flags & RUN != 0, jump, delta, 1.0, flags & CROUCH != 0, flags & RISE != 0)
	if underwater and air < 0.00001:
		# Running out of air bypasses all shields and has no scoring attacker.
		air = 0.0
		_knockout()
		return
	gun.eye_offset = _eyes.position
	gun.swim_refill(delta, swimming)
	gun.advance(delta)
	gun.update_dip(delta, basis_for(aim))


func state() -> Dictionary:
	var owned := 0
	for slot in SLOTS:
		if gun and gun.owns(slot):
			owned |= 1 << slot
	return {"name": nickname, "hero": hero, "outfit": outfit, "colour": colour,
		"life": life, "pos": position, "aim": aim,
		"shield": shield, "double_time": ceili(double_time), "air": ceili(air),
		"swimming": swimming, "underwater": underwater, "grounded": is_on_floor(),
		"eye": _eyes.position.y, "soak": soak, "score": score, "protection": protection,
		"respawn": respawn, "slot": gun.slot if gun else 1, "owned": owned,
		"rifle_reload": gun.rifle_reload() if gun and soak < SOAK else 0.0,
		"water": gun.water if gun else 0, "dip": gun.dip if gun else 0.0,
		"tip": gun.tip_local if gun else Gun.MUZZLE, "submerged": gun != null and gun.submerged}
