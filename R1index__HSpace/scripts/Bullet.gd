extends Area2D

@export var speed: float = 900.0
@export var lifetime: float = 1.2
@export var damage: float = 20.0

var _age: float = 0.0
var shooter: Node = null
var shooter_group: StringName = ""
var _dir: Vector2 = Vector2.ZERO

func _ready() -> void:
    monitoring = true
    set_deferred("monitoring", true)
    if shooter:
        if shooter.is_in_group("player"):
            shooter_group = "player"
        elif shooter.is_in_group("enemy"):
            shooter_group = "enemy"
    # initial direction from rotation
    _dir = Vector2.RIGHT.rotated(global_rotation)
    body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
    position += _dir * speed * delta
    _age += delta
    if _age >= lifetime:
        queue_free()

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
    queue_free()
