extends MeshInstance3D

signal map_changed

@export var world_size := 1024.0
@export var cell_size := 4.0
@export var charted_radius := 30.0 # Charted Area: how far the ink tank sucks in the fog, for good (metres)
@export var lookout_radius := 0.0 # Lookout Area: the clear circle that follows the boat (metres); 0 = off, 8 = just the boat, it was 25


@export var see_through = false
@export var see_through_alpha = 0.90

var cells: int
var image: Image
var texture: ImageTexture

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
	material_override.set_shader_parameter("lookout_center", Vector2(camera.boat.global_position.x, camera.boat.global_position.z))

# The cells still covered by fog within `radius` metres of `point`, the nearest first.
func foggy_cells_near(point: Vector3, radius: float) -> Array[Vector2i]:
	var cells_found: Array[Vector2i] = []
	var here := Vector2(point.x, point.z)
	var reach := int(ceil(radius / cell_size))
	var center_x := int((point.x + world_size / 2.0) / cell_size)
	var center_z := int((point.z + world_size / 2.0) / cell_size)
	
	for x in range(center_x - reach, center_x + reach + 1):
		for z in range(center_z - reach, center_z + reach + 1):
			if x < 0 or z < 0 or x >= cells or z >= cells: # outside the map
				continue
			var cell := Vector2i(x, z)
			if cell_middle(cell).distance_to(here) > radius: # in the square, but outside the circle
				continue
			if image.get_pixel(x, z).r > 0.0: # white = fog, black = already charted
				cells_found.append(cell)
	
	cells_found.sort_custom(func(a, b): return cell_middle(a).distance_to(here) < cell_middle(b).distance_to(here))
	return cells_found


# Where the middle of a cell is in the world (x = east, y = south, in metres).
func cell_middle(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * cell_size - Vector2(world_size, world_size) / 2.0


# Takes the fog off these cells for good.
func clear_cells(cells_to_clear: Array[Vector2i]) -> void:
	if cells_to_clear.is_empty():
		return
	for cell in cells_to_clear:
		image.set_pixel(cell.x, cell.y, Color.BLACK)
	texture.update(image)
	map_changed.emit()


# Clears a whole circle at once, without filling the tank (used by MapReveal).
func reveal(point: Vector3, radius: float) -> void:
	clear_cells(foggy_cells_near(point, radius))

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
