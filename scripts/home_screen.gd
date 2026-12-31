extends Control
signal play_requested
signal load_requested
signal settings_requested
signal preview_requested(index: int)
signal selection_changed

const Coach = preload("res://scripts/coach.gd")
const Catalog = preload("res://scripts/experience_catalog.gd")
const ButtonStyle = preload("res://scripts/polished_button.gd")
const MODES := ["Play vs Bot","Play vs Coach","Local 1v1","FIFU Tournament"]
const DETAILS := ["Choose a practice opponent","Learn from an Coach","Two players, one board","Swiss-style championship"]
const COLORS := ["#538fc7","#9a7cdb","#55a87c","#c49a50"]
var profile
var reduced := false
var cards: Array = []
var body: VBoxContainer
var title_label: Label
var emblem_control: Control
var mode_grid: GridContainer
var time_picker: OptionButton
var side_picker: OptionButton
var setup_face: Control
const PlayerCard = preload("res://scripts/player_card.gd")
const CustomizeScreen = preload("res://scripts/customize_screen.gd")
const CharacterArt = preload("res://scripts/character_art.gd")
var career_path := CustomizeScreen.FifuProfile.default_path()
var customize_button: Button
var customize_screen: Control
const StatsScreen = preload("res://scripts/stats_screen.gd")
var stats_button: Button
var stats_screen: Control
var setup: VBoxContainer
var name_edit: LineEdit
var opponent_edit: LineEdit
var local_box: VBoxContainer
var choice_button: Button
var choice_label: Label
var picker_overlay: Control
var play: Button
var load_button: Button
var last_columns := 0
var start_pending := false
var notice: Label

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.material = ShaderMaterial.new()
    bg.material.shader = preload("res://assets/home_background.gdshader")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(bg)
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    add_child(scroll)
    var center := CenterContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.add_child(center)
    var margin := MarginContainer.new()
    for edge in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(edge,22)
    center.add_child(margin)
    body = VBoxContainer.new()
    body.custom_minimum_size.x = 300
    body.add_theme_constant_override("separation",16)
    margin.add_child(body)
    var header := HBoxContainer.new()
    body.add_child(header)
    var emblem = preload("res://scripts/home_emblem.gd").new()
    emblem_control = emblem
    emblem.custom_minimum_size = Vector2(54,54)
    emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
    header.add_child(emblem)
    var title := _label("Chess Coach Lab",32,"#f0e4cd")
    title_label = title
    var serif := SystemFont.new()
    serif.font_names = PackedStringArray(["Georgia","Cambria","DejaVu Serif","serif"])
    title.add_theme_font_override("font", serif)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var settings := _button("Settings",Color("#538fc7"))
    settings.pressed.connect(func(): settings_requested.emit())
    header.add_child(settings)
    body.add_child(_label("Choose your board. Choose your opponent.",15,"#bdcbd2"))
    var name_row := HBoxContainer.new()
    body.add_child(name_row)
    name_row.add_child(_label("Player name",15,"#e5d5ba"))
    name_edit = LineEdit.new()
    name_edit.max_length = 24
    name_edit.placeholder_text = "Player"
    name_edit.text = profile.player
    name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name_edit.text_changed.connect(func(t): profile.player = t)
    name_row.add_child(name_edit)
    body.add_child(_label("Game mode",18,"#e5d5ba"))
    mode_grid = GridContainer.new()
    mode_grid.add_theme_constant_override("h_separation",8)
    mode_grid.add_theme_constant_override("v_separation",8)
    mode_grid.size_flags_horizontal = Control.SIZE_FILL
    body.add_child(mode_grid)
    var lessons := _button("♘  Tutorials",Color("#c9a24a"))
    lessons.custom_minimum_size.x = 300
    lessons.size_flags_horizontal = Control.SIZE_FILL
    lessons.pressed.connect(func():
        var screen = preload("res://scripts/tutorial.gd").new()
        screen.game = get_parent()
        screen.audio = get_parent().get("audio")
        add_child(screen))
    mode_grid.add_child(lessons)
    time_picker = OptionButton.new()
    var controls: Array = preload("res://scripts/chess_clock.gd").CONTROLS
    for control in controls:
        time_picker.add_item("Time control · " + ("Untimed" if control == "" else control))
    time_picker.select(maxi(0, controls.find(profile.time_control)))
    time_picker.item_selected.connect(func(i): profile.time_control = controls[i])
    body.add_child(time_picker)
    for i in range(4):
        var card = _button(MODES[i] + "\n" + DETAILS[i],Color(COLORS[i]))
        card.clip_text = true
        card.custom_minimum_size = Vector2(300,66)
        card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        card.alignment = HORIZONTAL_ALIGNMENT_LEFT
        card.toggle_mode = true
        card.pressed.connect(_select_mode.bind(i))
        card.pressed.connect(_open_setup.bind(i))
        mode_grid.add_child(card)
        cards.append(card)
    setup = VBoxContainer.new()
    body.add_child(setup)
    choice_label = _label("",15,"#c6d5dd")
    choice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    setup.add_child(choice_label)
    choice_button = _button("Choose",Color("#9476ce"))
    choice_button.custom_minimum_size.x = 340
    choice_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    choice_button.pressed.connect(_open_picker)
    setup.add_child(choice_button)
    side_picker = OptionButton.new()
    for text in ["Play as White","Play as Black","Random color"]: side_picker.add_item(text)
    side_picker.select(profile.ai_color)
    side_picker.item_selected.connect(func(i): profile.ai_color = i)
    setup.add_child(side_picker)
    local_box = VBoxContainer.new()
    setup.add_child(local_box)
    local_box.add_child(_label("Second player",15,"#c6d5dd"))
    opponent_edit = LineEdit.new()
    opponent_edit.text = profile.opponent
    opponent_edit.placeholder_text = "Player 2"
    opponent_edit.max_length = 24
    opponent_edit.text_changed.connect(func(t): profile.opponent = t)
    local_box.add_child(opponent_edit)
    var colors := OptionButton.new()
    for text in ["First player is White","First player is Black","Random colors"]: colors.add_item(text)
    colors.select(profile.color)
    colors.item_selected.connect(func(i): profile.color = i)
    local_box.add_child(colors)
    var rotate := CheckButton.new()
    rotate.text = "Rotate board after each turn"
    rotate.button_pressed = profile.pass_play
    rotate.toggled.connect(func(v): profile.pass_play = v)
    local_box.add_child(rotate)
    play = _button("Play",Color("#59b481"))
    play.custom_minimum_size.x = 340
    play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    play.custom_minimum_size.y = 45
    play.pressed.connect(func():
        if start_pending: return
        start_pending = true
        profile.save_profile()
        play_requested.emit()
    )
    body.add_child(play)
    load_button = _button("Load saved game",Color("#538fc7"))
    load_button.custom_minimum_size.x = 340
    load_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    load_button.pressed.connect(func(): load_requested.emit())
    body.add_child(load_button)
    notice = _label("",14,"#e8cb91")
    body.add_child(notice)
    resized.connect(_resize)
    _resize()
    _select_mode(profile.mode)
    _victorian(settings, lessons)
    _select_mode(profile.mode)
    _build_setup_popup()

