class_name IsometricCameraRig
extends Node3D

@export var pan_speed: float = 18.0
@export var zoom_step: float = 2.0
@export var min_zoom: float = 8.0
@export var max_zoom: float = 34.0
@export var rotate_duration: float = 0.18

@onready var _camera: Camera3D = $CameraTilt/Camera3D

var _target_yaw_deg: float = 45.0
var _ground_plane := Plane(Vector3.UP, 0.0)


func _ready() -> void:
	rotation_degrees.y = _target_yaw_deg


func _process(delta: float) -> void:
	var move_input := Input.get_vector(
		"cam_pan_left",
		"cam_pan_right",
		"cam_pan_up",
		"cam_pan_down"
	)
	if move_input != Vector2.ZERO:
		var forward := -global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()

		var right := global_transform.basis.x
		right.y = 0.0
		right = right.normalized()

		var world_dir := (right * move_input.x + forward * -move_input.y).normalized()
		global_position += world_dir * pan_speed * delta


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cam_zoom_in"):
		_camera.size = clampf(_camera.size - zoom_step, min_zoom, max_zoom)
	elif event.is_action_pressed("cam_zoom_out"):
		_camera.size = clampf(_camera.size + zoom_step, min_zoom, max_zoom)
	elif event.is_action_pressed("cam_rotate_left"):
		_snap_rotate(-90.0)
	elif event.is_action_pressed("cam_rotate_right"):
		_snap_rotate(90.0)


func screen_to_ground(screen_pos: Vector2) -> Variant:
	var ray_origin := _camera.project_ray_origin(screen_pos)
	var ray_dir := _camera.project_ray_normal(screen_pos)
	return _ground_plane.intersects_ray(ray_origin, ray_dir)


func _snap_rotate(angle_deg: float) -> void:
	_target_yaw_deg += angle_deg
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation_degrees:y", _target_yaw_deg, rotate_duration)
