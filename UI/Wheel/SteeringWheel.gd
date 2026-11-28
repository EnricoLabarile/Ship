extends Control
class_name SteeringWheel

@export var max_angle := PI
@export var return_speed := 6.0
@export var tick_degrees := 15.0

@onready var picture: TextureRect = $Picture

var wheel_angle := 0.0
var dragging := false
var last_finger_angle := 0.0
var last_tick := 0	

func _process(delta: float) -> void:
	if not dragging:
		wheel_angle = move_toward(wheel_angle, 0.0, return_speed * delta)
	picture.rotation = wheel_angle


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		dragging = event.pressed
		
		#haptics
		Haptics.tap()
		last_tick = roundi(wheel_angle / deg_to_rad(tick_degrees))
		
		#finger drag rotation logic
		last_finger_angle = finger_angle(event.position)
	elif event is InputEventScreenDrag and dragging:
		var angle_now := finger_angle(event.position)
		wheel_angle += wrapf(angle_now - last_finger_angle, -PI, PI)
		wheel_angle = clampf(wheel_angle, -max_angle, max_angle)
		last_finger_angle = angle_now
		
		#haptics
		var tick := roundi(wheel_angle / deg_to_rad(tick_degrees))
		
		if tick != last_tick:
			Haptics.tick()
			last_tick = tick

func finger_angle(point: Vector2) -> float:
	return (point - size / 2.0).angle()
	
func rudder() -> float:
	return wheel_angle / max_angle
