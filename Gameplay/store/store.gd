extends Area3D

@export var frozen_in_fog := false


func _ready() -> void:
	if frozen_in_fog:
		$MapReveal.free()
