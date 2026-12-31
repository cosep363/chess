extends ColorRect
# The award ceremony. Everything on screen is worked out from `time`, so it can be
# skipped to the end (or shown still for reduced motion) without special cases.

const Art = preload("res://scripts/character_art.gd")
const MEDALS := [["Gold", "#e8bd48"], ["Silver", "#c9ced6"], ["Bronze", "#c5804a"]]
const PLACES := ["1st", "2nd", "3rd"]
const ARRIVE := [2.0, 1.4, 0.8] # when each place walks on
const AWARD := [5.0, 3.8, 2.6]  # when each medal starts to drop; third place first
const DROP := 0.8
const END := 6.2

var winners: Array = [] # up to three of {name, score, you}, champion first
var look: Dictionary = {}
var reduced_motion := false
var time := 0.0
var clock := 0.0 # keeps running for idle movement after the ceremony ends
var figures: Array = [] # per winner: [standing, cheering]
var stage: Control
var skip_button: Button
var close_button: Button
var previous_focus: Control

func _ready() -> void:
    previous_focus = get_viewport().gui_get_focus_owner()
    color = Color("#0d0a10f5")
    z_index = 100
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for winner in winners:
        var poses := []
        for view in ["full", "cheer"]:
            poses.append(Art.texture(look, 630, view) if winner.you else Art.opponent_figure(winner.name, 630, view))
        figures.append(poses)
    stage = Control.new()
    stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(stage)
    stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    stage.draw.connect(_paint)
    var bar := HBoxContainer.new()
    bar.alignment = BoxContainer.ALIGNMENT_CENTER
    bar.add_theme_constant_override("separation", 12)
    add_child(bar)
    bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 12)
    bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
    skip_button = _button(bar, "Skip", skip)
    close_button = _button(bar, "Close", close)
    close_button.grab_focus()
    if reduced_motion:
        skip()
        set_process(false)
    else:
        modulate.a = 0.0
        create_tween().tween_property(self, "modulate:a", 1.0, 0.35)

