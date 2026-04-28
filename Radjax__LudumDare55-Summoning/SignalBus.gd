extends Node

signal cat_body_entered(body, cat)
signal transition_body_entered(body, cat)
signal enemy_died(enemy)
signal transition_scene(scene, cat)
signal dialogue_start(on_dialogue_start)
signal dialogue_access(dialogue_enabled)
signal dialogue_stop(dialogue_disabled)
signal instantiate_scene(parentScene, sceneLocation, globalPosition)
signal cleanup_scene(parentScene, scene)
signal toggle_music()
signal toggle_audio()
signal play_sound_effect(soundEffectName)
