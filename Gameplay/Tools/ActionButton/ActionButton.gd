extends Control

# The tool's icon, drawn on top of the button's own picture (the gear stays).
@onready var icon: TextureRect = $Picture/Icon

var pulse_tween = create_tween()

var held_tool: ItemTool # the tool in use while the finger stays on the button


# Looks through the children for the tool whose item is the one in hand.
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


# Puts the icon of the tool in hand on top of the button (empty = nothing in hand).
func refresh_icon() -> void:
	var equipped_tool := find_equipped_tool()
	if equipped_tool == null:
		icon.texture = null
		return
	icon.texture = equipped_tool.item.icon

#---------------------------------------------
func blink_animation() -> void: # button animation, blink black (always)
	var tween = create_tween()
	tween.tween_property($Picture, "modulate", Color.BLACK, 0.05)
	tween.tween_property($Picture, "modulate", Color.WHITE, 0.1)
#---------------------------------------------
func press_animation() -> void: # button animation, squash (only when the tool did something)
	var tween = create_tween()
	tween.tween_property($Picture, "scale", Vector2(1.0, 0.8), 0.05)
	tween.parallel().tween_property($Picture, "position", Vector2(0.0, 7.0), 0.05)
	tween.tween_property($Picture, "scale", Vector2.ONE, 0.1)
	tween.parallel().tween_property($Picture, "position", Vector2(0.0, 0.0), 0.05)
#---------------------------------------------

# The finger left the button (or the button got hidden, e.g. the logbook opened): tell the tool.
func release_tool() -> void:
	if held_tool == null:
		return
	held_tool.stop_use()
	held_tool = null


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and not event.pressed:
		release_tool()
	if event is InputEventScreenTouch and event.pressed:
		blink_animation()
		var equipped_tool := find_equipped_tool()
		if equipped_tool == null:
			return
		if not equipped_tool.try_use():
			return
		held_tool = equipped_tool
		Sfx.ui_click()
		press_animation()
		Haptics.snap()


func _ready() -> void:
	Inventory.equipped_changed.connect(refresh_icon)
	hidden.connect(release_tool)
	refresh_icon()

func icon_tool_busy(on:bool) -> void:
	
	if on:
		get_child(0).self_modulate = Color(0.0,0.0,0.0,1)
	else:
		get_child(0).self_modulate = Color(1.0,1.0,1.0,1)


 #needs more work
func icon_tool_pulse(on:bool) -> void:
	
	pulse_tween.set_loops()
	
	if on:
		if pulse_tween == null:
			
			pulse_tween.tween_property(get_child(0), "self_modulate", Color.BLACK, 0.1)
			pulse_tween.tween_property(get_child(0), "self_modulate", Color.WHITE, 0.1)
		
		
	else:
		
		pulse_tween.kill()
		get_child(0).self_modulate = Color(0.0,0.0,0.0,1)
		
		
		
