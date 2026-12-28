extends Area3D

const STING_SCENE := preload("res://Gameplay/sea_urchin/urchin_sting.tscn")

@export var spawn_rate := 2.0 #seconds between one round of stings and the next
@export var sting_speed := 12.0
@export var bump_damage := 1

var time := 0.0

@onready var spawners := find_children("proj_spawner_*", "Node3D", false) #all the spawn points, whatever their number


func shoot() -> void:
	for spawner in spawners:
		var sting := STING_SCENE.instantiate()
		sting.speed = sting_speed
		get_tree().current_scene.add_child(sting)
		sting.global_transform = spawner.global_transform #same place and same direction as the spawn point


#the boat touches the urchin (the bounce comes from the StaticBody3D, as with any wall)
func on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.get_node("Health").take_damage(bump_damage)


func _ready() -> void:
	body_entered.connect(on_body_entered)
	if spawners.is_empty():
		push_error("SeaUrchin: no proj_spawner_ nodes, it can't shoot")


func _physics_process(delta: float) -> void:
	time += delta
	if time >= spawn_rate:
		time = 0.0
		shoot()
