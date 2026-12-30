extends RefCounted

# Preview is deliberately permissive. Only the full legal generator may execute.
static func targets(game, color: String, origin: Vector2i) -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    if not game._inside(origin): return result
    var piece: String = game.board[origin.x][origin.y]
    if game._piece_color(piece) != color: return result
    var kind := piece.to_lower()
    if kind == "p":
        var step := -1 if color == "w" else 1
        for delta in [Vector2i(step,0), Vector2i(step,1), Vector2i(step,-1)]:
            var to: Vector2i = origin + delta
            if game._inside(to) and game._piece_color(game.board[to.x][to.y]) != color: result.append(to)
        var two := origin + Vector2i(step*2,0)
        if origin.x == (6 if color == "w" else 1) and game._inside(two): result.append(two)
    elif kind in ["b","r","q"]:
        for direction in game._directions(kind):
            var to: Vector2i = origin + direction
            while game._inside(to):
                if game._piece_color(game.board[to.x][to.y]) == color: break
                result.append(to)
                to += direction
    else:
        for direction in game._directions(kind):
            var to: Vector2i = origin + direction
            if game._inside(to) and game._piece_color(game.board[to.x][to.y]) != color: result.append(to)
        if kind == "k" and origin == Vector2i(7 if color == "w" else 0,4):
            var kingside := "K" if color == "w" else "k"
            var queenside := "Q" if color == "w" else "q"
            if game.castling.get(kingside,false): result.append(Vector2i(origin.x,6))
            if game.castling.get(queenside,false): result.append(Vector2i(origin.x,2))
    return result

static func resolve(game, queued: Dictionary, color: String) -> Dictionary:
    if queued.is_empty() or game.turn != color: return {}
    for move in game._all_legal_moves(color):
        if move.from == queued.from and move.to == queued.to and move.promotion == queued.promotion:
            return move
    return {}
