extends Node

@export var cloud_textures: Array[Texture2D] = []   # the pictures (PNG with transparency)
@export var shadow_material: StandardMaterial3D     # the look: m_cloud_shadow.tres (its texture is replaced by the pictures above)
@export var cloud_count := 256       # how many clouds over the whole map
@export var size_min := 60.0         # metres: the smallest cloud, a side
@export var size_max := 70.0         # metres: the biggest
@export var height := 8.0           # metres above the sea
@export var speed := 1.0             # metres a second they drift
@export var world_size := 1024.0     # metres: the map's side (as world_size in Fog.gd)
@export var clear_radius := 0.0     # metres round the boat with no clouds at the start

var clouds: Array[MeshInstance3D] = []
var materials: Array[StandardMaterial3D] = []   # the copies of shadow_material, one per picture
var drift: Node3D          # all the clouds are inside it: moving it moves them all
var wrap_wait := 0.0       # seconds left before checking who left the map

#random coordinate on the map
func random_place() -> Vector3:
	var half := world_size / 2.0
	return Vector3(randf_range(-half, half),height, randf_range(-half, half))

#distance between two points, verticality excluded
func flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2 (a.x - b.x, a.z - b.z).length()
	
#the same material for every cloud picture: a copy of m_cloud_shadow.tres, with its own texture
func make_material(texture: Texture2D) -> StandardMaterial3D:
	var material: StandardMaterial3D = shadow_material.duplicate()
	material.albedo_texture = texture
	return material

#One cloud shadow: a flat square of random size, seen from above. The cloud itself is never drawn.
func make_cloud(material: StandardMaterial3D) -> MeshInstance3D:
	var side := randf_range(size_min, size_max)
	var plane := PlaneMesh.new()
	plane.size = Vector2(side, side)
	var cloud := MeshInstance3D.new()
	cloud.mesh = plane
	cloud.material_override = material
	cloud.position = random_place()
	return cloud


# At the start: clouds too close to the boat go somewhere else.
func clear_start_area() -> void:
	var boat := get_tree().get_first_node_in_group("player") as Node3D
	if boat == null:
		return
	for cloud in clouds:
		while flat_distance(cloud.position, boat.global_position) < clear_radius:
			cloud.position = random_place()


# Clouds past the map's edge come back on the other side.
func wrap_clouds() -> void:
	var half := world_size / 2.0
	for cloud in clouds:
		var on_map := drift.position + cloud.position
		if on_map.x > half:
			cloud.position.x -= world_size
		elif on_map.x < -half:
			cloud.position.x += world_size
		if on_map.z > half:
			cloud.position.z -= world_size
		elif on_map.z < -half:
			cloud.position.z += world_size


func _ready() -> void:
	if cloud_textures.is_empty():
		push_error("Clouds: no Cloud Textures in the Inspector")
		return
	if shadow_material == null:
		push_error("Clouds: no Shadow Material in the Inspector")
		return
	for texture in cloud_textures:
		materials.append(make_material(texture))
	drift = Node3D.new()
	add_child(drift)
	for i in cloud_count:
		var which := i % cloud_textures.size()
		var cloud := make_cloud(materials[which])
		drift.add_child(cloud)
		clouds.append(cloud)
	clear_start_area()


func _process(delta: float) -> void:
	if drift == null:
		return
	# the copies follow the colour of m_cloud_shadow.tres, so it can be changed while the game runs
	for material in materials:
		material.albedo_color = shadow_material.albedo_color
	drift.position += CurrentManager.direction * speed * delta
	wrap_wait -= delta
	if wrap_wait <= 0.0:
		wrap_wait = 1.0
		wrap_clouds()
