extends RefCounted
## Stage the player in front of a switch for gate, floor and save tests.
## Route tests instead walk to it using campaign_run.gd.
static func engage(session) -> bool:
	var tree: SceneTree = session.get_tree()
	var player: CharacterBody3D = session.player
	var yaw := player.rotation.y
	var pitch: float = session.eyes.rotation.x
	var used := true
	for lever in session.objective.levers:
		if lever.reward >= 0 or lever.pulled:
			continue
		player.global_position = lever.to_global(Vector3(0, 0.01, 1.45))
		player.velocity = Vector3.ZERO
		player.rotation.y = lever.global_rotation.y
		session.eyes.rotation.x = -0.29
		for i in 3:
			await tree.physics_frame
		for down in [true, false]:
			var event := InputEventKey.new()
			event.keycode = KEY_E
			event.physical_keycode = KEY_E
			event.pressed = down
			tree.root.push_input(event)
		for i in 2:
			await tree.physics_frame
		if not lever.pulled:
			print("Missed control ", lever.name, " from ", player.position)
			used = false
	player.rotation.y = yaw
	session.eyes.rotation.x = pitch
	return used
