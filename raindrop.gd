extends Node2D

# Начальная длина хвоста (аналог height в GM)
var height: float = 100.0
# Скорость уменьшения длины (в GM это height -= 10, здесь с учетом delta)
var fall_speed: float = 600.0 

# Путь к сцене брызг (измените на свой, если он лежит в другой папке)
const RainHitScene = preload("res://RainHit.tscn")

func _ready():
	# Включаем аддитивное смешивание (bm_add) через материал
	var mat = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	self.material = mat
	
	# Убедимся, что капля рисуется поверх всего остального
	self.z_index = 100 

func _process(delta):
	# Уменьшаем высоту с учетом дельты времени
	height -= fall_speed * delta
	
	# Когда высота стала меньше нуля — капля "упала"
	if height <= 0:
		spawn_hit()
		queue_free() # Удаляем саму каплю

func spawn_hit():
	# Создаем брызги в текущей точке
	var hit = RainHitScene.instantiate()
	hit.position = position
	get_parent().add_child(hit)

func _draw():
	# Получаем центр экрана (или камеры)
	var camera = get_viewport().get_camera_2d()
	if camera == null: return
	
	var center = camera.get_screen_center_position()
	
	# Вычисляем дистанцию и направление (аналог point_distance и point_direction)
	var dist = position.distance_to(center)
	var dir = (position - center).normalized() # Вектор, указывающий от центра к капле
	
	# Формула из оригинала: length = height * (dist * 0.005)
	var length = height * (dist * 0.005)
	
	# Координаты начала и конца линии
	var start_point = position # Сама капля (верхний конец)
	var end_point = position + dir * length # Растущий хвост (нижний конец)
	
	# Рисуем линию (цвета: светлый серый и темно-серый, как в вашем примере)
	# Дополнительно: можно сделать градиент, но в Godot draw_line рисует одним цветом.
	# Для имитации градиента можно нарисовать две линии или использовать Shader, 
	# но простая светло-серая линия на темном фоне с Blend Mode ADD выглядит отлично.
	draw_line(start_point, end_point, Color(0.7, 0.7, 0.7), 1.0)
