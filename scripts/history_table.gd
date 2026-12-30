extends VBoxContainer

signal ply_selected(ply: int)
const Rating = preload("res://scripts/move_rating.gd")
var scroll: ScrollContainer
var rows: VBoxContainer
var row_map: Dictionary = {}
var order: Array = []
var last_count := 0
var last_selected := -2

func _ready() -> void:
    add_theme_constant_override("separation", 2)
    var header := HBoxContainer.new()
    header.add_theme_constant_override("separation", 4)
    add_child(header)
    header.add_child(_number_label("Turn"))
    for name_ in ["White","Black"]:
        var label := Label.new()
        label.text = name_
        label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        label.add_theme_font_size_override("font_size", 12)
        label.modulate = Color("#b8c7d0")
        header.add_child(label)
    scroll = ScrollContainer.new()
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    add_child(scroll)
    rows = VBoxContainer.new()
    rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    rows.add_theme_constant_override("separation", 1)
    scroll.add_child(rows)

func _number_label(text: String) -> Label:
    var label := Label.new()
    label.text = text
    label.custom_minimum_size.x = 40
    label.add_theme_font_size_override("font_size", 12)
    label.modulate = Color("#b8c7d0")
    return label

func _new_row(number: int) -> Dictionary:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 4)
    rows.add_child(row)
    row.add_child(_number_label(str(number) + "."))
    var cells := {}
    for color in ["w","b"]:
        var button := Button.new()
        button.toggle_mode = true
        button.alignment = HORIZONTAL_ALIGNMENT_LEFT
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.clip_text = true
        button.custom_minimum_size.y = 27
        button.add_theme_font_size_override("font_size", 14)
        button.add_theme_constant_override("outline_size", 1)
        button.add_theme_color_override("font_outline_color", Color("#e5d6bd"))
        button.pressed.connect(func():
            if button.has_meta("ply"): ply_selected.emit(int(button.get_meta("ply")))
        )
        row.add_child(button)
        cells[color] = button
    return {"row":row,"cells":cells}

func sync(history: Array, selected: int, following: bool, grade_filter: String = "") -> void:
    if rows == null: return
    var groups := {}
    var new_order: Array = []
    for i in range(history.size()):
        var item: Dictionary = history[i]
        var number := int(item.before.get("full", int(i/2)+1))
        var color: String = item.before.get("turn", "w" if i%2 == 0 else "b")
        if grade_filter != "" and item.grade != grade_filter: continue
        if not groups.has(number):
            groups[number] = {}
            new_order.append(number)
        groups[number][color] = {"ply":i,"san":item.san,"grade":item.grade}
    for number in row_map.keys():
        if not groups.has(number):
            var old: Control = row_map[number].row
            rows.remove_child(old)
            old.queue_free()
            row_map.erase(number)
    for row_index in range(new_order.size()):
        var number: int = new_order[row_index]
        if not row_map.has(number): row_map[number] = _new_row(number)
        var row_data: Dictionary = row_map[number]
        rows.move_child(row_data.row, row_index)
        for color in ["w","b"]:
            var button: Button = row_data.cells[color]
            var data: Dictionary = groups[number].get(color,{})
            if data.is_empty():
                button.text = "—"
                button.disabled = true
                button.set_pressed_no_signal(false)
                if button.has_meta("ply"): button.remove_meta("ply")
                button.tooltip_text = "No move yet"
            else:
                var ply: int = data.ply
                var grade: String = data.grade
                var icon: String = "" if grade == "Book" else str(Rating.ICONS.get(grade,""))
                var text := str(data.san) + ("  " + icon if icon != "" else "")
                if button.text != text: button.text = text
                button.disabled = false
                button.set_meta("ply",ply)
                button.tooltip_text = ("White" if color == "w" else "Black") + " · " + str(number) + ". " + str(data.san) + " · " + grade
                button.set_pressed_no_signal(ply == selected)
                button.add_theme_color_override("font_color", Color(Rating.COLORS.get(grade,"#e5d6bd")).lightened(0.35))
                button.add_theme_color_override("font_outline_color", Color(Rating.COLORS.get(grade,"#e5d6bd")).lightened(0.35))
                if grade == "Book": button.icon = Rating.book_icon()
    order = new_order
    if following and history.size() != last_count:
        _scroll_to.call_deferred(history.size()-1)
    elif not following and selected >= 0 and selected != last_selected:
        _scroll_to.call_deferred(selected)
    last_count = history.size()
    last_selected = selected

func _scroll_to(ply: int) -> void:
    if ply < 0: return
    for data in row_map.values():
        for button: Button in data.cells.values():
            if button.has_meta("ply") and int(button.get_meta("ply")) == ply:
                scroll.ensure_control_visible(button)
                return
