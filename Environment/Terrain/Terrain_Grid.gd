@tool
extends Node3D

@export var grid_size := 8.0
@export var snap_on := true
@export_tool_button("Snap all pieces") var snap_all_button := snap_all

func _process(_delta: float) -> void:
	if not Engine.is_editor_hint() or not snap_on:
		return
	var editor = Engine.get_singleton("EditorInterface")
	for node in editor.get_selection().get_selected_nodes():
		if node is Node3D and node.get_parent() == self:
			snap_piece(node)

func snap_piece(piece: Node3D) -> void:
	var on_grid := piece.position
	on_grid.x = snappedf(on_grid.x, grid_size)
	on_grid.z = snappedf(on_grid.z, grid_size)
	if piece.position != on_grid:
		piece.position = on_grid
	var quarter := snappedf(piece.rotation.y, PI / 2.0)
	if piece.rotation != Vector3(0.0, quarter, 0.0):
		piece.rotation = Vector3(0.0, quarter, 0.0)


func snap_all() -> void:
	for child in get_children():
		if child is Node3D:
			snap_piece(child)
