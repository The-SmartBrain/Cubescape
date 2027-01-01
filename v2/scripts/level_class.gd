class_name Level
extends Node

const GROUND = preload("uid://b3aqf0ouidpy4")
const WALL = preload("uid://djxr041geaytt")
const SPAWN_POINT = preload("uid://bqcrmqjit5755")
const END_POINT = preload("res://scenes/EndPoint.tscn")
const BlockType = Block.BlockType
var type_2_scene = {BlockType.Ground: GROUND,BlockType.Wall: WALL,BlockType.Spawnpoint:SPAWN_POINT,BlockType.Endpoint:END_POINT}

var SpawnPoint: Node3D
const side_east = 1
const side_vertical = 2
const side_north = 1

# Instantiate a Block at the given position
func _block(pos: Vector3,type: BlockType) -> void:
	var block_obj = type_2_scene.get(type)
	if block_obj == null: 
		print_debug(BlockType.keys()[type]," invalid")
		return
	var block = block_obj.instantiate()
	block.block_type = type
	block.position = pos
#	$Player.transform = Transform3D.IDENTITY
	add_child(block)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
