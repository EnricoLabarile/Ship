class_name InkTool
extends ItemTool

@export var ink_material : ShaderMaterial

@onready var fog = get_tree().get_first_node_in_group("fog")
@onready var boat = get_tree().get_first_node_in_group("player")


# One click writes the map once, around the boat. Sailing on writes nothing more until the next click.
func use() -> bool:
	var ink_before := Inventory.count(item.id)
	fog.reveal(boat.global_position)
	# no ink spent = nothing was written (no ink left, or this water is already on the map)
	return Inventory.count(item.id) > ink_before

func update_ink_tank() -> void:
	ink_material.set_shader_parameter("Fill_Amount", Inventory.count(item.id)/fog.max_ink)
		
func _ready() -> void:
	Inventory.changed.connect(update_ink_tank)
	update_ink_tank()
