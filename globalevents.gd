extends Node

# ---- Сигналы ----
signal level_finished(level_number: int)  # можно передавать номер уровня
signal player_died

var level_state: int = 0

var level_complete_sound: AudioStreamPlayer2D  # объявляем, но не используем $

func _ready():
	# Создаём AudioStreamPlayer программно
	level_complete_sound = AudioStreamPlayer2D.new()
	add_child(level_complete_sound)
	# Укажите правильный путь к вашему звуковому файлу
	var sound_path = "res://sprites/sndLevelComplete.wav"  # измените на свой путь
	level_complete_sound.stream = load(sound_path)

func finish_level(level: int) -> void:
	level_state = 1
	level_finished.emit(level)  # испускаем сигнал
	level_complete_sound.play()
	print("Это сообщение от globalevents")
