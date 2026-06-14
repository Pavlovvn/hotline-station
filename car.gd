extends StaticBody2D

@onready var door_collision: CollisionShape2D = $DoorCollision
@onready var trigger_area: Area2D = $TriggerArea
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var is_open: bool = false

func _on_trigger_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):   # назначьте игроку группу "player"
		if Globalevents.level_state == 1 and not is_open:
			open_door()
			
			
			
func open_door() -> void:
	animation_player.play("door_open")
	is_open = true

func close_door() -> void:
	animation_player.play("door_close")
	is_open = false


func _on_trigger_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and Globalevents.level_state == 1:
		close_door()
