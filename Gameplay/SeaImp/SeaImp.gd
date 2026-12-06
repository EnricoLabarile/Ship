extends CharacterBody3D

const FIREBALL_SCENE := preload("res://Gameplay/SeaImp/FireBall.tscn")

@export var wake_radius := 25.0
@export var surface_time := 1.5
@export var wait_before_spit := 1.0
@export var wait_after_spit := 1.5
@export var under_time := 2.0

@export var fireball_speed := 8.0
@export var fireball_hit_radius := 3.0
@export var fireball_life := 6.0
@export var aim_ahead := 0.5
@export var spit_height := 3.0

enum State { HIDDEN, SURFACING, UP, UNDER }

var state := State.HIDDEN
var time := 0.0
var has_spat := false
var boat: Node3D

@onready var sprite: Sprite3D = $Sprite3D
@onready var dark_spot: MeshInstance3D = $DarkSpot
@onready var body_shape: CollisionShape3D = $CollisionShape3D


func boat_is_near() -> bool:
	var off := boat.global_position - global_position
	off.y = 0.0
	return off.length() <= wake_radius
	
func hide_all() -> void:
	state = State.HIDDEN
	time = 0.0
	sprite.visible = false
	dark_spot.visible = true
	body_shape.set_deferred("disabled", true)
	
func start_surfacing() -> void:
	state = State.SURFACING
	time = 0.0
	dark_spot.visible = true
	
func come_up() -> void:
	state = State.UP
	time = 0.0
	has_spat = false
	dark_spot.visible = false
	sprite.visible = true
	body_shape.set_deferred("disabled", false)
	
func go_under() -> void:
	state = State.UNDER
	time = 0.0
	sprite.visible = false
	dark_spot.visible = true
	body_shape.set_deferred("disabled", true)
	 
func spit() -> void:
	var forward: Vector3 = -boat.global_transform.basis.z
	var target: Vector3 = boat.global_position + forward * boat.speed * aim_ahead
	var start : Vector3 = global_position + Vector3(0.0, spit_height, 0.0)
	var ball := FIREBALL_SCENE.instantiate()
	get_parent().add_child(ball)
	ball.launch(start, target, fireball_speed, fireball_hit_radius, fireball_life)

	
func _ready() -> void:
	boat = get_tree().get_first_node_in_group("player")
	hide_all()

func _process(delta: float) -> void:
	if boat == null:
		return

	time += delta
	match state:
		State.HIDDEN:
			if boat_is_near():
				start_surfacing()
				
		State.SURFACING:
			if time >= surface_time:
				come_up()

		State.UP:
			if not has_spat and time >= wait_before_spit:
				has_spat = true
				spit()
			elif has_spat and time >= wait_before_spit + wait_after_spit:
				go_under()

		State.UNDER:
			if time >= under_time:
				if boat_is_near():
					start_surfacing()
				else:
					hide_all()
