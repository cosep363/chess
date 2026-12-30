extends RefCounted
# Simplified flags and generated avatars, built as textures so Tree rows can use them.

const NAMES := {"NOR":"Norway","USA":"United States","IND":"India","CHN":"China","FRA":"France","NED":"Netherlands","UZB":"Uzbekistan","GER":"Germany","HUN":"Hungary","RUS":"Russia","BUL":"Bulgaria","CAN":"Canada","SWE":"Sweden","ENG":"England","ESP":"Spain","ARM":"Armenia","CUB":"Cuba","LVA":"Latvia"}
const COACHES := {"Hikaru Nakamura":"USA","Magnus Carlsen":"NOR","GothamChess":"USA","WittyAlien":"BUL","Bobby Fischer":"USA","Mikhail Tal":"LVA","José Raúl Capablanca":"CUB"}

static func of_player(name: String, fed: String = "") -> String:
    if name == "Ian Nepomniachtchi": return "RUS"
    return fed if fed != "" else COACHES.get(name, "")

const FILES := {"NOR":"no","USA":"us","IND":"in","CHN":"cn","FRA":"fr","NED":"nl","UZB":"uz","GER":"de","HUN":"hu","RUS":"ru","BUL":"bg","CAN":"ca","SWE":"se","ENG":"gb-eng","ESP":"es","ARM":"am","CUB":"cu","LVA":"lv"}

static func flag(code: String, height: int = 24) -> ImageTexture:
    if FILES.has(code):
        var real: Image = load("res://assets/flags/%s.svg" % FILES[code]).get_image()
        if real.is_compressed(): real.decompress()
        real.resize(roundi(height * real.get_width() / float(real.get_height())), height, Image.INTERPOLATE_LANCZOS)
        return ImageTexture.create_from_image(real)
    var img := Image.create(30, 20, false, Image.FORMAT_RGBA8)
    # Neutral globe when no country is assigned.
    for y in 20:
            for x in 30:
                var d := Vector2(x - 15, y - 10).length()
                if d < 9: img.set_pixel(x, y, Color("#dddddd") if x == 15 or y == 10 or d > 7.5 else Color("#4677a8"))
    return ImageTexture.create_from_image(img)

const Tournament = preload("res://scripts/tournament.gd")
# skin, hair, clothes, beard
const REAL := {"Hikaru Nakamura":["dfae85","141010","2f3f55",false], "Magnus Carlsen":["f1c7a3","6b4a30","26466d",false],
    "GothamChess":["edbf9d","2a1b14","3c6e47",true], "Levy Rozman (GothamChess)":["edbf9d","2a1b14","3c6e47",true], "WittyAlien":["efc4a0","3a281c","5a3b7a",false]}

static func _silhouette(name: String, side: int) -> ImageTexture:
    var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
    var back := Color.from_hsv((absi(hash(name)) % 360) / 360.0, 0.4, 0.4)
    for y in 32:
        for x in 32:
            if Vector2(x - 15.5, y - 15.5).length() > 16: continue
            var person: bool = Vector2(x - 15.5, y - 12).length() < 7 or Vector2(x - 15.5, (y - 30) * 1.3).length() < 12
            img.set_pixel(x, y, Color("#e8e2d6") if person else back)
    img.resize(side, side)
    return ImageTexture.create_from_image(img)

static func avatar(name: String, side: int = 28) -> ImageTexture:
    var h := absi(hash(name))
    # Real people without a drawn likeness get a neutral silhouette, never a random face.
    if not REAL.has(name):
        for person in Tournament.ROSTER + Tournament.CREATOR_ROSTER:
            if person[0] == name: return _silhouette(name, side)
    var real: Array = REAL.get(name, [])
    var skin := Color(["f1c7a3","d9a177","b97a56","8d5a3b","f5d3b5"][h % 5])
    var hair := Color.from_hsv((h / 7 % 100) / 100.0, 0.55, 0.15 + (h / 11 % 6) / 10.0)
    var shirt := Color.from_hsv((h % 360) / 360.0, 0.5, 0.6)
    var glasses: bool = h / 17 % 3 == 0 and real.is_empty()
    var fringe := 3 if not real.is_empty() else h % 3
    if not real.is_empty():
        skin = Color(real[0])
        hair = Color(real[1])
        shirt = Color(real[2])
    var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
    for y in 32:
        for x in 32:
            var p := Vector2(x - 15.5, y - 15.5)
            if p.length() > 16: continue
            var c := shirt.darkened(0.6)
            var face := Vector2(x - 15.5, y - 15).length()
            if y > 23 and absf(p.x) < 11: c = shirt
            if face < 9.5: c = skin if y > 10 + fringe % 3 else hair
            elif face < 11.5 and y < (15 if not real.is_empty() else 14 + h / 13 % 10): c = hair
            if y == 15 and (x == 12 or x == 19): c = Color.BLACK
            if not real.is_empty() and real[3] and face < 9.5 and y > 19: c = hair
            if glasses and y == 14 and absi(x - 15) < 7: c = Color("#e6d3a8")
            img.set_pixel(x, y, c)
    img.resize(side, side)
    return ImageTexture.create_from_image(img)
