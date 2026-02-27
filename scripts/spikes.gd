extends AnimatableBody2D
@onready var player = $"../Player"


func _on_area_2d_body_entered(body):
	player.take_damage()
		
		
