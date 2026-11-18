extends CanvasLayer

@onready var wheel = $Wheel

func rudder() -> float:
	return wheel.rudder()
