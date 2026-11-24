extends CanvasLayer

@onready var wheel = $Wheel
@onready var crank = $Crank

func rudder() -> float:
	return wheel.rudder()
	
func throttle() -> float:
	return crank.throttle()
