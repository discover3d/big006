extends Node
const MAIN_MENU = preload("res://UI/main_menu.tscn")
var uiScene = preload("res://UI/main_menu.tscn").instantiate()
var sceneToInstantiate
var currentScene
var oldScene
var newScene
var character
@onready var game_music = $GameMusic
@onready var game_sound_effect = $GameSoundEffect
var musicEnabled = true

# Called when the node enters the scene tree for the first time.
func _ready():
	dir_contents("res://SavedScenes")
	SignalBus.transition_scene.connect(transition_scene)
	SignalBus.toggle_music.connect(toggle_music)
	SignalBus.toggle_audio.connect(toggle_audio)
	SignalBus.play_sound_effect.connect(play_sound_effect)
	add_child(uiScene)
	currentScene = uiScene	
	load_audio("res://Assets/Audio/CatsMainMenu.wav")
	#get_tree().change_scene_to_file("res://UI/main_menu.tscn")
	pass # Replace with function body.
	SignalBus.transition_body_entered.connect(transition_body_entered)
	pass # Replace with function body.
	
func dir_contents(path):
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				print("Found directory: " + file_name)
			else:
				dir.remove(path + "/" + file_name)
				print("Found file: " + file_name)
			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the path.")
		
func transition_body_entered(body, transition) -> void:
	transition_scene(transition, body)
	
func transition_scene(level, cat) -> void:
	oldScene = currentScene
	oldScene.remove_child(CharacterManager.getCharacter())
	call_deferred("deleteOldScene")
	if level == MAIN_MENU:
			#get_tree().change_scene_to_file("res://attic.tscn")
		createNewScene("attic", "res://attic.tscn")
		load_audio("res://Assets/Audio/Cats2.wav")
	else:
		if level.is_in_group("transitionOutdoors"):
			createNewScene("outdoors", "res://outdoors.tscn")
		if level.is_in_group("transitionPortal"):
			if currentScene.is_in_group("secretRoom"):
				createNewScene("attic", "res://attic.tscn")
			else:
				createNewScene("secret", "res://secret_room.tscn")
		if level.is_in_group("transitionAttic"):
				createNewScene("attic", "res://attic.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(musicEnabled):
		if !game_music.is_playing():
			game_music.play()
	else:
		if !game_music.is_playing():
			game_music.stop()
	pass
	
func transfer_data_between_scenes(new_scene, old_scene):
	#oldScene = old_scene
	#newScene = new_scene	
	pass
	
func deleteOldScene():	
	var test
	if(!oldScene is PackedScene):
		test = "res://SavedScenes/" + oldScene.level_name + ".tscn"
	else:
		test = oldScene.resource_path
	save_scene(oldScene, test)	
	call_deferred("queueFree")
	#remove_child(oldScene)
	
func queueFree():
	oldScene.queue_free()
func createNewScene(newSceneLevelName, brandNewScenePath):
	character = CharacterManager.getCharacter()
	var test = "res://SavedScenes/" + newSceneLevelName + ".tscn"
	var newSceneFinal
	var sceneIsSaved = false
	if(FileAccess.file_exists(test)):
		newSceneFinal = load_scene(test)
		sceneIsSaved = true
	else:
		newSceneFinal = load(brandNewScenePath).instantiate()
	
	transfer_data_between_scenes(newSceneFinal, currentScene)
	if(character == null):
		var catScene = preload("res://cat.tscn").instantiate()
		catScene.set_collision_layer_value(2, true)
		catScene.set_collision_mask_value(1, true)
		catScene.set_collision_layer_value(8, true)
		catScene.set_collision_mask_value(8, true)
		CharacterManager.setCharacter(catScene)
	sceneToInstantiate = newSceneFinal
	if(sceneIsSaved):
		call_deferred("instantiateSavedScene")
	else:
		currentScene = newSceneFinal
		call_deferred("instantiateNewScene")
	
func instantiateNewScene():		
	add_child(currentScene)
func instantiateSavedScene():		
	var instantiatedScene = sceneToInstantiate.instantiate()
	currentScene = instantiatedScene
	add_child(instantiatedScene)
	
func toggle_music() -> void:
	musicEnabled = !musicEnabled
	if(musicEnabled):
		game_music.play()
	else:
		game_music.stop()
	pass
	
func toggle_audio() -> void:
	pass
	
func load_audio(fileName):
	if(musicEnabled):
		game_music.stream = load(fileName)
		game_music.play()
		
func play_sound_effect(soundEffectName) -> void:
	game_sound_effect.stream = load(soundEffectName)
	game_sound_effect.play()

func save_scene(scene, path):
	var sceneToSave = PackedScene.new()
	if(!scene is PackedScene):
		sceneToSave.pack(scene)
	else:
		sceneToSave = scene
	ResourceSaver.save(sceneToSave, path)
	
func load_scene(scenePath):
	var sceneToLoad = ResourceLoader.load(scenePath)
	return sceneToLoad
