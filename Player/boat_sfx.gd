extends Node
class_name boat_sfx

@export var engine_fade_time := 0.5
@export var engine_volume := 1.0
@export var wake_volume := 0.6

@onready var bump_player : AudioStreamPlayer = $Boat_Bump
@onready var engine_revving_player : AudioStreamPlayer = $Boat_Engine_Revving
@onready var wake_player : AudioStreamPlayer = $Boat_Wake

var engine_level := 0.0

func bump () -> void:
	bump_player.play()

#speed_share: 0 = still, 1 = top speed. The sound always loops, here we only change its volume and pitch
func wake (speed_share: float) -> void:
	wake_player.volume_db = linear_to_db(speed_share * wake_volume)
	wake_player.pitch_scale = lerpf(0.8, 1.15, speed_share)

func engine_revving (throttle: float, delta: float) -> void:
	var target := 0.0
	if throttle > 0.0:
		target = 1.0
		engine_revving_player.pitch_scale = throttle
		
	engine_level = move_toward(engine_level, target, delta / engine_fade_time)
	engine_revving_player.volume_db = linear_to_db(engine_level * engine_volume)
	if engine_level > 0.0  and not engine_revving_player.playing:
		engine_revving_player.play()
	elif engine_level == 0.0 and engine_revving_player.playing:
		engine_revving_player.stop()
