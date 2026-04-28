class_name levelObject
extends Node

signal level_changed(level_name)

@export var level_name = "level"
@export var character : CharacterBody2D

var level_parameters := {
	cat = null,
	deadBirds = 0,
	addedBirds = {}
}

func load_level_parameters(new_level_parameters: Dictionary):
	level_parameters = new_level_parameters

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
