@tool
extends Node3D

const DEF_X_SIZE := 10
const DEF_Z_SIZE := 10

@export_range(0,100,1) var x :int = DEF_X_SIZE:
	set(val):
		x = val
		_apply()
@export_range(0,100,1) var z: int =DEF_Z_SIZE:
	set(val):
		z = val
		_apply()
func _apply(): 
	if !is_node_ready(): return
	$Grid.scale.x = x/float(DEF_X_SIZE)
	$Grid.scale.z = z/float(DEF_Z_SIZE)
	$CollisionShape3D.shape.size = Vector3(x,0.1,z)
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_apply()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
