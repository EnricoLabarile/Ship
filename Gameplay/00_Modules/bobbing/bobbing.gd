extends Node3D

@export var roll_degrees := 3.0
@export var pitch_degrees := 2.0
@export var bob_height := 0.05
@export var wave_period := 3.0

var model_height := 0.0
var time := 0.0

@onready var model = $model

func _ready() -> void:
	model_height = position.y

func _process(delta: float) -> void:
	time += delta
	rotation.z = sin(time * TAU / wave_period) * deg_to_rad(roll_degrees)
	rotation.x = sin(time * TAU / (wave_period * 1.2)) * deg_to_rad(pitch_degrees)
	position.y = model_height + sin(time * TAU / wave_period * 3) * bob_height
