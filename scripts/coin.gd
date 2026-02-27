extends Area2D

@onready var player = $"../../Player"
@onready var animated_sprite = $AnimatedSprite2D


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _ready() -> void:
	animated_sprite.play("default")

func _on_body_entered(body: Node2D) -> void:
	player.set_coin()
	animated_sprite.stop()
	animated_sprite.play("picked_up")


func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()
