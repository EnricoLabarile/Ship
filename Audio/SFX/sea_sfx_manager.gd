extends Node

@export var time_min = 0.1
@export var time_max = 1.0

@export var pitch_min = 0.5
@export var pitch_max = 1.0

@export var vol_min = 0.2
@export var vol_max = 1.0

func _ready() -> void:
	play_randomized_sound()

func play_randomized_sound () -> void:

	var random_pitch =	randf_range(pitch_min, pitch_max)
	var random_volume = randf_range(vol_min, vol_max)
	
	$AudioStreamPlayer_1.pitch_scale = random_pitch
	$AudioStreamPlayer_1.volume_db = random_volume
	
	$AudioStreamPlayer_1.play()
	await $AudioStreamPlayer_1.finished

	$Timer.wait_time = randf_range(time_min, time_max)
	$Timer.start()
	await $Timer.timeout

	play_randomized_sound()
