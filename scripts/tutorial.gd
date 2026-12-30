extends Control
# Interactive opening lessons. Moves are validated by the game's legal-move generator.

const Position = preload("res://scripts/analysis_position.gd")
const Portrait = preload("res://scripts/coach_portrait.gd")
const Coach = preload("res://scripts/coach.gd")
const GLYPHS := {"K":"♔","Q":"♕","R":"♖","B":"♗","N":"♘","P":"♙","k":"♚","q":"♛","r":"♜","b":"♝","n":"♞","p":"♟"}
# Lessons: [name, side plan, [[uci, SAN, idea], ...]]
const LESSONS := {
10: [["Ruy Lopez: Exchange Variation", "Plan: trade queens when you can; White's healthy kingside majority matters in the ending. Common mistake: grabbing e5 at once, since ...Qd4 wins the pawn back.", [["e2e4","e4","Take central space and free the bishop and queen."],["e7e5","e5","Black claims an equal share of the centre."],["g1f3","Nf3","Develop with a threat on e5."],["b8c6","Nc6","Defend e5 while developing."],["f1b5","Bb5","Pressure the defender of e5."],["a7a6","a6","Ask the bishop to decide."],["b5c6","Bxc6","Damage Black's pawn structure."],["d7c6","dxc6","Open lines for the bishop and queen."],["e1g1","O-O","Make the king safe before acting in the centre."]]],
     ["Sicilian Defence: Najdorf Variation", "Plan for Black: queenside space with ...b5 and pressure on the c-file. Watch White's attack against your king.", [["e2e4","e4","White takes the centre."],["c7c5","c5","Fight for d4 from the side."],["g1f3","Nf3","Prepare d4."],["d7d6","d6","Control e5."],["d2d4","d4","Open the centre."],["c5d4","cxd4","Trade a wing pawn for a central one."],["f3d4","Nxd4","Recover the pawn."],["g8f6","Nf6","Attack e4."],["b1c3","Nc3","Defend e4."],["a7a6","a6","Keep pieces off b5 and prepare ...b5."]]]],
11: [["Sicilian Defence: Najdorf Variation, English Attack", "White castles long and storms the kingside. The risk: Black's queenside attack is just as fast, so every tempo counts.", [["e2e4","e4","Seize the centre."],["c7c5","c5","Unbalance at once."],["g1f3","Nf3","Develop toward d4."],["d7d6","d6","Hold e5."],["d2d4","d4","Open lines for attack."],["c5d4","cxd4","Black gains a central majority."],["f3d4","Nxd4","The knight is well placed."],["g8f6","Nf6","Hit e4."],["b1c3","Nc3","Defend it."],["a7a6","a6","Prepare ...b5."],["c1e3","Be3","Prepare Qd2 and long castling."]]],
     ["Modern Benoni Defence", "Black accepts less space for active pieces and a queenside majority. Mistake to avoid: drifting passively, which lets White's central pawns roll.", [["d2d4","d4","White takes the centre."],["g8f6","Nf6","Control e4."],["c2c4","c4","Gain space."],["c7c5","c5","Challenge d4 immediately."],["d4d5","d5","White advances and keeps space."],["e7e6","e6","Attack the pawn chain."],["b1c3","Nc3","Support d5."],["e6d5","exd5","Create the imbalance."],["c4d5","cxd5","White keeps a central pawn."],["d7d6","d6","Fix the centre, then fianchetto."]]]],
12: [["Queen's Gambit Declined: Orthodox Defence", "Develop naturally, then release tension when it helps your pieces. Black's usual problem is the c8 bishop.", [["d2d4","d4","Control e5 and c5."],["d7d5","d5","Hold the centre."],["c2c4","c4","Challenge d5 with a wing pawn."],["e7e6","e6","Keep a pawn on d5."],["b1c3","Nc3","Add pressure."],["g8f6","Nf6","Defend d5."],["c1g5","Bg5","Pin the defender."],["f8e7","Be7","Break the pin calmly."],["e2e3","e3","Secure d4 and open the f1 bishop."],["e8g8","O-O","King safety first."]]],
     ["Ruy Lopez: Berlin Defence", "Black simplifies into a sound ending. White plays on a kingside pawn majority; Black relies on the bishop pair.", [["e2e4","e4","Take the centre."],["e7e5","e5","Mirror it."],["g1f3","Nf3","Attack e5."],["b8c6","Nc6","Defend."],["f1b5","Bb5","Pressure c6."],["g8f6","Nf6","Counterattack e4 instead of defending."],["e1g1","O-O","Offer e4 for quick play."],["f6e4","Nxe4","Accept and prepare to trade."]]]]}

