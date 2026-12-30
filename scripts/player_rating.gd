extends RefCounted
# Estimated Elo (not FIDE): Elo expected scores fitted to every recorded game, with a
# Glicko-style prior (800 ± 250) so a few results or one upset cannot swing it too far.

const PATH := "user://fifu_rating.cfg"

static func estimate(games: Array) -> int:
    var low := 100.0
    var high := 3200.0
    for step in range(40):
        var mid := (low + high) / 2.0
        var slope := -(mid - 800.0) / (250.0 * 250.0)
        for g in games:
            var expected := 1.0 / (1.0 + pow(10.0, (g.opponent - mid) / 400.0))
            slope += log(10.0) / 400.0 * (g.score - expected)
        if slope > 0: low = mid
        else: high = mid
    return roundi(low)

# Returns false for a match that is already recorded.
static func add(games: Array, id: String, tournament: int, opponent: int, score: float) -> bool:
    for g in games:
        if g.id == id: return false
    games.append({"id": id, "tournament": tournament, "opponent": opponent, "score": score})
    return true

static func status(games: Array, finished: bool) -> String:
    if games.is_empty(): return "ELO: 800 (starting)"
    return ("ESTIMATED ELO: " if finished else "PROVISIONAL ELO: ") + str(estimate(games))

static func history(games: Array) -> String:
    var lines := PackedStringArray()
    for i in range(games.size()):
        var last: bool = i == games.size() - 1 or games[i + 1].tournament != games[i].tournament
        if last:
            lines.append("Tournament %d: %d" % [games[i].tournament + 1, estimate(games.slice(0, i + 1))])
    return " · ".join(lines)

static func load_data(path: String = PATH) -> Dictionary:
    var cfg := ConfigFile.new()
    cfg.load(path)
    return {"games": cfg.get_value("rating", "games", []), "serial": cfg.get_value("rating", "serial", 0)}

static func save_data(data: Dictionary, path: String = PATH) -> void:
    var cfg := ConfigFile.new()
    for key in data: cfg.set_value("rating", key, data[key])
    cfg.save(path)

static func current(finished: bool) -> String:
    var data := load_data()
    var games: Array = data.games
    var over: bool = finished or (not games.is_empty() and games[-1].tournament < data.serial)
    return status(games, over)
