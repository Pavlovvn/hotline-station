extends Label

func _ready() -> void:
	# Запускаем анимацию при загрузке сцены
	start_color_animation()

func start_color_animation() -> void:
	# Создаём твин для плавных переходов
	var tween := create_tween()
	
	# Белосиний цвет (можно подобрать свой оттенок)
	var light_blue := Color(0.85, 0.95, 1.0)  # #D9F0FF
	
	# Плавно меняем цвет с белого на белосиний за 1 секунду
	tween.tween_property(self, "modulate", light_blue, 1.0)
	
	# Ждём 2 секунды после того, как цвет стал белосиним
	tween.tween_interval(2.0)
	
	# Плавно возвращаемся к белому цвету за 1 секунду
	tween.tween_property(self, "modulate", Color.WHITE, 1.0)
