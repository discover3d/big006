extends CharacterBody2D

@export var search_distance : float = 500.0
@export var speed : float = 100.0

@onready var player = get_tree().get_nodes_in_group("player")[0]

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var health = 30

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta
		
	var distance = global_position.distance_to(player.global_position)
	var direction = global_position.direction_to(player.global_position)

	if distance < search_distance:
		velocity.x = direction.x * speed
	
	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("player"):
			player.hit()

func hit(damage):
	health -= damage
	if(health <= 0):
		queue_free()
