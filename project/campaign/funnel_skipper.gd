extends "res://campaign/zaandskipper.gd"
## Funnel Court shares the original storm clock and water targets.


func _init() -> void:
	# The illuminated base, raised claws and ring carry the warning here.
	super(preload("res://campaign/funnel_skipper_view.gd").new(), false)
