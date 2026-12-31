@tool
extends Node3D

@export_range(-360,360,1.0) var pitch : float = -50.0:
	set(val):
		pitch = val
		_apply()
@export_range(-360,360,1.0) var yaw :float = 60.0:
	set(val):
		yaw = val
		_apply()
@export_range(0,20,0.1)var distance : float = 5:
	set(val):
		distance = val
		_apply()

func _ready() -> void:
	_apply()

func _apply() -> void:
	rotation.x = deg_to_rad(pitch)
	rotation.y = deg_to_rad(yaw)
	var gamma = 90 + pitch
	var rad = sin(deg_to_rad(gamma))*distance
	var h =  cos(deg_to_rad(gamma))*distance
	var x = sin(deg_to_rad(yaw))*rad
	var z = cos(deg_to_rad(yaw))*rad
	position.x = x
	position.z = z
	position.y = h
	
