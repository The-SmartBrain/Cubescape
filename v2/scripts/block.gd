extends Node3D
class_name  Block

enum BlockType {Ground,Wall,Spawnpoint,Endpoint,Empty}

static func bt2str(bt:BlockType) -> String:
	return BlockType.keys()[bt]

@export var block_type: BlockType = BlockType.Ground:
	set(val):
		if block_type != BlockType.Empty:
			remove_from_group(bt2str(block_type))
		block_type = val
		if block_type != BlockType.Empty:
			add_to_group(bt2str(block_type))

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
