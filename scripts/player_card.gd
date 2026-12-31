extends Control
# In-game player card overlay. The six stats are estimates derived from Elo and style.

const Coach = preload("res://scripts/coach.gd")
const CharacterArt = preload("res://scripts/character_art.gd")
const Catalog = preload("res://scripts/experience_catalog.gd")
const Country = preload("res://scripts/country.gd")
const Portrait = preload("res://scripts/coach_portrait.gd")
const NAMES := ["OPN","MID","END","TAC","SPD","DEC"]
var previous_focus: Control

static func stat_grid(values: Array, names: Array, font_size: int = 15) -> GridContainer:
    var grid := GridContainer.new()
    grid.columns = 4
    grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    grid.add_theme_constant_override("h_separation", 14)
    grid.add_theme_constant_override("v_separation", 4)
    for i in range(6):
        for text in [names[i], str(values[i])]:
            var label := Label.new()
            label.text = text
            label.add_theme_font_size_override("font_size", font_size)
            if text == str(values[i]):
                label.custom_minimum_size.x = 30
                label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
            grid.add_child(label)
    return grid

static func info_for(coached: bool, index: int) -> Dictionary:
    var data: Dictionary = Coach.TEACHERS[index] if coached else Catalog.BOTS[index]
    var meta: Dictionary = Catalog.TEACHER_META[index] if coached else {}
    return {"name": data.name, "elo": meta.strength if coached else data.elo,
        "style": data.role if coached else data.style,
        "tier": "Coach" if coached else str(Catalog.TIERS[data.tier].name),
        "accent": meta.color if coached else Catalog.TIERS[data.tier].color,
        "coach": index if coached else -1, "country": Country.of_player(data.name)}

static func info_for_player(p: Dictionary) -> Dictionary:
    return {"name": str(p.name), "elo": int(p.strength), "style": "FIFU competitor", "tier": "Tournament",
        "accent": "#c9a24a", "coach": -1, "country": Country.of_player(str(p.name), str(p.fed))}

static func ordinal(n: int) -> String:
    var suffix := "th"
    if n % 100 not in [11, 12, 13]:
        suffix = {1: "st", 2: "nd", 3: "rd"}.get(n % 10, "th")
    return str(n) + suffix

# The user's own card. Everything on it comes from the saved career and the
# current tournament; "—" means there is nothing recorded yet.
static func info_for_user(career, event, name: String) -> Dictionary:
    var finished: bool = event.rounds.size() >= event.total_rounds
    var standing := "Not entered in this tournament"
    if event.human_id >= 0:
        var ordered: Array = event.standings()
        for i in range(ordered.size()):
            if ordered[i].id == event.human_id:
                if finished: standing = "Finished %s of %d" % [ordinal(i + 1), ordered.size()]
                elif event.rounds.is_empty(): standing = "Entered · no rounds played"
                else: standing = "%s of %d after round %d" % [ordinal(i + 1), ordered.size(), event.rounds.size()]
    var record: Dictionary = career.record()
    var moves: Dictionary = career.move_summary()
    var best: int = career.best_placement()
    var rows := [
        ["Games", str(record.played)],
        ["W · D · L", "%d · %d · %d" % [record.wins, record.draws, record.losses]],
        ["Win rate", "%d%%" % roundi(100.0 * record.wins / record.played) if record.played > 0 else "—"],
        ["Tournaments", str(career.tournaments.size())],
        ["Best finish", ordinal(best) if best > 0 else "—"],
        ["Sound moves", "%d%%" % roundi(100.0 * moves.sound / moves.moves) if moves.moves > 0 else "—"],
        ["Brilliant", str(moves.totals["Brilliant"]) if moves.moves > 0 else "—"],
        ["Blunders / game", "%.1f" % (float(moves.totals["Blunder"]) / moves.games) if moves.games > 0 else "—"]]
    var note := "Win rate is wins out of all finished FIFU games."
    if moves.games < record.played:
        note += "\nMove figures cover %d of %d games; older ones have no move data." % [moves.games, record.played]
    return {"name": name, "elo": career.elo(), "rating": "FIFU %d" % career.rating(), "style": career.title(),
        "tier": "Tournament", "accent": "#c9a24a", "coach": -1, "country": Country.of_player(name, "YOU"),
        "look": career.look, "elo_line": "Elo %d · %s" % [career.elo(), career.rating_kind(finished)],
        "standing": standing, "rows": rows, "note": note}

