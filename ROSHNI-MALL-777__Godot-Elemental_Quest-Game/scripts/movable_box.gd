extends RigidBody2D

@export var stop_fall_threshold: float = 1.0  # Min fall speed before stopping
@export var upright_torque: float = 500  # Force to align box upright
@export var upright_threshold: float = 10  # Only correct if tilted beyond 10 degrees
@export var push_delay: float = 0.3  # Delay before push is applied

var is_on_ground = false
var push_timer = 0  # Timer for push delay

func _ready():
	contact_monitor = true
	max_contacts_reported = 4
	set_physics_process(true)

func _integrate_forces(state):
	# Stop unnecessary falling when on ground
	if is_on_ground and abs(linear_velocity.y) < stop_fall_threshold:
		linear_velocity.y = 0
	
	# Align the box only if it lands at a steep angle
	if abs(rotation_degrees) > upright_threshold:
		align_upright()

func _on_body_entered(body):
	if body.is_in_group("Ground"):
		is_on_ground = true

func _on_body_exited(body):
	if body.is_in_group("Ground"):
		is_on_ground = false

# Ensures the box corrects its position only if it lands tilted beyond a threshold
func align_upright():
	var angle = rotation_degrees
	apply_torque_impulse(-angle * upright_torque)  # Apply torque to correct angle gradually

# Push function with delay
func push(direction: Vector2, delta: float):
	push_timer += delta
	if push_timer > push_delay:  # Apply push only after delay
		apply_impulse(direction)
		push_timer = 0  # Reset timer