const EXTRA := {
"Ruy Lopez: Exchange Variation":"Black's replies now: 5...f6, 5...Bg4 or 5...Qd6. At move 4, ...bxc6 is possible but ...dxc6 opens more lines.",
"Sicilian Defence: Najdorf Variation":"White's main sixth moves: Bg5 (sharp), Be3 (English Attack), Be2 (quiet), Bc4. Mistake: grabbing pawns while undeveloped.",
"Sicilian Defence: Najdorf Variation, English Attack":"Black's sixth-move choices: ...e5, ...e6 or ...Ng4. Mistake: attacking before your own king is placed.",
"Modern Benoni Defence":"A main line runs 7.e4 g6. Black aims for ...b5; White aims for the e5 break. Mistake: letting e5 land unprepared.",
"Queen's Gambit Declined: Orthodox Defence":"Play often continues 6.Nf3 h6 or ...Nbd7. Black frees the game with ...c5 or ...dxc4. Mistake: leaving the c8 bishop shut in.",
"Ruy Lopez: Berlin Defence":"The main line: 5.d4 Nd6 6.Bxc6 dxc6 7.dxe5 Nf5 8.Qxd8+ Kxd8. Mistake: leaving the e4 knight exposed to Re1."}

const VARIATIONS := {
"Ruy Lopez: Exchange Variation":[["Mistake: 5.Nxe5", 8, "f3e5 Nxe5,d8d4 Qd4,e5f3 Nf3,d4e4 Qxe4+,d1e2 Qe2,e4e2 Qxe2+,e1e2 Kxe2", "The queen fork wins the pawn back, and White has gained nothing."],
    ["5...f6 reply", 9, "f7f6 f6,d2d4 d4,e5d4 exd4,f3d4 Nxd4", "Black props up e5; White opens the centre and heads for an ending."]],
"Sicilian Defence: Najdorf Variation":[["6.Be2", 10, "f1e2 Be2,e7e5 e5,d4b3 Nb3", "Quiet development; Black takes central space."],
    ["6.Bg5", 10, "c1g5 Bg5,e7e6 e6,f2f4 f4", "The sharp choice: White attacks, so Black must be accurate."]],
"Sicilian Defence: Najdorf Variation, English Attack":[["6...e5", 11, "e7e5 e5,d4b3 Nb3,c8e6 Be6", "Black gains space and contests d5."],
    ["6...Ng4", 11, "f6g4 Ng4,e3g5 Bg5", "Black goes after the bishop; White keeps it and gains time later."]],
"Modern Benoni Defence":[["Main line 7.e4", 10, "e2e4 e4,g7g6 g6,g1f3 Nf3,f8g7 Bg7", "White builds the centre; Black aims the bishop at it."]],
"Queen's Gambit Declined: Orthodox Defence":[["6...h6", 10, "g1f3 Nf3,h7h6 h6,g5h4 Bh4", "Black asks the bishop to commit."],
    ["6...Nbd7", 10, "g1f3 Nf3,b8d7 Nbd7,a1c1 Rc1", "Black prepares ...c5; White uses the c-file."]],
"Ruy Lopez: Berlin Defence":[["Main ending", 8, "d2d4 d4,e4d6 Nd6,b5c6 Bxc6,d7c6 dxc6,d4e5 dxe5,d6f5 Nf5,d1d8 Qxd8+,e8d8 Kxd8", "Queens come off: White has the pawn majority, Black the bishop pair."],
    ["5.Re1", 8, "f1e1 Re1,e4d6 Nd6,f3e5 Nxe5,f8e7 Be7", "Black retreats the knight in time and develops safely."]]}

