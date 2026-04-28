class_name Rocket
extends Area2D

enum GuidanceMode { UNGUIDED, HEAT, RADAR, PLAYER }

@export var guidance_mode: GuidanceMode = GuidanceMode.UNGUIDED
@export var speed: float = 300.0
@export var max_speed: float = 900.0
@export var accel: float = 600.0
@export var turn_rate_deg: float = 180.0
@export var lifetime: float = 4.0
@export var damage: float = 50.0
@export var homing_range: float = 1200.0

var _age: float = 0.0
var shooter: Node = null
var shooter_group: StringName = ""
var _vel: Vector2 = Vector2.ZERO
var _target: Node2D = null

func _ready() -> void:
    monitoring = true
    if shooter:
        if shooter.is_in_group("player"):
            shooter_group = "player"
        elif shooter.is_in_group("enemy"):
            shooter_group = "enemy"
    _vel = Vector2.RIGHT.rotated(global_rotation) * speed
    body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
    _age += delta
    if _age >= lifetime:
        queue_free()
        return

    match guidance_mode:
        GuidanceMode.UNGUIDED:
            _integrate(delta, Vector2.RIGHT.rotated(global_rotation))
        GuidanceMode.HEAT, GuidanceMode.RADAR:
            if _target == null or not is_instance_valid(_target):
                _target = _acquire_target()
            var desired_dir: Vector2 = Vector2.RIGHT.rotated(global_rotation)
            if _target:
                desired_dir = (_target.global_position - global_position).normalized()
            _steer_towards(delta, desired_dir)
            _integrate(delta, Vector2.RIGHT.rotated(global_rotation))
        GuidanceMode.PLAYER:
            var steer: float = 0.0
            if Input.is_action_pressed("rocket_left"):
                steer -= 1.0
            if Input.is_action_pressed("rocket_right"):
                steer += 1.0
            var ang: float = deg_to_rad(turn_rate_deg) * steer * delta
            rotation += ang
            var desired: Vector2 = Vector2.RIGHT.rotated(global_rotation)
            _integrate(delta, desired, Input.is_action_pressed("rocket_boost"))

func _integrate(delta: float, desired_dir: Vector2, boosting: bool = true) -> void:
    if boosting:
        speed = min(max_speed, speed + accel * delta)
    _vel = desired_dir * speed
    position += _vel * delta

func _steer_towards(delta: float, desired_dir: Vector2) -> void:
    var cur_dir: Vector2 = Vector2.RIGHT.rotated(global_rotation)
    var angle: float = cur_dir.angle_to(desired_dir)
    var max_turn: float = deg_to_rad(turn_rate_deg) * delta
    angle = clamp(angle, -max_turn, max_turn)
    rotation += angle

func _acquire_target() -> Node2D:
    var tree := get_tree()
    if tree == null:
        return null
    var group_to_seek := "enemy" if shooter_group == "player" else "player"
    var best: Node2D = null
    var best_d: float = 1e12
    for n in tree.get_nodes_in_group(group_to_seek):
        if not (n is Node2D):
            continue
        var p2d: Node2D = n as Node2D
        var d: float = (p2d.global_position - global_position).length()
        if d < homing_range and d < best_d:
            # For HEAT mode we could prefer higher heat_signature; emulate via exported property if present
            best = n
            best_d = d
    return best

func _on_body_entered(body: Node) -> void:
    if body == shooter:
        return
    if shooter_group != "" and body.is_in_group(shooter_group):
        return
    if body.has_node("Health"):
        var h := body.get_node("Health") as Node
        if h and h.has_method("apply_damage"):
            h.apply_damage(damage)
    elif body.has_method("apply_damage"):
        body.apply_damage(damage)
    _explode_and_free()

func _explode_and_free() -> void:
    var ps := preload("res://scenes/Explosion.tscn").instantiate()
    get_parent().add_child(ps)
    ps.global_position = global_position
    ps.emitting = true
    queue_free()