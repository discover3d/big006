extends CharacterBody2D

var hasFired = false

func _ready():
	pass

func _on_area_2d_body_entered(body):
	if(body.is_in_group("cat") && !hasFired):
		hasFired = true
		CharacterManager.setCharacter(body)
		if(self.is_in_group("transitionOutdoors") || self.is_in_group("transitionAttic")):
			SignalBus.play_sound_effect.emit("res://Assets/Audio/door-close.wav")
		SignalBus.transition_body_entered.emit(body, self)
	pass # Replace with function body.
