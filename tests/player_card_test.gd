extends SceneTree
func _initialize(): call_deferred("run")
func run():
    var g = load("res://scenes/main.tscn").instantiate()
    root.add_child(g)
    for i in 4: await process_frame
    g.game_mode = "ai"
    for style in ["coach","bot"]:
        g.play_style = style
        var board = g.board.duplicate(true)
        g._show_player_card()
        for i in 3: await process_frame
        assert(is_instance_valid(g.player_card) and g.board == board)
        g.player_card.close()
        for i in 3: await process_frame
    g._open_home()
    for i in 3: await process_frame
    g.home_screen.profile.mode = 1
    g.home_screen._open_picker()
    for i in 3: await process_frame
    assert(is_instance_valid(g.home_screen.picker_overlay))
    var t = load("res://scripts/tutorial.gd").new()
    g.add_child(t)
    t.start(10, t.LESSONS[10][0])
    t._click(Vector2i(6,4))
    t._click(Vector2i(4,4))
    assert(t.step == 1)
    g.game_mode = "ai"
    g.new_game()
    g.turn = "b"
    g.audio.premoves_enabled = true
    g._set_premove(Vector2i(6,4), Vector2i(4,4))
    g._set_premove(Vector2i(4,4), Vector2i(3,4))
    assert(g._premoves().size() == 2)
    print("card PASS")
    quit()
