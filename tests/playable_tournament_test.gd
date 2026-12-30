extends SceneTree

func _initialize() -> void:
    call_deferred("run_tests")

func play(game, from: Vector2i, to: Vector2i) -> void:
    for move in game._all_legal_moves(game.turn):
        if move.from == from and move.to == to:
            game._commit_move(move)
            return
    assert(false, "Test move must be legal")

func run_tests() -> void:
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    for i in range(3): await process_frame
    var board_rect: Rect2 = game.board_grid.get_global_rect()
    game.game_mode = "local"
    play(game, Vector2i(6,4), Vector2i(4,4))
    game.feedback_body.text = "Long coaching explanation. ".repeat(100)
    for i in range(3): await process_frame
    assert(game.turn == "b")
    assert(game.board_grid.get_global_rect().is_equal_approx(board_rect), "Board must stay fixed on Black's turn")
    game.game_mode = "ai"
    game.new_game()
    game._on_mode_selected(2)
    var view = game.tournament_view
    view._play()
    assert(game.game_mode == "tournament" and view.event.round_pending)
    game._return_to_tournament()
    assert(view.visible and view.event.round_pending)
    view._play()
    assert(game.game_ui.visible and game.tournament_match_active)
    play(game, Vector2i(6,5), Vector2i(5,5))
    play(game, Vector2i(1,4), Vector2i(3,4))
    play(game, Vector2i(6,6), Vector2i(4,6))
    play(game, Vector2i(0,3), Vector2i(4,7))
    assert(game.game_over and game.tournament_result_saved)
    assert(view.event.rounds.size() == 1 and not view.event.round_pending)
    game._return_to_tournament()
    view._play()
    assert(view.event.round_pending)
    game._resign_tournament()
    assert(view.event.rounds.size() == 2)
    game._return_to_tournament()
    game._exit_tournament()
    assert(game.game_mode == "ai")
    await create_timer(0.5).timeout
    game.queue_free()
    await process_frame
    print("Playable tournament tests passed")
    quit()
