extends Area3D

const STING_SCENE := preload("res://Gameplay/sea_urchin/urchin_sting.tscn")

@export var wake_radius := 40.0 #it only shoots while the boat is closer than this (metres)
@export var spawn_rate := 2.0 #seconds between one round of stings and the next
@export var sting_speed := 12.0
@export var bump_damage := 1

var time := 0.0
var boat: Node3D

@onready var spawners := find_children("proj_spawner_*", "Node3D", false) #all the spawn points, whatever their number


func boat_is_near() -> bool:
	var off := boat.global_position - global_position
	off.y = 0.0
	return off.length() <= wake_radius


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
	boat = get_tree().get_first_node_in_group("player")
	body_entered.connect(on_body_entered)
	if spawners.is_empty():
		push_error("SeaUrchin: no proj_spawner_ nodes, it can't shoot")


func _physics_process(delta: float) -> void:
	if not boat_is_near():
		time = 0.0 #asleep: when the boat comes back, the first round takes a full spawn_rate
		return
	
	time += delta
	if time >= spawn_rate:
		time = 0.0
		shoot()
