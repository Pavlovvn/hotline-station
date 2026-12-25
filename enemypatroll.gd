extends CharacterBody2D

# Патрульный путь
@export var path: Path2D
# Фонарь врага (PointLight2D)
@export var flashlight: PointLight2D

# Сцена пули (PackedScene)
@export var bullet_scene: PackedScene

# Скорости
@export var patrol_speed: float = 100.0
@export var chase_speed: float = 200.0

# Зрение: как часто проверяем (сек), радиус берётся из flashlight.range
@export var vision_check_interval: float = 0.2
# Сколько секунд продолжает идти к последнему месту, после потери из виду
@export var lose_sight_delay: float = 1.5

# Стрельба
@export var pellets_per_shot: int = 5          # дробовик: 5 пуль
@export var max_ammo: int = 6                   # 6 выстрелов
@export var reload_time: float = 1.0            # секунда перезарядки
var current_ammo: int = max_ammo
var is_reloading: bool = false
var reload_timer: float = 0.0
var fire_timer: float = 0.0
@export var fire_rate: float = 0.5              # минимальный интервал между выстрелами (пока не перезаряжается)

# Внутренние переменные
var next_patrol_point: Vector2
var player: CharacterBody2D

# Состояния
enum State { PATROL, CHASE, SEARCH, RELOAD }
var state = State.PATROL

# Подсостояние для осматривания на точке
enum PatrolAction { MOVING, LOOKING }
var patrol_action = PatrolAction.MOVING
var look_index: int = 0
var look_timer: float = 0.0
var look_directions = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
const LOOK_TIME_PER_DIR = 0.5

# Погоня / поиск
var last_seen_position: Vector2
var lose_timer: float = 0.0

# Таймер проверки зрения
var check_timer: float = 0.0

# Raycast
var space_state: PhysicsDirectSpaceState2D
var query: PhysicsRayQueryParameters2D

func _ready():
	# Найти игрока (подставь свой метод, например, через группу)
	player = get_tree().get_first_node_in_group("player")
	
	# Инициализация луча
	query = PhysicsRayQueryParameters2D.new()
	# Маска коллизий: слои стен и объектов, блокирующих свет
	# Предположим: стены = слой 3, объекты = слой 4 → биты (1<<2)|(1<<3) = 12
	query.collision_mask = 12
	query.exclude = [self.get_rid()]
	space_state = get_world_2d().direct_space_state
	
	# Начальная точка патруля
	next_patrol_point = _get_closest_point()
	
	current_ammo = max_ammo
	is_reloading = false
	reload_timer = 0.0
	fire_timer = 0.0

func _physics_process(delta: float):
	# Проверка зрения по таймеру (работает всегда, кроме, возможно, when dead)
	check_timer -= delta
	if check_timer <= 0:
		check_timer = vision_check_interval
		check_vision()
	
	# Таймер состояния поиска
	if state == State.SEARCH:
		lose_timer -= delta
		if lose_timer <= 0:
			return_to_patrol()
	
	# Обработка перезарядки
	if state == State.RELOAD:
		reload_timer -= delta
		if reload_timer <= 0:
			# Закончили перезарядку
			current_ammo = max_ammo
			is_reloading = false
			# Возвращаемся к патрулю (или преследованию, если игрок всё ещё видим)
			if state == State.RELOAD:  # проверяем, не сменилось ли уже
				return_to_patrol()
		else:
			# Во время перезарядки двигаться не будем (или можешь оставить медленное отступление)
			velocity = Vector2.ZERO
			move_and_slide()
			return
	
	# Таймер стрельбы (для контроля скорострельности внутри залпов)
	if state == State.CHASE or state == State.SEARCH:
		fire_timer -= delta
	
	# Логика движения в зависимости от состояния
	match state:
		State.PATROL:
			_process_patrol(delta)
		State.CHASE:
			_process_chase(delta)
		State.SEARCH:
			_process_chase(delta)  # движемся к last_seen_position с chase_speed

func _process_patrol(delta: float):
	if patrol_action == PatrolAction.MOVING:
		if global_position.distance_to(next_patrol_point) < 5:
			patrol_action = PatrolAction.LOOKING
			look_index = 0
			look_timer = 0.0
			look_at(global_position + look_directions[look_index])
			velocity = Vector2.ZERO
			return
		
		var direction = global_position.direction_to(next_patrol_point)
		velocity = direction * patrol_speed
		look_at(global_position + direction)
		move_and_slide()
	
	else:  # LOOKING
		velocity = Vector2.ZERO
		look_timer += delta
		if look_timer >= LOOK_TIME_PER_DIR:
			look_timer -= LOOK_TIME_PER_DIR
			look_index += 1
			if look_index >= look_directions.size():
				patrol_action = PatrolAction.MOVING
				next_patrol_point = _get_next_point()
				var dir = global_position.direction_to(next_patrol_point)
				look_at(global_position + dir)
				return
			else:
				look_at(global_position + look_directions[look_index])
		move_and_slide()

