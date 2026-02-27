extends CharacterBody2D
@onready var animated_sprite = $AnimatedSprite2D

var speed = 50
var isChasing = false
var player = null
var gravity = 900

var isPlayerInAttackRange = false

func _physics_process(delta: float) -> void:
	take_damage()
	if not is_on_floor():
		velocity.y = gravity * delta
		
	if isChasing:
		var direction = sign(player.global_positon - global_position)
		velocity.x = direction * speed
		animated_sprite.flip_h = direction < 0
		animated_sprite.play("walk")
	else:
		velocity.x = 0
		animated_sprite.play("idle")
	move_and_slide()
	


func _on_detection_area_body_entered(body: Node2D) -> void:
	player = body
	isChasing = true


func _on_detection_area_body_exited(body: Node2D) -> void:
	player = null
	isChasing = false
	
func enemy():
	pass
	

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		isPlayerInAttackRange = true
	

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		isPlayerInAttackRange = false
		
func take_damage():
	if isPlayerInAttackRange and global.playerCurrentlyAttacking == true :
		animated_sprite.play("dead")
		queue_free()
		
