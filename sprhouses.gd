extends Node2D

@onready var building: AnimatedSprite2D = $Building
@onready var center: Marker2D = $CenterPoint
@export var speed: float = 200.0


func _process(delta: float) -> void:
	building.position.x -= speed * delta
	var d : float = building.global_position.x - center.global_position.x
	
	if d >= 200.0:
		building.frame = 1
	elif d >= -10.0:
		building.frame = 3
	elif d >= -20.0:
		building.flip_h = true
		building.frame = 2
	elif d >= -30.0:
		building.frame = 1
