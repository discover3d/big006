extends CharacterBody2D
@export var spawn_location: Marker2D
@export var player: CharacterBody2D
@onready var squirrel = $"."
@onready var ray_cast_2d = $RayCast2D
@onready var squirrel_animation = $AnimatedSprite2D


var speed = -100.0
var lastDirection 
var shouldDie = false
var applyGravity = false
var isThrowing = false
var throwCooldownTimer : Timer = Timer.new()
var throwCooldown = 3
var canThrow = false
var throwAnimationComplete = false;

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

signal player_entered

func _ready() -> void:
	player = CharacterManager.getCharacter()
	SignalBus.cat_body_entered.connect(_body_entered)
	initializeTimer(throwCooldownTimer, false, true, throwCooldown, _timer_Timeout)
	add_child(throwCooldownTimer)
	throwCooldownTimer.start()

func _timer_Timeout():
	canThrow = true
	
func _body_entered(body, cat) -> void:
	if(body == squirrel):
		shouldDie = true
		
func _aim():
	ray_cast_2d.target_position = to_local(player.position)
	if ray_cast_2d.target_position.x > 0:
		if lastDirection == "right":
			pass
		else:
			squirrel_animation.flip_h = false
			lastDirection = "right"
		
	if ray_cast_2d.target_position.x < 0:
		if lastDirection == "left":
			pass
		else:
			squirrel_animation.flip_h = true
			lastDirection = "left"

func _physics_process(delta):
	_aim()
	_check_player_collision()
	if(applyGravity):
		velocity.y += gravity * delta
		
func _check_player_collision():
	pass

func _should_throw():
	var shouldThrow = (global_position.distance_to(player.position) < 250) && !player.isSneaking && canThrow
	if(shouldThrow && ray_cast_2d.get_collider() == player):
		return shouldThrow
func _throw_acorn():
	var acornScene = preload("res://acorn.tscn").instantiate()
	isThrowing = true
	acornScene.global_position = squirrel.global_position
	squirrel.get_parent().add_child(acornScene)
	var throwDirection = ray_cast_2d.target_position
	acornScene.direction = throwDirection.normalized()
	canThrow = false	
	throwCooldownTimer.start()

func initializeTimer(timer, autostart, one_shot, wait_time, method_name):
	timer.autostart = false
	timer.one_shot = true
	timer.wait_time = wait_time
	timer.timeout.connect(method_name)
