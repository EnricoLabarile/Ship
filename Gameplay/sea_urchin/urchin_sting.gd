extends Area3D

@export var damage := 1
@export var life_time := 5.0 #seconds before a sting that hits nothing disappears

var speed := 12.0 #set by the sea urchin when it shoots
var time := 0.0


func on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.get_node("Health").take_damage(damage)
	
	queue_free() #destroyed by anything solid: boat, rocks, islands


func _ready() -> void:
	body_entered.connect(on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += -global_transform.basis.z * speed * delta #always straight ahead
	
	time += delta
	if time >= life_time:
		queue_free()
