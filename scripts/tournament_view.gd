extends Control

signal exit_requested
signal match_requested(color: String, opponent: String)
const Tournament = preload("res://scripts/tournament.gd")
var event := Tournament.new()
var standings_tree: Tree
var round_select: OptionButton
var length_select: OptionButton
var roster_select: OptionButton
var results: RichTextLabel
var summary: Label
var next_button: Button
var all_button: Button
var play_button: Button
var selected_round := -1
var columns: BoxContainer
var column_scroll: ScrollContainer
var player_name := "You"
const SAVE_PATH := "user://fifu_event.dat"
var persistence_enabled := true
var saved_hash := 0

const PlayerRating = preload("res://scripts/player_rating.gd")
const FifuProfile = preload("res://scripts/fifu_profile.gd")
var profile_path := FifuProfile.default_path()
const Podium = preload("res://scripts/podium.gd")
var podium: Control
var ceremony_shown := "" # the finished tournament already celebrated this session
var replay_button: Button
const CharacterArt = preload("res://scripts/character_art.gd")
var rating_label: Label
const Country = preload("res://scripts/country.gd")

func _ready() -> void:
    if persistence_enabled and DisplayServer.get_name() != "headless" and FileAccess.file_exists(SAVE_PATH):
        var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
        if file != null and file.get_length() < 4 * 1024 * 1024:
            var data = file.get_var(false)
            if data is Dictionary: event.import_state(data)
    _build()
    visibility_changed.connect(_on_visibility_changed)
    for i in range(length_select.item_count):
        if length_select.get_item_id(i) == event.total_rounds: length_select.select(i)
    roster_select.select(event.roster_index)
    _refresh()

func _label(text: String, size_: int, color: String) -> Label:
    var l := Label.new()
    l.text = text
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    l.add_theme_font_size_override("font_size", size_)
    l.add_theme_color_override("font_color", Color(color))
    return l

func _panel() -> PanelContainer:
    var panel := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#272522")
    style.set_corner_radius_all(10)
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 14
    style.content_margin_bottom = 14
    panel.add_theme_stylebox_override("panel", style)
    return panel

