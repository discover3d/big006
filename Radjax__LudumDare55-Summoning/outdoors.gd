extends levelObject
@onready var bird_spawn_1 = $BirdSpawn1
@onready var bird_spawn_2 = $BirdSpawn2
@onready var squirrel_spawn_1 = $SquirrelSpawn1
@onready var squirrel_spawn_2 = $SquirrelSpawn2

var cat 
var maxBirdCount = 3
var currentBirdCount = 0
var birdCooldown = 1
var birdSpawnDelayTime = 3
var birdSpawnTimer : Timer = Timer.new()
var birdSpawnDelayTimer : Timer = Timer.new()
var canSpawnBird = false
var possibleLocations
var freeLocations
var possibleLocationsSquirrel
var freeLocationsSquirrel
var rng = RandomNumberGenerator.new()


func _ready():
	level_name = "outdoors"
	freeLocations = []
	possibleLocations = []
	possibleLocationsSquirrel = []
	freeLocationsSquirrel = []
	loadPlayer()
	SignalBus.enemy_died.connect(_enemy_died)
	#SignalBus.transition_scene.connect(_transition_scene)
	add_location(bird_spawn_1, possibleLocations)
	add_location(bird_spawn_2, possibleLocations)
	add_location(bird_spawn_1, freeLocations)
	add_location(bird_spawn_2, freeLocations)
	add_location(squirrel_spawn_1, possibleLocationsSquirrel)
	add_location(squirrel_spawn_2, possibleLocationsSquirrel)
	add_location(squirrel_spawn_1, freeLocationsSquirrel)
	add_location(squirrel_spawn_2, freeLocationsSquirrel)
	add_child(birdSpawnTimer)
	add_child(birdSpawnDelayTimer)
	initializeTimer(birdSpawnTimer, false, true, birdCooldown, _timer_Timeout)
	birdSpawnTimer.start()
	initializeTimer(birdSpawnDelayTimer, false, true, birdSpawnDelayTime, _delayTimer_Timeout)

#func _transition_scene(body) -> void:
	#if body.is_in_group("attic"):
		#get_tree().change_scene_to_file("res://attic.tscn")
	#if body.is_in_group("portal"):
		#get_tree().change_scene_to_file("res://attic.tscn")

func loadPlayer():
	var catScene = CharacterManager.getCharacter()
	add_child(catScene)
	#catScene.isCarrying = level_parameters.cat.isCarrying
	#catScene.deadBirdCount = level_parameters.cat.deadBirdCount
	#catScene.set_collision_layer_value(2, true)
	#catScene.set_collision_mask_value(1, true)
	#catScene.set_collision_layer_value(8, true)
	#catScene.set_collision_mask_value(8, true)
	catScene.position.x = 577
	catScene.position.y = 144
	catScene.camera.limit_right = 640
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
	cat = catScene
	
func initializeTimer(timer, autostart, one_shot, wait_time, method_name):
	timer.autostart = false
	timer.one_shot = true
	timer.wait_time = wait_time
	timer.timeout.connect(method_name)
	

func shouldSpawnBird():
	if currentBirdCount < maxBirdCount:
		if canSpawnBird && freeLocations.size() > 0 && birdSpawnDelayTimer.is_stopped():
			birdSpawnTimer.start()
			spawnBird()
			print("spawn bird")

func spawnBird():
	var birdIndex = rng.randi_range(0, freeLocations.size() -1)
	var birdScene = preload("res://bird.tscn").instantiate()
	birdScene.global_position = freeLocations[birdIndex].global_position
	birdScene.spawn_location = freeLocations[birdIndex]
	birdScene.player = cat
	add_child(birdScene)
	remove_location(freeLocations[birdIndex], freeLocations)

	modifyBirdCount(1)
	canSpawnBird = false
	
func spawnSquirrel():
	var squirrelIndex = rng.randi_range(0, freeLocationsSquirrel.size() -1)
	var squirrelScene = preload("res://squirrel.tscn").instantiate()
	squirrelScene.global_position = freeLocationsSquirrel[squirrelIndex].global_position
	squirrelScene.spawn_location = freeLocationsSquirrel[squirrelIndex]
	squirrelScene.player = cat
	add_child(squirrelScene)
	remove_location(freeLocationsSquirrel[squirrelIndex], freeLocationsSquirrel)

	modifyBirdCount(1)
	canSpawnBird = false

func _enemy_died(enemy) -> void:
	var test = enemy.name
	if(enemy.spawn_location != null):
		add_location(enemy.spawn_location, freeLocations)
		modifyBirdCount(-1)
		birdSpawnDelayTimer.start()

func _timer_Timeout():
	birdSpawnTimer.stop
	canSpawnBird = true
func _delayTimer_Timeout():
	birdSpawnDelayTimer.stop
	
func _physics_process(delta):
	shouldSpawnBird()
	if(freeLocationsSquirrel.size() > 0):
		spawnSquirrel()

func modifyBirdCount(count):
	currentBirdCount += count
	
func add_location(location, array):
	array.append(location)
func remove_location(location, array):
	for i in range(array.size() -1, -1, -1):
		if(array[i] == location):
			array.remove_at(i)
			

func _on_level_bounds_area_2d_body_entered(body):
	if(body.is_in_group("bird")):
		_enemy_died(body)
		body.queue_free()
	elif(body.is_in_group("acorn")):
		body.queue_free()
	else:
		pass

func _on_area_2d_body_entered(body):
	#var test = "test"
	#if(body.is_in_group("deadBird")):
		#body.audio_stream_player_2d.stream = load("res://bird-drop.wav")
		#body.audio_stream_player_2d.play()
	pass # Replace with function body.
