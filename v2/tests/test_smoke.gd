extends RefCounted


func test_main_scene_loads():
	var s: PackedScene = load("res://scenes/main.tscn")
	if s == null:
		return "main.tscn failed to load"
	var n := s.instantiate()
	var ok := n.has_node("Cube")
	n.free()
	return ok