var variation_row: HFlowContainer
var main_lesson: Array = []

func _show_variations() -> void:
    for child in variation_row.get_children(): child.queue_free()
    _button(variation_row, "Main line", func(): _play_line([]))
    for line in VARIATIONS[main_lesson[0]]:
        _button(variation_row, line[0], _play_line.bind(line))

func _play_line(line: Array) -> void:
    if line.is_empty():
        lesson = main_lesson
        show_step(0)
        return
    var moves: Array = main_lesson[2].slice(0, line[1])
    for pair in line[2].split(","):
        var parts: PackedStringArray = pair.split(" ")
        moves.append([parts[0], parts[1], line[3]])
    lesson = [main_lesson[0], main_lesson[1], moves]
    show_step(line[1])

var audio
var teacher := 10
var lesson: Array = []
var step := 0
var board_state: Position
var picked := Vector2i(-1,-1)
var squares: Array[Button] = []
var info: Label
var title: Label
var menu: VBoxContainer
var play_area: BoxContainer

const CardArt = preload("res://scripts/card_art.gd")
const Catalog = preload("res://scripts/experience_catalog.gd")
var game
var cards: GridContainer
var menu_scroll: ScrollContainer
var lesson_scroll: ScrollContainer

func _panel(parent: Node, color: Color) -> PanelContainer:
    var panel := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = color.darkened(0.70)
    style.border_color = color.darkened(0.20)
    style.set_border_width_all(3)
    style.set_corner_radius_all(16)
    style.set_content_margin_all(12)
    style.shadow_size = 6
    style.shadow_color = Color(color, 0.25)
    panel.add_theme_stylebox_override("panel", style)
    parent.add_child(panel)
    return panel

func _scroll(parent: Node) -> CenterContainer:
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    parent.add_child(scroll)
    var center := CenterContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.add_child(center)
    return center

