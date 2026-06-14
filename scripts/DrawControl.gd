extends Control

@export var spread_textures: SpriteFrames   # назначьте в инспекторе
@export var num_particles := 16

var particles: Array[Dictionary] = []
var prev_texture: ImageTexture
var viewport_size := Vector2(640, 480)

func _ready():
	# Инициализируем частицы
	for i in range(num_particles):
		var dir = randf_range(0, TAU)
		particles.append({
			"pos": Vector2(randf_range(0, viewport_size.x), randf_range(0, viewport_size.y)),
			"vel": Vector2(cos(dir), sin(dir)) * 0.15,
			"scale": 1 + randf_range(0, 1),
			"angle": randf_range(0, TAU),
			"frame_index": randi() % spread_textures.get_frame_count("default"),
		})
	
	# Создаём пустую текстуру для эффекта затухания
	var empty = Image.create(viewport_size.x, viewport_size.y, false, Image.FORMAT_RGBA8)
	prev_texture = ImageTexture.create_from_image(empty)

func _process(delta):
	# Обновляем частицы
	var blink_extra = 1.0 if Global.blink > 0 else 0.0
	for p in particles:
		var add_speed = 1.0 + blink_extra * 4.0
		p.pos += p.vel * add_speed
		p.frame_index += 0.15 + (blink_extra * 0.5)
		
		# Сброс при выходе за пределы или переполнении кадра
		if p.frame_index >= spread_textures.get_frame_count("default") or \
		   p.pos.x < -50 or p.pos.x > viewport_size.x + 50 or \
		   p.pos.y < -50 or p.pos.y > viewport_size.y + 50:
			var new_dir = randf_range(0, TAU)
			p.vel = Vector2(cos(new_dir), sin(new_dir)) * 0.15
			p.pos = Vector2(randf_range(0, viewport_size.x), randf_range(0, viewport_size.y))
			p.frame_index = randi() % spread_textures.get_frame_count("default")
			p.angle = randf_range(0, TAU)
			p.scale = 1 + randf_range(0, 1)
		else:
			# Ограничиваем индекс в пределах массива
			p.frame_index = fmod(p.frame_index, spread_textures.get_frame_count("default"))
	
	queue_redraw()

func _draw():
	# 1. Рисуем предыдущий кадр с затуханием (аналог surface_copy + альфа 0.99)
	if prev_texture:
		draw_texture(prev_texture, Vector2.ZERO, Color(1,1,1,0.99))
	
	# 2. Рисуем все спрайты
	for p in particles:
		var tex = spread_textures.get_frame_texture("default", int(p.frame_index))
		if not tex:
			continue
		
		draw_set_transform(p.pos, p.angle, Vector2(p.scale, p.scale))
		draw_texture(tex, -tex.get_size() / 2)   # центрируем спрайт
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)  # сброс
	
	# 3. Сохраняем текущий кадр как текстуру для следующего шага
	var image = get_viewport().get_texture().get_image()
	prev_texture = ImageTexture.create_from_image(image)
