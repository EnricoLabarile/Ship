extends Area3D

@export var offset = 1024



func _ready() -> void:
	body_entered.connect(on_body_entered)

func on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	
	
	body.global_position.x = body.global_position.x + offset
	body.camera.global_position.x = body.camera.global_position.x + offset
