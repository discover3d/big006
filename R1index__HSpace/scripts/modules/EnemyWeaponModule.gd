class_name EnemyWeaponModule
extends Module

@export var fire_rate: float = 1.2
@export var rocket_scene: PackedScene = preload("res://scenes/Rocket.tscn")
@export_enum("HEAT","RADAR") var rocket_mode: String = "HEAT"

var _cooldown: float = 0.0

func process_module(ship: Node, _ctx: Dictionary, delta: float) -> void:
    _cooldown = max(0.0, _cooldown - delta)
    var rb := ship as RigidBody2D
    if rb == null or rocket_scene == null:
        return

    if _cooldown <= 0.0:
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
        "HEAT":
            r.guidance_mode = Rocket.GuidanceMode.HEAT
        "RADAR":
            r.guidance_mode = Rocket.GuidanceMode.RADAR

    rb.get_parent().add_child(r)

    if ship.has_method("flash_muzzle"):
        ship.flash_muzzle()
