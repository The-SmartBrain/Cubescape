@tool
extends Node3D
# Editor-only sizing: changing a side resizes the player's mesh, collision and
# deadzone. In game, player.gd copies these once and tracks its own sizes.

@export var side_north := 1:
	set(value):
		side_north = value
		_apply_size()
@export var side_east := 1:
	set(value):
		side_east = value
		_apply_size()
@export var side_vertical := 2:
	set(value):
		side_vertical = value
		_apply_size()

func _ready() -> void:
	_apply_size()

func _apply_size() -> void:
	if !Engine.is_editor_hint(): return
	if not is_node_ready():
		return
	var s := Vector3(side_east, side_vertical, side_north)
	$"../MeshInstance3D".mesh.size = s
	$"../CollisionShape3D".shape.size = s * 0.995
	$"../Area3D/CollisionShape3D2".shape.size = Vector3(side_east*1.3,side_vertical*3,side_north*1.3)
