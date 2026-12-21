class_name ItemTool
extends Node

@export var item: ItemData
@export var cooldown_time := 1.0

var cooldown_left := 0.0


func is_ready() -> bool:
	return cooldown_left <= 0.0


func use() -> bool:
	push_warning("ItemTool: use() was not rewritten in " + name)
	return false


func try_use() -> bool:
	if not is_ready():
		return false
	if not use():
		return false
	cooldown_left = cooldown_time
	return true


func _process(delta: float) -> void:
	if cooldown_left > 0.0:
		cooldown_left -= delta
