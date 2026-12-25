# res://data/ranged_weapon_data.gd
class_name RangedWeaponData
extends WeaponData

## Количество пуль за один выстрел (дробовик = 5, м16 = 1).
@export var bullets_per_shot: int = 1

## Патронов в магазине (дробовик = 6, м16 = 20).
@export var magazine_size: int = 10

## Разброс в градусах.
@export var spread_degrees: float = 0.0
