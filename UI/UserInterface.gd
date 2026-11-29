extends CanvasLayer

@onready var wheel = $Wheel
@onready var crank = $Crank
@onready var logbook = $LogBook
@onready var menu = $Menu
@onready var map = $Menu/Map

func _ready() -> void:
	logbook.pressed.connect(toggle_menu)


func toggle_menu() -> void:
	menu.visible = not menu.visible
	var fog = get_tree().get_first_node_in_group("fog")
	map.material.set_shader_parameter("fog_tex", fog.texture)

func rudder() -> float:
	return wheel.rudder()
	
func throttle() -> float:
	return crank.throttle()
	

	
