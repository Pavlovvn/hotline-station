extends CanvasLayer # Или Control, если скрипт на самом меню

@onready var main_menu = $MainMenu
@onready var config_menu = $ConfigMenu

func _ready():
	# Обязательно для работы на паузе
	process_mode = Node.PROCESS_MODE_ALWAYS 
	
	# Изначально показываем главное меню, настройки скрываем
	main_menu.visible = true
	config_menu.visible = false

	# Подключаем сигналы кнопок (можно сделать это в коде, как здесь)
	$MainMenu/Config.pressed.connect(_on_config_pressed)
	$ConfigMenu/Back.pressed.connect(_on_back_pressed)

func _on_config_pressed():
	# Скрываем главное меню
	main_menu.visible = false
	# Показываем меню настроек
	config_menu.visible = true

func _on_back_pressed():
	# Скрываем меню настроек
	config_menu.visible = false
	# Возвращаем главное меню
	main_menu.visible = true
