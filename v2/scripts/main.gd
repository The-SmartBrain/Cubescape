extends Node3D


func _process(delta: float) -> void:
	$Cube.rotate_y(delta)
