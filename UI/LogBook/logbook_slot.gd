extends TextureButton

@export var item: ItemData
@export var locked_darkness := 0.3

func refresh() -> void:
	if item == null:
		texture_normal = null
		return
	if Inventory.is_found(item.id):
		texture_normal = item.icon
		self_modulate = Color.WHITE
	elif item.icon_locked != null:
		texture_normal = item.icon_locked
		self_modulate = Color.WHITE
	else:
		texture_normal = item.icon
		self_modulate = Color(locked_darkness, locked_darkness, locked_darkness)
	queue_redraw()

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
