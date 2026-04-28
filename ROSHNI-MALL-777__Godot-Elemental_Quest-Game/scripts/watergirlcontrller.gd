extends CharacterBody2D

@export var speed = 300.0
@export var jump_force = -400.0
@export var gravity := 500  
@onready var sprite = $AnimatedSprite2D  
@export var push_force = 100  # Strength of push on MovableBox


func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	var direction = 0
	if Input.is_action_pressed("watergirl_left"):
		direction = -1
	elif Input.is_action_pressed("watergirl_right"):
		direction = 1

	velocity.x = direction * speed

	if direction != 0:
		sprite.play("run")
		sprite.flip_h = (direction == -1)
	else:
		sprite.play("idle")

	if Input.is_action_just_pressed("watergirl_jump") and is_on_floor():
		velocity.y = jump_force

	move_and_slide()
	

	# Handle pushing the box
	apply_push_force()

func apply_push_force():
	# Check for colliding objects when moving
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()

		# Apply force only to the MovableBox (RigidBody2D)
		if collider is RigidBody2D and collider.is_in_group("MovableBox"):
			var push_direction = -collision.get_normal() * push_force
			collider.apply_central_impulse(push_direction)
