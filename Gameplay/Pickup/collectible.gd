class_name Collectible
extends Area3D

@export var item: ItemData
@export var amount := 1



func on_body_entered(body: Node3D) -> void:
	if item == null:
		push_error("Pickup: Item is empty in the Inspector")
		return
	if not body.is_in_group("player"):
		return
	Inventory.add(item.id, amount)
	
	var pitch =	randf_range(0.8, 1.2)
	$AudioStreamPlayer.pitch_scale = pitch
	
	$AudioStreamPlayer.play()
	
	
	
	
	await $AudioStreamPlayer.finished
	queue_free()
	
	
	
func _ready() -> void:
	if item != null:
		$icon.texture = item.icon
	body_entered.connect(on_body_entered)
