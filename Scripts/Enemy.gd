class_name Enemy
extends Node3D

signal leaked(enemy: Enemy)

@export var health: HealthComponent
@export var hurtbox: HurtboxComponent
@export var mover: PathMoverComponent
@export var bounty: BountyComponent


func _ready() -> void:
	if health != null:
		health.died.connect(_on_died)
	if mover != null:
		mover.destination_reached.connect(_on_destination_reached)


func initialize(lane_points: PackedVector3Array) -> void:
	if mover != null:
		mover.set_path(lane_points)


func get_progress() -> float:
	return mover.progress_distance if mover != null else 0.0


func _on_died() -> void:
	queue_free()


func _on_destination_reached() -> void:
	leaked.emit(self)
	queue_free()
