extends CharacterBody3D

@export var turn_rate := 1.5
@export var top_speed := 7.0
@export var acceleration := 2.0

var ui
var speed := 0.0
var height := 0.0


func _ready() -> void:
	ui = get_tree().get_first_node_in_group("ui")
	height = position.y

func _physics_process(delta: float) -> void:
	
	steer(delta)
	move(delta)


func steer(delta: float) -> void:
	if ui == null:
		return
	var rudder: float = ui.rudder()
	rotate_y(-rudder * turn_rate * delta)

func move(delta: float) -> void:
	var throttle := 0.0
	if ui != null:
		throttle = ui.throttle()
	speed = move_toward(speed, top_speed * throttle, acceleration * delta)
	velocity = -transform.basis.z * speed
	move_and_slide()
	
	position.y = height
	
	RenderingServer.global_shader_parameter_set("boat_position", global_position)
