extends CanvasLayer

@onready var wheel = $Wheel
@onready var crank = $Crank
@onready var logbook = $LogBook
@onready var menu = $Menu

func _ready() -> void:
	logbook.pressed.connect(toggle_menu)


func toggle_menu() -> void:
	menu.visible = not menu.visible

func rudder() -> float:
	return wheel.rudder()
	
func throttle() -> float:
	return crank.throttle()
	

	
