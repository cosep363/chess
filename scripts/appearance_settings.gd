extends Window

signal preferences_changed
const Appearance = preload("res://scripts/board_appearance.gd")
var service
var content: VBoxContainer
var board_buttons: Array[Button] = []
var piece_buttons: Array[Button] = []

func _ready() -> void:
    title = "Gameplay & appearance"
    size = Vector2i(600, 690)
    min_size = Vector2i(380, 360)
    transient = true
    exclusive = true
    close_requested.connect(queue_free)
    preload("res://scripts/ui_surfaces.gd").window_surface(self)
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    add_child(scroll)
    if get_parent() is Control: scroll.theme = get_parent().theme
    var margin := MarginContainer.new()
    margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    for edge in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(edge, 18)
    scroll.add_child(margin)
    content = VBoxContainer.new()
    content.add_theme_constant_override("separation", 10)
    margin.add_child(content)
    _build()

func heading(text: String) -> void:
    var label := Label.new()
    label.text = text
    label.add_theme_font_size_override("font_size", 20)
    content.add_child(label)

func check(text: String, property: String) -> void:
    var button := CheckButton.new()
    button.text = text
    button.button_pressed = service.get(property)
    button.toggled.connect(func(value):
        service.set(property, value)
        _save()
    )
    content.add_child(button)

func _save() -> void:
    service.save_preferences()
    preferences_changed.emit()

func _build() -> void:
    for child in content.get_children():
        content.remove_child(child)
        child.queue_free()
    board_buttons.clear()
    piece_buttons.clear()
    heading("Gameplay")
    check("Enable premoves", "premoves_enabled")
    check("Show engine evaluation", "show_evaluation")
    check("Hide evaluation in FIFU Tournament", "hide_competitive_eval")
    check("Show captured pieces", "show_captures")
    check("Show material advantage", "show_material")
    content.add_child(HSeparator.new())
    heading("Board theme")
    var grid := GridContainer.new()
    grid.columns = 2
    content.add_child(grid)
    for i in range(Appearance.THEMES.size()):
        var button := Button.new()
        button.text = Appearance.THEMES[i][0]
        button.toggle_mode = true
        button.button_pressed = i == service.board_theme
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.icon = _preview_icon(i)
        button.expand_icon = false
        button.pressed.connect(_select_board.bind(i))
        grid.add_child(button)
        board_buttons.append(button)
    content.add_child(HSeparator.new())
    heading("Piece style")
    for i in range(Appearance.PIECES.size()):
        var row := HBoxContainer.new()
        content.add_child(row)
        var button := Button.new()
        button.text = Appearance.PIECES[i]
        button.toggle_mode = true
        button.button_pressed = i == service.piece_style
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.pressed.connect(_select_pieces.bind(i))
        row.add_child(button)
        piece_buttons.append(button)
        for piece in ["K","Q","R","B","N","P"]:
            var icon := TextureRect.new()
            icon.texture = load(Appearance.piece_path(i, piece))
            icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            icon.custom_minimum_size = Vector2(27,27)
            icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
            row.add_child(icon)
    content.add_child(HSeparator.new())
    heading("Motion")
    check("Move animations", "move_animations")
    check("Drag animations", "drag_animations")
    check("Endgame handshake", "handshake_enabled")
    check("Reduced motion", "reduced_motion")
    var reset := Button.new()
    reset.text = "Reset to defaults"
    reset.pressed.connect(_reset)
    content.add_child(reset)
    var close := Button.new()
    close.text = "Done"
    close.pressed.connect(queue_free)
    content.add_child(close)

func _preview_icon(index: int) -> Texture2D:
    var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
    var palette: Array = Appearance.THEMES[index]
    image.fill(Color(palette[1]))
    image.fill_rect(Rect2i(16,0,16,16), Color(palette[2]))
    image.fill_rect(Rect2i(0,16,16,16), Color(palette[2]))
    return ImageTexture.create_from_image(image)

func _select_board(index: int) -> void:
    service.board_theme = index
    for i in range(board_buttons.size()): board_buttons[i].set_pressed_no_signal(i == index)
    _save()

func _select_pieces(index: int) -> void:
    service.piece_style = index
    for i in range(piece_buttons.size()): piece_buttons[i].set_pressed_no_signal(i == index)
    _save()

func _reset() -> void:
    for pair in [["premoves_enabled",true],["show_evaluation",true],["hide_competitive_eval",true],
        ["show_captures",true],["show_material",true],["board_theme",0],["piece_style",0],
        ["move_animations",true],["drag_animations",true],["handshake_enabled",true],["reduced_motion",false]]:
        service.set(pair[0],pair[1])
    _save()
    _build()
