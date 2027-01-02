extends Node3D
## Cosmetic trajectory. Only the server can stop a shot or produce a splash.
const Projectile := preload("res://player/water_projectile.gd")
var _spray: Projectile.BombView
var _point: Vector3
var _velocity: Vector3
var _gravity: Vector3
var _burst := false


func start(slot: int, origin: Vector3, velocity: Vector3) -> void:
	var rocket := slot == Projectile.Pistol.ROCKET
	_spray = Projectile.RocketView.new() if rocket else Projectile.BombView.new()
	add_child(_spray)
	_point = origin
	_velocity = velocity
	_gravity = Vector3.ZERO if rocket else Projectile.BOMB_GRAVITY
	_spray.fly(_point, _velocity)


func finish(point: Vector3, normal: Vector3) -> void:
	if normal.is_zero_approx():
		queue_free()
	else:
		_burst = true
		_spray.burst(point, normal)


func _process(delta: float) -> void:
	if _burst:
		if _spray.fade(delta):
			queue_free()
		return
	_point += (_velocity + _gravity * delta * 0.5) * delta
	_velocity += _gravity * delta
	_spray.fly(_point, _velocity)
