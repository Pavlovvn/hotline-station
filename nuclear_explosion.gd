extends CanvasLayer

var captured_frame: Texture2D

@export var smoke_texture: Texture2D
@export var smoke_frames: Array[Texture2D] = []
@export var smoke_hframes: int = 10
@export var credits_font: Font
@export var credits_text: String = "HOTLINE STATION"
@export var next_scene_path: String = ""

var phase := 0
var amount := 0.0
var add := 1.0
var add2 := 0.0
var text_alpha := 0.0
var text_timer := 0.0
var rng := RandomNumberGenerator.new()
var _vsize := Vector2(640, 480)

@onready var smoke_vp_a: SubViewport = $SmokeViewportA
@onready var smoke_vp_b: SubViewport = $SmokeViewportB
@onready var smoke_display: Sprite2D = $SmokeDisplay
@onready var smoke_fog: Sprite2D = $SmokeFog
@onready var flash_rect: ColorRect = $FlashRect
@onready var noise_rect: ColorRect = $NoiseRect
@onready var circle_rect: ColorRect = $CircleRect
@onready var white_rect: ColorRect = $WhiteRect
@onready var text_label: Label = $TextLabel
@onready var background: Sprite2D = $Background

var _vp_front: SubViewport
var _vp_back: SubViewport
var _keep_sprites := {}
var _scale_sprites := {}
var _smoke_layers := {}

func _ready() -> void:
	rng.randomize()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_vsize = get_viewport().get_visible_rect().size

	if smoke_texture == null and smoke_frames.is_empty():
		push_warning("NuclearExplosion: назначь Smoke Texture или Smoke Frames!")

	_setup_rects()
	_setup_viewports()
	_setup_background()
	_setup_text_label()
	_setup_shaders(_vsize)

	smoke_display.visible = false
	smoke_fog.visible = false

func _setup_rects() -> void:
	for r in [flash_rect, noise_rect, circle_rect, white_rect]:
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.color = Color.WHITE

	flash_rect.visible = true
	noise_rect.visible = true
	circle_rect.visible = true
	white_rect.visible = false

	# Порядок отрисовки через z_index:
	# фон → вспышка → дым → круг → шум → текст
	# WhiteRect (z=1) в фазе 0 невидим, в фазе 1 перекрывает фон,
	# NoiseRect (z=5) рисуется ПОВЕРХ белого, TextLabel (z=6) — поверх шума.
	background.z_index    = 0
	flash_rect.z_index    = 1
	white_rect.z_index    = 1
	smoke_display.z_index = 2
	smoke_fog.z_index     = 3
	circle_rect.z_index   = 4
	noise_rect.z_index    = 5
	text_label.z_index    = 6

func _setup_viewports() -> void:
	for vp in [smoke_vp_a, smoke_vp_b]:
		for c in vp.get_children():
			c.free()

		vp.size = Vector2i(_vsize)
		vp.transparent_bg = true
		vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS

		var keep := Sprite2D.new()
		keep.name = "Keep"
		keep.centered = false
		keep.position = Vector2.ZERO
		vp.add_child(keep)

		var sc := Sprite2D.new()
		sc.name = "Scale"
		sc.centered = false
		sc.material = _make_add_material()
		vp.add_child(sc)

		var layer := Node2D.new()
		layer.name = "SmokeLayer"
		vp.add_child(layer)

		_keep_sprites[vp] = keep
		_scale_sprites[vp] = sc
		_smoke_layers[vp] = layer

	_vp_front = smoke_vp_a
	_vp_back = smoke_vp_b

	smoke_display.centered = false
	smoke_display.position = Vector2.ZERO
	smoke_display.texture = _vp_front.get_texture()

	smoke_fog.centered = false
	smoke_fog.position = Vector2.ZERO
	smoke_fog.texture = _vp_front.get_texture()
	smoke_fog.modulate = Color(1, 1, 1, 0)
	smoke_fog.material = _make_fog_material()

func _setup_background() -> void:
	background.centered = false
	background.position = Vector2.ZERO
	background.visible = true

	if captured_frame != null:
		background.texture = captured_frame
	else:
		var img := get_viewport().get_texture().get_image()
		if img != null:
			var target := Vector2i(_vsize)
			if img.get_size() != target:
				img.resize(target.x, target.y, Image.INTERPOLATE_BILINEAR)
			captured_frame = ImageTexture.create_from_image(img)
			background.texture = captured_frame

func _setup_text_label() -> void:
	text_label.visible = false
	text_label.text = credits_text
	if credits_font:
		text_label.add_theme_font_override("font", credits_font)
	text_label.add_theme_color_override("font_color", Color(110/255.0, 110/255.0, 110/255.0))
	text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _make_add_material() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m

func _make_fog_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	var s := Shader.new()
	s.code = """
shader_type canvas_item;
render_mode blend_add;
uniform float fog : hint_range(0.0, 1.0) = 1.0;
void fragment() {
    vec4 c = texture(TEXTURE, UV);
    c.rgb = mix(c.rgb, vec3(1.0), fog);
    COLOR = c * COLOR;
}
"""
	m.shader = s
	return m

