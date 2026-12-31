extends Control
# One FIFU game, from the player's side: above the middle line the player was better.

signal point_selected(index: int)

const MoveRating = preload("res://scripts/move_rating.gd")
const Profile = preload("res://scripts/fifu_profile.gd")
const LIMIT := 600 # centipawns; larger scores (and mates) sit on the edge
const BANDS := ["#2a3440", "#33302a", "#3a2a2e"]
const TOP := 22.0
var moves: Array = []
var phases: Array = []
var selected := -1

func _init() -> void:
    custom_minimum_size = Vector2(260, 220)
    focus_mode = Control.FOCUS_ALL
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    tooltip_text = "Click a point, or use the left and right arrow keys"
    focus_entered.connect(queue_redraw)
    focus_exited.connect(queue_redraw)

func set_moves(value: Array) -> void:
    moves = value
    phases = Profile.phases(moves)
    selected = -1
    if not moves.is_empty(): select(0)
    queue_redraw()

func select(index: int) -> void:
    if moves.is_empty(): return
    selected = clampi(index, 0, moves.size() - 1)
    queue_redraw()
    point_selected.emit(selected)

func point_of(index: int) -> Vector2:
    var mid := TOP + (size.y - TOP) / 2.0
    var share := clampf(float(moves[index].eval) / LIMIT, -1.0, 1.0)
    return Vector2((index + 0.5) * size.x / moves.size(), mid - share * ((size.y - TOP) / 2.0 - 8.0))

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color("#171310"))
    if moves.is_empty(): return
    var font := get_theme_default_font()
    var step := size.x / moves.size()
    var start := 0
    for i in range(1, moves.size() + 1):
        if i < moves.size() and phases[i] == phases[start]: continue
        var band := Rect2(start * step, 0, (i - start) * step, size.y)
        draw_rect(band, Color(BANDS[phases[start]]))
        draw_line(band.position, Vector2(band.position.x, size.y), Color("#c9a45a", 0.5), 1)
        var title: String = Profile.PHASES[phases[start]]
        if font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 8 > band.size.x: title = title.left(3)
        draw_string(font, Vector2(band.position.x + 4, 15), title, HORIZONTAL_ALIGNMENT_LEFT, band.size.x - 4, 13, Color("#efe2c4"))
        start = i
    var mid := TOP + (size.y - TOP) / 2.0
    draw_line(Vector2(0, mid), Vector2(size.x, mid), Color("#8a7d68"), 1)
    for i in range(moves.size()):
        var top := point_of(i)
        var color := Color("#6fbf73") if float(moves[i].eval) >= 0 else Color("#d9675c")
        draw_rect(Rect2(i * step, minf(top.y, mid), maxf(1.0, step - 1.0), absf(top.y - mid)), Color(color, 0.28))
    var line := PackedVector2Array()
    for i in range(moves.size()): line.append(point_of(i))
    if line.size() > 1: draw_polyline(line, Color("#f4e1ad"), 2, true)
    draw_string(font, Vector2(4, TOP + 14), "You better +6", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#9fd4a2"))
    draw_string(font, Vector2(4, size.y - 5), "Opponent better −6", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#eca59d"))
    for i in range(moves.size()):
        if not moves[i].mine: continue
        var grade: String = moves[i].grade
        var notable := grade in ["Brilliant", "Great", "Mistake", "Blunder"]
        draw_circle(point_of(i), 5.0 if notable else 3.0, Color(MoveRating.COLORS.get(grade, "#ffffff")))
    if selected >= 0:
        var at := point_of(selected)
        draw_line(Vector2(at.x, TOP), Vector2(at.x, size.y), Color("#ffffff", 0.45), 1)
        draw_arc(at, 8, 0, TAU, 24, Color.WHITE, 2, true)
    if has_focus(): draw_rect(Rect2(Vector2.ONE, size - Vector2.ONE * 2), Color("#c9a45a"), false, 2)

func _gui_input(event: InputEvent) -> void:
    if moves.is_empty(): return
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        grab_focus()
        select(int(event.position.x / size.x * moves.size()))
        accept_event()
    elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
        select(selected + (1 if event.is_action_pressed("ui_right") else -1))
        accept_event()
