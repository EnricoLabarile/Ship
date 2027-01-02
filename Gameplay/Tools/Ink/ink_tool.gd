class_name InkTool
extends ItemTool

@export var ink_material : ShaderMaterial

@onready var fog = get_tree().get_first_node_in_group("fog")
@onready var boat = get_tree().get_first_node_in_group("player")
@onready var fog_absorb_anim = boat.get_node("fog_absorb_sprite")

@export var fog_absorb_time = 0.5
var is_absorbing = false
var fog_absorb_radius = 0.0
var fog_absorb_point = Vector3.ZERO



# One click writes the map once, around the boat. Sailing on writes nothing more until the next click.
func use() -> bool:
	
	if Inventory.count(item.id) >= fog.max_ink:
		return false
		
	if not fog.has_fog_near(boat.global_position):
		return false
	
	fog_absorb_point = boat.global_position
	fog_absorb_radius = 0.0
	is_absorbing = true
	
	fog_absorb_anim.show()
	fog_absorb_anim.play("default")
	
	Sfx.ink_absorb()
	
	
	return true
	

func update_ink_tank() -> void:
	ink_material.set_shader_parameter("Fill_Amount", Inventory.count(item.id)/fog.max_ink)
		
func _ready() -> void:
	Inventory.changed.connect(update_ink_tank)
	update_ink_tank()
	
func _process(delta: float) -> void:
	super(delta)
	
	if not is_absorbing:
		return
		
	fog_absorb_radius += (fog.charted_radius / fog_absorb_time * delta) 
	
	if fog_absorb_radius >= fog.charted_radius:
		
		fog_absorb_radius = fog.charted_radius
		is_absorbing = false
		
		fog_absorb_anim.stop()
		fog_absorb_anim.hide()
		
	fog.reveal(fog_absorb_point, fog_absorb_radius)
	

		
