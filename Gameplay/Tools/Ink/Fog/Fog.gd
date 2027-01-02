extends MeshInstance3D

signal ink_changed(ink: float, max_ink: float)
signal map_changed

@export var world_size := 1024.0
@export var cell_size := 4.0
@export var charted_radius := 25.0 # Charted Area: how far one use of the ink clears the fog, for good (metres)
@export var lookout_radius := 0.0 # Lookout Area: the clear circle that follows the boat (metres); 0 = off, 8 = just the boat, it was 25

@export var max_ink := 1500.0
@export var ink_per_cell := 1.0

@export var ink_always_on := false # false = the map is written only when the ink tool is clicked; true = all the time, while there is ink


@export var see_through = false
@export var see_through_alpha = 0.90

var cells: int
var image: Image
var texture: ImageTexture
var ink:= 0.0 

func _ready() -> void:
		
	cells = int(world_size / cell_size)
	image = Image.create(cells, cells, false, Image.FORMAT_L8)
	image.fill(Color.WHITE)
	texture = ImageTexture.create_from_image(image)
	
	var fog_material: ShaderMaterial = material_override
	fog_material.set_shader_parameter("charted_mask", texture)
	fog_material.set_shader_parameter("world_size", world_size)
	
	fog_material.set_shader_parameter("lookout_radius", lookout_radius)
	
	if see_through :
		fog_material.set_shader_parameter("fog_strength", see_through_alpha)
			
func _physics_process(_delta: float) -> void:
	
	var camera = get_parent()
	if ink_always_on:
		reveal(camera.boat.global_position)
	material_override.set_shader_parameter("lookout_center", Vector2(camera.boat.global_position.x, camera.boat.global_position.z))

func reveal(point: Vector3, radius := charted_radius, free := false) -> void: #masking out the fog
	
	var changed := false
	var reach := int(ceil(radius / cell_size))
	var center_x := int((point.x + world_size / 2.0) / cell_size)
	var center_z := int((point.z + world_size / 2.0) / cell_size)
	
	#----------I do not understand this properly, I need more explaining----
	for x in range(center_x - reach, center_x + reach + 1):
		for z in range(center_z - reach, center_z + reach + 1):
			if x < 0 or z < 0 or x >= cells or z >= cells:
				continue
			var middle := Vector2(x + 0.5, z + 0.5) * cell_size - Vector2(world_size, world_size) / 2.0
			if middle.distance_to(Vector2(point.x, point.z)) > radius:
				continue
			if image.get_pixel(x, z).r > 0.0: 
				
				if not free and Inventory.count("Ink") >= max_ink:
					continue
				
				if not free:
					Inventory.add("Ink", 1)
				
				image.set_pixel(x, z, Color.BLACK)
				changed = true
	
	if changed:
		texture.update(image)
		ink_changed.emit(ink, max_ink)
		map_changed.emit()

func has_fog_near(point: Vector3, radius := charted_radius) -> bool: 
	
	
	var reach := int(ceil(radius / cell_size))
	var center_x := int((point.x + world_size / 2.0) / cell_size)
	var center_z := int((point.z + world_size / 2.0) / cell_size)
	
	#----------I do not understand this properly, I need more explaining----
	for x in range(center_x - reach, center_x + reach + 1):
		for z in range(center_z - reach, center_z + reach + 1):
			if x < 0 or z < 0 or x >= cells or z >= cells:
				continue
			var middle := Vector2(x + 0.5, z + 0.5) * cell_size - Vector2(world_size, world_size) / 2.0
			if middle.distance_to(Vector2(point.x, point.z)) > radius:
				continue
			if image.get_pixel(x, z).r > 0.0: 
				return true

	return false
	
#-------------------------------------------------------------------#
func is_charted (point: Vector3) -> bool:
	
	var center_x := int((point.x + world_size / 2.0) / cell_size)
	var center_z := int((point.z + world_size / 2.0) / cell_size)

	if center_x < 0 or center_z < 0 or center_x >= cells or center_z >= cells:
		
		push_error("outside of playable areas")
		return false
		
	if image.get_pixel(center_x, center_z).r == 0.0:
		return true
		
	return false
#-------------------------------------------------------------------
func add_ink(amount:float) -> void:
	
	ink = minf(ink + amount, max_ink)
	ink_changed.emit(ink, max_ink)
