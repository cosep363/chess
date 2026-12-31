extends RefCounted
# The single record of the player's FIFU career. Stats, the player card, the graph and
# the podium all read from here. Only finished FIFU games are ever written to it.
# The player's name stays in home_profile.gd so it is stored in one place only.

const Rating = preload("res://scripts/player_rating.gd")
const MoveRating = preload("res://scripts/move_rating.gd")
const PATH := "user://fifu_profile.cfg"
const LEGACY_PATH := "user://fifu_rating.cfg"
const PIECE_VALUES := {"n": 3, "b": 3, "r": 5, "q": 9}
const PHASES := ["Opening", "Middlegame", "Endgame"]
const OPENING_MOVES := 10
const ENDGAME_MATERIAL := 26 # both sides, pawns and kings not counted; the start is 62

var path := PATH
var serial := 0             # current tournament number; "New tournament" advances it
var games: Array = []       # one per finished game, oldest first
var tournaments: Array = [] # one per finished tournament the player took part in
var look: Dictionary = {}   # character customization selections
var celebrated := ""        # last finished tournament whose award ceremony was shown

# Headless runs leave the player's career alone unless a test sets a path.
static func default_path() -> String:
    return "" if DisplayServer.get_name() == "headless" else PATH

# An empty file path gives a throwaway profile that never touches the disk.
static func open(file_path: String = PATH, legacy_path: String = LEGACY_PATH):
    var profile = new()
    profile.path = file_path
    if file_path.is_empty(): return profile
    var cfg := ConfigFile.new()
    if FileAccess.file_exists(file_path):
        if cfg.load(file_path) == OK:
            profile.serial = int(cfg.get_value("fifu", "serial", 0))
            profile.games = cfg.get_value("fifu", "games", [])
            profile.tournaments = cfg.get_value("fifu", "tournaments", [])
            profile.look = cfg.get_value("fifu", "look", {})
            profile.celebrated = str(cfg.get_value("fifu", "celebrated", ""))
        else:
            # Keep an unreadable file for recovery instead of saving over it.
            DirAccess.rename_absolute(file_path, file_path + ".bad")
    elif FileAccess.file_exists(legacy_path):
        # Ratings from before this profile existed. They have no move data.
        var old: Dictionary = Rating.load_data(legacy_path)
        profile.serial = int(old.serial)
        profile.games = old.games
    return profile

func save() -> Error:
    if path.is_empty(): return OK
    var cfg := ConfigFile.new()
    cfg.set_value("fifu", "serial", serial)
    cfg.set_value("fifu", "games", games)
    cfg.set_value("fifu", "tournaments", tournaments)
    cfg.set_value("fifu", "look", look)
    cfg.set_value("fifu", "celebrated", celebrated)
    var temporary := path + ".tmp"
    var error := cfg.save(temporary)
    if error != OK: return error
    return DirAccess.rename_absolute(temporary, path)

# Turns the board history into the compact per-move data kept with a finished game.
static func move_records(history: Array, color: String) -> Array:
    var records := []
    for i in range(history.size()):
        var item: Dictionary = history[i]
        var mine: bool = item.before.turn == color
        var score := int(item.analysis.score) # from the mover's side, after the move
        var material := 0
        for row in item.before.board:
            for piece in row:
                material += int(PIECE_VALUES.get(str(piece).to_lower(), 0))
        records.append({"ply": i, "full": int(item.before.full), "mine": mine, "san": str(item.san),
            "grade": str(item.grade), "eval": score if mine else -score, "material": material})
    return records

# The phase of every recorded move. A game never goes back to an earlier phase.
static func phases(moves: Array) -> Array:
    var result := []
    var phase := 0
    for move in moves:
        var now := 1
        if int(move.get("material", 62)) <= ENDGAME_MATERIAL: now = 2
        elif int(move.get("full", 1)) <= OPENING_MOVES or move.get("grade") == "Book": now = 0
        phase = maxi(phase, now)
        result.append(phase)
    return result

func game_id(seed_value: int, round_number: int) -> String:
    return "%d-%d-%d" % [serial, seed_value, round_number]

# entry: id, name, opponent (strength), color, score (1, 0.5 or 0), round, moves.
# Returns false for a game that is already recorded.
func record_game(entry: Dictionary) -> bool:
    for game in games:
        if game.id == entry.id: return false
    var game := entry.duplicate(true)
    game["tournament"] = serial
    games.append(game)
    return true

# entry: seed, roster, rounds, placement, score, podium (top three, in order).
func record_tournament(entry: Dictionary) -> bool:
    for done in tournaments:
        if done.tournament == serial: return false
    var result := entry.duplicate(true)
    result["tournament"] = serial
    tournaments.append(result)
    return true

func rating() -> int:
    return 800 if games.is_empty() else Rating.estimate(games)

# FIFU ratings are already fitted on the Elo scale, so the displayed Elo is the same number.
func elo() -> int:
    return rating()

func rating_status(tournament_finished: bool) -> String:
    var over: bool = tournament_finished or (not games.is_empty() and games[-1].tournament < serial)
    return Rating.status(games, over)

func record() -> Dictionary:
    var totals := {"wins": 0, "draws": 0, "losses": 0, "played": games.size()}
    for game in games:
        var key := "wins" if game.score == 1.0 else ("losses" if game.score == 0.0 else "draws")
        totals[key] += 1
    return totals

# "Starting" before any game, "Provisional" during a tournament, "Estimated" after it.
func rating_kind(tournament_finished: bool) -> String:
    if games.is_empty(): return "Starting"
    return "Estimated" if tournament_finished or games[-1].tournament < serial else "Provisional"

# 0 until a tournament has been finished.
func best_placement() -> int:
    var best := 0
    for done in tournaments:
        if best == 0 or done.placement < best: best = done.placement
    return best

func title() -> String:
    var wins := 0
    for done in tournaments:
        if done.placement == 1: wins += 1
    if wins > 0: return "FIFU Champion" + (" ×%d" % wins if wins > 1 else "")
    var best := best_placement()
    return "FIFU Podium Finisher" if best in [2, 3] else "No title yet"

# Games imported from the old rating file have no moves, so they are left out here.
func move_summary() -> Dictionary:
    var totals := grade_totals()
    var moves := 0
    for count in totals.values(): moves += count
    var analysed := 0
    for game in games:
        if not game.get("moves", []).is_empty(): analysed += 1
    return {"moves": moves, "games": analysed, "totals": totals,
        "sound": moves - totals["Inaccuracy"] - totals["Mistake"] - totals["Blunder"]}

# Counts the player's own moves only.
func grade_totals() -> Dictionary:
    var totals := {}
    for label in MoveRating.LABELS: totals[label] = 0
    for game in games:
        for move in game.get("moves", []):
            if move.mine and totals.has(move.grade): totals[move.grade] += 1
    return totals