func _button(parent: Node, text: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(120, 42)
    button.pressed.connect(action)
    parent.add_child(button)
    return button

func skip() -> void:
    time = END
    skip_button.hide()
    close_button.grab_focus()
    stage.queue_redraw()

func _process(delta: float) -> void:
    clock += delta
    time = minf(END, time + delta)
    if time >= END: skip_button.hide()
    stage.queue_redraw()

static func _ease(value: float) -> float:
    var t := clampf(value, 0.0, 1.0)
    return 1.0 - pow(1.0 - t, 3.0)

func has_medal(place: int) -> bool:
    return time >= AWARD[place] + DROP

# Column centre for a place: second on the left, champion in the middle, third right.
func column(place: int) -> float:
    var width := minf(stage.size.x / 3.0, 230.0)
    return stage.size.x / 2.0 + [0.0, -1.0, 1.0][place] * width

func _paint() -> void:
    var font := get_theme_default_font()
    var size_ := stage.size
    var width := minf(size_.x / 3.0, 230.0)
    var unit := clampf(minf(size_.y / 760.0, width / 190.0), 0.45, 1.2)
    var floor_y := size_.y - 74.0
    for side in [-1.0, 1.0]: # spotlights
        var top := Vector2(size_.x / 2.0 + side * size_.x * 0.42, 0)
        stage.draw_colored_polygon(PackedVector2Array([top, Vector2(size_.x / 2.0 - 130, floor_y), Vector2(size_.x / 2.0 + 130, floor_y)]), Color(1, 0.93, 0.72, 0.05))
    stage.draw_string(font, Vector2(0, 40), "FIFU Award Ceremony", HORIZONTAL_ALIGNMENT_CENTER, size_.x, 28 if size_.x > 500 else 22, Color("#e6c77e"))
    var caption := "The top three take the stage"
    for place in [2, 1, 0]:
        if place < winners.size() and time >= AWARD[place]:
            caption = "%s medal · %s" % [MEDALS[place][0], winners[place].name]
    stage.draw_string(font, Vector2(8, 68), caption, HORIZONTAL_ALIGNMENT_CENTER, size_.x - 16, 16, Color("#efe2c4"))
    for place in range(winners.size()):
        _paint_winner(place, column(place), floor_y, width, unit, font)
    if time >= AWARD[0] + DROP and not reduced_motion: _paint_confetti()

func _paint_winner(place: int, x: float, floor_y: float, width: float, unit: float, font: Font) -> void:
    var block_height: float = [190.0, 145.0, 115.0][place] * unit * _ease(time / 0.8)
    var block := Rect2(x - width * 0.47, floor_y - block_height, width * 0.94, block_height)
    stage.draw_rect(block, Color("#2b211a"))
    stage.draw_rect(Rect2(block.position, Vector2(block.size.x, 6 * unit)), Color(MEDALS[place][1]))
    stage.draw_rect(block, Color(MEDALS[place][1], 0.6), false, 1.5)
    if time >= 0.8:
        stage.draw_string(font, Vector2(block.position.x, block.position.y + 34 * unit), PLACES[place], HORIZONTAL_ALIGNMENT_CENTER, block.size.x, int(26 * unit), Color(MEDALS[place][1]))
        var name_size := maxi(11, int(15 * unit))
        stage.draw_multiline_string(font, Vector2(block.position.x + 3, block.position.y + 56 * unit), str(winners[place].name), HORIZONTAL_ALIGNMENT_CENTER, block.size.x - 6, name_size, 2, Color("#f4ead2"))
        stage.draw_string(font, Vector2(block.position.x, block.end.y - 8), "%.1f pts" % winners[place].score, HORIZONTAL_ALIGNMENT_CENTER, block.size.x, maxi(11, int(13 * unit)), Color("#bdb8af"))

    var arrived := _ease((time - ARRIVE[place]) / 0.6)
    if arrived <= 0.0: return
    var awarded: float = time - (AWARD[place] + DROP)
    var cheering := awarded >= 0.0
    var texture: Texture2D = figures[place][1 if cheering else 0]
    var height := 300.0 * unit
    var tall := Vector2(height * 100.0 / 210.0, height)
    var hop := 0.0
    var breathe := 0.0
    if not reduced_motion:
        if cheering and awarded < 1.2: hop = absf(sin(awarded * TAU / 0.8)) * 18.0 * unit * (1.0 - awarded / 1.2)
        breathe = sin(clock * 2.2 + place * 2.0) * 1.5 * unit
    var at := Vector2(x - tall.x / 2.0, block.position.y - tall.y + 5 * unit - hop + (1.0 - arrived) * 40.0)
    stage.draw_texture_rect(texture, Rect2(at + Vector2(0, breathe), Vector2(tall.x, tall.y - breathe)), false, Color(1, 1, 1, arrived))

    var drop := _ease((time - AWARD[place]) / DROP)
    if time < AWARD[place]: return
    var chest := at + Vector2(tall.x / 2.0, tall.y * 108.0 / 210.0 + breathe)
    var medal := Vector2(chest.x, lerpf(at.y - 40.0 * unit, chest.y, drop))
    var collar := at + Vector2(tall.x / 2.0, tall.y * 76.0 / 210.0 + breathe)
    var ribbon_top := medal.y - 26 * unit if drop < 1.0 else collar.y
    for side in [-1.0, 1.0]:
        stage.draw_line(Vector2(medal.x + side * 12 * unit, ribbon_top), medal, Color("#9d2f3c"), 5 * unit, true)
    stage.draw_circle(medal, 14 * unit, Color(MEDALS[place][1]).darkened(0.3))
    stage.draw_circle(medal, 11 * unit, Color(MEDALS[place][1]))
    stage.draw_string(font, medal + Vector2(-10 * unit, 5 * unit), str(place + 1), HORIZONTAL_ALIGNMENT_CENTER, 20 * unit, int(15 * unit), Color("#2a1c0c"))
    if winners[place].you:
        stage.draw_string(font, Vector2(x - width / 2.0, at.y - 6), "YOU", HORIZONTAL_ALIGNMENT_CENTER, width, int(17 * unit), Color("#8fe0a0"))

# Placed from the clock rather than stored, so there is nothing to update each frame.
func _paint_confetti() -> void:
    var tints := ["#e8bd48", "#d9675c", "#6fbf73", "#6aa7e0", "#f4ead2"]
    var falling := clock if time >= END else time
    for i in range(110):
        var speed := 70.0 + (i * 37) % 90
        var x := fposmod(i * 97.3 + sin(falling * 1.7 + i) * 22.0, stage.size.x)
        var y := fposmod(i * 53.0 + falling * speed, stage.size.y)
        var turn := falling * 4.0 + i
        stage.draw_line(Vector2(x, y), Vector2(x, y) + Vector2(cos(turn), sin(turn)) * 7.0, Color(tints[i % 5], 0.85), 3.0)

func close() -> void:
    if is_queued_for_deletion(): return
    if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree(): previous_focus.grab_focus()
    queue_free()

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        close()
