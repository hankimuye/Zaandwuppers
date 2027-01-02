extends "res://player/overlay.gd"
## Match-only information around the existing weapon rack and refill cue.
const Motor := preload("res://player/motor.gd")
const Actor := preload("match_actor.gd")
var _gun := Pistol.new(null, 0, 0, true, true)
var _participants := {}
var _local: int
var _title: String
var _seconds: int
var _limit: int
var _result: String
var _notice: String
var _notice_time := 0.0
var _hit_time := 0.0
var _tab := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hints = false
	visual_refill = true
	set_capacity(Pistol.LARGE_CAPACITY)


func update_board(players: Dictionary, id: int, title: String, seconds: int,
		result: String, limit: int) -> void:
	_local = id
	_title = title
	_seconds = seconds
	_result = result
	_limit = limit
	if players.has(id):
		var p: Dictionary = players[id]
		var old: Dictionary = _participants.get(id, {})
		if old.is_empty() or p.life != old.life:
			_hit_time = 0.0
			_remaining = p.water
		elif p.soak > old.soak or p.shield < old.shield:
			_hit_time = 0.24
		if p.slot == Pistol.RIFLE and _slot != p.slot:
			feedback("Water rifle    ·    %s   4× scope" % Controls.keycap(&"zoom"))
		rifle_time = p.rifle_reload
		_gun.slot = p.slot
		_slot = p.slot
		_inventory = p.owned
		encounter(p.shield, p.double_time)
		show_air(p.air / Motor.AIR_SECONDS, p.underwater, p.swimming)
		_strength = _gun.strength() * (2 if _double > 0 else 1)
		_shot_cost = _gun.shot_cost()
		set_water(p.water, 0)
	_participants = players
	queue_redraw()


func announce(message: String) -> void:
	_notice = message
	_notice_time = 2.4
	queue_redraw()


func _process(delta: float) -> void:
	if _participants.has(_local):
		var p: Dictionary = _participants[_local]
		advance(delta, p.dip > 0, p.submerged, -1)
	if _tab != Input.is_key_pressed(KEY_TAB) or _notice_time > 0 or _hit_time > 0:
		_tab = Input.is_key_pressed(KEY_TAB)
		_notice_time = maxf(0, _notice_time - delta)
		_hit_time = maxf(0, _hit_time - delta)
		queue_redraw()


func _gauges() -> void:
	var p: Dictionary = _participants[_local]
	var ratio := minf(1, size.x / BAR_WIDTH)
	var top := _bar_top()
	draw_rect(Rect2(0, top, size.x, size.y - top), INK)
	draw_rect(Rect2(0, top + 2, size.x, 3 * ratio), ACCENT)
	draw_set_transform(Vector2((size.x - BAR_WIDTH * ratio) * 0.5, top), 0, Vector2.ONE * ratio)
	for x: int in [220, 410, 870, 1096]:
		draw_rect(Rect2(x - 2, 6, 4, 97), WELL)
		draw_rect(Rect2(x + 2, 6, 1, 97), STEEL)
	if _submerged or _air < 1:
		_breath()
	_water(0)
	_portrait(hero, Rect2(237, 22, 62, 62))
	_label(314, 35, "SCORE", 16, ACCENT, 85, HORIZONTAL_ALIGNMENT_CENTER)
	_label(314, 78, str(p.score), 37, PAPER, 85, HORIZONTAL_ALIGNMENT_CENTER)
	_rack()
	var tint := Color("ff9c6e") if p.soak >= 4 else PACK
	var y := 32 if _shield else 36
	_label(893, y, "SOAK", 16, PAPER)
	_label(974, y + 2, "%d / 5" % p.soak, 22, tint, 98, HORIZONTAL_ALIGNMENT_RIGHT)
	var bar := 44 if _shield else 54
	for i in 5:
		draw_rect(Rect2(893 + 37 * i, bar, 32, 19 if _shield else 23), tint if i < p.soak else TRACK)
		draw_rect(Rect2(893 + 37 * i, bar, 32, 3), PAPER if i < p.soak else STEEL)
	if _shield:
		_label(893, 88, "SHIELD", 16, SHELL_COLORS[2])
		for i in 2:
			var pearl := Vector2(1027 + 34 * i, 82)
			draw_circle(pearl, 11, SHELL_COLORS[2] if i < _shield else STEEL, true, -1, true)
			draw_circle(pearl, 7, PAPER if i < _shield else WELL, true, -1, true)
	_label(1097, 37, _title.to_upper(), 13 if _title.length() > 14 else 16, ACCENT, 183, HORIZONTAL_ALIGNMENT_CENTER)
	_label(1097, 78, "%d:%02d" % [_seconds / 60, _seconds % 60], 35,
			Color("ff9c6e") if _seconds < 30 else PAPER, 183, HORIZONTAL_ALIGNMENT_CENTER)
	draw_set_transform(Vector2.ZERO)


func _standings() -> void:
	var ids := _participants.keys()
	ids.sort_custom(func(a, b): return _participants[a].score > _participants[b].score)
	var height := 112 + ids.size() * 43
	draw_rect(Rect2(Vector2.ZERO, size), Color(WELL, 0.5))
	draw_set_transform((size - Vector2(510, height)) * 0.5)
	_panel(Rect2(0, 0, 510, height))
	_label(20, 42, _title if _result.is_empty() else _result, 27, ACCENT, 470, HORIZONTAL_ALIGNMENT_CENTER)
	_label(49, 80, "PLAYER", 16, PACK)
	_label(386, 80, "SCORE", 16, PACK, 85, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in ids.size():
		var id: int = ids[i]
		var p: Dictionary = _participants[id]
		var y := 115 + i * 43
		if id == _local:
			draw_rect(Rect2(10, y - 28, 490, 38), Color("286485"))
		draw_circle(Vector2(30, y - 8), 8, Actor.tint(p.colour), true, -1, true)
		_label(49, y, p.name, 21, PAPER, 320)
		_label(386, y, str(p.score), 23, PAPER, 85, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if not _result.is_empty() or _tab:
		_standings()
		return
	if not _participants.has(_local):
		return
	var p: Dictionary = _participants[_local]
	if p.soak >= 5:
		_gauges()
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.56))
		_line("Out of air!" if _submerged and _air <= 0 else "Soaked!", size.y * 0.45, 50, PAPER)
		_line("Back in %d" % maxi(1, ceili(p.respawn)), size.y * 0.45 + 48, 24, PACK)
	else:
		if _submerged:
			draw_rect(Rect2(0, 0, size.x, _bar_top()), Color("035f9338"))
		super()
		if _hit_time > 0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(WATER, _hit_time))
		if p.protection > 0:
			_badge("Protected   ·   %.1f s" % p.protection, 22, PACK)
	_panel(Rect2(16, 18, 194, 40))
	_label(31, 44, "%d / %d" % [_participants.size(), _limit], 18, ACCENT)
	_label(93, 44, "TAB   Scores", 16, PAPER)
	if _notice_time > 0:
		_badge(_notice, 68, PAPER)
