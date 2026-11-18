extends CharacterBody3D

@export var turn_rate := 1.5

var ui

func _ready() -> void:
	ui = get_tree().get_first_node_in_group("ui")

func _physics_process(delta: float) -> void:
	if ui == null:
		return
	rotate_y(-ui.rudder * turn_rate * delta)
