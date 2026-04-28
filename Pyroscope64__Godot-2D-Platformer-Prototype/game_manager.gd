extends Node

@onready var label: Label = %Label

var points = 0

func add_point():
	points += 1	
	label.text = "Melons: " + str(points)
