class_name EngineModule
extends Module

@export var thrust_multiplier: float = 1.0

func process_module(ship: Node, ctx: Dictionary, _delta: float) -> void:
    var rb := ship as RigidBody2D
    if not rb:
        return
    var thrust_input: float = ctx.get("thrust", 0.0)
    if thrust_input > 0.0:
        var dir: Vector2 = Vector2.UP.rotated(rb.rotation)
        rb.apply_central_force(dir * ship.thrust_power * thrust_multiplier)
