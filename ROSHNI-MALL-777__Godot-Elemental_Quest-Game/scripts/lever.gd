extends Area2D

signal lever_activated  

@onready var sprite = $Sprite2D  # Reference to the sprite
@export var active_texture: Texture  # Assign in Inspector
@export var idle_texture: Texture  # Assign in Inspector

var is_active = false  # Track lever state

func _ready():
	if idle_texture:
		sprite.texture = idle_texture  # Set default texture

func _on_body_entered(body):
	if body.is_in_group("Player"):  
		is_active = !is_active  # Toggle state
		sprite.texture = active_texture if is_active else idle_texture  # Change sprite
		lever_activated.emit()  # Emit signal
