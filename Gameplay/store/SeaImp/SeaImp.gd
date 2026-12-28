extends CharacterBody3D



const FIREBALL_SCENE := preload("res://Gameplay/SeaImp/FireBall.tscn")

@export var wake_radius := 15.0
@export var surface_time := 0.5
@export var wait_before_spit := 0.5
@export var wait_after_spit := 2.0
@export var under_time := 1.0

@export var fireball_speed := 8.0
@export var fireball_hit_radius := 3.0
@export var fireball_life := 6.0
@export var aim_ahead := 0.5
@export var spit_height := 3.0
@export var swim_speed := 6.0
@export var give_up_time := 5.0

enum State { HIDDEN, SURFACING, UP, UNDER }

var state := State.HIDDEN
var time := 0.0
var has_spat := false
var boat: Node3D

var home := Vector3.ZERO
var has_target := false
var swim_target := Vector3.ZERO
var area_half := Vector3.ZERO
var away_time := 0.0

@onready var sprite: Sprite3D = $Sprite3D
@onready var dark_spot: MeshInstance3D = $DarkSpot
@onready var body_shape: CollisionShape3D = $CollisionShape3D
@onready var swim_box: CollisionShape3D = $SwimArea/CollisionShape3D


func boat_is_near() -> bool:
	var off := boat.global_position - global_position
	off.y = 0.0
	return off.length() <= wake_radius
	
func boat_in_box() -> bool:
	var off := boat.global_position - home
	return absf(off.x) <= area_half.x and absf(off.z) <= area_half.z
	
func pick_spot() -> void:
	var x := randf_range(-area_half.x, area_half.x)
	var z := randf_range(-area_half.z, area_half.z)
	swim_target = Vector3(home.x + x, global_position.y, home.z + z)
	has_target = true
	
func swim(delta: float) -> void:
	global_position = global_position.move_toward(swim_target, swim_speed * delta)
	if global_position.distance_to(swim_target) < 0.01:
		has_target = false
		time = 0.0
		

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
	pick_spot()
	 
func spit() -> void:
	var forward: Vector3 = -boat.global_transform.basis.z
	var target: Vector3 = boat.global_position + forward * boat.speed * aim_ahead
	var start : Vector3 = global_position + Vector3(0.0, spit_height, 0.0)
	var ball := FIREBALL_SCENE.instantiate()
	get_parent().add_child(ball)
	ball.launch(start, target, fireball_speed, fireball_hit_radius, fireball_life)
	$AudioStreamPlayer_Growl.play()
	
func _ready() -> void:
	boat = get_tree().get_first_node_in_group("player")
	hide_all()
	home = swim_box.global_position
	var box := swim_box.shape as BoxShape3D
	area_half = box.size / 2.0 * swim_box.global_transform.basis.get_scale()

func _process(delta: float) -> void:
	if boat == null:
		return

	time += delta #timer, we use to time actions
	
	if boat_is_near() or boat_in_box():
		away_time = 0.0
	else:
		away_time += delta #second timer,  we use it to check how long since the player has left the area.
	
	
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
			if has_target:
				swim(delta)
			elif time >= under_time:
				if boat_is_near() or  boat_in_box():
					start_surfacing()
				elif away_time >+ give_up_time:
					hide_all()
