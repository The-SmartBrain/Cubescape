extends Node3D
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

func _to_spawn_point() -> void:
	$Player.position = SpawnPoint.position
	$Player.side_east = side_east
	$Player.side_north =side_north
	$Player.side_vertical = side_vertical
	$Player.rotation =Vector3.ZERO
	$Player.position.y = $Player.side_vertical/2.0
	$Player.update_standing_on()

# Instantiate a Block at the given position
func _block(pos: Vector3,type: BlockType) -> void:
	var block_obj = type_2_scene.get(type)
	if block_obj == null: 
		print_debug(BlockType.keys()[type]," invalid")
		return
	var block = block_obj.instantiate()
	block.block_type = type
	block.position = pos
	$Player.transform = Transform3D.IDENTITY
	add_child(block)
func _on_won() -> void:
	print("WON! Congrats")
	$Label.show()
	
func _ready() -> void:
	$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTarget/CamTurned
	$Player.won.connect(_on_won)
	_block(Vector3(3,0.5,3),BlockType.Wall)
	_block(Vector3(2,-0.5,2),BlockType.Spawnpoint)
	_block(Vector3(8,-0.5,8),BlockType.Endpoint)
	_block(Vector3(8,-0.5,9),BlockType.Endpoint)
	SpawnPoint = get_tree().get_first_node_in_group("Spawnpoint")

	for x in range(10):
		for  z in range(10):
			if x == SpawnPoint.position.x and z == SpawnPoint.position.z :
				continue 
			if x == 8 and z == 8:
				continue
			if x == 8 and z == 9:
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
