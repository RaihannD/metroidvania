extends Area2D
@onready var healthsfx = $healthsfx

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if body.health < 4:
			body.health += 1
			body.update_hearts()
			
	queue_free()
