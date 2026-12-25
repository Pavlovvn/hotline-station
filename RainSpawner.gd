extends Node2D

@export var rain_scene: PackedScene
@export var drops_per_burst: int = 3
@export var spawn_interval: float = 0.3

@onready var spawn_area: Area2D = $SpawnArea
# Необязательный узел — если его нет в сцене, будет null
@onready var exclude_area: Area2D = get_node_or_null("ExcludeArea") as Area2D

func _ready() -> void:
	if rain_scene == null:
		push_error("RainSpawner: не назначен rain_scene! Укажите RainSplash.tscn в инспекторе.")
		return
	if spawn_area == null:
		push_error("RainSpawner: не найден узел SpawnArea!")
		return

	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true
	timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(timer)

func _on_spawn_timer_timeout() -> void:
	for i in drops_per_burst:
		var pos: Vector2 = _get_random_point_in_area(spawn_area)
		if pos == Vector2.INF:
			continue
		# Проверяем зону-исключение, только если она есть
		if exclude_area != null and _is_point_in_area(pos, exclude_area):
			continue
		_spawn_drop(pos)

func _spawn_drop(pos: Vector2) -> void:
	if rain_scene == null:
		return
	var drop: AnimatedSprite2D = rain_scene.instantiate() as AnimatedSprite2D
	drop.global_position = pos
	add_child(drop)

func _get_random_point_in_area(area: Area2D) -> Vector2:
	if area == null:
		return Vector2.INF
	var shape_node := area.get_child(0) as CollisionShape2D
	if shape_node == null:
		return Vector2.INF
	var rect := shape_node.shape as RectangleShape2D
	if rect == null:
		return Vector2.INF
	var half: Vector2 = rect.extents
	var local_pos := Vector2(
		randf_range(-half.x, half.x),
		randf_range(-half.y, half.y)
	)
	return area.global_position + local_pos

func _is_point_in_area(point: Vector2, area: Area2D) -> bool:
	if area == null:
		return false
	var shape_node := area.get_child(0) as CollisionShape2D
	if shape_node == null:
		return false
	var rect := shape_node.shape as RectangleShape2D
	if rect == null:
		return false
	var local_point: Vector2 = point - area.global_position
	var half: Vector2 = rect.extents
	return abs(local_point.x) <= half.x and abs(local_point.y) <= half.y
