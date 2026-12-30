extends SceneTree

func _initialize() -> void:
    call_deferred("run_tests")

func run_tests() -> void:
    create_timer(5).timeout.connect(func(): quit(1))
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.game_mode = "local"
    game._commit_move(game._all_legal_moves("w")[0])
    game._commit_move(game._all_legal_moves("b")[0])
    game._end_practice_review()
    assert(game.postgame_review and game.game_over and game.review_index == 0)
    game._review_step(1)
    assert(game.review_index == 1)
    game._review_step(1)
    assert(game.review_index == 1)
    game._on_history_clicked(0)
    assert(game.review_index == 0 and not game.feedback_body.text.is_empty())
    var grade_index: int = game.REVIEW_GRADES.find(game.history[1].grade)
    game._filter_review(grade_index)
    assert(game.history[game.review_index].grade == game.REVIEW_GRADES[grade_index])
    game._review_step(0)
    assert(not game.postgame_review and game.review_index == -1)
    game.queue_free()
    await process_frame
    print("Review tests passed")
    quit()
