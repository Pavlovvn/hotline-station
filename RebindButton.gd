extends Button

@export var action_name : String = "attack" # Выберите "attack", "kill" и т.д. в инспекторе

var is_waiting_for_input : bool = false

func _ready():
	# Обязательно для работы на паузе!
	process_mode = Node.PROCESS_MODE_ALWAYS 
	
	# Обновляем текст при запуске игры
	update_button_text()
	
	# Подключаем сигнал нажатия
	pressed.connect(_on_pressed)

func _on_pressed():
	is_waiting_for_input = true
	# Меняем текст кнопки на просьбу нажать клавишу
	text = "Нажмите любую клавишу..." 
	set_process_input(true) # Включаем обработку ввода

func _input(event):
	if not is_waiting_for_input:
		return
	
	# Игнорируем просто движение мыши, ждем именно клик или клавишу
	if event is InputEventMouseMotion:
		return
		
	# Принимаем новое нажатие
	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, event)
	
	is_waiting_for_input = false
	set_process_input(false)
	
	# Возвращаем текст кнопки в нормальный вид с новой клавишей
	update_button_text()
	
	# Не даем событию пройти дальше (чтобы случайно не нажалась другая кнопка)
	get_viewport().set_input_as_handled()

func update_button_text():
	var events = InputMap.action_get_events(action_name)
	var key_text = "None"
	
	if events.size() > 0:
		# Получаем полное название клавиши
		key_text = events[0].as_text() 
		
		# (Опционально) Сокращаем названия для красоты, как в Hotline Miami
		match key_text:
			"Left Mouse Button": key_text = "ЛКМ"
			"Right Mouse Button": key_text = "ПКМ"
			"Middle Mouse Button": key_text = "СКМ"
			"Space": key_text = "ПРОБЕЛ"
			"Shift": key_text = "SHIFT"

	# Ставим текст: "ATTACK: ЛКМ" или "ATTACK: Space" и т.д.
	# action_name.to_upper() превращает "attack" в "ATTACK"
	text = "%s: %s" % [action_name.to_upper(), key_text]
