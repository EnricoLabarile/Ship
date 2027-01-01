extends Control

@export var max_angle := 0.8
@export var sensitivity := 0.05

@export var snap_zone := 0.05	

@export var spring_stiffness = 160.0
@export var spring_damping = 9.0
@export var lever_speed = 0.0


@onready var lever: TextureRect = $Lever

var lever_angle := 0.0
var dragging := false
var was_snapped := true

func _ready() -> void:
	lever_angle = -max_angle
	lever.rotation = lever_angle
	
		
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		dragging = event.pressed
		lever_speed = 0.0
		if not event.pressed:
			lever_angle = snapped_angle()
			was_snapped = true
	elif event is InputEventScreenDrag and dragging:
		lever_angle += event.relative.x * sensitivity
		lever_angle = clampf(lever_angle, -max_angle, max_angle)
		lever.rotation = snapped_angle()
		
		#haptics
		var snapped_now := absf(snapped_angle()) >= max_angle
		if snapped_now and not was_snapped:
			Haptics.snap()
			Sfx.ui_crank()
			
		elif not snapped_now:
			Haptics.buzz()
			
		was_snapped = snapped_now
		
func throttle() -> float:
	return (snapped_angle() + max_angle) / (2.0 * max_angle)

func snapped_angle() -> float:
	var zone := max_angle * 2.0 * snap_zone
	if lever_angle > max_angle - zone:
		return max_angle
	if lever_angle < -max_angle + zone:
		return -max_angle
	return lever_angle
	
func _physics_process(delta: float) -> void:
	
	if dragging or snapped_angle() == max_angle:
		return
		
	var distance = lever_angle + max_angle
	var pull = -spring_stiffness * distance - spring_damping * lever_speed
	
	lever_speed += pull * delta
	lever_angle += lever_speed * delta
	lever.rotation = lever_angle
	
