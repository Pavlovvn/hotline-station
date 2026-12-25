# res://data/melee_weapon_data.gd
class_name MeleeWeaponData
extends WeaponData

## Дальность удара в пикселях.
@export var range: float = 48.0

## Угол дуги удара в градусах (360 = круговой удар).
@export var arc_degrees: float = 90.0

## Отбрасывание цели.
@export var knockback: float = 200.0

## Сколько целей может поразить за один удар (0 = без ограничений).
@export var max_targets: int = 1
