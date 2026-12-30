extends Control
func _draw() -> void:
    var c := size/2
    draw_circle(c,minf(size.x,size.y)*0.47,Color("#4c3c32"),true,-1,true)
    draw_arc(c,minf(size.x,size.y)*0.46,0,TAU,64,Color("#d8b77d"),1.5,true)
    var points := PackedVector2Array()
    for p in [Vector2(-.23,.22),Vector2(.23,.22),Vector2(.20,.13),Vector2(.14,.10),
        Vector2(.17,-.12),Vector2(.23,-.17),Vector2(.23,-.27),Vector2(.13,-.27),
        Vector2(.13,-.20),Vector2(.05,-.20),Vector2(.05,-.29),Vector2(-.05,-.29),
        Vector2(-.05,-.20),Vector2(-.13,-.20),Vector2(-.13,-.27),Vector2(-.23,-.27),
        Vector2(-.23,-.17),Vector2(-.17,-.12),Vector2(-.14,.10),Vector2(-.20,.13)]:
        points.append(c+p*size.x)
    draw_colored_polygon(points,Color("#d8b77d"))
    draw_line(c+Vector2(-.17,.13)*size.x,c+Vector2(.17,.13)*size.x,Color("#4c3c32"),2,true)
