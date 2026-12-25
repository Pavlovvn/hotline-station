extends Node2D

const RainHitScene = preload("res://RainHit.tscn")

var drops := [] 
var no_rain_zones: Array[Rect2] = []

func _process(delta):
	var camera = get_viewport().get_camera_2d()
	if camera == null: return
	
	var center = camera.get_screen_center_position()
	var viewport_size = get_viewport().get_visible_rect().size

	# Спавн капель
	for i in range(6):
		var spawn_x = center.x + randf_range(-viewport_size.x/2 - 50, viewport_size.x/2 + 50)
		var spawn_y = center.y + randf_range(-viewport_size.y/2 - 50, viewport_size.y/2 + 50)
		var spawn_pos = Vector2(spawn_x, spawn_y)
		
		var blocked = false
		for zone in no_rain_zones:
			if zone.has_point(spawn_pos):
				blocked = true
				break
				
		if not blocked:
			drops.append({"pos": spawn_pos, "height": 100.0})
			
	# Обновление, удаление и спавн брызг
	for i in range(drops.size() - 1, -1, -1):
		drops[i]["height"] -= 600.0 * delta
		
		if drops[i]["height"] <= 0:
			var drop_pos: Vector2 = drops[i]["pos"]
			
			# Вычисляем направление от центра к капле
			var dir = (drop_pos - center).normalized()
			var dist = drop_pos.distance_to(center)
			
			# ГЛАВНОЕ ИСПРАВЛЕНИЕ:
			# Вычисляем точку падения (самый нижний/внешний край линии).
			# В оригинале это height+10, то есть offset = 10 * (dist * 0.005)
			var impact_offset = 10 * (dist * 0.005)
			var impact_pos = drop_pos + dir * impact_offset
			
			# Создаем брызги именно в точке падения
			var hit = RainHitScene.instantiate()
			hit.position = impact_pos
			hit.z_index = 100 # Обязательно! Чтобы брызги были поверх фона и их не "съедала" земля
			get_parent().add_child(hit)
			
			drops.remove_at(i)

	queue_redraw()

func _draw():
	var camera = get_viewport().get_camera_2d()
	if camera == null: return
	
	var center = camera.get_screen_center_position()
	
	# Настраиваем аддитивный блендинг (bm_add)
	if material == null:
		var mat = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		self.material = mat
		
	for drop in drops:
		var pos: Vector2 = drop["pos"]
		var height: float = drop["height"]
		
		var dist = pos.distance_to(center)
		var dir = (pos - center).normalized()
		
		# Оригинальная формула: height * (dist * 0.005)
		var length = height * (dist * 0.005)
		# Добавляем фиксированный "хвост" в 10 пикселей, как в GM
		var tail_length = 10 * (dist * 0.005)
		
		# Рисуем линию ОТ верхней точки (ближе к центру) ДО нижней точки (точки падения)
		var top_point = pos + dir * length
		var bottom_point = pos + dir * (length + tail_length)
		
		draw_line(top_point, bottom_point, Color(0.7, 0.7, 0.7), 1.0)
