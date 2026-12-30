extends Node

signal evaluated(version: int, result: Dictionary)
const Position = preload("res://scripts/analysis_position.gd")
const Coach = preload("res://scripts/coach.gd")
const Rating = preload("res://scripts/move_rating.gd")
var worker := Thread.new()
var running_version := -1
var pending: Dictionary = {}

func request(snapshot: Dictionary, version: int) -> void:
    if running_version == version or (not pending.is_empty() and pending.version == version): return
    pending = {"snapshot":snapshot.duplicate(true), "version":version}
    if not worker.is_started(): _start_pending()

func _start_pending() -> void:
    if pending.is_empty(): return
    var job := pending
    pending = {}
    running_version = job.version
    var err := worker.start(_analyze.bind(job.snapshot))
    if err != OK:
        running_version = -1
        evaluated.emit(job.version, {})

func _process(_delta: float) -> void:
    if worker.is_started() and not worker.is_alive():
        var version := running_version
        var result: Dictionary = worker.wait_to_finish()
        running_version = -1
        evaluated.emit(version, result)
        if not worker.is_started(): _start_pending()

func _exit_tree() -> void:
    pending.clear()
    if worker.is_started(): worker.wait_to_finish()

static func _analyze(snapshot: Dictionary) -> Dictionary:
    var position := Position.new()
    position.setup(snapshot)
    var ranked: Array = Coach.analyze(position, snapshot.turn)
    var score := Coach.evaluate(snapshot.board, "w")
    var mate := 0
    if ranked.is_empty():
        if position._in_check(snapshot.board, snapshot.turn):
            mate = -10000 if snapshot.turn == "w" else 10000
        else:
            score = 0
    else:
        score = int(ranked[0].score) * (1 if snapshot.turn == "w" else -1)
        if int(ranked[0].score) >= 90000:
            mate = 1 if snapshot.turn == "w" else -1
        elif absi(score) >= 400:
            var attacker := "w" if score > 0 else "b"
            var budget := [160, Time.get_ticks_msec() + 350]
            for depth in [2, 3, 4, 5]:
                if _forced_mate(position, snapshot, snapshot.turn, attacker, depth, budget):
                    mate = ceili(depth / 2.0) * (1 if attacker == "w" else -1)
                    break
                if budget[0] <= 0: break
    var sacrifices := []
    for entry in ranked:
        if entry.score != ranked[0].score: break
        if Rating.verified_sacrifice(position, entry, snapshot.turn):
            sacrifices.append(entry.move)
    return {"ranked":ranked, "score":score, "mate":mate, "sacrifices":sacrifices}

# Attacker searches checks only. A positive result proves all legal defenses lose
# within the horizon. Exhausting the node budget returns unknown.
static func _forced_mate(position, state: Dictionary, side: String, attacker: String, depth: int, budget: Array) -> bool:
    if budget[0] <= 0 or Time.get_ticks_msec() >= budget[1]: return false
    budget[0] -= 1
    var moves: Array = position._legal_move_records_for_state(state, side)
    if moves.is_empty(): return side != attacker and position._in_check(state.board, side)
    if depth <= 0: return false
    var next_side := "b" if side == "w" else "w"
    for move in moves:
        var next: Dictionary = position._apply_to_state(state.board, move, side, state.ep, state.rights, state.half, state.full)
        if side == attacker and not position._in_check(next.board, next_side): continue
        var wins := _forced_mate(position, next, next_side, attacker, depth - 1, budget)
        if side == attacker and wins: return true
        if side != attacker and not wins: return false
    return side != attacker
