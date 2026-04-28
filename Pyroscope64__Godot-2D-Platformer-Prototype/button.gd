extends Button

func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://level1.tscn")


func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file("res://level2.tscn")


func _on_button_3_pressed() -> void:
	get_tree().change_scene_to_file("res://level3.tscn")
