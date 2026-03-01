extends Control
@onready var main_theme_audio = $AudioStreamPlayer

func _ready() -> void:
	main_theme_audio.play()

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
