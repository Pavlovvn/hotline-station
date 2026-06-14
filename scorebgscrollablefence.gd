extends Node2D

@export var speed: float = 100.0
@onready var fence1: Sprite2D = $Fence1
@onready var fence2: Sprite2D = $Fence2

var screen_width: float

func _ready() -> void:
	# Получаем ширину экрана (можно и больше для запаса)
	screen_width = get_viewport_rect().size.x
	
	# Размещаем спрайты вплотную
	fence1.position = Vector2.ZERO
	fence2.position = Vector2(fence1.texture.get_width(), 0)

func _process(delta: float) -> void:
	# Двигаем оба спрайта влево
	fence1.position.x -= speed * delta
	fence2.position.x -= speed * delta
	
	# Проверяем, не вышел ли первый спрайт за левый край экрана
	if fence1.position.x + fence1.texture.get_width() < 0:
		# Перемещаем его за второй спрайт
		fence1.position.x = fence2.position.x + fence2.texture.get_width()
	
	# Аналогично для второго
	if fence2.position.x + fence2.texture.get_width() < 0:
		fence2.position.x = fence1.position.x + fence1.texture.get_width()
