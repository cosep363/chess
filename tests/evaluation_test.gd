extends SceneTree
const Eval = preload("res://scripts/evaluation.gd")
const Coach = preload("res://scripts/coach.gd")
const Stockfish = preload("res://scripts/stockfish_service.gd")

func _initialize() -> void:
    call_deferred("run")

# Ranks from 8 down to 1.
func board(rows: Array) -> Array:
    var result := []
    for row in rows:
        var line := []
        for ch in row: line.append(ch)
        result.append(line)
    return result

func score(rows: Array, color: String = "w") -> int:
    return Coach.evaluate(board(rows), color)

func run() -> void:
    create_timer(90).timeout.connect(func(): quit(1))
    var start := ["rnbqkbnr","pppppppp","........","........","........","........","PPPPPPPP","RNBQKBNR"]
    assert(score(start) == 0)
    var e4 := ["rnbqkbnr","pppppppp","........","........","....P...","........","PPPP.PPP","RNBQKBNR"]
    assert(score(e4) > 0 and score(e4) == -score(e4, "b"))
    # Mirrored positions score the same for the mirrored side.
    assert(score(["....k...","........","........","........","....P...","........","........","R...K..."]) ==
        score(["r...k...","........","........","....p...","........","........","........","....K..."], "b"))
    # Pawn structure: a passed pawn beats a blocked one; doubled and isolated pawns cost.
    assert(score(["....k...","ppp.....","........","....P...","........","........","PPP.....","....K..."]) >
        score(["....k...","ppp..p..","........","....P...","........","........","PPP.....","....K..."]) + 100 + 15)
    assert(score(["....k...","pp......","........","........","........","........","PP......","....K..."]) >
        score(["....k...","pp......","........","........","........","P.......","P.......","....K..."]) + 15)
    # A castled king behind its pawns is safer while queens are on.
    assert(score(["r..q.rk.","ppp..ppp","........","........","........","........","PPP..PPP","R..Q.RK."]) == 0)
    assert(score(["r..q.rk.","ppp.....","........",".....ppp","........","........","PPP..PPP","R..Q.RK."]) > 20, "loose black king")
    assert(score(["r..q.rk.","ppp..ppp","........","........",".....PPP","........","PPP.....","R..Q.RK."]) < -20, "loose white king")
    # Bishop pair, rook on an open file, active king in the ending, knight in the centre.
    assert(score(["....k...","........","........","........","........","........","PPPP....","..B.KB.."]) >
        score(["....k...","........","........","........","........","........","PPPP....","..B.K.N."]) + 25)
    assert(score(["....k...","p.......","........","........","........","........","P.......","....RK.."]) >
        score(["....k...","....p...","........","........","........","........","....P...","....RK.."]) + 10)
    assert(score(["....k...","pp......","........","........","...K....","........","PP......","........"]) >
        score(["....k...","pp......","........","........","........","........","PP......",".......K"]) + 20)
    assert(score(["....k...","........","........","........","...N....","........","P.......","....K..."]) >
        score(["....k...","........","........","........","........","........","P.......","N...K..."]) + 20)
    # Dead draws score nothing.
    assert(score(["....k...","........","........","........","........","........","........","..B.K..."]) == 0)
    assert(score(["....k...","........","........","........","........","........","........","....K..."]) == 0)

    # Exchanges on one square.
    var defended := board(["....k...","........","..p.....","...p....","........","........","........","...QK..."])
    assert(Eval.exchange(defended, Vector2i(3,3), "w") == 0, "queen must not take a defended pawn")
    var loose := board(["....k...","........","........","...p....","........","........","........","...QK..."])
    assert(Eval.exchange(loose, Vector2i(3,3), "w") == 100)
    var pawn_takes := board(["....k...","........","..p.....","...n....","....P...","........","........","....K..."])
    assert(Eval.exchange(pawn_takes, Vector2i(3,3), "w") == 320 - 100)
    var battery := board(["...rk...","........","........","...p....","........","........","...R....","...RK..."])
    assert(Eval.exchange(battery, Vector2i(3,3), "w") == 100, "the rook behind joins in")

    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.new_game()
    game.game_mode = "local"
    for uci in ["f2f3","e7e5"]:
        for m in game._legal_move_records(game.board, game.turn):
            if Stockfish.move_uci(m) == uci:
                game._commit_move(m)
                break
    var by := {}
    for entry in Coach.analyze(game, "w"): by[Stockfish.move_uci(entry.move)] = entry
    assert(by["g2g4"].score <= -99999, "allows mate in one")
    assert(by["g1h3"].score > -200)
    # A defended bishop under attack is not a lost bishop.
    game.board = board(["....k...","........","p.......","..n.....","........","........","..P.....","....KB.."])
    game.castling = {"K":false,"Q":false,"k":false,"q":false}
    game.en_passant = Vector2i(-1,-1)
    by = {}
    var all: Array = Coach.analyze(game, "w")
    for entry in all: by[Stockfish.move_uci(entry.move)] = entry
    assert(by["f1b5"].score < by["f1e2"].score - 150, "b5 hangs to the a6 pawn")
    assert(by["f1d3"].score > by["f1b5"].score + 150, "d3 is defended by the c2 pawn")

    game.queue_free()
    await create_timer(0.3).timeout
    print("evaluation_test PASS")
    quit()
