extends Node2D

var lifetime = 0.15 # Живет очень коротко

func _process(delta):
	lifetime -= delta
	# Быстро уменьшаем прозрачность и масштаб
	modulate.a = lifetime / 0.15
	scale = Vector2.ONE * (1.0 + (0.15 - lifetime) * 2.0) 
	
	if lifetime <= 0:
		queue_free()