var setup_overlay: ColorRect

const GILT := Color("#c9a45a")
const PARCHMENT := Color("#efe2c4")

func _plate(fill: Color, border: int, pad: int) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = fill
    box.border_color = GILT
    box.set_border_width_all(border)
    box.set_corner_radius_all(3)
    box.set_content_margin_all(pad)
    box.shadow_color = Color(0, 0, 0, 0.45)
    box.shadow_size = 6
    return box

func _flourish() -> Control:
    var line := Control.new()
    line.custom_minimum_size.y = 16
    line.mouse_filter = Control.MOUSE_FILTER_IGNORE
    line.draw.connect(func():
        var mid := line.size / 2.0
        for side in [-1.0, 1.0]:
            line.draw_line(mid + Vector2(side * 22, 0), mid + Vector2(side * mid.x * 0.85, 0), GILT, 1.0, true)
            line.draw_arc(mid + Vector2(side * 16, 0), 5.0, 0, TAU, 20, GILT, 1.5, true)
        line.draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -7), mid + Vector2(7, 0), mid + Vector2(0, 7), mid + Vector2(-7, 0)]), GILT))
    return line

const TAN := Color("#d9bb92")
const INK := Color("#1a1310")
var hero: Control
var welcome: Label

# Menu rail on the left, artwork and greeting on the right.
func _victorian(settings: Button, lessons: Button) -> void:
    var serif := SystemFont.new()
    serif.font_names = PackedStringArray(["Cormorant Garamond","Palatino Linotype","Book Antiqua","Georgia","DejaVu Serif","serif"])
    var look := Theme.new()
    look.default_font = serif
    theme = look
    var old: Node = body
    while old.get_parent() != self: old = old.get_parent()
    var root := HBoxContainer.new()
    root.add_theme_constant_override("separation", 0)
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var rail := PanelContainer.new()
    var wood := _plate(Color("#17110e"), 0, 22)
    wood.border_width_right = 2
    wood.set_corner_radius_all(0)
    rail.add_theme_stylebox_override("panel", wood)
    rail.custom_minimum_size.x = 344
    root.add_child(rail)
    var scroll := ScrollContainer.new()
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    rail.add_child(scroll)
    body.reparent(scroll, false)
    old.hide()
    body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 8)
    var header := title_label.get_parent()
    header.alignment = BoxContainer.ALIGNMENT_CENTER
    title_label.text = "CHESS"
    title_label.size_flags_horizontal = Control.SIZE_FILL
    title_label.add_theme_font_override("font", serif)
    title_label.add_theme_color_override("font_color", TAN)
    var edition := _label("GRANDMASTER EDITION", 13, "#b89a74")
    edition.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    body.add_child(edition)
    body.move_child(edition, header.get_index() + 1)
    var ornament := _flourish()
    body.add_child(ornament)
    body.move_child(ornament, edition.get_index() + 1)
    for child in body.get_children():
        if child is Label and child != edition: child.hide()
    mode_grid.add_theme_constant_override("v_separation", 8)
    mode_grid.move_child(lessons, -1)
    for button in cards + [lessons, settings]:
        if button == settings: settings.reparent(body, false)
        button.custom_minimum_size = Vector2(280, 56)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.alignment = HORIZONTAL_ALIGNMENT_LEFT
        _gild(button)
    name_edit.add_theme_stylebox_override("normal", _plate(Color("#241b15"), 1, 8))
    lessons.text = "Tutorials"
    customize_button = Button.new()
    customize_button.text = "Customize Player"
    customize_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    customize_button.custom_minimum_size = Vector2(280, 56)
    customize_button.add_theme_constant_override("icon_max_width", 40)
    _gild(customize_button)
    customize_button.pressed.connect(_open_customize)
    mode_grid.add_child(customize_button)
    _show_character()
    # Bot, coach and local play live behind one Play button.
    var play_menu := Button.new()
    play_menu.name = "PlayMenu"
    play_menu.text = "Play"
    play_menu.toggle_mode = true
    play_menu.alignment = HORIZONTAL_ALIGNMENT_LEFT
    play_menu.custom_minimum_size = Vector2(280, 56)
    _gild(play_menu)
    mode_grid.add_child(play_menu)
    mode_grid.move_child(play_menu, 0)
    for i in range(3):
        cards[i].custom_minimum_size = Vector2(256, 48)
        cards[i].size_flags_horizontal = Control.SIZE_SHRINK_END
        cards[i].hide()
    play_menu.toggled.connect(func(open: bool):
        for i in range(3): cards[i].visible = open)

    hero = Control.new()
    hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    hero.clip_contents = true
    root.add_child(hero)
    # Looping muted background video; the still artwork stays as a fallback if the stream fails.
    var still := TextureRect.new()
    still.texture = load("res://assets/home_hero.png")
    still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    still.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    hero.add_child(still)
    still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var video := VideoStreamPlayer.new()
    video.stream = load("res://assets/home_video.ogv")
    video.loop = true
    video.volume_db = -80.0
    video.expand = true
    video.autoplay = true
    hero.add_child(video)
    video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var scrim := ColorRect.new()
    scrim.color = Color(0.07, 0.04, 0.03, 0.45)
    scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hero.add_child(scrim)
    scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var card := PanelContainer.new()
    card.add_theme_stylebox_override("panel", _plate(Color("#17110ee0"), 1, 18))
    hero.add_child(card)
    card.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 24)
    card.grow_vertical = Control.GROW_DIRECTION_BEGIN
    var words := VBoxContainer.new()
    card.add_child(words)
    welcome = _label("", 30, "#f2e6d0")
    words.add_child(welcome)
    words.add_child(_flourish())
    var quote := _label("“Chess, like love, like music, has the power to make men happy.”\n— Siegbert Tarrasch", 17, "#d9bb92")
    quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    words.add_child(quote)
    var greet := func(value: String): welcome.text = "Welcome back, %s." % value
    greet.call(name_edit.text)
    name_edit.text_changed.connect(greet)
    stats_button = Button.new()
    stats_button.text = "Stats"
    stats_button.custom_minimum_size = Vector2(96, 44)
    _gild(stats_button)
    stats_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
    stats_button.pressed.connect(_open_stats)
    add_child(stats_button)
    stats_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
    stats_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
    var fit := func(): hero.visible = size.x >= 760
    resized.connect(fit)
    fit.call_deferred()

