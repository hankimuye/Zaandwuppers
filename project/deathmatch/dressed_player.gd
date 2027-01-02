extends Node3D
## Cosmetic model only. The preview faces +Z. In play the gun and the
## shooting sleeve follow the aim while the outfit follows the capsule.
const Outfit := preload("outfit.gd")
const Cloth := preload("urk_fabric.gd")
const Head := preload("capsule_head.gd")
const Oilskins := preload("oilskins.gd")
const Motion := preload("player_motion.gd")
const Tailor := preload("garment_mesh.gd")
const INK := Color("181929")
const BLACK := Color("101422")
const RED := Color("ae1536")
const GOLD := Color("f5b940")
const PEARL := Color("faf0da")
var outfit: int
var motion := Motion.new()
var _parts: Array[MeshInstance3D] = []
var _shine := StandardMaterial3D.new()


func build(hero: int, code: int, in_match := false) -> void:
	outfit = code
	var skin: Color = Outfit.SKINS[Outfit.choice(code, Outfit.SKIN)]
	var shirt := Outfit.choice(code, Outfit.SHIRT)
	var lower := Outfit.choice(code, Outfit.LOWER)
	add_child(motion)
	motion.rig(lower in [2, 3, 4], lower >= 5)
	var head := Head.new()
	motion.neck.add_child(head)
	head.position = -Motion.NECK
	head.build(hero, Outfit.choice(code, Outfit.HAT), skin, Outfit.choice(code, Outfit.HAIR),
			Outfit.choice(code, Outfit.COLOUR))
	var body := Tailor.new()
	if shirt >= 8:
		Oilskins.jacket(body, shirt)
	else:
		_shirt(body, shirt, lower >= 5)
	if lower >= 5:
		Oilskins.bib(body, lower)
	if not in_match:
		_arm(body, shirt, skin, -1)
	_mount(body, motion.torso, Motion.WAIST)
	var arm := Tailor.new()
	_arm(arm, shirt, skin, 1)
	_mount(arm, motion.free_arm, Motion.SHOULDER * Vector3(-1, 1, 1))
	var hips := Tailor.new()
	if lower >= 5:
		Oilskins.seat(hips, lower)
	else:
		_lower(hips, lower)
	_mount(hips, motion.seat, Motion.WAIST)
	for i in 2:
		var side := 2*i - 1
		var thigh := Tailor.new()
		var foot := Tailor.new()
		if lower >= 5:
			Oilskins.leg(thigh, lower, side)
			Oilskins.boot(foot, side)
		else:
			_leg(thigh, foot, lower, side)
		var hip := motion.legs[i].position
		_mount(thigh, motion.legs[i], hip)
		_mount(foot, motion.shins[i], hip + motion.shins[i].position)
	if in_match:
		_shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_shine.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_shine.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_parts.assign(find_children("*", "MeshInstance3D", true, false))
		_shine.albedo_color = Color.TRANSPARENT


func _mount(tailor: Tailor, joint: Node3D, pivot: Vector3) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = tailor.finish()
	joint.add_child(piece)
	piece.position = -pivot


func _arm(body: Tailor, shirt: int, skin: Color, side: int) -> void:
	var shoulder := Vector3(0.321 * side, 0.954, 0.002)
	var wrist := Vector3(0.411 * side, 0.722, 0.096)
	var cuff := shoulder.lerp(wrist, 0.82)
	var colour := Cloth.swatch(shirt) if shirt < 5 else INK
	if shirt >= 8:
		colour = Oilskins.swatch(shirt)
	body.bead(shoulder, Vector3(0.093, 0.085, 0.09), colour)
	body.cord(shoulder, cuff, 0.099, Color.WHITE, sleeve(shirt), 0.084)
	body.cord(cuff, wrist, 0.088, PEARL if shirt < 3 else BLACK)
	body.cord(cuff, cuff.lerp(wrist, 0.28), 0.089, RED if shirt < 3 else INK)
	body.bead(wrist + Vector3(0, -0.049, 0.023), Vector3(0.081, 0.09, 0.083), skin)
	body.bead(wrist + Vector3(-0.045*side, -0.032, 0.085), Vector3(0.043, 0.052, 0.041), skin)


func flash(amount: float) -> void:
	# Skip a second pass over every mesh outside the brief hit or protection flash.
	var previous := _shine.albedo_color.a
	if previous == amount:
		return
	if previous == 0.0 or amount == 0.0:
		for part in _parts:
			part.material_overlay = _shine if amount > 0 else null
	_shine.albedo_color = Color(0.28, 0.9, 1, amount)


static func sleeve(shirt: int) -> Material:
	if shirt >= 8:
		return Oilskins.sleeve(shirt)
	# The brocade bib sits over a separate black blouse.
	return Cloth.shirt(4 if shirt >= 5 else shirt)


