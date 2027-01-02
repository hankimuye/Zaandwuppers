extends "res://campaign/sand_attack.gd"
## Each bomb uses the existing intercept, splash, cover and one-impact rules.
const Bomb := preload("res://campaign/skallebieter_bomb.gd")
var bombs: Array[Bomb] = []
var damage := 30
var shots := 0


func _ready() -> void:
	hide()


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	var next: Bomb
	for bomb in bombs:
		if not bomb.visible:
			next = bomb
			break
	if not next:
		next = Bomb.new(damage)
		add_child(next)
		bombs.append(next)
	show()
	next.launch(origin, target, sender)
	shots += 1
	cue.emit(&"attack")


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var power := 0
	var active := false
	for bomb in bombs:
		power += bomb.advance(delta, player)
		active = active or bomb.visible
	visible = active
	return power
