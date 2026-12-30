extends SceneTree

const Notes = preload("res://scripts/commentary.gd")
const Speech = preload("res://scripts/chess_speech.gd")
const Audio = preload("res://scripts/audio_service.gd")

func _initialize() -> void:
    create_timer(10).timeout.connect(func(): quit(1))
    call_deferred("run_tests")

func empty_board() -> Array:
    var b := []
    for r in range(8): b.append([".",".",".",".",".",".",".","."])
    return b

func run_tests() -> void:
    assert(Speech.normalize("Nf3, Qxh7+, e4, O-O") == "Knight to F three, Queen takes H seven check, E four, Kingside castle")
    assert(Audio.effect_for({"promotion":"q","castle":false}, true, false, true) == "promotion")
    assert(Audio.effect_for({"promotion":"","castle":true}, true, false, false) == "castle")
    assert(Audio.effect_for({"promotion":"","castle":false}, false, false, true) == "capture")
    assert(Audio.effect_for({"promotion":"","castle":true}, true, true, true) == "finish")
    assert(Audio.duck_target(true, true) < 1 and Audio.duck_target(true, false) == 1)
    assert(Audio.duck_target(false, true) == 1)

    var notes = Notes.new()
    var routine := {"loss":0,"reply_capture":false,"reply_check":false,"targets":[],
        "fork_targets":[],"line_tactic":"","discovered":false,"check":false,"endgame":false,
        "capture":0,"development":false,"central":false,"static_change":0,"piece":"pawn"}
    assert(notes.decide(routine, 1, 0, 1, true).is_empty())
    var mistake := routine.duplicate(true)
    mistake.loss = 250
    mistake.reply_capture = true
    var first: Dictionary = notes.decide(mistake, 2, 0, 1, true)
    assert(not first.is_empty() and not first.text.contains("Nf3"))
    assert(notes.decide(mistake, 3, 0, 1, true).is_empty())
    assert(notes.decide(mistake, 20, 0, 3, true).is_empty())
    notes.reset()
    var positional: Dictionary = notes.decide(mistake, 2, 1, 1, true)
    assert(first.text != positional.text)
    notes.reset()
    assert(notes.decide(mistake, 2, 0, 1, true, false, true, "Nf3").text.contains("Nf3"))
    notes.reset()
    assert(not notes.decide(routine, 2, 0, 0, true, true).is_empty())

    var audio = Audio.new()
    audio.prefs_path = "user://test_audio_" + str(OS.get_process_id()) + ".cfg"
    root.add_child(audio)
    assert(audio.valid_provider_url(1, "https://www.youtube.com/playlist?list=test"))
    assert(audio.valid_provider_url(2, "https://open.spotify.com/playlist/test"))
    assert(not audio.valid_provider_url(2, "https://open.spotify.com.example.org/"))
    audio.voice_volume = 27
    audio.effects_volume = 42
    audio.music_volume = 31
    audio.save_preferences()
    audio.voice_volume = 90
    audio.load_preferences()
    assert(audio.voice_volume == 27 and audio.effects_volume == 42 and audio.music_volume == 31)
    audio.effects_enabled = true
    audio.effects_volume = 55
    var before: int = audio.effect_counter
    audio.play_effect("capture")
    assert(audio.effect_counter == before + 1)
    DirAccess.remove_absolute(ProjectSettings.globalize_path(audio.prefs_path))
    audio.queue_free()

    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.game_mode = "local"
    game.board = empty_board()
    game.board[0][7] = "k"
    game.board[1][6] = "Q"
    game.board[2][5] = "K"
    game.turn = "b"
    game._refresh()
    assert(game.game_over and game.end_reason == "Checkmate" and game.end_winner == "w")
    game._present_result()
    assert(game.result_data.heading == "Victory — Checkmate")
    game._present_result()
    assert(game.result_shown)
    game.new_game()
    game.board = empty_board()
    game.board[0][7] = "k"
    game.board[1][5] = "Q"
    game.board[2][5] = "K"
    game.turn = "b"
    game._refresh()
    assert(game.game_over and game.end_reason == "Stalemate")
    game.new_game()
    game.board = empty_board()
    game.board[0][7] = "k"
    game.board[7][0] = "K"
    game._refresh()
    assert(game.end_reason == "Insufficient material")
    game.new_game()
    game.halfmove_clock = 100
    game._refresh()
    assert(game.end_reason == "Fifty-move rule")
    game.new_game()
    game.position_counts[game._position_key()] = 3
    game._refresh()
    assert(game.end_reason == "Threefold repetition")
    game.new_game()
    game._resign_tournament()
    assert(game.end_winner == "b" and game.result_data.heading == "Defeat — You resigned")
    game.new_game()
    game._commit_move(game._all_legal_moves("w")[0])
    game._end_practice_review()
    assert(game.postgame_review)
    game._review_step(-2)
    assert(game.review_start)
    game._review_step(1)
    assert(not game.review_start and game.review_index == 0)
    game._review_step(2)
    assert(game.review_index == game.history.size()-1)
    game._result_action("final")
    assert(game.postgame_review)
    game._toggle_postgame_review()
    assert(not game.postgame_review)
    game._result_action("review")
    assert(game.postgame_review)
    game.queue_free()
    await process_frame
    await create_timer(0.5).timeout
    print("Audio, commentary, result and review tests passed")
    quit()
