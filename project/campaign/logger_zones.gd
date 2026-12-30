extends "res://campaign/korrel_zones.gd"
## Follow the animal as it rears. Keep the low snout forward of the chest
## and leave air under the curl, even when viewed from the side.
const View := preload("res://campaign/logger_view.gd")
var _body: int
var _crest: int
var _paws: Array[int] = []
var _horns: Array[int] = []


func _build() -> void:
	_body = _zone([Vector3(-0.88, 0.39, 0.63), Vector3(-0.57, 0.88, 1.19),
			Vector3(0, 1.16, 1.40), Vector3(0.52, 1.08, 1.18), Vector3(0.83, 0.66, 0.76)])
	_crest = _zone([Vector3(0.56, 1.0, 0.91), Vector3(1.02, 0.79, 0.61),
			Vector3(1.37, 0.6, 0.43), Vector3(1.61, 0.41, 0.28)])
	_weak = _zone([Vector3(-0.57, 0.26, 0.35), Vector3(-0.26, 0.53, 0.63),
			Vector3(0.06, 0.73, 0.63), Vector3(0.39, 0.62, 0.45), Vector3(0.61, 0.26, 0.18)])
	for i in 2:
		_paws.append(_zone([Vector3(-0.37, 0.54, 0.57), Vector3(-0.13, 0.53, 0.59),
				Vector3(0.24, 0.43, 0.45), Vector3(0.46, 0.26, 0.24)]))
		_horns.append(_zone([Vector3(-0.15, 0.15, 0.07), Vector3(0.25, 0.21, 0.18),
				Vector3(0.49, 0.23, 0.15), Vector3(0.63, 0.12, 0.09)]))


func follow(view: View) -> void:
	var body := view.body_pose()
	var head := view.head_pose()
	shape_owner_set_transform(_body, body.translated_local(Vector3(0, 0, -0.19)))
	shape_owner_set_transform(_crest, body.translated_local(Vector3(0, 0, 0.14)))
	shape_owner_set_transform(_weak, head.translated_local(Vector3(0, 0, 0.13)))
	for i in 2:
		shape_owner_set_transform(_paws[i], view.paw_pose(i))
		var root := Vector3((i * 2 - 1) * 0.85, 0, 0.30)
		shape_owner_set_transform(_horns[i], head.translated_local(root))


func zone(index: int) -> Zone:
	var owner_id := shape_find_owner(index)
	if owner_id in _paws or owner_id in _horns:
		return Zone.SHELL
	return super(index)
