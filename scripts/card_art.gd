extends Control
# A background seeded by the card owner's name: pattern, spacing, emblem and accent.

# Hand-picked [pattern, emblem, spacing] for the Coaches.
const DESIGNS := {"Bobby Fischer":[3,"♗",0], "Mikhail Tal":[2,"♞",0], "José Raúl Capablanca":[4,"♔",4], "Hikaru Nakamura":[0,"♞",1], "Magnus Carlsen":[1,"♔",3], "GothamChess":[4,"♖",2], "WittyAlien":[5,"♘",0],
    "Rookfire":[2,"♜",1], "Quiet Knight":[1,"♘",0], "Endgame Sage":[3,"♚",4], "Coach Clover":[5,"♙",3], "Opening Atlas":[4,"♗",0], "Vector":[2,"♕",4]}
var design: Array = []
var seed_value := 0
var accent := Color.WHITE

func _init(owner_name: String, color: Color) -> void:
    seed_value = absi(hash(owner_name))
    accent = color.lightened(0.25)
    accent.h = fposmod(accent.h + (seed_value % 17 - 8) / 100.0, 1.0)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    design = DESIGNS.get(owner_name, [seed_value % 6, ["♔","♕","♖","♗","♘","♙","♚","♛","♜","♝","♞"][seed_value % 11], seed_value % 5])
    clip_contents = false

# Victorian card back: damask paper, an arched cameo frame and gilt corner scrolls.
func _draw() -> void:
    var gilt := Color("#c9a45a")
    var gap: float = 34.0 + design[2] * 4.0
    var petals: int = 3 + design[0]
    for row in range(int(size.y / gap) + 2):
        for column in range(int(size.x / gap) + 2):
            var at := Vector2(column * gap + (row % 2) * gap / 2.0, row * gap)
            for i in range(petals):
                draw_circle(at + Vector2.from_angle(i * TAU / petals) * 7.0, 3.0, Color(accent, 0.10))
            draw_circle(at, 2.0, Color(gilt, 0.16))
    var middle := Vector2(size.x / 2.0, 118)
    draw_circle(middle, 70, Color(0, 0, 0, 0.28))
    draw_arc(middle, 70, PI, TAU, 40, Color(gilt, 0.7), 2.0, true)
    draw_arc(middle, 76, PI, TAU, 40, Color(gilt, 0.35), 1.0, true)
    for side in [-1.0, 1.0]:
        draw_line(middle + Vector2(side * 70, 0), middle + Vector2(side * 70, 52), Color(gilt, 0.7), 2.0)
    draw_rect(Rect2(Vector2(5, 5), size - Vector2(10, 10)), Color(gilt, 0.5), false, 1.0)
    # Corner brackets sit in the card's margin, clear of the lettering.
    for corner in [Vector2(-14, -14), Vector2(size.x + 14, -14), Vector2(-14, size.y + 14), size + Vector2(14, 14)]:
        var inward := Vector2(1 if corner.x < size.x / 2 else -1, 1 if corner.y < size.y / 2 else -1)
        draw_line(corner, corner + Vector2(inward.x * 30, 0), gilt, 2.0)
        draw_line(corner, corner + Vector2(0, inward.y * 30), gilt, 2.0)
    draw_string(get_theme_default_font(), Vector2(size.x - 92, size.y - 62), design[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 84, Color(gilt, 0.14))
