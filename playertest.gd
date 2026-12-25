extends CharacterBody2D
enum PlayerState { NORMAL, EXECUTING, DEAD }
var current_state: PlayerState = PlayerState.NORMAL
@export var speed := 300.0
var current_weapon = 0
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var execution_target: CharacterBody2D = null
@onready var hitbox: Area2D = $Hitbox
@onready var hitbox_collision: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var audio_player = $AudioStreamPlayer2D
@onready var audio_player2 = $AudioStreamPlayer2D2
var execution_start_pos: Vector2 = Vector2.ZERO 
var rhits = 0
func _ready():
	add_to_group("player")
	hitbox.monitoring = false
	
	animated_sprite.frame_changed.connect(_on_frame_changed)
	animated_sprite.connect("animation_finished", Callable(self, "_on_animation_finished"))
	
func _unhandled_input(event):
	if event.is_action_pressed("kill") and current_state == PlayerState.NORMAL:
		try_start_execution()
		
func _on_frame_changed():
	if animated_sprite.frame == 0 and rhits <= 2:
		rhits += 1
		audio_player.play()
		if rhits == 3:
			_on_animation_finished("execution")
			audio_player.stream = preload("res://sprites/sndHit.wav")
			audio_player.play()
			audio_player2.play()
			#execution_target.finish_execution(true)
			animated_sprite.stop()
			animated_sprite.play("default")
			
			
func try_start_execution():
	var enemies = get_tree().get_nodes_in_group("enemy")
	var nearest_enemy = null
	var nearest_dist = 60.0  # радиус действия, например 60 пикселей
	
	for enemy in enemies:
		if enemy.is_knocked_out and not enemy.is_being_executed and not enemy.is_dead:
			var dist = global_position.distance_to(enemy.global_position)
			if dist < nearest_dist:
				nearest_enemy = enemy
				nearest_dist = dist
				
	if nearest_enemy:
		start_execution(nearest_enemy)
		
func start_execution(enemy):
	current_state = PlayerState.EXECUTING
	execution_target = enemy
	execution_start_pos = global_position
	
	global_position = enemy.global_position
	
	enemy.start_execution()
	
	# Запускаем анимацию игрока "execution"
	# Убедитесь, что у игрока есть AnimationPlayer с анимацией "execution"
	# Если AnimationPlayer не назначен, добавьте @onready var anim_player: AnimationPlayer = $AnimationPlayer
	animated_sprite.play("execution")
	
func _physics_process(delta):
	# Поворот в сторону мыши
	if current_state == PlayerState.DEAD:
		return
		
	if current_state == PlayerState.EXECUTING:
		return
	look_at(get_global_mouse_position())
	
	# Движение WASD
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * speed
	move_and_slide()
	if Input.is_action_just_pressed("shoot") and Globalevents.player_weapon == "empty" and Globalevents.hands_can_kill == true:
		attack_hand()
	#if input_dir != Vector2.ZERO:
	#	if anim_player.animation != "walk_unarmed":
	#		anim_player.play("walk_unarmed")
	#else:
	#	if anim_player.animation != "idle":
	#		anim_player.play("idle")
	# Стрельба
	#if Input.is_action_just_pressed("shoot") and current_weapon == 2:
	#	shoot()
func attack_hand():
	var space = get_world_2d().direct_space_state
	var circle = CircleShape2D.new()
	circle.radius = 60  # такой же радиус, как у вашего хитбокса

	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0, global_position) # от игрока
	# Маска: укажите слой врагов. Если враги на слое 1 → 1, на слое 2 → 2, на слое 3 → 4 и т.д.
	# Чтобы "увидеть всё", можно поставить query.collision_mask = 2147483647 (все слои)
	query.collision_mask = 1   # <--- ПОДСТАВЬТЕ СВОЙ СЛОЙ

	var results = space.intersect_shape(query)
	print("Всего объектов в радиусе: ", results.size())
	for r in results:
		var body = r.collider
		#print("Найден: ", body.name, " слой: ", body.collision_layer, " группа enemy: ", body.is_in_group("enemy"))
		if body.is_in_group("enemy"):
			print("тест")
			body.knock_out() #"melee_kill", global_position

func _on_animation_finished(anim_name):
	if anim_name == "execution" and current_state == PlayerState.EXECUTING:
		if execution_target:
			execution_target.finish_execution(true)
			execution_target = null
			current_state = PlayerState.NORMAL

func die(damage_direction: Vector2 = Vector2.ZERO):
	if current_state == PlayerState.DEAD:
		return
		
	if current_state == PlayerState.EXECUTING and execution_target:
		execution_target.finish_execution(false)
		execution_target = null
		
	current_state = PlayerState.DEAD
	
	if damage_direction != Vector2.ZERO:
		animated_sprite.rotation = damage_direction.angle()
		
	set_physics_process(false)
