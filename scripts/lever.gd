extends Area2D
@onready var animated_sprite = $AnimatedSprite2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		animated_sprite.play("on")
		global.isLeverOn = true
