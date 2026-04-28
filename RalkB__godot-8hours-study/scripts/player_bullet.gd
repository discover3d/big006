extends Node2D

@export var speed = 800
@export var damage = 10
# Called when the node enters the scene tree for the first time.
func _ready():
	$Timer.start()
	pass # Replace with function body.


func _physics_process(delta):
	position += transform.x.normalized() * speed * delta


func _on_timer_timeout():
	queue_free()


func _on_area_2d_body_entered(body):
	if body.has_method("hit"):
		body.hit(damage)
		queue_free()

