extends Area3D

@export var damage := 1
@export var timer := 2.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(timer).timeout
	explosion()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func explosion() -> void:
	
	$explosion.play("explosion")
	$explosion.animation_finished.connect(queue_free)
	$explosion_sfx.play()

	for body in get_overlapping_bodies():
		var health = body.get_node_or_null("Health")
		if health != null:
			health.take_damage(damage)
