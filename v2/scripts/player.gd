@tool
extends CharacterBody3D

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
		if not is_node_ready():
				return
		var s := Vector3(side_east, side_vertical, side_north)
		$MeshInstance3D.mesh.size = s
		$CollisionShape3D.shape.size = s
