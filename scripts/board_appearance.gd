extends RefCounted

const THEMES := [
    ["Classic Wood","#ead3ae","#b48764","wood"],
    ["Dark Walnut","#c9aa84","#79573f","wood"],
    ["White Marble","#f0e8db","#aaa8a4","marble"],
    ["Black Marble","#888d94","#413a35","marble"],
    ["Slate","#c2cbd0","#657580","flat"],
    ["Green Tournament","#e3e8cd","#72916c","flat"],
    ["Midnight Blue","#a9bfd1","#385776","flat"],
    ["Modern Neutral","#dedbd3","#88877f","flat"],
    ["Elegant Gold","#f2dfaa","#ad8540","wood"],
    ["Rosewood","#e0bba5","#945b52","wood"]
]
const PIECES := ["Classic Staunton","Traditional","Minimalist","Modern","Elegant Outline","Sculpted"]

static func tile_path(theme_index: int, light: bool) -> String:
    return "res://assets/boards/%d_%s.svg" % [theme_index, "light" if light else "dark"]

static func piece_path(style: int, piece: String) -> String:
    var color := "w" if piece == piece.to_upper() else "b"
    var kind := piece.to_lower()
    if style == 0: return "res://assets/pieces/" + color + kind + ".svg"
    return "res://assets/pieces_alt/%d/%s%s.svg" % [style, color, kind]
