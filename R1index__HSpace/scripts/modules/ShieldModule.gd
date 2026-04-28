class_name ShieldModule
extends Module

@export var energy: float = 100.0
@export var regen_per_sec: float = 5.0

func process_module(_ship: Node, _ctx: Dictionary, delta: float) -> void:
    energy = min(100.0, energy + regen_per_sec * delta)
