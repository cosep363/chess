extends RefCounted
const Stockfish = preload("res://scripts/stockfish_service.gd")
# Middlegame tendencies, used only to choose between moves the local check rates as close.

# attack (checks), trade (captures), activity (development/centre), endgame (king), risk (offers); -3..3
const TRAITS := {
 "Bobby Fischer":[1,0,3,2,0], "Mikhail Tal":[3,-1,2,0,3], "José Raúl Capablanca":[-1,2,2,3,-2],
 "Magnus Carlsen":[0,1,2,3,0], "Hikaru Nakamura":[2,0,3,1,1], "GothamChess":[2,0,2,0,1], "WittyAlien":[3,0,1,-1,3],
 "Fabiano Caruana":[1,0,3,1,0], "Arjun Erigaisi":[3,0,2,1,2], "R. Praggnanandhaa":[1,0,2,2,1], "Gukesh Dommaraju":[2,-1,2,1,1],
 "Ding Liren":[0,0,2,2,-1], "Alireza Firouzja":[3,-1,2,0,3], "Viswanathan Anand":[2,0,3,1,0], "Anish Giri":[-1,2,1,1,-2],
 "Wesley So":[-1,2,2,2,-2], "Nodirbek Abdusattorov":[2,0,2,1,1], "Judit Polgár":[3,-1,3,0,3], "Ian Nepomniachtchi":[2,0,3,0,1],
 "Alexei Shirov":[3,-1,2,0,3]}

static func traits(name: String) -> Array:
    if TRAITS.has(name): return TRAITS[name]
    var h := absi(hash(name))
    var result := []
    for i in range(5): result.append((h >> (i * 4)) % 7 - 3)
    return result

# Stronger opponents get a narrower window, so style costs them less.
static func pick(name: String, elo: int, ranked: Array, chosen: Dictionary) -> Dictionary:
    var base := 0.0
    var found := false
    for c in ranked:
        if c.move == chosen:
            base = c.score
            found = true
    if not found or absf(base) > 900: return chosen
    var window := 12.0 if elo >= 2400 else (25.0 if elo >= 1800 else 40.0)
    var t := traits(name)
    var best := chosen
    var top := -INF
    for c in ranked:
        if c.score < base - window: continue
        var bonus: float = t[0] * (8 if c.check else 0) + t[1] * (6 if c.capture > 0 else 0)
        bonus += t[2] * (4 if c.development or c.central else 0) + t[3] * (5 if c.piece == "k" and not c.exposed else 0)
        bonus += t[4] * (7 if c.offer else 0) + (3 if c.move == chosen else 0)
        if bonus + c.score * 0.25 > top:
            top = bonus + c.score * 0.25
            best = c.move
    return best

# Engine path: judge candidates by the deep search, not the local two-ply score.
# lines: [{move: uci, score: centipawns}]; local supplies each move's features.
# Returns the move to play, or {} if the engine's move is not a legal local one.
static func from_engine(name: String, elo: int, local: Array, lines: Array, best: String) -> Dictionary:
    var features := {}
    for entry in local: features[Stockfish.move_uci(entry.move)] = entry
    if not features.has(best): return {}
    var chosen: Dictionary = features[best].move
    var ranked: Array = []
    for line in lines:
        if not features.has(line.move): continue
        var entry: Dictionary = features[line.move].duplicate()
        entry.score = line.score
        ranked.append(entry)
    return pick(name, elo, ranked, chosen)
