extends RefCounted
# Runs the real level with physics. The floor is 10x10 blocks, centred on 0..9,
# so it ends at -0.5 and 9.5. Wall at (3, 0.5, 3), spawn point at (2, -0.5, 2).

const Player := preload("res://scripts/player.gd")
const LEVEL := preload("res://scenes/level.tscn")
const SPAWN := Vector3(2, 1, 2)
const OFFSET := {
	Player.Direction.South: Vector3(0, 0, -1),
	Player.Direction.North: Vector3(0, 0, 1),
	Player.Direction.West: Vector3(1, 0, 0),
	Player.Direction.East: Vector3(-1, 0, 0),
}

var tree: SceneTree = Engine.get_main_loop()
var level: Node3D
var player: Player


func test_level_puts_blocks_in_their_groups():
	await _start()
	var got := []
	for group in ["Ground", "Wall", "Spawnpoint"]:
		got.append(tree.get_nodes_in_group(group).size())
	await _stop()
	return true if got == [99, 1, 1] else "expected [99, 1, 1], got %s" % [got]


func test_player_starts_standing_on_spawn():
	await _start()
	var result = _check_at_spawn()
	await _stop()
	return result


# A box exactly 1 wide keeps touching the floor's side and never falls.
# An off-centre box makes the roll check hit the floor.
func test_collision_box_is_centred_and_slightly_smaller_than_player():
	await _start()
	var shape: CollisionShape3D = player.get_node("CollisionShape3D")
	var gap: Vector3 = Vector3(1, 2, 1) - shape.shape.size
	var pos := shape.position
	await _stop()
	if not pos.is_zero_approx():
		return "not centred: %s" % pos
	for axis in 3:
		if gap[axis] <= 0.0 or gap[axis] > 0.05:
			return "box should be a little smaller than (1, 2, 1), gap is %s" % gap
	return true


func test_roll_on_open_floor_moves_and_swaps_sides():
	await _start()
	var result = true
	for dir in OFFSET:
		await _place(Vector3(5, 1, 5))
		await _roll(dir)
		var expected: Vector3 = Vector3(5, 0.5, 5) + OFFSET[dir] * 1.5
		if not _near(player.position, expected) or player.side_vertical != 1:
			result = "direction %s: expected %s lying, got %s, vertical %s" % [dir, expected, player.position, player.side_vertical]
			break
	await _stop()
	return result


func test_roll_into_wall_returns_to_start_without_swapping():
	await _start()
	var result = true
	for dir in OFFSET:
		var start: Vector3 = Vector3(3, 1, 3) - OFFSET[dir]
		await _place(start)
		await _roll(dir)
		if not _near(player.position, start) or not _upright() or _sides() != [1, 1, 2]:
			result = "direction %s: expected %s standing, got %s, sides %s" % [dir, start, player.position, _sides()]
			break
	await _stop()
	return result


func test_second_roll_is_ignored_while_rolling():
	await _start()
	await _place(Vector3(5, 1, 5))
	player._roll_trigger(Player.Direction.East)
	await _frames(5)
	player._roll_trigger(Player.Direction.North)
	await _wait_for_roll()
	var got := player.position
	await _stop()
	var expected: Vector3 = Vector3(5, 0.5, 5) + OFFSET[Player.Direction.East] * 1.5
	return true if _near(got, expected) else "expected %s, got %s" % [expected, got]


func test_player_falls_when_fully_off_any_edge():
	await _start()
	level.set_process(false) # no respawn, so the fall stays visible
	var result = true
	for dir in OFFSET:
		# Just past the edge, touching the floor's side.
		var pos: Vector3 = Vector3(4.5, 1, 4.5) + OFFSET[dir] * 5.5
		await _place(pos)
		if player.position.y > 0.5:
			result = "direction %s: did not fall, at %s" % [dir, player.position]
			break
	await _stop()
	return result


func test_player_stays_up_when_half_over_the_edge():
	await _start()
	level.set_process(false)
	var result = true
	for dir in OFFSET:
		var start := _near_edge(dir)
		await _place(start)
		await _roll(dir) # covers the last cell and the one past the edge
		await _frames(30)
		var expected: Vector3 = start + OFFSET[dir] * 1.5 + Vector3.DOWN * 0.5
		if not _near(player.position, expected):
			result = "direction %s: expected %s, got %s" % [dir, expected, player.position]
			break
	await _stop()
	return result


func test_rolling_off_the_edge_respawns_at_spawn():
	await _start()
	var result = true
	for dir in OFFSET:
		await _place(_near_edge(dir))
		await _roll(dir)
		await _roll(dir)
		await _frames(60)
		var check = _check_at_spawn()
		if check is String:
			result = "direction %s: %s" % [dir, check]
			break
	await _stop()
	return result


func test_falling_while_lying_down_respawns_standing():
	await _start()
	await _roll(Player.Direction.West)
	player.position = Vector3(-2.5, 0, 2)
	await _frames(60)
	var result = _check_at_spawn()
	await _stop()
	return result


func test_rolling_while_falling_still_respawns_standing():
	await _start()
	player.position = Vector3(-3, -2, 2)
	player._roll_trigger(Player.Direction.West)
	await _frames(90)
	var result = _check_at_spawn()
	await _stop()
	return result


func test_top_down_camera_is_active_only_while_key_is_held():
	await _start()
	var normal: Camera3D = player.get_node("CameraController/CameraTarget/CamTurned")
	var top_down: Camera3D = player.get_node("CameraController/CameraTargetTopDown/CamTopDown")
	var before := normal.current
	Input.action_press("toggle top down cam")
	await _frames(3)
	var held := top_down.current
	Input.action_release("toggle top down cam")
	await _frames(3)
	var after := normal.current
	await _stop()
	return true if before and held and after else "normal before: %s, top-down held: %s, normal after: %s" % [before, held, after]


func _start() -> void:
	level = LEVEL.instantiate()
	tree.root.add_child(level)
	player = level.get_node("Player")
	await _frames(10)


func _stop() -> void:
	level.queue_free()
	await tree.process_frame
	await tree.physics_frame


# Waits for physics and drawn frames, so both kinds of update have run.
func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame
		await tree.process_frame


# Stands the player at pos and lets it settle.
func _place(pos: Vector3) -> void:
	player.transform = Transform3D(Basis.IDENTITY, pos)
	player.side_north = 1
	player.side_east = 1
	player.side_vertical = 2
	await _frames(15)


# Standing one cell in from the edge that dir points at: 1 or 8 on that axis.
func _near_edge(dir: Player.Direction) -> Vector3:
	var offset: Vector3 = OFFSET[dir]
	return Vector3(5, 1, 5) + offset * 3.5 - offset.abs() * 0.5


func _roll(dir: Player.Direction) -> void:
	player._roll_trigger(dir)
	await _wait_for_roll()


func _wait_for_roll() -> void:
	for i in 300:
		if player.twin == null or not player.twin.is_running():
			break
		await tree.process_frame
	await _frames(5)


func _sides() -> Array:
	return [player.side_north, player.side_east, player.side_vertical]


func _upright() -> bool:
	return player.basis.is_equal_approx(Basis.IDENTITY)


# The collision box is a little smaller than a block, so allow a small gap.
func _near(a: Vector3, b: Vector3) -> bool:
	return a.distance_to(b) < 0.02


func _check_at_spawn():
	if _near(player.position, SPAWN) and _upright() and _sides() == [1, 1, 2]:
		return true
	return "expected %s standing, got %s, upright %s, sides %s" % [SPAWN, player.position, _upright(), _sides()]