func _gild(button: Button) -> void:
    var fills := {"normal":Color("#2c1a12"), "hover":Color("#4a1c22"), "pressed":Color("#5a2229"), "disabled":Color("#22160f")}
    for state in fills:
        button.add_theme_stylebox_override(state, _plate(fills[state], 2 if state == "pressed" else 1, 8))
    var focus := _plate(Color.TRANSPARENT, 3, 8)
    focus.draw_center = false
    focus.shadow_size = 0
    button.add_theme_stylebox_override("focus", focus)
    for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
        button.add_theme_color_override(state, PARCHMENT)

var setup_title: Label

func _build_setup_popup() -> void:
    setup_overlay = ColorRect.new()
    setup_overlay.color = Color("#000000b0")
    setup_overlay.visible = false
    add_child(setup_overlay)
    setup_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var center := CenterContainer.new()
    setup_overlay.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := PanelContainer.new()
    center.add_child(panel)
    var box := VBoxContainer.new()
    box.custom_minimum_size.x = 340
    box.add_theme_constant_override("separation", 12)
    panel.add_child(box)
    var head := HBoxContainer.new()
    box.add_child(head)
    setup_title = _label("", 22, "#f0e4cd")
    setup_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(setup_title)
    var close := Button.new()
    close.text = "✕"
    close.pressed.connect(setup_overlay.hide)
    head.add_child(close)
    for node in [time_picker, setup, play]:
        node.reparent(box, false)

