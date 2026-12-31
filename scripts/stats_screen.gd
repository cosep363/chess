extends ColorRect
# FIFU Tournament statistics only. Everything is read from the FIFU profile.

const FifuProfile = preload("res://scripts/fifu_profile.gd")
const MoveRating = preload("res://scripts/move_rating.gd")
const PlayerRating = preload("res://scripts/player_rating.gd")
const PlayerCard = preload("res://scripts/player_card.gd")
const Graph = preload("res://scripts/performance_graph.gd")
const ROSTERS := ["Chess all-stars", "Creator invitational"]

var profile_path := FifuProfile.default_path()
var career
var graph: Control
var game_picker: OptionButton
var detail: Label
var phase_summary: Label
var shown_games: Array = [] # games that have move data, newest first
var previous_focus: Control

func _ready() -> void:
    previous_focus = get_viewport().gui_get_focus_owner()
    color = Color("#120e0c")
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    career = FifuProfile.open(profile_path)
    var scroll := ScrollContainer.new()
    add_child(scroll)
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    var margin := MarginContainer.new()
    margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var side := maxi(16, int((size.x - 900) / 2))
    for edge in ["margin_left", "margin_right"]: margin.add_theme_constant_override(edge, side)
    for edge in ["margin_top", "margin_bottom"]: margin.add_theme_constant_override(edge, 16)
    scroll.add_child(margin)
    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 12)
    margin.add_child(page)
    var header := HBoxContainer.new()
    page.add_child(header)
    var title := _label("FIFU Stats", 28, "#d9bb92")
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var back := Button.new()
    back.text = "Back"
    back.custom_minimum_size = Vector2(90, 40)
    back.pressed.connect(close)
    header.add_child(back)
    page.add_child(_label("FIFU Tournament games only", 13, "#bdb8af"))
    _overall(_section(page, "Overall Performance"))
    _rating(_section(page, "FIFU Rating"))
    _classifications(_section(page, "Move Classifications"))
    _performance(_section(page, "Gameplay Performance Graph"))
    _results(_section(page, "Tournament Results"))
    back.grab_focus()

func _label(text: String, points: int, tint: String = "#efe2c4") -> Label:
    var label := Label.new()
    label.text = text
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size", points)
    label.add_theme_color_override("font_color", Color(tint))
    return label

func _section(page: Node, title: String) -> VBoxContainer:
    var panel := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#1f1814")
    style.border_color = Color("#5a4a30")
    style.set_border_width_all(1)
    style.set_corner_radius_all(6)
    style.set_content_margin_all(14)
    panel.add_theme_stylebox_override("panel", style)
    page.add_child(panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 8)
    panel.add_child(box)
    box.add_child(_label(title, 19, "#d9bb92"))
    return box

# A small counter. Its value label is named so it can be found again.
func _tile(parent: Node, caption: String, value: String, tint: String = "#efe2c4") -> void:
    var box := VBoxContainer.new()
    box.custom_minimum_size.x = 104
    parent.add_child(box)
    var number := _label(value, 24, tint)
    number.autowrap_mode = TextServer.AUTOWRAP_OFF
    number.name = "Value_" + caption.replace(" ", "_")
    box.add_child(number)
    var name_label := _label(caption, 12, "#bdb8af")
    name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
    box.add_child(name_label)

func _flow(parent: Node) -> HFlowContainer:
    var flow := HFlowContainer.new()
    flow.add_theme_constant_override("h_separation", 12)
    flow.add_theme_constant_override("v_separation", 10)
    parent.add_child(flow)
    return flow

func _overall(box: VBoxContainer) -> void:
    var record: Dictionary = career.record()
    var flow := _flow(box)
    _tile(flow, "Wins", str(record.wins))
    _tile(flow, "Draws", str(record.draws))
    _tile(flow, "Losses", str(record.losses))
    _tile(flow, "Games played", str(record.played))
    _tile(flow, "Win rate", "%d%%" % roundi(100.0 * record.wins / record.played) if record.played > 0 else "—")

func _rating(box: VBoxContainer) -> void:
    var flow := _flow(box)
    var best: int = career.best_placement()
    _tile(flow, "FIFU rating", str(career.rating()))
    _tile(flow, "Elo", str(career.elo()))
    _tile(flow, "Status", career.rating_kind(false))
    _tile(flow, "Best placement", PlayerCard.ordinal(best) if best > 0 else "—")
    var past := PlayerRating.history(career.games)
    if past != "": box.add_child(_label("Rating after each tournament · " + past, 13))
    box.add_child(_label("Elo is the same number as your FIFU rating, which is already on the Elo scale. It is an unofficial estimate.", 12, "#bdb8af"))

