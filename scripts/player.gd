extends CharacterBody2D
@onready var animated_sprite = $AnimatedSprite2D
@onready var coin_label = $coins_total/HBoxContainer/Label
@onready var game_audio: AudioStreamPlayer = $game_audio
@onready var hitplayersfx = $hitplayersfx
@onready var jumpsfx: AudioStreamPlayer = $jumpsfx


var facing = "none"
#player mvoement
const SPEED = 120.0
const JUMP_VELOCITY = -300.0
#health
var hearts_list : Array[TextureRect]
var health = 4
var isHurt = false
var isDead = false
#coin
var coin_counter = 0
#combat
var isEnemyInAttackRange = false
var attackCooldown = true
var isEnemyAttacking = false
var isPlayerAttacking = false
#take knockback
var isKnockback = false
var knockback_velocity = 0
var enemy_in_range = null

func _ready() -> void:
	game_audio.play()
	var hearts_parent = $Health_bar/HBoxContainer
	for child in hearts_parent.get_children():
		hearts_list.append(child)
	
	
func take_damage(enemy_position):
	
	if isDead:
		return
	var direction = sign(global_position.x - enemy_position.x)
	if health > 0:
		health -= 1
		isHurt = true
		isKnockback = true
		knockback_velocity = direction * 150
		hitplayersfx.play()
		animated_sprite.play("hurt")
		update_hearts()
		await animated_sprite.animation_finished
		isHurt = false
	if health <= 0:
		isDead = true
		animated_sprite.play("dead")
		await animated_sprite.animation_finished
		get_tree().get_root().add_child(load("res://scenes/game_over.tscn").instantiate())
		queue_free()
		
		
func update_hearts():
	for i in range(hearts_list.size()):
		hearts_list[i].visible = i < health
		
func damage_knockback():
	pass

		
func set_coin():
	coin_counter += 1
	coin_label.text = str(coin_counter)
	



func _physics_process(delta: float) -> void: #checks regularly
	attack()
	enemy_attack()
	if isDead:
		return
		
	if isKnockback:
		velocity.x = knockback_velocity
		knockback_velocity = move_toward(knockback_velocity, 0, 600 * delta)
		
		if abs(knockback_velocity) < 5:
			isKnockback = false
		move_and_slide()
	if isHurt:
		move_and_slide()
		return
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions
	var direction := Input.get_axis("move_left", "move_right")
	if direction < 0:
		facing = "left"
	else:
		facing = "right"
	if isPlayerAttacking == false:
		if not is_on_floor():
			if velocity.y < 0:
				animated_sprite.play("jump")
			else:
				animated_sprite.play("jump_down")
		
		if direction:
			velocity.x = direction * SPEED
			animated_sprite.play("run")
			animated_sprite.flip_h = direction < 0
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			animated_sprite.play("idle")
			
		#check jump first to not be overridden
		if not is_on_floor():
			if velocity.y < 0:
				animated_sprite.play("jump")
			else:
				animated_sprite.play("jump_down")
		else:
			if direction != 0:
				animated_sprite.play("run")
			else:
				animated_sprite.play("idle")
		
	move_and_slide()
	
	
	


func _on_hitbox_body_entered(body) -> void:
	if body.has_method("enemy"):
		isEnemyInAttackRange = true
		enemy_in_range = body
		
	

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("enemy"):
		isEnemyInAttackRange = false
		enemy_in_range = null
		
func player():
	pass
		
func enemy_attack():
	if isEnemyInAttackRange and attackCooldown == true and enemy_in_range != null:
		take_damage(enemy_in_range.global_position)
		attackCooldown = false
		$attackCooldown.start()
		
		

func _on_attack_cooldown_timeout() -> void:
	attackCooldown = true
	
func attack():
	if Input.is_action_just_pressed("attack"):
		if isPlayerAttacking:
			return
		velocity.x = 0
		global.playerCurrentlyAttacking = true
		isPlayerAttacking = true
		animated_sprite.play("attack")
		
		$playerAttackCooldown.start()

func _on_player_attack_cooldown_timeout() -> void:
	$playerAttackCooldown.stop()
	global.playerCurrentlyAttacking = false
	isPlayerAttacking = false
	



func _on_floor_collison_body_entered(body: Node2D) -> void:
	if body.is_in_group("pushables"):
		body.collision_layer = 1
		#body.collision_mask = 1
	

func _on_floor_collison_body_exited(body: Node2D) -> void:
	if body.is_in_group("pushables"):
		body.collision_layer = 2
		#body.collision_mask = 2
	
