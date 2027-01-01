extends Resource
## Authored character defaults. Live movement and equipment belong to the session.
const Blaster := preload("res://player/blaster.gd")

@export var id: StringName
@export var display_name: String
@export var portrait: Texture2D
@export var sleeve := Blaster.BLUE
@export var cuff := Blaster.ORANGE
@export var trim := Blaster.SHELL

@export_group("Campaign")
@export_range(0.9, 1.1, 0.01) var pace := 1.0
@export_range(0.9, 1.1, 0.01) var agility := 1.0
@export_range(0.9, 1.1, 0.01) var sand_gain := 1.0
