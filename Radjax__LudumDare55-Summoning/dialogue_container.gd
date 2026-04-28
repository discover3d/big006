extends Control
@onready var dialogue_container = $"."
@onready var dialogue_box_1 = $DialogueBox1
@onready var dialogue_box_2 = $DialogueBox2

var dialogue_counter = 1
#var dialogue_array = [dialogue_box_1, dialogue_box_2]


# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.dialogue_start.connect(on_dialogue_start)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	

func on_dialogue_start():
	dialogue_container.visible = true
	dialogue_container.global_position.x = 368
	dialogue_container.global_position.y = 23
	
	if dialogue_counter == 1:
		dialogue_box_1.visible = true
		dialogue_box_2.visible = false
		dialogue_counter = dialogue_counter + 1
		return
	if dialogue_counter == 2:
		dialogue_box_1.visible = false
		dialogue_box_2.visible = true
		dialogue_counter = dialogue_counter + 1
		return
	if dialogue_counter == 3:
		dialogue_container.visible = false
		dialogue_counter = 1
		SignalBus.dialogue_stop.emit()
		return

		
