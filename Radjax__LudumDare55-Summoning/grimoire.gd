extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.cat_body_entered.connect(_body_entered)
	pass # Replace with function body.

func _body_entered(body, cat) -> void:
	if(body == self):
		SignalBus.dialogue_start.emit()
		SignalBus.dialogue_access.emit()
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
