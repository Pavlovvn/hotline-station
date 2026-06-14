extends CharacterBody2D

@export var speed := 800.0

var direction := Vector2.RIGHT
var shooter: Node = null   # кто выпустил (игрок или враг)

func setup(shoot_dir: Vector2, shooter_node: Node):
	direction = shoot_dir.normalized()
	shooter = shooter_node
	rotation = direction.angle()
	velocity = direction * speed

func _ready():
	if velocity == Vector2.ZERO:
		velocity = direction * speed
	# Автоудаление через 2 секунды
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta):
	move_and_slide()
	
	for i in get_slide_collision_count():
		var collider = get_slide_collision(i).get_collider()
		
		# Попадание во врага (если стрелял игрок)
		if collider.is_in_group("enemies") and shooter and shooter.is_in_group("player"):
			if collider.has_method("hit"):
				collider.hit(direction)
			queue_free()
			return
		
		# Попадание в игрока (если стрелял враг)
		if collider.is_in_group("player") and shooter and shooter.is_in_group("enemy"):
			if collider.has_method("take_damage"):
				collider.take_damage()
			queue_free()
			return
		
		# Попадание в любой другой объект (стены, пол и т.п.)
		queue_free()
		return
