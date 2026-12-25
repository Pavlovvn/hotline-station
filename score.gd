extends Node2D

@onready var text_viewport: SubViewport = $TextViewport
@onready var text_sprite: Sprite2D = $TextSprite

var dir := 0.0
var camount := 0.0
var color1 := Color.WHITE
var color2 := Color.RED
var gradient_bottom := Color(0.0, 1.0, 1.0)

func _ready() -> void:
	# Даём один кадр, чтобы SubViewport точно отрисовался
	await get_tree().process_frame
	# Назначаем спрайту текстуру из SubViewport
	text_sprite.texture = text_viewport.get_texture()
	
	# Создаём ShaderMaterial вручную (без preload .tres)
	var shader = preload("res://text_scene.gdshader")  # путь к вашему шейдеру
	var shader_material = ShaderMaterial.new()
	shader_material.shader = shader
	text_sprite.material = shader_material
	
	# Подгоняем размер спрайта под размер окна, если нужно
	# (если текстура меньше окна, можно закомментировать)
	# text_sprite.scale = get_viewport().get_visible_rect().size / text_viewport.size

func _process(delta: float) -> void:
	if not text_sprite.material:
		return
	
	# Анимация параметров, как в оригинале
	dir += 4.0 * delta * 60.0  # при 60 fps dir увеличивается на 4 за кадр
	
	if camount < 2.0:
		camount += 0.1 * delta * 60.0
	else:
		camount = 2.0
	
	if camount < 1.0:
		color1 = Color.WHITE.lerp(Color.TEAL, camount)
		color2 = Color.WHITE.lerp(Color.RED, camount)
	else:
		color1 = Color.TEAL.lerp(Color.AQUA, camount - 1.0)
		color2 = Color.RED.lerp(Color.FUCHSIA, camount - 1.0)
	
	# Передаём параметры в шейдер
	text_sprite.material.set_shader_parameter("dir", dir)
	text_sprite.material.set_shader_parameter("layer_count", camount * 10.0)
	text_sprite.material.set_shader_parameter("color1", color1)
	text_sprite.material.set_shader_parameter("color2", color2)
	text_sprite.material.set_shader_parameter("gradient_bottom", gradient_bottom)
