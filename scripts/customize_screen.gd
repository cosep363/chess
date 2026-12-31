extends ColorRect
# Character editor. Changes are only kept when the player presses Save.

signal saved

const Art = preload("res://scripts/character_art.gd")
const FifuProfile = preload("res://scripts/fifu_profile.gd")
var profile_path := FifuProfile.default_path()
var look: Dictionary = {}
var full_view: TextureRect
var icon_view: TextureRect
var values: Dictionary = {}
var status: Label
var previous_focus: Control

func _ready() -> void:
    previous_focus = get_viewport().gui_get_focus_owner()
    color = Color("#000000d0")
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    look = Art.complete(FifuProfile.open(profile_path).look)
    var scroll := ScrollContainer.new()
    add_child(scroll)
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    var center := CenterContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.add_child(center)
    var panel := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#1c1410")
    style.border_color = Color("#c9a45a")
    style.set_border_width_all(2)
    style.set_corner_radius_all(6)
    style.set_content_margin_all(18)
    panel.add_theme_stylebox_override("panel", style)
    center.add_child(panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 12)
    panel.add_child(box)
    var title := _label("Customize Player", 26)
    title.add_theme_color_override("font_color", Color("#d9bb92"))
    box.add_child(title)
    var columns := HFlowContainer.new()
    columns.custom_minimum_size.x = 300 if size.x < 640 else 540
    columns.alignment = FlowContainer.ALIGNMENT_CENTER
    columns.add_theme_constant_override("h_separation", 24)
    columns.add_theme_constant_override("v_separation", 12)
    box.add_child(columns)
    var preview := HBoxContainer.new()
    preview.add_theme_constant_override("separation", 8)
    columns.add_child(preview)
    full_view = _picture(preview, Vector2(150, 315))
    icon_view = _picture(preview, Vector2(72, 72))
    icon_view.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
    var controls := VBoxContainer.new()
    controls.add_theme_constant_override("separation", 6)
    controls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    columns.add_child(controls)
    var first: Button
    for part in Art.PARTS:
        var key: String = part[0]
        controls.add_child(_label(part[1], 14))
        var row := HBoxContainer.new()
        controls.add_child(row)
        var back := _button("◀", cycle.bind(key, -1))
        back.tooltip_text = "Previous " + str(part[1]).to_lower()
        row.add_child(back)
        var value := _label("", 17)
        value.custom_minimum_size.x = 150
        value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        row.add_child(value)
        values[key] = value
        var forward := _button("▶", cycle.bind(key, 1))
        forward.tooltip_text = "Next " + str(part[1]).to_lower()
        row.add_child(forward)
        if first == null: first = forward
    status = _label("", 14)
    box.add_child(status)
    var actions := HBoxContainer.new()
    actions.alignment = BoxContainer.ALIGNMENT_CENTER
    actions.add_theme_constant_override("separation", 12)
    box.add_child(actions)
    actions.add_child(_button("Cancel", close))
    actions.add_child(_button("Save", save))
    _show_look()
    first.grab_focus()

func _label(text: String, points: int) -> Label:
    var label := Label.new()
    label.text = text
    label.add_theme_font_size_override("font_size", points)
    label.add_theme_color_override("font_color", Color("#efe2c4"))
    return label

func _button(text: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(44, 40) if text.length() == 1 else Vector2(120, 42)
    button.pressed.connect(action)
    return button

func _picture(parent: Node, side: Vector2) -> TextureRect:
    var picture := TextureRect.new()
    picture.custom_minimum_size = side
    picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    parent.add_child(picture)
    return picture

func cycle(key: String, step: int) -> void:
    for part in Art.PARTS:
        if part[0] == key: look[key] = posmod(int(look[key]) + step, part[2].size())
    status.text = ""
    _show_look()

func _show_look() -> void:
    full_view.texture = Art.texture(look, 630, "full")
    icon_view.texture = Art.texture(look, 144)
    for key in values: values[key].text = Art.option_name(key, look[key])

func save() -> void:
    var career = FifuProfile.open(profile_path)
    career.look = look.duplicate()
    var error: Error = career.save()
    if error != OK:
        status.text = "Could not save: " + error_string(error)
        return
    saved.emit()
    close()

func close() -> void:
    if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree(): previous_focus.grab_focus()
    queue_free()

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        close()