func _open_setup(index: int) -> void:
    setup_title.text = MODES[index]
    setup_overlay.show()
    play.grab_focus()

func _label(t: String, points: int, color: String) -> Label:
    var l := Label.new()
    l.text = t
    l.add_theme_font_size_override("font_size",points)
    l.add_theme_color_override("font_color",Color(color))
    return l

func _button(t: String, color: Color) -> Button:
    var b = ButtonStyle.new()
    b.text = t
    b.configure(color,reduced)
    b.custom_minimum_size = Vector2(160,54)
    return b

func _resize() -> void:
    if mode_grid == null: return
    var columns := 1
    body.custom_minimum_size.x = 290
    var small := size.x < 620
    if title_label != null: title_label.add_theme_font_size_override("font_size",23 if small else 32)
    if emblem_control != null: emblem_control.custom_minimum_size = Vector2.ONE*(36 if small else 54)
    if not cards.is_empty(): _select_mode(profile.mode)
    if columns == last_columns: return
    last_columns = columns
    mode_grid.columns = columns

func _select_mode(index: int) -> void:
    profile.mode = index
    time_picker.disabled = index == 3
    var controls: Array = preload("res://scripts/chess_clock.gd").CONTROLS
    var shown: String = profile.time_control
    time_picker.set_item_text(time_picker.selected, "FIFU time control · 30+0" if index == 3 else "Time control · " + ("Untimed" if shown == "" else shown))
    selection_changed.emit()
    for i in range(cards.size()):
        cards[i].set_pressed_no_signal(i == index)
        var prefix := "✓ " if i == index else ""
        var detail: String = ["Bot levels","Coachs","Pass and play","Championship"][i] if size.x < 620 else DETAILS[i]
        cards[i].text = prefix + ["♞  ","♝  ","♟♟  ","♛  "][i] + MODES[i] + "\n" + detail
        if welcome != null: _mark(cards[i], i == index)
    local_box.visible = index == 2
    side_picker.visible = index < 2
    if setup_face == null:
        setup_face = preload("res://scripts/coach_portrait.gd").new(0, 72)
        setup_face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        choice_label.get_parent().add_child(setup_face)
        choice_label.get_parent().move_child(setup_face, choice_label.get_index())
    setup_face.index = profile.teacher
    setup_face.visible = index == 1
    choice_button.visible = index < 2
    if index == 0:
        var bot: Dictionary = Catalog.BOTS[profile.bot]
        choice_label.text = "Opponent · " + bot.name + " · " + Catalog.TIERS[bot.tier].name + " · target Elo " + str(bot.elo)
        choice_button.text = "Choose bot"
    elif index == 1:
        choice_label.text = "Coach · " + Coach.TEACHERS[profile.teacher].name + " · Elo " + str(Catalog.TEACHER_META[profile.teacher].strength) + " · " + Coach.TEACHERS[profile.teacher].role
        choice_button.text = "Choose coach"
    elif index == 2:
        choice_label.text = "Local play · both players use the same board"
    else:
        choice_label.text = "Configure the existing Swiss-style exhibition on the next screen."
    play.text = "Open tournament" if index == 3 else "Play"

