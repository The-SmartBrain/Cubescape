# Renders a scene for a few frames and saves a PNG, then quits.
# godot --path . --script res://tools/screenshot.gd -- <scene> <out.png> [frames]
extends SceneTree


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var scene_path := args[0] if args.size() > 0 else "res://scenes/main.tscn"
	var out := args[1] if args.size() > 1 else "user://screenshot.png"
	var frames := int(args[2]) if args.size() > 2 else 10
	root.add_child(load(scene_path).instantiate())
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var err := root.get_texture().get_image().save_png(out)
	print("saved ", ProjectSettings.globalize_path(out) if out.begins_with("user://") or out.begins_with("res://") else out, " err=", err)
	quit(err)
