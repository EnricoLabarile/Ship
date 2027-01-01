extends TextureButton

@export var item: ItemData
@export var locked_darkness := 0.3
@onready var icon: TextureRect = $icon
@onready var label_counter: Label = $label_counter

func refresh() -> void:
	if item == null:
		icon.texture = null
		return
	if Inventory.is_found(item.id):
		icon.texture = item.icon
		icon.modulate = Color.WHITE

	elif item.icon_locked != null:
		icon.texture = item.icon_locked
		icon.modulate = Color.WHITE
	else:
		icon.texture = item.icon
		icon.modulate = Color(locked_darkness, locked_darkness, locked_darkness)
	queue_redraw()
	
	label_counter.text = str(Inventory.count(item.id))

func on_pressed() -> void:
	if item == null:
		return
	Inventory.equip(item.id)
	Sfx.ui_click()
	Haptics.snap()

func _draw() -> void:
	if item != null and Inventory.equipped == item.id:
		draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK, false, 3.0)

func _ready() -> void:
	Inventory.changed.connect(refresh)
	Inventory.equipped_changed.connect(refresh)
	pressed.connect(on_pressed)
	refresh()
