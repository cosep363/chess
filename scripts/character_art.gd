extends RefCounted
# The player's character. Every picture of the player (icon, card, preview and full
# body) is built here from the same selections, so they always match.

const HAIR_STYLES := ["Short", "Side part", "Long", "Bun", "Curly", "Buzz cut", "Ponytail", "Bald"]
const HAIR_COLORS := [["Black", "#17120f"], ["Dark brown", "#3a2418"], ["Brown", "#6b4a30"], ["Auburn", "#8c3b22"],
    ["Blonde", "#d9b45a"], ["Grey", "#9a9a9a"], ["White", "#e6e2da"], ["Blue", "#35618f"]]
const EYEWEAR := ["None", "Round", "Square", "Half-rim", "Sunglasses"]
const SKINS := [["Porcelain", "#f5d3b5"], ["Fair", "#f1c7a3"], ["Tan", "#d9a177"], ["Olive", "#b97a56"],
    ["Brown", "#8d5a3b"], ["Deep", "#5c3825"]]
# Selection key, title shown to the player, and its options.
const PARTS := [["hair", "Hairstyle", HAIR_STYLES], ["hair_color", "Hair color", HAIR_COLORS],
    ["eyewear", "Glasses", EYEWEAR], ["skin", "Skin tone", SKINS]]
const DEFAULT := {"hair": 0, "hair_color": 1, "eyewear": 0, "skin": 1}
const JACKET := "#2f4a5e"
const Country = preload("res://scripts/country.gd")

static var _cache: Dictionary = {}

# Saved or partial selections are turned into a complete, valid look.
static func complete(look: Dictionary) -> Dictionary:
    var result := {}
    for part in PARTS:
        var key: String = part[0]
        var value = look.get(key, DEFAULT[key])
        result[key] = clampi(int(value), 0, part[2].size() - 1) if value is int or value is float else DEFAULT[key]
    return result

static func option_name(key: String, index: int) -> String:
    for part in PARTS:
        if part[0] == key:
            var option = part[2][index]
            return str(option[0]) if option is Array else str(option)
    return ""

# view "portrait" is a 100 x 100 head and shoulders; "full" is a 100 x 210 standing
# figure and "cheer" is the same figure with both arms raised.
static func svg(look: Dictionary, view: String = "portrait") -> String:
    var chosen := complete(look)
    return _compose(SKINS[chosen.skin][1], HAIR_COLORS[chosen.hair_color][1], chosen.hair, chosen.eyewear, view, JACKET, false)

static func _compose(skin: String, hair: String, hair_style: int, eyewear: int, view: String, jacket: String, beard: bool) -> String:
    var shade := "#" + Color(skin).darkened(0.14).to_html(false)
    var line := "#" + Color(skin).darkened(0.35).to_html(false)
    var brow := "#" + Color(hair).darkened(0.25).to_html(false)
    var full := view != "portrait"
    var out := '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="%d" viewBox="0 0 100 %d">' % ([210, 210] if full else [100, 100])
    if not full:
        out += '<circle cx="50" cy="50" r="49" fill="#22303a"/><circle cx="50" cy="42" r="40" fill="#2c3e4a"/>'
    out += _hair_back(hair_style, hair)
    out += _body(skin, jacket, view == "cheer") if full else '<path d="M14 87C18 76 32 72 50 71C68 72 82 76 86 87C77 95 64 99 50 99C36 99 23 95 14 87Z" fill="%s"/>' % jacket
    out += '<rect x="42" y="60" width="16" height="17" fill="%s"/>' % shade
    out += '<path d="M40 74L50 88L60 74L50 78Z" fill="#f3ead9"/>'
    out += '<circle cx="27" cy="48" r="5" fill="%s"/><circle cx="73" cy="48" r="5" fill="%s"/>' % [shade, shade]
    out += '<path d="M27 45C27 31 37 22 50 22C63 22 73 31 73 45C73 62 61 73 50 73C39 73 27 62 27 45Z" fill="%s"/>' % skin
    for x in [41, 59]:
        out += '<path d="M%d 39Q%d 37 %d 39" fill="none" stroke="%s" stroke-width="2.2" stroke-linecap="round"/>' % [x - 6, x, x + 6, brow]
        out += '<circle cx="%d" cy="45" r="3.4" fill="#f8f4ee"/><circle cx="%d" cy="45" r="2" fill="#3b2a20"/>' % [x, x]
    out += '<path d="M50 46L47.5 55L51.5 56" fill="none" stroke="%s" stroke-width="1.6" stroke-linecap="round"/>' % line
    if beard:
        out += '<path d="M29 52C32 68 41 74 50 74C59 74 68 68 71 52C64 62 58 57 50 57C42 57 36 62 29 52Z" fill="%s"/>' % hair
    out += '<path d="M43 61Q50 67 57 61" fill="none" stroke="#8d453f" stroke-width="2.2" stroke-linecap="round"/>'
    out += _hair_front(hair_style, hair)
    out += _glasses(eyewear)
    if not full:
        out += '<circle cx="50" cy="50" r="48.5" fill="none" stroke="#d9bd7a" stroke-width="2"/>'
    return out + '</svg>'

