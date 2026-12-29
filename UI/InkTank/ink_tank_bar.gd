extends Control

# Shows how full the ink tank is, under the hearts.

@onready var bar: ProgressBar = $Bar
@onready var label: Label = $Bar/Label
@onready var tank: InkTank = get_tree().get_first_node_in_group("ink_tank")


func update_bar() -> void:
	bar.max_value = tank.capacity
	bar.value = tank.ink()
	if tank.room_left() == 0:
		label.text = "FULL"
	else:
		label.text = str(tank.ink()) + " / " + str(tank.capacity)


# The player tried to use a full tank: the bar blinks and the phone buzzes.
func on_refused() -> void:
	Haptics.buzz()
	var tween := create_tween().set_loops(2)
	tween.tween_property(self, "modulate:a", 0.2, 0.08)
	tween.tween_property(self, "modulate:a", 1.0, 0.08)


func _ready() -> void:
	Inventory.changed.connect(update_bar)
	tank.refused.connect(on_refused)
	update_bar()