func _build() -> void:
    var bg := ColorRect.new()
    bg.color = Color("#312e2b")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for edge in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(edge, 20)
    add_child(margin)
    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 12)
    margin.add_child(root)
    var header := HBoxContainer.new()
    root.add_child(header)
    var title := _label("FIFU Tournament", 30, "#f0eee6")
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var back := Button.new()
    back.text = "Back"
    back.pressed.connect(func(): exit_requested.emit())
    header.add_child(back)
    root.add_child(_label("Swiss-style exhibition · 16 invited players · Simulated results · Your games: 30+0", 16, "#bdb8af"))
    var toolbar := HFlowContainer.new()
    toolbar.add_theme_constant_override("h_separation",8)
    toolbar.add_theme_constant_override("v_separation",6)
    root.add_child(toolbar)
    roster_select = OptionButton.new()
    roster_select.add_item("Chess all-stars")
    roster_select.add_item("Creator invitational")
    roster_select.item_selected.connect(_roster_changed)
    toolbar.add_child(roster_select)
    length_select = OptionButton.new()
    for n in [5, 7, 9]:
        length_select.add_item(str(n) + " rounds", n)
    length_select.select(1)
    length_select.item_selected.connect(_length_changed)
    toolbar.add_child(length_select)
    next_button = Button.new()
    next_button.text = "Simulate next round"
    next_button.pressed.connect(_next)
    toolbar.add_child(next_button)
    all_button = Button.new()
    all_button.text = "Simulate all"
    all_button.pressed.connect(_all)
    toolbar.add_child(all_button)
    var reset := Button.new()
    reset.text = "New tournament"
    reset.pressed.connect(_reset)
    toolbar.add_child(reset)
    var my_card := Button.new()
    my_card.text = "My player card"
    my_card.pressed.connect(func(): _show_card(own_card_info()))
    toolbar.add_child(my_card)
    replay_button = Button.new()
    replay_button.text = "Award ceremony"
    replay_button.pressed.connect(show_ceremony)
    toolbar.add_child(replay_button)
    var rules := Button.new()
    rules.text = "Rules"
    rules.pressed.connect(_rules)
    toolbar.add_child(rules)
    summary = _label("", 16, "#a3c77d")
    root.add_child(summary)
    rating_label = _label("", 15, "#f0d58c")
    rating_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    root.add_child(rating_label)
    play_button = Button.new()
    play_button.text = "Enter tournament and play"
    play_button.pressed.connect(_play)
    root.add_child(play_button)
    column_scroll = ScrollContainer.new()
    column_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    column_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    root.add_child(column_scroll)
    columns = BoxContainer.new()
    columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
    columns.add_theme_constant_override("separation",12)
    column_scroll.add_child(columns)
    resized.connect(_adapt_columns)
    _adapt_columns.call_deferred()
    var left := _panel()
    left.name = "StandingsPanel"
    left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    columns.add_child(left)
    var standings_box := VBoxContainer.new()
    left.add_child(standings_box)
    standings_box.add_child(_label("Standings", 21, "#f0eee6"))
    standings_tree = Tree.new()
    standings_tree.columns = 7
    standings_tree.column_titles_visible = true
    standings_tree.hide_root = true
    var titles := ["#", "Player", "Pts", "BH", "W", "D", "L"]
    var widths := [25, 105, 30, 35, 22, 22, 22]
    for i in range(titles.size()):
        standings_tree.set_column_title(i, titles[i])
        standings_tree.set_column_custom_minimum_width(i, widths[i])
        if i != 1: standings_tree.set_column_expand(i, false)
    standings_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
    standings_box.add_child(standings_tree)
    var right := _panel()
    right.name = "ResultsPanel"
    right.custom_minimum_size.x = 280
    columns.add_child(right)
    var games_box := VBoxContainer.new()
    games_box.add_theme_constant_override("separation", 8)
    right.add_child(games_box)
    games_box.add_child(_label("Round results", 21, "#f0eee6"))
    round_select = OptionButton.new()
    round_select.item_selected.connect(_round_changed)
    games_box.add_child(round_select)
    results = RichTextLabel.new()
    results.size_flags_vertical = Control.SIZE_EXPAND_FILL
    results.add_theme_font_size_override("normal_font_size", 15)
    games_box.add_child(results)

func _roster_changed(index: int) -> void:
    if event.rounds.is_empty():
        event.reset(length_select.get_selected_id(), event.seed_value, index)
        _refresh()

func _length_changed(_index: int) -> void:
    if event.rounds.is_empty():
        event.reset(length_select.get_selected_id(), event.seed_value, roster_select.selected)
        _refresh()

func _reset() -> void:
    var career = profile()
    career.serial += 1
    career.save()
    _close_ceremony()
    ceremony_shown = ""
    event.reset(length_select.get_selected_id(), randi(), roster_select.selected)
    selected_round = -1
    _refresh()

func _play() -> void:
    if event.rounds.size() >= event.total_rounds: return
    if event.human_id < 0 and not event.enter_player(): return
    if event.human_id >= 0: event.players[event.human_id].name = player_name
    if not event.prepare_round(): return
    var pair: Dictionary = event.human_pair()
    if pair.is_empty(): return
    var color := "w" if pair.white == event.human_id else "b"
    var opponent_id: int = pair.black if color == "w" else pair.white
    match_requested.emit(color, str(event.players[opponent_id].name))
    _refresh()

func profile():
    return FifuProfile.open(profile_path if persistence_enabled else "")

# Records a finished game. history is the board's move list for that game.
func report_match(result: String, history: Array = []) -> bool:
    var pair: Dictionary = event.human_pair()
    var round_number: int = event.rounds.size() + 1
    var saved: bool = event.finish_round(result)
    if saved and not pair.is_empty():
        var white: bool = pair.white == event.human_id
        var color := "w" if white else "b"
        var opponent: Dictionary = event.players[pair.black if white else pair.white]
        var career = profile()
        # round_number - 1 keeps the IDs used by ratings recorded before the profile.
        career.record_game({"id": career.game_id(event.seed_value, round_number - 1),
            "name": str(opponent.name), "opponent": int(opponent.strength), "color": color,
            "score": 0.5 if result == "½–½" else (1.0 if (result == "1–0") == white else 0.0),
            "round": round_number, "moves": FifuProfile.move_records(history, color)})
        if event.rounds.size() >= event.total_rounds: _record_standings(career)
        var error: Error = career.save()
        if error != OK: push_error("Could not save the FIFU profile: " + error_string(error))
    if saved:
        selected_round = event.rounds.size() - 1
        _refresh()
    return saved