static func _body(skin: String, jacket: String, raised: bool) -> String:
    var out := '<ellipse cx="50" cy="204" rx="32" ry="4" fill="#000000" fill-opacity="0.3"/>'
    out += '<path d="M33 128L67 128L64 198L53 198L50 150L47 198L36 198Z" fill="#22252b"/>'
    out += '<path d="M35 195L47 195L47 204L30 204C30 199 32 196 35 195Z" fill="#14100e"/>'
    out += '<path d="M65 195L53 195L53 204L70 204C70 199 68 196 65 195Z" fill="#14100e"/>'
    var arms := [["M28 80C20 88 17 110 17 128L27 129C28 112 31 100 35 94Z", 22, 133], ["M72 80C80 88 83 110 83 128L73 129C72 112 69 100 65 94Z", 78, 133]]
    if raised:
        arms = [["M28 86C16 80 8 62 7 42L17 40C20 58 27 68 40 76Z", 11, 36], ["M72 86C84 80 92 62 93 42L83 40C80 58 73 68 60 76Z", 89, 36]]
    for side in arms:
        out += '<path d="%s" fill="%s"/>' % [side[0], jacket]
        out += '<circle cx="%d" cy="%d" r="5.5" fill="%s"/>' % [side[1], side[2], skin]
    out += '<path d="M42 72C30 74 25 79 27 90L32 136L68 136L73 90C75 79 70 74 58 72L50 90Z" fill="%s"/>' % jacket
    out += '<path d="M42 72L50 90L58 72L50 76Z" fill="#f3ead9"/>'
    out += '<path d="M50 90L50 136" stroke="#1d3040" stroke-width="1.5"/>'
    out += '<circle cx="54" cy="104" r="1.8" fill="#c9a45a"/><circle cx="54" cy="118" r="1.8" fill="#c9a45a"/>'
    return out

static func _hair_back(style: int, color: String) -> String:
    var dark := "#" + Color(color).darkened(0.18).to_html(false)
    match HAIR_STYLES[style]:
        "Long": return '<path d="M22 44C20 18 37 13 50 13C63 13 80 18 78 44L83 84C74 90 65 85 65 76L35 76C35 85 26 90 17 84Z" fill="%s"/>' % dark
        "Bun": return '<circle cx="50" cy="13" r="10" fill="%s"/>' % color
        "Ponytail": return '<path d="M62 22C86 18 90 42 82 58C79 68 82 76 89 79C76 84 68 72 71 60C76 46 74 36 62 30Z" fill="%s"/>' % dark
        "Curly":
            var out := ""
            for at in [[28, 34], [25, 46], [27, 57], [72, 34], [75, 46], [73, 57]]:
                out += '<circle cx="%d" cy="%d" r="9" fill="%s"/>' % [at[0], at[1], dark]
            return out
    return ""