func _shirt(m: Tailor, shirt: int, bib: bool) -> void:
	m.cut([Vector2(1.12, 0.222), Vector2(1.079, 0.302), Vector2(1.016, 0.344),
			Vector2(0.87, 0.362), Vector2(0.695, 0.343), Vector2(0.62, 0.321)],
			Color.WHITE, Cloth.shirt(shirt))
	var brocade := shirt >= 5
	# Stand collar and round gold throat studs, or pearl edging and garnets.
	m.cut([Vector2(1.11, 0.297), Vector2(1.062, 0.348), Vector2(1.019, 0.351)],
			PEARL if brocade else RED)
	for i in 36:
		var a := TAU * i / 36
		var radial := Vector3(sin(a), 0, cos(a))
		if brocade:
			m.bead(radial * 0.353 + Vector3.UP*1.053, Vector3.ONE*0.024, Color("7e1631"), 8)
		elif i == 1 or i == 35:
			m.bead(radial * 0.351 + Vector3.UP*1.047, Vector3.ONE*0.026, GOLD)
	if brocade or bib:
		return
	# The lanyard hangs forward of the chest, with a binding at its lowest point.
	var last := Vector3.ZERO
	for i in 25:
		var u := i / 12.0 - 1
		var y := 0.872 + 0.211 * u*u
		var p := Vector3(0.375*sin(u*0.69), y, (0.377 - 0.018*u*u)*cos(u*0.69))
		if i:
			m.cord(last, p, 0.021, GOLD if i in [8, 17] else BLACK)
		last = p
	m.bead(Vector3(0, 0.875, 0.375), Vector3(0.031, 0.035, 0.026), INK)
	for side in [-1, 1]:
		for button in 3:
			var y := 0.739 + 0.121 * button
			var pos := Vector3(0.23 * side, y, 0.267 if button != 1 else 0.279)
			m.bead(pos, Vector3.ONE*0.019, PEARL if shirt < 3 else GOLD)


func _leg(thigh: Tailor, foot: Tailor, lower: int, side: int) -> void:
	var base := Vector3(0.15*side, 0, 0)
	foot.bead(base + Vector3(0, 0.071, 0.055), Vector3(0.122, 0.075, 0.19), BLACK, 20)
	foot.bead(base + Vector3(0, 0.026, 0.051), Vector3(0.12, 0.035, 0.19), Color("302731"))
	foot.bead(base + Vector3(0, 0.132, 0.131), Vector3(0.054, 0.014, 0.026), GOLD)
	foot.cut([Vector2(0.275, 0.083), Vector2(0.076, 0.086)], BLACK, null, base)
	if lower < 2:
		var shade := Color("21273c") if lower == 0 else Color("ad8561")
		thigh.cut([Vector2(0.522, 0.177), Vector2(0.41, 0.19), Vector2(0.28, 0.168),
				Vector2(0.214, 0.104), Vector2(0.201, 0.075)], shade, null, base, 1.33, TAU, 8)
	else:
		thigh.cut([Vector2(0.48, 0.098), Vector2(0.21, 0.086)], BLACK, null, base)


func _lower(m: Tailor, lower: int) -> void:
	var trousers := lower < 2
	var shade := Color("21273c") if lower == 0 else Color("ad8561")
	if trousers:
		m.cut([Vector2(0.645, 0.316), Vector2(0.548, 0.346), Vector2(0.44, 0.338),
				Vector2(0.323, 0.255), Vector2(0.296, 0.07)], shade, null, Vector3.ZERO, 0.94, TAU, 12)
		m.cut([Vector2(0.677, 0.346), Vector2(0.59, 0.352)], BLACK)
		for side in [-1, 1]:
			var coin := Vector3(0.061 * side, 0.633, 0.349)
			m.bead(coin, Vector3(0.055, 0.055, 0.017), Color("e2e8f1"), 24)
			m.bead(coin + Vector3.BACK*0.014, Vector3(0.042, 0.042, 0.009), Color("8994ad"))
			m.bead(coin + Vector3.BACK*0.021, Vector3(0.031, 0.031, 0.007), Color("f9fcff"))
	else:
		# The boezel wraps partway round the pleated dark underskirt.
		m.cut([Vector2(0.62, 0.324), Vector2(0.53, 0.352), Vector2(0.145, 0.433),
				Vector2(0.135, 0.378)], Color("501934"), null, Vector3.ZERO, 0.94, TAU, 26, 104)
		m.cut([Vector2(0.63, 0.352), Vector2(0.53, 0.372), Vector2(0.179, 0.445)],
				Color.WHITE, Cloth.apron(lower), Vector3.ZERO, 0.96, 2.85, 24, 72)
		m.cut([Vector2(0.703, 0.35), Vector2(0.598, 0.359)], Color.WHITE, Cloth.apron(lower))
		m.cut([Vector2(0.647, 0.359), Vector2(0.614, 0.363)], RED if lower != 4 else INK)
		for i in 48:
			var a := TAU*i/48
			m.bead(Vector3(sin(a)*0.362, 0.63, cos(a)*0.362), Vector3.ONE*0.009, PEARL, 6)
