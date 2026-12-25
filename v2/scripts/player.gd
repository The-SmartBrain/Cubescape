extends CharacterBody3D

@onready var mesh: Mesh = $MeshInstance3D.mesh
@export var size := Vector3i(1,1,1);
func _ready() -> void:
	mesh.size = size

func _process(delta: float) -> void:
	pass
