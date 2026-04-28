extends RigidBody2D

@export var thrust_power: float = 200.0
@export var torque_power: float = 1600.0
@export var keep_distance: float = 350.0
@export var max_speed: float = 550.0
@export var heat_signature: float = 1.0
# sprite's nose offset relative to +X (right). Up-facing sprite => -PI/2
@export var nose_offset: float = -PI/2
@export var max_health: float = 100.0
var health: float = 100.0

func apply_damage(amount: float, _from: Node) -> void:
    health -= amount
    if health <= 0.0:
        _die()

func _die() -> void:
    var exp_scene := preload("res://scenes/Explosion.tscn")
    var exp := exp_scene.instantiate()
    exp.global_position = global_position
    get_parent().add_child(exp)
    queue_free()
var modules: Array[Module] = []

func _ready() -> void:
    _connect_health()

    gravity_scale = 0.0
    linear_damp = 0.2
    angular_damp = 0.2
    _install_modules()

func _physics_process(delta: float) -> void:
    _steer_towards_player()
    for m: Module in modules:
        m.process_module(self, {}, delta)
    if linear_velocity.length() > max_speed:
        linear_velocity = linear_velocity.normalized() * max_speed

func _steer_towards_player() -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player == null or not (player is Node2D):
        return
    var p2d := player as Node2D
    var to_target: Vector2 = (p2d.global_position - global_position)

    # Rotate towards target
    var desired_angle: float = (p2d.global_position - global_position).angle() - (0.0) - nose_offset
    var angle_diff: float = wrapf(desired_angle - global_rotation, -PI, PI)
    apply_torque(angle_diff * torque_power)

    # Move: approach until keep_distance, then ease
    var dist: float = to_target.length()
    var forward: Vector2 = _forward()
    var thrust: float = clamp((dist - keep_distance) / keep_distance, -0.5, 1.0)
    apply_central_force(forward * thrust_power * thrust)

func _install_modules() -> void:
    var gun := EnemyWeaponModule.new()
    add_module(gun)

func add_module(m: Module) -> void:
    modules.append(m)
    if not has_node("Modules"):
        var n := Node.new()
        n.name = "Modules"
        add_child(n)
    get_node("Modules").add_child(m)

# Visual flash similar to player's
func flash_muzzle() -> void:
    if has_node("Sprite"):
        var s: Sprite2D = $Sprite
        var orig: Color = s.modulate
        s.modulate = Color(1,1,1,1)
        await get_tree().process_frame
        s.modulate = orig

func _connect_health() -> void:
    if has_node("Health"):
        var h: Node = $Health
        if h and not h.is_connected("died", Callable(self, "_on_died")):
            h.connect("died", Callable(self, "_on_died"))

func _on_died() -> void:
    _spawn_explosion()
    queue_free()

func _spawn_explosion() -> void:
    var ps := preload("res://scenes/Explosion.tscn").instantiate()
    get_parent().add_child(ps)
    ps.global_position = global_position
    ps.emitting = true


func _forward() -> Vector2:
    return Vector2.RIGHT.rotated(global_rotation + nose_offset)

func _nose_position(offset: float = 20.0) -> Vector2:
    return global_position + _forward() * offset
