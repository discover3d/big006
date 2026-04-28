extends Area2D

var collected_blue_gems: int = 0  # Counter for Blue Gems

func _ready():
	animate_gem()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("watergirl"):  # Only Watergirl can collect blue gems
		collected_blue_gems += 1
		print("+1 Blue Gem | Total: ", collected_blue_gems)
		queue_free()  # Remove the gem

func animate_gem():
	var tween = create_tween()
	tween.set_loops()  # Makes it loop infinitely
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
