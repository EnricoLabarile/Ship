extends Camera3D

var boat: Node3D
var offset: Vector3
var shake_strength := 0.0
var shake_duration := 0.0
var shake_time_left := 0.0

@export var lag_speed = 1.0


func _ready() -> void:
	
	boat = get_parent()
	offset = position
	$Fog.visible = true
	
	global_position = boat.global_position + offset #avoid camera lag at the beginning of the game

func _physics_process(delta: float) -> void:
	
	
	
	global_position = global_position.lerp(boat.global_position + offset, lag_speed * delta) #set camera position, with lag
	
	
func shake(strength: float, duration: float) -> void:
	
	var current := 0.0
	if shake_time_left > 0.0:
		current = shake_strength * shake_time_left / shake_duration
	if strength < current:
		return
		
	shake_strength = strength
	shake_duration = duration
	shake_time_left = duration

	Haptics.shake(strength, duration)	
	
func _process(delta: float) -> void:
	
	if shake_time_left <= 0.0:
		h_offset = 0.0
		v_offset = 0.0
		return
		
	shake_time_left = maxf(0.0, shake_time_left - delta)
	var amount := shake_strength * shake_time_left / shake_duration
	h_offset = randf_range(-amount, amount)
	v_offset = randf_range(-amount, amount)
