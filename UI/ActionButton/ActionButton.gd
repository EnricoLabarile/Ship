extends Control

const BOMB_SCENE =  preload("res://Gameplay/Bomb/Bomb.tscn")

@export var cooldown_time := 2.0
@export var bomb_item: ItemData

var cooldown_left := 0.0

func spawn_bomb() -> void: #add bomb as child to the overworld scene
	
	var boat = get_tree().get_first_node_in_group("player")
	if boat == null:
		return
	
	var bomb = BOMB_SCENE.instantiate()
	get_tree().current_scene.add_child(bomb)
	
	bomb.global_position = boat.global_position
	
func blink_animation () -> void: #button animation, blink black (always)
	
	var tween = create_tween()
	tween.tween_property($Picture, "modulate", Color.BLACK, 0.05)
	tween.tween_property($Picture, "modulate", Color.WHITE, 0.1)
	
func press_animation () -> void: #button animation, squash (only if not in cooldown)
 
	var tween = create_tween()
	tween.tween_property($Picture, "scale", Vector2(1.0,0.8),0.05)
	tween.parallel().tween_property($Picture, "position", Vector2(0.0, 7.0), 0.05)
	
	tween.tween_property($Picture, "scale", Vector2.ONE, 0.1)
	tween.parallel().tween_property($Picture, "position", Vector2(0.0, 0.0), 0.05)

	
func _gui_input(event: InputEvent) -> void:
	
	if event is InputEventScreenTouch and event.pressed:
		blink_animation()
		if cooldown_left > 0.0:
			if bomb_item == null:
				push_error("ActionButton: Bomb Item is empty in the Inspector")
				return
			if Inventory.equipped != bomb_item.id:
				return
			if not Inventory.use_one(bomb_item.id):
				return
			return
			spawn_bomb()
			Sfx.ui_click()
			press_animation()
			Haptics.snap()
			cooldown_left = cooldown_time
		
func _process(delta: float) -> void:
	if cooldown_left > 0.0:
		cooldown_left -= delta


	
