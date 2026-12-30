extends RefCounted

const LABELS := ["Brilliant", "Great", "Best", "Excellent", "Good", "Book", "Inaccuracy", "Mistake", "Blunder"]
const ICONS := {"Brilliant":"!!", "Great":"!", "Best":"★", "Excellent":"✦", "Good":"✓", "Book":"B", "Inaccuracy":"?!", "Mistake":"?", "Blunder":"??"}
const COLORS := {"Brilliant":"#35bfc1", "Great":"#488bc9", "Best":"#4f9b42", "Excellent":"#5fa04a", "Good":"#72a753", "Book":"#a47c42", "Inaccuracy":"#c29a28", "Mistake":"#d77632", "Blunder":"#c84c43"}
# Short opening prefixes in standard algebraic notation.
const BOOK := [
    ["e4","e5","Nf3","Nc6","Bb5","a6"],
    ["e4","c5","Nf3","d6","d4","cxd4","Nxd4"],
    ["d4","d5","c4","e6","Nc3","Nf6"],
    ["e4","e6","d4","d5"],
    ["d4","Nf6","c4","g6","Nc3","Bg7"]
]

static func book_move(previous: Array, san: String) -> bool:
    var line: Array = previous.duplicate()
    line.append(san)
    for opening in BOOK:
        if line.size() > opening.size(): continue
        if opening.slice(0, line.size()) == line: return true
    return false

static func book_icon() -> ImageTexture:
    var image := Image.new()
    image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18"><path d="M1 3q4-2 8 1q4-3 8-1v12q-4-2-8 1q-4-3-8-1z" fill="none" stroke="#ffffff" stroke-width="1.5"/><path d="M9 4v12" stroke="#ffffff" stroke-width="1.5"/></svg>')
    return ImageTexture.create_from_image(image)

static func classify(entry: Dictionary, ranked: Array, book: bool = false) -> String:
    if ranked.is_empty() or not entry.has("score"): return ""
    var loss: int = maxi(0, int(ranked[0].score) - int(entry.score))
    if book: return "Book"
    if ranked.size() == 1: return "Best"
    if loss == 0:
        # A shallow search cannot establish a sound sacrifice. Never award !! on this evidence.
        var next_score := -1000000
        for candidate in ranked:
            if candidate.move != entry.move:
                next_score = maxi(next_score, int(candidate.score))
        return "Great" if int(entry.score) - next_score >= 100 else "Best"
    if loss <= 25: return "Excellent"
    if loss <= 70: return "Good"
    if loss <= 140: return "Inaccuracy"
    if loss <= 280: return "Mistake"
    if entry.get("reply_capture", false) or int(entry.score) <= -90000:
        return "Blunder"
    return "Mistake"

static func description(rating: String, entry: Dictionary) -> String:
    var detail := "The searched alternatives were close."
    if entry.get("check", false):
        detail = "This move checks the king."
    elif int(entry.get("capture", 0)) > 0:
        detail = "This move captures material."
    elif entry.get("development", false):
        detail = "This move develops a minor piece."
    elif entry.get("move", {}).get("castle", false):
        detail = "Castling moves the king and activates the rook."
    elif entry.get("central", false):
        detail = "This move reaches the central area."
    return rating + " · " + detail + " Estimate from a short search. Select the move in Game Review for details."

static func verified_sacrifice(game, entry: Dictionary, color: String) -> bool:
    if not entry.get("offer", false) or not entry.get("check", false) or int(entry.score) < 0:
        return false
    const Coach = preload("res://scripts/coach.gd")
    var enemy := "b" if color == "w" else "w"
    var m: Dictionary = entry.move
    var root := {"board":game.board, "ep":game.en_passant, "rights":game.castling,
        "half":game.halfmove_clock, "full":game.fullmove_number}
    var baseline: int = Coach.evaluate(root.board, color)
    var after: Dictionary = game._apply_to_state(root.board, m, color, root.ep, root.rights, root.half, root.full)
    var accepted := false
    var replies: Array = game._legal_move_records_for_state(after, enemy)
    if replies.is_empty(): return false
    for reply in replies:
        if reply.to == m.to: accepted = true
        var leaf: Dictionary = game._apply_to_state(after.board, reply, enemy, after.ep, after.rights, after.half, after.full)
        var best := -100000
        for response in game._legal_move_records_for_state(leaf, color):
            var next: Dictionary = game._apply_to_state(leaf.board, response, color, leaf.ep, leaf.rights, leaf.half, leaf.full)
            best = maxi(best, Coach.evaluate(next.board, color))
        if best < baseline + 80: return false
    return accepted
