extends SceneTree

const Profile = preload("res://scripts/fifu_profile.gd")
const HomeProfile = preload("res://scripts/home_profile.gd")
const PATH := "user://stats_test.cfg"

func _initialize() -> void:
    call_deferred("run")

func move(full: int, material: int, mine: bool, grade: String, eval: int) -> Dictionary:
    return {"ply": 0, "full": full, "material": material, "mine": mine, "grade": grade, "eval": eval, "san": "e4"}

func value(screen: Node, caption: String) -> String:
    return screen.find_child("Value_" + caption.replace(" ", "_"), true, false).text

func play(game, from: Vector2i, to: Vector2i) -> void:
    for m in game._all_legal_moves(game.turn):
        if m.from == from and m.to == to:
            game._commit_move(m)
            return
    assert(false, "Test move must be legal")

func run() -> void:
    if FileAccess.file_exists(PATH): DirAccess.remove_absolute(PATH)
    var moves := [move(1, 62, true, "Book", 20), move(11, 62, false, "Book", 30), move(12, 40, true, "Good", -40),
        move(30, 26, false, "Best", 10), move(31, 30, true, "Blunder", -100000)]
    assert(Profile.phases(moves) == [0, 0, 1, 2, 2], "Phases never go backwards")

    var main = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    for i in 3: await process_frame
    main.home_profile = HomeProfile.new()
    main.home_profile.storage_path = "user://stats_home_test.cfg"
    main._open_home()
    var home = main.home_screen
    home.career_path = PATH

    # An empty career shows no invented numbers or graph.
    home.stats_button.pressed.emit()
    await process_frame
    var screen = home.stats_screen
    assert(value(screen, "Games played") == "0" and value(screen, "Win rate") == "—" and screen.graph == null)
    screen.close()
    await process_frame

    var career = Profile.open(PATH)
    career.record_game({"id": "a", "name": "One", "round": 1, "opponent": 2000, "color": "w", "score": 1.0, "moves": moves})
    career.record_game({"id": "b", "name": "Two", "round": 2, "opponent": 2000, "color": "b", "score": 0.0, "moves": [move(1, 62, true, "Best", 0)]})
    career.record_tournament({"placement": 2, "roster": 0, "rounds": 5, "score": 3.5, "podium": []})
    career.save()

    # A casual game must not change the FIFU statistics.
    var before := FileAccess.get_file_as_bytes(PATH)
    main.game_mode = "local"
    main.new_game()
    play(main, Vector2i(6,5), Vector2i(5,5))
    play(main, Vector2i(1,4), Vector2i(3,4))
    play(main, Vector2i(6,6), Vector2i(4,6))
    play(main, Vector2i(0,3), Vector2i(4,7))
    assert(main.game_over and FileAccess.get_file_as_bytes(PATH) == before)

    main._open_home()
    home.stats_button.pressed.emit()
    await process_frame
    screen = home.stats_screen
    assert(value(screen, "Wins") == "1" and value(screen, "Losses") == "1" and value(screen, "Draws") == "0")
    assert(value(screen, "Win rate") == "50%" and value(screen, "FIFU rating") == str(career.rating()))
    assert(value(screen, "Elo") == str(career.elo()) and value(screen, "Best placement") == "2nd")
    assert(value(screen, "Blunder") == "1" and value(screen, "Book") == "1" and value(screen, "Best") == "1")
    # Newest game first, and the graph holds exactly what was recorded.
    assert(screen.game_picker.item_count == 2 and screen.graph.moves.size() == 1)
    screen.show_game(1)
    assert(screen.graph.moves == moves)
    screen.graph.select(2)
    assert("Move 12" in screen.detail.text and "-0.40" in screen.detail.text and "down 0.70" in screen.detail.text)
    assert("Middlegame: 1 of 1" in screen.phase_summary.text and "Endgame: 0 of 1" in screen.phase_summary.text)
    screen.graph.select(99)
    assert("forced mate against you" in screen.detail.text)
    screen.graph.size = Vector2(500, 220)
    var click := InputEventMouseButton.new()
    click.button_index = MOUSE_BUTTON_LEFT
    click.pressed = true
    click.position = Vector2(150, 100)
    screen.graph._gui_input(click)
    assert(screen.graph.selected == 1)
    screen.close()
    main.queue_free()
    await create_timer(0.5).timeout
    for file in [PATH, "user://stats_home_test.cfg"]:
        if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
    print("Stats tests passed")
    quit()
