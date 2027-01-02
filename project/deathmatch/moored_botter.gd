extends StaticBody3D
## The original asset faces -Z. In arena coordinates the bow points east.
## Keep the visible rig and the simple solid hull independent of the renderer.
const MODEL := "res://deathmatch/botter_moored.glb"


# Half-breadths at the model's waterline, inset within the oak planking.
# Keep the tiller and bowsprit over open water. The same offsets work at
# the larger boarding scale because each boat is transformed into sheet space.
const WATERLINE := [
	Vector2(-5.32, 0.48), Vector2(-5.12, 0.78), Vector2(-4.8, 1.09),
	Vector2(-4.38, 1.33), Vector2(-3.81, 1.54), Vector2(-3.06, 1.73),
	Vector2(-2.11, 1.85), Vector2(-0.79, 1.91), Vector2(0.52, 1.89),
	Vector2(1.66, 1.79), Vector2(2.42, 1.67), Vector2(3.55, 1.32),
	Vector2(4.3, 0.97), Vector2(4.86, 0.56), Vector2(5.17, 0.17)]


func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		var boat: Node3D = load(MODEL).instantiate()
		boat.rotation.y = -PI / 2
		# The source stores the wood swatches as RGB byte values in a
		# linear glTF factor. Recover their deep oak and tar tones locally.
		var paints := {}
		for mesh: MeshInstance3D in boat.find_children("*", "MeshInstance3D", true, false):
			var base := mesh.get_active_material(0) as StandardMaterial3D
			if not base:
				continue
			if not paints.has(base):
				var paint := base.duplicate() as StandardMaterial3D
				paint.albedo_color = base.albedo_color.srgb_to_linear()
				paints[base] = paint
			mesh.material_override = paints[base]
		add_child(boat)
	# A swimmer can pass under the keel. Thin lines and furled canvas do
	# not catch the capsule or stop a jet. Keep the mast solid above deck.
	var stations := [Vector4(-5.96, 0.21, 0.0, 1.12), Vector4(-4.3, 1.51, -0.66, 0.73),
			Vector4(-1, 2.12, -0.92, 0.57), Vector4(2.6, 2.02, -0.91, 0.89),
			Vector4(4.95, 1.34, -0.42, 1.42), Vector4(6.23, 0.15, 0.54, 2.04)]
	for i in stations.size() - 1:
		var hull := ConvexPolygonShape3D.new()
		var points := PackedVector3Array()
		for section: Vector4 in [stations[i], stations[i+1]]:
			for side in [-1, 1]:
				points.append(Vector3(section.x, section.z, side * section.y * 0.59))
				points.append(Vector3(section.x, 0.14, side * section.y))
				points.append(Vector3(section.x, section.w, side * section.y))
		hull.points = points
		_solid(hull, Vector3.ZERO)
	var mast := CylinderShape3D.new()
	mast.radius = 0.15
	mast.height = 11.6
	_solid(mast, Vector3(1.05, 6.45, 0))


func _solid(shape: Shape3D, centre: Vector3) -> void:
	var collider := CollisionShape3D.new()
	collider.position = centre
	collider.shape = shape
	add_child(collider)


static func fit_water(surface: MeshInstance3D, boats: Array) -> void:
	# Bisect the surface through each berth so the cut-outs are open
	# notches in the strips. This keeps every polygon simple to triangulate.
	# Do this once at build time instead of testing every water pixel.
	var half := surface.mesh.get_aabb().size * 0.5
	var rows := PackedFloat32Array([-half.z, half.z])
	var cuts: Array[PackedVector2Array] = []
	for boat: Node3D in boats:
		var frame := surface.global_transform.affine_inverse() * boat.global_transform
		if absf(frame.origin.y) > 0.01 or absf(frame.origin.z) >= half.z or absf(frame.origin.x) >= half.x:
			continue
		rows.append(frame.origin.z)
		var hull := PackedVector2Array()
		for side in [1, -1]:
			for i in WATERLINE.size():
				var p: Vector2 = WATERLINE[i if side > 0 else -i - 1]
				var v := frame * Vector3(p.x, 0, p.y * side)
				hull.append(Vector2(v.x, v.z))
		cuts.append(hull)
	if cuts.is_empty():
		return
	rows.sort()
	var water := SurfaceTool.new()
	water.begin(Mesh.PRIMITIVE_TRIANGLES)
	water.set_material(surface.get_active_material(0))
	water.set_normal(Vector3.UP)
	for i in rows.size() - 1:
		var a := rows[i]
		var b := rows[i + 1]
		if is_equal_approx(a, b):
			continue
		var strips: Array[PackedVector2Array] = [PackedVector2Array([
				Vector2(-half.x, a), Vector2(half.x, a), Vector2(half.x, b), Vector2(-half.x, b)])]
		for cut in cuts:
			var clipped: Array[PackedVector2Array] = []
			for strip in strips:
				clipped.append_array(Geometry2D.clip_polygons(strip, cut))
			strips = clipped
		for strip in strips:
			for index in Geometry2D.triangulate_polygon(strip):
				water.add_vertex(Vector3(strip[index].x, 0, strip[index].y))
	water.index()
	surface.mesh = water.commit()
