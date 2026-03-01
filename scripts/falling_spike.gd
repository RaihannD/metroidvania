extends AnimatableBody2D
var speed = 160
var current_speed = 0.0
var start_pos : Vector2

func _ready() -> void:
	start_pos = position
	fall()

func _physics_process(delta: float) -> void:
	position.y += current_speed * delta
	if position.y > start_pos.y + 200:
		reset()

func fall():
	current_speed = speed
	

func reset():
	position = start_pos
	current_speed = 0
	fall()

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		body.take_damage(global_position)
		
