extends PanelContainer

signal finished

@export var letters_per_second := 30.0
@export var screen_margin := 8.0
@export var letters_per_blip := 2 # a dialogue sound every this many letters

var lines: Array[String] = []
var line_index := 0
var letters_shown := 0.0
var speaker: Node3D
var head_height := 3.0

@onready var name_label: Label = $VBoxContainer/Name
@onready var text_label: Label = $VBoxContainer/Text


func show_line() -> void:
	text_label.text = lines[line_index]
	letters_shown = 0.0
	text_label.visible_characters = 0
	reset_size()
	
	
func open(speaker_name: String, new_lines: Array[String], who: Node3D, height: float) -> void:
	if new_lines.is_empty():
		push_error("SpeechBubble: open() got no lines to say")
		return
	if who == null:
		push_error("SpeechBubble: open() got no speaker to sit over")
		return
	lines = new_lines
	line_index = 0
	speaker = who
	head_height = height
	name_label.text = speaker_name
	show_line()
	visible = true


func close() -> void:
	visible = false
	speaker = null
	
	
func next() -> void:
	var total := text_label.get_total_character_count()
	if letters_shown < total:
		letters_shown = total
		text_label.visible_characters = -1
		return
	line_index += 1
	if line_index < lines.size():
		show_line()
	else:
		close()
		finished.emit()

func follow_speaker() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		push_error("SpeechBubble: no 3D camera found to place the bubble")
		return
	var head := speaker.global_position + Vector3.UP * head_height
	if camera.is_position_behind(head):
		return
	var point := camera.unproject_position(head)
	var screen := get_viewport().get_visible_rect().size
	var place := Vector2(point.x - size.x / 2.0, point.y - size.y)
	place.x = clampf(place.x, screen_margin, screen.x - size.x - screen_margin)
	place.y = clampf(place.y, screen_margin, screen.y - size.y - screen_margin)
	position = place.round()
	
	
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		next()
		accept_event()
		
		
func _process(delta: float) -> void:
	if not visible:
		return
	if not is_instance_valid(speaker):
		push_warning("SpeechBubble: the speaker is gone, closing the bubble")
		close()
		return
	follow_speaker()
	var total := text_label.get_total_character_count()
	var letters_before := int(letters_shown)
	letters_shown = minf(letters_shown + letters_per_second * delta, total)
	text_label.visible_characters = int(letters_shown)
	
	#a new letter just appeared: one sound every letters_per_blip
	if int(letters_shown) > letters_before and int(letters_shown) % letters_per_blip == 0:
		Sfx.dialogue_blip()
