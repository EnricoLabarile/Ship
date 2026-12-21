class_name HookTool
extends ItemTool

var hooked: Towable


func find_towable_in_reach() -> Towable:
	for towable in get_tree().get_nodes_in_group("towable"):
		if towable.boat_in_reach:
			return towable
	return null


func use() -> bool:
	if hooked != null:
		hooked.stop_tow()
		hooked = null
		return true
	var towable := find_towable_in_reach()
	if towable == null:
		return false
	towable.start_tow()
	hooked = towable
	return true
