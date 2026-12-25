# res://components/melee_weapon_component.gd
class_name MeleeWeaponComponent
extends WeaponComponent
## Компонент ближнего боя. Наносит урон целям в дуге перед владельцем.
##
## Убедитесь, что в сцене врага/игрока есть узел с этим скриптом,
## и что weapon_data — это .tres с MeleeWeaponData.

## Маска коллизий целей, которых можно ударить (по умолчанию слой 2 — враги/игрок).
@export_flags_2d_physics var target_collision_mask: int = 2

func try_attack(aim_direction: Vector2) -> bool:
	if weapon_data == null or not (weapon_data is MeleeWeaponData):
		return false
	if not is_ready_to_use():
		return false

	var data: MeleeWeaponData = weapon_data
	_start_cooldown()

	var hits: Array = _find_targets(aim_direction, data)
	for target in hits:
		if target.has_method("take_damage"):
			target.take_damage(data.damage, "melee_kill", global_position)
		if target.has_method("apply_knockback"):
			target.apply_knockback(aim_direction * data.knockback)

	return true

func try_use(aim_direction: Vector2) -> bool:
	return try_attack(aim_direction)

func _find_targets(aim_direction: Vector2, data: MeleeWeaponData) -> Array:
	var results: Array = []
	var space := get_world_2d().direct_space_state

	# Круг вокруг владельца радиусом range
	var shape := CircleShape2D.new()
	shape.radius = data.range

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, global_position)
	query.collision_mask = target_collision_mask
	query.exclude = [get_parent().get_rid()] if get_parent() is CollisionObject2D else []

	var half_arc: float = deg_to_rad(data.arc_degrees * 0.5)
	var aim_norm: Vector2 = aim_direction.normalized() if aim_direction != Vector2.ZERO else Vector2.RIGHT

	for hit in space.intersect_shape(query):
		var collider = hit.collider
		if collider == null or collider == get_parent():
			continue
		var to_target: Vector2 = (collider.global_position - global_position).normalized()
		if to_target == Vector2.ZERO:
			# Цель прямо в центре — считаем попаданием
			results.append(collider)
		elif aim_norm.angle_to(to_target) <= half_arc:
			results.append(collider)

		if data.max_targets > 0 and results.size() >= data.max_targets:
			break

	return results
