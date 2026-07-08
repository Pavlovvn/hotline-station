extends Area2D

@export var level_name: String = "level_1"

func _ready():
	body_entered.connect(_on_body_entered)

# Важно: метод объявлен без изменений, но мы будем использовать await
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	# 1. Закрываем дверь машины (родительский узел — машина)
	var car = get_parent()
	if car.has_method("close_door"):
		car.close_door()

	# 2. Ждём 0.3 секунды
	await get_tree().create_timer(0.3).timeout

	# 3. Затемнение, ожидание его завершения, показ сцены результатов
	#await Transition.fade_to_black(1.0)          # экран становится чёрным
	var results = load("res://score_screen.tscn").instantiate()
	get_tree().root.add_child(results)
	# Сцена результатов сама запустит Transition.fade_from_black в своём _ready()
