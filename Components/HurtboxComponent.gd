class_name HurtboxComponent
extends Area3D

@export var health: HealthComponent


func _ready() -> void:
	# Layer 2 is reserved for enemy hurtboxes; tower detectors/projectiles scan Layer 2
	collision_layer = 2
	collision_mask = 0
	monitoring = false
	monitorable = true


func receive_hit(info: DamageInfo) -> void:
	if health != null:
		health.take_damage(info)
