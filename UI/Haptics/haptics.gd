extends Node

var enabled := true
var strength := 1.0
var min_gap_ms := 30
var shake_to_vibration := 2.0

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
	vibrate(40, 0.08)
	
func shake(shake_strength: float, duration: float) -> void:
	vibrate(int(duration * 1000.0), shake_strength * shake_to_vibration)			



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
