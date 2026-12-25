extends Node2D

func _on_testre_button_pressed():
	get_tree().change_scene_to_file("res://testre.tscn")
	
func _on_menu_button_pressed():
	get_tree().change_scene_to_file("res://main_menu.tscn")
