extends Node2D

@export var push_force: float = 12.0        # начальная угловая скорость (рад/с)
@export var friction: float = 6.0           # замедление (рад/с²)

var angular_velocity: float = 0.0

func _ready():
	# Подключаем Area2D для обнаружения игрока
	$Area2D.body_entered.connect(_on_area_body_entered)

func _process(delta):
	if abs(angular_velocity) < 0.01:
		angular_velocity = 0.0
		return
	
	# Применяем трение
	var decel = friction * delta
	angular_velocity = move_toward(angular_velocity, 0.0, decel)
	
	# Поворачиваем дверь
	rotation += angular_velocity * delta

func _on_area_body_entered(body: Node2D):
	if not body.is_in_group("player"):
		return
	
	# Определяем направление толчка относительно двери
	var to_player_x = body.global_position.x - global_position.x
	# Если игрок правее (to_player_x > 0) -> крутим против часовой (отрицательный угол)
	# Если левее -> по часовой (положительный угол). При pivot слева положительный угол откроет дверь "вправо-вверх"
	angular_velocity = -sign(to_player_x) * push_force
