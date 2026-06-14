extends CharacterBody2D

@export var max_health: int = 2
var health: int
var is_knocked_out: bool = false
var is_dead: bool = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready():
	health = max_health

# Вызывается при попадании пули
func take_damage(amount: int, bullet_type: String):
	if is_dead or is_knocked_out:
		return
	
	health -= amount
	if health <= 0:
		die(bullet_type)
	else:
		# можно добавить анимацию получения урона
		pass

# Перевод в нокаут (например, от удара без оружия)
func knock_out():
	if is_dead or is_knocked_out:
		return
	is_knocked_out = true
	# Останавливаем движение, отключаем коллизию (чтобы игрок мог пройти сквозь?)
	set_physics_process(false)
	collision_shape.disabled = true
	# Проигрываем анимацию нокаута (если есть)
	if animated_sprite.sprite_frames.has_animation("knockout"):
		animated_sprite.play("knockout")
	else:
		# Запасной вариант: просто меняем цвет или текстуру
		modulate = Color(0.5, 0.5, 0.5)

# Добивание (вызывается игроком)
func finish_kill():
	if not is_knocked_out or is_dead:
		return
	die("finisher")  # можно передать специальный тип добивания

# Смерть с выбором анимации в зависимости от типа пули
func die(bullet_type: String):
	if is_dead:
		return
	is_dead = true
	is_knocked_out = false
	# Отключаем физику и коллизию
	set_physics_process(false)
	collision_shape.disabled = true
	# Воспроизводим анимацию смерти
	play_death_animation(bullet_type)
	# Через некоторое время удаляем объект (сигнал от анимации)
	await get_tree().create_timer(1.0).timeout  # или по сигналу AnimationPlayer
	queue_free()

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
		_:
			anim_name = "death"
	
	if animated_sprite.sprite_frames.has_animation(anim_name):
		animated_sprite.play(anim_name)
	else:
		# запасной вариант, если анимация не найдена
		animated_sprite.play("death")
