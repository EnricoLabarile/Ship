extends Control

@export var max_angle := 0.8
@export var sensitivity := 0.05

@onready var lever: TextureRect = $Lever

var lever_angle := 0.0
var dragging := false

func _ready() -> void:
	lever_angle = -max_angle
	lever.rotation = lever_angle
	
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		dragging = event.pressed
	elif event is InputEventScreenDrag and dragging:
		lever_angle += event.relative.x * sensitivity
		lever_angle = clampf(lever_angle, -max_angle, max_angle)
		lever.rotation = lever_angle
		
func throttle() -> float:
	return (lever_angle + max_angle) / (2.0 * max_angle)
