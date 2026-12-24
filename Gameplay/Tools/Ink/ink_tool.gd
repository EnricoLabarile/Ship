class_name InkTool
extends ItemTool

@onready var fog = get_tree().get_first_node_in_group("fog")


func use() -> bool:

	

	if fog.ink_tool_active != true:
		fog.ink_tool_active = true
		fog.sight = 25.0

	else:
			
		fog.ink_tool_active = false
		fog.sight = 15.0
	
	
	
	return true
