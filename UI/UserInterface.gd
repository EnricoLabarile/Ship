extends CanvasLayer

@onready var wheel = $Wheel
@onready var crank = $Crank
@onready var logbook = $LogBook
@onready var menu = $Menu
@onready var map = $Menu/Map


var hidden_by_pause = []

func _ready() -> void:
	logbook.pressed.connect(toggle_menu)
	connect_to_fog.call_deferred()

func connect_to_fog() -> void:
	var fog = get_tree().get_first_node_in_group("fog")

	


func toggle_menu() -> void:
	menu.visible = not menu.visible
	get_tree().paused = menu.visible
	if get_tree().paused:
		hide_what_cannot_run()
		Sfx.ui_logbook(false)
	else:
		show_hidden_again()
		Sfx.ui_logbook(true)
	var fog = get_tree().get_first_node_in_group("fog")
	map.material.set_shader_parameter("charted_mask", fog.texture)
	
	Haptics.buzz()


func rudder() -> float:
	return wheel.rudder()
	
func throttle() -> float:
	return crank.throttle()
	
func hide_what_cannot_run() -> void:
	for child in get_children():
		if child is CanvasItem and child.visible and not child.can_process():
			child.visible = false
			hidden_by_pause.append(child)

func show_hidden_again() -> void:
	for child in hidden_by_pause:
		child.visible = true
	hidden_by_pause.clear()

	
