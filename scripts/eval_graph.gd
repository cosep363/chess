extends Control

signal ply_selected(ply: int)
var scores: Array[float] = []
var selected := -1

func set_history(history: Array, index: int) -> void:
    scores.clear()
    for i in range(history.size()):
        var score := float(history[i].analysis.score) / 100.0
        scores.append(clampf(score if history[i].before.turn == "w" else -score, -6.0, 6.0))
    selected = index
    queue_redraw()

func _draw() -> void:
    var rect := Rect2(Vector2.ZERO, size)
    draw_rect(rect, Color("#29221d"))
    var mid := size.y / 2
    draw_line(Vector2(0,mid), Vector2(size.x,mid), Color("#807361"), 1)
    var points := PackedVector2Array()
    for i in range(scores.size()):
        var x := (i + 0.5) * size.x / maxf(1, scores.size())
        var y := mid - scores[i] / 6.0 * (mid - 3)
        points.append(Vector2(x,y))
    if points.size() > 1: draw_polyline(points, Color("#d6bb82"), 2, true)
    if selected >= 0 and selected < points.size():
        draw_circle(points[selected], 4, Color("#f4e1ad"))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not scores.is_empty():
        ply_selected.emit(clampi(int(event.position.x / size.x * scores.size()), 0, scores.size()-1))
