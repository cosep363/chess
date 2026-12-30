extends SceneTree
const Catalog = preload("res://scripts/experience_catalog.gd")
const Stockfish = preload("res://scripts/stockfish_service.gd")
const Drag = preload("res://scripts/drag_visual.gd")
const Profile = preload("res://scripts/home_profile.gd")

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    create_timer(45).timeout.connect(func(): quit(1))
    assert(Catalog.TIERS.size() == 4 and Catalog.BOTS.size() == 12)
    var ratings := [300,600,850,1100,1500,1900,2050,2250,2450,2550,2750,3000]
    var counts := [0,0,0,0]
    for i in range(12):
        var bot: Dictionary = Catalog.BOTS[i]
        assert(bot.elo == ratings[i])
        counts[bot.tier] += 1
        var cfg := Catalog.engine_config(bot.elo)
        assert(cfg.elo == bot.elo and cfg.limited == (bot.elo >= 1320))
        assert(cfg.milliseconds > 0)
    assert(counts == [3,3,3,3])
    var seen := {}
    assert(Catalog.TEACHER_META.size() == 13)
    for teacher in Catalog.TEACHER_META:
        assert(not seen.has(teacher.strength))
        seen[teacher.strength] = true
        assert(Catalog.engine_config(teacher.strength).elo == teacher.strength)
    assert(Catalog.TEACHER_META[0].strength == 2800 and Catalog.TEACHER_META[1].strength == 2900)
    assert(Catalog.TEACHER_META[2].strength == 2300 and Catalog.TEACHER_META[3].strength == 1500)
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    var profile := Profile.new()
    profile.storage_path = "user://elo_test_" + str(OS.get_process_id()) + ".cfg"
    profile.bot = 11
    profile.save_profile()
    profile.load_profile()
    assert(profile.bot == 11)
    game.home_profile = profile
    game._open_home()
    game.home_screen._select_mode(0)
    game.home_screen._open_picker()
    game.home_screen._choose(11,true)
    game._start_home_game()
    assert(game.bot_index == 11 and game._opponent_elo() == 3000)
    assert(game._rated_opponent_name().contains("3000"))
    assert(Stockfish.fen(game._analysis_snapshot()).begins_with("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -"))
    var visual := Drag.new()
    root.add_child(visual)
    visual.setup(game.piece_textures["P"],Vector2(60,60),Vector2(100,100),true)
    visual.velocity = Vector2(900,0)
    for i in range(20): visual._advance(1.0/60)
    assert(visual.tilt > 0.25 and visual.tilt <= 0.35)
    assert(visual.lift > 1.19 and visual.lift <= 1.20 and visual.offset.length() <= 6.001)
    var before: float = visual.tilt
    visual.velocity = Vector2(-900,0)
    visual._advance(1.0/60)
    assert(visual.tilt < before and visual.tilt > 0)
    for i in range(20): visual._advance(1.0/60)
    assert(visual.tilt < -0.25)
    visual.velocity = Vector2.ZERO
    for i in range(90): visual._advance(1.0/60)
    assert(absf(visual.tilt) < 0.001 and visual.offset.length() < 0.001)
    visual.queue_free()
    var still := Drag.new()
    root.add_child(still)
    still.setup(game.piece_textures["P"],Vector2(60,60),Vector2(100,100),false)
    still.track(Vector2(150,100))
    still._process(0.05)
    assert(still.tilt == 0 and still.lift == 1 and still.position == Vector2(120,70))
    still.queue_free()
    if not Stockfish.executable().is_empty():
        for elo in [300,1500,2800,3000]:
            var uci := Stockfish.search(game._analysis_snapshot(),elo)
            var legal := false
            for candidate in game.cached_ranked:
                if Stockfish.move_uci(candidate.move) == uci: legal = true
            if game.cached_ranked.is_empty():
                for candidate in preload("res://scripts/coach.gd").analyze(game,"w"):
                    if Stockfish.move_uci(candidate.move) == uci: legal = true
            assert(legal, "Engine returned illegal move: " + uci)
            print("Stockfish target ",elo," returned ",uci)
    DirAccess.remove_absolute(ProjectSettings.globalize_path(profile.storage_path))
    game.queue_free()
    await create_timer(0.3).timeout
    print("Elo, bot selection, engine settings and swing tests passed")
    quit()