static func stats(elo: int, seed_text: String) -> Array:
    var base := clampi(int(20 + elo / 37.0), 1, 96)
    var result := []
    for i in range(6):
        result.append(clampi(base + int(hash(seed_text + str(i)) % 7) - 3, 1, 99))
    return result

# info: name, elo, style, tier, accent, coach (index, or -1 for a bot), icon
func open(info: Dictionary) -> void:
    previous_focus = get_viewport().gui_get_focus_owner()
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    z_index = 105
    var shade := ColorRect.new()
    shade.color = Color(0, 0, 0, 0.65)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: close())
    add_child(shade)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(center)
    var panel := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color(info.accent).darkened(0.72)
    style.border_color = Color(info.accent)
    style.set_border_width_all(3)
    style.set_corner_radius_all(18)
    style.set_content_margin_all(18)
    style.shadow_size = 18
    style.shadow_color = Color(Color(info.accent), 0.35)
    panel.add_theme_stylebox_override("panel", style)
    center.add_child(panel)
    panel.add_child(preload("res://scripts/card_art.gd").new(info.name, Color(info.accent)))
    var box := VBoxContainer.new()
    box.custom_minimum_size.x = 300
    panel.add_child(box)
    var head := HBoxContainer.new()
    box.add_child(head)
    _text(head, info.get("rating", "%d ELO" % info.elo), 22)
    head.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var flag := TextureRect.new()
    flag.texture = Country.flag(info.country)
    flag.tooltip_text = Country.NAMES.get(info.country, "No country")
    flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    flag.custom_minimum_size = Vector2(48, 24)
    flag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    head.add_child(flag)
    var button := Button.new()
    button.text = "✕"
    button.flat = true
    button.tooltip_text = "Close"
    button.custom_minimum_size = Vector2(32, 32)
    button.add_theme_color_override("font_hover_color", Color("#ff8a7a"))
    button.pressed.connect(close)
    head.add_child(button)
    if info.has("elo_line"): _text(box, info.elo_line, 14)
    if info.coach >= 0:
        var face := Portrait.new(info.coach, 140)
        face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        box.add_child(face)
    else:
        var picture: Control
        if info.has("look"):
            picture = TextureRect.new()
            picture.texture = CharacterArt.texture(info.look, 140)
        elif info.tier == "Tournament":
            picture = TextureRect.new()
            picture.texture = Country.avatar(info.name, 140)
        else:
            picture = Portrait.new(0, 140)
            picture.look_override = Portrait.look_for(info.name)
        picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        box.add_child(picture)
    _text(box, info.name, 22)
    _text(box, info.tier + " · " + info.style, 13)
    if info.has("rows"):
        _text(box, info.standing, 14)
        var grid := GridContainer.new()
        grid.name = "CareerStats"
        grid.columns = 2
        grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        grid.add_theme_constant_override("h_separation", 28)
        box.add_child(grid)
        for row in info.rows:
            for i in range(2):
                var label := Label.new()
                label.text = row[i]
                label.add_theme_font_size_override("font_size", 14)
                if i == 1:
                    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
                    label.custom_minimum_size.x = 80
                grid.add_child(label)
        _text(box, info.note, 11)
    else:
        box.add_child(stat_grid(stats(info.elo, info.name), NAMES, 14))
        _text(box, "Stats are estimated from Elo, not measured.", 11)
    button.grab_focus()
    modulate.a = 0.0
    create_tween().tween_property(self, "modulate:a", 1.0, 0.18)

func _text(parent: Node, value: String, font_size: int) -> void:
    var label := Label.new()
    label.text = value
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", font_size)
    parent.add_child(label)

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        close()

func close() -> void:
    if is_instance_valid(previous_focus): previous_focus.grab_focus()
    queue_free()
