# Headless test runner: godot --headless --fixed-fps 60 --script res://tests/run_tests.gd
# (--fixed-fps runs the physics tests faster than real time; they pass without it too)
# Runs every test_*.gd in res://tests; each test file extends RefCounted and
# defines test_* methods that return true on pass (or a String describing failure).
# Tests may use await, e.g. to let physics frames pass.
extends SceneTree


func _initialize() -> void:
	await process_frame # nodes added before the first frame are not ready yet
	var failed := 0
	var passed := 0
	var dir := DirAccess.open("res://tests")
	for f in dir.get_files():
		if not (f.begins_with("test_") and f.ends_with(".gd")):
			continue
		var inst = load("res://tests/" + f).new()
		for m in inst.get_method_list():
			if not String(m.name).begins_with("test_"):
				continue
			var r = await inst.call(m.name)
			if r is bool and r:
				passed += 1
				print("PASS ", f, "::", m.name)
			else:
				failed += 1
				printerr("FAIL ", f, "::", m.name, " -> ", r)
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
