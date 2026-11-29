extends MeshInstance3D

@export var world_size := 1024.0
@export var cell_size := 4.0
@export var sight := 10.0

var cells: int
var image: Image
var texture: ImageTexture

func _ready() -> void:
	cells = int(world_size / cell_size)
	image = Image.create(cells, cells, false, Image.FORMAT_L8)
	image.fill(Color.WHITE)
	texture = ImageTexture.create_from_image(image)
	var fog_material: ShaderMaterial = material_override
	fog_material.set_shader_parameter("fog_tex", texture)
	fog_material.set_shader_parameter("world_size", world_size)
	
	
func _physics_process(_delta: float) -> void:
	var camera = get_parent()
	reveal(camera.boat.global_position)




func reveal(point: Vector3) -> void:
	var changed := false
	var reach := int(ceil(sight / cell_size))
	var center_x := int((point.x + world_size / 2.0) / cell_size)
	var center_z := int((point.z + world_size / 2.0) / cell_size)
	for x in range(center_x - reach, center_x + reach + 1):
		for z in range(center_z - reach, center_z + reach + 1):
			if x < 0 or z < 0 or x >= cells or z >= cells:
				continue
			var middle := Vector2(x + 0.5, z + 0.5) * cell_size - Vector2(world_size, world_size) / 2.0
			if middle.distance_to(Vector2(point.x, point.z)) > sight:
				continue
			if image.get_pixel(x, z).r > 0.0:
				image.set_pixel(x, z, Color.BLACK)
				changed = true
	if changed:
		texture.update(image)
