extends Node
class_name boat_sfx

@onready var bump_player : AudioStreamPlayer = $Boat_Bump

func bump () -> void:
	bump_player.play()
