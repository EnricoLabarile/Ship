class_name BombTool
extends ItemTool

const BOMB_SCENE = preload("res://Gameplay/Tools/Bomb/Bomb.tscn")


func use() -> bool:
	var boat = get_tree().get_first_node_in_group("player")
	if boat == null:
		push_error("BombTool: no node in the group player")
		return false
	if not Inventory.use_one(item.id):
		return false
	var bomb = BOMB_SCENE.instantiate()
	get_tree().current_scene.add_child(bomb)
	bomb.global_position = boat.global_position
	return true
