class_name InkTool
extends ItemTool

@onready var fog = get_tree().get_first_node_in_group("fog")


func use() -> bool:

	if fog.ink_tool_active != true:
		fog.ink_tool_active = true
	else:
		fog.ink_tool_active = false

	return true
