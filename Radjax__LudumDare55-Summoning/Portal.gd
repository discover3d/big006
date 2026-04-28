extends CharacterBody2D

@onready var audio_stream_player_2d = $AudioStreamPlayer2D

var portalLifetime = 5
var portalTimer : Timer = Timer.new()

func _ready():
	initializeTimer(portalTimer, true, true, portalLifetime, _timer_Timeout)
	add_child(portalTimer)
	audio_stream_player_2d.stream = load("res://Assets/Audio/open-portal.wav")
	audio_stream_player_2d.play()

func _timer_Timeout():
	queue_free()

func initializeTimer(timer, autostart, one_shot, wait_time, method_name):
	timer.autostart = autostart
	timer.one_shot = one_shot
	timer.wait_time = wait_time
	timer.timeout.connect(method_name)
