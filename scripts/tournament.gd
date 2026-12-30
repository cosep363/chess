extends RefCounted

# Illustrative simulation strengths, not live FIDE ratings.
const ROSTER := [
    ["Magnus Carlsen","NOR",2820], ["Hikaru Nakamura","USA",2800],
    ["Fabiano Caruana","USA",2790], ["Arjun Erigaisi","IND",2775],
    ["R. Praggnanandhaa","IND",2760], ["Gukesh Dommaraju","IND",2760],
    ["Ding Liren","CHN",2740], ["Alireza Firouzja","FRA",2755],
    ["Viswanathan Anand","IND",2740], ["Anish Giri","NED",2760],
    ["Wesley So","USA",2765], ["Nodirbek Abdusattorov","UZB",2770],
    ["Vincent Keymer","GER",2770], ["Judit Polgár","HUN",2700],
    ["Ian Nepomniachtchi","FID",2740], ["Hou Yifan","CHN",2640]
]

const CREATOR_ROSTER := [
    ["Magnus Carlsen","NOR",2820], ["Hikaru Nakamura","USA",2800],
    ["Levy Rozman (GothamChess)","USA",2350], ["WittyAlien","BUL",2200],
    ["Alexandra Botez","CAN",2050], ["Andrea Botez","CAN",1850],
    ["Anna Cramling","SWE",2050], ["Eric Rosen","USA",2350],
    ["Aman Hambleton","CAN",2550], ["Benjamin Bok","NED",2600],
    ["Robert Hess","USA",2550], ["David Howell","ENG",2680],
    ["Judit Polgár","HUN",2700], ["Fabiano Caruana","USA",2790],
    ["Alexei Shirov","ESP",2650], ["Hrant Melkumyan","ARM",2600]
]

var players: Array = []
var rounds: Array = []
var total_rounds := 7
var seed_value := 2026
var roster_index := 0
var human_id := -1
var pending_pairs: Array = []
var pending_bye := -1
var round_pending := false
var rng := RandomNumberGenerator.new()

func _init() -> void:
    reset(7, 2026)

func reset(count: int, seed_number: int, roster_choice: int = 0) -> void:
    total_rounds = count
    seed_value = seed_number
    roster_index = roster_choice
    human_id = -1
    pending_pairs = []
    pending_bye = -1
    round_pending = false
    rng.seed = seed_number
    rounds = []
    players = []
    var roster: Array = ROSTER if roster_index == 0 else CREATOR_ROSTER
    for i in range(roster.size()):
        var person: Array = roster[i]
        players.append({"id":i, "name":person[0], "fed":person[1], "strength":person[2],
            "score":0.0, "bh":0.0, "wins":0, "draws":0, "losses":0,
            "opponents":[], "colors":[], "bye":false})

func standings() -> Array:
    var ordered := players.duplicate()
    ordered.sort_custom(func(a, b):
        if a.score != b.score: return a.score > b.score
        if a.bh != b.bh: return a.bh > b.bh
        if a.wins != b.wins: return a.wins > b.wins
        return a.id < b.id
    )
    return ordered

func _color_balance(p: Dictionary) -> int:
    var balance := 0
    for color in p.colors:
        balance += 1 if color == "W" else -1
    return balance

func _color_cost(p: Dictionary, color: String) -> int:
    var delta := 1 if color == "W" else -1
    var balance := _color_balance(p)
    var cost := absi(balance + delta) * 3
    if p.colors.size() >= 2 and p.colors[-1] == color and p.colors[-2] == color:
        cost += 100
    elif not p.colors.is_empty() and p.colors[-1] == color:
        cost += 2
    return cost

func _orientation(a: Dictionary, b: Dictionary) -> Dictionary:
    var ab := _color_cost(a, "W") + _color_cost(b, "B")
    var ba := _color_cost(a, "B") + _color_cost(b, "W")
    if ab < ba or (ab == ba and (int(rounds.size()) + int(a.id)) % 2 == 0):
        return {"white":a.id, "black":b.id, "cost":ab}
    return {"white":b.id, "black":a.id, "cost":ba}

# Backtracking prevents repeat opponents. Score proximity is the primary preference.
# Null means no complete pairing under the current constraints.
func _find_pairs(remaining: Array, strict_colors: bool):
    if remaining.is_empty(): return []
    var a: Dictionary = remaining[0]
    var candidates := []
    for i in range(1, remaining.size()):
        var b: Dictionary = remaining[i]
        if b.id in a.opponents: continue
        var orientation := _orientation(a, b)
        var wc := _color_cost(players[orientation.white], "W")
        var bc := _color_cost(players[orientation.black], "B")
        if strict_colors and (wc >= 100 or bc >= 100): continue
        orientation["priority"] = absf(a.score - b.score) * 1000 + orientation.cost * 5 + i
        orientation["index"] = i
        candidates.append(orientation)
    candidates.sort_custom(func(x, y): return x.priority < y.priority)
    for pair in candidates:
        var rest := remaining.duplicate()
        rest.remove_at(int(pair.index))
        rest.remove_at(0)
        var tail = _find_pairs(rest, strict_colors)
        if tail != null:
            tail.push_front(pair)
            return tail
    return null

