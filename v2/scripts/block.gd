extends Node3D
class_name  Block

enum BlockType {Ground,Wall,Spawnpoint,Endpoint}
@export var block_type: BlockType = BlockType.Ground:
	set(val):
		remove_from_group(BlockType.keys()[block_type])
		block_type = val
		add_to_group(BlockType.keys()[block_type])

# The setter does not run for the default value, so join its group here.
# _init also runs for child classes that have their own _ready.
func _init() -> void:
	add_to_group(BlockType.keys()[block_type])

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
