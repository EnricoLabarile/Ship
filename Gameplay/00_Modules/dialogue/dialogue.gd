class_name Dialogue
extends Area3D

signal done

@export var speaker_name := "Sailor"
@export_multiline var lines: Array[String] = []
@export var bubble_height := 20

var bubble
var talking := false

func on_bubble_finished() -> void:
	if not talking:
		return
	talking = false
	done.emit()

func find_bubble() -> void:
	bubble = get_tree().get_first_node_in_group("speech_bubble")
	if bubble == null:
		push_error("Dialogue: no SpeechBubble found in the group speech_bubble")
		return
	bubble.finished.connect(on_bubble_finished)
	
func on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if bubble == null:
		push_error("Dialogue: can't talk, there is no SpeechBubble")
		return
	if lines.is_empty():
		push_error("Dialogue: Lines is empty in the Inspector of " + get_parent().name)
		return
	var npc := get_parent() as Node3D
	if npc == null:
		push_error("Dialogue: my parent must be a 3D node, the bubble sits over it")
		return
	bubble.open(speaker_name, lines, npc, bubble_height)
	talking = true
	$Sprite3D.visible = false

func on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if talking:
		talking = false
		bubble.close()

func _ready() -> void:
		
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	find_bubble.call_deferred()
