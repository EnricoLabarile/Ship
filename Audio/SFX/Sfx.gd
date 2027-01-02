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


# the boat sucks the fog in: a slightly different pitch each time, so it doesn't get boring
func ink_absorb() -> void:
	$Ink_Absorb_01.pitch_scale = randf_range(0.92, 1.08)
	$Ink_Absorb_01.play()

# one "syllable" of the dialogue text, at a random pitch
func dialogue_blip() -> void:
	$Dialogue_Blip_01.pitch_scale = randf_range(0.85, 1.2)
	$Dialogue_Blip_01.play()
