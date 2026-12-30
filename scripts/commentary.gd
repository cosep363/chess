extends RefCounted

const VALUES := {"p":100, "n":320, "b":330, "r":500, "q":900, "k":0}
const NAMES := {"p":"pawn", "n":"knight", "b":"bishop", "r":"rook", "q":"queen", "k":"king"}
var last_ply := -100
var last_time_ms := -100000
var recent_topics: Dictionary = {}
var last_topic := ""
var recent: Array[String] = []
var sequence := 0

func reset() -> void:
    last_ply = -100
    last_time_ms = -100000
    recent_topics.clear()
    last_topic = ""
    recent.clear()
    sequence = 0

static func attacks(b: Array, from: Vector2i, target: Vector2i) -> bool:
    if from == target: return false
    var p: String = b[from.x][from.y]
    if p == ".": return false
    var dr := target.x - from.x
    var dc := target.y - from.y
    var kind := p.to_lower()
    if kind == "p": return dr == (-1 if p == p.to_upper() else 1) and absi(dc) == 1
    if kind == "n": return absi(dr) * absi(dc) == 2
    if kind == "k": return maxi(absi(dr), absi(dc)) == 1
    var diagonal := absi(dr) == absi(dc)
    var straight := dr == 0 or dc == 0
    if not ((kind == "b" and diagonal) or (kind == "r" and straight) or (kind == "q" and (diagonal or straight))):
        return false
    var step := Vector2i(signi(dr), signi(dc))
    var square := from + step
    while square != target:
        if b[square.x][square.y] != ".": return false
        square += step
    return true

static func line_tactic(b: Array, from: Vector2i, color: String) -> String:
    var kind: String = b[from.x][from.y].to_lower()
    if kind not in ["b", "r", "q"]: return ""
    for dr in range(-1, 2):
        for dc in range(-1, 2):
            if dr == 0 and dc == 0: continue
            if kind == "b" and (dr == 0 or dc == 0): continue
            if kind == "r" and dr != 0 and dc != 0: continue
            var pos := from + Vector2i(dr, dc)
            var first := ""
            while pos.x >= 0 and pos.x < 8 and pos.y >= 0 and pos.y < 8:
                var p: String = b[pos.x][pos.y]
                if p != ".":
                    if (p == p.to_upper()) == (color == "w"): break
                    if first == "":
                        first = p.to_lower()
                    else:
                        if p.to_lower() == "k" and first != "k": return "pin"
                        if first == "k" and int(VALUES[p.to_lower()]) >= 320: return "skewer"
                        break
                pos += Vector2i(dr, dc)
    return ""

static func discovered_attack(before: Array, after: Array, moved: Vector2i, color: String) -> bool:
    for r in range(8):
        for c in range(8):
            var from := Vector2i(r,c)
            var p: String = after[r][c]
            if from == moved or p.to_lower() not in ["b","r","q"] or before[r][c] != p: continue
            if (p == p.to_upper()) != (color == "w"): continue
            for tr in range(8):
                for tc in range(8):
                    var target: String = after[tr][tc]
                    if target == "." or target != before[tr][tc]: continue
                    if (target == target.to_upper()) == (color == "w"): continue
                    if target.to_lower() not in ["k","q","r"]: continue
                    var square := Vector2i(tr,tc)
                    if attacks(after, from, square) and not attacks(before, from, square):
                        return true
    return false

static func facts(game, entry: Dictionary, ranked: Array, after: Dictionary, mover: String, before_board: Array) -> Dictionary:
    var enemy := "b" if mover == "w" else "w"
    var targets: Array = []
    var fork_targets: Array = []
    var to: Vector2i = entry.move.to
    for r in range(8):
        for c in range(8):
            var p: String = after.board[r][c]
            if game._piece_color(p) == enemy and (p.to_lower() == "k" or int(VALUES[p.to_lower()]) >= 500):
                if attacks(after.board, to, Vector2i(r,c)):
                    fork_targets.append(NAMES[p.to_lower()] + " on " + game._square_name(Vector2i(r,c)))
    # Only legal enemy captures count as immediate threats.
    var replies: Array = game._legal_move_records_for_state(after, enemy)
    for reply in replies:
        var victim: String = after.board[reply.to.x][reply.to.y]
        if victim == "." or game._piece_color(victim) != mover: continue
        var kind: String = victim.to_lower()
        if int(VALUES[kind]) < 320: continue
        var square: String = game._square_name(reply.to)
        if not targets.any(func(t): return t.square == square):
            targets.append({"square":square, "piece":NAMES[kind],
                "value":VALUES[kind], "defended":game._square_attacked(after.board, reply.to, mover)})
    targets.sort_custom(func(a,b): return a.value > b.value)
    var loss: int = maxi(0, int(ranked[0].score) - int(entry.score))
    var count := 0
    for row in after.board:
        for p in row:
            if p != ".": count += 1
    var before_count := 0
    for row in before_board:
        for p in row:
            if p != ".": before_count += 1
    return {"loss":loss, "check":entry.check, "capture":entry.capture, "reply_capture":entry.reply_capture,
        "reply_check":entry.reply_check, "targets":targets, "fork_targets":fork_targets,
        "destination":entry.destination, "piece":NAMES[entry.piece], "development":entry.development,
        "central":entry.central, "static_change":entry.static_change,
        "endgame":before_count > 10 and count <= 10, "mover":mover,
        "line_tactic":line_tactic(after.board, to, mover),
        "discovered":discovered_attack(before_board, after.board, to, mover)}

