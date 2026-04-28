extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var aim_direction = Vector2.ZERO

var health = 5
var is_invulnerable = false
var invulnerability_duration = 1.5
var invulnerability_timer = .0
var hit_opacity = 0.0

var is_jumping = false

func _physics_process(delta):
		
	handle_movement(delta)
	handle_invulnerability(delta)
	aim()
	handle_animations()
		
	if Input.is_action_pressed("shoot"):
		$bullet_spawner.start(delta)
	else:
		$bullet_spawner.stop()
		

func handle_invulnerability(delta):
	if is_invulnerable:
		invulnerability_timer += delta
		if invulnerability_timer >= invulnerability_duration:
			is_invulnerable = false
			invulnerability_timer = .0
		
		handle_invulnerability_shader()
			
func handle_invulnerability_shader():
	if invulnerability_timer < invulnerability_duration / 2.0:
		hit_opacity = lerp(0.0, 1.0, invulnerability_timer / (invulnerability_duration / 2.0))
	else:
		hit_opacity = lerp(1.0, 0.0, (invulnerability_timer - (invulnerability_duration / 2.0)) / (invulnerability_duration / 2.0))
	
	$animations.material.set_shader_parameter("hit_opacity", hit_opacity)
	if invulnerability_timer >= invulnerability_duration:
		is_invulnerable = false
		invulnerability_timer = 0.0

func handle_movement(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		is_jumping = false

	# Handle Jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		is_jumping = true
		velocity.y = JUMP_VELOCITY
		

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction && !Input.is_action_pressed("stop") && !$bullet_spawner.is_shooting:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	
	floor_stop_on_slope = false
	floor_constant_speed = true
	floor_snap_length = 32
	move_and_slide()

func handle_animations():
	var animations = $animations

	if aim_direction.x < 0:
		animations.flip_h = true
	else:
		animations.flip_h = false

	if $bullet_spawner.is_shooting:
		animations.play("normal_atk")
	elif is_jumping:
		animations.play("jump")
	elif velocity.x == 0:
		animations.play("idle")
	else:
		animations.play("walk_cicle")


func aim():
	var new_aim_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down").normalized()
	if new_aim_direction != Vector2.ZERO:
		aim_direction = new_aim_direction
	
	var angle = atan2(aim_direction.y, aim_direction.x)
	var degrees = (angle * 180) / PI
	
	$bullet_spawner.rotation_degrees = degrees
	
func hit():
	if !is_invulnerable:
		get_tree().call_group("ui", "delete_heart")
		health -= 1
		if health <= 0:
			die()
		else:
			is_invulnerable = true


	
func die():
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		enemy.queue_free()
		
	get_tree().reload_current_scene()
