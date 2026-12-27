class_name Chartable
extends Node3D

@export_multiline var clue : Array[String] = []
@export var reward := 50

enum State {NOT_STARTED, ACTIVE, CHARTED, DONE}
var state := State.ACTIVE

func is_charted () -> bool:
	var fog = get_tree().get_first_node_in_group("fog")
	
	return fog.is_charted(global_position)

func on_map_changed () -> void:
	
	if state != State.ACTIVE:
		return
		
	if not is_charted():
		return
		
	state = State.CHARTED
	$AudioStreamPlayer3D.play()
	
func listen_to_fog() -> void:
	
	var fog = get_tree().get_first_node_in_group("fog")
	fog.map_changed.connect(on_map_changed)

func _ready() -> void:
	listen_to_fog.call_deferred()
	
	
