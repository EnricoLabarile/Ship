class_name Chartable
extends Node3D

@export_multiline var clue : Array[String] = []
@export var reward := 50

enum State {NOT_STARTED, ACTIVE, CHARTED, DONE}

var state := State.ACTIVE

 

@onready var text_1 : Label = $Node/Location_Name
@onready var text_2 : Label = $Node/Discovered_Text

@export var location_name : String = ""


func is_charted () -> bool:
	var fog = get_tree().get_first_node_in_group("fog")
	
	
	
	return fog.is_charted(global_position)

func on_map_changed () -> void:
	
	if state != State.ACTIVE:
		return
		
	if not is_charted():
		return
		
	state = State.CHARTED
	$AudioStreamPlayer3D.play()
	text_animation()
	spawn_reward()
	
	$sm_chartable_flag_01_a.visible = true
	
func listen_to_fog() -> void:
	
	var fog = get_tree().get_first_node_in_group("fog")
	fog.map_changed.connect(on_map_changed)
	
	
	
func _ready() -> void:
	listen_to_fog.call_deferred()
	
	$Sprite3D.visible = false
	text_1.modulate = Color(1.0,1.0,1.0,0)
	text_2.modulate = Color(1.0,1.0,1.0,0)
	text_1.text = location_name
	
func text_animation () ->void:

	var tween = create_tween()	
	
	tween.tween_property(text_1, "modulate", Color(1.0,1.0,1.0,1), 2)
	tween.parallel().tween_property(text_2, "modulate", Color(1.0,1.0,1.0,1), 2)
	
	tween.tween_property(text_1, "modulate", Color(1.0,1.0,1.0,0), 3)
	tween.parallel().tween_property(text_2, "modulate", Color(1.0,1.0,1.0,0), 3)

func spawn_reward() -> void:
	$collectible.visible = true
	$collectible.monitoring = true
