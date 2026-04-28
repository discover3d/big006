extends levelObject
@onready var marker_2d = $Marker2D
var demon_count = 0
@export var deadBirdCount = 0

# Called when the node enters the scene tree for the first time.
func _ready():	
	loadPlayer()
	if deadBirdCount > 0:
		for i in deadBirdCount:
			spawnDeadBirds(i)
	pass # Replace with function body.

func loadPlayer():
	level_name = "secret"
	var catScene = CharacterManager.getCharacter()
	add_child(catScene)
	catScene.set_collision_layer_value(2, true)
	catScene.set_collision_mask_value(1, true)
	catScene.set_collision_layer_value(8, true)
	catScene.set_collision_mask_value(8, true)
	catScene.position.x = 81
	catScene.position.y = 144
	catScene.camera.limit_right = 511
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


func spawnDeadBirds(i):
		
	var birdScene = preload("res://dead_bird.tscn").instantiate()
	birdScene.global_position = marker_2d.global_position
	var pixels = i * 5
	birdScene.global_position.y += pixels
	birdScene.set_collision_mask_value(3, false)
	birdScene.set_collision_layer_value(3, false)
	birdScene.hasPlayedAudio = true
	add_child(birdScene)


func _on_area_2d_body_entered(body):
	if body.is_in_group("deadBird"):
		deadBirdCount += 1
		var feathersScene = preload("res://feather_puff.tscn").instantiate()
		feathersScene._setVariables("Fire")
		feathersScene.global_position = body.global_position
		feathersScene.global_position.y -= 10
		feathersScene.global_position.x -= 5
		body.get_parent().add_child(feathersScene)
		#level_parameters[str(level_parameters.deadBirds)] = body.id 

func _physics_process(delta):
	if deadBirdCount > 0 && demon_count == 0:
			var demonScene = preload("res://demon.tscn").instantiate()
			demonScene.global_position.x = 388
			demonScene.global_position.y = 110
			add_child(demonScene)
			demon_count += 1
