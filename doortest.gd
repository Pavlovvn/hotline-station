extends Area2D

# Экспортируемые параметры для тонкой настройки
@export var is_solid: bool = false          # Заперта ли дверь
@export var friction: float = 15.0          # Затухание скорости (град/сек²)
@export var max_speed: float = 210.0        # Макс. скорость для реакции на удар (град/сек)
@export var open_impulse: float = 420.0     # Начальная скорость при открытии (град/сек)
@export var min_angle: float = -135.0       # Минимальный угол открытия
@export var max_angle: float = 135.0        # Максимальный угол открытия
@export var close_angle_threshold: float = 6.0   # Угол для автозакрытия
@export var close_speed_threshold: float = 210.0 # Скорость для автозакрытия

# Состояние двери
var swingspeed: float = 0.0    # Текущая угловая скорость (град/сек)
var swinger: int = 0           # Кто открыл: 0 - никто, 1 - игрок, 2 - враг

func _ready():
	# Аналог y+=3 из GM (смещение позиции)
	position.y += 3
	# Подключаем сигнал входа в область (для игрока и NPC)
	body_entered.connect(_on_body_entered)

func _process(delta):
	if is_solid:
		return

	# --- Проверка врагов, касающихся двери (аналог with objEnemy + place_meeting) ---
	for body in get_overlapping_bodies():
		if body.is_in_group("enemy") and not body.is_in_group("dog"):
			try_open(body, 2)   # 2 = враг
			break  # Как в GM — обрабатываем только одного врага за кадр

	# --- Вращение и физика ---
	if swingspeed != 0:
		var old_rot = rotation_degrees
		var new_rot = old_rot + swingspeed * delta
		rotation_degrees = new_rot

		# Проверка коллизии с мебелью (аналог place_meeting с objFurniture)
		if _has_furniture_collision():
			rotation_degrees = old_rot
			swingspeed = -swingspeed * 0.5   # Отскок с потерей скорости
			_clamp_rotation()                # Сразу ограничиваем угол

		_clamp_rotation()  # Ограничение углов (-135..135)

		# Затухание скорости (аналог вычитания 0.25 за кадр)
		var dec = friction * delta
		if abs(swingspeed) <= dec:
			swingspeed = 0
		else:
			swingspeed -= sign(swingspeed) * dec

		# Автоматическое закрытие, если скорость мала и угол близок к нулю
		if abs(swingspeed) < close_speed_threshold and abs(rotation_degrees) < close_angle_threshold:
			swingspeed = 0
			rotation_degrees = 0

# Попытка открыть дверь от конкретного тела
func try_open(body: Node2D, opener_type: int):
	if is_solid:
		return
	if abs(swingspeed) > max_speed:
		return

	# Звук открытия, если дверь почти не двигалась (аналог |swingspeed|<2 в GM)
	if abs(swingspeed) < 120.0:   # 2 град/кадр * 60 = 120 град/сек
		_play_sound()

	swinger = opener_type
	var door_pos = global_position
	var body_pos = body.global_position

	# Определение направления толчка (полностью соответствует логике GM)
	if door_pos.x > body_pos.x and body_pos.y < door_pos.y:
		swingspeed = -open_impulse
		return
	if door_pos.x > body_pos.x and body_pos.y > door_pos.y:
		swingspeed = open_impulse
		return

	# Случай с lengthdir_y(32, image_angle)
	var offset_y = 32.0 * sin(rotation)
	if body_pos.y < door_pos.y + offset_y:
		swingspeed = -open_impulse
	else:
		swingspeed = open_impulse

# Проверка столкновения с мебелью (объекты группы "furniture")
func _has_furniture_collision() -> bool:
	for body in get_overlapping_bodies():
		if body.is_in_group("furniture"):
			return true
	return false

# Ограничение углов и коррекция скорости на границах
func _clamp_rotation():
	if rotation_degrees < min_angle:
		rotation_degrees = min_angle
		swingspeed = abs(swingspeed)
	if rotation_degrees > max_angle:
		rotation_degrees = max_angle
		swingspeed = -abs(swingspeed)

# Воспроизведение звука (реализуйте по своему усмотрению)
func _play_sound():
	# Например: $AudioStreamPlayer2D.play()
	pass

# Сигнал при входе тела в область двери (игрок, NPC)
func _on_body_entered(body: Node2D):
	if is_solid:
		return

	if body.is_in_group("player"):
		# Доп. проверка активности игрока (аналог scrMovingPlayerExists и active)
		if body.has_method("is_moving") and not body.is_moving():
			return
		try_open(body, 1)   # 1 = игрок
	elif body.is_in_group("npc"):
		try_open(body, 0)   # 0 = NPC
