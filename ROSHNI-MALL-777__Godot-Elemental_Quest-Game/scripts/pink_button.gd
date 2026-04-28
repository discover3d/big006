extends Area2D  # Changed from StaticBody2D to Area2D

signal button_state_changed(pressed: bool)  # Signal to notify platform

@onready var sprite = $Sprite2D  
@export var active_texture: Texture  # Single active sprite
@export var underground_offset: float = 10  # Move button down by this much

var original_position: Vector2  
var is_pressed = false  

func _ready():
	original_position = position  

func _on_body_entered(body):
	if body.is_in_group("Player") and !is_pressed:  
		is_pressed = true
		sprite.texture = active_texture  
		move_button(true)  
		button_state_changed.emit(true)  # Notify platform that a button is pressed

func _on_body_exited(body):
	if body.is_in_group("Player") and is_pressed:  
		is_pressed = false
		move_button(false)  
		button_state_changed.emit(false)  # Notify platform that a button is released

func move_button(pressed: bool):
	var button_tween = create_tween()
	var new_position = original_position + Vector2(0, underground_offset) if pressed else original_position
	button_tween.tween_property(self, "position", new_position, 0.3) \
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
