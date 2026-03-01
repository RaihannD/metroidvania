extends AnimatableBody2D
@onready var animated_sprite = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	if global.isLeverOn:
		animated_sprite.play("open")
		await  animated_sprite.animation_finished
		set_collision_layer_value(1, false)
		queue_free()
	else:
		animated_sprite.play("default")
		
