class_name Health
extends Node

signal damaged(amount)
signal died

@export var max_health := 3
@export var free_parent := true

var health := 0

func take_damage(amount:int) -> void:
	if health <= 0:
		return
	health -= amount
	damaged.emit(amount)
	if health <= 0:
		died.emit()
		if free_parent:
			get_parent().queue_free()
		

func _ready() -> void:
	health = max_health
	
