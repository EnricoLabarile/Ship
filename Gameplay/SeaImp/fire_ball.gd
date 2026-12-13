extends Node3D

@export var hit_shake = 0.5
@export var hit_shake_time = 0.3
@export var damage := 1

var velocity := Vector3.ZERO
var hit_radius := 3.0
var life := 6.0
var time := 0.0
var boat: Node3D 



func launch (start: Vector3, target: Vector3, speed: float, radius: float, seconds: float) -> void:
	global_position = start
	var way := target - start
	way.y = 0.0
	velocity = way.normalized()	* speed
	hit_radius = radius
	life = seconds
	boat = get_tree().get_first_node_in_group("player")
	
func _process (delta:float) -> void:
	time += delta
	global_position += velocity * delta
	if time >= life:
		queue_free()
		return
	if boat == null:
		return
	var off := boat.global_position - global_position
	off.y = 0.0
	if off.length() < hit_radius:
		impact()
		
func impact () -> void:
	queue_free()
	boat.camera.shake(hit_shake, hit_shake_time)
	
	#communicate with health module of the target
	var health = boat.get_node_or_null("Health") 
	if health != null:
		health.take_damage(damage)
