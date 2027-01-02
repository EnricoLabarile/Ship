class_name FogSensor
extends Node3D

signal fog_entered
signal fog_exited

var fog
var was_in_fog := true


func is_in_fog() -> bool:
	return not fog.is_charted(global_position)


func set_active(active: bool) -> void:
	visible = active
	

	if active:
		process_mode = Node.PROCESS_MODE_INHERIT
		
	else:
		process_mode = Node.PROCESS_MODE_DISABLED


func check_fog() -> void:
	var in_fog := is_in_fog()

	if in_fog == was_in_fog:
		return
	was_in_fog = in_fog

	if in_fog:
		set_active(false)
		fog_entered.emit()
	else:
		set_active(true)
		fog_exited.emit()


func _ready() -> void:
	fog = get_tree().get_first_node_in_group("fog")
	fog.map_changed.connect(check_fog)
	set_active(false)
	check_fog.call_deferred()
