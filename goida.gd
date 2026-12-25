extends Node2D

# В главной сцене (например, Game.tscn) добавьте дочернюю сцену Dialog.tscn
@onready var camera = $Camera2D
@onready var dialog_system = $DialogSystem

func _ready():
	dialog_system.camera_move_requested.connect(_move_camera_to_marker)
	await get_tree().create_timer(1.0).timeout

func start_dialog():
	dialog_system.start_dialog("res://scripts/dialog_beggining.json")
	
func _move_camera_to_marker(marker_name: String):
	# Ищем маркер в текущей сцене (можно задать конкретный путь, например $Markers)
	var marker = get_node("" + marker_name)  # или find_child(marker_name)
	if marker:
		var tween = create_tween()
		tween.tween_property(camera, "global_position", marker.global_position, 0.5)
