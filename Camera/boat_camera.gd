extends Camera3D

var boat: Node3D
var offset: Vector3

func _ready() -> void:
	boat = get_parent()
	offset = position
	$Fog.visible = true

func _physics_process(_delta: float) -> void:
	global_position = boat.global_position + offset
