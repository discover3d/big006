extends Area2D

func _on_body_entered(body):
	if body.is_in_group("fireboy"):
		print("Fireboy touched Acid! He dies.")
		body.queue_free()  # Remove Fireboy (or trigger death animation)
	elif body.is_in_group("watergirl"):
		print("Watergirl touched Acid! She dies.")
		body.queue_free()  # Remove Watergirl (or trigger death animation)
