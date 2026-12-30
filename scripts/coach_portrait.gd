extends Control
# Original illustrated portraits, one look per Coach index.

# skin, hair, clothes, hair style, glasses, beard
const LOOKS := [
    ["#dfae85","#141010","#405548",0,false,false], ["#f1c7a3","#6b4a30","#466d56",0,false,false],
    ["#edbf9d","#2a1b14","#3c6e47",0,false,true], ["#efc4a0","#3a281c","#5a3b7a",0,false,false],
    ["#f5d3b5","#d9b45a","#35507a",2,true,false], ["#6e432d","#0f0c0a","#b07a2c",3,false,true],
    ["#efc09a","#8a8a8a","#505c55",3,true,true], ["#d9a177","#2b1b2f","#a04f78",1,false,false],
    ["#f0c4a0","#6b3f22","#587a34",1,true,false], ["#a96f4d","#d8d8d8","#6a2f33",0,false,false],
    ["#efc3a0","#7a5232","#3e5547",0,false,false], ["#e9bd9c","#1c1512","#5a2430",0,false,false], ["#e3b48e","#171210","#2f4a3c",0,false,false]]

var look_override: Array = []

static func look_for(owner_name: String) -> Array:
    var h := absi(hash(owner_name))
    return [["#f1c7a3","#d9a177","#b97a56","#8d5a3b","#f5d3b5"][h % 5], ["#2a1b14","#6b4a30","#b5532a","#d9b45a","#8a8a8a","#15110f"][h / 5 % 6],
        ["#3f6f8f","#7a3f8f","#2f7a5b","#9b3d3d","#35507a","#b07a2c","#505c55"][h / 31 % 7], h / 217 % 4, h / 7 % 3 == 0, h / 11 % 4 == 0]

var index := 0:
    set(value):
        if value != index:
            index = value
            queue_redraw()

func _init(coach: int = 0, side: float = 56.0) -> void:
    index = coach
    custom_minimum_size = Vector2(side, side)
    size_flags_vertical = Control.SIZE_SHRINK_CENTER
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
    var look: Array = look_override if not look_override.is_empty() else LOOKS[index % LOOKS.size()]
    var s := minf(size.x, size.y) / 100.0
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
    var hair := Color(look[1])
    var skin := Color(look[0])
    var cloth := Color(look[2])
    for i in range(8):
        draw_circle(Vector2(50, 50 - i * 2), 50 - i * 5, cloth.darkened(0.7 - i * 0.05))
    if look[3] == 1: draw_circle(Vector2(50, 46), 31, hair.darkened(0.15))
    draw_colored_polygon(PackedVector2Array([Vector2(17, 89), Vector2(30, 76), Vector2(50, 71), Vector2(70, 76), Vector2(83, 89), Vector2(67, 97), Vector2(50, 100), Vector2(33, 97)]), cloth)
    draw_rect(Rect2(42, 60, 16, 17), skin.darkened(0.12))
    draw_colored_polygon(PackedVector2Array([Vector2(40, 74), Vector2(50, 86), Vector2(60, 74), Vector2(50, 78)]), Color("#f3ead9"))
    for x in [27, 73]: draw_circle(Vector2(x, 48), 5, skin.darkened(0.08))
    var face := PackedVector2Array()
    for i in range(36):
        var angle := i * TAU / 36.0
        var narrow := 1.0 - maxf(0.0, sin(angle)) * 0.14
        face.append(Vector2(50 + cos(angle) * 23 * narrow, 46 + sin(angle) * (27 if sin(angle) > 0 else 24)))
    draw_colored_polygon(face, skin)
    draw_arc(Vector2(50, 47), 20, -0.5, 1.2, 16, Color(0, 0, 0, 0.09), 6, true)
    draw_circle(Vector2(40, 36), 7, Color(1, 1, 1, 0.08))
    if look[5]: draw_arc(Vector2(50, 52), 17, 0.3, PI - 0.3, 24, Color(hair, 0.85), 7, true)
    if look[3] != 3:
        draw_arc(Vector2(50, 43), 22, PI - 0.15, TAU + 0.15, 32, hair, 11, true)
        draw_arc(Vector2(47, 40), 21, PI + 0.5, TAU - 0.9, 20, hair.lightened(0.18), 3, true)
    if look[3] == 2: draw_circle(Vector2(50, 14), 10, hair)
    for x in [41, 59]:
        draw_line(Vector2(x - 6, 39), Vector2(x + 6, 38.5), hair.darkened(0.2), 2.2, true)
        draw_circle(Vector2(x, 45), 3.4, Color("#f8f4ee"))
        draw_circle(Vector2(x, 45), 2.0, Color("#3b2a20"))
        draw_circle(Vector2(x + 0.7, 44.3), 0.6, Color.WHITE)
        if look[4]: draw_arc(Vector2(x, 45), 8, 0, TAU, 24, Color("#e6d3a8"), 1.6, true)
    draw_polyline(PackedVector2Array([Vector2(50, 45), Vector2(47.5, 55), Vector2(51.5, 56)]), skin.darkened(0.3), 1.6, true)
    draw_arc(Vector2(50, 58), 8, 0.5, PI - 0.5, 16, Color("#8d453f"), 2.2, true)
    draw_arc(Vector2(50, 50), 48.5, 0, TAU, 64, Color("#d9bd7a"), 2, true)
