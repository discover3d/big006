extends CharacterBody2D

@onready var animated_sprite_2d = $AnimatedSprite2D
@export var isSneaking = false
@export var isCarrying = false
@export var deadBirdCount : int
@export var lives : int
@onready var cat = $"."
@onready var ray_cast_2d = $RayCast2D
@export var camera : Camera2D

var portalSpawnXValue = 30
var portalSpawnYValue = -10
var SPEED = 100.0
const SNEAK_SPEED = 30.0
const RUN_SPEED = 100.0
const JUMP_VELOCITY = -400.0
var pickedUpObject = null
var dialogue_can_run = false

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var lastDirection

func _ready():
	SignalBus.dialogue_access.connect(dialogue_enabled)
	SignalBus.dialogue_stop.connect(dialogue_disabled)
	ray_cast_2d.target_position.y = 0

func _apply_gravity(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
	if lastDirection == "right":
		ray_cast_2d.target_position.x = 20
		portalSpawnXValue = 30
	if lastDirection == "left":
		ray_cast_2d.target_position.x = -20
		portalSpawnXValue = -30
		
		
		
func _apply_movement():
	move_and_slide()
	
	var sneakButton = Input.is_action_just_pressed("ui_shift")
	var carryButton = Input.is_action_just_released("ui_v")
	var sceneTransitionButton = Input.is_action_just_released("ui_e")
	var dialogueButton = Input.is_action_just_pressed("ui_dialogue")
	
	
	if(sceneTransitionButton):
		if dialogue_can_run == true:
			SignalBus.dialogue_start.emit()
	
	if(sceneTransitionButton):
		pass
		
	
	if(sneakButton):
		isSneaking = !isSneaking
		
	if carryButton:
		if isCarrying == false:
			var test = ray_cast_2d.is_colliding()
			var testing = ray_cast_2d.get_collider()
			if testing != null && testing.is_in_group("deadBird"):
				pickedUpObject = testing.duplicate()
				isCarrying = true
				testing.queue_free()
				SignalBus.play_sound_effect.emit("res://Assets/Audio/bird-pickup.wav")
		else:
			if isCarrying == true:
				var deadBirdScene = preload("res://dead_bird.tscn").instantiate()
				var catposition = ray_cast_2d.global_position
				var catposition2 = cat.global_position
				deadBirdScene.global_position = ray_cast_2d.global_position
				deadBirdScene.global_position.x += ray_cast_2d.target_position.x
				deadBirdScene.global_position.y += (ray_cast_2d.target_position.x/2)
				cat.get_parent().add_child(deadBirdScene)
				pickedUpObject = null
				isCarrying = false
				pass
			
	
	var isRight = (lastDirection == "right")
	animated_sprite_2d.flip_h = isRight
	
func _handle_move_input():
	var directionString = ""
	if(velocity.x > 1 || velocity.x < -1):
		if(isSneaking):
			SPEED = SNEAK_SPEED
		else:
			SPEED = RUN_SPEED
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		if velocity.x > 0:
			lastDirection = "right"
		if velocity.x < 0:
			lastDirection = "left"
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

func _on_area_2d_body_entered(body):
	if(body != self):
		SignalBus.cat_body_entered.emit(body, self)
		
func dialogue_enabled():
	dialogue_can_run = true
	
func dialogue_disabled():
	dialogue_can_run = false

