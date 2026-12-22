class_name HookTool
extends ItemTool

var hooked: Towable


func find_towable_in_reach() -> Towable:
	for towable in get_tree().get_nodes_in_group("towable"):
		if towable.boat_in_reach:
			return towable
			get_parent().icon_tool_pulse(true)
	return null


func use() -> bool:
	if hooked != null:
		hooked.stop_tow()
		get_parent().icon_tool_busy(false) #turn icon back to white, hook no longer busy
		
		hooked = null
		return true
		
	var towable := find_towable_in_reach()
	
	if towable == null:
		return false
	towable.start_tow()
	get_parent().icon_tool_busy(true) #turn icon black, to signal hook is currently busy
	
	hooked = towable
	return true