func _show_character() -> void:
    customize_button.icon = CharacterArt.texture(CustomizeScreen.FifuProfile.open(career_path).look, 80)

func _open_customize() -> void:
    if is_instance_valid(customize_screen): return
    customize_screen = CustomizeScreen.new()
    customize_screen.profile_path = career_path
    customize_screen.saved.connect(_show_character)
    add_child(customize_screen)

func _open_stats() -> void:
    if is_instance_valid(stats_screen): return
    stats_screen = StatsScreen.new()
    stats_screen.profile_path = career_path
    add_child(stats_screen)

func reset_start() -> void:
    if is_instance_valid(stats_screen): stats_screen.close()
    if is_instance_valid(customize_screen): customize_screen.close()
    if customize_button != null: _show_character()
    if setup_overlay != null: setup_overlay.hide()
    start_pending = false
    if load_button != null: load_button.visible = FileAccess.file_exists("user://chess_game_save.dat")
    _select_mode(profile.mode)

func _open_picker() -> void:
    if is_instance_valid(picker_overlay): return
    picker_overlay = ColorRect.new()
    picker_overlay.color = Color("#231c17f5")
    picker_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(picker_overlay)
    var paper := ColorRect.new()
    var damask := ShaderMaterial.new()
    damask.shader = preload("res://assets/home_background.gdshader")
    paper.material = damask
    paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
    picker_overlay.add_child(paper)
    paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for edge in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(edge,20)
    picker_overlay.add_child(margin)
    var box := VBoxContainer.new()
    margin.add_child(box)
    var header := HBoxContainer.new()
    box.add_child(header)
    var bots: bool = profile.mode == 0
    var title := _label("Choose a bot" if bots else "Choose a coach",24,"#f0e4cd")
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var back := _button("Back",Color("#538fc7"))
    back.pressed.connect(_close_picker)
    _gild(back)
    header.add_child(back)
    if bots:
        var note := _label("Elo values are targets. Stockfish strength depends on hardware and time limits.",14,"#bdcbd2")
        note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        box.add_child(note)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    box.add_child(scroll)
    var list := VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation",12)
    scroll.add_child(list)
    if bots:
        for tier in range(Catalog.TIERS.size()):
            var info: Dictionary = Catalog.TIERS[tier]
            var heading := _label(info.name + "  ·  " + ["0–900","1000–2000","2000–2500","2500–3000"][tier],20,info.color)
            list.add_child(heading)
            var grid := _card_grid()
            list.add_child(grid)
            for i in range(Catalog.BOTS.size()):
                if Catalog.BOTS[i].tier == tier: _profile_card(grid,i,true)
    else:
        var grid := _card_grid()
        list.add_child(grid)
        for i in range(Coach.TEACHERS.size()): _profile_card(grid,i,false)
    back.grab_focus()

func _card_grid() -> GridContainer:
    var grid := GridContainer.new()
    grid.columns = 2 if size.x >= 820 else 1
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation",8)
    grid.add_theme_constant_override("v_separation",8)
    return grid

