extends Node
signal move_ready(version: int, uci: String, lines: Array)

const Catalog = preload("res://scripts/experience_catalog.gd")
var worker := Thread.new()
var running_version := -1
var pending: Dictionary = {}

static func executable() -> String:
    var filename := "stockfish.exe" if OS.get_name() == "Windows" else "stockfish"
    var beside := OS.get_executable_path().get_base_dir().path_join("engine").path_join(filename)
    if FileAccess.file_exists(beside): return beside
    var project := ProjectSettings.globalize_path("res://engine/" + filename)
    return project if FileAccess.file_exists(project) else ""

static func square_name(pos: Vector2i) -> String:
    return "abcdefgh"[pos.y] + str(8-pos.x)

static func move_uci(move: Dictionary) -> String:
    return square_name(move.from) + square_name(move.to) + str(move.get("promotion",""))

static func fen(snapshot: Dictionary) -> String:
    var ranks := PackedStringArray()
    for row in snapshot.board:
        var text := ""
        var empty := 0
        for piece in row:
            if piece == ".":
                empty += 1
            else:
                if empty > 0: text += str(empty)
                empty = 0
                text += str(piece)
        if empty > 0: text += str(empty)
        ranks.append(text)
    var rights := ""
    for key in ["K","Q","k","q"]:
        if snapshot.rights.get(key,false): rights += key
    if rights.is_empty(): rights = "-"
    var ep: Vector2i = snapshot.ep
    var ep_text := square_name(ep) if ep.x >= 0 and ep.x < 8 and ep.y >= 0 and ep.y < 8 else "-"
    return "/".join(ranks) + " " + str(snapshot.turn) + " " + rights + " " + ep_text + " " + str(snapshot.half) + " " + str(snapshot.full)

func request(snapshot: Dictionary, elo: int, version: int) -> void:
    if running_version == version or (not pending.is_empty() and pending.version == version): return
    pending = {"snapshot":snapshot.duplicate(true),"elo":elo,"version":version}
    if not worker.is_started(): _start()

func _start() -> void:
    if pending.is_empty(): return
    var job := pending
    pending = {}
    running_version = job.version
    var err := worker.start(analyse.bind(job.snapshot,job.elo))
    if err != OK:
        running_version = -1
        move_ready.emit(job.version,"",[])

func _process(_delta: float) -> void:
    if worker.is_started() and not worker.is_alive():
        var version := running_version
        var result: Dictionary = worker.wait_to_finish()
        running_version = -1
        move_ready.emit(version,result.best,result.lines)
        if not worker.is_started(): _start()

func _exit_tree() -> void:
    pending.clear()
    if worker.is_started(): worker.wait_to_finish()

static func _send(io: FileAccess, line: String) -> void:
    io.store_line(line)
    io.flush()

static func _until(io: FileAccess, marker: String) -> bool:
    while true:
        var line := io.get_line()
        if line == marker: return true
        if io.get_error() != OK: return false
    return false

# Select from searched variations, favoring smaller losses at higher beginner levels.
static func choose_variation(lines: Dictionary, elo: int, rng: RandomNumberGenerator) -> String:
    if lines.is_empty(): return ""
    var ordered: Array = lines.values()
    ordered.sort_custom(func(a,b): return a.score > b.score)
    var ceiling := 450 if elo < 450 else (300 if elo < 750 else (190 if elo < 1000 else 110))
    var temperature := 170.0 if elo < 450 else (110.0 if elo < 750 else (65.0 if elo < 1000 else 35.0))
    var weights: Array[float] = []
    var total := 0.0
    for item in ordered:
        var loss := maxi(0,int(ordered[0].score)-int(item.score))
        var weight := exp(-float(loss)/temperature) if loss <= ceiling else 0.0
        weights.append(weight)
        total += weight
    var pick := rng.randf()*total
    for i in range(ordered.size()):
        pick -= weights[i]
        if pick <= 0: return str(ordered[i].move)
    return str(ordered[0].move)

# Replaying the game lets the engine see repetitions that a bare FEN hides.
static func history_command(snapshot: Dictionary) -> String:
    var moves: Array = snapshot.get("moves", [])
    return "position startpos" + ("" if moves.is_empty() else " moves " + " ".join(PackedStringArray(moves)))

# Use the history only if the engine agrees it reaches the board we have.
static func _set_position(io: FileAccess, snapshot: Dictionary) -> String:
    var plain := fen(snapshot)
    var command := history_command(snapshot)
    _send(io, command)
    _send(io, "d")
    var reached := ""
    while true:
        var line := io.get_line()
        if line.begins_with("Fen: "): reached = line.substr(5)
        if line.begins_with("Checkers:") or io.get_error() != OK: break
    if reached.split(" ").slice(0,3) != plain.split(" ").slice(0,3):
        command = "position fen " + plain
        _send(io, command)
    return command

static func search(snapshot: Dictionary, elo: int) -> String:
    return analyse(snapshot, elo).best

# Returns the move chosen for this strength plus the candidates the search scored.
static func analyse(snapshot: Dictionary, elo: int) -> Dictionary:
    var failed := {"best":"", "lines":[], "position":""}
    var path := executable()
    if path.is_empty(): return failed
    var process := OS.execute_with_pipe(path,PackedStringArray(),true)
    if process.is_empty(): return failed
    var io: FileAccess = process.stdio
    _send(io,"uci")
    if not _until(io,"uciok"):
        io.close()
        return failed
    var config := Catalog.engine_config(elo)
    _send(io,"setoption name Threads value 1")
    _send(io,"setoption name Hash value 32")
    _send(io,"setoption name Skill Level value 20")
    _send(io,"setoption name UCI_LimitStrength value " + ("true" if config.limited else "false"))
    if config.limited: _send(io,"setoption name UCI_Elo value " + str(config.elo))
    _send(io,"setoption name MultiPV value " + ("6" if config.limited else "8"))
    _send(io,"isready")
    if not _until(io,"readyok"):
        _send(io,"quit")
        io.close()
        return failed
    var position := _set_position(io, snapshot)
    _send(io,"go movetime " + str(config.milliseconds))
    var lines := {}
    var best := ""
    while true:
        var line := io.get_line()
        if io.get_error() != OK: break
        if line.begins_with("bestmove "):
            best = line.split(" ")[1]
            break
        if line.begins_with("info ") and line.contains(" pv ") and line.contains(" score "):
            var words := line.split(" ",false)
            var pv := words.find("pv")
            var score_at := words.find("score")
            var multi := words.find("multipv")
            if pv < 0 or pv+1 >= words.size() or score_at < 0 or score_at+2 >= words.size(): continue
            var score := int(words[score_at+2])
            if words[score_at+1] == "mate": score = (100000-absi(score)) if score > 0 else -100000
            var index := int(words[multi+1]) if multi >= 0 and multi+1 < words.size() else 1
            lines[index] = {"score":score,"move":words[pv+1]}
    _send(io,"quit")
    io.close()
    if best in ["(none)","0000"]: best = ""
    if not config.limited and not lines.is_empty():
        var rng := RandomNumberGenerator.new()
        rng.seed = hash(position) ^ Time.get_ticks_usec()
        best = choose_variation(lines,elo,rng)
    return {"best":best, "lines":lines.values(), "position":position}
