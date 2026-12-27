extends Area3D

@export var damage := 1
@export var timer := 2.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pulse()
	await get_tree().create_timer(timer).timeout
	explosion()
		
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func find_health(body: Node) -> Node:
	var node = body
	while node != null:
		var found = node.get_node_or_null("health")
		if found != null:
			return found
		node = node.get_parent()
	return null

func explosion() -> void:
	
	$explosion.play("explosion")
	$explosion.animation_finished.connect(queue_free)
	$explosion_sfx.play()

	for body in get_overlapping_bodies():
		var health = find_health(body)
		if health != null:
			health.take_damage(damage)

func pulse() -> void:
	
	var blink_time = timer / 8
	var tween = create_tween()
	
	tween.tween_property($Sprite3D, "modulate", Color.BLACK, blink_time)
	tween.tween_property($Sprite3D, "modulate", Color.WHITE, blink_time)
	tween.tween_property($Sprite3D, "modulate", Color.BLACK, blink_time)
	tween.tween_property($Sprite3D, "modulate", Color.WHITE, blink_time)
	tween.tween_property($Sprite3D, "modulate", Color.BLACK, blink_time)
	tween.tween_property($Sprite3D, "modulate", Color.WHITE, blink_time)
	tween.tween_property($Sprite3D, "modulate", Color.BLACK, blink_time)
	tween.tween_property($Sprite3D, "modulate", Color.WHITE, blink_time)