func _classifications(box: VBoxContainer) -> void:
    var moves: Dictionary = career.move_summary()
    var flow := _flow(box)
    for grade in MoveRating.LABELS:
        _tile(flow, grade, str(moves.totals[grade]), MoveRating.COLORS[grade])
    var note := "%d of your moves in %d %s." % [moves.moves, moves.games, "game" if moves.games == 1 else "games"]
    if moves.games < career.games.size():
        note += " Older games with no move data: %d." % (career.games.size() - moves.games)
    box.add_child(_label(note, 12, "#bdb8af"))

func _performance(box: VBoxContainer) -> void:
    for i in range(career.games.size() - 1, -1, -1):
        if not career.games[i].get("moves", []).is_empty(): shown_games.append(career.games[i])
    if shown_games.is_empty():
        box.add_child(_label("Finish a FIFU game to see how it went, move by move.", 14))
        return
    game_picker = OptionButton.new()
    game_picker.clip_text = true
    game_picker.fit_to_longest_item = false
    for game in shown_games:
        var outcome := "Won" if game.score == 1.0 else ("Lost" if game.score == 0.0 else "Drawn")
        game_picker.add_item("Tournament %d · Round %d · %s vs %s" % [game.tournament + 1, game.get("round", 0), outcome, game.get("name", "?")])
    game_picker.item_selected.connect(show_game)
    box.add_child(game_picker)
    phase_summary = _label("", 13)
    detail = _label("", 15)
    detail.custom_minimum_size.y = 44
    graph = Graph.new()
    graph.point_selected.connect(_describe)
    box.add_child(graph)
    box.add_child(detail)
    box.add_child(phase_summary)
    box.add_child(_label("Dots are your moves, coloured by rating. The opening is up to move 10 or while still in book; the endgame starts when the pieces other than kings and pawns total 26 points or less.", 12, "#bdb8af"))
    show_game(0)

func show_game(index: int) -> void:
    var moves: Array = shown_games[index].moves
    graph.set_moves(moves)
    var parts := PackedStringArray()
    for phase in range(3):
        var total := 0
        var sound := 0
        var here := false
        for i in range(moves.size()):
            if graph.phases[i] != phase: continue
            here = true
            if not moves[i].mine: continue
            total += 1
            if moves[i].grade not in ["Inaccuracy", "Mistake", "Blunder"]: sound += 1
        var text := "not reached"
        if total > 0: text = "%d of %d of your moves sound" % [sound, total]
        elif here: text = "no moves of yours"
        parts.append("%s: %s" % [FifuProfile.PHASES[phase], text])
    phase_summary.text = "\n".join(parts)

static func score_text(value: int) -> String:
    if absi(value) >= 90000: return "forced mate " + ("for you" if value > 0 else "against you")
    return "%+.2f" % (value / 100.0)

func _describe(index: int) -> void:
    var moves: Array = graph.moves
    var move: Dictionary = moves[index]
    var change := ""
    if index > 0 and absi(move.eval) < 90000 and absi(moves[index - 1].eval) < 90000:
        var delta: float = (move.eval - moves[index - 1].eval) / 100.0
        change = " (%s %.2f for you)" % ["up" if delta >= 0 else "down", absf(delta)]
    var rating := " · " + str(move.grade) if move.mine else ""
    detail.text = "Move %d · %s played %s%s · %s\nEvaluation %s%s" % [move.full, "You" if move.mine else "Opponent",
        move.san, rating, FifuProfile.PHASES[graph.phases[index]], score_text(move.eval), change]

func _results(box: VBoxContainer) -> void:
    if career.tournaments.is_empty():
        box.add_child(_label("No finished tournaments yet.", 14))
        return
    for i in range(career.tournaments.size() - 1, -1, -1):
        var done: Dictionary = career.tournaments[i]
        var names := PackedStringArray()
        for p in done.get("podium", []): names.append("You" if p.you else str(p.name))
        box.add_child(_label("Tournament %d · %s · %s place with %.1f / %d\nPodium: %s" % [done.tournament + 1,
            ROSTERS[clampi(done.get("roster", 0), 0, 1)], PlayerCard.ordinal(done.placement), done.get("score", 0.0),
            done.get("rounds", 0), ", ".join(names)], 14))

func close() -> void:
    if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree(): previous_focus.grab_focus()
    queue_free()

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        close()
