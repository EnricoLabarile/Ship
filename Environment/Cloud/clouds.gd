extends Node

@export var cloud_textures: Array[Texture2D] = []   # the pictures (PNG with transparency)
@export var cloud_count := 64       # how many clouds over the whole map
@export var size_min := 30.0         # metres: the smallest cloud, a side
@export var size_max := 50.0         # metres: the biggest
@export var height := 35.0           # metres above the sea
@export var speed := 1.0             # metres a second they drift
@export var world_size := 1024.0     # metres: the map's side (as world_size in Fog.gd)
@export var clear_radius := 20.0     # metres round the boat with no clouds at the start
@export var shadows_on := true       # false = no shadows

var clouds: Array[MeshInstance3D] = []
var drift: Node3D          # all the clouds are inside it: moving it moves them all
var wrap_wait := 0.0       # seconds left before checking who left the map

#random coordinate on the map
func random_place() -> Vector3:
	var half := world_size / 2.0
	return Vector3(randf_range(-half, half),height, randf_range(-half, half))

#distance between two points, verticality excluded
func flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2 (a.x - b.x, a.z - b.z).length()
	
#cloud material definition
func make_material(texture: Texture2D) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.render_priority = 4
	return material
	
#cloud shadow material definition
func make_shadow_material(texture: Texture2D) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.alpha_scissor_threshold = 0.3
	return material

#One cloud: a flat square, random size and turn, with an invisible copy that only casts the shadow.
func make_cloud(material: StandardMaterial3D, shadow_material: StandardMaterial3D) -> MeshInstance3D:
	var side := randf_range(size_min, size_max)
	var plane := PlaneMesh.new()
	plane.size = Vector2(side, side)
	var cloud := MeshInstance3D.new()
	cloud.mesh = plane
	cloud.material_override = material
	cloud.position = random_place()
	cloud.rotation.y = 0.0
	if shadows_on:
		var shadow := MeshInstance3D.new()
		shadow.mesh = plane
		shadow.material_override = shadow_material
		shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		cloud.add_child(shadow)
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
		return
	var materials: Array[StandardMaterial3D] = []
	var shadow_materials: Array[StandardMaterial3D] = []
	for texture in cloud_textures:
		materials.append(make_material(texture))
		shadow_materials.append(make_shadow_material(texture))
	drift = Node3D.new()
	add_child(drift)
	for i in cloud_count:
		var which := i % cloud_textures.size()
		var cloud := make_cloud(materials[which], shadow_materials[which])
		drift.add_child(cloud)
		clouds.append(cloud)
	clear_start_area()


func _process(delta: float) -> void:
	if drift == null:
		return
	drift.position += CurrentManager.direction * speed * delta
	wrap_wait -= delta
	if wrap_wait <= 0.0:
		wrap_wait = 1.0
		wrap_clouds()
