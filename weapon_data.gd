# res://data/weapon_data.gd
class_name WeaponData
extends Resource

@export var weapon_name: String = "Unnamed"
@export var damage: int = 10
@export var icon: Texture2D
@export var cooldown: float = 0.5
@export var effect_scene: PackedScene

@export_group("Character visuals")
## Набор анимаций, когда персонаж держит это оружие.
## Ожидаемые имена: idle, walk, attack (для melee) / shoot (для ranged),
## knockout, death, death_*. Если какой-то нет — используется что угодно.
@export var character_sprite_frames: SpriteFrames

@export_group("Dropped weapon")
## Спрайт оружия, лежащего на земле.
@export var pickup_texture: Texture2D
## Кастомная сцена пикапа. Если null — используется weapon_pickup.tscn по умолчанию.
@export var pickup_scene: PackedScene
