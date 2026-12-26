extends RefCounted

const Player := preload("res://scripts/player.gd")


func test_on_roll_finished_north_swaps_north_and_vertical():
	return _check_rolls([Player.Direction.North], [3, 2, 1])


func test_on_roll_finished_south_swaps_north_and_vertical():
	return _check_rolls([Player.Direction.South], [3, 2, 1])


func test_on_roll_finished_east_swaps_east_and_vertical():
	return _check_rolls([Player.Direction.East], [1, 3, 2])


func test_on_roll_finished_west_swaps_east_and_vertical():
	return _check_rolls([Player.Direction.West], [1, 3, 2])


func test_on_roll_finished_north_twice_restores_sizes():
	return _check_rolls([Player.Direction.North, Player.Direction.North], [1, 2, 3])


# Starts from [north, east, vertical] = [1, 2, 3]: all different, so any wrong
# swap is visible. Returns true, or a message describing the mismatch.
func _check_rolls(dirs: Array, expected: Array):
	var player := Player.new()
	player.side_north = 1
	player.side_east = 2
	player.side_vertical = 3

	for dir in dirs:
		player._on_roll_finished(dir)

	# Read the results before freeing the node.
	var got := [player.side_north, player.side_east, player.side_vertical]
	player.free()
	if got != expected:
		return "expected [north, east, vertical] = %s, got %s" % [expected, got]
	return true
