extends RefCounted

static func window_surface(window: Window) -> void:
    var panel := Panel.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#332922")
    style.border_color = Color("#615147")
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    panel.add_theme_stylebox_override("panel", style)
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    window.add_child(panel)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

static func primary(button: Button) -> void:
    for state in ["normal","hover","pressed"]:
        var style := StyleBoxFlat.new()
        style.bg_color = {"normal":Color("#70594a"), "hover":Color("#438486"), "pressed":Color("#604c3f")}[state]
        style.set_corner_radius_all(8)
        style.set_content_margin_all(10)
        button.add_theme_stylebox_override(state, style)
static func action(button: Button, tint: Color, reduce: bool = false) -> void:
    for state in ["normal","hover","pressed","disabled"]:
        var box := StyleBoxFlat.new()
        box.bg_color = tint.darkened({"normal":0.53,"hover":0.36,"pressed":0.62,"disabled":0.78}[state])
        box.border_color = tint.darkened(0.12 if state != "disabled" else 0.60)
        box.set_border_width_all(1)
        box.set_corner_radius_all(8)
        box.content_margin_left = 10
        box.content_margin_right = 10
        box.content_margin_top = 6
        box.content_margin_bottom = 6
        box.shadow_color = Color(0,0,0,0.20)
        box.shadow_size = 2
        box.shadow_offset = Vector2(0,2)
        button.add_theme_stylebox_override(state,box)
    var focus := StyleBoxFlat.new()
    focus.draw_center = false
    focus.border_color = Color("#f4d9a0")
    focus.set_border_width_all(2)
    focus.set_corner_radius_all(8)
    button.add_theme_stylebox_override("focus",focus)
    if reduce: return
    var animate := func(amount: float):
        if button.has_meta("action_tween"):
            var old: Tween = button.get_meta("action_tween")
            if old != null and old.is_valid(): old.kill()
        button.pivot_offset = button.size/2
        var tween := button.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
        button.set_meta("action_tween",tween)
        tween.tween_property(button,"scale",Vector2.ONE*amount,0.10)
    button.mouse_entered.connect(func(): animate.call(1.025))
    button.mouse_exited.connect(func(): animate.call(1.0))
    button.button_down.connect(func(): animate.call(0.98))
    button.button_up.connect(func(): animate.call(1.025 if button.is_hovered() else 1.0))
