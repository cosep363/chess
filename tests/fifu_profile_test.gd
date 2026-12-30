extends SceneTree

const Profile = preload("res://scripts/fifu_profile.gd")
const Rating = preload("res://scripts/player_rating.gd")
const PATH := "user://fifu_profile_test.cfg"
const OLD := "user://fifu_legacy_test.cfg"

func _initialize() -> void:
    call_deferred("run")

func clean() -> void:
    for file in [PATH, PATH + ".bad", OLD]:
        if FileAccess.file_exists(file): DirAccess.remove_absolute(file)

func play(game, from: Vector2i, to: Vector2i) -> void:
    for move in game._all_legal_moves(game.turn):
        if move.from == from and move.to == to:
            game._commit_move(move)
            return
    assert(false, "Test move must be legal")

func run() -> void:
    clean()
    # Ratings saved by the earlier system carry over.
    var old := []
    Rating.add(old, "0-2026-0", 0, 2000, 1.0)
    Rating.save_data({"games": old, "serial": 0}, OLD)
    var career = Profile.open(PATH, OLD)
    assert(career.games.size() == 1 and career.rating() == Rating.estimate(old) and career.elo() == career.rating())
    assert(not career.record_game({"id": "0-2026-0", "opponent": 2000, "score": 1.0}), "No duplicates")
    clean()

    # A damaged file is set aside, not overwritten.
    var file := FileAccess.open(PATH, FileAccess.WRITE)
    file.store_string("[fifu\nbroken = ((")
    file.close()
    assert(Profile.open(PATH, OLD).games.is_empty())
    assert(FileAccess.file_exists(PATH + ".bad"))
    clean()

    # Real games through the board: checkmate, resignation and an unfinished one.
    var main = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    for i in 3: await process_frame
    main._on_mode_selected(2)
    var view = main.tournament_view
    view.profile_path = PATH
    view.length_select.select(0)
    view._length_changed(0)
    view._play()
    var color: String = main.tournament_color
    play(main, Vector2i(6,5), Vector2i(5,5))
    play(main, Vector2i(1,4), Vector2i(3,4))
    play(main, Vector2i(6,6), Vector2i(4,6))
    assert(Profile.open(PATH, OLD).games.is_empty(), "Unfinished games are not recorded")
    play(main, Vector2i(0,3), Vector2i(4,7))
    career = Profile.open(PATH, OLD)
    assert(career.games.size() == 1)
    var first: Dictionary = career.games[0]
    assert(first.moves.size() == 4 and first.round == 1 and first.color == color)
    assert(first.score == (1.0 if color == "b" else 0.0))
    assert(first.moves[0].mine == (color == "w") and first.moves[1].mine == (color == "b"))
    # The mate is good for Black, so the sign follows the player's side.
    assert((first.moves[3].eval > 0) == (color == "b"))
    var graded := 0
    for count in career.grade_totals().values(): graded += count
    assert(graded == 2)
    assert(not view.report_match("1–0", main.history), "A closed round cannot be reported twice")
    assert(career.tournaments.is_empty())

    for round_index in range(4):
        main._return_to_tournament()
        view._play()
        main._resign_tournament()
    career = Profile.open(PATH, OLD)
    assert(career.games.size() == 5 and career.record().played == 5)
    assert(career.tournaments.size() == 1)
    var done: Dictionary = career.tournaments[0]
    var ordered: Array = view.event.standings()
    assert(done.podium.size() == 3 and done.podium[0].name == ordered[0].name)
    for i in range(ordered.size()):
        if ordered[i].id == view.event.human_id: assert(done.placement == i + 1)

    main._return_to_tournament()
    view._reset()
    career = Profile.open(PATH, OLD)
    assert(career.serial == 1 and career.games.size() == 5, "A new tournament keeps the career")
    main._exit_tournament()
    await create_timer(0.5).timeout
    main.queue_free()
    await process_frame
    clean()
    print("FIFU profile tests passed")
    quit()
