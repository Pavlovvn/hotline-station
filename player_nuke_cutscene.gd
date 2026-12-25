extends CharacterBody2D

@export var explosion_scene: PackedScene
@export var body_turn_anim: StringName  = "turn"
@export var legs_turn_anim: StringName  = "turn"
@export var move_during_anim: bool      = false
@export var final_x: float              = 48.0
@export var move_speed: float           = 30.0

var _cinematic := false
var _explosion_started := false
var _body_done := false
var _legs_done := false

@onready var body_ap:     AnimationPlayer  = $BodyAnimationPlayer
@onready var legs_sprite: AnimationPlayer = $LegsAnimationPlayer

func _ready() -> void:
	add_to_group("player")

func start_cinematic() -> void:
	if _cinematic or _explosion_started:
		return
	_cinematic = true
	_body_done = false
	_legs_done = false

	if not body_ap.animation_finished.is_connected(_on_body_finished):
		body_ap.animation_finished.connect(_on_body_finished, CONNECT_ONE_SHOT)
	if not legs_sprite.animation_finished.is_connected(_on_legs_finished):
		legs_sprite.animation_finished.connect(_on_legs_finished, CONNECT_ONE_SHOT)

	body_ap.play(body_turn_anim)
	legs_sprite.play(legs_turn_anim)

func _physics_process(delta: float) -> void:
	if _explosion_started or not _cinematic:
		return

	if move_during_anim and global_position.x > final_x:
		global_position.x = max(final_x, global_position.x - move_speed * delta)

	if _body_done and _legs_done:
		_explosion_started = true
		_spawn_explosion()

func _on_body_finished(_n: StringName) -> void:
	_body_done = true

func _on_legs_finished(_anim_name: StringName = &"") -> void:
	_legs_done = true

func _spawn_explosion() -> void:
	await RenderingServer.frame_post_draw

	var vsize := get_viewport().get_visible_rect().size
	var img := get_viewport().get_texture().get_image()
	if img == null:
		push_warning("Не удалось снять скриншот экрана!")
		return

	if img.get_size() != Vector2i(vsize):
		img.resize(int(vsize.x), int(vsize.y), Image.INTERPOLATE_BILINEAR)

	var tex := ImageTexture.create_from_image(img)

	var fx := explosion_scene.instantiate()
	fx.captured_frame = tex
	get_tree().current_scene.add_child(fx)

	get_tree().paused = true
	visible = false
	set_physics_process(false)
	set_process(false)
