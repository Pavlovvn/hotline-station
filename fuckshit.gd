extends RigidBody2D

@export var spring_stiffness: float = 8.0   # жёсткость пружины
@export var spring_damping: float = 1.5     # затухание

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	# Вычисляем возвращающий момент: -k * угол - damping * угловая_скорость
	var torque = -spring_stiffness * rotation - spring_damping * angular_velocity
	apply_torque(torque)
	
@export var push_impulse_multiplier: float = 2.0  # сила толчка

func _on_interaction_zone_body_entered(body: Node2D) -> void:
	print("Дверь коснулся: ", body.name)
	if not body.is_in_group("player"):
		return
	
	# Получаем скорость игрока (если это CharacterBody, используем velocity, если RigidBody – linear_velocity)
	var player_velocity: Vector2 = Vector2.ZERO
	if body is CharacterBody2D:
		player_velocity = body.velocity
	elif body is RigidBody2D:
		player_velocity = body.linear_velocity
	else:
		# Для других типов можно просто взять направление от двери к игроку
		var dir = (body.global_position - global_position).normalized()
		player_velocity = dir * 100.0  # примерная скорость
	
	# Точка контакта – позиция игрока в мире
	var contact_point = body.global_position
	# Прикладываем импульс в точке контакта
	var impulse = player_velocity * push_impulse_multiplier
	apply_impulse(impulse, contact_point - global_position)
