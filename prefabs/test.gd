extends ColorRect

@export var speed := 0.5
@export var saturation := 0.6
@export var brightness := 0.7

func _process(delta):
	var hue = fmod(Time.get_ticks_msec() * 0.001 * speed, 1.0)
	modulate = Color.from_hsv(hue, saturation, brightness)
