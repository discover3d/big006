extends StaticBody2D  # Changed from Node2D to StaticBody2D

signal platform_moved  

@export var target_position: Vector2 = Vector2(-815, 165)  # Ensure Y value is greater for downward movement
@onready var sprite = $Sprite2D  # Reference to the sprite
@export var active_texture: Texture  # Assign in Inspector
@export var idle_texture: Texture  # Assign in Inspector

var original_position: Vector2
var is_moving_down = false  

func _ready():
	original_position = position  
	if idle_texture:
		sprite.texture = idle_texture  # Set default texture
	
	var lever = get_node("../Lever")  
	if lever:
		lever.lever_activated.connect(_on_lever_activated)

func _on_lever_activated():
	is_moving_down = !is_moving_down  

	var platform_tween = create_tween()
	var new_position = target_position if is_moving_down else original_position
	platform_tween.tween_property(self, "position", new_position, 1.5) \
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	
	sprite.texture = active_texture if is_moving_down else idle_texture  # Change sprite
	platform_moved.emit()