func _setup_shaders(vsize: Vector2) -> void:
	# ---- Flash (add) ----
	var fm := ShaderMaterial.new()
	var fs := Shader.new()
	fs.code = """
shader_type canvas_item;
render_mode blend_add;
uniform float amount = 0.0;
void fragment() {
    float left  = clamp(amount * 2.0, 0.0, 1.0);
    float right = amount;
    float g = mix(left, right, UV.x);
    g *= smoothstep(0.1, 0.9, amount);
    COLOR = vec4(vec3(g), 1.0);
}
"""
	fm.shader = fs
	flash_rect.material = fm

	# ---- Noise (subtract) ----
	var nm := ShaderMaterial.new()
	var ns := Shader.new()
	ns.code = """
shader_type canvas_item;
render_mode blend_sub;
uniform vec2  offset = vec2(0.0);
uniform float tile   = 32.0;
uniform float strength = 0.05;
uniform vec2  screen_size = vec2(640.0, 480.0);
uniform sampler2D noise_tex : repeat_enable, filter_nearest;
void fragment() {
    vec2 px = UV * screen_size + offset;
    float n = texture(noise_tex, px / tile).r;
    COLOR = vec4(vec3(n * strength), 1.0);
}
"""
	nm.shader = ns
	noise_rect.material = nm

	# ---- Circle (subtract) — виньетка: центр не темнит, только внешние ~35% ----
	var cm := ShaderMaterial.new()
	var cs := Shader.new()
	cs.code = """
shader_type canvas_item;
render_mode blend_sub;
uniform float radius = 500.0;
uniform float strength : hint_range(0.0, 1.0) = 0.35;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4  circle_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec2  screen_size = vec2(640.0, 480.0);
void fragment() {
    vec2 p = UV * screen_size - screen_size * 0.5;
    float d = length(p);
    float t = clamp(d / max(radius, 0.001), 0.0, 1.0);
    // виньетка: до 65% радиуса — ничего, дальше плавно к краю
    float vignette = smoothstep(0.65, 1.0, t);
    float mask = 1.0 - smoothstep(radius - 1.0, radius + 1.0, d);
    // проявляется только после amount > 0.35
    float k = smoothstep(0.35, 0.9, amount);
    COLOR = vec4(circle_color.rgb * vignette * mask * strength * k, 1.0);
}
"""
	cm.shader = cs
	circle_rect.material = cm

	(flash_rect.material as ShaderMaterial).set_shader_parameter("amount", 0.0)
	(noise_rect.material as ShaderMaterial).set_shader_parameter("screen_size", vsize)
	(noise_rect.material as ShaderMaterial).set_shader_parameter("noise_tex", _make_noise_tex())
	(noise_rect.material as ShaderMaterial).set_shader_parameter("strength", 0.05)
	(circle_rect.material as ShaderMaterial).set_shader_parameter("screen_size", vsize)
	(circle_rect.material as ShaderMaterial).set_shader_parameter("strength", 0.35)
	(circle_rect.material as ShaderMaterial).set_shader_parameter("amount", 0.0)
	(circle_rect.material as ShaderMaterial).set_shader_parameter("circle_color", Color(0, 0, 0, 1))

func _make_noise_tex() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		for x in 32:
			var v: int = rng.randi() % 256
			img.set_pixel(x, y, Color8(v, v, v))
	return ImageTexture.create_from_image(img)

# =====================================================================
func _process(delta: float) -> void:
	match phase:
		0: _phase0(delta)
		1: _phase1(delta)
		2: _phase2(delta)
		3: _phase3(delta)

func _phase0(_delta: float) -> void:
	if amount > 0.5:
		if amount > 0.7:
			add2 += 0.05
		add += 0.0025
		if add > 3.0: add = 3.0
		if add2 > 2.0: add2 = 2.0

		_update_smoke_pingpong()

	if amount < 1.0:
		amount += 0.0025
	else:
		amount = 1.0
		phase = 1
		text_alpha = 0.0
		_stop_viewports()
		return

	var addx := -(add - 1.0) * 6.0 + rng.randf() * (add - 1.0) * 12.0
	var addy := -(add - 1.0) * 6.0 + rng.randf() * (add - 1.0) * 12.0
	smoke_display.position = Vector2(addx, addy)
	smoke_fog.position = Vector2(addx, addy)
	smoke_fog.modulate.a = amount * amount * 0.8

	(flash_rect.material as ShaderMaterial).set_shader_parameter("amount", amount)

	var nm := noise_rect.material as ShaderMaterial
	nm.set_shader_parameter("offset", Vector2(rng.randf() * 32.0, rng.randf() * 32.0))

	var cm := circle_rect.material as ShaderMaterial
	var diag := _vsize.length()
	var radius := diag * 0.52 + rng.randf() * 34.0 * (_vsize.y / 480.0)
	cm.set_shader_parameter("radius", radius)
	cm.set_shader_parameter("amount", amount)

	var inner := Color.from_hsv(0.55, 0.9, 0.5).lerp(
		Color.from_hsv(0.65, 1.0, 0.25), rng.randf() * 0.4 + 0.1
	)
	var outer := Color(0.5, 0.5, 0.5).lerp(inner, rng.randf() * 0.15 + 0.15)
	cm.set_shader_parameter("circle_color", outer)

