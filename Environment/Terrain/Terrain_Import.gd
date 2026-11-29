@tool
extends EditorScenePostImport

const FOLDER := "res://Environment/Terrain/"
const MATERIAL := preload("res://Environment/Terrain/Terrain.tres")

func _post_import(scene: Node) -> Object:
	if not get_source_file().begins_with(FOLDER):
		return scene
	for node in scene.find_children("*", "MeshInstance3D", true, false):
		set_material(node)
		add_collision(node, scene)
		node.layers = 3
	return scene

func set_material(mesh_node: MeshInstance3D) -> void:
	for surface in mesh_node.mesh.get_surface_count():
		mesh_node.mesh.surface_set_material(surface, MATERIAL)

func add_collision(mesh_node: MeshInstance3D, scene: Node) -> void:
	var body := StaticBody3D.new()
	body.name = "StaticBody3D"
	mesh_node.add_child(body)
	body.owner = scene
	var shape := CollisionShape3D.new()
	shape.name = "CollisionShape3D"
	shape.shape = mesh_node.mesh.create_trimesh_shape()
	body.add_child(shape)
	shape.owner = scene
