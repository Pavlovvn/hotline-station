# res://components/ranged_weapon_component.gd
class_name RangedWeaponComponent
extends WeaponComponent
## Компонент дальнего боя. Спавнит пули согласно RangedWeaponData.
##
## Убедитесь, что в сцене врага/игрока есть узел с этим скриптом,
## и что weapon_data — это .tres с RangedWeaponData.

## Откуда спавнятся пули. Если не указан — используется позиция компонента.
@export var bullet_spawn_point: Node2D

## Слой, который пули не должны задевать (например, сам владелец).
## По умолчанию исключается владелец компонента.
var _ammo_in_magazine: int = 0

func _ready() -> void:
	super._ready()
	if weapon_data == null:
		push_warning("RangedWeaponComponent: weapon_data не назначен.")
		return
	if not (weapon_data is RangedWeaponData):
		push_error("RangedWeaponComponent требует RangedWeaponData, а получен %s"
			% weapon_data.get_class())
		return
	_ammo_in_magazine = (weapon_data as RangedWeaponData).magazine_size

func try_shoot(aim_direction: Vector2) -> bool:
	if weapon_data == null:
		return false

	var data: RangedWeaponData = weapon_data

	if not is_ready_to_use():
		return false

	if _ammo_in_magazine <= 0:
		print("[RangedWeaponComponent] Патроны закончились: %s" % data.weapon_name)
		return false

	_ammo_in_magazine -= 1
	_start_cooldown()

	for i in data.bullets_per_shot:
		_spawn_bullet(aim_direction, data)

	return true

func try_use(aim_direction: Vector2) -> bool:
	return try_shoot(aim_direction)

func _spawn_bullet(aim_direction: Vector2, data: RangedWeaponData) -> void:
	if data.effect_scene == null:
		push_error("RangedWeaponComponent: у %s не задана effect_scene (сцена пули)."
			% data.weapon_name)
		return

	var spread_rad: float = deg_to_rad(data.spread_degrees)
	var dir: Vector2 = aim_direction.rotated(randf_range(-spread_rad, spread_rad))

	var origin: Vector2 = bullet_spawn_point.global_position if bullet_spawn_point else global_position

	var bullet := data.effect_scene.instantiate()
	# Ожидается, что у пули есть свойства direction и damage.
	# Если у вашей сцены пули другие имена — поправьте здесь.
	if "direction" in bullet:
		bullet.direction = dir
	else:
		push_warning("Пуля не имеет свойства 'direction'.")
	if "damage" in bullet:
		bullet.damage = data.damage
	else:
		push_warning("Пуля не имеет свойства 'damage'.")

	# Позиция и владелец
	bullet.global_position = origin
	# Если у пули есть метод set_owner / свойство shooter — можно передать владельца
	if "shooter" in bullet:
		bullet.shooter = get_parent()

	get_tree().current_scene.add_child(bullet)

## Перезарядка (на будущее). Вызывайте когда угодно — просто сбрасывает магазин.
func reload() -> void:
	if weapon_data is RangedWeaponData:
		_ammo_in_magazine = (weapon_data as RangedWeaponData).magazine_size

## Для отладки / UI.
func get_ammo() -> int:
	return _ammo_in_magazine
