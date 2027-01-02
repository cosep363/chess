extends SceneTree
const Adapt = preload("res://scripts/adaptation.gd")
const Style = preload("res://scripts/play_style.gd")
const Coach = preload("res://scripts/coach.gd")
const Stockfish = preload("res://scripts/stockfish_service.gd")

func _initialize() -> void:
    call_deferred("run")

func played(color: String, analysis: Dictionary) -> Dictionary:
    return {"before":{"turn":color}, "analysis":analysis}

func entry(id: int, score: int, extra: Dictionary = {}) -> Dictionary:
    var e := {"move":{"id":id},"score":score,"check":false,"capture":0,"development":false,"central":false,"piece":"n","exposed":false,"offer":false}
    e.merge(extra, true)
    return e

func run() -> void:
    create_timer(60).timeout.connect(func(): quit(1))
    var history: Array = []
    for i in range(3): history.append(played("w", {"loose":1}))
    for i in range(5): history.append(played("b", {"check":true, "offer":true}))
    var seen: Dictionary = Adapt.habits(history, "w")
    assert(seen.loose == 3 and seen.attacks == 0 and seen.sacrifices == 0, "only the player's own moves count")
    assert(Adapt.habits(history, "b").attacks == 5)
    # Old habits fade: only recent moves count.
    for i in range(12): history.append(played("w", {}))
    assert(Adapt.habits(history, "w").loose == 0)
    assert(Adapt.habits([{"before":{"turn":"w"}}], "w").loose == 0, "older saves lack analysis")

    var none := {"loose":0,"attacks":0,"sacrifices":0,"trades":0}
    var loose := none.merged({"loose":3}, true)
    var wild := none.merged({"attacks":4}, true)
    var trader := none.merged({"trades":3}, true)
    var gambler := none.merged({"sacrifices":2}, true)
    assert(Adapt.adjust("Magnus Carlsen", none, 2700) == [0,0,0,0,0,0,0,0])
    assert(Adapt.adjust("Magnus Carlsen", loose, 600) == [0,0,0,0,0,0,0,0], "beginners do not adapt")
    assert(Adapt.adjust("Magnus Carlsen", loose, 2700)[7] > Adapt.adjust("Magnus Carlsen", loose, 1200)[7])
    assert(Adapt.adjust("Magnus Carlsen", wild, 2700)[4] > 0)
    assert(Adapt.adjust("Magnus Carlsen", gambler, 2700)[6] < 0)
    # Strong endgame players welcome a trader; others keep pieces on.
    assert(Adapt.adjust("Magnus Carlsen", trader, 2700)[2] > 0)
    assert(Adapt.adjust("WittyAlien", trader, 2200)[2] < 0)

    var quiet := entry(1, 20)
    var threat := entry(2, 14, {"threat":true})
    assert(Style.pick("Strategist", 2700, [quiet, threat], quiet.move).id == 1)
    assert(Style.pick("Strategist", 2700, [quiet, threat], quiet.move, Adapt.adjust("Strategist", loose, 2700)).id == 2)
    var bad := entry(2, -200, {"threat":true})
    assert(Style.pick("Strategist", 2700, [quiet, bad], quiet.move, Adapt.adjust("Strategist", loose, 2700)).id == 1)

    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.new_game()
    for r in range(8):
        for c in range(8): game.board[r][c] = "."
    game.board[0][3] = "b"
    game.board[0][4] = "k"
    game.board[3][7] = "n"
    game.board[7][0] = "R"
    game.board[7][4] = "K"
    game.castling = {"K":false,"Q":false,"k":false,"q":false}
    var by := {}
    for e in Coach.analyze(game, "w"): by[Stockfish.move_uci(e.move)] = e
    assert(by["a1a5"].threat and by["a1a5"].loose == 1)
    assert(not by["a1a2"].threat and by["a1a2"].loose == 0)

    # The game reads the human side's habits.
    game.game_mode = "ai"
    game.history = [played(game._player_color(), {"loose":1}), played(game._player_color(), {"loose":1}), played(game._player_color(), {"loose":1})]
    game.play_style = "coach"
    game.teacher_index = 1
    assert(game._adaptation()[7] > 0)
    game.history = []
    game.queue_free()
    await create_timer(0.3).timeout
    print("adaptation_test PASS")
    quit()
