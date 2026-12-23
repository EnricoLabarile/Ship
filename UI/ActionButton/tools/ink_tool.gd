class_name InkTool
extends ItemTool

var equipped = false
var fog = preload("res://PostProcess/Fog/Fog.gd")

func use() -> bool:
	
	Fog.ink_equipped = true
		
	return true
