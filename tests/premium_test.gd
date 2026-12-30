extends SceneTree

const Premove = preload("res://scripts/premove.gd")
const MaterialInfo = preload("res://scripts/material_info.gd")
const Analysis = preload("res://scripts/analysis_service.gd")
const Eval = preload("res://scripts/evaluation_bar.gd")
const Position = preload("res://scripts/analysis_position.gd")
const Appearance = preload("res://scripts/board_appearance.gd")
const Handshake = preload("res://scripts/handshake.gd")
var finished_count := 0

func _initialize() -> void:
    var watchdog := Timer.new()
    watchdog.one_shot = true
    watchdog.wait_time = 25
    watchdog.timeout.connect(func(): quit(1))
    root.add_child(watchdog)
    watchdog.start.call_deferred()
    call_deferred("run")

func empty_board() -> Array:
    var b := []
    for i in range(8): b.append([".",".",".",".",".",".",".","."])
    return b

func find_move(game, from: Vector2i, to: Vector2i, promotion: String = "") -> Dictionary:
    for move in game._all_legal_moves(game.turn):
        if move.from == from and move.to == to and move.promotion == promotion: return move
    return {}

func run() -> void:
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.board_holder.grab_focus()
    var key := InputEventKey.new()
    key.keycode = KEY_RIGHT
    key.pressed = true
    assert(game._board_key(key) and game.keyboard_square == Vector2i(6,5))
    var preferences = load("res://scripts/audio_service.gd").new()
    preferences.prefs_path = "user://premium_test_" + str(OS.get_process_id()) + ".cfg"
    root.add_child(preferences)
    preferences.board_theme = 6
    preferences.piece_style = 3
    preferences.show_evaluation = false
    preferences.premoves_enabled = false
    preferences.save_preferences()
    preferences.board_theme = 0
    preferences.piece_style = 0
    preferences.load_preferences()
    assert(preferences.board_theme == 6 and preferences.piece_style == 3)
    assert(not preferences.show_evaluation and not preferences.premoves_enabled)
    DirAccess.remove_absolute(ProjectSettings.globalize_path(preferences.prefs_path))
    preferences.queue_free()
    game.audio.premoves_enabled = true
    var position := Position.new()
    position.setup(game._analysis_snapshot())
    assert(position._legal_move_records_for_state(game._analysis_snapshot(),"w") == game._all_legal_moves("w"))
    for style in range(Appearance.PIECES.size()):
        for piece in ["K","Q","R","B","N","P","k","q","r","b","n","p"]:
            var texture: Texture2D = load(Appearance.piece_path(style,piece))
            assert(texture != null)
            var image := texture.get_image()
            var opaque := 0
            for y in range(0,100,5):
                for x in range(0,100,5):
                    if image.get_pixel(x,y).a > 0.9: opaque += 1
            assert(opaque > 25, "Piece must have a filled silhouette")
    for i in range(Appearance.THEMES.size()):
        assert(load(Appearance.tile_path(i,true)) != null)
        assert(load(Appearance.tile_path(i,false)) != null)
    game.game_mode = "ai"
    game._commit_move(find_move(game, Vector2i(6,4), Vector2i(4,4)))
    assert(game.turn == "b")
    game._set_premove(Vector2i(7,6), Vector2i(5,5))
    assert(not game.queued_premove.is_empty())
    game._set_premove(Vector2i(7,6), Vector2i(5,5))
    assert(game.queued_premove.is_empty())
    game._set_premove(Vector2i(6,3), Vector2i(4,3))
    game._set_premove(Vector2i(7,6), Vector2i(5,5))
    assert(game.queued_premove.from == Vector2i(6,3) and game.premove_queue[0].from == Vector2i(7,6))
    game._commit_move(find_move(game, Vector2i(1,4), Vector2i(3,4)))
    assert(game.history.size() == 3 and game.board[4][3] == "P")
    assert(game.queued_premove.from == Vector2i(7,6) and game.turn == "b")
    game.new_game()
    game._commit_move(find_move(game, Vector2i(6,4), Vector2i(4,4)))
    game._set_premove(Vector2i(4,4), Vector2i(3,4))
    game._commit_move(find_move(game, Vector2i(1,4), Vector2i(3,4)))
    assert(game.history.size() == 2 and game.queued_premove.is_empty())
    game._set_premove(Vector2i(4,4), Vector2i(3,4))
    game.new_game()
    assert(game.queued_premove.is_empty())
    game.game_mode = "local"
    game.board = empty_board()
    game.board[7][4] = "K"
    game.board[7][7] = "R"
    game.board[0][4] = "k"
    game.turn = "w"
    game.castling = {"K":true,"Q":false,"k":false,"q":false}
    var castle := {"from":Vector2i(7,4),"to":Vector2i(7,6),"promotion":""}
    assert(Premove.resolve(game,castle,"w").get("castle",false))
    game.board = empty_board()
    game.board[7][4] = "K"
    game.board[0][4] = "r"
    game.board[0][0] = "k"
    game.board[6][4] = "R"
    assert(Premove.resolve(game,{"from":Vector2i(6,4),"to":Vector2i(6,5),"promotion":""},"w").is_empty())
    game.board = empty_board()
    game.board[7][7] = "K"
    game.board[0][7] = "k"
    game.board[3][4] = "P"
    game.board[3][3] = "p"
    game.en_passant = Vector2i(2,3)
    var ep := Premove.resolve(game,{"from":Vector2i(3,4),"to":Vector2i(2,3),"promotion":""},"w")
    assert(ep.get("en_passant",false))
    var after: Dictionary = game._apply_to_state(game.board,ep,"w",game.en_passant,game.castling,0,1)
    var hist := [{"before":{"board":game.board},"move":ep}]
    assert(MaterialInfo.captures(hist,0).w == ["p"])
    assert(MaterialInfo.material(after.board).w == 1 and MaterialInfo.advantage(after.board,"w") == 1)
    game.board = empty_board()
    game.board[7][7] = "K"
    game.board[0][7] = "k"
    game.board[1][0] = "P"
    game.en_passant = Vector2i(-1,-1)
    var promo := Premove.resolve(game,{"from":Vector2i(1,0),"to":Vector2i(0,0),"promotion":"n"},"w")
    assert(promo.promotion == "n")
    after = game._apply_to_state(game.board,promo,"w",game.en_passant,game.castling,0,1)
    assert(MaterialInfo.material(after.board).w == 3)
    assert(MaterialInfo.captures([{"before":{"board":game.board},"move":promo}],0).w.is_empty())
    assert(Eval.score_text(250,0) == "+2.5" and Eval.score_text(-100,0) == "-1.0")
    assert(Eval.score_text(0,3) == "M3" and Eval.score_text(0,-2) == "-M2")
    game.board = empty_board()
    game.board[0][7] = "k"
    game.board[2][5] = "K"
    game.board[1][6] = "Q"
    game.turn = "b"
    var snapshot: Dictionary = game._analysis_snapshot()
    var result: Dictionary = Analysis._analyze(snapshot)
    assert(result.mate == 10000 and result.ranked.is_empty())
    game.board = empty_board()
    game.board[0][7] = "k"
    game.board[2][5] = "K"
    game.board[2][6] = "Q"
    game.turn = "w"
    result = Analysis._analyze(game._analysis_snapshot())
    assert(result.mate == 1)
    var version: int = game.position_version
    game._on_analysis_done(version-1, {"ranked":[],"score":9999,"mate":1})
    assert(game.analysis_version != version-1)
    var hand := Handshake.new()
    root.add_child(hand)
    hand.finished.connect(func(): finished_count += 1)
    hand.finish()
    hand.finish()
    assert(finished_count == 1)
    game.audio.set_effects_enabled(false)
    game.game_over = true
    game.position_version += 1
    await create_timer(0.6).timeout
    game.queue_free()
    await process_frame
    print("Premium upgrade tests passed")
    quit()


