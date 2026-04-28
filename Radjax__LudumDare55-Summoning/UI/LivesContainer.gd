class_name livesContainer
extends BoxContainer

@export var lives_display_counter = 9
var childNode

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.cat_body_entered.connect(_body_entered)
	load_lives()
	pass # Replace with function body.
	
func _body_entered(body, cat) -> void:
	if(body.is_in_group("acorn")):
		lives_display_counter -=1 
		load_lives()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func load_lives():
	
	var child_name
	
	if lives_display_counter > 9:
		lives_display_counter = 9
	
	if lives_display_counter > 0:
		for current_life in range(1,10):
			child_name = str("Lives",current_life)
			if current_life <= lives_display_counter:
				childNode = get_node(child_name)
				childNode.visible = true
			else:
				childNode = get_node(child_name)
				childNode.visible = false
	else:
		for current_life in range(1,10):
			child_name = str("Lives",current_life)
			childNode = get_node(child_name)
			childNode.visible = false
