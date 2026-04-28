extends Area2D

func _on_body_entered(body):
	if body.is_in_group("watergirl"):
		print("Watergirl is in Water!")  # Watergirl can pass safely
	elif body.is_in_group("fireboy"):
		print("Fireboy touched Water! He dies.")
		body.queue_free()  # Remove Fireboy (or trigger death animation)
