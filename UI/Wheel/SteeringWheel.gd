extends Control
class_name SteeringWheel

@export var max_angle := PI
@export var return_speed := 6.0
@onready var picture: TextureRect = $Picture

var wheel_angle := 0.0
var dragging := false
var last_finger_angle := 0.0

func _process(delta: float) -> void:
	if not dragging:
		wheel_angle = move_toward(wheel_angle, 0.0, return_speed * delta)
	picture.rotation = wheel_angle


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		dragging = event.pressed
		last_finger_angle = finger_angle(event.position)
	elif event is InputEventScreenDrag and dragging:
		var angle_now := finger_angle(event.position)
		wheel_angle += wrapf(angle_now - last_finger_angle, -PI, PI)
		wheel_angle = clampf(wheel_angle, -max_angle, max_angle)
		last_finger_angle = angle_now

func finger_angle(point: Vector2) -> float:
	return (point - size / 2.0).angle()
	
func rudder() -> float:
	return wheel_angle / max_angle
