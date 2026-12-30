extends "res://campaign/sand_sculpt.gd"
## The four membranes radiate from their hinges. UV2 stores distance along
## the ray and the perimeter parameter, so veins stay rooted through a beat.
const RAYS := 64
const STEPS := 12
const FORE := [
	Vector2(0.02, 0.32), Vector2(0.36, 0.72), Vector2(0.93, 1.09), Vector2(1.59, 1.24),
	Vector2(1.96, 1.23), Vector2(1.86, 0.86), Vector2(1.73, 0.52), Vector2(1.54, 0.21),
	Vector2(1.29, -0.06), Vector2(1.01, -0.19), Vector2(0.66, -0.25),
	Vector2(0.37, -0.24), Vector2(0.03, -0.16)]
const HIND := [
	Vector2(0.05, 0.20), Vector2(0.46, 0.28), Vector2(0.96, 0.18), Vector2(1.31, 0.06),
	Vector2(1.51, -0.21), Vector2(1.45, -0.49), Vector2(1.29, -0.75), Vector2(1.07, -0.94),
	Vector2(0.86, -1.06), Vector2(0.63, -1.23), Vector2(0.37, -0.99), Vector2(0.17, -0.70),
	Vector2(0.04, -0.28)]
static var _parts := {}
static var hulls: Array[PackedVector3Array] = []


func meshes() -> Dictionary:
	if _parts.is_empty():
		_body()
		_mask()
		_limbs()
		for i in 4:
			_parts[StringName("wing%d" % i)] = _wing(i % 2 * 2 - 1, i > 1)
	return _parts


func _wing(side: int, hind: bool) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_color(Color.RED if hind else Color.BLACK)
	var hull := PackedVector3Array()
	var curve := HIND if hind else FORE
	for i in RAYS + 1:
		var t := float(i) / RAYS
		var u := (curve.size()-1) * t
		var k := mini(floori(u), curve.size()-2)
		var rim: Vector2 = curve[k].cubic_interpolate(curve[k+1], curve[maxi(0,k-1)],
				curve[mini(curve.size()-1,k+2)], u-k)
		var scallop := sin(t * PI * 14)
		rim *= 1.0 - 0.031 * scallop*scallop * smoothstep(0.20, 0.4, t)
		for j in STEPS + 1:
			var r := lerpf(0.025, 1.0, float(j) / STEPS)
			var at := rim * r
			var z := sin(r*PI)*0.075 + r*r*(0.029*scallop - 0.096)
			var point := Vector3(at.x * side, at.y, z)
			# Include the arched middle of the silk in the water target.
			if (j == STEPS or j == 0 or j == STEPS / 2) and i % 4 == 0:
				for dz in [-0.055, 0.055]:
					hull.append(point + Vector3.BACK * dz)
			tool.set_uv(at)
			tool.set_uv2(Vector2(r, t))
			tool.add_vertex(point)
			if j > 0 and i > 0:
				var n := i * (STEPS + 1) + j
				var a := n - STEPS - 2
				var b := a + 1 if side > 0 else n - 1
				var c := n - 1 if side > 0 else a + 1
				for ix in [a, b, n, a, n, c]:
					tool.add_index(ix)
	hulls.append(hull)
	tool.generate_normals()
	return tool.commit()


# A stem tapered towards both ends. The up vector keeps the cross-section
# stable on the curled antennae and folded legs.
func _stem(a: Vector3, b: Vector3, width: float, finish: int, lift := 1.0) -> void:
	var length := a.distance_to(b)
	var up := Vector3.BACK if absf((b-a).normalized().y) > 0.84 else Vector3.UP
	_loft([[0,0,0,width*0.55,width*0.55,0.73*lift],
			[length*0.24,0,0,width,width,lift],
			[length*0.90,0,0,width*0.38,width*0.38,1.13*lift],
			[length,0,0,0.002,0.002,0.9*lift]], _frame(a, b-a, up), finish, 7)


func _body() -> void:
	_loft([[-1.30,0,-0.13,0.02,0.02,0.4],[-1.13,0,-0.11,0.13,0.14,0.75],
			[-0.64,0,-0.06,0.24,0.24,0.9],[-0.25,0,0,0.31,0.32,0.79],
			[0.12,0,0,0.42,0.40,0.94],[0.41,0,0,0.37,0.34,0.88],
			[0.58,0,0,0.18,0.16,0.49]], Transform3D.IDENTITY, Finish.SAND, 24)
	for i in 5:
		var r := 0.17 + i*0.036
		_loft([[-0.14,0,0,r*0.71,r*0.71,0.51],[-0.09,0,0,r,r,0.96],
				[0.0,0,0,r*1.04,r*1.04,1.17],[0.12,0,0,r*0.86,r*0.86,0.6]],
				_frame(Vector3(0,-0.11+i*0.019,-1.06+0.16*i),Vector3(0,0.1,1)),
				Finish.PLUME if i%2==0 else Finish.BRASS)
	# Shingled guard hairs around the nape, shorter below the throat.
	for layer in 2:
		for i in 24:
			var angle := (i+0.5*layer)*TAU/24
			var dir := Vector3(cos(angle),sin(angle),0)
			var root := dir*0.32 + Vector3.BACK * (0.40-layer*0.17)
			var tip := dir*(0.47 + 0.05*sin(5*angle)+0.036*dir.y)
			tip.z = -0.09 - layer*0.21+0.04*cos(angle*7)
			_stem(root,tip,0.085,Finish.SAND,0.88+0.28*dir.y)
	_parts[&"thorax"] = _finish_mesh()


