extends RefCounted

const FILES := "abcdefgh"
const PROMOTIONS := ["q", "r", "b", "n"]
var board: Array = []
var en_passant := Vector2i(-1,-1)
var castling: Dictionary = {}
var halfmove_clock := 0
var fullmove_number := 1

func setup(snapshot: Dictionary) -> void:
    board = snapshot.board
    en_passant = snapshot.ep
    castling = snapshot.rights
    halfmove_clock = snapshot.half
    fullmove_number = snapshot.full

func _piece_color(piece: String) -> String:
    if piece == ".":
        return ""
    return "w" if piece == piece.to_upper() else "b"

func _inside(pos: Vector2i) -> bool:
    return pos.x >= 0 and pos.x < 8 and pos.y >= 0 and pos.y < 8

func _pseudo_moves(b: Array, color: String, from: Vector2i, ep: Vector2i, rights: Dictionary) -> Array:
    var result := []
    var piece: String = b[from.x][from.y]
    if piece == "." or _piece_color(piece) != color:
        return result
    var kind := piece.to_lower()
    var forward := -1 if color == "w" else 1
    if kind == "p":
        var one := Vector2i(from.x + forward, from.y)
        if _inside(one) and b[one.x][one.y] == ".":
            result.append(_move_record(from, one))
            var start_row := 6 if color == "w" else 1
            var two := Vector2i(from.x + 2 * forward, from.y)
            if from.x == start_row and b[two.x][two.y] == ".":
                result.append(_move_record(from, two))
        for dc in [-1, 1]:
            var to := Vector2i(from.x + forward, from.y + dc)
            if not _inside(to):
                continue
            if b[to.x][to.y] != "." and _piece_color(b[to.x][to.y]) != color:
                result.append(_move_record(from, to))
            elif to == ep:
                result.append(_move_record(from, to, "", true))
    else:
        var dirs := _directions(kind)
        for d in dirs:
            var to := from + d
            while _inside(to):
                if b[to.x][to.y] == ".":
                    result.append(_move_record(from, to))
                else:
                    if _piece_color(b[to.x][to.y]) != color and b[to.x][to.y].to_lower() != "k":
                        result.append(_move_record(from, to))
                    break
                if kind in ["n", "k"]:
                    break
                to += d

        if kind == "k" and not _in_check(b, color):
            var home_row := 7 if color == "w" else 0
            var king_right := "K" if color == "w" else "k"
            var queen_right := "Q" if color == "w" else "q"
            var enemy := "b" if color == "w" else "w"
            if from == Vector2i(home_row,4):
                if rights.get(king_right,false) and b[home_row][7] == ("R" if color=="w" else "r") and b[home_row][5]=="." and b[home_row][6]==".":
                    if not _square_attacked(b, Vector2i(home_row,5), enemy) and not _square_attacked(b, Vector2i(home_row,6), enemy):
                        result.append(_move_record(from, Vector2i(home_row,6), "", false, true))
                if rights.get(queen_right,false) and b[home_row][0] == ("R" if color=="w" else "r") and b[home_row][1]=="." and b[home_row][2]=="." and b[home_row][3]==".":
                    if not _square_attacked(b, Vector2i(home_row,3), enemy) and not _square_attacked(b, Vector2i(home_row,2), enemy):
                        result.append(_move_record(from, Vector2i(home_row,2), "", false, true))
    if kind == "p":
        var expanded := []
        for m in result:
            if m.to.x == 0 or m.to.x == 7:
                for promo in PROMOTIONS:
                    var copy: Dictionary = m.duplicate()
                    copy.promotion = promo
                    expanded.append(copy)
            else:
                expanded.append(m)
        return expanded
    return result