static func _hair_front(style: int, color: String) -> String:
    var light := "#" + Color(color).lightened(0.2).to_html(false)
    var shape := '<path d="%s" fill="%s"/>'
    var shine := '<path d="M36 25Q45 19 57 21" fill="none" stroke="%s" stroke-width="2.5" stroke-linecap="round"/>' % light
    match HAIR_STYLES[style]:
        "Short": return shape % ["M26 46C23 24 36 16 50 16C65 16 77 25 74 46C71 38 70 33 66 30C56 35 41 34 34 30C30 34 28 40 26 46Z", color] + shine
        "Side part": return shape % ["M26 49C20 22 38 14 54 15C71 16 80 29 74 48C72 40 69 33 63 28C54 38 40 41 29 40C28 43 27 46 26 49Z", color] + shine
        "Long": return shape % ["M27 47C24 24 37 17 50 17C63 17 76 24 73 47C68 35 60 30 50 26C42 33 33 36 27 47Z", color] + shine
        "Bun", "Ponytail": return shape % ["M27 44C26 24 37 18 50 18C63 18 74 24 73 44C67 31 58 28 50 28C42 28 33 31 27 44Z", color] + shine
        "Curly":
            var out := ""
            for at in [[30, 32], [36, 23], [46, 18], [57, 19], [66, 25], [71, 33], [41, 27], [52, 26], [61, 29]]:
                out += '<circle cx="%d" cy="%d" r="8" fill="%s"/>' % [at[0], at[1], color]
            return out
        "Buzz cut": return '<path d="M27 43C26 27 37 21 50 21C63 21 74 27 73 43C68 32 60 29 50 29C40 29 32 32 27 43Z" fill="%s" fill-opacity="0.75"/>' % color
    return ""

static func _glasses(style: int) -> String:
    var frame := ' fill="none" stroke="#8a6a2f" stroke-width="1.8" stroke-linecap="round"'
    var bridge := '<path d="M49 44L51 44M33 44L28 45M67 44L72 45"%s/>' % frame
    match EYEWEAR[style]:
        "Round": return '<circle cx="41" cy="45" r="8"%s/><circle cx="59" cy="45" r="8"%s/>' % [frame, frame] + bridge
        "Square": return '<rect x="33" y="39" width="16" height="12" rx="2"%s/><rect x="51" y="39" width="16" height="12" rx="2"%s/>' % [frame, frame] + bridge
        "Half-rim": return '<path d="M33 41L49 41M51 41L67 41M33 41Q33 52 41 52Q49 52 49 41M51 41Q51 52 59 52Q67 52 67 41" fill="none" stroke="#c9a45a" stroke-width="1.2"/><path d="M33 41L49 41M51 41L67 41" stroke="#14100e" stroke-width="2.6"/>' + '<path d="M49 42L51 42M33 42L28 45M67 42L72 45" fill="none" stroke="#14100e" stroke-width="1.7"/>'
        "Sunglasses": return '<path d="M32 40L49 40Q49 53 41 53Q32 53 32 40ZM51 40L68 40Q68 53 59 53Q51 53 51 40Z" fill="#101316" stroke="#c9a45a" stroke-width="1.4"/><path d="M49 42L51 42M32 42L28 45M68 42L72 45" fill="none" stroke="#c9a45a" stroke-width="1.6"/><path d="M35 43L40 43M54 43L59 43" stroke="#6f8796" stroke-width="1.5" stroke-linecap="round"/>'
    return ""

static func texture(look: Dictionary, height: int = 28, view: String = "portrait") -> ImageTexture:
    return _render(svg(look, view), height, view != "portrait")

# A standing figure that matches a tournament opponent's portrait icon: the drawn
# likeness where there is one, otherwise the same silhouette the icon shows.
static func opponent_figure(name: String, height: int, view: String = "full") -> ImageTexture:
    if Country.REAL.has(name):
        var real: Array = Country.REAL[name]
        return _render(_compose("#" + real[0], "#" + real[1], 0, 0, view, "#" + real[2], real[3]), height, true)
    var tint := "#" + Color.from_hsv((absi(hash(name)) % 360) / 360.0, 0.4, 0.4).to_html(false)
    var out := '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="210" viewBox="0 0 100 210">'
    out += _body("#e8e2d6", tint, view == "cheer")
    out += '<rect x="42" y="60" width="16" height="17" fill="#e8e2d6"/><circle cx="50" cy="47" r="24" fill="#e8e2d6"/>'
    return _render(out + '</svg>', height, true)

static func _render(source: String, height: int, full: bool) -> ImageTexture:
    var key := "%d|%s" % [height, source]
    if not _cache.has(key):
        var image := Image.new()
        var error := image.load_svg_from_string(source, height / (210.0 if full else 100.0))
        if error != OK:
            push_error("Could not draw the character: " + error_string(error))
            image = Image.create(height, height, false, Image.FORMAT_RGBA8)
        _cache[key] = ImageTexture.create_from_image(image)
    return _cache[key]
