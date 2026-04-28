extends ProgressBar
@onready var health_bar = $"."

var healthbar_display = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	healthbar_update()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func healthbar_update():
	health_bar.value = healthbar_display
	pass
	
