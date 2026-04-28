extends Node

var _character
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func setCharacter(character):
	_character = character
	
func getCharacter():
	return _character
