extends Control

@onready var empty: TextureRect = $Empty
@onready var full: TextureRect = $Full

var health: Health #the boat's health module


#1 health point = 1 heart. Each strip is one heart picture repeated: the wider the strip, the more hearts it shows
func update_hearts() -> void:
	empty.size.x = health.max_health * empty.texture.get_width()
	full.size.x = health.health * full.texture.get_width()


func on_damaged(_amount) -> void:
	update_hearts()


func _ready() -> void:
	var boat = get_tree().get_first_node_in_group("player")
	health = boat.get_node("Health")
	health.damaged.connect(on_damaged)
	update_hearts.call_deferred() #the UI is ready before the boat, when its health is still 0
