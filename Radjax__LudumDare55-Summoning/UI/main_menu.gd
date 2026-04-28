extends levelObject
const MAIN_MENU = preload("res://UI/main_menu.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_button_pressed():
	SignalBus.transition_scene.emit(MAIN_MENU, null)
	pass # Replace with function body.




func _on_button_3_pressed():
	SignalBus.toggle_music.emit()
	pass # Replace with function body.


func _on_button_4_pressed():
	SignalBus.toggle_audio.emit()
	pass # Replace with function body.pass # Replace with function body.