func _update_smoke_pingpong() -> void:
	var front := _vp_front
	var back := _vp_back

	smoke_display.visible = true
	smoke_fog.visible = true

	smoke_display.texture = front.get_texture()
	smoke_fog.texture = front.get_texture()

	front.render_target_update_mode = SubViewport.UPDATE_DISABLED
	back.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	var front_tex := front.get_texture()

	var keep: Sprite2D = _keep_sprites[back]
	keep.texture = front_tex
	keep.position = Vector2.ZERO
	keep.scale = Vector2.ONE
	keep.modulate = Color.WHITE

	var sc: Sprite2D = _scale_sprites[back]
	sc.texture = front_tex
	var vsize_y := _vsize.y
	sc.scale = Vector2(add, 1.0 + (add - 1.0) * 50.0 / vsize_y)
	sc.position = Vector2(
		(add - 1.0) * (add * 10.0),
		-(add - 1.0) * 25.0
	)
	sc.modulate = Color.from_hsv(
		rng.randf() * (30.0 / 360.0), rng.randf(), 25.0 / 255.0
	)

	var layer: Node2D = _smoke_layers[back]
	for c in layer.get_children():
		c.free()

	var count := int(4 + add2 * 10)
	for i in count:
		_spawn_smoke_into(layer)

	_vp_front = back
	_vp_back = front

func _spawn_smoke_into(layer: Node2D) -> void:
	var tex: Texture2D = null
	var hframes := 1
	var frame := 0

	if smoke_frames.size() > 0:
		tex = smoke_frames[rng.randi() % smoke_frames.size()]
		hframes = 1
		frame = 0
	else:
		if smoke_texture == null:
			return
		tex = smoke_texture
		hframes = max(1, smoke_hframes)
		frame = rng.randi() % hframes

	var s := Sprite2D.new()
	s.texture = tex
	s.hframes = hframes
	s.vframes = 1
	s.frame = frame
	s.centered = true

	var sc := (0.5 + rng.randf() * 0.5) * 3.0 + add2 * 0.1
	s.scale = Vector2(sc, sc)
	s.position = Vector2(
		add2 * add2 * add2 * 100.0,
		rng.randf() * _vsize.y
	)
	s.rotation = rng.randf() * TAU
	layer.add_child(s)

func _stop_viewports() -> void:
	smoke_vp_a.render_target_update_mode = SubViewport.UPDATE_DISABLED
	smoke_vp_b.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _phase1(delta: float) -> void:
	if not white_rect.visible:
		white_rect.visible = true
		text_label.visible = true

		# всё, кроме белого экрана, шума и текста — прячем
		background.visible = false
		flash_rect.visible = false
		circle_rect.visible = false
		smoke_display.visible = false
		smoke_fog.visible = false
		_stop_viewports()

		# шум на белом — как в GM: merge_color(c_black, c_white, 0.12) в subtract
		noise_rect.visible = true
		(noise_rect.material as ShaderMaterial).set_shader_parameter("strength", 0.12)

	# «дрожание» шума
	var nm := noise_rect.material as ShaderMaterial
	nm.set_shader_parameter("offset", Vector2(rng.randf() * 32.0, rng.randf() * 32.0))

	text_alpha += 0.02 * 60.0 * delta
	if text_alpha >= 1.0:
		text_alpha = 1.0
		phase = 2
		text_timer = 5.0
	text_label.modulate.a = text_alpha

func _phase2(delta: float) -> void:
	# шум продолжает дрожать
	var nm := noise_rect.material as ShaderMaterial
	nm.set_shader_parameter("offset", Vector2(rng.randf() * 32.0, rng.randf() * 32.0))

	text_timer -= delta
	if text_timer <= 0.0:
		phase = 3

func _phase3(delta: float) -> void:
	var nm := noise_rect.material as ShaderMaterial
	nm.set_shader_parameter("offset", Vector2(rng.randf() * 32.0, rng.randf() * 32.0))

	text_alpha -= 0.02 * 60.0 * delta
	if text_alpha <= 0.0:
		text_alpha = 0.0
		text_label.modulate.a = 0.0
		phase = 4

		# передаём белый + шум глобальному оверлею
		var overlay := get_node_or_null("/root/NoiseOverlay")
		if overlay:
			overlay.show_white(0.12)

		get_tree().paused = false
		if next_scene_path != "":
			get_tree().change_scene_to_file(next_scene_path)
	else:
		text_label.modulate.a = text_alpha