func _process_chase(delta: float):
	# Цель — last_seen_position (постоянно обновляется в check_vision, если видим)
	var direction = global_position.direction_to(last_seen_position)
	velocity = direction * chase_speed
	look_at(global_position + direction)
	
	# Стрельба дробовиком
	if not is_reloading and current_ammo > 0:
		if fire_timer <= 0.0:
			fire_shotgun()
	elif current_ammo <= 0 and not is_reloading:
		start_reload()
	
	move_and_slide()
	# Если мы практически дошли, но уже не видим — перейдём в SEARCH через таймер

func check_vision():
	if not player or not flashlight:
		return
	
	if not player:
		print("Игрок не найден!")
		return
		
	if not flashlight:
		print("Нет фонаря!")
		return
		
	var distance = global_position.distance_to(player.global_position)
	print("Дистанция: ", distance, " радиус фонаря: ", flashlight.range)
	# Вне радиуса фонаря
	if distance > flashlight.range:
		if state == State.CHASE:
			enter_search_state()
		return
	
	# Луч
	query.from = global_position
	query.to = player.global_position
	var result = space_state.intersect_ray(query)
	
	if result.is_empty():
		# Видим игрока
		print("Вижу игрока!")
		last_seen_position = player.global_position
		if state != State.CHASE and state != State.RELOAD:
			# Переходим в преследование, если не перезаряжаемся
			state = State.CHASE
			patrol_action = PatrolAction.MOVING  # сбросим осматривание, если было
		lose_timer = lose_sight_delay  # сбрасываем таймер, пока видим
	else:
		# Игрок скрыт
		print("Не вижу, препятствие: ", result.collider.name)
		if state == State.CHASE:
			enter_search_state()

func enter_search_state():
	state = State.SEARCH
	lose_timer = lose_sight_delay

func return_to_patrol():
	state = State.PATROL
	next_patrol_point = _get_closest_point()
	patrol_action = PatrolAction.MOVING
	fire_timer = 0.0
	is_reloading = false  # на всякий случай

func start_reload():
	is_reloading = true
	state = State.RELOAD
	reload_timer = reload_time
	velocity = Vector2.ZERO  # останавливаемся для перезарядки
	# По желанию можно проиграть анимацию

func fire_shotgun():
	if not bullet_scene or current_ammo <= 0:
		return
	
	# Тратим один выстрел
	current_ammo -= 1
	fire_timer = fire_rate
	
	# Направление стрельбы — туда, куда смотрит враг (last_seen_position или rotation)
	var base_angle: float = rotation  # враг всегда повёрнут в сторону цели
	var spread_angle: float = deg_to_rad(15.0)  # разброс в радианах
	
	for i in range(pellets_per_shot):
		var bullet = bullet_scene.instantiate()
		get_parent().add_child(bullet)
		bullet.global_position = global_position
		
		# Случайное отклонение
		var angle_offset = randf_range(-spread_angle, spread_angle)
		var bullet_dir = Vector2.RIGHT.rotated(base_angle + angle_offset)
		
		if "direction" in bullet:
			bullet.direction = bullet_dir
		bullet.rotation = bullet_dir.angle()
	
	# Звук дробовика, если нужен: $ShotgunSound.play()
	# Если патроны кончились, перезарядка начнётся в _process_chase
	if current_ammo <= 0:
		start_reload()

# --- Патрульные методы ---
func _get_closest_point():
	var closestPoint: Vector2
	var minDistance: float = INF
	for index in path.curve.point_count:
		var currentPosition = path.curve.get_point_position(index)
		var distance = global_position.distance_to(currentPosition)
		if distance < minDistance:
			minDistance = distance
			closestPoint = currentPosition
	return closestPoint

func _get_next_point():
	var index = _get_current_point_index(next_patrol_point)
	index += 1
	if index >= path.curve.point_count:
		index = 0
	return path.curve.get_point_position(index)

func _get_current_point_index(point):
	for index in path.curve.point_count:
		if path.curve.get_point_position(index) == point:
			return index
	return 0
