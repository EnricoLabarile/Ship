class_name Chartable
extends Node3D

@export_multiline var clue : Array[String] = []
@export var reward := 50

enum State {NOT_STARTED, ACTIVE, CHARTED, DONE}
var state := State.NOT_STARTED

func is_charted () -> bool:
	var fog = get_tree().get_first_node_in_group("fog")
	
	return fog.is_charted(global_position)

#func on_map_changed () -> void:
#	if state != state.ACTIVE:
#		return
