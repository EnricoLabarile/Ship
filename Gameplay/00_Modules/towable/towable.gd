class_name Towable
extends Area3D

signal grabbed
signal released

@export var rope_length = 10.0

var boat_in_reach = false 
var towed = false

@onready var boat: Node3D = get_tree().get_first_node_in_group("player")
@onready var towable_parent: Node3D = get_parent()

@onready var start_height: float = towable_parent.global_position.y

func on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	boat_in_reach = true
	
func on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	boat_in_reach = false

func start_tow() -> void:
	towed = true
	grabbed.emit()
	
	Haptics.buzz()
	$AudioStreamPlayer.play()

func stop_tow() -> void:
	
	towed = false
	released.emit()

func follow_boat() -> void:
	
	var boat_towable_distance = boat.global_position.distance_to(towable_parent.global_position)
	if boat_towable_distance <= rope_length:
		return
	
	var direction := boat.global_position.direction_to(towable_parent.global_position)
	var new_position = boat.global_position + direction * rope_length
	
	new_position.y = start_height
	towable_parent.global_position = new_position


	
func _ready() -> void:
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	add_to_group("towable")
	
func _physics_process(delta: float) -> void:
	if towed == true:
		follow_boat()
