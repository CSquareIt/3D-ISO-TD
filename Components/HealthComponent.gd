class_name HealthComponent
extends Node

signal health_changed(current_hp: float, max_hp: float)
signal damaged(final_damage: float, info: DamageInfo)
signal died

@export var max_hp: float = 100.0
@export var armor: float = 0.0

var current_hp: float
var is_dead: bool = false


func _ready() -> void:
	current_hp = max_hp


func take_damage(info: DamageInfo) -> void:
	if is_dead or info == null:
		return

	var effective_armor := maxf(0.0, armor - info.armor_pierce)
	var final_damage := maxf(1.0, info.amount - effective_armor)

	current_hp = maxf(0.0, current_hp - final_damage)
	health_changed.emit(current_hp, max_hp)
	damaged.emit(final_damage, info)

	if current_hp <= 0.0:
		is_dead = true
		died.emit()
