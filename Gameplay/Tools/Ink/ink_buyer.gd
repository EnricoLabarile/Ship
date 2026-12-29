class_name InkBuyer
extends Area3D

# Sail over it to sell the ink in the tank for coins.

@export var ink_per_coin := 20 # how much ink makes one coin
@export var message_time := 2.0 # seconds the "+n coins" stays up

@onready var label: Label3D = $Label


func on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	
	var coins := Inventory.count("Ink") / ink_per_coin # whole coins only, the rest of the ink stays aboard
	if coins == 0:
		show_message("Not enough ink")
		return
	
	Inventory.spend("Ink", coins * ink_per_coin)
	Inventory.add("Coin", coins)
	$AudioStreamPlayer.play()
	Haptics.snap()
	show_message("+" + str(coins) + " coins")


func show_message(message: String) -> void:
	label.text = message
	$MessageTimer.start(message_time)


func show_offer() -> void:
	label.text = "Sell ink"


func _ready() -> void:
	body_entered.connect(on_body_entered)
	$MessageTimer.timeout.connect(show_offer)
	show_offer()
