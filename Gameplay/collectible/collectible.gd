class_name Collectible
extends Node3D

@export var item: ItemData
@export var amount := 1
@export var cost := 0

@export var trade_item : ItemData = preload("res://Gameplay/Tools/item_data/coin.tres")
@export var infinite : bool = false



func on_body_entered(body: Node3D) -> void:
	if item == null:
		push_error("Pickup: Item is empty in the Inspector")
		return
	if not body.is_in_group("player"):
		return
	if not Inventory.spend(trade_item.id, cost):
		body.bounce_back(body.global_position - global_position	)
		return
		
	
	Inventory.add(item.id, amount)
	
	if Inventory.equipped == "" and item.equippable:
		Inventory.equip(item.id)
	
	#------------------------------
	var pitch =	randf_range(0.8, 1.2)
	$FogSensor/AudioStreamPlayer.pitch_scale = pitch
	
	$FogSensor/AudioStreamPlayer.play()	
	
	await $FogSensor/AudioStreamPlayer.finished
	#------------------------------
	if not infinite:
		queue_free()
	
	
	
func _ready() -> void:
	if item != null:
		$FogSensor/icon.texture = item.icon
	$FogSensor/Area3D.body_entered.connect(on_body_entered)
	
	if cost == 0:
		$FogSensor/PriceTag.hide()
	else:
		
		$FogSensor/PriceTag.text = str(cost) + " " + trade_item.id
	
	
