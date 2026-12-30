@tool
extends RefCounted
## The east side of the retired screen has torn away down to the paving.
## All fittings use the host's two static batches. The lamp lights the breach.
const CENTER := Vector3(-32, 2.6, -4)
const RIBS := 36
const INNER := 2.18
const OUTER := 6.28
const RUST := Color("a14d2c")
const VERDIGRIS := Color("247371")
const EDGE := Color("f7b547")


func build(host: Node3D) -> void:
	for side in [-1, 1]:
		_barrel(host, side)
		_cradle(host, side)
	# The surviving crown joins the two ends. Keep the floor level through
	# the torn mouth so the player can turn around inside without jumping.
	for i in range(5, 24):
		var roll := TAU * i / RIBS
		var radial := Vector3(cos(roll), sin(roll), 0)
		var length := 2.0 * INNER + 0.12
		host._slat(CENTER + radial * 1.98, Vector3(0.13, 0.36, length), host.IRON, roll)
		host._slat(CENTER + radial * 2.06, Vector3(0.11, 0.29, length),
				VERDIGRIS if i % 4 else RUST, roll)
		if i % 4 == 1:
			host._slat(CENTER + radial * 1.86, Vector3(0.18, 0.15, length), host.BRASS, roll)
	# Broad rear and overhead stops keep boosted jumps clear of the slats.
	host._block(CENTER + Vector3(-1.67, -0.96, 0), Vector3(0.46, 3.28, 4.4), VERDIGRIS, true)
	host._block(CENTER + Vector3(-0.14, 1.35, 0), Vector3(2.76, 0.28, 4.4), host.OAK, true)
	host._slat(CENTER + Vector3(0.79, 1.26, 0), Vector3(0.26, 0.54, 4.42), host.BRASS)
	host._lantern(CENTER + Vector3(0.79, 0.53, 0))


func _disc(host: Node3D, z: float, diameter: float, depth: float, tint: Color) -> void:
	var frame := Basis(Vector3.RIGHT, PI / 2).scaled_local(Vector3(diameter, depth, diameter))
	host._bands.append([Transform3D(frame, CENTER + Vector3.BACK * z), tint])


func _barrel(host: Node3D, side: int) -> void:
	var middle := side * (INNER + OUTER) * 0.5
	var circle := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	_disc(host, middle, 3.92, OUTER - INNER, host.INK)
	for i in RIBS:
		var roll := TAU * i / RIBS
		var radial := Vector3(cos(roll), sin(roll), 0)
		for end in [INNER, OUTER]:
			points.append(radial * 2.11 + Vector3.BACK * (end * side))
		# Slotted plates. Alternate the broken ends on the two sides of the split.
		var torn := 0.29 * (0.5 + 0.5 * sin(4.6 * i + side)) if i < 5 or i >= 24 else 0.0
		var offset := CENTER + radial * 2.0 + Vector3.BACK * (middle - side * torn * 0.5)
		var paint := VERDIGRIS if (i + side) % 7 == 0 else RUST.lightened(0.11 * (i % 3))
		host._slat(offset, Vector3(0.12, 0.272, OUTER - INNER + torn), paint, roll)
		if torn > 0.04:
			var lip := CENTER + radial * (2.04 + torn * 0.25)
			host._slat(lip + Vector3.BACK * side * (INNER - torn), Vector3(0.11, 0.27, 0.33),
					EDGE, roll, 0, side * torn * 1.8)
		for z in [2.42, 4.73, 6.17]:
			var at: Vector3 = CENTER + Vector3.BACK * side * z
			host._slat(at + radial * 2.07, Vector3(0.17, 0.37, 0.25), host.PATINA, roll)
			host._slat(at + radial * 2.16, Vector3(0.045, 0.38, 0.13), EDGE, roll)
			if i % 2 == 0:
				host._slat(at + radial * 2.19, Vector3(0.065, 0.09, 0.09), host.IRON, roll)
		if i % 6 == 0:
			var spoke := CENTER + radial * 1.1
			for z in [INNER - 0.06, OUTER + 0.06]:
				host._slat(spoke + Vector3.BACK * z * side, Vector3(1.92, 0.18, 0.15), host.BRASS, roll)
	circle.points = points
	host._collision(CENTER, circle)
	for z in [INNER - 0.14, OUTER + 0.14]:
		_disc(host, side * z, 1.29, 0.21, VERDIGRIS)
		_disc(host, side * z, 0.89, 0.31, host.BRASS)
		_disc(host, side * z, 0.52, 0.37, host.IRON)


func _cradle(host: Node3D, side: int) -> void:
	var base := CENTER + Vector3(0, -2.6, side * 4.23)
	host._block(base + Vector3.UP * 0.265, Vector3(3.55, 0.53, 4.16), host.OAK, true)
	for z in [-1.34, 1.34]:
		host._slat(base + Vector3(0, 0.33, z), Vector3(3.76, 0.46, 0.32), host.IRON)
		for end in [-1, 1]:
			host._slat(base + Vector3(1.39 * end, 0.72, z), Vector3(0.86, 0.6, 0.46),
					VERDIGRIS, end * 0.58)
	# Spilled chalk and a fallen hoop fragment flank the opening.
	for i in 6:
		var point := base + Vector3(2.11 + 0.32 * sin(i * 4.7), 0.14, side * (i * 0.38 - 1.73))
		host._slat(point, Vector3(0.47, 0.28, 0.45), host.CHALK, 0.39 * i, 0, i)
	host._slat(base + Vector3(2.67, 0.11, 0.76), Vector3(0.22, 0.21, 1.57), RUST, 0, 0, 0.18)
