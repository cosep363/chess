extends Control

var target_score := 0
var mate := 0
var displayed := 0.5
var displayed_score := 0.0
var flipped := false
var reduced_motion := false
var available := false
var moving := false
var last_label := ""

func update_score(score: int, mate_in: int, is_flipped: bool, ready_: bool, reduce: bool) -> void:
    var changed := target_score != score or mate != mate_in or available != ready_ or flipped != is_flipped or reduced_motion != reduce
    target_score = score
    mate = mate_in
    flipped = is_flipped
    available = ready_
    reduced_motion = reduce
    if not changed: return
    tooltip_text = "Engine evaluation, White perspective: " + (score_text(score,mate_in) if ready_ else "Analyzing")
    if reduced_motion:
        displayed = _fraction()
        displayed_score = float(target_score) if available else 0.0
    moving = not reduced_motion
    queue_redraw()

static func score_text(score: int, mate_in: int) -> String:
    if absi(mate_in) == 10000: return "M0" if mate_in > 0 else "-M0"
    if mate_in != 0: return ("M" if mate_in > 0 else "-M") + str(absi(mate_in))
    return ("%+.1f" % (score / 100.0)) if absi(score) >= 5 else "0.0"

func _fraction() -> float:
    if not available: return 0.5
    if mate != 0: return 0.97 if mate > 0 else 0.03
    return clampf(0.5 + 0.47 * tanh(target_score / 400.0), 0.03, 0.97)

func _process(delta: float) -> void:
    if not moving: return
    # Exponential easing is continuous even when an update arrives mid-transition.
    var blend := 1.0 - exp(-minf(delta,0.1) / 0.19)
    displayed = lerpf(displayed, _fraction(), blend)
    var numeric_goal := float(target_score) if available and mate == 0 else 0.0
    displayed_score = lerpf(displayed_score, numeric_goal, blend)
    if absf(displayed - _fraction()) < 0.0005 and absf(displayed_score-numeric_goal) < 0.5:
        displayed = _fraction()
        displayed_score = numeric_goal
        moving = false
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size), Color("#322b26"))
    var height := size.y * displayed
    draw_rect(Rect2(0, 0 if flipped else size.y-height, size.x, height), Color("#e9e5d9"))
    var label := "…"
    if available:
        label = score_text(target_score,mate) if mate != 0 else score_text(roundi(displayed_score),0)
    last_label = label
    var font := ThemeDB.fallback_font
    var font_size := 11
    var width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
    var y := 16.0 if flipped else size.y-6
    # A small backing keeps the score legible at either extreme.
    draw_rect(Rect2(0,0 if flipped else size.y-21,size.x,21),Color("#403732"))
    draw_string(font,Vector2((size.x-width)/2,y),label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color.WHITE)
