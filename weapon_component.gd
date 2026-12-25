# res://components/weapon_component.gd
class_name WeaponComponent
extends Node2D
## Базовый компонент оружия. Отвечает за общий кулдаун и хранит WeaponData.
## Наследники: RangedWeaponComponent, MeleeWeaponComponent.
##
## Не используйте этот класс напрямую — он абстрактный.

## Данные оружия. Должен быть назначен в инспекторе.
## Тип: RangedWeaponData или MeleeWeaponData (оба наследуют WeaponData).
@export var weapon_data: WeaponData

var _cooldown_timer: float = 0.0

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta

## Готово ли оружие к применению (кулдаун прошёл).
func is_ready_to_use() -> bool:
	return _cooldown_timer <= 0.0

## Запустить кулдаун. Вызывается после успешного выстрела/удара.
func _start_cooldown() -> void:
	_cooldown_timer = weapon_data.cooldown if weapon_data else 0.0

## Универсальный метод: «применить оружие в направлении aim».
## Переопределяется в наследниках. Возвращает true, если применение удалось.
##
## Благодаря этому методу и игрок, и враг могут использовать ЛЮБОЕ оружие
## (и дальнее, и ближнее) без ветвлений в коде.
func try_use(_aim_direction: Vector2) -> bool:
	push_error("WeaponComponent.try_use() должен быть переопределён в наследнике.")
	return false
