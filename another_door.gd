extends Node2D

@onready var sprite = $Sprite2D
@onready var area = $Area2D

var angular_velocity = 0.0
var damping = 4.0           # затухание
var is_opening = false
var target_angle = deg_to_rad(90)

func _ready():
	# Настройка pivot
	var tex = sprite.texture
	if tex:
		sprite.position = Vector2(0, -tex.get_height()/2)
	area.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player") and not is_opening:
		is_opening = true
		# Задаём начальную угловую скорость
		angular_velocity = 3.0   # радиан/сек

func _process(delta):
	if is_opening:
		# Применяем затухание
		angular_velocity -= angular_velocity * damping * delta
		rotation += angular_velocity * delta
		
		# Ограничиваем максимальный угол
		if rotation >= target_angle:
			rotation = target_angle
			angular_velocity = 0.0
			is_opening = false
			area.monitoring = false
