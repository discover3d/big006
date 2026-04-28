extends CharacterBody2D
@export var wander_direction : Node2D
@export var spawn_location: Marker2D
@export var player: CharacterBody2D
@onready var ray_cast_2d = $RayCast2D
@onready var bird_animation = $AnimatedSprite2D
@onready var bird = $"."
@onready var collision_shape_2d = $CollisionShape2D
@onready var audio_stream_player_2d = $AudioStreamPlayer2D

var speed = -100.0
var lastDirection 
var shouldDie = false
var applyGravity = false

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready() -> void:
	SignalBus.cat_body_entered.connect(_body_entered)

func _body_entered(body, cat) -> void:
	if(body == bird):
		shouldDie = true

func _aim():
	ray_cast_2d.target_position = to_local(player.position)

func _physics_process(delta):
	_aim()
	_check_player_collision()
	if(applyGravity):
		velocity.y += gravity * delta

func _check_player_collision():
	pass
func _apply_movement():
	if(!shouldDie):
		var test = global_position.distance_to(player.position)
		
		if(global_position.distance_to(player.position) < 200 && ray_cast_2d.get_collider() == player):
			var runDirection = ray_cast_2d.target_position
			if(runDirection.x < 0 && speed < 0):
				speed = speed * -1
			if(runDirection.x < 0 && speed > 0):
				bird_animation.flip_h = false
			if(runDirection.x > 0 && speed > 0):
				speed = speed * -1
			if(runDirection.x > 0 && speed < 0):
				bird_animation.flip_h = true
			if(!player.isSneaking):
				velocity.x = speed
	else:
		set_collision_layer_value(1, false)
		set_collision_mask_value(1, false)
		velocity.x = 0
	move_and_slide()
func spawnFeathers():
	var feathersScene = preload("res://feather_puff.tscn").instantiate()
	feathersScene._setVariables("Dying")
	feathersScene.global_position = bird.global_position
	bird.get_parent().add_child(feathersScene)
