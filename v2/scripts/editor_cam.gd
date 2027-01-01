extends RTSCamera
signal block_placed(point: Vector3)
signal block_removed(point: Vector3)
func _ready():
	super._ready()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	super._process(delta)
	if $RayCast3D.is_colliding():
		var point :Vector3= $RayCast3D.get_collision_point()
		$Picker.position = round(point)
		if (Input.is_action_just_pressed("Place Block")):
			block_placed.emit(point)
		if (Input.is_action_just_pressed("Remove Block")):
			block_removed.emit(point)
			
		
		
