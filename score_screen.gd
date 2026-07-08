extends CanvasLayer

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var rank_label: Label = $Control/RankLabel
@onready var rank_sound: AudioStreamPlayer2D = $RankSound
@onready var score_label: Label = $Control/ScoreLabel
@onready var combo_label: Label = $Control/ComboLabel
@onready var time_label: Label = $Control/TimeLabel
var can_show_rank: bool = false
var current_rank: String = ""

func _ready():
	anim_player.play("rise")
	await anim_player.animation_finished
	anim_player.play("bounce_loop")
	start_score_counter(Globalevents.level_score, 1.5)
	time_label.text = "%.2f" % Globalevents.level_time
	# ... остальная инициализация
	#show_rank_with_style(Globalevents.level_rank)
	
func show_combo():
	start_score_counter(Globalevents.combo_score, 1.5)
	
func start_score_counter(target_value: int, duration: float) -> void:
	var tween = create_tween()
	# Анимируем "виртуальное" число от 0 до target_value с плавным замедлением в конце
	tween.tween_method(
		func(value: float): score_label.text = str(int(value)),
		0.0,           # начальное значение
		float(target_value),  # конечное
		duration
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	
	await tween.finished
	await get_tree().create_timer(0.2).timeout
	start_combo_counter(Globalevents.combo_score, 1.5)
	await get_tree().create_timer(0.2).timeout
	
func start_combo_counter(target_value: int, duration: float) -> void:
	var tween = create_tween()
	# Анимируем "виртуальное" число от 0 до target_value с плавным замедлением в конце
	tween.tween_method(
		func(value: float): combo_label.text = str(int(value)),
		0.0,           # начальное значение
		float(target_value),  # конечное
		duration
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	
	await tween.finished
	await get_tree().create_timer(0.2).timeout
	show_rank_with_style(Globalevents.level_rank)
	
func show_rank_with_style(rank: String):
	# Звук
	rank_sound.play()
	
	# Настройка вида метки ранга
	rank_label.text = rank
	rank_label.visible = true
	rank_label.scale = Vector2.ONE
	# Цвет по рангу (как раньше)
	match rank:
		"S":
			rank_label.modulate = Color.GOLD
		"A":
			rank_label.modulate = Color.LIME
		"B":
			rank_label.modulate = Color.YELLOW
		"C":
			rank_label.modulate = Color.ORANGE
		"D":
			rank_label.modulate = Color.RED
