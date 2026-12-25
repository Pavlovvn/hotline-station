extends Node2D

@export var dialog_ui: Control   # ссылка на ваш узел DialogUI (перетащите в инспекторе)

# Словарь соответствия имён аватаров и текстур
var avatar_textures: Dictionary = {
	"Sanya": preload("res://sprites/awdadawawds.png"),
	"Petuh": preload("res://sprites/petuh.png")
}

# Убираем явный тип, чтобы можно было присваивать null
var current_dialog = null

func _ready():
	# Запускаем диалог при старте (или вызовите в нужный момент)
	start_dialog("res://scripts/dialog.json")

func start_dialog(json_path: String):
	var file = FileAccess.open(json_path, FileAccess.READ)
	if file == null:
		print("Не удалось открыть файл: ", json_path)
		return
	var json_text = file.get_as_text()
	file.close()
	var json_data = JSON.parse_string(json_text)
	if json_data == null:
		print("Ошибка парсинга JSON")
		return

	# Создаём словарь с необходимыми полями
	var dialog = {
		"active": true,
		"current": 0,
		"index": 0,
		"reload": 0.0,
		"line1": [],
		"line2": [],
		"avatar_names": []
	}

	# Заполняем из JSON
	for entry in json_data:
		var text = entry["text"]
		var lines = text.split("\n")   # разбиваем на две строки
		dialog["line1"].append(lines[0] if lines.size() > 0 else "")
		dialog["line2"].append(lines[1] if lines.size() > 1 else "")
		dialog["avatar_names"].append(entry["avatar"])

	current_dialog = dialog

	# Передаём словарь в отрисовщик
	dialog_ui.conversation = dialog

	# Устанавливаем спрайт первого персонажа
	var first_avatar = dialog["avatar_names"][0]
	dialog_ui.sprite = avatar_textures.get(first_avatar, null)

func _input(event):
	# Клик левой кнопкой мыши или пробел — следующая реплика
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		next_dialog_line()
	if event is InputEventKey and event.keycode == KEY_SPACE and event.pressed:
		next_dialog_line()

func next_dialog_line():
	if current_dialog == null or not current_dialog["active"]:
		return

	current_dialog["current"] += 1
	if current_dialog["current"] >= len(current_dialog["line1"]):
		# Диалог окончен
		current_dialog["active"] = false
		dialog_ui.conversation = null   # убираем телефон
		current_dialog = null
		return

	# Обновляем аватар
	var avatar_name = current_dialog["avatar_names"][current_dialog["current"]]
	var new_sprite = avatar_textures.get(avatar_name, null)
	if new_sprite:
		dialog_ui.sprite = new_sprite
	# Если нужна анимация спрайта, обновите index:
	# dialog_ui.index = 0
