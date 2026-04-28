class_name Health
extends Node

signal died
signal damaged(amount: float, new_value: float)

@export var max_health: float = 100.0
var value: float

func _ready() -> void:
    value = max_health

func apply_damage(amount: float) -> void:
    if amount <= 0.0:
        return
    value = max(0.0, value - amount)
    emit_signal("damaged", amount, value)
    if value <= 0.0:
        emit_signal("died")
