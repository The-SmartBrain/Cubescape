class_name BlockGrid
const BlockType = Block.BlockType

class BlockEntry:
	var type: BlockType
	var id: int # -1 no extra data
	func _init(t:BlockType,id: int = -1) -> void:
		self.id = id 
		self.type = t

var width : int = 10
var length : int = 10

var _array : Array[BlockEntry]
func coord2idx(x:int,y:int) -> int:
	return y*width+x

func type_at(x:int,y:int) -> BlockType:
	var entry :=   at(x,y)
	assert(entry != null, "Tried to access out of bounds in ")
	return entry.type

func at(x:int,y:int) -> BlockEntry:
	if !_check_coords(x,y): return null
	return _array[coord2idx(x,y)]

# errors on overrie
func put_check(bt: BlockEntry,x:int,y:int) -> void:
	assert(_check_coords(x,y),"Out Of Bounds Coords in Put function") 
	var got:BlockEntry = _array[coord2idx(x,y)]
	assert(got == null or got.type == BlockType.Empty,"Trying to put in an non empty block")
	put(bt,x,y)	
		
# overrides blocks 
func put(bt:BlockEntry, x:int,y:int) -> void:
	assert(_check_coords(x,y),"Out Of Bounds Coords in Put function") 
	_array[coord2idx(x,y)] = bt

func upscale(new_w:int,new_l: int)  -> void:
	assert(new_w >= width and new_l >= length, "Trying to upscale grid to a smaller size than current")
	var new_grid = BlockGrid.new(new_w,new_l)
	for y in range (length): 
		for x in range (width): 
			new_grid.put(self.at(x,y),x,y)
	width = new_w
	length = new_l
	_array = new_grid._array

func downscale(new_w:int,new_l:int)-> void:
	assert(new_w <= width and new_l <= length, "Trying to downscale grid to a bigger size than current")
	assert(new_w > 0 and new_l > 0, "Trying to downscale grid to a zero or smaller size ")
	var new_grid = BlockGrid.new(new_w,new_l)
	for y in range (new_l): 
		for x in range (new_w): 
			new_grid.put(self.at(x,y),x,y)
	width = new_w
	length = new_l
	_array = new_grid._array

func rescale(new_w:int, new_l:int) ->void:
	assert(new_w > 0 and new_l > 0, "Trying to rescale grid to a zero or smaller size ")
	var new_grid = BlockGrid.new(new_w,new_l)
	var	smallest_w: int = mini(width,new_w) 
	var	smallest_l: int = mini(length,new_l)
	for y in range (smallest_l): 
		for x in range (smallest_w): 
			new_grid.put(self.at(x,y),x,y)
	width = new_w
	length = new_l
	_array = new_grid._array
	
func _check_coords(x:int,y:int) -> bool:
	if (x < 0 or y< 0) : return false
	if (x >= width): return false 
	if (y >= length): return false 
	return true
func _init(w:int,l:int) -> void:
	self.width = w
	self.length = l
	self._array = []
	var no_nodes : int = w*l
	for i in range(no_nodes):
		self._array.append(BlockEntry.new(BlockType.Empty))
