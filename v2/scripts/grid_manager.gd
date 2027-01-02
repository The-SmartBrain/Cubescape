@tool
extends Node3D

const type2scene = Level.type_2_scene
const BlockType = Block.BlockType
const DEF_X_SIZE := 10
const DEF_Z_SIZE := 10 
var pos_to_node = {}
var block_grid : BlockGrid = null 
var _dirty: bool = false # != (is_emma_dirty_minded)

@export_range(1,100,1) var width :int = DEF_X_SIZE:
	set(val):
		width = maxi(val,1)
		_request_apply()
@export_range(1,100,1) var length: int =DEF_Z_SIZE:
	set(val):
		length = maxi(val,1)
		_request_apply()
	
	
func _request_apply()->void:
	if _dirty == false:
		_dirty = true
		_apply.call_deferred()
	
func _apply(): 
	_dirty = false
	if !is_node_ready(): return
	position  = Vector3(width/2.0-0.5,0.005,length/2.0-0.5)
	$Grid.scale.x = width/float(DEF_X_SIZE)
	$Grid.scale.z = length/float(DEF_Z_SIZE)
	$CollisionShape3D.shape.size = Vector3(width,0.1,length)
	regen_grid()


func regen_grid() -> void:
	var children := $Blocks.get_children()
	for kid in children:
		$Blocks.remove_child(kid)
		kid.queue_free()
	pos_to_node.clear()
	gen_grid()
func gen_grid() -> void:
	# Copies: width/length can change mid-loop (Remote inspector edits).
	var w := width
	var l := length
	if block_grid == null:
		block_grid = BlockGrid.new(w,l)
	if block_grid.width != w or block_grid.length != l:
		block_grid.rescale(w,l)
	for y in range(l):
		for x in range(w):
			var pos := Vector3(x,-0.5,y)
			var type := block_grid.type_at(x,y)
			if type == BlockType.Empty:
				continue
			var block = _block(pos,type)
			pos_to_node[Vector2i(x,y)] =  block
func _block(pos: Vector3,type: BlockType) -> Node3D:
	var block_obj = type2scene.get(type)
	if block_obj == null: 
		print_debug(BlockType.keys()[type]," invalid")
		return
	var block = block_obj.instantiate()
	block.block_type = type
	block.position = pos
	$Blocks.add_child(block)
	return block

func put_block(pos:Vector2i,type:BlockType=BlockType.Ground) -> Node3D:
	if block_grid == null:
		gen_grid()
	if pos.x >= block_grid.width: return null
	if pos.y >= block_grid.length: return null 
	if pos.x < 0 or pos.y < 0 : return null
	block_grid.put(BlockGrid.BlockEntry.new(type,-1),pos.x,pos.y)
	var node :Node3D= pos_to_node.get(pos)
	if node != null:
		$Blocks.remove_child(node)
		node.queue_free()
		pos_to_node[pos] = null
	if type == BlockType.Empty:return null
	var block = _block(Vector3(pos.x,-0.5,pos.y),type)
	pos_to_node[pos] = block 
	return block
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_request_apply()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
