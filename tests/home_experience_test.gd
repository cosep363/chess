extends SceneTree
const Catalog = preload("res://scripts/experience_catalog.gd")
const Profile = preload("res://scripts/home_profile.gd")
const Drag = preload("res://scripts/drag_visual.gd")
const Tournament = preload("res://scripts/tournament.gd")

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    var watchdog := create_timer(30)
    watchdog.timeout.connect(func(): quit(1))
    var path := "user://home_test_" + str(OS.get_process_id()) + ".cfg"
    var profile := Profile.new()
    profile.storage_path = path
    profile.player = "Ada"
    profile.opponent = "Ben"
    profile.mode = 2
    profile.teacher = 8
    profile.bot = 4
    profile.color = 1
    profile.pass_play = true
    assert(profile.save_profile() == OK)
    var loaded := Profile.new()
    loaded.storage_path = path
    loaded.load_profile()
    assert(loaded.player == "Ada" and loaded.teacher == 8 and loaded.color == 1)
    var rng := RandomNumberGenerator.new()
    rng.seed = 42
    var ranked := [{"score":100},{"score":20},{"score":-50}]
    var varied := false
    for i in range(80):
        if Catalog.choose_bot(ranked,0,rng).score != 100: varied = true
        assert(Catalog.choose_bot(ranked,7,rng).score == 100)
    assert(varied and Catalog.TEACHER_META.size() == 13)
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.home_profile = loaded
    game._open_home()
    assert(game.home_active and not game.game_ui.visible)
    assert(game.home_screen.cards.size() == 4)
    game.home_screen._select_mode(1)
    game.home_screen._open_picker()
    assert(is_instance_valid(game.home_screen.picker_overlay))
    game.home_screen._choose(8,false)
    assert(loaded.teacher == 8 and not is_instance_valid(game.home_screen.picker_overlay))
    game.home_screen._select_mode(2)
    game._start_home_game()
    assert(game.game_mode == "local" and game.local_white == "Ben" and game.local_black == "Ada")
    assert(not game._computer_controls_turn())
    var original: Vector2i = game._display_to_board(Vector2i(6,4))
    game._commit_move(game._moves_to_square(Vector2i(6,4),Vector2i(4,4))[0])
    assert(game.turn == "b" and not game._computer_controls_turn())
    assert(game._display_to_board(Vector2i(0,0)) == Vector2i(7,7))
    game._commit_move(game._moves_to_square(Vector2i(1,4),Vector2i(3,4))[0])
    assert(game.turn == "w" and game.history.size() == 2)
    game.pass_play = false
    game.new_game()
    await process_frame
    await process_frame
    var grid: Control = game.board_grid
    var origin: Vector2 = grid.get_global_transform_with_canvas() * (grid.size/8 * Vector2(4.5,6.5))
    var target: Vector2 = grid.get_global_transform_with_canvas() * (grid.size/8 * Vector2(4.5,4.5))
    var illegal: Vector2 = grid.get_global_transform_with_canvas() * (grid.size/8 * Vector2(4.5,3.5))
    _drag(game,origin,illegal)
    assert(game.history.is_empty() and game.turn == "w" and not game.drag_active)
    _drag(game,origin,target)
    assert(game.history.size() == 1 and game.turn == "b" and not game.drag_active)
    var visual := Drag.new()
    root.add_child(visual)
    visual.setup(game.piece_textures["P"],Vector2(60,60),Vector2(100,100),true)
    visual.last_ms -= 16
    visual.track(Vector2(130,100))
    visual._process(0.05)
    assert(visual.tilt > 0 and visual.lift > 1 and visual.last_point == Vector2(130,100))
    visual.last_ms -= 1000
    for i in range(30): visual._process(0.05)
    assert(absf(visual.tilt) < 0.001)
    visual.queue_free()
    game._open_home()
    game.home_screen._select_mode(0)
    loaded.bot = 7
    game._start_home_game()
    assert(game.play_style == "bot" and game.bot_index == 7 and game.game_mode == "ai")
    game._open_home()
    game.home_screen._select_mode(3)
    game._start_home_game()
    assert(is_instance_valid(game.tournament_view) and not game.game_ui.visible)
    game.tournament_view._play()
    assert(game.game_mode == "tournament" and game.tournament_match_active)
    game._return_to_tournament()
    game._exit_tournament()
    assert(game.home_active and not game.tournament_resume.is_empty())
    game.home_screen._select_mode(3)
    game._start_home_game()
    game.tournament_view._play()
    assert(game.game_mode == "tournament" and game.tournament_resume.is_empty())
    var event = Tournament.new()
    event.enter_player()
    event.prepare_round()
    var copy = Tournament.new()
    assert(copy.import_state(event.export_state()))
    assert(copy.round_pending and copy.human_pair() == event.human_pair())
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    game.queue_free()
    await create_timer(0.4).timeout
    print("Home, profiles, bot levels, local play, drag and tournament tests passed")
    quit()

func _drag(game, origin: Vector2, target: Vector2) -> void:
    var press := InputEventMouseButton.new()
    press.button_index = MOUSE_BUTTON_LEFT
    press.pressed = true
    press.position = origin
    game._input(press)
    var motion := InputEventMouseMotion.new()
    motion.position = target
    game._input(motion)
    assert(game.drag_active)
    var release := InputEventMouseButton.new()
    release.button_index = MOUSE_BUTTON_LEFT
    release.pressed = false
    release.position = target
    game._input(release)
