extends RefCounted

const PATH := "user://chess_game_save.dat"
const Position = preload("res://scripts/analysis_position.gd")
const Rating = preload("res://scripts/move_rating.gd")
const FORMAT := 1

static func save_game(snapshot: Dictionary, history: Array, mode: String, teacher: int, over: bool, reason: String, winner: String, path: String = PATH, session: Dictionary = {}) -> Error:
    if mode not in ["ai","local"]: return ERR_UNAVAILABLE
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null: return FileAccess.get_open_error()
    file.store_var({"format":FORMAT,"snapshot":snapshot,"history":history,"mode":mode,"teacher":teacher,
        "over":over,"reason":reason,"winner":winner,"session":session}, false)
    return file.get_error()

static func read_game(path: String = PATH) -> Dictionary:
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null or file.get_length() > 64 * 1024 * 1024: return {}
    var value = file.get_var(false)
    if not value is Dictionary or value.get("format") != FORMAT: return {}
    if value.get("mode") not in ["ai","local"] or not value.get("history") is Array or not value.get("snapshot") is Dictionary: return {}
    var history: Array = value.history
    var snapshot: Dictionary = value.snapshot
    if not _valid_snapshot(snapshot): return {}
    var previous: Dictionary = {}
    for item in history:
        if not item is Dictionary or not item.get("before") is Dictionary or not item.get("move") is Dictionary: return {}
        if not item.get("san") is String or item.get("grade") not in Rating.LABELS: return {}
        if not item.get("analysis") is Dictionary or not item.get("ranked") is Array or item.ranked.is_empty(): return {}
        var before: Dictionary = item.before
        if not _valid_snapshot(before): return {}
        if not previous.is_empty() and not _same_position(previous,before): return {}
        var position := Position.new()
        position.setup({"board":before.board,"ep":before.ep,"rights":before.castling,"half":before.half,"full":before.full})
        if not item.move in position._legal_move_records_for_state({"board":before.board,"ep":before.ep,"rights":before.castling,"half":before.half,"full":before.full},before.turn): return {}
        var next: Dictionary = position._apply_to_state(before.board,item.move,before.turn,before.ep,before.castling,before.half,before.full)
        previous = {"board":next.board,"turn":"b" if before.turn == "w" else "w","ep":next.ep,
            "castling":next.rights,"half":next.half,"full":next.full}
    if not previous.is_empty() and not _same_position(previous,snapshot): return {}
    return value

static func _same_position(a: Dictionary, b: Dictionary) -> bool:
    for key in ["board","turn","ep","castling","half","full"]:
        if a.get(key) != b.get(key): return false
    return true

static func _valid_snapshot(s: Dictionary) -> bool:
    if s.get("turn") not in ["w","b"] or not s.get("ep") is Vector2i or not s.get("castling") is Dictionary: return false
    if not s.get("half") is int or not s.get("full") is int or int(s.full) < 1: return false
    if not s.get("board") is Array or s.board.size() != 8: return false
    var kings := {"K":0,"k":0}
    for row in s.board:
        if not row is Array or row.size() != 8: return false
        for piece in row:
            if not piece is String or piece not in [".","P","N","B","R","Q","K","p","n","b","r","q","k"]: return false
            if kings.has(piece): kings[piece] += 1
    return kings.K == 1 and kings.k == 1 and s.get("counts") is Dictionary