func _result(white: Dictionary, black: Dictionary) -> String:
    var diff: float = float(white.strength - black.strength) + 30.0
    var draw_chance := 0.48 * exp(-absf(diff) / 450.0)
    var white_win := (1.0 - draw_chance) / (1.0 + pow(10.0, -diff / 400.0))
    var roll := rng.randf()
    if roll < white_win: return "1–0"
    if roll < white_win + draw_chance: return "½–½"
    return "0–1"

func _update_buchholz() -> void:
    for p in players:
        var total := 0.0
        for opponent in p.opponents:
            total += float(players[opponent].score)
        p.bh = total

func enter_player() -> bool:
    if not rounds.is_empty() or round_pending: return false
    if human_id >= 0: return true
    # Replace the final invitee so the field stays even.
    human_id = players.size() - 1
    players[human_id].name = "You"
    players[human_id].fed = "YOU"
    players[human_id].strength = 2200
    return true

func prepare_round() -> bool:
    if round_pending: return true
    if rounds.size() >= total_rounds: return false
    var remaining := standings()
    pending_bye = -1
    if remaining.size() % 2 == 1:
        for i in range(remaining.size()-1, -1, -1):
            if not remaining[i].bye:
                pending_bye = remaining[i].id
                remaining.remove_at(i)
                break
        if pending_bye < 0: return false
    var pairs = []
    if rounds.is_empty() and remaining.size() % 2 == 0:
        var half := int(remaining.size() / 2)
        for i in range(half):
            var a: Dictionary = remaining[i]
            var b: Dictionary = remaining[i + half]
            pairs.append({"white":a.id, "black":b.id} if i % 2 == 0 else {"white":b.id, "black":a.id})
    else:
        pairs = _find_pairs(remaining, true)
    if pairs == null: pairs = _find_pairs(remaining, false)
    if pairs == null: return false
    pending_pairs = pairs
    round_pending = true
    return true

func human_pair() -> Dictionary:
    for pair in pending_pairs:
        if pair.white == human_id or pair.black == human_id:
            return pair
    return {}

func finish_round(human_result: String = "") -> bool:
    if not round_pending: return false
    if human_id >= 0 and human_result not in ["1–0", "½–½", "0–1"]: return false
    var games := []
    for pair in pending_pairs:
        var w: Dictionary = players[pair.white]
        var b: Dictionary = players[pair.black]
        var result: String
        if human_id >= 0 and (w.id == human_id or b.id == human_id):
            result = human_result
        else:
            result = _result(w, b)
        w.opponents.append(b.id)
        b.opponents.append(w.id)
        w.colors.append("W")
        b.colors.append("B")
        match result:
            "1–0":
                w.score += 1.0
                w.wins += 1
                b.losses += 1
            "0–1":
                b.score += 1.0
                b.wins += 1
                w.losses += 1
            _:
                w.score += 0.5
                b.score += 0.5
                w.draws += 1
                b.draws += 1
        games.append({"white":w.id, "black":b.id, "result":result})
    if pending_bye >= 0:
        players[pending_bye].score += 1.0
        players[pending_bye].bye = true
        games.append({"white":pending_bye, "black":-1, "result":"Bye"})
    rounds.append(games)
    pending_pairs = []
    pending_bye = -1
    round_pending = false
    _update_buchholz()
    return true

func simulate_round() -> bool:
    if human_id >= 0: return false
    if not prepare_round(): return false
    return finish_round()
func export_state() -> Dictionary:
    return {"format":1,"players":players,"rounds":rounds,"total":total_rounds,"seed":seed_value,
        "roster":roster_index,"human":human_id,"pairs":pending_pairs,"bye":pending_bye,
        "pending":round_pending,"rng":rng.state}

func import_state(data: Dictionary) -> bool:
    if data.get("format") != 1 or not data.get("players") is Array or not data.get("rounds") is Array: return false
    if data.players.size() != 16 or int(data.get("total",0)) not in [5,7,9]: return false
    if data.rounds.size() > int(data.total) or not data.get("pairs") is Array: return false
    if int(data.get("roster",-1)) not in [0,1] or int(data.get("human",-2)) < -1 or int(data.get("human",-1)) >= 16: return false
    for i in range(16):
        var p = data.players[i]
        if not p is Dictionary or p.get("id") != i or not p.get("name") is String or not p.get("opponents") is Array or not p.get("colors") is Array: return false
    for round_ in data.rounds:
        if not round_ is Array: return false
        for game in round_:
            if not game is Dictionary or int(game.get("white",-1)) not in range(16) or int(game.get("black",-2)) not in range(-1,16): return false
    for pair in data.pairs:
        if not pair is Dictionary or int(pair.get("white",-1)) not in range(16) or int(pair.get("black",-1)) not in range(16): return false
    players = data.players
    rounds = data.rounds
    total_rounds = data.total
    seed_value = data.seed
    roster_index = data.roster
    human_id = data.human
    pending_pairs = data.pairs
    pending_bye = int(data.get("bye",-1))
    round_pending = bool(data.get("pending",false))
    rng.seed = seed_value
    rng.state = int(data.get("rng",rng.state))
    return true
