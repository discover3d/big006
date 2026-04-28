extends CharacterBody2D
@onready var acorn_animation = $AnimatedSprite2D
@onready var acorn = $"."


var hit = false
var speed = 300
var direction : Vector2 = Vector2.RIGHT

func _ready() -> void:
	SignalBus.cat_body_entered.connect(_body_entered)
	
func _body_entered(body, cat) -> void:
	if(body == acorn):
		hit = true
		spawnAcornExplosion()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	position += direction * speed * delta
	
func spawnAcornExplosion():
	var acornExplodeScene = preload("res://acorn_explode.tscn").instantiate()
	acornExplodeScene.global_position = acorn.global_position
	acorn.get_parent().add_child(acornExplodeScene)

