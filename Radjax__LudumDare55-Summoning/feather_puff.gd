extends Node2D
@onready var animated_sprite_2d = $AnimatedSprite2D
var isSpawned = false
var animationLocal : String
var animationFinished = false


# Called when the node enters the scene tree for the first time.
func _ready():
	isSpawned = true
	pass

func _setVariables(animation):
	animationLocal = animation

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	animated_sprite_2d.modulate.a -= 1 * delta
