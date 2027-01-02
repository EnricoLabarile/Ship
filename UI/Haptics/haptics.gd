extends Node

var enabled := true
var strength := 1.0
var min_gap_ms := 30
var shake_to_vibration := 2.0
var absorb_gap_ms := 60 #one pulse every this many ms while the ink sucks the fog in
var hurt_ms := 300 #how long the phone buzzes when the boat takes damage

var last_vibration_ms := 0

func vibrate(duration_ms: int, amount: float, force := false) -> void:
	if not enabled:
		return
	var now := Time.get_ticks_msec()
	if not force and now - last_vibration_ms < min_gap_ms:
		return
	last_vibration_ms = now
	Input.vibrate_handheld(duration_ms, clampf(amount * strength, 0.0, 1.0))
	
func tap() -> void:
	vibrate(25, 0.3)

func tick() -> void:
	vibrate(21,0.25)
	
func snap() -> void:
	vibrate(30,0.6, true)
	
func buzz() -> void:
	vibrate(40, 0.15)
	
func hurt() -> void:
	vibrate(hurt_ms, 1.0, true)
	last_vibration_ms += hurt_ms #the wheel's and crank's light ticks wait until it's over, or they would cut it short

#called every frame while the fog is sucked in. share: 0 = just started, 1 = circle at its biggest
#the pulses get stronger and longer, until they join into one steady vibration
func absorb(share: float) -> void:
	if Time.get_ticks_msec() - last_vibration_ms < absorb_gap_ms:
		return
	vibrate(int(lerpf(15.0, absorb_gap_ms, share)), lerpf(0.1, 1.0, share))

func shake(shake_strength: float, duration: float) -> void:
	vibrate(int(duration * 1000.0), shake_strength * shake_to_vibration)			
