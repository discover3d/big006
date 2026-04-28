extends Node2D

@export var required_player: String  # Set this to "fireboy" or "watergirl" in the Inspector

@onready var door_sprite = $DoorSprite
@onready var area_detector = $Area2D

var is_player_near = false
var fireboy_near = false
var watergirl_near = false

func _ready():
	door_sprite.play("close")  # Ensure door starts closed
	area_detector.body_entered.connect(_on_body_entered)
	area_detector.body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group(required_player):
		is_player_near = true
		door_sprite.play("open")

		if required_player == "fireboy":
			fireboy_near = true
		elif required_player == "watergirl":
			watergirl_near = true

		_check_level_complete()

func _on_body_exited(body):
	if body.is_in_group(required_player):
		is_player_near = false
		door_sprite.play("close")

		if required_player == "fireboy":
			fireboy_near = false
		elif required_player == "watergirl":
			watergirl_near = false

func _check_level_complete():
	if fireboy_near and watergirl_near:
		print("Level Completed!")  # Replace this with actual level transition logic
