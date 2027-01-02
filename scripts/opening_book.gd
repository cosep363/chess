extends RefCounted
const Data = preload("res://scripts/repertoire_data.gd")
# Repertoires in UCI. Real players: well-known preferences (not a game database). Fictional: seeded by name.

const LINES := {
 "ruy":"e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6 e1g1 f8e7 f1e1 b7b5 a4b3 d7d6 c2c3 e8g8",
 "berlin":"e2e4 e7e5 g1f3 b8c6 f1b5 g8f6 e1g1 f6e4 d2d4 e4d6 b5c6 d7c6 d4e5 d6f5",
 "italian":"e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6 d2d3 d7d6 e1g1 e8g8",
 "vienna":"e2e4 e7e5 b1c3 g8f6 f2f4 d7d5 f4e5 f6e4", "scotch":"e2e4 e7e5 g1f3 b8c6 d2d4 e5d4 f3d4 g8f6",
 "petroff":"e2e4 e7e5 g1f3 g8f6 f3e5 d7d6 e5f3 f6e4 d2d4 d6d5", "stafford":"e2e4 e7e5 g1f3 g8f6 f3e5 b8c6 e5c6 d7c6",
 "elephant":"e2e4 e7e5 g1f3 d7d5 e4d5 f8d6", "kings_gambit":"e2e4 e7e5 f2f4 e5f4 f1c4 g8f6 b1c3",
 "najdorf":"e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6",
 "najdorf_eng":"e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6 c1e3 e7e5 d4b3 c8e6 f2f3 f8e7",
 "sozin":"e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6 f1c4 e7e6 c4b3 b7b5",
 "sveshnikov":"e2e4 c7c5 g1f3 b8c6 d2d4 c5d4 f3d4 g8f6 b1c3 e7e5 d4b5 d7d6 c1g5 a7a6 b5a3 b7b5",
 "taimanov":"e2e4 c7c5 g1f3 e7e6 d2d4 c5d4 f3d4 b8c6 b1c3 d8c7",
 "dragon_acc":"e2e4 c7c5 g1f3 b8c6 d2d4 c5d4 f3d4 g7g6 b1c3 f8g7 c1e3 g8f6",
 "smith_morra":"e2e4 c7c5 d2d4 c5d4 c2c3 d4c3 b1c3 b8c6 g1f3 d7d6 f1c4",
 "closed":"e2e4 c7c5 b1c3 b8c6 g2g3 g7g6 f1g2 f8g7", "alapin":"e2e4 c7c5 c2c3 g8f6 e4e5 f6d5",
 "rossolimo":"e2e4 c7c5 g1f3 b8c6 f1b5 g7g6 e1g1 f8g7",
 "french":"e2e4 e7e6 d2d4 d7d5 b1c3 g8f6 c1g5 f8e7",
 "winawer":"e2e4 e7e6 d2d4 d7d5 b1c3 f8b4 e4e5 c7c5 a2a3 b4c3 b2c3 g8e7",
 "mccutcheon":"e2e4 e7e6 d2d4 d7d5 b1c3 g8f6 c1g5 f8b4",
 "caro_adv":"e2e4 c7c6 d2d4 d7d5 e4e5 c8f5", "caro":"e2e4 c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 c8f5",
 "alien":"e2e4 c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 g8f6 e4g5 h7h6 g5f7", "pirc":"e2e4 d7d6 d2d4 g8f6 b1c3 g7g6",
 "alekhine":"e2e4 g8f6 e4e5 f6d5 d2d4 d7d6 g1f3 c8g4", "englund":"d2d4 e7e5 d4e5 b8c6 g1f3 d8e7",
 "qgd":"d2d4 d7d5 c2c4 e7e6 b1c3 g8f6 c1g5 f8e7 e2e3 e8g8 g1f3",
 "ragozin":"d2d4 d7d5 c2c4 e7e6 g1f3 g8f6 b1c3 f8b4",
 "slav":"d2d4 d7d5 c2c4 c7c6 g1f3 g8f6 b1c3 d5c4 a2a4 c8f5",
 "semi_slav":"d2d4 d7d5 c2c4 c7c6 g1f3 g8f6 b1c3 e7e6 e2e3 b8d7 f1d3 d5c4 d3c4 b7b5",
 "qga":"d2d4 d7d5 c2c4 d5c4 g1f3 g8f6 e2e3 e7e6 f1c4 c7c5 e1g1 a7a6",
 "catalan":"d2d4 g8f6 c2c4 e7e6 g2g3 d7d5 f1g2 f8e7 g1f3 e8g8 e1g1 d5c4",
 "semi_tarrasch":"d2d4 g8f6 c2c4 e7e6 g1f3 d7d5 b1c3 c7c5 c4d5 f6d5",
 "nimzo":"d2d4 g8f6 c2c4 e7e6 b1c3 f8b4 e2e3 e8g8", "nimzo_qc2":"d2d4 g8f6 c2c4 e7e6 b1c3 f8b4 d1c2 e8g8 a2a3 b4c3 c2c3",
 "bogo":"d2d4 g8f6 c2c4 e7e6 g1f3 f8b4 c1d2 d8e7", "qid":"d2d4 g8f6 c2c4 e7e6 g1f3 b7b6 g2g3 c8b7 f1g2 f8e7",
 "kid":"d2d4 g8f6 c2c4 g7g6 b1c3 f8g7 e2e4 d7d6 g1f3 e8g8 f1e2 e7e5 e1g1 b8c6",
 "grunfeld":"d2d4 g8f6 c2c4 g7g6 b1c3 d7d5 c4d5 f6d5 e2e4 d5c3 b2c3 f8g7",
 "benoni":"d2d4 g8f6 c2c4 c7c5 d4d5 e7e6 b1c3 e6d5 c4d5 d7d6",
 "london":"d2d4 d7d5 c1f4 g8f6 e2e3 c7c5 c2c3", "london_nf6":"d2d4 g8f6 c1f4 g7g6 e2e3 f8g7",
 "tromp":"d2d4 g8f6 c1g5 f6e4 g5f4 c7c5",
 "english":"c2c4 e7e5 b1c3 g8f6 g1f3 b8c6 g2g3 d7d5 c4d5 f6d5", "symmetric":"c2c4 c7c5 g1f3 g8f6 b1c3 b8c6",
 "reti":"g1f3 d7d5 g2g3 g8f6 f1g2 e7e6 e1g1 f8e7 c2c4 e8g8", "larsen":"b2b3 e7e5 c1b2 b8c6"}

