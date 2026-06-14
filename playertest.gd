extends CharacterBody2D

@export var speed := 300.0

func _ready():
	add_to_group("player")
	
func _physics_process(delta):
	# Поворот в сторону мыши
	look_at(get_global_mouse_position())
	
	# Движение WASD
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * speed
	move_and_slide()
	
	#if input_dir != Vector2.ZERO:
	#	if anim_player.animation != "walk_unarmed":
	#		anim_player.play("walk_unarmed")
	#else:
	#	if anim_player.animation != "idle":
	#		anim_player.play("idle")
	# Стрельба
	#if Input.is_action_just_pressed("shoot") and current_weapon == 2:
	#	shoot()
