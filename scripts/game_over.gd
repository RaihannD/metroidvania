extends Control
@onready var gameoversfx: AudioStreamPlayer = $gameoversfx



func _ready() -> void:
	gameoversfx.play()

func _on_retry_pressed() -> void:
	queue_free()
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _on_menu_pressed() -> void:
	queue_free()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
