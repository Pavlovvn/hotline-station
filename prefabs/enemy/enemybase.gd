extends CharacterBody2D

@export var patrol_speed: float = 100.0
@export var lose_sight_time: float = 3.0
@export var chase_speed: float = 100.0
@export var max_health: int = 2
@export var waypoints_parent: NodePath
var health: int
var is_knocked_out: bool = false
var knockback_velocity = Vector2.ZERO
var is_dead: bool = false
var knockback_timer = 0.0
var dead_stopped: bool = false
var is_being_executed: bool = false
@export var knockback_force = 400.0
@export var knockback_duration = 0.2
@export var knockback_decay = 8.0
var min_knockback_speed = 10.0
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var vision_area: Area2D = $Vision
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

enum State { PATROL, CHASE, EXECUTED_PROCESS }
var current_state: State = State.PATROL
var last_known_player_pos: Vector2
var player_in_sight: bool = false
var lose_timer: float = 0.0
var patrol_points: Array = []
var current_patrol_index: int = 0

func _ready():
	health = max_health
	add_to_group("enemy")
	
	if waypoints_parent:
		var parent = get_node(waypoints_parent)
		if parent:
			for child in parent.get_children():
				if child is Node2D:
					patrol_points.append(child.global_position)
					
			if patrol_points.size() > 0:
				global_position = patrol_points[0]
				current_patrol_index = 1 % patrol_points.size()

func _physics_process(delta):
	if is_dead:
		if knockback_velocity.length() > min_knockback_speed:
			velocity = knockback_velocity
			move_and_slide()
			
			knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_decay * delta)
			velocity = Vector2.ZERO
		else:
			velocity = Vector2.ZERO
			knockback_velocity = Vector2.ZERO
		return
	if current_state == State.EXECUTED_PROCESS:
		velocity = Vector2.ZERO
		move_and_slide()
		return
		
	if patrol_points.size() < 2:
		return
		
	var target = patrol_points[current_patrol_index]
	var direction = (target - global_position).normalized()
	var distance = global_position.distance_to(target)
	
	if distance < 5.0:
		global_position = target
		current_patrol_index = (current_patrol_index + 1) % patrol_points.size()
	else:
		velocity = direction * patrol_speed
		move_and_slide()
		
		if direction != Vector2.ZERO:
			animated_sprite.rotation = direction.angle()
		
		
func start_execution():
	if not is_knocked_out or is_dead:
		return
	is_being_executed = true
	velocity = Vector2.ZERO
	current_state = State.EXECUTED_PROCESS
	# Не скрываем спрайт, а проигрываем анимацию получения ударов
	animated_sprite.flip_h = true
	animated_sprite.play("being_executed")
	collision_shape.disabled = true  # чтобы игрок не сталкивался с телом врага
	# Можно также убрать из групп, чтобы не мешать (опционально)
	
# Вызывается при попадании пули
func take_damage(amount: int, bullet_type: String, source_position: Vector2 = Vector2.ZERO):
	if is_dead or is_knocked_out:
		return
	
	health -= amount
	if health <= 0:
		die(bullet_type, source_position)
	else:
		# можно добавить анимацию получения урона
		knock_out()

# Перевод в нокаут (например, от удара без оружия)
func knock_out():
	if is_dead or is_knocked_out:
		return
	is_knocked_out = true
	# Останавливаем движение, отключаем коллизию (чтобы игрок мог пройти сквозь?)
	#set_physics_process(false)
	#collision_shape.disabled = true
	# Проигрываем анимацию нокаута (если есть)
	#if animated_sprite.sprite_frames.has_animation("knockout"):
	animated_sprite.play("knockout")
	#else:
		# Запасной вариант: просто меняем цвет или текстуру
		#modulate = Color(0.5, 0.5, 0.5)

# Добивание (вызывается игроком)
func finish_kill():
	if not is_knocked_out or is_dead:
		return
	die("finisher")  # можно передать специальный тип добивания

func finish_execution(kill: bool = true):
	if kill:
		die("finisher")   # убиваем врага
	else:
		# Если добивание отменено (игрок умер), возвращаем врага в нокаут
		is_being_executed = false
		animated_sprite.visible = true
		collision_shape.disabled = false
		# Можно перезапустить анимацию нокаута
		animated_sprite.play("knockout")
# Смерть с выбором анимации в зависимости от типа пули
func die(bullet_type: String, source_pos: Vector2 = Vector2.ZERO):
	if is_dead:
		return
	is_dead = true
	is_knocked_out = false
	# Отключаем физику и коллизию
	#set_physics_process(false)
	#collision_shape.disabled = true
	collision_layer = 0
	collision_mask = 1 | 4
	# Воспроизводим анимацию смерти
	play_death_animation(bullet_type)
	
	if bullet_type == "finisher":
		knockback_velocity = Vector2.ZERO
		return
	
	var dir_to_source = Vector2.ZERO
	if source_pos != Vector2.ZERO:
		dir_to_source = (source_pos - global_position).normalized()
	else:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			dir_to_source = (player.global_position - global_position).normalized()
	if dir_to_source == Vector2.ZERO:
		dir_to_source = Vector2.RIGHT
		
		
	var dir = Vector2.ZERO
	if source_pos != Vector2.ZERO:
		dir = (global_position - source_pos).normalized()
	else:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			dir = (global_position - player.global_position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.UP
		
	knockback_velocity = dir * knockback_force
	animated_sprite.rotation = dir_to_source.angle() + PI


# Переопределяется в наследниках
func play_death_animation(bullet_type: String):
	var anim_name: String
	match bullet_type:
		"pistol":
			var random_index = randi() % 6 + 1  # число от 1 до 5
			anim_name = "death_pistol" + str(random_index)
		"shotgun":
			var random_index = randi() % 7 + 1  # например, от 1 до 3
			anim_name = "death_shotgun" + str(random_index)
		"melee_kill":
			anim_name = "death_melee1"
		"finisher":
			anim_name = "death_finisher"
		_:
			anim_name = "death"
	
	if animated_sprite.sprite_frames.has_animation(anim_name):
		animated_sprite.play(anim_name)
	else:
		# запасной вариант, если анимация не найдена
		animated_sprite.play("death")
