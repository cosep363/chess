extends RefCounted

# Elo values are targets for Stockfish strength limiting and low-rating move selection.
const TIERS := [
    {"name":"Beginner","color":"#55a87c"},
    {"name":"Intermediate","color":"#538fc7"},
    {"name":"Advanced","color":"#9476ce"},
    {"name":"Supreme","color":"#c49a50"}
]
const BOTS := [
    {"name":"Rookie","elo":300,"tier":0,"icon":"♙","style":"Learning basics","intro":"Practices legal moves and overlooks simple threats.","noise":240.0,"mistake":0.60},
    {"name":"Scout","elo":600,"tier":0,"icon":"♟","style":"Development","intro":"Develops pieces but can miss tactical replies.","noise":170.0,"mistake":0.45},
    {"name":"Apprentice","elo":850,"tier":0,"icon":"♘","style":"Practical play","intro":"Looks for simple captures and basic development.","noise":120.0,"mistake":0.35},
    {"name":"Challenger","elo":1100,"tier":1,"icon":"♞","style":"Tactical awareness","intro":"Recognizes some one-move threats.","noise":80.0,"mistake":0.24},
    {"name":"Strategist","elo":1500,"tier":1,"icon":"♗","style":"Positional play","intro":"Balances development and material.","noise":45.0,"mistake":0.15},
    {"name":"Specialist","elo":1900,"tier":1,"icon":"♝","style":"Calculation","intro":"Punishes many obvious tactical mistakes.","noise":22.0,"mistake":0.08},
    {"name":"Expert","elo":2050,"tier":2,"icon":"♖","style":"Solid play","intro":"Finds strong replies and maintains pressure.","noise":15.0,"mistake":0.05},
    {"name":"Master","elo":2250,"tier":2,"icon":"♜","style":"Technical play","intro":"Converts advantages more consistently.","noise":10.0,"mistake":0.03},
    {"name":"Elite","elo":2450,"tier":2,"icon":"♕","style":"Dynamic play","intro":"Calculates forcing lines with fewer concessions.","noise":5.0,"mistake":0.01},
    {"name":"Grandmaster","elo":2550,"tier":3,"icon":"♛","style":"Universal","intro":"Uses strong engine search for tactical and positional play.","noise":2.0,"mistake":0.0},
    {"name":"Champion","elo":2750,"tier":3,"icon":"♚","style":"Precision","intro":"Searches deeply and exploits significant errors.","noise":1.0,"mistake":0.0},
    {"name":"Legend","elo":3000,"tier":3,"icon":"♔","style":"Maximum challenge","intro":"Uses the highest target rating in the roster.","noise":0.0,"mistake":0.0}
]
const TEACHER_META := [
    {"strength":2800, "voice":"Focused", "rate":1.10, "pitch":1.03, "color":"#8773d4", "bias":"tactics", "noise":5.0},
    {"strength":2900, "voice":"Measured", "rate":0.89, "pitch":0.91, "color":"#628dc1", "bias":"position", "noise":3.0},
    {"strength":2300, "voice":"Conversational", "rate":1.02, "pitch":1.10, "color":"#d28b58", "bias":"forcing", "noise":16.0},
    {"strength":1500, "voice":"Playful", "rate":1.06, "pitch":1.16, "color":"#55aaa2", "bias":"gambit", "noise":13.0},
    {"strength":2150, "voice":"Energetic", "rate":1.12, "pitch":1.06, "color":"#c86e68", "bias":"tactics", "noise":10.0},
    {"strength":2050, "voice":"Patient", "rate":0.92, "pitch":0.95, "color":"#688fa4", "bias":"position", "noise":7.0},
    {"strength":1950, "voice":"Reflective", "rate":0.86, "pitch":0.96, "color":"#a38b60", "bias":"endgame", "noise":8.0},
    {"strength":1000, "voice":"Gentle", "rate":0.96, "pitch":1.12, "color":"#70a977", "bias":"forcing", "noise":35.0},
    {"strength":1750, "voice":"Curious", "rate":1.04, "pitch":1.02, "color":"#a475bf", "bias":"opening", "noise":14.0},
    {"strength":2250, "voice":"Precise", "rate":0.98, "pitch":0.93, "color":"#658bb0", "bias":"calculation", "noise":4.0},
    {"strength":2780, "voice":"Exact", "rate":1.00, "pitch":0.94, "color":"#4f7fb5", "bias":"calculation", "noise":3.0},
    {"strength":2700, "voice":"Vivid", "rate":1.08, "pitch":1.00, "color":"#b8485a", "bias":"gambit", "noise":8.0},
    {"strength":2720, "voice":"Calm", "rate":0.90, "pitch":0.96, "color":"#4f9a7a", "bias":"endgame", "noise":4.0}
]

static func choose_bot(ranked: Array, index: int, rng: RandomNumberGenerator) -> Dictionary:
    if ranked.is_empty(): return {}
    var config: Dictionary = BOTS[clampi(index,0,BOTS.size()-1)]
    if config.noise == 0: return ranked[0]
    if rng.randf() < float(config.mistake) and ranked.size() > 1:
        var candidates: Array = []
        var maximum := float(config.noise) * 3.0
        for candidate in ranked:
            var loss := float(ranked[0].score - candidate.score)
            if loss > 0 and loss <= maximum: candidates.append(candidate)
        if not candidates.is_empty(): return candidates[rng.randi_range(0,candidates.size()-1)]
    var best: Dictionary = ranked[0]
    var high := -10000000.0
    for candidate in ranked:
        var score := float(candidate.score) + rng.randf_range(-float(config.noise),float(config.noise))
        if score > high:
            high = score
            best = candidate
    return best

static func bot_for_elo(elo: int) -> int:
    var best := 0
    for i in range(1,BOTS.size()):
        if absi(int(BOTS[i].elo)-elo) < absi(int(BOTS[best].elo)-elo): best = i
    return best

# Stable opening preferences keep coaching styles distinct.
const OPENINGS := [
    {"e2e4":"c7c5","d2d4":"g8f6","c2c4":"e7e5","g1f3":"c7c5"},
    {"e2e4":"e7e5","d2d4":"g8f6","c2c4":"g8f6","g1f3":"d7d5"},
    {"e2e4":"c7c5","d2d4":"d7d5","c2c4":"e7e5","g1f3":"d7d5"},
    {"e2e4":"c7c5","d2d4":"g8f6","c2c4":"c7c5","g1f3":"g8f6"},
    {"e2e4":"c7c5","d2d4":"g8f6"},
    {"e2e4":"e7e5","d2d4":"d7d5"},
    {"e2e4":"e7e5","d2d4":"d7d5"},
    {"e2e4":"e7e5","d2d4":"d7d5"},
    {"e2e4":"c7c5","d2d4":"d7d5"},
    {"e2e4":"e7e5","d2d4":"g8f6"},
    {"e2e4":"c7c5","d2d4":"g8f6"},
    {"e2e4":"c7c5","d2d4":"g8f6"},
    {"e2e4":"e7e5","d2d4":"d7d5"}
]

static func engine_config(elo: int) -> Dictionary:
    return {"elo":clampi(elo,100,3190), "limited":elo >= 1320,
        "milliseconds": 260 if elo < 1500 else (500 if elo < 2300 else (800 if elo < 2700 else 1100))}
