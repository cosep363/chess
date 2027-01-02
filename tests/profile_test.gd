extends SceneTree
const Style = preload("res://scripts/play_style.gd")
const Book = preload("res://scripts/opening_book.gd")
const Coach = preload("res://scripts/coach.gd")
const Catalog = preload("res://scripts/experience_catalog.gd")
const Tournament = preload("res://scripts/tournament.gd")
const Stockfish = preload("res://scripts/stockfish_service.gd")

func _initialize() -> void:
    call_deferred("run")

func entry(id: int, score: int, extra: Dictionary = {}) -> Dictionary:
    var e := {"move":{"id":id},"score":score,"check":false,"capture":0,"development":false,"central":false,
        "piece":"n","exposed":false,"offer":false,"near_king":false,"trade":false,"shield":false,"endgame":false,"island_change":0}
    e.merge(extra, true)
    return e

func choose(name: String, a: Dictionary, b: Dictionary) -> int:
    return Style.pick(name, 2700, [a, b], a.move).id

func run() -> void:
    create_timer(60).timeout.connect(func(): quit(1))
    var names: Array = []
    for t in Coach.TEACHERS: names.append(t.name)
    for person in Tournament.ROSTER + Tournament.CREATOR_ROSTER: names.append(person[0])
    for name in names:
        assert(Style.PROFILES.has(Style.key(name)), "no profile: " + name)
        assert(Book.PLAYERS.has(Style.key(name)), "no repertoire: " + name)

    var quiet := entry(1, 20)
    # Generic bots are strength levels only: style never moves them off the engine's choice.
    for bot in Catalog.BOTS:
        assert(choose(bot.name, quiet, entry(2, 30, {"check":true,"offer":true})) == 1)
    assert(choose("Mikhail Tal", quiet, entry(2, 12, {"offer":true})) == 2)
    assert(choose("José Raúl Capablanca", quiet, entry(2, 12, {"offer":true})) == 1)
    assert(choose("José Raúl Capablanca", quiet, entry(2, 12, {"trade":true})) == 2)
    assert(choose("Mikhail Tal", quiet, entry(2, 12, {"trade":true})) == 1)
    assert(choose("Alexei Shirov", quiet, entry(2, 14, {"near_king":true})) == 2)
    var split := entry(1, 20, {"island_change":1})
    assert(choose("Anish Giri", split, entry(2, 14)) == 2)
    assert(choose("WittyAlien", split, entry(2, 14)) == 1)
    assert(choose("Anish Giri", entry(1, 20, {"shield":true}), entry(2, 14)) == 2)
    assert(choose("Magnus Carlsen", quiet, entry(2, 14, {"endgame":true,"piece":"k"})) == 2)
    assert(choose("Mikhail Tal", quiet, entry(2, -100, {"offer":true})) == 1, "blunder veto")

    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame

    # Every book line must be legal.
    for key in Book.LINES:
        game.new_game()
        game.game_mode = "local"
        for uci in str(Book.LINES[key]).split(" "):
            var found := {}
            for m in game._legal_move_records(game.board, game.turn):
                if Stockfish.move_uci(m) == uci: found = m
            assert(not found.is_empty(), "illegal book move " + uci + " in " + key)
            game._commit_move(found)

    # The same position reached in another order is still in the book.
    assert(Book.options("Ding Liren", ["d2d4","e7e6","c2c4","g8f6","b1c3"]).has("f8b4"), "transposition")
    assert(Book.options("Vincent Keymer", ["g2g3","d7d5","g1f3","g8f6"]).has("f1g2"), "reordered Reti")
    assert(Book.options("Magnus Carlsen", ["h2h4"]).is_empty())

    # A White player still has a main-line answer to defences outside the personal repertoire.
    assert(Book.options("Bobby Fischer", ["e2e4","c7c6"]).has("d2d4"), "answer to the Caro-Kann")
    assert(Book.options("Bobby Fischer", ["e2e4","e7e6"]).has("d2d4"), "answer to the French")
    assert(Book.options("Anish Giri", ["d2d4","g8f6","c2c4","g7g6"]).has("b1c3"), "answer to the King's Indian")
    # Own repertoire comes first.
    assert(Book.options("Bobby Fischer", ["e2e4","e7e5"]) == ["g1f3","g1f3"])
    # No borrowed lines after a first move this player never plays.
    assert(Book.options("Bobby Fischer", ["d2d4","d7d5"]).is_empty())

    game.new_game()
    var ranked: Array = Coach.analyze(game, "w")
    var by := {}
    for e in ranked: by[Stockfish.move_uci(e.move)] = e
    assert(by["f2f3"].shield and not by["a2a3"].shield)
    assert(not by["e2e4"].trade and not by["e2e4"].near_king and not by["e2e4"].endgame)

    game.queue_free()
    await create_timer(0.3).timeout
    print("profile_test PASS")
    quit()
