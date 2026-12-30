extends RefCounted
# Repertoires in UCI. Real players: well-known preferences (not a game database). Fictional: seeded by name.

const LINES := {
 "ruy":"e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6 e1g1 f8e7", "berlin":"e2e4 e7e5 g1f3 b8c6 f1b5 g8f6 e1g1 f6e4",
 "italian":"e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6 d2d3", "vienna":"e2e4 e7e5 b1c3 g8f6 f2f4 d7d5 f4e5 f6e4",
 "scotch":"e2e4 e7e5 g1f3 b8c6 d2d4 e5d4 f3d4 g8f6", "najdorf":"e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6",
 "sveshnikov":"e2e4 c7c5 g1f3 b8c6 d2d4 c5d4 f3d4 g8f6 b1c3 e7e5", "closed":"e2e4 c7c5 b1c3 b8c6 g2g3 g7g6 f1g2 f8g7",
 "alapin":"e2e4 c7c5 c2c3 g8f6 e4e5 f6d5", "french":"e2e4 e7e6 d2d4 d7d5 b1c3 g8f6 c1g5 f8e7",
 "caro_adv":"e2e4 c7c6 d2d4 d7d5 e4e5 c8f5", "caro":"e2e4 c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 c8f5",
 "alien":"e2e4 c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 g8f6 e4g5 h7h6 g5f7", "pirc":"e2e4 d7d6 d2d4 g8f6 b1c3 g7g6",
 "qgd":"d2d4 d7d5 c2c4 e7e6 b1c3 g8f6 c1g5 f8e7", "slav":"d2d4 d7d5 c2c4 c7c6 g1f3 g8f6 b1c3 d5c4",
 "qga":"d2d4 d7d5 c2c4 d5c4 g1f3 g8f6 e2e3 e7e6", "catalan":"d2d4 g8f6 c2c4 e7e6 g2g3 d7d5 f1g2 f8e7",
 "nimzo":"d2d4 g8f6 c2c4 e7e6 b1c3 f8b4 e2e3 e8g8", "kid":"d2d4 g8f6 c2c4 g7g6 b1c3 f8g7 e2e4 d7d6",
 "grunfeld":"d2d4 g8f6 c2c4 g7g6 b1c3 d7d5 c4d5 f6d5", "london":"d2d4 d7d5 c1f4 g8f6 e2e3 c7c5 c2c3",
 "london_nf6":"d2d4 g8f6 c1f4 g7g6 e2e3 f8g7", "tromp":"d2d4 g8f6 c1g5 f6e4 g5f4",
 "english":"c2c4 e7e5 b1c3 g8f6 g1f3 b8c6", "symmetric":"c2c4 c7c5 g1f3 g8f6 b1c3 b8c6",
 "rossolimo":"e2e4 c7c5 g1f3 b8c6 f1b5 g7g6 e1g1 f8g7",
 "sozin":"e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6 f1c4", "benoni":"d2d4 g8f6 c2c4 c7c5 d4d5 e7e6 b1c3 e6d5 c4d5 d7d6",
 "reti":"g1f3 d7d5 g2g3 g8f6 f1g2 e7e6", "larsen":"b2b3 e7e5 c1b2 b8c6"}

# name: [White lines, Black lines]
const PLAYERS := {
 "Bobby Fischer":["ruy sozin ruy","najdorf kid grunfeld"], "Mikhail Tal":["ruy italian sozin","najdorf benoni kid nimzo"],
 "José Raúl Capablanca":["qgd ruy london","ruy qgd slav french"],
 "Magnus Carlsen":["ruy italian catalan english reti london","berlin sveshnikov caro qgd nimzo"],
 "Hikaru Nakamura":["vienna closed italian larsen london","najdorf berlin caro qgd kid"],
 "GothamChess":["london vienna qgd london_nf6 tromp","caro caro_adv slav pirc"],
 "WittyAlien":["alien vienna scotch","caro pirc slav"],
 "Fabiano Caruana":["ruy italian catalan","najdorf berlin qgd nimzo"], "Arjun Erigaisi":["italian catalan london_nf6","sveshnikov french grunfeld"],
 "R. Praggnanandhaa":["italian ruy rossolimo catalan","najdorf berlin nimzo qga"], "Gukesh Dommaraju":["ruy catalan qgd","sveshnikov french qgd"],
 "Ding Liren":["catalan english qgd","berlin french nimzo slav"], "Alireza Firouzja":["ruy italian tromp","najdorf berlin grunfeld kid"],
 "Viswanathan Anand":["ruy italian catalan","najdorf berlin slav nimzo"], "Anish Giri":["catalan ruy english","najdorf berlin grunfeld slav"],
 "Wesley So":["italian catalan english","berlin najdorf qgd"], "Nodirbek Abdusattorov":["ruy italian catalan","sveshnikov caro nimzo"],
 "Vincent Keymer":["catalan italian reti","sveshnikov berlin qgd"], "Judit Polgár":["ruy scotch closed","najdorf kid french"],
 "Ian Nepomniachtchi":["ruy italian english","najdorf berlin grunfeld"], "Hou Yifan":["ruy italian qgd","berlin french nimzo"],
 "Alexandra Botez":["london italian","caro slav pirc"], "Andrea Botez":["london vienna","french qga"],
 "Anna Cramling":["london london_nf6","caro french slav"], "Eric Rosen":["vienna london larsen","caro french qga"],
 "Aman Hambleton":["italian scotch london","caro kid slav"], "Benjamin Bok":["catalan italian","najdorf grunfeld qgd"],
 "Robert Hess":["ruy catalan","french nimzo slav"], "David Howell":["ruy english","berlin french qgd"],
 "Alexei Shirov":["ruy scotch closed","sveshnikov najdorf slav grunfeld"], "Hrant Melkumyan":["italian catalan","caro nimzo kid"]}

static func repertoire(name: String) -> Array:
    var key := "GothamChess" if name == "Levy Rozman (GothamChess)" else name
    var sides: Array = []
    if PLAYERS.has(key):
        sides = [Array(PLAYERS[key][0].split(" ")), Array(PLAYERS[key][1].split(" "))]
    else:
        var h := absi(hash(name))
        var pick := func(pool: Array, n: int): return pool[(h / n) % pool.size()]
        sides = [[pick.call(["ruy","italian","vienna","scotch"], 1), pick.call(["london","qgd","catalan","tromp"], 7), pick.call(["closed","alapin","reti","english","larsen"], 31)],
            [pick.call(["najdorf","sveshnikov","french","caro"], 3), pick.call(["ruy","italian","pirc","caro_adv"], 11), pick.call(["qgd","slav","qga"], 17), pick.call(["nimzo","kid","grunfeld"], 43)]]
    sides[1] = sides[1] + ["english", "symmetric", "reti"]
    return sides

# Next book moves for the side to move; repeats act as weighting.
static func options(name: String, played: Array, max_plies: int = 12) -> Array:
    var result := []
    if played.size() >= max_plies: return result
    for key in repertoire(name)[played.size() % 2]:
        var moves: PackedStringArray = LINES[key].split(" ")
        if moves.size() > played.size() and Array(moves.slice(0, played.size())) == played:
            result.append(moves[played.size()])
    return result
