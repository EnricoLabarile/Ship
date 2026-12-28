extends MeshInstance3D

signal ink_changed(ink: float, max_ink: float)
signal map_changed

@export var world_size := 1024.0
@export var cell_size := 4.0
@export var sight := 40.0

@export var max_ink := 500.0
@export var ink_per_cell := 1.0
@export var ink_always_on := false # true = the map is written whenever there is ink; false = only with Ink equipped and switched on

@export var see_through = true
@export var see_through_alpha = 0.90

var cells: int
var image: Image
var texture: ImageTexture
var ink:= 0.0 
var ink_tool_active = false

func _ready() -> void:
		
	cells = int(world_size / cell_size)
	image = Image.create(cells, cells, false, Image.FORMAT_L8)
	image.fill(Color.WHITE)
	texture = ImageTexture.create_from_image(image)
	
	var fog_material: ShaderMaterial = material_override
	fog_material.set_shader_parameter("fog_tex", texture)
	fog_material.set_shader_parameter("world_size", world_size)
	
	fog_material.set_shader_parameter("boat_sight", sight - 5.0) # sight radius is small when we run out of ink
	
	if see_through :
		fog_material.set_shader_parameter("fog_strength", see_through_alpha)
			
func _physics_process(_delta: float) -> void:
	
	var camera = get_parent()
	reveal(camera.boat.global_position)
	material_override.set_shader_parameter("boat_spot", Vector2(camera.boat.global_position.x, camera.boat.global_position.z))

func reveal(point: Vector3, radius := sight, free := false) -> void: #masking out the fog
	
	if not free and not ink_always_on:
		if Inventory.equipped != "Ink" or not ink_tool_active:
			return
	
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
				
				if not free and not Inventory.use_one("Ink"): #if ink is too low, skip drawing the current cell (that belongs to the fog)
					continue
				
				
				image.set_pixel(x, z, Color.BLACK)
				changed = true
	
	if changed:
		texture.update(image)
		ink_changed.emit(ink, max_ink)
		map_changed.emit()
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
