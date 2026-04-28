extends StaticBody2D  

@export var move_distance: float = 145  # Distance to move down
@onready var sprite = $Sprite2D  
@export var active_texture: Texture  # Platform active state
@export var idle_texture: Texture  # Platform idle state

var original_position: Vector2
var target_position: Vector2  # Will be calculated dynamically
var active_buttons = 0  # Track how many buttons are pressed

func _ready():
	original_position = position  # (71, -121)
	target_position = original_position + Vector2(0, move_distance)  # Move down 120 units
	
	sprite.texture = idle_texture  # Default sprite

	# Get all buttons dynamically so you can duplicate them without issues
	var buttons = get_tree().get_nodes_in_group("Buttons")  
	for button in buttons:
		button.button_state_changed.connect(_on_button_state_changed)

func _on_button_state_changed(pressed: bool):
	if pressed:
		active_buttons += 1  
	else:
		active_buttons -= 1  

	update_platform_position()

func update_platform_position():
	var is_moving = active_buttons > 0  # Move if any button is pressed

	var platform_tween = create_tween()
	var new_position = target_position if is_moving else original_position
	platform_tween.tween_property(self, "position", new_position, 1.5) \
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	
	sprite.texture = active_texture if is_moving else idle_texture  # Change sprite
