extends CharacterBody2D

@export var speed := 300.0
@export var current_weapon := 2   # для проверки, что оружие 2
@onready var anim_player = $Sprite2D
@onready var muzzle = $Muzzle

var health := 100

func _ready():
	add_to_group("player")

func _physics_process(delta):
	# Поворот в сторону мыши
	look_at(get_global_mouse_position())
	
	# Движение WASD
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * speed
	move_and_slide()
	
	if input_dir != Vector2.ZERO:
		if anim_player.animation != "walk_unarmed":
			anim_player.play("walk_unarmed")
	else:
		if anim_player.animation != "idle":
			anim_player.play("idle")
	# Стрельба
	if Input.is_action_just_pressed("shoot") and current_weapon == 2:
		shoot()

func shoot():
	var bullet_scene = preload("res://prefabs/player/bullet.tscn")
	var bullet = bullet_scene.instantiate()
	bullet.global_position = muzzle.global_position
	bullet.setup(Vector2.RIGHT.rotated(rotation), self)   # shooter = игрок
	bullet.add_collision_exception_with(self)   # пуля не толкает игрока
	get_tree().current_scene.add_child(bullet)

func take_damage(amount: int = 10):
	health -= amount
	print("Player HP: ", health)
	if health <= 0:
		die()

func die():
	print("Player died")
	queue_free()
