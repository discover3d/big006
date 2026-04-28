extends levelObject

@onready var cat = level_parameters.cat

# Called when the node enters the scene tree for the first time.
func _ready():	
	loadPlayer()

	#SignalBus.transition_scene.connect(_transition_scene)

	pass # Replace with function body.

func loadPlayer():
	level_name = "attic"
	var catScene = CharacterManager.getCharacter()
	add_child(catScene)
	catScene.camera.limit_right = 850
	#catScene.isCarrying = level_parameters.cat.isCarrying
	#catScene.deadBirdCount = level_parameters.cat.deadBirdCount
	#catScene.set_collision_layer_value(2, true)
	#catScene.set_collision_mask_value(1, true)
	#catScene.set_collision_layer_value(8, true)
	#catScene.set_collision_mask_value(8, true)
	catScene.position.x = 100
	catScene.position.y = 144
	catScene.camera.limit_right = 850
	#for child in level_parameters.cat.get_children():
		#if child is CanvasLayer:
			#var ui_node = child.get_child(0)
			#var bottom_hud = ui_node.get_child(0)
			#var lives_container = bottom_hud.get_child(0)
			#catScene.lives = lives_container.lives_display_counter
	#for child in catScene.cat.get_children():
		#if child is CanvasLayer:
			#var ui_node = child.get_child(0)
			#var bottom_hud = ui_node.get_child(0)
			#var lives_container = bottom_hud.get_child(0)
			#lives_container.lives_display_counter = catScene.lives
			#lives_container.load_lives()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
