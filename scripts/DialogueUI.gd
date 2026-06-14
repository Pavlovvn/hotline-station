extends Control

## Параметры анимации
@export var black_max: float = 45.0      # максимальная высота чёрной полосы
@export var phone_max: float = 180.0    # максимальная ширина выезда телефона
@export var anim_speed: float = 10.0    # скорость изменения blackx/phonex (пикселей в секунду)
@export var text_shake_amplitude: float = 0.5   # амплитуда дрожания текста
var portrait_scale: float = 1.0

## Внутренние переменные
var blackx: float = 0.0
var phonex: float = 0.0
var conversation_active: bool = false   # true, когда objConversation существует
var conversation_wait: float = 0.0
var last_sprite: Texture2D = null
var current_sprite: Texture2D = null    # аналоги GML sprite
var current_index: int = 0               # индекс субизображения (если нужно)
var global_dir: float = 0.0              # направление для дрожания (можно привязать к таймеру)

## Цвета (можно менять)
var phone_color1: Color
var phone_color2: Color = Color.BLACK

## Данные текущей реплики (получаем из объекта Conversation)
var conversation_text: Array[String] = ["", ""]   # line1, line2
var reload_factor: float = 0.0                   # аналог objConversation.reload

func _ready():
	# Размеры Control должны быть равны размеру окна (можно настроить в инспекторе)
	# Или растянуть через Layout > Full Rect
	phone_color1 = Color(0, 1, 1)  # aqua
	# ... остальные настройки

func _process(delta):
	# Обновляем состояние диалога (обычно это делает менеджер диалогов)
	# Здесь мы будем полагаться на внешний сигнал set_conversation_active()
	
	# Анимация blackx и phonex
	if conversation_active:
		# Появление
		blackx = move_toward(blackx, black_max, anim_speed * delta)
		phonex = move_toward(phonex, phone_max, anim_speed * delta)
	else:
		# Исчезновение с задержкой (conversation_wait)
		if conversation_wait > 0:
			conversation_wait -= delta
		else:
			blackx = move_toward(blackx, 0.0, anim_speed * delta)
			phonex = move_toward(phonex, 0.0, anim_speed * delta)
			if blackx <= 0.0 and phonex <= 0.0:
				last_sprite = current_sprite   # lastsprite = sprite
	
	# Обновляем глобальное направление для дрожания (например, синус от времени)
	global_dir = sin(Time.get_ticks_msec() * 0.01) * 1.5
	
	# Перерисовываем UI
	queue_redraw()

func _draw():
	var view_size = get_rect().size
	var w = view_size.x
	var h = view_size.y
	
	# 1. Фон телефона (треугольники)
	if phonex > 0:
		phone_color1 = Color.AQUA.lerp(Color.FUCHSIA, 0.5 + 0.5 * sin(global_dir * 2))
		# Треугольник 1
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(w - phonex, 0),
				Vector2(w, 0),
				Vector2(w, h)
			]),
			phone_color1
		)
		# Треугольник 2 (скошенный)
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(w - phonex, 0),
				Vector2(w - phonex + 70, h),
				Vector2(w, h)
			]),
			phone_color2
		)
		# Вертикальная линия телефона
		draw_line(Vector2(w - phonex, 0), Vector2(w - phonex, h), Color.WHITE, 2.0)
	
	# 2. Чёрная полоса сверху
	if blackx > 0:
		draw_rect(Rect2(0, 0, w, blackx), Color.BLACK)
		draw_line(Vector2(0, blackx), Vector2(w, blackx), Color.WHITE, 2.0)
	
	# 3. Чёрная полоса снизу (высота blackx * 1.5)
	var bottom_height = blackx * 1.5
	if bottom_height > 0:
		draw_rect(Rect2(0, h - bottom_height, w, bottom_height), Color.BLACK)
		draw_line(Vector2(0, h - bottom_height), Vector2(w, h - bottom_height), Color.WHITE, 2.0)
	
	# 4. Портрет (только если phonex > 0 и есть текстура)
	if phonex > 0 and last_sprite != null:
		var portrait_base_pos = Vector2(w - phonex + 106, h / 2)
		# "lengthdir_x" для дрожания (сдвиг, а не поворот)
		var shake_x = lengthdir_x(4.0, global_dir * 1.67)
		var shake_y = lengthdir_x(4.0, global_dir * 1.67 + 90)  # перпендикулярное направление
		var shake = Vector2(shake_x, shake_y)
		
		# Тень (смещение +2, +3)
		var shadow_rect = Rect2(portrait_base_pos + Vector2(2, 3) + shake, 
								last_sprite.get_size() * portrait_scale)
		draw_texture_rect(last_sprite, shadow_rect, false, Color.BLACK)
		
		# Сам портрет
		var portrait_rect = Rect2(portrait_base_pos + shake, 
								  last_sprite.get_size() * portrait_scale)
		draw_texture_rect(last_sprite, portrait_rect, false, Color.WHITE)
	
	# 5. Текст (когда blackx достиг максимума)
	if abs(blackx - black_max) < 0.1 and conversation_active:
		var text_y1 = h - 57
		var text_y2 = h - 39
		var shake_text_x = lengthdir_x(text_shake_amplitude, global_dir * 4)
		var shake_text_y = lengthdir_x(text_shake_amplitude, global_dir * 4 + 90)
		var shake_vec = Vector2(shake_text_x, shake_text_y)
		
		var reload = clamp(reload_factor * 0.1, 0.0, 1.0)
		var col1 = Color.FUCHSIA.lerp(Color.TEAL, 0.5 + 0.5 * sin(global_dir))
		col1 = col1.lerp(Color.BLACK, reload)
		var col2 = Color.WHITE.lerp(Color.AQUA, 0.25 - 0.25 * sin(global_dir))
		col2 = col2.lerp(Color.BLACK, reload)
		
		# Загружаем шрифт (лучше сделать @export var)
		var font = preload("res://verdana.tres")  # или ThemeDB.fallback_font
		# Первая строка
		draw_string(font, Vector2(27, text_y1) + shake_vec, 
					conversation_text[0].to_upper(), 
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col2)
		draw_string(font, Vector2(27, text_y1), 
					conversation_text[0].to_upper(), 
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col1)
		# Вторая строка
		draw_string(font, Vector2(27, text_y2) + shake_vec, 
					conversation_text[1].to_upper(), 
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col2)
		draw_string(font, Vector2(27, text_y2), 
					conversation_text[1].to_upper(), 
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col1)
# Вспомогательная функция lengthdir_x (GML эмуляция)
func lengthdir_x(len: float, dir: float) -> float:
	return len * cos(deg_to_rad(dir))

# Функции для внешнего управления
func start_conversation(portrait_texture: Texture2D, lines: Array[String], reload: float = 0.0):
	current_sprite = portrait_texture
	last_sprite = current_sprite   # иначе при первом кадре может быть null
	conversation_text = lines
	reload_factor = reload
	conversation_active = true
	conversation_wait = 0.0

func end_conversation():
	conversation_active = false
	conversation_wait = 0.5   # задержка перед закрытием, как в оригинале

# Вызывать каждый раз при смене реплики (обновляет текст и reload)
func update_reply(new_lines: Array[String], new_reload: float):
	conversation_text = new_lines
	reload_factor = new_reload
