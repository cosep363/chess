extends Window

signal action_requested(action: String)
var data: Dictionary
var reduced_motion := false

func _ready() -> void:
    title = "Game result"
    borderless = true
    size = Vector2i(560, 520)
    min_size = Vector2i(460, 440)
    transient = true
    exclusive = true
    close_requested.connect(func(): action_requested.emit("final"))
    preload("res://scripts/ui_surfaces.gd").window_surface(self)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for edge in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(edge, 20)
    add_child(margin)
    if get_parent() is Control: margin.theme = get_parent().theme
    if not reduced_motion:
        margin.pivot_offset = Vector2(size) / 2
        margin.modulate.a = 0
        margin.scale = Vector2.ONE * 0.96
        var enter := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
        enter.tween_property(margin, "modulate:a", 1.0, 0.17)
        enter.tween_property(margin, "scale", Vector2.ONE, 0.17)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 10)
    margin.add_child(box)
    var header := HBoxContainer.new()
    box.add_child(header)
    if data.has("coach"):
        header.add_child(preload("res://scripts/coach_portrait.gd").new(data.coach, 64))
    var heading := Label.new()
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    heading.text = data.heading
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 26)
    heading.add_theme_color_override("font_color", Color("#e6ce9f"))
    heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    header.add_child(heading)
    var close := Button.new()
    close.text = "✕"
    close.flat = true
    close.tooltip_text = "Close (Esc)"
    close.pressed.connect(func(): action_requested.emit("final"))
    header.add_child(close)
    var info := Label.new()
    info.text = str(data.player) + "  ·  " + str(data.opponent) + "\n" + str(data.moves) + (" move played" if data.moves == 1 else " moves played")
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    box.add_child(info)
    box.add_child(HSeparator.new())
    var summary := RichTextLabel.new()
    summary.text = "Coach summary\n" + str(data.summary)
    summary.size_flags_vertical = Control.SIZE_EXPAND_FILL
    box.add_child(summary)
    var actions := HFlowContainer.new()
    box.add_child(actions)
    for item in data.actions:
        var button := Button.new()
        button.text = item[0]
        button.pressed.connect(func(): action_requested.emit(item[1]))
        actions.add_child(button)
        if item[1] == "review":
            preload("res://scripts/ui_surfaces.gd").primary(button)
    if actions.get_child_count() > 0: actions.get_child(0).grab_focus.call_deferred()

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        action_requested.emit("final")
        set_input_as_handled()
