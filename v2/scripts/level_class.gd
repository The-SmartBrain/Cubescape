class_name Level
extends Node

const GROUND = preload("uid://b3aqf0ouidpy4")
const WALL = preload("uid://djxr041geaytt")
const SPAWN_POINT = preload("uid://bqcrmqjit5755")
const END_POINT = preload("res://scenes/EndPoint.tscn")
const EMPTY = preload("uid://f2f686brnwvx")
const BlockType = Block.BlockType
const type_2_scene = {BlockType.Ground: GROUND,BlockType.Wall: WALL,BlockType.Spawnpoint:SPAWN_POINT,BlockType.Endpoint:END_POINT,BlockType.Empty:EMPTY}
			
		

@export_range(1,100,1) var level_width :int = 10:
	set(val):
		level_width= val
		_apply_resize()
@export_range(1,100,1) var level_length :int = 10:
	set(val):
		level_length= val
		_apply_resize()
const side_east = 1
const side_vertical = 2
const side_north = 1
var SpawnPoint := Vector2i(1,1)

func _apply_resize():
	if !is_node_ready(): return
	$GridManager.width = level_width
	$GridManager.length = level_length

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
