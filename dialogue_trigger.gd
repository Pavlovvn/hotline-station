extends Area2D

@export var dialog_system: Node
func _ready():
	monitoring = false
	body_entered.connect(_on_body_entered)
	await get_tree().process_frame
	monitoring = true
	
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	dialog_system.start_dialog("res://scripts/dialog_beggining.json")
