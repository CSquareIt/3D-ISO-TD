class_name BountyComponent
extends Node

signal awarded(amount: int, world_pos: Vector3)

@export var health: HealthComponent
@export var owner_body: Node3D
@export var gold_reward: int = 10


func _ready() -> void:
	if health != null:
		health.died.connect(_on_died)


func _on_died() -> void:
	var pos := owner_body.global_position if owner_body != null else Vector3.ZERO
	awarded.emit(gold_reward, pos)
