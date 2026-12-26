@tool
extends CharacterBody3D
@export var side_north := 1:
	set(value):
		side_north = value
		_apply_size()
@export var side_east := 1:
	set(value):
		side_east = value
		_apply_size()
@export var side_vertical := 2:
	set(value):
		side_vertical = value
		_apply_size()

@export var ROLL_DURATION :float = 1.0
var twin: Tween
var anim_start_transform: Transform3D
enum Direction {North,East,West,South}
func _apply_size() -> void:
	if !Engine.is_editor_hint(): return
	if not is_node_ready():
		return
	var s := Vector3(side_east, side_vertical, side_north)
	$MeshInstance3D.mesh.size = s
	$CollisionShape3D.shape.size = s


func _ready() -> void:
	_apply_size()

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint(): return
	if Input.is_action_just_pressed("roll north"):
		_roll_trigger(Direction.North)
	elif Input.is_action_just_pressed("roll south"):
		_roll_trigger(Direction.South)
	elif Input.is_action_just_pressed("roll east"):
		_roll_trigger(Direction.East)
	elif Input.is_action_just_pressed("roll west"):
		_roll_trigger(Direction.West)
func _on_roll_finished(dir:Direction) -> void:
	twin = null
	match dir:
		Direction.North,Direction.South:
			side_north ^= side_vertical
			side_vertical ^= side_north
			side_north ^= side_vertical
		Direction.East,Direction.West:
			side_east ^= side_vertical
			side_vertical ^= side_east
			side_east ^= side_vertical

func _roll_trigger(dir:Direction) ->void:
	if twin == null or !twin.is_running():
		twin = create_tween()
		anim_start_transform = transform
		var angle  = 90- get_roll_collision_angle(dir)
		print(angle)
		twin.finished.connect(_on_roll_finished.bind(dir))
		twin.tween_method(roll.bind(dir),0.0,angle,ROLL_DURATION)
	
func get_roll_collision_angle(dir:Direction) -> int:
	var pivot := anim_start_transform.origin + Vector3(0, -side_vertical / 2.0, side_north / 2.0)
	for val in range(0,90,10):
			transform = anim_start_transform.translated(-pivot).rotated(Vector3.RIGHT, deg_to_rad(val)).translated(pivot)
			var shape := PhysicsShapeQueryParameters3D.new()
			shape.shape = $"CollisionShape3D".shape
			shape.transform = transform
			shape.exclude = [get_rid(),$"../StaticBody3D".get_rid()]
			var got := get_world_3d().direct_space_state.intersect_shape(shape)
			if len(got) != 0:
				return val
	return 0
func roll(val: float,dir: Direction) -> void:
	match dir:
		Direction.South:
			var pivot := anim_start_transform.origin + Vector3(0, -side_vertical / 2.0, side_north / 2.0)
			transform = anim_start_transform.translated(-pivot).rotated(Vector3.RIGHT, deg_to_rad(val)).translated(pivot)
		Direction.North:
			var pivot := anim_start_transform.origin + Vector3(0, -side_vertical / 2.0, -side_north / 2.0)
			transform = anim_start_transform.translated(-pivot).rotated(Vector3.RIGHT, deg_to_rad(-val)).translated(pivot)
		Direction.East:
			var pivot := anim_start_transform.origin + Vector3(side_east/2.0, -side_vertical / 2.0,0)
			transform = anim_start_transform.translated(-pivot).rotated(Vector3.FORWARD, deg_to_rad(val)).translated(pivot)
		Direction.West:
			var pivot := anim_start_transform.origin + Vector3(-side_east/2.0, -side_vertical / 2.0,0)
			transform = anim_start_transform.translated(-pivot).rotated(Vector3.FORWARD, deg_to_rad(-val)).translated(pivot)
