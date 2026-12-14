extends Node

@export var flow_direction_length := 10.0
@export var blend_time := 3.0

var direction := Vector3.FORWARD	

var from_angle := 0.0
var to_angle := 0.0
var blend := 1.0
var wait := 0.0

func pick_new_direction() -> void:
	from_angle = to_angle
	to_angle = randf_range(0.0, TAU)
	blend = 0.0
	
func _physics_process(delta: float) -> void:
	wait += delta
	if wait >= flow_direction_length:
		wait = 0.0
		pick_new_direction()
	if blend < 1.0:
		blend = minf(1.0, blend + delta / blend_time)
		var angle := lerp_angle(from_angle, to_angle, smoothstep(0.0,1.0, blend))
		direction = Vector3(sin(angle),0.0, -cos(angle))
