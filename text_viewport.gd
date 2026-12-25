extends Sprite2D  # или TextureRect

var dir := 0.0
var camount := 0.0
var color1 := Color.WHITE
var color2 := Color.RED
var gradient_bottom := Color(0.0, 1.0, 1.0)  # cyan-fuchsia mix

func _process(delta: float) -> void:
	dir += 4.0 * delta * 60.0  # имитация dir+=4 каждый шаг (при 60 fps)
	
	# Анимация camount (аналог c_amount в GameMaker)
	if camount < 2.0:
		camount += 0.1 * delta * 60.0
	else:
		camount = 2.0
	
	# Пересчёт color1 и color2 по логике оригинала
	if camount < 1.0:
		color1 = Color.WHITE.lerp(Color.TEAL, camount)
		color2 = Color.WHITE.lerp(Color.RED, camount)
	else:
		color1 = Color.TEAL.lerp(Color.AQUA, camount - 1.0)
		color2 = Color.RED.lerp(Color.FUCHSIA, camount - 1.0)
	
	# Передаём в шейдер
	material.set_shader_parameter("dir", dir)
	material.set_shader_parameter("layer_count", camount * 10.0)
	material.set_shader_parameter("color1", color1)
	material.set_shader_parameter("color2", color2)
	material.set_shader_parameter("gradient_bottom", gradient_bottom)
