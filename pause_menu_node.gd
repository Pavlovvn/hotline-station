extends Node

@onready var pause_menu = $PauseLayer
@onready var vhs_effect = $PauseLayer/ColorRect

var is_paused = false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
func _unhandled_input(event):
	# Действие "ui_cancel" по умолчанию привязано к клавише Escape
	if event.is_action_pressed("ui_cancel"):
		if is_paused:
			toggle_unpause()
		else:
			toggle_pause()

func toggle_pause():
	is_paused = true
	
	# 1. Замораживаем весь мир
	get_tree().paused = true
	
	# 2. Музыка (закомментирована)
	#music_player.stream_paused = true
	
	# 3. Включаем меню и VHS
	pause_menu.visible = true
	vhs_effect.visible = true

func toggle_unpause():
	is_paused = false
	
	# 1. Размораживаем мир
	get_tree().paused = false
	
	# 2. Музыка
	#music_player.stream_paused = false
	
	# 3. Скрываем меню и VHS
	pause_menu.visible = false
	vhs_effect.visible = false
