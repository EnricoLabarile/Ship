extends Node3D

@export var degrees_per_second := 180.0

var angle := 0.0 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	angle += deg_to_rad(degrees_per_second) * delta
	global_rotation.y = angle
