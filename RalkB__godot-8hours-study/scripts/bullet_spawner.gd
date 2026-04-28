extends Marker2D

@export var bullet_scene : PackedScene
@export var fire_rate : float = 1.6

var time_since_last_shot = .0
var is_shooting = false

# Called when the node enters the scene tree for the first time.
func start(delta):
	is_shooting = true
	time_since_last_shot += delta
	
	if time_since_last_shot >= 1.0 / fire_rate:
		time_since_last_shot = 0
		shoot()

func stop():
	is_shooting = false
	time_since_last_shot = .0

func shoot():
	var bullet = bullet_scene.instantiate()
	get_tree().root.add_child(bullet)
	bullet.transform = global_transform
