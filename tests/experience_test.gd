extends SceneTree

const Rating = preload("res://scripts/move_rating.gd")
const Animator = preload("res://scripts/board_animator.gd")
var completed := false

func _initialize() -> void:
    create_timer(20).timeout.connect(func(): quit(1))
    call_deferred("run")

func run() -> void:
    var a := {"move":{"from":1,"to":2}, "score":100}
    var b := {"move":{"from":2,"to":3}, "score":0, "reply_capture":true}
    assert(Rating.classify(a, [a,b]) == "Great")
    assert(Rating.classify(a, [a,b], true) == "Book")
    assert(Rating.classify(b, [a,b]) == "Inaccuracy")
    b.score = -50
    assert(Rating.classify(b, [a,b]) == "Mistake")
    b.score = -200
    assert(Rating.classify(b, [a,b]) == "Blunder")
    b.reply_capture = false
    assert(Rating.classify(b, [a,b]) == "Mistake")
    assert(Rating.classify(a, [a]) == "Best")
    assert(Rating.book_move([], "e4"))
    assert(Rating.book_move(["e4"], "e5"))
    assert(not Rating.book_move(["e4"], "a6"))
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    await process_frame
    game.game_mode = "local"
    var before: Array = game.board.duplicate(true)
    var move: Dictionary = game._moves_to_square(Vector2i(6,4), Vector2i(4,4))[0]
    game._commit_move(move)
    assert(game.history.size() == 1 and game.board[4][4] == "P")
    var anim := Animator.new()
    anim.play(game, before, move, Vector2.INF, 0.04, func(): completed = true)
    assert(anim.active)
    assert(not anim.square_cell(game, move.to).get_node("PieceSprite").visible)
    for i in range(300):
        if completed: break
        await process_frame
    assert(completed and not anim.active)
    assert(anim.square_cell(game, move.to).get_node("PieceSprite").visible)
    completed = false
    anim.play(game, before, move, Vector2.INF, 0.1, func(): completed = true)
    anim.cancel()
    await create_timer(0.16).timeout
    assert(not completed and not anim.active and game.history.size() == 1)
    game.game_mode = "tournament"
    game.tournament_color = "b"
    assert(game._display_to_board(Vector2i(1,2)) == Vector2i(6,5))
    var flipped: Vector2 = anim.center_in_owner(game, Vector2i(6,5))
    var grid: Control = game.board_grid
    var viewport_center: Vector2 = grid.get_global_transform_with_canvas() * (Vector2(2.5, 1.5) * grid.size / 8)
    var expected: Vector2 = game.get_global_transform_with_canvas().affine_inverse() * viewport_center
    assert(flipped.distance_to(expected) < 0.01)
    game.game_mode = "local"
    var castle_before: Array = game.board.duplicate(true)
    game.board[7][4] = "."
    game.board[7][7] = "."
    game.board[7][6] = "K"
    game.board[7][5] = "R"
    game._refresh()
    var castle := {"from":Vector2i(7,4), "to":Vector2i(7,6), "castle":true}
    anim.play(game, castle_before, castle, Vector2.INF, 0.2, func(): completed = true)
    assert(not anim.square_cell(game, Vector2i(7,6)).get_node("PieceSprite").visible)
    assert(not anim.square_cell(game, Vector2i(7,5)).get_node("PieceSprite").visible)
    anim.cancel()
    assert(anim.square_cell(game, Vector2i(7,5)).get_node("PieceSprite").visible)
    game.audio.set_effects_enabled(false)
    game.queue_free()
    await process_frame
    print("Experience tests passed")
    quit()

