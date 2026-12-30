extends Button
var tint := Color("#527fab")
var motion := true
var anim: Tween

func configure(color: Color, reduce: bool = false) -> void:
    tint = color
    motion = not reduce
    for state in ["normal","hover","pressed","disabled"]:
        var box := StyleBoxFlat.new()
        box.bg_color = Color({"normal":"#241b15","hover":"#3a2b20","pressed":"#4a3727","disabled":"#1b1512"}[state])
        box.border_color = Color("#8a6e4e") if state != "disabled" else Color("#5a4e46")
        box.set_border_width_all(1)
        box.set_corner_radius_all(6)
        box.content_margin_left = 12
        box.content_margin_right = 12
        box.content_margin_top = 8
        box.content_margin_bottom = 8
        box.shadow_color = Color(0,0,0,0.22)
        box.shadow_size = 3 if state == "normal" else 1
        box.shadow_offset = Vector2(0,2)
        add_theme_stylebox_override(state,box)
    var focus := StyleBoxFlat.new()
    focus.draw_center = false
    focus.border_color = Color("#f4d9a0")
    focus.set_border_width_all(2)
    focus.set_corner_radius_all(6)
    add_theme_stylebox_override("focus",focus)

func _ready() -> void:
    mouse_entered.connect(func(): _animate(1.012))
    mouse_exited.connect(func(): _animate(1.0))
    button_down.connect(func(): _animate(0.98))
    button_up.connect(func(): _animate(1.025 if is_hovered() else 1.0))
    resized.connect(func(): pivot_offset = size/2)

func _animate(amount: float) -> void:
    if not motion: return
    if anim != null and anim.is_valid(): anim.kill()
    anim = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    anim.tween_property(self,"scale",Vector2.ONE*amount,0.10)

func _exit_tree() -> void:
    if anim != null and anim.is_valid(): anim.kill()
