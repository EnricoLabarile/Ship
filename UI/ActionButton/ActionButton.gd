extends Control

@onready var picture: TextureRect = $Picture
var default_texture: Texture2D

@export var icon_scale := 0.7
var rest_scale := Vector2.ONE


func find_equipped_tool() -> ItemTool:
	for child in get_children():
		if not child is ItemTool:
			continue
		if child.item == null:
			push_error("ActionButton: " + child.name + " has no Item in the Inspector")
			continue
		if child.item.id == Inventory.equipped:
			return child
	return null


func refresh_icon() -> void:
	var equipped_tool := find_equipped_tool()
	if equipped_tool == null:
		picture.texture = default_texture
		rest_scale = Vector2.ONE
	else:
		picture.texture = equipped_tool.item.icon
		rest_scale = Vector2.ONE * icon_scale
	picture.scale = rest_scale


func blink_animation() -> void:
	var tween = create_tween()
	tween.tween_property($Picture, "modulate", Color.BLACK, 0.05)
	tween.tween_property($Picture, "modulate", Color.WHITE, 0.1)


func press_animation() -> void:
	var tween = create_tween()
	tween.tween_property($Picture, "scale", Vector2(rest_scale.x, rest_scale.y * 0.8), 0.05)
	tween.parallel().tween_property($Picture, "position", Vector2(0.0, 7.0), 0.05)
	tween.tween_property($Picture, "scale", rest_scale, 0.1)
	tween.parallel().tween_property($Picture, "position", Vector2(0.0, 0.0), 0.05)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		blink_animation()
		var equipped_tool := find_equipped_tool()
		if equipped_tool == null:
			return
		if not equipped_tool.try_use():
			return
		Sfx.ui_click()
		press_animation()
		Haptics.snap()


func _ready() -> void:
	default_texture = picture.texture
	Inventory.equipped_changed.connect(refresh_icon)
	refresh_icon()