func _mask() -> void:
	_loft([[-0.32,0,0,0.024,0.024,0.28],[-0.20,0,0,0.26,0.26,0.70],
			[-0.047,0,0,0.36,0.325,1.0],[0.16,0,0,0.31,0.24,0.93],
			[0.285,0,-0.047,0.175,0.157,0.91],[0.34,0,-0.064,0.002,0.003,0.68]],
			Transform3D.IDENTITY,Finish.SAND,24)
	for s in [-1,1]:
		var eye := _frame(Vector3(s*0.222,0,0.203),Vector3(s,0.38,-0.72))
		_loft([[-0.20,0,0,0.01,0.01,0.24],[-0.11,0,0,0.089,0.115,0.92],
				[0.02,0,0,0.121,0.158,1.0],[0.126,0,0,0.097,0.131,0.90],
				[0.192,0,0,0.013,0.015,0.75]],eye,Finish.SOCKET,16)
		_loft([[-0.22,0,0.061,0.008,0.018,0.38],[-0.107,0,0.11,0.072,0.064,0.86],
				[0.073,0,0.146,0.123,0.09,1.27],[0.20,0,0.193,0.075,0.048,1.11],
				[0.32,0,0.236,0.004,0.004,1.2]],eye,Finish.PLUME,16)
		_stem(Vector3(0.09*s,0.121,0.274),Vector3(s*0.37,0.312,0.024),0.034,Finish.BRASS)
		_loft([[-0.061,0,0,0.024,0.021,0.61],[0.068,0,-0.03,0.076,0.08,0.94],
				[0.156,-0.037*s,-0.068,0.042,0.054,1.22],[0.203,-0.103*s,-0.183,0.003,0.006,1.0]],
				_frame(Vector3(0.198*s,-0.139,0.183),Vector3(s*0.06,-0.29,1)),Finish.PLUME,12)
		for i in 4:
			_stem(Vector3(s*0.24,-0.15,0.12), Vector3(s*(0.42-0.04*i),-0.19-0.057*i,0.05),0.058,Finish.SAND)
	# The proboscis coils beneath the two palps in a tight vertical scroll.
	var last := Vector3(0, -0.138, 0.26)
	for i in 25:
		var t := i / 24.0
		var a := t * TAU * 1.35
		var radius := 0.11 - 0.086*t
		var tip := Vector3(0.0, -0.29 + radius*cos(a), 0.316 + radius*sin(a))
		_stem(last, last.lerp(tip, 1.22), 0.028, Finish.BRASS)
		last = tip
	_parts[&"mask"] = _finish_mesh()
	for closed in [false,true]:
		for s in [-1,1]:
			var eye := _frame(Vector3(s*0.227,0.00,0.203),Vector3(s,0.38,-0.72))
			var r := 0.011 if closed else 0.091
			_loft([[-0.148,0,0,0.03,0.003,0.24],[-0.09,0,0,0.099,r*0.8,0.84],
					[0.025,0,0,0.146,r,0.98],[0.109,0,0.008,0.118,r*0.87,0.74],
					[0.171,0,0.02,0.062,0.009,0.58]],eye,Finish.SAND if closed else Finish.AMBER,16)
		_parts[&"closed" if closed else &"eyes"] = _finish_mesh()


func _limbs() -> void:
	var last := Vector3.ZERO
	for i in 15:
		var t := (i+1) / 15.0
		var p := Vector3(t*0.59, 0.72*sin(1.84*t)+0.04*t, -0.22*t+0.22*sin(PI*t))
		_stem(last,last.lerp(p,1.22),0.032-0.013*t,Finish.BRASS)
		var fin := 0.039 + sin(t*PI)*0.115
		for s in [-1,1]:
			var tooth := Vector3(s*fin*(1.02-t)+0.036, -s*fin*(0.51+0.42*t)+0.07*(1.0-t), -0.036)
			_stem(last, last+tooth, 0.02, Finish.PLUME if i<11 else Finish.BRASS,1.35)
		last = p
	_parts[&"comb"] = _finish_mesh()
	_stem(Vector3.ZERO,Vector3.BACK*1.12,0.071,Finish.PLUME)
	_parts[&"thigh"] = _finish_mesh()
	_stem(Vector3.ZERO,Vector3.BACK*1.09,0.042,Finish.BRASS)
	_stem(Vector3.BACK*0.84,Vector3(0,0.11,1.18),0.021,Finish.PLUME)
	_parts[&"shin"] = _finish_mesh()
