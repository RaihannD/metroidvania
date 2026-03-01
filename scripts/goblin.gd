extends CharacterBody2D
@onready var animated_sprite = $AnimatedSprite2D
@onready var hitsfx = $hitsfx

#health status
var enemy_health = 5
var isDead = false
var isHurt = false
#chase and physics
var speed = 40
var isChasing = false
var player = null
var gravity = 900
#attack
var isPlayerInAttackRange = false
#knockback
var isKnockback = false
var knockback_velocity = 0

func _physics_process(delta):
	get_damaged()
	if isDead:
		return
	
	if isKnockback:
		velocity.x = knockback_velocity
		knockback_velocity = move_toward(knockback_velocity, 0, 600 * delta)
		if abs(knockback_velocity) < 5:
			isKnockback = false
		move_and_slide()
	if isHurt:
		return
	
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if isChasing:
		var diff = player.global_position.x - global_position.x
		if abs(diff) < 10:
			velocity.x = 0
			animated_sprite.play("idle")
		else:
			var direction = sign(diff)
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

func _on_enemy_hitbox_body_entered(body):
	if body.has_method("player"):
		isPlayerInAttackRange = true

func _on_enemy_hitbox_body_exited(body):
	if body.has_method("player"):
		isPlayerInAttackRange = false

func get_damaged():
	if isPlayerInAttackRange and global.playerCurrentlyAttacking == true:
		isHurt = true
		global.playerCurrentlyAttacking = false
		enemy_health -= 1
		if enemy_health <= 0:
			isDead = true
		var direction = -sign(player.global_position.x - global_position.x)
		isKnockback = true
		knockback_velocity = direction * 150
		$take_damage_cooldown.start()
		if enemy_health <= 0:
			animated_sprite.play("dead")
			await animated_sprite.animation_finished
			queue_free()
		else:
			hitsfx.play()
			animated_sprite.play("hurt")
			await animated_sprite.animation_finished
			isHurt = false

func _on_take_damage_cooldown_timeout() -> void:
	$take_damage_cooldown.stop()
	isPlayerInAttackRange = false
	global.playerCurrentlyAttacking = false