func _ready() -> void:
    if game == null: game = get_parent()
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var back := ColorRect.new()
    back.color = Color("#231c17")
    back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(back)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for edge in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(edge, 20)
    add_child(margin)
    var root := VBoxContainer.new()
    margin.add_child(root)
    var head := HBoxContainer.new()
    root.add_child(head)
    title = _label(head, "Tutorials · choose a coach", 24)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _button(head, "Back", queue_free).custom_minimum_size = Vector2(160, 54)

    var menu_center := _scroll(root)
    menu_scroll = menu_center.get_parent()
    menu = VBoxContainer.new()
    menu_center.add_child(menu)
    cards = GridContainer.new()
    cards.add_theme_constant_override("h_separation", 12)
    cards.add_theme_constant_override("v_separation", 12)
    menu.add_child(cards)
    for index in LESSONS:
        var color := Color(Catalog.TEACHER_META[index].color)
        var panel := _panel(cards, color)
        panel.add_child(CardArt.new(Coach.TEACHERS[index].name, color))
        var box := VBoxContainer.new()
        box.custom_minimum_size.x = 270
        panel.add_child(box)
        _label(box, "%d ELO" % Catalog.TEACHER_META[index].strength, 22)
        var face := Portrait.new(index, 110)
        face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        box.add_child(face)
        _label(box, Coach.TEACHERS[index].name, 20).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _label(box, Coach.TEACHERS[index].role, 14).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        for item in LESSONS[index]:
            var choice := _button(box, item[0], start.bind(index, item))
            choice.custom_minimum_size = Vector2(270, 54)
            choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

    var lesson_center := _scroll(root)
    lesson_scroll = lesson_center.get_parent()
    lesson_scroll.visible = false
    play_area = BoxContainer.new()
    play_area.add_theme_constant_override("separation", 20)
    lesson_center.add_child(play_area)
    var grid := GridContainer.new()
    grid.columns = 8
    grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    grid.add_theme_constant_override("h_separation", 0)
    grid.add_theme_constant_override("v_separation", 0)
    play_area.add_child(grid)
    for i in range(64):
        var square := _button(grid, "", _click.bind(Vector2i(i / 8, i % 8)))
        var sprite := TextureRect.new()
        sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
        sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        square.add_child(sprite)
        sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 2)
        squares.append(square)
    var side := VBoxContainer.new()
    side.custom_minimum_size.x = 320
    play_area.add_child(side)
    var bubble := _panel(side, Color("#628dc1"))
    info = _label(bubble, "", 16)
    info.custom_minimum_size = Vector2(290, 240)
    var speaker := HBoxContainer.new()
    side.add_child(speaker)
    coach_face = Portrait.new(10, 72)
    speaker.add_child(coach_face)
    coach_name = _label(speaker, "", 16)
    coach_name.autowrap_mode = TextServer.AUTOWRAP_OFF
    variation_row = HFlowContainer.new()
    side.add_child(variation_row)
    var nav := HFlowContainer.new()
    side.add_child(nav)
    _button(nav, "‹ Previous", func(): show_step(step - 1))
    _button(nav, "Next ›", func(): show_step(step + 1))
    _button(nav, "Restart", func(): show_step(0))
    _button(nav, "Openings", func():
        lesson_scroll.visible = false
        menu_scroll.visible = true)
    resized.connect(_fit)
    _fit.call_deferred()

func _fit() -> void:
    var narrow := size.x < 780
    play_area.vertical = narrow
    cards.columns = clampi(int(size.x - 40) / 320, 1, 3)
    var room := size.x - 60 if narrow else minf(size.x - 400, size.y - 130)
    var side_length := clampf(floorf(room / 8.0), 36, 80)
    for square in squares:
        square.custom_minimum_size = Vector2(side_length, side_length)

var coach_face: Control
var coach_name: Label

func _label(parent: Node, value: String, font_size: int) -> Label:
    var label := Label.new()
    label.text = value
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size", font_size)
    parent.add_child(label)
    return label

