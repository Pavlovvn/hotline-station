extends Node2D

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		Globalevents.finish_level(1)
		print("Это сообщение от testre")
