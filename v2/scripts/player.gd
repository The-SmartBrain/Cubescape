extends CharacterBody3D

# Current sizes: start as SizeManager's, then swap with every roll.
var side_north :int
var side_east :int    
var side_vertical :int
var standing_on  : Array[Node3D]
signal won()
signal roll_done()
@export var ROLL_DURATION :float = 0.85
@export var CAMERA_SMOOTHING  :float = 0.05
@export var ACTIVE_CAMERA: Camera3D:
	set(val):
		if val == null: return
		if ACTIVE_CAMERA != null: ACTIVE_CAMERA.current = false
		ACTIVE_CAMERA = val
		ACTIVE_CAMERA.current = true
		
@export var ROLL_COLLISION_DELTA : int = 3: #The step of the collision detection function for rolling. In Degrees
	set(value):
		ROLL_COLLISION_DELTA = max(1,value)
@export var FALL_SPEED:float = 2
@export var BOUNCE_BACK: float =10.0 #deg
@export var ANIM_WEIGTH :float = 0.7 # smaller -> snappier, bigger -> heavier
@export var FALL_ROTATION: float = 260.0

var twin: Tween
var last_dir : Direction = Direction.North;
var anim_start_transform: Transform3D
enum Direction {North,East,West,South}
var _dir_2_func = {Direction.North: _roll_north, Direction.South: _roll_south,Direction.East: _roll_east, Direction.West: _roll_west }
func _opp_dir(dir:Direction) -> Direction:
	match dir:
		Direction.North:
			return Direction.South
		Direction.South:
			return Direction.North
		Direction.East:
			return Direction.West
		Direction.West:
			return Direction.East
	return Direction.South
	
		

func _roll_north(val:float) -> void:
	var pivot := anim_start_transform.origin + Vector3(0, -side_vertical / 2.0, side_north / 2.0)
	transform = anim_start_transform.translated(-pivot).rotated(Vector3.RIGHT, deg_to_rad(val)).translated(pivot) 
func _roll_south(val:float) -> void:
	var pivot := anim_start_transform.origin + Vector3(0, -side_vertical / 2.0, -side_north / 2.0)
	transform = anim_start_transform.translated(-pivot).rotated(Vector3.RIGHT, deg_to_rad(-val)).translated(pivot)
func _roll_east(val: float) -> void:
	var pivot := anim_start_transform.origin + Vector3(-side_east/2.0, -side_vertical / 2.0,0)
	transform = anim_start_transform.translated(-pivot).rotated(Vector3.FORWARD, deg_to_rad(-val)).translated(pivot)
func _roll_west(val:float) -> void:
	var pivot := anim_start_transform.origin + Vector3(side_east/2.0, -side_vertical / 2.0,0)
	transform = anim_start_transform.translated(-pivot).rotated(Vector3.FORWARD, deg_to_rad(val)).translated(pivot)

func _roll_origin(val:float,dir:Direction) -> void:
	match dir:
		Direction.North:
			basis =basis.rotated(Vector3.RIGHT, deg_to_rad(val))
		Direction.South:
			basis =basis.rotated(Vector3.RIGHT, deg_to_rad(-val))
		Direction.East:
			basis =basis.rotated(Vector3.FORWARD, deg_to_rad(-val))
		Direction.West:
			basis =basis.rotated(Vector3.FORWARD, deg_to_rad(val))


func _on_exited_deadzone(body: Node3D)->void:
		if body == $".":
			$Area3D.position = position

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
		
	last_dir = dir
	update_standing_on()
	roll_done.emit()

func check_win() -> bool:
	var nodes = get_tree().get_nodes_in_group(Block.BlockType.keys()[Block.BlockType.Endpoint])
	if len(standing_on) == 0: return false
	if len(nodes) != len(standing_on): return false
	for node in nodes:
		if !standing_on.has(node): return false
	won.emit()
	return true

func _roll_trigger(dir:Direction) ->void:
	if twin == null or !twin.is_running():
		twin = create_tween()
		anim_start_transform = transform
		var angle  = get_roll_collision_angle(dir)
		if (angle != 90):
			animate_bounce(angle,dir)
		else:
			twin.finished.connect(_on_roll_finished.bind(dir))
			twin.set_trans(Tween.TRANS_QUAD)
			twin.set_ease(Tween.EASE_IN_OUT)
			twin.tween_method(roll.bind(dir),0.0,90,ROLL_DURATION)

func animate_fall(dir: Direction) -> void:
	if twin == null or !twin.is_running():
		$CollisionShape3D.disabled = true
		anim_start_transform = transform
		twin = create_tween()
		twin.set_trans(Tween.TRANS_QUAD)
		twin.set_ease(Tween.EASE_IN)
		twin.tween_method(_roll_origin.bind(dir),0.0,230,5.5/FALL_SPEED)
