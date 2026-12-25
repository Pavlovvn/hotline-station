extends Camera2D

@export var map_rect: Rect2 = Rect2(-112, -112, 250, 240)  # границы карты
@export var max_rotation: float = 20.0  # максимальный угол наклона в градусах
@export var influence_radius: float = 500.0  # радиус влияния угла в пикселях
@export var rotation_speed: float = 5.0  # скорость интерполяции

var target_rotation: float = 0.0
var player: Node2D

func _ready():
	# Ищем игрока по группе "player"
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]  # Берём первого найденного игрока
		print("Камера нашла игрока: ", player.name)
	else:
		print("ОШИБКА: Не найден объект в группе 'player'!")
		# Можно попробовать найти по имени как запасной вариант
		player = get_tree().root.find_child("player", true, false)
		if player:
			print("Нашёл игрока по имени 'player'")
		else:
			push_error("Игрок не найден ни по группе, ни по имени!")

func _process(delta):
	if not player:
		return
	
	# Получаем позицию игрока
	var player_pos = player.global_position
	
	# Вычисляем расстояние до углов
	var dist_to_bottom_right = player_pos.distance_to(Vector2(map_rect.end.x, map_rect.end.y))
	var dist_to_bottom_left = player_pos.distance_to(Vector2(map_rect.position.x, map_rect.end.y))
	var dist_to_top_right = player_pos.distance_to(Vector2(map_rect.end.x, map_rect.position.y))
	var dist_to_top_left = player_pos.distance_to(map_rect.position)
	
	# Вычисляем влияние от всех углов
	var total_influence = 0.0
	
	# Правый нижний угол (наклон влево — отрицательный угол)
	if dist_to_bottom_right < influence_radius:
		var t = 1.0 - (dist_to_bottom_right / influence_radius)
		total_influence += -t * max_rotation
	
	# Левый нижний угол (наклон вправо — положительный угол)
	if dist_to_bottom_left < influence_radius:
		var t = 1.0 - (dist_to_bottom_left / influence_radius)
		total_influence += t * max_rotation
	
	# Правый верхний угол (наклон вправо)
	if dist_to_top_right < influence_radius:
		var t = 1.0 - (dist_to_top_right / influence_radius)
		total_influence += t * max_rotation
	
	# Левый верхний угол (наклон влево)
	if dist_to_top_left < influence_radius:
		var t = 1.0 - (dist_to_top_left / influence_radius)
		total_influence += -t * max_rotation
	
	target_rotation = total_influence
	
	# Плавно интерполируем текущий поворот к целевому
	rotation_degrees = lerp(rotation_degrees, target_rotation, rotation_speed * delta)
