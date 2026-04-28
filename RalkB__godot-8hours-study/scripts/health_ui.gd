extends Node

@onready var player = get_tree().get_nodes_in_group("player")[0]

func delete_heart():
	var hearths = self.get_children()
	var last_heart = hearths.pop_back()
	
	if last_heart:
		last_heart.queue_free()
