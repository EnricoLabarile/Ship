@tool
extends EditorScenePostImport

const FOLDER := "res://Terrain/"

func _post_import(scene: Node) -> Object:
	if not get_source_file().begins_with(FOLDER):
		return scene
	print("Terrain piece: ", get_source_file())
	return scene
	
	
