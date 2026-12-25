extends Area2D

@export var cutscene_animator: AnimationPlayer  # перетащите AnimationPlayer из сцены

func _on_body_entered(body):
	if body.is_in_group("player"):
		start_cutscene(body)
		
func start_cutscene(player_node):                    # чтобы не запускать повторно
	player_node.set_process(false)               # отключаем _process
	player_node.set_physics_process(false)

	if cutscene_animator:
		cutscene_animator.play("my_cutscene")    # запускаем анимацию катсцены
		await cutscene_animator.animation_finished
