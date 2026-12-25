extends AnimatedSprite2D

func _ready() -> void:
	# Запускаем анимацию (название должно совпадать с именем в SpriteFrames)
	play("splash")
	# Ждём сигнал окончания анимации и удаляем узел
	await animation_finished
	queue_free()
