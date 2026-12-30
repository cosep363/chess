extends SceneTree

func _initialize() -> void:
    call_deferred("run_tests")

func run_tests() -> void:
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    assert(game.piece_textures.size() == 12)
    for texture in game.piece_textures.values():
        assert(texture != null and texture.get_width() == 100)
        var image: Image = texture.get_image()
        assert(image != null and not image.is_empty())
        var opaque := 0
        for y in range(image.get_height()):
            for x in range(image.get_width()):
                if image.get_pixel(x, y).a > 0.9:
                    opaque += 1
        assert(opaque > 800, "Piece artwork must have a filled silhouette")
    assert(game.board_grid.get_child_count() == 64)
    var initial: Array = game._all_legal_moves("w")
    assert(initial.size() == 20, "Starting position must have 20 legal moves")
    var nodes := 0
    for move in initial:
        var state: Dictionary = game._apply_to_state(game.board, move, "w", game.en_passant, game.castling, 0, 1)
        nodes += game._legal_move_records_for_state(state, "b").size()
    assert(nodes == 400, "Starting perft depth 2 must be 400")
    var coach = load("res://scripts/coach.gd")
    var start := Time.get_ticks_msec()
    var ranked: Array = coach.analyze(game, "w")
    print("Opening analysis: ", ranked.size(), " moves in ", Time.get_ticks_msec() - start, " ms")
    assert(ranked.size() == 20)
    for i in range(1, ranked.size()):
        assert(ranked[i-1].score >= ranked[i].score)
    game.game_mode = "local"
    game.cached_ranked = ranked
    game._commit_move(ranked[0].move)
    assert(game.history.size() == 1 and game.turn == "b")
    game._review_step(-1)
    assert(game.review_index == 0)
    game._review_step(0)
    game.undo_move()
    assert(game.history.is_empty() and game.turn == "w")
    assert(game._all_legal_moves("w").size() == 20)
    assert(coach.grade({"score":0, "offer":false, "check":false}, [{"score":200}]) == "Bad")
    await process_frame
    var grid: Control = game.board_grid
    var start_point: Vector2 = grid.get_global_transform_with_canvas() * (grid.size * Vector2(4.5, 6.5) / 8)
    var end_point: Vector2 = grid.get_global_transform_with_canvas() * (grid.size * Vector2(4.5, 4.5) / 8)
    var press := InputEventMouseButton.new()
    press.button_index = MOUSE_BUTTON_LEFT
    press.pressed = true
    press.position = start_point
    game._input(press)
    var motion := InputEventMouseMotion.new()
    motion.position = end_point
    game._input(motion)
    assert(game.drag_active and game.legal_targets.has(Vector2i(4,4)))
    var release := InputEventMouseButton.new()
    release.button_index = MOUSE_BUTTON_LEFT
    release.pressed = false
    release.position = end_point
    game._input(release)
    assert(game.board[4][4] == "P" and game.turn == "b")
    assert(not game.drag_active)
    game.queue_free()
    await process_frame
    await create_timer(0.5).timeout
    print("Chess Coach smoke tests passed")
    quit()
