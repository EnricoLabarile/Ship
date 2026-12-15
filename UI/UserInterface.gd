extends CanvasLayer

@onready var wheel = $Wheel
@onready var crank = $Crank
@onready var logbook = $LogBook
@onready var menu = $Menu
@onready var map = $Menu/Map
@onready var ink_bar = $InkBar

func _ready() -> void:
	logbook.pressed.connect(toggle_menu)
	connect_to_fog.call_deferred()

func connect_to_fog() -> void:
	var fog = get_tree().get_first_node_in_group("fog")
	fog.ink_changed.connect(show_ink)
	show_ink(fog.ink, fog.max_ink)
	
func show_ink(ink: float, max_ink: float) -> void:
	ink_bar.max_value = max_ink
	ink_bar.value = ink

func toggle_menu() -> void:
	menu.visible = not menu.visible
	get_tree().paused = menu.visible
	var fog = get_tree().get_first_node_in_group("fog")
	map.material.set_shader_parameter("fog_tex", fog.texture)
	
	Haptics.buzz()
	Sfx.ui_logbook()

func rudder() -> float:
	return wheel.rudder()
	
func throttle() -> float:
	return crank.throttle()
	
	

	
