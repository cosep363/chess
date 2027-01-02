extends RefCounted
# Reads the player's habits from moves already on the board, nothing else.
# The result only shifts style preferences, inside the same score window as always.
const PlayStyle = preload("res://scripts/play_style.gd")
const RECENT := 12

static func habits(history: Array, color: String) -> Dictionary:
    var seen := {"loose":0, "attacks":0, "sacrifices":0, "trades":0}
    var counted := 0
    for i in range(history.size() - 1, -1, -1):
        var item: Dictionary = history[i]
        if item.before.turn != color: continue
        var move: Dictionary = item.get("analysis", {})
        seen.loose += int(move.get("loose", 0) > 0)
        seen.attacks += int(move.get("check", false) or move.get("near_king", false))
        seen.sacrifices += int(move.get("offer", false))
        seen.trades += int(move.get("trade", false))
        counted += 1
        if counted == RECENT: break
    return seen

# Shifts for [attack, sacrifice, trade, structure, defence, endgame, risk, threat].
static func adjust(name: String, seen: Dictionary, elo: int) -> Array:
    var shift := [0,0,0,0,0,0,0,0]
    if elo < 1000: return shift
    var s := 1 if elo < 1800 else 2
    if seen.loose >= 3:
        shift[0] += s
        shift[7] += s
    if seen.attacks >= 4:
        shift[4] += s
        shift[2] += 1
    if seen.sacrifices >= 2:
        shift[6] -= s
        shift[2] += 1
    if seen.trades >= 3:
        var profile: Array = PlayStyle.PROFILES.get(PlayStyle.key(name), [])
        shift[2] += s if profile.is_empty() or profile[5] >= 4 else -s
    return shift
