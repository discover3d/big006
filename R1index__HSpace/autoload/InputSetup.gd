extends Node

func _ready() -> void:
    _ensure_actions()

func _ensure_actions() -> void:
    var actions := {
        "thrust": [
            {"type": "key", "scancode": KEY_W},
            {"type": "key", "scancode": KEY_UP},
        ],
        "turn_left": [
            {"type": "key", "scancode": KEY_A},
            {"type": "key", "scancode": KEY_LEFT},
            {"type": "joy", "button": JOY_BUTTON_LEFT_SHOULDER},
        ],
        "turn_right": [
            {"type": "key", "scancode": KEY_D},
            {"type": "key", "scancode": KEY_RIGHT},
            {"type": "joy", "button": JOY_BUTTON_RIGHT_SHOULDER},
        ],
        "fire": [
            {"type": "key", "scancode": KEY_SPACE},
            {"type": "joy", "button": JOY_BUTTON_A},
        ],
        "zoom_in": [
            {"type": "key", "scancode": KEY_EQUAL},
            {"type": "key", "scancode": KEY_KP_ADD},
            {"type": "mouse_button", "button": MOUSE_BUTTON_WHEEL_UP},
        ],
        "zoom_out": [
            {"type": "key", "scancode": KEY_MINUS},
            {"type": "key", "scancode": KEY_KP_SUBTRACT},
            {"type": "mouse_button", "button": MOUSE_BUTTON_WHEEL_DOWN},
        ],
        "zoom_reset": [
            {"type": "key", "scancode": KEY_0},
            {"type": "key", "scancode": KEY_KP_0},
        ],
        # Rocket control (player-guided)
        "rocket_left": [
            {"type": "key", "scancode": KEY_Q}
        ],
        "rocket_right": [
            {"type": "key", "scancode": KEY_E}
        ],
        "rocket_boost": [
            {"type": "key", "scancode": KEY_SHIFT}
        ],
    }

    for action in actions.keys():
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for ev in InputMap.action_get_events(action):
            InputMap.action_erase_event(action, ev)
        for bind in actions[action]:
            var ev: InputEvent
            if bind.type == "key":
                var kev := InputEventKey.new()
                kev.physical_keycode = bind.scancode
                ev = kev
            elif bind.type == "joy":
                var jev := InputEventJoypadButton.new()
                jev.button_index = bind.button
                ev = jev
            elif bind.type == "mouse_button":
                var mev := InputEventMouseButton.new()
                mev.button_index = bind.button
                ev = mev
            InputMap.action_add_event(action, ev)
