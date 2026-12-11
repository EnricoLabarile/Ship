extends Control

const BOMB_SCENE =  preload("res://Gameplay/Bomb/Bomb.tscn")

func spawn_bomb() -> void:
	
	var boat = get_tree().get_first_node_in_group("player")
	if boat == null:
		return
	
	var bomb = BOMB_SCENE.instantiate()
	get_tree().current_scene.add_child(bomb)
	
	bomb.global_position = boat.global_position
	
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		spawn_bomb()
