extends Resource
## Art for one playable character. No weapon, movement or campaign state.
const Blaster := preload("res://player/blaster.gd")

@export var id: StringName
@export var portrait: Texture2D
@export var sleeve := Blaster.BLUE
@export var cuff := Blaster.ORANGE
@export var trim := Blaster.SHELL