# name: [White lines, Black lines]. See research/PROFILES.md.
const PLAYERS := {
 "Bobby Fischer":["ruy sozin ruy","najdorf kid grunfeld alekhine benoni"],
 "Mikhail Tal":["najdorf_eng ruy sozin","najdorf taimanov kid benoni nimzo"],
 "José Raúl Capablanca":["ruy qgd","ruy french caro qgd"],
 "Magnus Carlsen":["ruy italian catalan english reti london","sveshnikov berlin caro qgd nimzo"],
 "Hikaru Nakamura":["vienna italian larsen reti london","najdorf berlin qgd kid"],
 "GothamChess":["london london_nf6 tromp qgd english","caro caro_adv slav qgd kid"],
 "WittyAlien":["alien smith_morra scotch","caro elephant englund"],
 "Fabiano Caruana":["ruy italian english catalan qgd","najdorf winawer petroff qgd slav qga"],
 "Arjun Erigaisi":["italian catalan english larsen london_nf6 qgd","french winawer sveshnikov nimzo qid"],
 "R. Praggnanandhaa":["closed catalan english qgd italian","french taimanov qgd slav nimzo"],
 "Gukesh Dommaraju":["ruy catalan qgd reti","sveshnikov berlin french qgd nimzo"],
 "Ding Liren":["catalan english qgd reti","berlin ruy nimzo qid"],
 "Alireza Firouzja":["italian ruy","najdorf berlin nimzo ragozin kid"],
 "Viswanathan Anand":["ruy italian sozin najdorf_eng","ruy berlin najdorf caro slav qid"],
 "Anish Giri":["catalan qgd english","najdorf petroff french ragozin"],
 "Wesley So":["italian catalan qgd ruy","berlin najdorf qgd nimzo"],
 "Nodirbek Abdusattorov":["italian london london_nf6","berlin petroff najdorf caro qgd"],
 "Vincent Keymer":["reti english catalan","ruy caro semi_tarrasch"],
 "Judit Polgár":["kings_gambit sozin najdorf_eng scotch","najdorf taimanov kid"],
 "Ian Nepomniachtchi":["ruy italian najdorf_eng","najdorf petroff grunfeld"],
 "Hou Yifan":["ruy italian sozin","taimanov najdorf nimzo bogo"],
 "Alexandra Botez":["london london_nf6 italian","mccutcheon kid"],
 "Andrea Botez":["london london_nf6","dragon_acc kid"],
 "Anna Cramling":["qgd catalan english","taimanov qgd"],
 "Eric Rosen":["london london_nf6 tromp","taimanov stafford qgd nimzo"],
 "Aman Hambleton":["london qgd catalan","french winawer nimzo qid"],
 "Benjamin Bok":["catalan italian","najdorf grunfeld qgd"],
 "Robert Hess":["ruy italian","ruy pirc nimzo bogo"],
 "David Howell":["ruy english","ruy caro grunfeld"],
 "Alexei Shirov":["ruy scotch najdorf_eng","sveshnikov najdorf semi_slav kid"],
 "Hrant Melkumyan":["qgd catalan london","berlin caro grunfeld qgd"],
 "Rookfire":["scotch vienna sozin","najdorf kid"],
 "Quiet Knight":["catalan reti english","caro slav"],
 "Endgame Sage":["ruy qgd english","berlin qgd slav"],
 "Coach Clover":["italian london","italian qgd"],
 "Opening Atlas":["ruy italian scotch catalan english reti","najdorf french caro ruy nimzo kid grunfeld slav"],
 "Vector":["ruy catalan","sveshnikov semi_slav"]}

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

