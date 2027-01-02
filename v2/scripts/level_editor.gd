extends Level

func _on_block_placed(point: Vector3):
	print("Placed:",point)
	var p := Vector2i(roundi(point.x),roundi(point.z))
	$GridManager.put_block(p,BlockType.Ground)
func _on_block_removed(point: Vector3):
	var p := Vector2i(roundi(point.x),roundi(point.z))
	$GridManager.put_block(p,BlockType.Empty)
	print("Removed:",point)

func _apply_resize():
	if !is_node_ready(): return
	$GridManager.width = level_width
	$GridManager.length = level_length

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$RTSCamera.block_placed.connect(_on_block_placed)
	$RTSCamera.block_removed.connect(_on_block_removed)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_apply_resize()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (Input.is_action_just_released("Pause")):
		print("escpae",Input.mouse_mode)
		if (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED):
			print("1")
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif (Input.mouse_mode == Input.MOUSE_MODE_VISIBLE):
			print("2")
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