func _profile_card(grid: GridContainer, index: int, bots: bool) -> void:
    var data: Dictionary = Catalog.BOTS[index] if bots else Coach.TEACHERS[index]
    var meta: Dictionary = {} if bots else Catalog.TEACHER_META[index]
    var color := Color(Catalog.TIERS[data.tier].color) if bots else Color(meta.color)
    var panel := PanelContainer.new()
    panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#1d110d").lerp(color.darkened(0.55), 0.35)
    style.border_color = GILT
    style.set_border_width_all(3)
    style.set_corner_radius_all(4)
    style.shadow_size = 6
    style.shadow_color = Color(color, 0.25)
    for edge in ["content_margin_left","content_margin_right","content_margin_top","content_margin_bottom"]:
        style.set(edge,22)
    panel.add_theme_stylebox_override("panel",style)
    grid.add_child(panel)
    panel.add_child(preload("res://scripts/card_art.gd").new(data.name, color))
    var row := VBoxContainer.new()
    panel.add_child(row)
    panel.mouse_entered.connect(func(): panel.self_modulate = Color(1.25, 1.25, 1.25))
    panel.mouse_exited.connect(func(): panel.self_modulate = Color.WHITE)
    var info: Dictionary = PlayerCard.info_for(not bots, index)
    var top_line := HBoxContainer.new()
    row.add_child(top_line)
    var rating := _label(str(info.elo) + " ELO", 22, "#ffe7a8")
    rating.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top_line.add_child(rating)
    var flag := TextureRect.new()
    flag.texture = PlayerCard.Country.flag(info.country)
    flag.tooltip_text = PlayerCard.Country.NAMES.get(info.country, "No country")
    flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    flag.custom_minimum_size = Vector2(48, 24)
    flag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    top_line.add_child(flag)
    var selected: bool = (profile.bot if bots else profile.teacher) == index
    var identity := HBoxContainer.new()
    row.add_child(identity)
    var cameo: Control = preload("res://scripts/coach_portrait.gd").new(0 if bots else index, 112)
    if bots: cameo.look_override = cameo.look_for(info.name)
    cameo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    row.add_child(cameo)
    row.move_child(cameo, identity.get_index())
    var avatar := PanelContainer.new()
    avatar.visible = false
    var avatar_style := StyleBoxFlat.new()
    avatar_style.bg_color = color.darkened(0.38)
    avatar_style.set_corner_radius_all(22)
    avatar.custom_minimum_size = Vector2(42,42)
    avatar.add_theme_stylebox_override("panel",avatar_style)
    identity.add_child(avatar)
    var initials: String = data.icon if bots else str(data.name).left(2).to_upper()
    var icon := _label(initials,16,"#fff1da")
    icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    avatar.add_child(icon)
    var heading := _label(data.name + (" · Selected" if selected else ""),19,"#f5e8d2")
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    identity.add_child(heading)
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 24)
    heading.add_theme_color_override("font_color", TAN)
    var elo: int = data.elo if bots else meta.strength
    row.add_child(_label("Elo " + str(elo) + " · " + (Catalog.TIERS[data.tier].name if bots else data.role),14,"#d5dce2"))
    row.add_child(_label(data.style if bots else meta.voice,14,"#d5dce2"))
    var desc := _label(data.intro,14,"#e1e5e7")
    desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    for line in row.get_children():
        if line is Label: line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    row.add_child(desc)
    desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    row.add_child(_flourish())
    row.add_child(PlayerCard.stat_grid(PlayerCard.stats(info.elo, info.name), ["OPN","MID","END","TAC","SPD","DEC"]))
    row.add_child(_label("Estimated stats", 11, "#bdcbd2"))
    var actions := HFlowContainer.new()
    row.add_child(actions)
    if not bots:
        var preview := _button("Voice preview",color)
        preview.tooltip_text = "Preview this coach's synthetic voice"
        preview.pressed.connect(func(): preview_requested.emit(index))
        actions.add_child(preview)
        _gild(preview)
    var view := _button("View profile",color)
    view.pressed.connect(func():
        var card := PlayerCard.new()
        picker_overlay.add_child(card)
        card.open(info))
    actions.add_child(view)
    var select := _button("Select",color)
    select.pressed.connect(_choose.bind(index,bots))
    actions.add_child(select)
    _gild(view)
    _gild(select)
    for button in actions.get_children(): button.custom_minimum_size = Vector2(112, 48)
    actions.alignment = FlowContainer.ALIGNMENT_CENTER

func _choose(index: int, bot_mode: bool) -> void:
    if bot_mode: profile.bot = index
    else: profile.teacher = index
    profile.save_profile()
    _close_picker()
    _select_mode(profile.mode)

func _close_picker() -> void:
    if is_instance_valid(picker_overlay): picker_overlay.queue_free()
    picker_overlay = null
    selection_changed.emit()
    if choice_button != null: choice_button.grab_focus()

func _unhandled_key_input(event: InputEvent) -> void:
    if setup_overlay != null and setup_overlay.visible and not is_instance_valid(picker_overlay) and event.is_action_pressed("ui_cancel"):
        setup_overlay.hide()
        get_viewport().set_input_as_handled()
        return
    if visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and is_instance_valid(picker_overlay):
        _close_picker()
        get_viewport().set_input_as_handled()

func show_notice(text: String) -> void:
    if notice != null: notice.text = text

func _mark(button: Button, chosen: bool) -> void:
    _gild(button)
    button.text = MODES[cards.find(button)]
    if not chosen: return
    for state in ["normal","hover","pressed"]:
        button.add_theme_stylebox_override(state, _plate(TAN, 1, 8))
    for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
        button.add_theme_color_override(state, INK)