func _record_standings(career) -> void:
    var ordered: Array = event.standings()
    var podium := []
    var placement := 0
    for i in range(ordered.size()):
        var p: Dictionary = ordered[i]
        if p.id == event.human_id: placement = i + 1
        if i < 3: podium.append({"name": str(p.name), "fed": str(p.fed), "score": float(p.score), "you": p.id == event.human_id})
    career.record_tournament({"seed": event.seed_value, "roster": event.roster_index, "rounds": event.total_rounds,
        "placement": placement, "score": float(event.players[event.human_id].score), "podium": podium})

func _next() -> void:
    if event.simulate_round():
        selected_round = event.rounds.size() - 1
    _refresh()

func _all() -> void:
    while event.rounds.size() < event.total_rounds:
        if not event.simulate_round(): break
    selected_round = event.rounds.size() - 1
    _refresh()

func _round_changed(index: int) -> void:
    selected_round = index
    _show_results()

# The player's own character for their entry, the usual avatar for everyone else.
func _avatar(p: Dictionary) -> Texture2D:
    if int(p.id) == event.human_id: return CharacterArt.texture(profile().look, 28)
    return Country.avatar(str(p.name))

func _refresh() -> void:
    if persistence_enabled and DisplayServer.get_name() != "headless":
        var data := event.export_state()
        var signature := hash(data)
        if signature != saved_hash:
            var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
            if file != null:
                file.store_var(data,false)
                file.close()
                saved_hash = signature
    var count: int = event.rounds.size()
    var finished: bool = count >= event.total_rounds
    next_button.disabled = finished or event.human_id >= 0
    all_button.disabled = finished or event.human_id >= 0
    play_button.disabled = finished or (count > 0 and event.human_id < 0)
    if finished:
        play_button.text = "Tournament complete"
    elif event.round_pending:
        play_button.text = "Resume round " + str(count + 1)
    elif event.human_id >= 0:
        play_button.text = "Play round " + str(count + 1)
    else:
        play_button.text = "Enter tournament and play"
    length_select.disabled = count > 0 or event.human_id >= 0
    roster_select.disabled = count > 0 or event.human_id >= 0
    summary.text = "Round " + str(count) + " / " + str(event.total_rounds) + " played · Seed " + str(event.seed_value)
    if finished:
        var leader: Dictionary = event.standings()[0]
        summary.text += " · Winner: " + str(leader.name)
    standings_tree.clear()
    var root := standings_tree.create_item()
    var rank := 0
    for p in event.standings():
        rank += 1
        var row := standings_tree.create_item(root)
        var values := [str(rank), str(p.name), "%.1f" % p.score, "%.1f" % p.bh,
            str(p.wins), str(p.draws), str(p.losses)]
        for col in range(values.size()):
            row.set_text(col, values[col])
        var country: String = Country.of_player(str(p.name), str(p.fed))
        row.set_icon(1, _avatar(p))
        row.add_button(1, Country.flag(country, 16), -1, true, Country.NAMES.get(country, "No country"))
        row.set_tooltip_text(1, str(p.fed) + " · Simulated strength " + str(p.strength))
        if finished and rank == 1:
            for col in range(values.size()):
                row.set_custom_color(col, Color("#b6d98a"))
    var career = profile()
    rating_label.text = "Your rating · " + career.rating_status(finished) + "\nUnofficial estimate, not a FIDE rating. Elo expected scores against each opponent's listed strength, fitted to all your results, with a 800 ± 250 starting point."
    var past := PlayerRating.history(career.games)
    if past != "": rating_label.text += "\nHistory · " + past
    round_select.clear()
    for i in range(count):
        round_select.add_item("Round " + str(i + 1))
    round_select.disabled = count == 0
    if count > 0:
        selected_round = clampi(selected_round, 0, count - 1)
        round_select.select(selected_round)
    else:
        selected_round = -1
    _show_results()
    replay_button.visible = finished
    _maybe_ceremony.call_deferred()

