extends Control

# -------------------- КОНСТАНТЫ ЦВЕТОВ (точное соответствие GameMaker) --------------------
const C_AQUA   = Color(0.0, 1.0, 1.0)
const C_FUCHSIA= Color(1.0, 0.0, 1.0)
const C_TEAL   = Color(0.0, 0.5, 0.5)
const C_PURPLE = Color(0.5, 0.0, 0.5)
const C_BLACK  = Color(0.0, 0.0, 0.0)
const C_WHITE  = Color(1.0, 1.0, 1.0)

# -------------------- РЕСУРСЫ (задайте свои пути) --------------------
@export var font: Font = preload("res://verdana.tres")
@export var line_texture: Texture2D = preload("res://sprites/sprPhoneLine.png")
@export var default_sprite: Texture2D   # спрайт персонажа по умолчанию

# -------------------- ПЕРЕМЕННЫЕ СОСТОЯНИЯ --------------------
var sprite: Texture2D          # текущий спрайт говорящего (устанавливается извне)
var lastsprite: Texture2D      # последний использованный спрайт
var blackx: float = 15.0       # высота чёрных полос
var phonex: float = 0.0        # смещение телефона (появление/исчезновение)
var conversationwait: int = 0  # таймер задержки при закрытии
var index: int = 0             # индекс кадра спрайта (если используется анимация)

# Ссылка на объект диалога (должен иметь поля: active, index, current, line1, line2, reload)
var conversation

# Параметры спрайта (масштаб, можно менять извне)
var image_xscale: float = 1.0
var image_yscale: float = 1.0

# Глобальное направление для анимации (градусы)
var dir: float = 0.0

# -------------------- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ --------------------
func lengthdir_x(length: float, direction_deg: float) -> float:
	return length * cos(deg_to_rad(direction_deg))

func draw_sprite_transformed(
	texture: Texture2D,
	frame: int,
	x: float,
	y: float,
	xscale: float,
	yscale: float,
	rotation_deg: float,
	color: Color,
	alpha: float
):
	if texture == null:
		return
	var modulate = color
	modulate.a = alpha
	draw_set_transform(Vector2(x, y), deg_to_rad(rotation_deg), Vector2(xscale, yscale))
	draw_texture(texture, Vector2.ZERO, modulate)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_line_sprite(x: float, y: float, xscale: float, yscale: float, rotation_deg: float, color: Color, alpha: float):
	if line_texture == null:
		return
	draw_sprite_transformed(line_texture, 0, x, y, xscale, yscale, rotation_deg, color, alpha)

# -------------------- _READY --------------------
func _ready():
	lastsprite = sprite

# -------------------- _PROCESS (обновление анимации) --------------------
func _process(delta: float):
	dir += delta * 60.0
	if dir > 360.0:
		dir -= 360.0

	# Безопасное получение состояния диалога
	var conv_exists = false
	if is_instance_valid(conversation):
		var active_val = conversation.get("active")
		if active_val != null:
			conv_exists = active_val

	if lastsprite == null:
		lastsprite = sprite

	if conv_exists and lastsprite == sprite:
		conversationwait = 1
		var idx_val = conversation.get("index")
		if idx_val != null:
			index = idx_val

		if blackx < 42.5:
			blackx += 2.5
		else:
			blackx = 45.0

		if blackx > 15.0 and phonex < 180.0:
			phonex += 10.0

	else:
		if not conv_exists:
			if blackx > 15.0 or phonex > 0.0:
				if phonex > 0.0:
					phonex -= 10.0
				if conversationwait > 0:
					conversationwait -= 1
				else:
					if blackx > 15.0:
						blackx -= 2.5
			else:
				lastsprite = sprite
		else:
			if phonex > 0.0:
				phonex -= 10.0
			else:
				lastsprite = sprite

	queue_redraw()   # вместо update()

