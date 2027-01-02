extends RefCounted
## Fisherman's jacket and overalls are separate. A common waxed finish
## continues onto the first-person shooting sleeve.
const Tailor := preload("garment_mesh.gd")
const ORANGE := Color("fb5416")
const YELLOW := Color("ffbe18")
const RUBBER := Color("171b27")
const STRAP := Color("ffc53b")
const LEATHER := Color("ad6630")
const STEEL := Color("d3dcdb")
const CORD := Color("fff3db")
const RIGHT := Vector3.RIGHT
const UP := Vector3.UP
const FRONT := Vector3.BACK
static var _waxed := {}


static func swatch(shirt: int) -> Color:
	return ORANGE if shirt == 8 else YELLOW


static func sleeve(shirt: int) -> StandardMaterial3D:
	if not _waxed.has(shirt):
		var finish := StandardMaterial3D.new()
		finish.albedo_color = swatch(shirt)
		finish.roughness = 0.34
		finish.metallic_specular = 0.37
		_waxed[shirt] = finish
	return _waxed[shirt]


static func jacket(m: Tailor, shirt: int) -> void:
	var dye := swatch(shirt)
	var cloth := sleeve(shirt)
	var seam := dye.darkened(0.27)
	m.cut([Vector2(1.114, 0.277), Vector2(1.069, 0.322), Vector2(1.018, 0.344),
			Vector2(0.94, 0.358), Vector2(0.758, 0.351), Vector2(0.681, 0.34),
			Vector2(0.625, 0.317)], Color.WHITE, cloth, Vector3.ZERO, 1, TAU, 7, 64)
	# Collar, folded hood and its binding.
	m.cut([Vector2(1.128, 0.349), Vector2(1.091, 0.367), Vector2(1.033, 0.358),
			Vector2(1.008, 0.348)], Color.WHITE, cloth)
	m.cut([Vector2(1.136, 0.344), Vector2(1.124, 0.355)], seam)
	m.bead(Vector3(0, 0.988, -0.295), Vector3(0.285, 0.14, 0.121), dye, 24)
	m.bead(Vector3(0, 1.032, -0.302), Vector3(0.267, 0.094, 0.127), seam, 24)
	for s: float in [-1, 1]:
		m.cord(Vector3(s*0.23, 1.068, -0.263), Vector3(0, 0.95, -0.389),
				0.04, dye, null, 0.046)
	# The storm flap sits just above the front seam. Keep it close under a bib.
	m.cut([Vector2(1.12, 0.362), Vector2(1.086, 0.375), Vector2(1.035, 0.371),
			Vector2(0.943, 0.373), Vector2(0.722, 0.364), Vector2(0.674, 0.354)],
			dye.lightened(0.085), null, Vector3.ZERO, 1, 0.22, 0, 6)
	for i in 4:
		var y := 1.073 - i*0.119
		var point := Vector3(0, y, 0.374 - i*0.002)
		m.bead(point, Vector3(0.019, 0.019, 0.009), seam)
		m.bead(point + FRONT*0.007, Vector3(0.014, 0.014, 0.006), STEEL)
	for s: float in [-1, 1]:
		var start := Vector3(0.107*s, 1.063, 0.35)
		var cord := Vector3(0.115*s, 0.952 + 0.014*s, 0.346)
		m.bead(start, Vector3.ONE*0.016, STEEL)
		m.cord(start, cord, 0.008, CORD)
		m.cord(cord, cord - UP*0.026, 0.011, RUBBER)