func _directions(kind: String) -> Array[Vector2i]:
    match kind:
        "n":
            return [Vector2i(-2,-1),Vector2i(-2,1),Vector2i(-1,-2),Vector2i(-1,2),Vector2i(1,-2),Vector2i(1,2),Vector2i(2,-1),Vector2i(2,1)]
        "k":
            return [Vector2i(-1,-1),Vector2i(-1,0),Vector2i(-1,1),Vector2i(0,-1),Vector2i(0,1),Vector2i(1,-1),Vector2i(1,0),Vector2i(1,1)]
        "b":
            return [Vector2i(-1,-1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(1,1)]
        "r":
            return [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]
        _:
            return [Vector2i(-1,-1),Vector2i(-1,0),Vector2i(-1,1),Vector2i(0,-1),Vector2i(0,1),Vector2i(1,-1),Vector2i(1,0),Vector2i(1,1)]

func _move_record(from: Vector2i, to: Vector2i, promotion := "", is_ep := false, castle := false) -> Dictionary:
    return {"from":from, "to":to, "promotion":promotion, "en_passant":is_ep, "castle":castle}

func _apply_to_state(b: Array, m: Dictionary, color: String, ep: Vector2i, rights: Dictionary, half: int, full: int) -> Dictionary:
    var next_board: Array = b.duplicate(true)
    var next_rights: Dictionary = rights.duplicate(true)
    var from: Vector2i = m.from
    var to: Vector2i = m.to
    var piece: String = next_board[from.x][from.y]
    var captured: String = next_board[to.x][to.y]
    next_board[from.x][from.y] = "."
    if m.en_passant:
        next_board[to.x - (-1 if color=="w" else 1)][to.y] = "."
    next_board[to.x][to.y] = piece
    if m.promotion != "":
        next_board[to.x][to.y] = m.promotion.to_upper() if color=="w" else m.promotion
    if m.castle:
        if to.y == 6:
            next_board[to.x][5] = next_board[to.x][7]
            next_board[to.x][7] = "."
        else:
            next_board[to.x][3] = next_board[to.x][0]
            next_board[to.x][0] = "."
    if piece == "K":
        next_rights.K = false
        next_rights.Q = false
    elif piece == "k":
        next_rights.k = false
        next_rights.q = false
    if piece.to_lower() == "r":
        _clear_rook_right(next_rights, from)
    if captured.to_lower() == "r":
        _clear_rook_right(next_rights, to)
    var next_ep := Vector2i(-1,-1)
    if piece.to_lower() == "p" and abs(to.x-from.x) == 2:
        next_ep = Vector2i((to.x+from.x)/2, to.y)
    var next_half := 0 if piece.to_lower()=="p" or captured!="." or m.en_passant else half+1
    var next_full := full + (1 if color=="b" else 0)
    return {"board":next_board, "rights":next_rights, "ep":next_ep, "half":next_half, "full":next_full}

func _clear_rook_right(rights: Dictionary, square: Vector2i) -> void:
    if square == Vector2i(7,7): rights.K = false
    elif square == Vector2i(7,0): rights.Q = false
    elif square == Vector2i(0,7): rights.k = false
    elif square == Vector2i(0,0): rights.q = false

func _legal_move_records_for_state(state: Dictionary, color: String) -> Array:
    var result := []
    for r in range(8):
        for c in range(8):
            var from := Vector2i(r,c)
            if state.board[r][c] == "." or _piece_color(state.board[r][c]) != color:
                continue
            for m in _pseudo_moves(state.board, color, from, state.ep, state.rights):
                var next := _apply_to_state(state.board, m, color, state.ep, state.rights, state.half, state.full)
                if not _in_check(next.board, color):
                    result.append(m)
    return result

func _square_attacked(b: Array, target: Vector2i, by_color: String) -> bool:
    for r in range(8):
        for c in range(8):
            var p: String = b[r][c]
            if p == "." or _piece_color(p) != by_color:
                continue
            var kind := p.to_lower()
            var dr := target.x-r
            var dc := target.y-c
            if kind == "p":
                var forward := -1 if by_color=="w" else 1
                if dr == forward and abs(dc)==1: return true
            elif kind == "n":
                if abs(dr)*abs(dc)==2: return true
            elif kind == "k":
                if max(abs(dr),abs(dc))==1: return true
            else:
                var diagonal: bool = absi(dr)==absi(dc) and dr!=0
                var straight: bool = (dr==0) != (dc==0)
                if (kind=="b" and not diagonal) or (kind=="r" and not straight) or (kind=="q" and not (diagonal or straight)):
                    continue
                var step := Vector2i(sign(dr),sign(dc))
                var cur := Vector2i(r+step.x,c+step.y)
                var blocked := false
                while cur != target:
                    if b[cur.x][cur.y] != ".":
                        blocked = true
                        break
                    cur += step
                if not blocked:
                    return true
    return false

func _find_king(b: Array, color: String) -> Vector2i:
    var target := "K" if color=="w" else "k"
    for r in range(8):
        for c in range(8):
            if b[r][c] == target:
                return Vector2i(r,c)
    return Vector2i(-1,-1)

func _in_check(b: Array, color: String) -> bool:
    var king := _find_king(b,color)
    if king.x < 0: return false
    return _square_attacked(b, king, "b" if color=="w" else "w")

func _square_name(pos: Vector2i) -> String:
    return FILES[pos.y] + str(8-pos.x)