# -------------------- _DRAW (основная отрисовка) --------------------
func _draw():
	var view_size = get_viewport_rect().size
	var view_w = view_size.x
	var view_h = view_size.y

	var conv_exists = false
	if is_instance_valid(conversation):
		var active_val = conversation.get("active")
		if active_val != null:
			conv_exists = active_val

	var phonecolor1 = C_AQUA.lerp(C_FUCHSIA, 0.5 + lengthdir_x(0.5, dir * 2.0))
	var phonecolor2 = C_BLACK

	# 1. Фон телефона
	if phonex > 0.0:
		var pts1 = [
			Vector2(view_w - phonex, 0.0),
			Vector2(view_w, 0.0),
			Vector2(view_w, view_h)
		]
		var cols1 = [phonecolor1, phonecolor1, phonecolor2]
		draw_polygon(pts1, cols1)

		var pts2 = [
			Vector2(view_w - phonex, 0.0),
			Vector2(view_w - phonex + 70.0, view_h),
			Vector2(view_w, view_h)
		]
		var cols2 = [phonecolor1, phonecolor2, phonecolor2]
		draw_polygon(pts2, cols2)

		draw_line_sprite(view_w - phonex, 0.0, 1.0, 2.0, 15.0, C_WHITE, 1.0)

	# 2. Чёрные полосы
	draw_rect(Rect2(0.0, 0.0, view_w, blackx), C_BLACK)
	draw_line_sprite(0.0, blackx, 1.0, 2.0, 90.0, C_WHITE, 1.0)

	var bottom_y = view_h - blackx * 1.5
	draw_rect(Rect2(0.0, bottom_y, view_w, blackx * 1.5), C_BLACK)
	draw_line_sprite(0.0, bottom_y, 1.0, 2.0, 90.0, C_WHITE, 1.0)

	# 3. Спрайт персонажа
	if phonex > 0.0:
		var current_sprite = sprite if (conv_exists and lastsprite == sprite) else lastsprite
		if current_sprite:
			var xpos = view_w - phonex + 106.0
			var ypos = view_h / 2.0
			var angle = lengthdir_x(4.0, dir * 1.67)

			draw_sprite_transformed(current_sprite, index, xpos + 2.0, ypos + 3.0,
									image_xscale, image_yscale, angle, C_BLACK, 0.5)
			draw_sprite_transformed(current_sprite, index, xpos, ypos,
									image_xscale, image_yscale, angle, C_WHITE, 1.0)

	# 4. Текст
	if conv_exists and lastsprite == sprite and blackx == 45.0:
		var reload = 0.0
		if conversation:
			var reload_val = conversation.get("reload")
			if reload_val != null:
				reload = reload_val

		var textcolor1 = (C_FUCHSIA.lerp(C_TEAL, 0.5 + lengthdir_x(0.5, dir))).lerp(C_BLACK, reload * 0.1)
		var textcolor2 = (C_WHITE.lerp(C_AQUA, 0.25 - lengthdir_x(0.25, dir))).lerp(C_BLACK, reload * 0.1)

		var line1 = ""
		var line2 = ""
		if conversation and conversation.get("line1") != null and conversation.get("current") != null:
			var cur = conversation.get("current")
			var l1 = conversation.get("line1")
			var l2 = conversation.get("line2")
			if l1 is Array and l1.size() > cur:
				line1 = l1[cur].to_upper()
			if l2 is Array and l2.size() > cur:
				line2 = l2[cur].to_upper()

		var base_x = 27.0
		var y1 = view_h - 57.0
		var y2 = view_h - 39.0
		var offset = lengthdir_x(0.5, dir * 4.0)

		if font:
			draw_string(font, Vector2(base_x, y1), line1, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, textcolor1)
			draw_string(font, Vector2(base_x, y2), line2, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, textcolor1)

			draw_string(font, Vector2(base_x - offset, y1 - offset), line1, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, textcolor2)
			draw_string(font, Vector2(base_x - offset, y2 - offset), line2, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, textcolor2)
