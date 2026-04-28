extends Area2D

func _on_body_entered(body):
	if body.is_in_group("fireboy"):
		print("Fireboy is in Lava!")  # Fireboy can pass safely
	elif body.is_in_group("watergirl"):
		print("Watergirl touched Lava! She dies.")
		body.queue_free()  # Remove Watergirl (or trigger death animation)
