extends SceneTree
# Perft: counts every legal move tree and compares with published totals. Also checks lesson moves.
const Position = preload("res://scripts/analysis_position.gd")
const Tutorial = preload("res://scripts/tutorial.gd")

func count(p, state: Dictionary, color: String, depth: int) -> int:
    var moves: Array = p._legal_move_records_for_state(state, color)
    if depth == 1: return moves.size()
    var total := 0
    for m in moves:
        var next: Dictionary = p._apply_to_state(state.board, m, color, state.ep, state.rights, state.half, state.full)
        total += count(p, next, "b" if color == "w" else "w", depth - 1)
    return total

func make(fen: String) -> Dictionary:
    var board := []
    for row in fen.split("/"):
        var cells := []
        for ch in row:
            if ch.is_valid_int():
                for i in int(ch): cells.append(".")
            else: cells.append(ch)
        board.append(cells)
    return {"board":board, "ep":Vector2i(-1,-1), "rights":{"K":true,"Q":true,"k":true,"q":true}, "half":0, "full":1}

func _init() -> void:
    var p := Position.new()
    assert(count(p, make("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR"), "w", 3) == 8902)
    assert(count(p, make("r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R"), "w", 2) == 2039)
    var lessons = Tutorial.new()
    for index in Tutorial.LESSONS:
        for item in Tutorial.LESSONS[index]:
            lessons.lesson = item
            lessons.board_state = lessons._new_position()
            lessons.step = 0
            for move in item[2]:
                var found: Dictionary = lessons.find_move(move[0])
                assert(not found.is_empty(), item[0] + " " + move[0])
                lessons._apply(found)
            for line in Tutorial.VARIATIONS[item[0]]:
                lessons.main_lesson = item
                lessons.lesson = item
                lessons.board_state = lessons._new_position()
                lessons.step = 0
                for move in item[2].slice(0, line[1]):
                    lessons._apply(lessons.find_move(move[0]))
                for pair in line[2].split(","):
                    var found: Dictionary = lessons.find_move(pair.split(" ")[0])
                    assert(not found.is_empty(), item[0] + " " + pair)
                    lessons._apply(found)
    lessons.free()
    print("rules_test PASS")
    quit()
