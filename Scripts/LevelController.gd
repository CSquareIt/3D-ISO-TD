class_name LevelController
extends Node3D

@export var grid_system: GridSystem
@export var camera_rig: IsometricCameraRig
@export var cursor_mesh: MeshInstance3D
@export var test_enemy_scene: PackedScene

var hovered_cell: Vector2i = Vector2i.ZERO
var _cursor_mat: StandardMaterial3D


func _ready() -> void:
	_cursor_mat = StandardMaterial3D.new()
	_cursor_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cursor_mesh.material_override = _cursor_mat


func _process(_delta: float) -> void:
	var mouse_pos := get_viewport().get_mouse_position()
	var hit: Variant = camera_rig.screen_to_ground(mouse_pos)

	if hit == null:
		cursor_mesh.visible = false
		return

	var cell := grid_system.world_to_grid(hit as Vector3)
	if not grid_system.is_revealed(cell):
		cursor_mesh.visible = false
		return

	hovered_cell = cell
	cursor_mesh.visible = true
	cursor_mesh.global_position = grid_system.grid_to_world(cell) + Vector3(0.0, 0.05, 0.0)

	if grid_system.can_build(cell):
		_cursor_mat.albedo_color = Color(0.2, 0.9, 0.3, 0.45)
	else:
		_cursor_mat.albedo_color = Color(0.95, 0.2, 0.2, 0.45)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_spawn") and test_enemy_scene != null:
		var enemy := test_enemy_scene.instantiate() as Enemy
		add_child(enemy)
		enemy.initialize(grid_system.get_lane_world_points(0))
