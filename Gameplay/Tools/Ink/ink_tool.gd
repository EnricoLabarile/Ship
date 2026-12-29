class_name InkTool
extends ItemTool

@onready var tank: InkTank = get_tree().get_first_node_in_group("ink_tank")


# One click sucks in the fog around the boat, and the tank fills up.
func use() -> bool:
	return tank.suck()
