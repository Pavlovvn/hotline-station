extends Node

# ---- Сигналы ----
signal level_finished(level_number: String)  # можно передавать номер уровня
signal player_died

var level_state: int = 0

var player_weapon: String = "empty"
var hands_can_kill: bool = true
var kills_score: int = 0
var combo_score: int = 23000
var level_score: int = 25000
var level_time: float = 1.0
var level_rank: String = "S"
var completed_level_name: String = ""

var level_transitions: Dictionary = {
	"level_1": "res://level_2.tscn",
	"level_2": "res://scenes/level_3.tscn",
	"level_3": "res://scenes/level_4.tscn",
	# ... и так далее
	"boss_rush": ""   # если это финальный уровень, дальше сцен нет
}


# Структура: { номер_уровня : { "S" : { "score": мин.очки, "time": макс.время_сек }, ... } }
var rank_thresholds: Dictionary = {
	"level_1": {
		"S": { "score": 13000, "time": 0.0 },
		"A": { "score": 12000, "time": 90.0 },
		"B": { "score": 8000,  "time": 120.0 },
		"C": { "score": 4000,  "time": 180.0 },
		"D": { "score": 0,     "time": 9999.0 }
	},
	"level_2": {
		"S": { "score": 25000, "time": 90.0 },
		"A": { "score": 20000, "time": 130.0 },
		"B": { "score": 15000, "time": 170.0 },
		"C": { "score": 10000, "time": 210.0 },
		"D": { "score": 0,     "time": 9999.0 }
	},
	"boss_rush": {
		"S": { "score": 35000, "time": 120.0 },
		"A": { "score": 28000, "time": 160.0 },
		"B": { "score": 20000, "time": 200.0 },
		"C": { "score": 12000, "time": 240.0 },
		"D": { "score": 0,     "time": 9999.0 }
	}
}

var level_complete_sound: AudioStreamPlayer2D  # объявляем, но не используем $

func get_next_level_path(level_name: String) -> String:
	if level_transitions.has(level_name):
		return level_transitions[level_name]
	return ""
	
func calculate_rank(score: int, time: float, level_name: String) -> String:
	# Проверяем, есть ли для этого уровня запись в словаре порогов
	if not rank_thresholds.has(level_name):
		push_error("Нет порогов рангов для уровня: %s" % level_name)
		return "D"   # Fallback, если нет данных

	# Получаем все пороги для этого уровня
	var thresholds: Dictionary = rank_thresholds[level_name]

	# Перебираем ранги от лучшего к худшему.
	# Как только условия по очкам и времени выполнены, возвращаем этот ранг.
	for rank in ["S", "A", "B", "C", "D"]:
		var req: Dictionary = thresholds[rank]
		# req["score"] — минимальное количество очков для этого ранга
		# req["time"]  — максимальное допустимое время (в секундах)
		if score >= req["score"] and time <= req["time"]:
			return rank

	# Если ничего не подошло (теоретически не должно случиться, если D определён),
	# возвращаем самый низкий ранг
	return "D"
	
func _ready():
	# Создаём AudioStreamPlayer программно
	level_complete_sound = AudioStreamPlayer2D.new()
	add_child(level_complete_sound)
	# Укажите правильный путь к вашему звуковому файлу
	var sound_path = "res://sprites/sndLevelComplete.wav"  # измените на свой путь
	level_complete_sound.stream = load(sound_path)

func finish_level(level: String) -> void:
	var total_score = kills_score + combo_score
	level_rank = calculate_rank(total_score, level_time, level)
	level_state = 1
	level_finished.emit(level)  # испускаем сигнал
	level_complete_sound.play()
	print("Это сообщение от globalevents")
	
func get_out():
	var complete_scene = load("res://score_screen.tscn").instantiate()
	get_tree().root.add_child(complete_scene)
	