static func bib(m: Tailor, lower: int) -> void:
	var dye := swatch(lower+3)
	var shade := dye.darkened(0.24)
	var webbing := STRAP if lower == 5 else LEATHER
	# Front panel fits over the storm flap and the waist of a traditional shirt.
	m.cut([Vector2(0.929, 0.364), Vector2(0.927, 0.389), Vector2(0.895, 0.404), Vector2(0.79, 0.392),
			Vector2(0.703, 0.389), Vector2(0.622, 0.355)],
			Color.WHITE, sleeve(lower+3), Vector3.ZERO, 1, 1.48)
	m.cut([Vector2(0.93, 0.39), Vector2(0.912, 0.4)], shade, null, Vector3.ZERO, 1, 1.48)
	# A folded lip on the bib pocket.
	m.cut([Vector2(0.841, 0.405), Vector2(0.8, 0.411), Vector2(0.793, 0.399)],
			dye.lightened(0.07), null, Vector3.ZERO, 1, 0.795)
	m.cut([Vector2(0.796, 0.409), Vector2(0.785, 0.401)],
			shade, null, Vector3.ZERO, 1, 0.795)
	for s: float in [-1, 1]:
		m.bead(Vector3(0.122*s, 0.82, 0.39), Vector3.ONE*0.012, STEEL, 8)
		# Carry each suspender under the collar, then through a steel clip.
		var turn := Basis(UP, s*0.566)
		var axis := turn.z
		m.cut([Vector2(1.119, 0.334), Vector2(1.105, 0.376), Vector2(0.99, 0.38),
				Vector2(0.909, 0.393)], webbing, null, Vector3.ZERO, 1, 0.15, 0, 5, turn)
		var clip := UP*0.969 + axis*0.381
		m.bead(clip, Vector3(0.046, 0.032, 0.028), RUBBER)
		m.cord(clip-turn.x*0.038+axis*0.024, clip+turn.x*0.038+axis*0.024, 0.009, STEEL)
		var button := UP*0.881 + axis*0.404
		m.bead(button, Vector3.ONE*0.023, shade)
		m.bead(button+axis*0.009, Vector3.ONE*0.018, STEEL)
		var shoulder := Vector3(s*0.214, 1.076, -0.268)
		var mid := Vector3(0, 0.794, -0.392)
		m.cord(shoulder, mid, 0.032, webbing)
		m.cord(mid, Vector3(-s*0.122, 0.63, -0.305), 0.032, webbing)
	m.bead(Vector3(0, 0.794, -0.412), Vector3(0.058, 0.055, 0.017), RUBBER)
	m.bead(Vector3(0, 0.794, -0.429), Vector3.ONE*0.016, STEEL)


static func seat(m: Tailor, lower: int) -> void:
	m.cut([Vector2(0.686, 0.349), Vector2(0.591, 0.366), Vector2(0.487, 0.337),
			Vector2(0.39, 0.298), Vector2(0.352, 0.026)], Color.WHITE, sleeve(lower+3),
			Vector3.ZERO, 0.966, TAU, 8, 64)
	m.cut([Vector2(0.697, 0.357), Vector2(0.664, 0.363)], swatch(lower+3).darkened(0.18))


static func leg(m: Tailor, lower: int, side: int) -> void:
	var base := RIGHT*(side*0.16)
	m.cut([Vector2(0.521, 0.155), Vector2(0.403, 0.176), Vector2(0.313, 0.156),
			Vector2(0.259, 0.161), Vector2(0.221, 0.132), Vector2(0.197, 0.093)],
			Color.WHITE, sleeve(lower+3), base, 1.27, TAU, 7, 48)


static func boot(m: Tailor, side: int) -> void:
	var base := RIGHT*(side*0.16)
	m.cut([Vector2(0.242, 0.148), Vector2(0.218, 0.154), Vector2(0.106, 0.115),
			Vector2(0.041, 0.111)], RUBBER, null, base, 1.19)
	m.cut([Vector2(0.253, 0.148), Vector2(0.239, 0.161), Vector2(0.211, 0.159)],
			Color("303846"), null, base, 1.2)
	m.bead(base + Vector3(0, 0.073, 0.064), Vector3(0.133, 0.079, 0.204), RUBBER, 20)
	m.bead(base + Vector3(0, 0.031, 0.063), Vector3(0.136, 0.038, 0.21), Color("343343"), 20)
