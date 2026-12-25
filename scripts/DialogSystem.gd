extends CanvasLayer

@onready var avatar_sprite = $Panel/Avatar
@onready var dialog_label = $Panel/DialogText
@onready var anim_player = $AnimationPlayer   # если есть
@onready var anim_player2 = $AnimationPlayer2
@onready var anim_player3 = $AnimationPlayer3
@export var light_loshad: PointLight2D
@export var light_petuh: PointLight2D
@export var light_owl: PointLight2D

var avatar_lights: Dictionary = {}
var dialog_data: Array = []
var current_line: int = 0
var is_active: bool = false
var current_json_path: String = ""

# Сигнал для движения камеры (если используется)
signal camera_move_requested(marker_name: String)

func _ready():
	hide()
	avatar_lights = {
		"Loshad": light_loshad,
		"Petuh": light_petuh,
		"Owl": light_owl
	}
	# Не загружаем JSON автоматически

# --- Загрузка JSON по пути ---
func load_dialog_from_json(path: String) -> bool:
	if not FileAccess.file_exists(path):
		print("Ошибка: файл диалога не найден: ", path)
		return false
	
	var file = FileAccess.open(path, FileAccess.READ)
	var content = file.get_as_text()
	var json = JSON.new()
	var parse_result = json.parse(content)
	if parse_result == OK:
		dialog_data = json.data
		if typeof(dialog_data) != TYPE_ARRAY:
			print("Ошибка: JSON должен содержать массив!")
			dialog_data = []
			return false
		current_json_path = path
		print("Загружен диалог: ", path)
		return true
	else:
		print("Ошибка парсинга JSON: ", json.get_error_message())
		return false

# --- Автоматическое определение JSON по имени текущей сцены ---
func load_dialog_for_current_scene() -> bool:
	var scene_name = get_current_scene_name()
	if scene_name.is_empty():
		print("Не удалось определить имя сцены")
		return false
	
	var json_path = "res://dialogs/" + scene_name.to_lower() + ".json"
	return load_dialog_from_json(json_path)

func get_current_scene_name() -> String:
	var current_scene = get_tree().current_scene
	if not current_scene:
		return ""
	var scene_name = current_scene.name
	# Очищаем суффикс "@..." если сцена инстанциирована
	if scene_name.contains("@"):
		scene_name = scene_name.split("@")[0]
	return scene_name

# --- ГЛАВНЫЙ МЕТОД ЗАПУСКА ДИАЛОГА ---
# Параметр json_id может быть:
#   - полным путём (res://dialogs/my.json)
#   - именем файла без расширения (например, "intro" → загрузит res://dialogs/intro.json)
#   - пустой строкой или null → автоопределение по текущей сцене
func start_dialog(json_id = null) -> void:
	var success = false
	
	if json_id == null or json_id == "":
		# Автоопределение
		success = load_dialog_for_current_scene()
	else:
		# Если передан путь, содержащий "res://" или абсолютный путь
		if json_id.contains("res://") or json_id.contains("/"):
			success = load_dialog_from_json(json_id)
		else:
			# Считаем, что это просто имя файла (без расширения)
			var path = "res://dialogs/" + json_id + ".json"
			success = load_dialog_from_json(path)
	
	if not success:
		print("Не удалось загрузить диалог. Запуск отменён.")
		return
	
	if dialog_data.is_empty():
		print("Нет данных для диалога")
		return
	
	current_line = 0
	is_active = true
	show()
	
	# Воспроизведение анимации появления (если есть)
	if anim_player and anim_player.has_animation("show"):
		update_dialog_line()
		anim_player2.play("avatar")
		anim_player.play("show")
		anim_player3.play("text")
		await anim_player.animation_finished
	
	#update_dialog_line()

# --- Обновление текущей строки ---
func update_dialog_line():
	if current_line >= dialog_data.size():
		end_dialog()
		return
	
	var line = dialog_data[current_line]
	var avatar_name = line.get("avatar", "")
	var text = line.get("text", "")
	var camera_marker = line.get("camera_marker", "")
	
	dialog_label.text = text
	
	# Переключение аватара (AnimatedSprite2D)
	if avatar_sprite is AnimatedSprite2D:
		if avatar_sprite.sprite_frames.has_animation(avatar_name):
			avatar_sprite.play(avatar_name)
		else:
			avatar_sprite.stop()
	# ... если используется Sprite2D, то меняем текстуру
	
	for light in avatar_lights.values():
		if light:
			light.enabled = false
			
	if avatar_name in avatar_lights and avatar_lights[avatar_name]:
		avatar_lights[avatar_name].enabled = true
		
	# Движение камеры, если указан маркер
	if camera_marker != "":
		camera_move_requested.emit(camera_marker)

# --- Переход к следующей строке ---
func next_line():
	if not is_active:
		return
	current_line += 1
	update_dialog_line()

# --- Завершение диалога ---
func end_dialog():
	is_active = false
	if anim_player and anim_player.has_animation("show"):
		anim_player.play_backwards("show")
		await anim_player.animation_finished
	hide()
	dialog_data = []  # очищаем данные (опционально)

# --- Обработка ввода ---
func _input(event):
	if not is_active:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select"):
		next_line()