# Positions are compared, not move lists, so a different move order still finds the book.
static var _cache := {}

static func _play(board: PackedStringArray, uci: String) -> void:
    var from := (8 - int(uci[1])) * 8 + uci.unicode_at(0) - 97
    var to := (8 - int(uci[3])) * 8 + uci.unicode_at(2) - 97
    var piece := board[from]
    if piece.to_lower() == "p" and from % 8 != to % 8 and board[to] == ".":
        board[(from / 8) * 8 + to % 8] = "."
    if piece.to_lower() == "k" and absi(to - from) == 2:
        var corner := from + (3 if to > from else -4)
        board[(from + to) / 2] = board[corner]
        board[corner] = "."
    if uci.length() == 5:
        piece = uci[4].to_upper() if piece == piece.to_upper() else uci[4]
    board[to] = piece
    board[from] = "."

static func _start() -> PackedStringArray:
    var board := PackedStringArray()
    for row in ["rnbqkbnr","pppppppp","........","........","........","........","PPPPPPPP","RNBQKBNR"]:
        for i in range(8): board.append(row[i])
    return board

# Position before each ply of a line.
static func _positions(line: String) -> Array:
    if not _cache.has(line):
        var board := _start()
        var result := []
        for uci in LINES[line].split(" "):
            result.append("".join(board))
            _play(board, uci)
        _cache[line] = result
    return _cache[line]

# Main lines White falls back on when a defence is outside the personal repertoire.
const MAIN := {
 "e2e4":["french","caro","pirc","alekhine","najdorf","sveshnikov","taimanov","petroff"],
 "d2d4":["qgd","slav","qga","nimzo","kid","grunfeld","benoni"]}

# Next book moves for the side to move; repeats act as weighting.
static func options(name: String, played: Array, max_plies: int = 12) -> Array:
    if played.size() >= max_plies: return []
    var board := _start()
    for uci in played: _play(board, uci)
    var here := "".join(board)
    var real := _recorded(name, here, played.size())
    if not real.is_empty(): return real
    var own: Array = repertoire(name)[played.size() % 2]
    var result := _matches(own, here, played.size(), max_plies)
    if result.is_empty() and played.size() % 2 == 0 and MAIN.has(played[0] if not played.is_empty() else ""):
        if own.any(func(line): return LINES[line].begins_with(played[0])):
            result = _matches(MAIN[played[0]], here, played.size(), max_plies)
    return result

# What the player actually chose in this position, repeated in proportion.
static var _real := {}

static func _recorded(name: String, here: String, ply: int) -> Array:
    var who := "GothamChess" if name == "Levy Rozman (GothamChess)" else name
    if not Data.BOOKS.has(who): return []
    var side := "w" if ply % 2 == 0 else "b"
    var id := who + side
    if not _real.has(id):
        var index := {}
        for prefix in Data.BOOKS[who][side]:
            var board := _start()
            if prefix != "":
                for uci in str(prefix).split(" "): _play(board, uci)
            var position := "".join(board)
            if not index.has(position): index[position] = {}
            for move in Data.BOOKS[who][side][prefix]:
                index[position][move] = int(index[position].get(move, 0)) + int(Data.BOOKS[who][side][prefix][move])
        _real[id] = index
    var counts: Dictionary = _real[id].get(here, {})
    var total := 0
    for move in counts: total += counts[move]
    var result := []
    for move in counts:
        for i in range(maxi(1, roundi(counts[move] * 20.0 / total))): result.append(move)
    return result

static func _matches(lines: Array, here: String, ply: int, max_plies: int) -> Array:
    var result := []
    for line in lines:
        var moves: PackedStringArray = LINES[line].split(" ")
        var positions := _positions(line)
        for i in range(ply % 2, mini(moves.size(), max_plies), 2):
            if positions[i] == here:
                result.append(moves[i])
                break
    return result
