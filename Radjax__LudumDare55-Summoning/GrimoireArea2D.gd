extends Area2D
@onready var grimoire_area_2d = $"."


# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.body_entered.connect(_body_entered)
	pass # Replace with function body.

func _body_entered(body) -> void:
	if(body == grimoire_area_2d):
		SignalBus.dialogue_start.emit()
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
