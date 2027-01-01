extends Node3D

@export var radius = 50.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reveal_map.call_deferred()
	$Label3D.visible = false
	$Sprite3D.visible = false
func reveal_map() -> void:
	var fog = get_tree().get_first_node_in_group("fog")
	fog.reveal(global_position, radius, true)
	
