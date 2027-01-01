extends Level

func _on_block_placed(point: Vector3):
	print("Placed:",point)
	_block(round(point),BlockType.Ground)
func _on_block_removed(point: Vector3):
	print("Removed:",point)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_block(Vector3(0,0,0),BlockType.Ground)
	$RTSCamera.block_placed.connect(_on_block_placed)
	$RTSCamera.block_removed.connect(_on_block_removed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
