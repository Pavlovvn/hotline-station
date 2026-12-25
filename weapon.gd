# res://pickups/weapon_pickup.gd
class_name WeaponPickup
extends Area2D

## Данные оружия, которое лежит в этом предмете.
@export var weapon_data: WeaponData

## Внешний "триггер": можно ли сейчас подобрать. Меняйте его извне,
## если предмет изначально заблокирован (например, "сначала убей охрану").
@export var can_be_picked_up: bool = true

## Показывать подсказку "ПКМ — подобрать" когда игрок рядом.
@export var show_hint: bool = true

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _hint: Label = get_node_or_null("HintLabel")

var _player_in_range: bool = false

func _ready() -> void:
	if weapon_data == null:
		push_error("WeaponPickup: weapon_data не назначен.")
		return
	if _sprite and weapon_data.pickup_texture:
		_sprite.texture = weapon_data.pickup_texture
	if _hint:
		_hint.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		_update_hint()

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		_update_hint()

func _update_hint() -> void:
	if _hint:
		_hint.visible = show_hint and _player_in_range and can_be_picked_up

func _unhandled_input(event: InputEvent) -> void:
	if not _player_in_range or not can_be_picked_up:
		return
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_RIGHT:
		_try_pick_up()
		get_viewport().set_input_as_handled()

func _try_pick_up() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if not player.has_method("equip_weapon"):
		push_warning("WeaponPickup: у игрока нет метода equip_weapon().")
		return
	player.equip_weapon(weapon_data)
	queue_free()

## Публичный API для триггеров.
func set_pickup_enabled(enabled: bool) -> void:
	can_be_picked_up = enabled
	_update_hint()

## Создать пикап в мире (используется при выпадении из врага).
static func spawn(weapon: WeaponData, world_position: Vector2, parent: Node) -> WeaponPickup:
	var scene_path := "res://pickups/weapon_pickup.tscn"
	var scene: PackedScene
	if weapon.pickup_scene:
		scene = weapon.pickup_scene
	else:
		scene = load(scene_path)
	var pickup := scene.instantiate() as WeaponPickup
	pickup.weapon_data = weapon
	pickup.global_position = world_position
	parent.add_child(pickup)
	return pickup
