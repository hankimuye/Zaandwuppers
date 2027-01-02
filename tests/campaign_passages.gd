extends SceneTree
## Exercise each authored crossing with the real standing player and guard
## graph. The rest of combat is paused to isolate the geometry from the fight.
const Campaign := preload("res://campaign/island_run.gd")
const Motor := preload("res://player/motor.gd")
const Gallery := preload("res://levels/buried_gallery.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _street(path: PackedVector2Array, index: int) -> Vector3:
	var p := path[index]
	p += path[1 if index == 0 else -2].direction_to(p)
	return Vector3(p.x, 0, p.y)


# Turn off the running lane to claim a visible offensive boost or a strong
# shell. Crate contents and pearls in a flooded vault do not count.
func _reward(level):
	for item in level.supplies.get_children():
		if item.visible and item.tier in [0, 2, 3] \
				and is_equal_approx(item.global_position.y, 0.74 - Gallery.DEPTH):
			return item
	return null


func _detour(path: PackedVector2Array, prize: Vector3) -> void:
	var p := Vector2(prize.x, prize.z)
	var near := path[1]
	var index := 2
	for i in range(2, path.size()-1):
		var via := Geometry2D.get_closest_point_to_segment(p, path[i-1], path[i])
		if via.distance_squared_to(p) < near.distance_squared_to(p):
			near = via
			index = i
	path.insert(index, near)
	path.insert(index, p)
	path.insert(index, near)


func _walk(level, path: PackedVector2Array, item = null) -> bool:
	var player: Motor = level.player
	if item:
		_detour(path, item.global_position)
	var start := _street(path, 0)
	var end := _street(path, -1)
	path.insert(0,Vector2(start.x,start.z))
	path.append(Vector2(end.x,end.z))
	player.global_position = start + Vector3.UP*0.01
	player.rotation.y = 0
	player.velocity = Vector3.ZERO
	for i in range(1,path.size()):
		var target := path[i]
		var y := 0.0 if i == 1 or i >= path.size()-2 else -Gallery.DEPTH
		var budget := ceili(target.distance_to(path[i-1])*20)+60
		for tick in budget:
			var gap := target - Vector2(player.position.x,player.position.z)
			if gap.length() < 0.15 and absf(player.position.y-y) < 0.15 and player.is_on_floor():
				break
			var drop := player.simulate(gap.limit_length(), true, false, 1.0/60)
			if tick == budget-1 or player.swimming or player.underwater or drop > 2.0:
				print("  Blocked at ", player.position, " towards ", target, " drop ", drop)
				return false
		if item and item.visible and item.in_reach(0, player.global_position):
			level._collect(0)
			if item.visible or (level.double_left <= 0 if item.tier == 0 else level.shield != item.tier):
				return false
			# Spend the protection and check that standing here cannot renew it.
			level.shield = 0
			level.double_left = 0
			level._collect(0)
			if level.shield != 0 or level.double_left != 0:
				return false
	return not item or not item.visible


func _run() -> void:
	for slot in Campaign.LEVELS:
		var level = Campaign.LEVELS[slot].instantiate()
		level.difficulty = 2
		level.campaign_combat = true
		root.add_child(level)
		level.set_physics_process(false)
		await physics_frame
		await physics_frame
		var gallery: Gallery = level.get_node("Courtyard").lower_route
		var path := gallery.path.duplicate()
		var start := _street(path,0)
		var end := _street(path,-1)
		var item = _reward(level)
		var ok := _walk(level, path.duplicate())
		var back := path.duplicate()
		back.reverse()
		if not item or not _walk(level, back, item):
			print("  Could not collect a passage reward in ", level.name)
			ok = false
		# Nursery also has an authored surface path between these streets.
		# Target a bend downstairs so the shortest path cannot avoid the cellar.
		var routes = level.watch.routes
		routes.link_landings = false
		var bend := path[path.size() >> 1]
		var below := Vector3(bend.x, -Gallery.DEPTH, bend.y)
		for street: Vector3 in [start, end]:
			var route: PackedVector3Array = routes.path(level.player, street, below)
			if route.size() < 3 or route[0] != street or route[-1] != below:
				print("  No dedicated guard connection between ", street, " and ", below)
				ok = false
			for i in range(1,route.size()):
				if route[i].y != -Gallery.DEPTH or not routes.clear(level.player,route[i-1],route[i]):
					print("  Blocked guard link at ", route[i])
					ok = false
		print("PASS " if ok else "FAIL ", level.name, " ", start, " to ", end)
		if not ok:
			failures += 1
		level.queue_free()
		await process_frame
	print("Campaign passages ",Campaign.LEVELS.size()," maps, ",failures," failures")
	quit(1 if failures else 0)
