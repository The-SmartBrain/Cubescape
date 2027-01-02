extends Level
var move_count : int = 0:
	set(val): 
		move_count = val 
		$Label2.text = "Moves:" + str(move_count)
func _to_spawn_point() -> void:
	$Player.reset(Vector3(SpawnPoint.x,0,SpawnPoint.y),side_east,side_north,side_vertical)

func _on_won() -> void:
	print("WON! Congrats")
	$Label.show()
func _on_roll_done() -> void:
	move_count += 1
func _ready() -> void:
	$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTarget/CamTurned
	$Player/SizeManager.side_east = side_east
	$Player/SizeManager.side_north  = side_north 
	$Player/SizeManager.side_vertical = side_vertical
	$Player.won.connect(_on_won)
	$Player.roll_done.connect(_on_roll_done)
	for y in range(level_length):
		for x in range(level_width):
			$GridManager.put_block(Vector2i(x,y))
	$GridManager.put_block(SpawnPoint,BlockType.Spawnpoint)
	$GridManager.put_block(Vector2i(9,9),BlockType.Endpoint)
	$GridManager.put_block(Vector2i(9,8),BlockType.Endpoint)
	$GridManager.put_block(Vector2i(2,2),BlockType.Wall)
	$GridManager.put_block(Vector2i(2,4),BlockType.Wall)

	_to_spawn_point()
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle top down cam"):
		$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTargetTopDown/CamTopDown
	if Input.is_action_just_released("toggle top down cam"):
		$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTarget/CamTurned
		
	if $Player.position.y <= -5:
		_to_spawn_point()
