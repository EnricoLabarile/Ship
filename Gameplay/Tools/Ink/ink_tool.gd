class_name InkTool
extends ItemTool

@export var ink_material : ShaderMaterial

@onready var fog = get_tree().get_first_node_in_group("fog")
@onready var boat = get_tree().get_first_node_in_group("player")
@onready var fog_absorb_anim = boat.get_node("fog_absorb_sprite")

@export var fog_absorb_time = 1.0 # seconds of holding the button to reach the biggest circle
@export var fog_absorb_fade_time = 0.3 # seconds for the absorb animation to fade in
var is_absorbing = false
var fog_absorb_radius = 0.0
var fog_absorb_point = Vector3.ZERO



# Pressing the button starts sucking the fog in; the circle grows in _process while the button is held.
func use() -> bool:
	
	if is_absorbing:
		return false
	
	if Inventory.count(item.id) >= fog.max_ink:
		return false
		
	if not fog.has_fog_near(boat.global_position):
		return false
	
	fog_absorb_radius = 0.0
	is_absorbing = true
	
	fog_absorb_anim.modulate.a = 0.0 # starts invisible, _process fades it in
	fog_absorb_anim.show()
	fog_absorb_anim.play("default")
	
	Sfx.ink_absorb()
	
	
	return true
	

# The finger left the button, the circle is at its biggest or the tank is full.
func stop_use() -> void:
	is_absorbing = false
	fog_absorb_anim.stop()
	fog_absorb_anim.hide()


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
	fog_absorb_radius = minf(fog_absorb_radius, fog.charted_radius)
	
	fog_absorb_anim.modulate.a = minf(fog_absorb_anim.modulate.a + delta / fog_absorb_fade_time, 1.0)
	
	fog_absorb_point = boat.global_position # the circle stays round the boat, also while she sails
	fog.reveal(fog_absorb_point, fog_absorb_radius)
	
	Haptics.absorb(fog_absorb_radius / fog.charted_radius)
	
	if fog_absorb_radius >= fog.charted_radius or Inventory.count(item.id) >= fog.max_ink:
		stop_use()
	

		
