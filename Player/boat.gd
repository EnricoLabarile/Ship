extends CharacterBody3D

@export var turn_rate := 2.0
@export var top_speed := 15.0
@export var acceleration := 5.0
@export var turn_slowdown := 0.3

@export var roll_degrees := 5.0
@export var pitch_degrees := 5.0
@export var bob_height := 0.3
@export var wave_period := 3.0

@export var turn_tilt_degrees := 30.0
@export var tilt_speed := 6.0

@export var bump_shake := 0.4
@export var bump_shake_time := 0.25

@export var damage_shake := 2.0 #metres the camera jumps when the boat loses health
@export var damage_shake_time := 0.4


@onready var model: Node3D = $model
@onready var wake: CPUParticles3D = $Wake
@onready var camera = $Camera3D

@onready var current: WaterCurrent = get_node_or_null("WaterCurrent")

@onready var boat_sfx: boat_sfx = $boat_sfx
@onready var anchor_hidden = false

#------------------------------------------
var ui
var speed := 0.0
var height := 0.0

var model_height := 0.0

var rudder_now := 0.0
var tilt := 0.0

var was_touching := false #needed for screenshake

var bounce_speed = 10.0
var bounce_vector = Vector3.ZERO
#------------------------------------------
func _ready() -> void:
	
	$wake_front_1.play()
	
	
	ui = get_tree().get_first_node_in_group("ui")
	height = position.y
	model_height = model.position.y
	$Health.damaged.connect(on_damaged)	
	$Health.died.connect(GameManager.on_player_died)

func _physics_process(delta: float) -> void:
	
	steer(delta)
	move(delta)

func steer(delta: float) -> void:
	if ui == null:
		return
	var rudder: float = ui.rudder()
	rudder_now = rudder
	rotate_y(-rudder * turn_rate * delta)

func move(delta: float) -> void:	
	var throttle := 0.0
	
	update_front_wake()
	
	if ui != null:
		throttle = ui.throttle()
	var turn_share := 1.0 - absf(rudder_now) * turn_slowdown
	
	if bounce_vector == Vector3.ZERO:
		speed = move_toward(speed, top_speed * throttle * turn_share, acceleration * delta)
	
	boat_sfx.engine_revving(throttle, delta)
	velocity = -transform.basis.z * speed
	
	#--------------------------
	
	if throttle < 0.02 and absf(rudder_now) < 0.02:
		$anchor.visible = true
	else:
		$anchor.visible = false
	#---------------------------
	if current != null:
		velocity += current.push
	#---------------------------
	velocity = velocity + bounce_vector
	bounce_vector = bounce_vector.move_toward (Vector3.ZERO, acceleration * delta)
	
	#---------------------------
	move_and_slide()		
	
	var touching := get_slide_collision_count() > 0
	
	if touching and not was_touching and speed > top_speed * 0.2:
		bounce_back(get_slide_collision(0).get_normal())
		
	
	was_touching = touching
	
	position.y = height
	
	RenderingServer.global_shader_parameter_set("boat_position", global_position)

func bounce_back(normal: Vector3) -> void:
	
	camera.shake(bump_shake * speed / top_speed, bump_shake_time) #before changing speed: a negative speed would cancel the shake
	
	
	normal.y = 0.0
	normal = normal.normalized()
	
	var forward = -transform.basis.z
	
	bounce_vector = forward.bounce(normal) * bounce_speed
	
	speed = speed - 3.0
	
	boat_sfx.bump()
	Haptics.buzz()

#whatever hurts the boat (fireball, sting, urchin...), its Health module says so and we end up here
func on_damaged(_amount) -> void:
	camera.shake(damage_shake, damage_shake_time)
	Haptics.hurt() #after the shake: it replaces the shake's own vibration
	
func _process(delta: float) -> void:
	
	var seconds := Time.get_ticks_msec() / 1000.0
	var target_tilt := rudder_now * (speed / top_speed) * -deg_to_rad(turn_tilt_degrees)
	var throttle = speed / top_speed
	
	tilt = lerpf(tilt, target_tilt, minf(1.0, tilt_speed * delta))
	model.rotation.z = sin(seconds * TAU / wave_period) * deg_to_rad(roll_degrees) + tilt
	model.rotation.x = sin(seconds * TAU / (wave_period * 1.2)) * deg_to_rad(pitch_degrees)
	model.position.y = model_height + sin(seconds * TAU / wave_period * 3) * ((bob_height * throttle)+0.1)
	
	
	wake.emitting = speed > top_speed * 0.06
	
	
func toggle_anchor() -> void:
		
	if anchor_hidden == false:
		$anchor.show()
		anchor_hidden = true
		
	else:
		$anchor.hide()
		anchor_hidden = false

func update_front_wake () -> void:
	
	$wake_front_1.modulate = Color(1.0, 1.0, 1.0, speed/8	)
	$wake_front_1.speed_scale = speed/8

	
