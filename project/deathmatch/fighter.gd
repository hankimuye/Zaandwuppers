extends "res://player/motor.gd"
## Host physics only. Even the listen server's own camera lives in the view.
const Gun := preload("res://player/water_pistol.gd")
const SLOTS := [1, 2, 3, 4, 5, 6]
const SOAK := 5
const FIRE := 0
const USE := -1
const JUMP := -2
const RUN := 1
const CROUCH := 2
const REPEAT := 4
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
	_eyes.position.y = STANDING_EYE
	collision_layer = 4
	protection = 1.75
	soak = 0
	axis = Vector2.ZERO
	flags = 0
	seen = -1
	orders.clear()
	gun = Gun.new(self, epoch, life, true, true)


func receive_soak(amount: int) -> void:
	soak = mini(SOAK, soak + amount)
	if soak == SOAK:
		collision_layer = 0
		respawn = 2.0
		orders.clear()


static func valid_aim(angle: Vector2) -> bool:
	return angle.is_finite() and absf(angle.y) <= PITCH and absf(angle.x) <= PI + 0.001


static func basis_for(angle: Vector2) -> Basis:
	return Basis(Vector3.UP, angle.x) * Basis(Vector3.RIGHT, angle.y)


func walk(delta: float, tick: int) -> void:
	protection = maxf(0.0, protection - delta)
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
	simulate(axis, flags & RUN != 0, jump, delta, 1.0, flags & CROUCH != 0)
	gun.eye_offset = _eyes.position
	gun.advance(delta)
	gun.update_dip(delta, basis_for(aim))


func state() -> Dictionary:
	var owned := 0
	for slot in SLOTS:
		if gun and gun.owns(slot):
			owned |= 1 << slot
	return {"name": nickname, "hero": hero, "outfit": outfit, "colour": colour,
		"life": life, "pos": position, "aim": aim,
		"eye": _eyes.position.y, "soak": soak, "score": score, "protection": protection,
		"respawn": respawn, "slot": gun.slot if gun else 1, "owned": owned,
		"water": gun.water if gun else 0, "dip": gun.dip if gun else 0.0,
		"tip": gun.tip_local if gun else Gun.MUZZLE, "submerged": gun != null and gun.submerged}
