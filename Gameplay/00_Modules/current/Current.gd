class_name WaterCurrent
extends Node

@export var strength := 0.5

@export var active := true
@export var ease_speed := 2.0

var push := Vector3.ZERO


func flow() -> Vector3:
	if not active:
		return Vector3.ZERO
		
	return CurrentManager.direction * strength


func _physics_process(delta: float) -> void:
	push = push.lerp(flow(), minf(1.0, ease_speed * delta))
	var parent := get_parent()
	if parent is CharacterBody3D:
		return
	parent.global_position += push * delta
