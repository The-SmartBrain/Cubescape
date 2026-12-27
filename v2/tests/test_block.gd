extends RefCounted

const SCENES := {
	Block.BlockType.Ground: "res://scenes/Ground.tscn",
	Block.BlockType.Wall: "res://scenes/Wall.tscn",
	Block.BlockType.Spawnpoint: "res://scenes/SpawnPoint.tscn",
}


func test_new_block_is_in_ground_group():
	var block := Block.new()
	var got := _type_groups(block)
	block.free()
	return true if got == ["Ground"] else "expected [Ground], got %s" % [got]


func test_changing_type_leaves_the_old_group():
	var block := Block.new()
	for type in [Block.BlockType.Wall, Block.BlockType.Spawnpoint, Block.BlockType.Ground]:
		block.block_type = type
		var expected := [Block.BlockType.keys()[type]]
		var got := _type_groups(block)
		if got != expected:
			block.free()
			return "expected %s, got %s" % [expected, got]
	block.free()
	return true


func test_each_scene_has_its_own_type_and_group():
	for type in SCENES:
		var block = load(SCENES[type]).instantiate()
		var got_type = block.block_type
		var got := _type_groups(block)
		block.free()
		var expected := [Block.BlockType.keys()[type]]
		if got_type != type or got != expected:
			return "%s: expected type %s in %s, got type %s in %s" % [SCENES[type], type, expected, got_type, got]
	return true


# The block type groups this block is in, ignoring any other groups.
func _type_groups(block: Node) -> Array:
	return Block.BlockType.keys().filter(func(n): return block.is_in_group(n))
