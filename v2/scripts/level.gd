extends Level
var move_count : int = 0:
	set(val): 
		move_count = val 
		$Label2.text = "Moves:" + str(move_count)
func _to_spawn_point() -> void:
	$Player.reset(SpawnPoint.position,side_east,side_north,side_vertical)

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

	#_to_spawn_point()
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle top down cam"):
		$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTargetTopDown/CamTopDown
	if Input.is_action_just_released("toggle top down cam"):
		$Player.ACTIVE_CAMERA = $Player/CameraController/CameraTarget/CamTurned
		
	if $Player.position.y <= -5:
		_to_spawn_point()
