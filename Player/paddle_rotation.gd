extends Node3D

var turn_rate = 12.0

@onready var boat : Node3D = get_tree().get_first_node_in_group("player")
@onready var ui = get_tree().get_first_node_in_group("ui")


func _process(delta: float) -> void:
	

	var crank_amount = ui.throttle()

	rotate_z(-crank_amount * turn_rate * delta)
