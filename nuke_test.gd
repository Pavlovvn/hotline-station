# level_hotline_station.gd
extends Node2D

@export var player_path: NodePath = ^"Player"

@onready var player: CharacterBody2D = get_node_or_null(player_path)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_try_trigger()

func _try_trigger() -> void:
	if player == null:
		push_warning("Player не найден по пути: %s" % player_path)
		return
	if not player.has_method("start_cinematic"):
		push_warning("У Player нет метода start_cinematic()")
		return
	player.start_cinematic()
