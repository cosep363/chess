extends SceneTree
func _initialize(): call_deferred("run")
func run():
    var g = load("res://scenes/main.tscn").instantiate()
    root.add_child(g)
    for i in 4: await process_frame
    g.home_session = true
    g.home_active = false
    g.home_profile.ai_color = 1
    g.game_mode = "ai"
    g.play_style = "bot"
    g.game_ui.show()
    g.new_game()
    assert(g.human_color == "b" and g._player_color() == "b" and g._computer_controls_turn())
    assert(g._display_to_board(Vector2i(7,0)) == Vector2i(0,7))
    await create_timer(2.0).timeout
    assert(g.history.size() == 1 and g.turn == "b" and not g._computer_controls_turn())
    g.undo_move()
    assert(g.history.size() == 1)
    print("black_side_test PASS")
    quit()
