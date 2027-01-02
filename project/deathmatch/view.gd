extends Node3D
## Presentation of confirmed match snapshots. No campaign session or player physics.
const Battle := preload("battle.gd")
const FlightView := preload("flight_view.gd")
const Bonus := preload("bonus_pickup.gd")
const WaterDrop := preload("water_drop.gd")
const Actor := preload("match_actor.gd")
const Hud := preload("match_hud.gd")
const Pickup := preload("res://campaign/blaster_pickup.gd")
const Controls := preload("res://player/controls.gd")
const Sound := preload("res://player/sound_settings.gd")
var _local: int
var _hud := Hud.new()
var _actors: Dictionary[int, Actor] = {}
var _pickups: Dictionary[int, Pickup] = {}
var _flights: Dictionary[int, FlightView] = {}
var _bonuses: Dictionary[int, Bonus] = {}
var _drops: Dictionary[int, WaterDrop] = {}
var _heroes: Array
var _spin := 0.0


func setup(local_id: int, placements: Dictionary, drops: Array = [], bonuses: Dictionary = {}) -> void:
	# Actor poses already interpolate snapshots in render time.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_local = local_id
	# Read the same two hero resources as the menu, without entering the scene.
	var roster = load("res://island_run.tscn").instantiate()
	_heroes = roster.heroes
	roster.free()
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(_hud)
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for slot: int in placements:
		var pickup := Pickup.new()
		pickup.slot = slot
		pickup.position = placements[slot] + Vector3.UP * 0.98
		add_child(pickup)
		_pickups[slot] = pickup
	for i in drops.size():
		var drop := WaterDrop.new()
		drop.position = drops[i]
		add_child(drop)
		_drops[Battle.DROP_ID + i] = drop
	for key: int in bonuses:
		var bonus := Bonus.new()
		bonus.position = bonuses[key]
		add_child(bonus)
		bonus.setup(key == Battle.SHIELD_ID)
		_bonuses[key] = bonus
	if AudioServer.get_bus_index(Sound.EFFECTS) < 0:
		Sound.new().load_settings()


func display(players: Dictionary, unavailable: Array, title: String, seconds: int,
		result: String, limit: int) -> void:
	for slot in _pickups:
		_pickups[slot].visible = slot not in unavailable
	for key in _drops:
		_drops[key].visible = key not in unavailable
	for key in _bonuses:
		_bonuses[key].visible = key not in unavailable
	for id in _actors.keys():
		if not players.has(id):
			_actors[id].queue_free()
			_actors.erase(id)
	for id: int in players:
		var p: Dictionary = players[id]
		if not _actors.has(id):
			var actor := Actor.new()
			add_child(actor)
			actor.setup(p.colour, id == _local, _heroes[p.hero], p.name, p.hero, p.outfit)
			_actors[id] = actor
			if id == _local:
				_hud.hero = _heroes[p.hero]
		_actors[id].update_pose(p)
	_hud.update_board(players, _local, title, seconds, result, limit)


func set_zoom(active: bool) -> void:
	if active != _hud.zoomed and _actors.has(_local):
		_actors[_local].set_zoom(active, Controls.scope_fov(active))
		_hud.zoomed = active


func look(aim: Vector2) -> void:
	if _actors.has(_local):
		_actors[_local].look(aim)


func shot(id: int, slot: int, strength: int, streams: Array, hit: int) -> void:
	if _actors.has(id):
		_actors[id].fire(slot, strength, streams)
	if id == _local and hit > 0:
		_hud.feedback("Hit!")
	if _actors.has(hit):
		_actors[hit].flash()


func launch(serial: int, slot: int, origin: Vector3, velocity: Vector3) -> void:
	var flight := FlightView.new()
	_flights[serial] = flight
	add_child(flight)
	flight.start(slot, origin, velocity)


func burst(serial: int, point: Vector3, normal: Vector3, shooter: int, hits: Array) -> void:
	if _flights.has(serial):
		_flights[serial].finish(point, normal)
		_flights.erase(serial)
	if shooter == _local and not hits.is_empty():
		_hud.feedback("Hit!")
	for id in hits:
		if _actors.has(id):
			_actors[id].flash()


func notice(message: String) -> void:
	_hud.announce(message)


func filled(id: int) -> void:
	if _actors.has(id):
		_actors[id].sound(Sound.Clips.FILL)


func _process(delta: float) -> void:
	_spin += 1.15 * delta
	if _actors.has(_local):
		var eye := _actors[_local]._eyes.global_position
		for bonus in _bonuses.values():
			if bonus.visible:
				bonus.advance(_spin, eye)
	for drop in _drops.values():
		if drop.visible:
			drop.advance(_spin)
	for item: Pickup in _pickups.values():
		if item.visible:
			# The pickup model turns its numbered face towards the supplied point.
			item.advance(delta, item.global_position + Vector3(sin(_spin), 0, cos(_spin)))
