class_name WeaponModule
extends Module

@export var fire_rate: float = 1.5 # rockets per second
@export var rocket_scene: PackedScene = preload("res://scenes/Rocket.tscn")
@export_enum("UNGUIDED","HEAT","RADAR","PLAYER") var rocket_mode: String = "UNGUIDED"

var _cooldown: float = 0.0

func process_module(ship: Node, ctx: Dictionary, delta: float) -> void:
    _cooldown = max(0.0, _cooldown - delta)
    var want_fire: bool = ctx.get("fire", false) or Input.is_action_pressed("fire")
    if want_fire and _cooldown <= 0.0 and rocket_scene:
        _shoot(ship)
        _cooldown = 1.0 / max(0.1, fire_rate)

func _shoot(ship: Node) -> void:
    var rb := ship as RigidBody2D
    if rb == null or rocket_scene == null:
        return

    var muzzle: Node2D = null
    if ship.has_node("Muzzle"):
        muzzle = ship.get_node("Muzzle") as Node2D

    var r: Rocket = rocket_scene.instantiate() as Rocket
    if r == null:
        return

    var spawn_pos: Vector2 = (muzzle.global_position if muzzle else ship._nose_position(20.0))
    r.global_position = spawn_pos
    r.global_rotation = ship._forward().angle()
    r.shooter = rb

    match rocket_mode:
        "UNGUIDED":
            r.guidance_mode = Rocket.GuidanceMode.UNGUIDED
        "HEAT":
            r.guidance_mode = Rocket.GuidanceMode.HEAT
        "RADAR":
            r.guidance_mode = Rocket.GuidanceMode.RADAR
        "PLAYER":
            r.guidance_mode = Rocket.GuidanceMode.PLAYER

    rb.get_parent().add_child(r)

    if ship.has_method("flash_muzzle"):
        ship.flash_muzzle()
