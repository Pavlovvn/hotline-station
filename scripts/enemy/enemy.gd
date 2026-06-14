extends RigidBody2D

@onready var anim_sprite = $AnimatedSprite2D
@onready var shoot_timer = $ShootTimer

var is_dead := false
var player: Node = null

func _ready():
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")
	anim_sprite.play("idle")
	# Включаем плавное торможение после отбрасывания
	linear_damp = 2.0
	gravity_scale = 0
	lock_rotation = true

func _process(delta):
	if not is_dead and player:
		# Поворачиваем спрайт в сторону игрока
		var direction = (player.global_position - global_position).normalized()
		anim_sprite.rotation = direction.angle()

func hit(push_direction: Vector2):
	if is_dead:
		return
	is_dead = true
	anim_sprite.play("dead_bullet")
	remove_from_group("enemies")
	set_collision_layer_value(1, false)
	# Отбрасываем врага в направлении пули
	apply_central_impulse(push_direction * 300.0)
	# Останавливаем таймер стрельбы
	#shoot_timer.stop()
	# Удаляем после завершения анимации
	await anim_sprite.animation_finished
	queue_free()

func shoot():
	if not player or is_dead:
		return
	var bullet_scene = preload("res://prefabs/player/bullet.tscn")
	var bullet = bullet_scene.instantiate()
	bullet.global_position = global_position   # можно добавить узел Muzzle у врага
	var shoot_dir = (player.global_position - global_position).normalized()
	bullet.setup(shoot_dir, self)   # shooter = враг
	# НЕ вызываем add_collision_exception_with, чтобы пуля врага ранила игрока
	get_tree().current_scene.add_child(bullet)

func _on_shoot_timer_timeout():
	shoot()
