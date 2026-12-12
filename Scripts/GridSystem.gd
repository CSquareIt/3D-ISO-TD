class_name GridSystem
extends Node3D

enum CellType {
	EMPTY, # Buildable ground
	PATH,  # Enemy lane
	CORE,  # Player base / lane destination
	TOWER, # Occupied by a tower
}

@export var tile_size: float = 2.0
@export var starter_half_extent: int = 4 # 4 -> 9x9 grid (-4..4)

# Maps Vector2i -> CellType (sparse dictionary scales cleanly as chunks reveal)
var cells: Dictionary = {}
# Each lane is an Array[Vector2i] ordered from Spawn -> Core
var lanes: Array[Array] = []

var _tiles_root: Node3D
var _materials: Dictionary = {}


func _ready() -> void:
	_init_debug_materials()
	_tiles_root = Node3D.new()
	_tiles_root.name = "TilesRoot"
	add_child(_tiles_root)

	generate_starter_square()


func generate_starter_square() -> void:
	cells.clear()
	lanes.clear()

	# 1. Populate initial square with buildable cells
	for x in range(-starter_half_extent, starter_half_extent + 1):
		for y in range(-starter_half_extent, starter_half_extent + 1):
			cells[Vector2i(x, y)] = CellType.EMPTY

	# 2. Define a fixed starter lane (Spawn at edge -> Core at center)
	var starter_lane: Array[Vector2i] = [
		Vector2i(-4, -2),
		Vector2i(-3, -2),
		Vector2i(-2, -2),
		Vector2i(-2, -1),
		Vector2i(-2, 0),
		Vector2i(-2, 1),
		Vector2i(-1, 1),
		Vector2i(0, 1),
		Vector2i(0, 0),
	]

	for coord in starter_lane:
		cells[coord] = CellType.PATH

	cells[Vector2i(0, 0)] = CellType.CORE
	lanes.append(starter_lane)

	rebuild_visuals()


func grid_to_world(grid_pos: Vector2i) -> Vector3:
	return Vector3(grid_pos.x * tile_size, 0.0, grid_pos.y * tile_size)


func world_to_grid(world_pos: Vector3) -> Vector2i:
	return Vector2i(
		roundi(world_pos.x / tile_size),
		roundi(world_pos.z / tile_size)
	)


func is_revealed(grid_pos: Vector2i) -> bool:
	return cells.has(grid_pos)


func can_build(grid_pos: Vector2i) -> bool:
	return cells.get(grid_pos, null) == CellType.EMPTY


func get_lane_world_points(lane_index: int = 0) -> PackedVector3Array:
	var points := PackedVector3Array()
	if lane_index < 0 or lane_index >= lanes.size():
		return points
	for coord: Vector2i in lanes[lane_index]:
		points.append(grid_to_world(coord))
	return points


func rebuild_visuals() -> void:
	for child in _tiles_root.get_children():
		child.queue_free()

	var box := BoxMesh.new()
	box.size = Vector3(tile_size * 0.95, 0.2, tile_size * 0.95)

	for coord: Vector2i in cells.keys():
		var cell_type: CellType = cells[coord]
		var tile := MeshInstance3D.new()
		tile.mesh = box
		tile.material_override = _materials[cell_type]
		tile.position = grid_to_world(coord) + Vector3(0.0, -0.1, 0.0)
		_tiles_root.add_child(tile)


func _init_debug_materials() -> void:
	_materials[CellType.EMPTY] = _make_mat(Color(0.24, 0.34, 0.26))
	_materials[CellType.PATH] = _make_mat(Color(0.45, 0.39, 0.31))
	_materials[CellType.CORE] = _make_mat(Color(0.20, 0.55, 0.85))
	_materials[CellType.TOWER] = _make_mat(Color(0.30, 0.30, 0.35))


func _make_mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat
