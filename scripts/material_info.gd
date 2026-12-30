extends RefCounted

const VALUES := {"p":1,"n":3,"b":3,"r":5,"q":9,"k":0}

static func material(board: Array) -> Dictionary:
    var totals := {"w":0, "b":0}
    for row in board:
        for piece in row:
            if piece == ".": continue
            var color := "w" if piece == piece.to_upper() else "b"
            totals[color] += int(VALUES[piece.to_lower()])
    return totals

# Captures come from the pre-move position, including en passant.
static func captures(history: Array, last_ply: int) -> Dictionary:
    var taken := {"w":[], "b":[]}
    for i in range(mini(last_ply + 1, history.size())):
        var item: Dictionary = history[i]
        var move: Dictionary = item.move
        var before: Array = item.before.board
        var victim: String = before[move.to.x][move.to.y]
        var mover := "w" if before[move.from.x][move.from.y] == before[move.from.x][move.from.y].to_upper() else "b"
        if move.en_passant: victim = "p" if mover == "w" else "P"
        if victim != ".": taken[mover].append(victim)
    return taken

static func advantage(board: Array, color: String) -> int:
    var totals := material(board)
    return maxi(0, int(totals[color]) - int(totals["b" if color == "w" else "w"]))
