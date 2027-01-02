extends SceneTree
## Inspect the actual triangles, including both orientations and the enlarged boat.
const Urk := preload("res://deathmatch/urk_arena.gd")
const Basin := preload("res://deathmatch/havenkom.gd")
const Stien := preload("res://deathmatch/ommelebommelestien.gd")
const Ship := preload("res://deathmatch/kotter.gd")
const Pool := preload("res://levels/swim_volume.gd")
const Botter := preload("res://deathmatch/moored_botter.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _wet(surface: MeshInstance3D, at: Vector3) -> bool:
	var local := surface.to_local(at)
	var top := local + Vector3.UP
	var vertices := surface.mesh.get_faces()
	for i in range(0, vertices.size(), 3):
		if Geometry3D.ray_intersects_triangle(top, Vector3.DOWN, vertices[i],
				vertices[i+1], vertices[i+2]) != null:
			return true
	return false


func _run() -> void:
	var count := 0
	var maps := {3: Urk, 4: Basin, 6: Stien, 7: Ship}
	for index in maps:
		var arena: Urk = maps[index].new()
		arena.variant = index
		root.add_child(arena)
		var pool: Pool
		for child in arena.get_children():
			if child is Pool and (child.surface or arena is Ship):
				pool = child
				break
		var surface := pool.surface
		if arena is Ship:
			# The ocean is normally built only with a renderer.
			if not arena.has_node("SeaSurface"):
				arena._shoreline()
			surface = arena.get_node("SeaSurface")
		for boat in arena.get_children():
			if boat is Botter:
				count += 1
				var dry := true
				for x in [-4.0, -2.0, 0.6]:
					for z in [-1.25, 0.0, 1.25]:
						dry = dry and not _wet(surface, boat.to_global(Vector3(x, 0, z)))
				_check(dry, "%s dry working well at %s" % [arena.level_id, boat.position])
				for side in [-1, 1]:
					_check(_wet(surface, boat.to_global(Vector3(-2, 0, side*2.15))),
							"water beside the gunwale")
				_check(pool.contains(boat.to_global(Vector3(0, -1.65, 0))), "water under the keel")
		arena.free()
	_check(count == 5, "five boats across four maps")
	print("Waterline failures ", failures)
	quit(1 if failures else 0)
