class_name Health
extends Node

signal damaged(amount)
signal died

@export var max_health := 3
@export var free_parent := true

@export var blink_time := 0.1
@export var blink_count := 2

@export var hurt_sfx :  AudioStream
@export var die_sfx :  AudioStream

const LOOT_SCENE = preload("res://Gameplay/collectible/collectible.tscn")
@export var loot_item : ItemData
@export var loot_amount : int = 1


var black := StandardMaterial3D.new() #we are assigning this dynamically, to make parent blink black
var health := 0

func drop_loot() -> void:
	
	if loot_item == null:
		return
		
	var loot = LOOT_SCENE.instantiate()
	loot.item = loot_item
	loot.amount = loot_amount
	
	get_tree().current_scene.add_child(loot)
	loot.global_position = get_parent().global_position
	

func take_damage(amount:int) -> void:
	if health <= 0:
		return
	
	# only the boat has an InkTank: while there is ink in it, a hit spills some and costs no heart
	var tank = get_parent().get_node_or_null("InkTank")
	if tank != null and tank.spill():
		damaged.emit(0) # same shake and vibration as a real hit
		blink()
		return
	
	health -= amount
	damaged.emit(amount)
	
	
	if health <= 0:
		died.emit()
		if free_parent:
			drop_loot()
			get_parent().queue_free()
			
	else:
		blink()
		
		

func _ready() -> void:
	health = max_health
	

func set_black(on:bool) -> void: #is the parent a mesh or a sprite? based on the situation we find the right way to turn it black
	for node in get_parent().find_children("*", "", true, false):
		if node is SpriteBase3D:
			if on:
				node.modulate = Color.BLACK	
			else:
				node.modulate = Color.WHITE
		elif node is MeshInstance3D:
			if on :
				node.material_overlay = black
			else:
				node.material_overlay = null

func blink() -> void:
	for i in blink_count:
		set_black(true)
		await get_tree().create_timer(blink_time).timeout
		set_black(false)
		await get_tree().create_timer(blink_time).timeout
