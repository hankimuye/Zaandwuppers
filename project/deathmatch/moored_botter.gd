extends StaticBody3D
## The original asset faces -Z. In arena coordinates the bow points east.
## Keep the visible rig and the simple solid hull independent of the renderer.
const MODEL := "res://deathmatch/botter_moored.glb"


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
