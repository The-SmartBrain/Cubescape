extends Node3D
const GROUND = preload("uid://b3aqf0ouidpy4")
const WALL = preload("uid://djxr041geaytt")
const SPAWN_POINT = preload("uid://bqcrmqjit5755")

const BlockType = Block.BlockType
var type_2_scene = {BlockType.Ground: GROUND,BlockType.Wall: WALL,BlockType.Spawnpoint:SPAWN_POINT}
var SpawnPoint: Node3D
const side_east = 1
const side_vertical = 2
const side_north = 1

func _to_spawn_point() -> void:
	$Player.position = SpawnPoint.position
	print($Player.position)
	$Player.side_east = side_east
	$Player.side_north =side_north
	$Player.side_vertical = side_vertical
	$Player.rotation =Vector3.ZERO
	$Player.position.y = $Player.side_vertical/2.0
	
# Instantiate a Block at the given position
func _block(pos: Vector3,type: BlockType) -> void:
	var block = type_2_scene.get(type).instantiate()
	block.block_type = type
	block.position = pos
	$Player.transform = Transform3D.IDENTITY
	add_child(block)

	
func _ready() -> void:
	$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTarget/CamTurned
	_block(Vector3(3,0.5,3),BlockType.Wall)
	_block(Vector3(2,-0.5,2),BlockType.Spawnpoint)
	SpawnPoint = get_tree().get_first_node_in_group("Spawnpoint")

	for x in range(10):
		for  z in range(10):
			if x == SpawnPoint.position.x and z == SpawnPoint.position.z :
				continue 
			_block(Vector3(x,-0.5,z),BlockType.Ground)
	
	_to_spawn_point()
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle top down cam"):
		$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTargetTopDown/CamTopDown
	if Input.is_action_just_released("toggle top down cam"):
		$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTarget/CamTurned
		
	if $Player.position.y <= -3:
		_to_spawn_point()
