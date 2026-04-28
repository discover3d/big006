extends RigidBody2D

@export var thrust_power: float = 250.0
@export var torque_power: float = 2000.0
@export var max_speed: float = 600.0
@export var heat_signature: float = 1.0
# sprite's nose offset relative to +X (right). Up-facing sprite => -PI/2
@export var nose_offset: float = -PI/2
# Camera zoom settings
@export var zoom_min: float = 0.6
@export var zoom_max: float = 2.0
@export var zoom_step: float = 0.1
@export var zoom_lerp_speed: float = 6.0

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
var _target_zoom: float = 1.5

func _ready() -> void:
    _connect_health()

    _install_default_modules()
    # Ensure camera exists and smoothing is on
    if has_node("Camera2D"):
        var cam: Camera2D = $Camera2D
        cam.make_current()
        cam.position_smoothing_enabled = true
        cam.position_smoothing_speed = 5.0
        cam.zoom = Vector2(_target_zoom, _target_zoom)

func _physics_process(delta: float) -> void:
    var ctx: Dictionary = _read_input()
    var turn: float = float(ctx.get("turn", 0.0))
    if abs(turn) > 0.001:
        apply_torque(torque_power * turn)

    for m: Module in modules:
        m.process_module(self, ctx, delta)

    if linear_velocity.length() > max_speed:
        linear_velocity = linear_velocity.normalized() * max_speed

    # Smooth zoom towards target
    if has_node("Camera2D"):
        var cam: Camera2D = $Camera2D
        var tz: float = clamp(_target_zoom, zoom_min, zoom_max)
        cam.zoom = cam.zoom.lerp(Vector2(tz, tz), delta * zoom_lerp_speed)

func _unhandled_input(_event: InputEvent) -> void:
    if Input.is_action_just_pressed("zoom_in"):
        _set_target_zoom(_target_zoom - zoom_step)
    if Input.is_action_just_pressed("zoom_out"):
        _set_target_zoom(_target_zoom + zoom_step)
    if Input.is_action_just_pressed("zoom_reset"):
        _set_target_zoom(1.5)

func _set_target_zoom(v: float) -> void:
    _target_zoom = clamp(v, zoom_min, zoom_max)

func _read_input() -> Dictionary:
    var turn: float = 0.0
    if Input.is_action_pressed("turn_left"):
        turn -= 1.0
    if Input.is_action_pressed("turn_right"):
        turn += 1.0

    return {
        "thrust": Input.get_action_strength("thrust"),
        "turn": turn,
        "fire": Input.is_action_just_pressed("fire")
    }

func _install_default_modules() -> void:
    var engine := EngineModule.new()
    var weapon := WeaponModule.new()
    var shield := ShieldModule.new()
    add_module(engine)
    add_module(weapon)
    add_module(shield)

func add_module(m: Module) -> void:
    modules.append(m)
    get_node("Modules").add_child(m)
    m.on_added(self)

func remove_module(m: Module) -> void:
    if m in modules:
        modules.erase(m)
        m.on_removed(self)
        m.queue_free()

func flash_muzzle() -> void:
    var s: Sprite2D = $Sprite
    var orig_mod: Color = s.modulate
    s.modulate = Color(1,1,1,1)
    await get_tree().process_frame
    s.modulate = orig_mod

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
