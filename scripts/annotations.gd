extends Control
# Right-click arrows and circles, stored in board coordinates so they survive board flips.

var marks := []
var rect_of: Callable

func _init() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func toggle(from: Vector2i, to: Vector2i, color: Color) -> void:
    var before := marks.size()
    # A plain click on an arrow's end removes what touches that square.
    marks = marks.filter(func(m): return not (from in [m.from, m.to]) if from == to else not (m.from == from and m.to == to))
    if marks.size() == before: marks.append({"from": from, "to": to, "color": color})
    queue_redraw()

func clear() -> void:
    marks.clear()
    queue_redraw()

func _process(_delta: float) -> void:
    if not marks.is_empty(): queue_redraw()

func _draw() -> void:
    for m in marks:
        var a: Rect2 = rect_of.call(m.from)
        var b: Rect2 = rect_of.call(m.to)
        var start := a.get_center() - global_position
        var end := b.get_center() - global_position
        var width := a.size.x * 0.14
        if m.from == m.to:
            draw_arc(start, a.size.x * 0.44, 0, TAU, 40, m.color, width * 0.55, true)
            continue
        var way := (end - start).normalized()
        var base := end - way * a.size.x * 0.36
        draw_line(start + way * a.size.x * 0.25, base, m.color, width, true)
        draw_colored_polygon(PackedVector2Array([end, base + way.orthogonal() * width * 1.4, base - way.orthogonal() * width * 1.4]), m.color)
