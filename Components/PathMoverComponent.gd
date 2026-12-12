class_name PathMoverComponent
extends Node

signal waypoint_reached(index: int)
signal destination_reached

@export var body: Node3D
@export var move_speed: float = 3.0
@export var turn_speed: float = 14.0
@export var height_offset: float = 0.45
@export var arrival_threshold: float = 0.05

var progress_distance: float = 0.0

var _waypoints: PackedVector3Array = PackedVector3Array()
var _current_index: int = 0
var _active: bool = false


func set_path(points: PackedVector3Array) -> void:
	_waypoints = points
	_current_index = 0
	progress_distance = 0.0

	if _waypoints.is_empty() or body == null:
		_active = false
		return

	body.global_position = _waypoints[0] + Vector3(0.0, height_offset, 0.0)
	if _waypoints.size() > 1:
		var initial_dir := (_waypoints[1] - _waypoints[0]).normalized()
		if initial_dir.length_squared() > 0.001:
			body.look_at(body.global_position + initial_dir, Vector3.UP)
		_current_index = 1
		_active = true
	else:
		_active = false
		destination_reached.emit()


func _physics_process(delta: float) -> void:
	if not _active or body == null or _current_index >= _waypoints.size():
		return

	var target_pos := _waypoints[_current_index] + Vector3(0.0, height_offset, 0.0)
	var to_target := target_pos - body.global_position
	var dist := to_target.length()
	var step := move_speed * delta

	if dist <= maxf(step, arrival_threshold):
		body.global_position = target_pos
		progress_distance += dist
		waypoint_reached.emit(_current_index)
		_current_index += 1

		if _current_index >= _waypoints.size():
			_active = false
			destination_reached.emit()
		return

	var dir := to_target / dist
	body.global_position += dir * step
	progress_distance += step

	var target_yaw := atan2(-dir.x, -dir.z)
	body.rotation.y = lerp_angle(body.rotation.y, target_yaw, turn_speed * delta)