func animate_bounce(angle: float,dir: Direction)-> void:
	angle = max(0,angle-ROLL_COLLISION_DELTA)
	twin.set_trans(Tween.TRANS_QUAD)
	twin.set_ease(Tween.EASE_IN)
	twin.tween_method(roll.bind(dir),0.0,angle,ROLL_DURATION * ANIM_WEIGTH * sqrt(angle/ 90.0))
	twin.tween_method(roll.bind(dir),angle,0.0,ROLL_DURATION * ANIM_WEIGTH * sqrt(angle/ 90.0))
	var bounce_back_angle = min (BOUNCE_BACK,get_roll_collision_angle(_opp_dir(dir)))
	twin.set_ease(Tween.EASE_OUT)
	twin.tween_method(roll.bind(_opp_dir(dir)),0.0 ,bounce_back_angle,ROLL_DURATION * ANIM_WEIGTH  * sqrt(bounce_back_angle/ 90.0))
	twin.set_ease(Tween.EASE_IN)
	twin.tween_method(roll.bind(_opp_dir(dir)),bounce_back_angle,0.0,ROLL_DURATION * ANIM_WEIGTH  * sqrt(bounce_back_angle/ 90.0))
func calc_grid_positions() -> Array[Vector2]:
	var a = side_east
	var b = side_north
	var ul_corner = Vector2(position.x-a/2.0,position.z+b/2.0)
	var lr_corner = Vector2(position.x+a/2.0,position.z-b/2.0)
	var x = ul_corner.x + 0.5
	var z = ul_corner.y + 0.5 -1
	var list : Array[Vector2] 
	while (z >= lr_corner.y):
		while (x <= lr_corner.x) :
			list.append(Vector2(x,z))
			x += 1.0
		x = ul_corner.x +0.5
		z -= 1
	return list
	
func update_standing_on() -> void:
	var list = calc_grid_positions()
	var space_state = get_world_3d().direct_space_state
	var results  : Array[Node3D]
	for center in list: 
		var from = Vector3(center.x,position.y,center.y)
		var to = from
		to.y -= 3
		var query = PhysicsRayQueryParameters3D.create(from,to)
		query.exclude = [self]
		var result : Dictionary= space_state.intersect_ray(query)
		if (result.is_empty()): continue
		results.append(result.get("collider").get_parent())
	standing_on = results
	if len(standing_on) == 0: animate_fall(last_dir)
	check_win()

func get_roll_collision_angle(dir:Direction) -> int:
	var transform_function = _dir_2_func.get(dir)
	var shape := PhysicsShapeQueryParameters3D.new()
	shape.shape = $"CollisionShape3D".shape.duplicate()
	shape.shape.size -= Vector3.ONE*0.01 # reduce the size a bit too avoid false collisions
	shape.exclude = [get_rid()]
	for val in range(0,90,ROLL_COLLISION_DELTA):
			transform_function.call(val)
			shape.transform = transform
			var got := get_world_3d().direct_space_state.intersect_shape(shape)
			if len(got) != 0:
				return val
	return 90

func roll(val: float,dir: Direction) -> void:
	var transform_function = _dir_2_func.get(dir)
	transform_function.call(val)

func reset(pos: Vector3,east:int,north:int,vertical:int) -> void:
	position = pos
	side_east = east
	$SizeManager.side_east =east
	side_north = north
	$SizeManager.side_north = north
	side_vertical =vertical
	$SizeManager.side_vertical = vertical
	rotation = Vector3.ZERO
	position.y = side_vertical/2.0
	$CollisionShape3D.disabled = false	
	$Area3D.position = position
	update_standing_on()
	if twin != null:
		twin.kill()
		twin = null

func _ready() -> void:
	if ACTIVE_CAMERA == null: ACTIVE_CAMERA = $CameraController/CameraTarget/CamTurned
	$Area3D.position = position
	$Area3D.body_exited.connect(_on_exited_deadzone)

func _physics_process(dt: float) -> void:
	move_and_collide(Vector3.DOWN*dt*FALL_SPEED)

	
	if Input.is_action_just_pressed("roll north"):
		_roll_trigger(Direction.North)
	elif Input.is_action_just_pressed("roll south"):
		_roll_trigger(Direction.South)
	elif Input.is_action_just_pressed("roll east"):
		_roll_trigger(Direction.East)
	elif Input.is_action_just_pressed("roll west"):
		_roll_trigger(Direction.West)

	$"CameraController".position.x = lerp($"CameraController".position.x,$Area3D.position.x,CAMERA_SMOOTHING)
	$"CameraController".position.z = lerp($"CameraController".position.z,$Area3D.position.z,CAMERA_SMOOTHING)
	