func decide(f: Dictionary, ply: int, profile: int, frequency: int, player_moved: bool, ended: bool = false, hints: bool = false, best: String = "") -> Dictionary:
    if frequency == 3: return {}
    var topic := ""
    var priority := 1
    if ended:
        topic = "result"
        priority = 4
    elif player_moved and f.loss >= 200 and (f.reply_capture or f.reply_check):
        topic = "mistake"
        priority = 3
    elif player_moved and not f.targets.is_empty() and f.targets[0].value >= 500:
        topic = "hanging"
        priority = 3 if not f.targets[0].defended else 2
    elif player_moved and f.reply_check and f.loss >= 80:
        topic = "king_danger"
        priority = 3
    elif f.line_tactic != "":
        topic = f.line_tactic
        priority = 2
    elif f.discovered:
        topic = "discovered"
        priority = 2
    elif f.check:
        topic = "king"
        priority = 2
    elif f.fork_targets.size() >= 2:
        topic = "fork"
        priority = 2
    elif not player_moved and not f.targets.is_empty() and f.targets[0].value >= 500:
        topic = "pressure"
        priority = 3
    elif f.endgame:
        topic = "endgame"
    elif player_moved and f.loss <= 12 and (f.check or f.capture >= 500 or f.fork_targets.size() >= 2):
        topic = "strong"
        priority = 2
    elif ply == 12:
        topic = "opening"
    elif frequency == 2 and player_moved and f.development and ply >= 4:
        topic = "development"
    elif frequency == 2 and player_moved and f.central and abs(int(f.static_change)) >= 20:
        topic = "center"
    if topic == "": return {}
    var minimum: int = [8, 4, 2][frequency]
    var now := Time.get_ticks_msec()
    if priority < 3 and ply - last_ply < minimum: return {}
    if priority < 3 and now - last_time_ms < 4500 and ply - last_ply < minimum * 2: return {}
    if recent_topics.has(topic) and ply - int(recent_topics[topic]) < minimum * 2 and priority < 4: return {}
    if topic == last_topic and ply - last_ply < maxi(minimum * 2, 4): return {}
    if priority == 1 and frequency == 0: return {}
    if priority == 2 and frequency == 0: return {}
    var detail := ""
    var actor := "Your" if player_moved else "An opposing"
    match topic:
        "mistake":
            detail = "The reply may win material." if f.reply_capture else "The reply may expose your king to check."
            detail = "That move looks risky in the short search. " + detail
        "hanging", "pressure":
            var t: Dictionary = f.targets[0]
            detail = "The " + str(t.piece) + " on " + str(t.square) + " can be captured legally."
            if not t.defended: detail += " It appears undefended."
        "pin": detail = actor + " sliding piece lines up a piece with its king. Check the legal responses to the pin."
        "skewer": detail = "The line attack puts the king in front of a valuable piece."
        "discovered": detail = "The move opened a line for another piece to attack a valuable target."
        "king_danger": detail = "A legal reply gives check. Examine your king's safety."
        "king": detail = "The move gives check. Consider the legal ways to meet it."
        "fork":
            detail = actor + " " + str(f.piece) + " attacks " + str(f.fork_targets[0]) + " and " + str(f.fork_targets[1]) + "."
        "strong": detail = "The short search ranks this move near the top. It creates an immediate tactical threat."
        "opening": detail = "The opening phase is progressing. Check development and king safety before choosing a plan."
        "endgame": detail = "The material has simplified. King activity and pawn promotion now deserve attention."
        "development": detail = "Your minor piece has left its starting rank. Look for a useful role for it."
        "center": detail = "The move reaches the central area. Check which squares it now influences."
        "result": detail = "The game has ended. Open the result screen for the outcome and review."
    var leads := [
        ["Calculate the forcing replies.", "Check the concrete continuation."],
        ["Consider the resulting structure.", "Look at the longer-term plan."],
        ["Let's unpack that.", "One step at a time."],
        ["A tactical puzzle for you.", "Test that idea before going all in."]
    ]
    leads.append_array([
        ["Find the forcing line.","Check the king's defenses."],
        ["Consider the structure.","Take the long view."],
        ["In an ending, activate the king.","Compare the pawn races."],
        ["Let's take this slowly.","Start with the simplest threat."],
        ["Look at the opening plan.","Compare the development."],
        ["Calculate the best reply.","Test the candidate precisely."]
    ])
    var lead: String = leads[clampi(profile,0,leads.size()-1)][sequence % 2]
    var phrase := lead + " " + detail
    if hints and best != "" and topic == "mistake":
        phrase += " One alternative is " + best + "."
    if phrase in recent: return {}
    last_ply = ply
    last_time_ms = now
    recent_topics[topic] = ply
    last_topic = topic
    recent.append(phrase)
    if recent.size() > 6: recent.pop_front()
    sequence += 1
    return {"topic":topic, "title":"Coach · " + topic.capitalize(), "text":phrase, "priority":priority}
