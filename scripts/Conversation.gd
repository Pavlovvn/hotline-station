extends Node

class_name Conversation

var index: int = 0           # не используется напрямую, но можно хранить id
var line1: Array[String]     # массив строк для первой строки
var line2: Array[String]     # массив строк для второй строки
var current: int = 0         # текущий индекс реплики
var reload: float = 0.0      # эффект перезагрузки (меняет цвет)

func _init(lines1: Array[String], lines2: Array[String]):
	line1 = lines1
	line2 = lines2
	current = 0
	reload = 0.0

func next_line() -> bool:
	current += 1
	return current < line1.size()

func get_current_lines() -> Array[String]:
	return [line1[current], line2[current]]
