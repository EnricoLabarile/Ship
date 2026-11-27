extends Camera3D


@export var vibration_strength := 2.0

var boat: Node3D
var offset: Vector3
var shake_strength := 0.0
var shake_duration := 0.0
var shake_time_left := 0.0


func _ready() -> void:
	boat = get_parent()
	offset = position
	$Fog.visible = true

func _physics_process(_delta: float) -> void:
	global_position = boat.global_position + offset
	
func shake(strength: float, duration: float) -> void:
	var current := 0.0
	if shake_time_left > 0.0:
		current = shake_strength * shake_time_left / shake_duration
	if strength < current:
		return
		
	shake_strength = strength
	shake_duration = duration
	shake_time_left = duration
	
	Input.vibrate_handheld(int(duration * 1000.0), clampf(strength * vibration_strength, 0.0, 1.0))
	
func _process(delta: float) -> void:
	if shake_time_left <= 0.0:
		h_offset = 0.0
		v_offset = 0.0
		return
		
	shake_time_left = maxf(0.0, shake_time_left - delta)
	var amount := shake_strength * shake_time_left / shake_duration
	h_offset = randf_range(-amount, amount)
	v_offset = randf_range(-amount, amount)
