extends Node2D

var elapsed_time: float = 0.0

func _process(delta):
	# Если игра не на паузе – время идёт
	if not get_tree().paused:
		elapsed_time += delta
		
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		Globalevents.kills_score = 20000   # эти переменные хранятся в уровне
		Globalevents.combo_score = 13000
		Globalevents.level_time = elapsed_time
		Globalevents.finish_level("level_1")
		print("Это сообщение от testre")