func _button(parent: Node, value: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = value
    button.pressed.connect(action)
    parent.add_child(button)
    return button

func start(index: int, item: Array) -> void:
    teacher = index
    lesson = item
    main_lesson = item
    _show_variations()
    title.text = Coach.TEACHERS[index].name + " · " + item[0]
    menu_scroll.visible = false
    lesson_scroll.visible = true
    coach_face.index = index
    coach_name.text = Coach.TEACHERS[index].name
    show_step(0)

func _new_position() -> Position:
    var result := Position.new()
    var board := []
    for row in ["rnbqkbnr","pppppppp","........","........","........","........","PPPPPPPP","RNBQKBNR"]:
        board.append(Array(row.split("")))
    result.setup({"board":board, "ep":Vector2i(-1,-1), "rights":{"K":true,"Q":true,"k":true,"q":true}, "half":0, "full":1})
    return result

func find_move(uci: String) -> Dictionary:
    var state := {"board":board_state.board, "ep":board_state.en_passant, "rights":board_state.castling, "half":board_state.halfmove_clock, "full":board_state.fullmove_number}
    for move in board_state._legal_move_records_for_state(state, "w" if step % 2 == 0 else "b"):
        if board_state._square_name(move.from) + board_state._square_name(move.to) + str(move.promotion) == uci:
            return move
    return {}

func _apply(move: Dictionary) -> void:
    var next: Dictionary = board_state._apply_to_state(board_state.board, move, "w" if step % 2 == 0 else "b", board_state.en_passant, board_state.castling, board_state.halfmove_clock, board_state.fullmove_number)
    board_state.setup(next)
    step += 1

func show_step(target: int) -> void:
    target = clampi(target, 0, lesson[2].size())
    board_state = _new_position()
    step = 0
    while step < target:
        _apply(find_move(lesson[2][step][0]))
    picked = Vector2i(-1,-1)
    var text: String = EXTRA[lesson[0]] if step == 0 else ""
    var played := ""
    for i in range(step):
        played += ("%d. " % (i / 2 + 1) if i % 2 == 0 else "") + lesson[2][i][1] + " "
    if step > 0: text = lesson[2][step - 1][1] + ": " + lesson[2][step - 1][2]
    if step < lesson[2].size():
        text += "\n\nYour turn: play %s for %s." % [lesson[2][step][1], "White" if step % 2 == 0 else "Black"]
    else:
        text += "\n\nLesson complete. " + lesson[1] + "\n\n" + EXTRA[lesson[0]]
    _say(text, played)

func _say(text: String, played: String = "") -> void:
    info.text = (played + "\n\n" if played != "" else "") + text
    info.visible_ratio = 0.0
    create_tween().tween_property(info, "visible_ratio", 1.0, info.text.length() / 28.0)
    if audio != null and audio.voice_enabled: audio.speak(text, teacher, true)
    _draw_board()

# Same board theme, tiles and piece set as in a game.
func _draw_board() -> void:
    var palette: Array = game.Appearance.THEMES[game.audio.board_theme]
    for i in range(64):
        var at := Vector2i(i / 8, i % 8)
        var light := (at.x + at.y) % 2 == 0
        var piece: String = position_board()[at.x][at.y]
        squares[i].get_child(0).texture = game.piece_textures.get(piece)
        var style := StyleBoxTexture.new()
        style.texture = game.tile_textures[0 if light else 1]
        if style.texture == null:
            style.texture = PlaceholderTexture2D.new()
            style.modulate_color = Color(palette[1 if light else 2])
        if at == picked: style.modulate_color = Color("#f6e05e")
        for state in ["normal", "hover", "pressed", "focus"]:
            squares[i].add_theme_stylebox_override(state, style)

func position_board() -> Array:
    return board_state.board

func _click(at: Vector2i) -> void:
    if step >= lesson[2].size(): return
    var piece: String = board_state.board[at.x][at.y]
    var color := "w" if step % 2 == 0 else "b"
    if board_state._piece_color(piece) == color:
        picked = at
        _draw_board()
        return
    if picked.x < 0: return
    var tried: String = board_state._square_name(picked) + board_state._square_name(at)
    var move := find_move(tried)
    picked = Vector2i(-1,-1)
    var wanted: Array = lesson[2][step]
    if move.is_empty():
        _say("That move is not legal here. The lesson move is %s." % wanted[1])
    elif tried == wanted[0]:
        _apply(move)
        show_step(step)
    else:
        _say("%s\n\n%s is recommended because: %s Your move leaves that job undone. Try again, or press Next to continue." % [_judge(move, wanted[0]), wanted[1], wanted[2]])

# A quick local evaluation of the tried move against the lesson move (not a deep search).
func _judge(tried: Dictionary, wanted: String) -> String:
    var color := "w" if step % 2 == 0 else "b"
    var scores := []
    for move in [tried, find_move(wanted)]:
        var next: Dictionary = board_state._apply_to_state(board_state.board, move, color, board_state.en_passant, board_state.castling, board_state.halfmove_clock, board_state.fullmove_number)
        scores.append(Coach.evaluate(next.board, color))
    var gap: int = scores[1] - scores[0]
    return "That drifts about %.1f pawns behind on a quick check." % (gap / 100.0) if gap > 20 else "A quick check finds it playable, but it leaves the opening's plan."
