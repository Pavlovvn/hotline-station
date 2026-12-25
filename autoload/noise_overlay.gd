extends CanvasLayer

# Autoload: Project Settings → Globals → Autoload
# Name: NoiseOverlay
# Path: res://autoload/noise_overlay.gd

var _white: ColorRect
var _noise: ColorRect
var _noise_mat: ShaderMaterial
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_build()
	visible = false
	_white.modulate.a = 0.0
	_noise.visible = false
	get_viewport().size_changed.connect(_update_screen_size)

func _build() -> void:
	_white = ColorRect.new()
	_white.name = "White"
	_white.color = Color.WHITE
	_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_white)
	_white.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_noise = ColorRect.new()
	_noise.name = "Noise"
	_noise.color = Color.WHITE
	_noise.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_noise)
	_noise.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_noise_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
render_mode blend_sub;
uniform vec2  offset = vec2(0.0);
uniform float tile = 32.0;
uniform float strength = 0.12;
uniform vec2  screen_size = vec2(640.0, 480.0);
uniform sampler2D noise_tex : repeat_enable, filter_nearest;
void fragment() {
    vec2 px = UV * screen_size + offset;
    float n = texture(noise_tex, px / tile).r;
    COLOR = vec4(vec3(n * strength), 1.0);
}
"""
	_noise_mat.shader = sh
	_noise_mat.set_shader_parameter("noise_tex", _make_noise_tex())
	_noise.material = _noise_mat
	_update_screen_size()

func _make_noise_tex() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		for x in 32:
			var v: int = _rng.randi() % 256
			img.set_pixel(x, y, Color8(v, v, v))
	return ImageTexture.create_from_image(img)

func _update_screen_size() -> void:
	if _noise_mat == null:
		return
	var size := get_viewport().get_visible_rect().size
	_noise_mat.set_shader_parameter("screen_size", size)

func _process(_delta: float) -> void:
	if visible and _noise.visible:
		_noise_mat.set_shader_parameter(
			"offset",
			Vector2(_rng.randf() * 32.0, _rng.randf() * 32.0)
		)

# --- публичное API ---

# Показать полностью белый экран + шум (для передачи между сценами)
func show_white(noise_strength: float = 0.12) -> void:
	visible = true
	_white.visible = true
	_white.modulate.a = 1.0
	_noise.visible = true
	set_noise_strength(noise_strength)

# Плавно увести белый в прозрачный, шум оставить
func fade_from_white(duration: float = 1.5, noise_strength: float = 0.12) -> void:
	visible = true
	_white.visible = true
	_white.modulate.a = 1.0
	_noise.visible = true
	set_noise_strength(noise_strength)

	var t := create_tween()
	t.set_trans(Tween.TRANS_SINE)
	t.set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_white, "modulate:a", 0.0, duration)
	await t.finished

	# белый больше не виден, но шум остаётся
	_white.visible = false

func set_noise_strength(v: float) -> void:
	if _noise_mat == null:
		return
	_noise_mat.set_shader_parameter("strength", v)

func hide_all() -> void:
	visible = false
	_white.visible = false
	_noise.visible = false