func _on_visibility_changed() -> void:
    if is_visible_in_tree(): _maybe_ceremony.call_deferred()
    else: _close_ceremony()

# Opens by itself once, the first time the final standings are on screen.
func _maybe_ceremony() -> void:
    if not is_visible_in_tree() or event.rounds.size() < event.total_rounds: return
    var key := _ceremony_key()
    if ceremony_shown == key or profile().celebrated == key: return
    show_ceremony()

func _ceremony_key() -> String:
    return "%d-%d-%d" % [profile().serial, event.seed_value, event.roster_index]

func show_ceremony() -> void:
    if is_instance_valid(podium) or event.rounds.size() < event.total_rounds: return
    ceremony_shown = _ceremony_key()
    var career = profile()
    career.celebrated = ceremony_shown
    career.save()
    var winners := []
    for p in event.standings().slice(0, 3):
        winners.append({"name": str(p.name), "score": float(p.score), "you": int(p.id) == event.human_id})
    var audio = get_parent().get("audio") if get_parent() != null else null
    podium = Podium.new()
    podium.winners = winners
    podium.look = career.look
    if audio != null:
        podium.reduced_motion = audio.reduced_motion
        audio.play_effect("finish")
    add_child(podium)

func _close_ceremony() -> void:
    if is_instance_valid(podium): podium.close()
    podium = null

func _show_results() -> void:
    if selected_round < 0 or selected_round >= event.rounds.size():
        results.text = "Simulate a round to see pairings and results."
        return
    results.clear()
    if not results.meta_clicked.is_connected(_open_card):
        results.meta_clicked.connect(_open_card)
    var board_number := 1
    for game in event.rounds[selected_round]:
        results.add_text(str(board_number) + ". ")
        _add_entrant(event.players[game.white])
        if game.black < 0:
            results.add_text(" · Bye")
        else:
            results.add_text("\n     " + str(game.result) + "   ")
            _add_entrant(event.players[game.black])
        results.add_text("\n\n")
        board_number += 1

func _add_entrant(p: Dictionary) -> void:
    results.add_image(_avatar(p), 22, 22)
    results.push_meta(int(p.id))
    results.add_text(" " + str(p.name) + " ")
    results.pop()
    results.add_image(Country.flag(Country.of_player(str(p.name), str(p.fed)), 14))

func _open_card(id: Variant) -> void:
    var Card = load("res://scripts/player_card.gd")
    _show_card(own_card_info() if int(id) == event.human_id else Card.info_for_player(event.players[int(id)]))

func own_card_info() -> Dictionary:
    var name_shown: String = player_name if event.human_id < 0 else str(event.players[event.human_id].name)
    return load("res://scripts/player_card.gd").info_for_user(profile(), event, name_shown)

func _show_card(info: Dictionary) -> void:
    var card = load("res://scripts/player_card.gd").new()
    add_child(card)
    card.open(info)

func _rules() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "FIFU Tournament rules"
    dialog.dialog_text = "Independent Swiss-style exhibition. Enter before round one to play as You. The bot opponents use the chess board engine.\n\nWin 1 point, draw ½, loss 0. Pairings favor similar scores, avoid rematches and balance colors where possible. Standings use points, Buchholz (sum of opponents' scores), wins, then seed order.\n\nResults are sampled from illustrative strengths. This is not a FIDE-rated event or a certified FIDE pairing implementation."
    dialog.min_size = Vector2i(480, 260)
    dialog.confirmed.connect(dialog.queue_free)
    dialog.canceled.connect(dialog.queue_free)
    add_child(dialog)
    dialog.popup_centered(Vector2i(500, 280))

func _adapt_columns() -> void:
    if columns == null: return
    var compact := size.x < 800
    columns.vertical = compact
    columns.custom_minimum_size.y = 600 if compact else 0
    if columns.get_child_count() > 1:
        var right := columns.get_child(1) as Control
        right.custom_minimum_size.x = 0 if compact else 280
        var left := columns.get_child(0) as Control
        left.size_flags_vertical = Control.SIZE_EXPAND_FILL
