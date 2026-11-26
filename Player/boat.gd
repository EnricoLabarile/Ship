extends CharacterBody3D

@export var turn_rate := 1.5
@export var top_speed := 7.0
@export var acceleration := 2.0

@export var roll_degrees := 3.0
@export var pitch_degrees := 2.0
@export var bob_height := 0.05
@export var wave_period := 3.0

@export var turn_tilt_degrees := 15.0
@export var tilt_speed := 3.0


var ui
var speed := 0.0
var height := 0.0

@onready var model: Node3D = $model
@onready var wake: CPUParticles3D = $Wake

var model_height := 0.0

var rudder_now := 0.0
var tilt := 0.0

func _ready() -> void:
	
	ui = get_tree().get_first_node_in_group("ui")
	height = position.y
	model_height = model.position.y

func _physics_process(delta: float) -> void:
	
	steer(delta)
	move(delta)


func steer(delta: float) -> void:
	if ui == null:
		return
	var rudder: float = ui.rudder()
	rudder_now = rudder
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

func _process(delta: float) -> void:
	
	var seconds := Time.get_ticks_msec() / 1000.0
	var target_tilt := rudder_now * (speed / top_speed) * deg_to_rad(turn_tilt_degrees)
	tilt = lerpf(tilt, target_tilt, minf(1.0, tilt_speed * delta))
	model.rotation.z = sin(seconds * TAU / wave_period) * deg_to_rad(roll_degrees) + tilt
	model.rotation.x = sin(seconds * TAU / (wave_period * 1.2)) * deg_to_rad(pitch_degrees)
	model.position.y = model_height + sin(seconds * TAU / wave_period * 3) * bob_height
	
	wake.emitting = speed > top_speed * 0.06
