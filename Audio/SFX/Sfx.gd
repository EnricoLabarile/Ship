extends Node

func ui_click() -> void:
	$UI_Click_01.play()

func ui_logbook(is_opening : bool) -> void:
	if not is_opening:
		$UI_Logbook_01.pitch_scale = 1.0
		$UI_Logbook_01.play()
		
	if is_opening:
		$UI_Logbook_01.pitch_scale = 0.7
		$UI_Logbook_01.play()
		
func ui_crank() -> void:
	$UI_Crank_01.play()

func item_revealed() -> void:
	$Revealed.play()
