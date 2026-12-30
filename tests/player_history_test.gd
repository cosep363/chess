extends SceneTree

const Library = preload("res://scripts/music_library.gd")
const Eval = preload("res://scripts/evaluation_bar.gd")
func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    var watchdog := Timer.new()
    watchdog.one_shot = true
    watchdog.wait_time = 20
    root.add_child(watchdog)
    watchdog.timeout.connect(func(): quit(1))
    watchdog.start()
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    var audio = game.audio
    audio.prefs_path = "user://player_test_" + str(OS.get_process_id()) + ".cfg"
    assert(not audio.music_enabled and audio.transport == "stopped")
    assert(audio.playlist_tracks().size() >= 2)
    audio.set_music_enabled(true)
    assert(audio.transport == "playing" and audio.music.playing)
    await create_timer(0.25).timeout
    assert(audio.music_length() > 20)
    audio.play_pause()
    assert(audio.transport == "paused")
    audio.set_music_muted(true)
    assert(audio.music_muted and audio.music.volume_db <= -79)
    audio.set_music_muted(false)
    audio.play_pause()
    assert(audio.transport == "playing")
    var old_index: int = audio.track_index
    audio.next_track()
    assert(audio.track_index != old_index and audio.transport == "playing")
    audio.previous_track()
    assert(audio.track_index == old_index)
    audio.seek_music(5)
    assert(audio.music_position() >= 4)
    audio.set_playlist(1)
    assert(audio.playlist_tracks().size() == 2 and audio.transport == "playing")
    var path := ProjectSettings.globalize_path("res://assets/music/cedar.ogg")
    audio.set_files(PackedStringArray([path]))
    audio.set_music_enabled(true)
    for i in range(150):
        if audio.transport != "loading": break
        await create_timer(0.02).timeout
    assert(audio.transport == "playing")
    audio.set_music_enabled(false)
    assert(not audio.music.playing)
    audio.set_files(PackedStringArray(["missing-file.mp3"]))
    audio.set_music_enabled(true)
    for i in range(150):
        if audio.transport != "loading": break
        await create_timer(0.02).timeout
    assert(audio.transport == "error" and not audio.music_enabled)
    audio.save_preferences()
    audio.load_preferences()
    assert(audio.playlist_index == 2 and audio.paths.size() == 1)
    DirAccess.remove_absolute(ProjectSettings.globalize_path(audio.prefs_path))

    var bar := Eval.new()
    root.add_child(bar)
    bar.update_score(300,0,false,true,false)
    bar._process(0.1)
    var intermediate: float = bar.displayed
    assert(intermediate > 0.5 and intermediate < bar._fraction())
    bar.update_score(-300,0,false,true,false)
    assert(is_equal_approx(bar.displayed,intermediate))
    bar._process(0.1)
    assert(bar.displayed < intermediate)
    bar.update_score(0,-2,true,true,true)
    assert(bar.displayed == 0.03 and Eval.score_text(0,-2) == "-M2")
    bar.update_score(0,0,true,false,true)
    assert(bar.displayed == 0.5)
    bar.queue_free()

    game.game_mode = "local"
    game._commit_move(game._moves_to_square(Vector2i(6,4),Vector2i(4,4))[0])
    game._commit_move(game._moves_to_square(Vector2i(1,4),Vector2i(3,4))[0])
    assert(game.history_table.row_map.size() == 1)
    assert(game.history_table.row_map[1].cells.w.get_meta("ply") == 0)
    assert(game.history_table.row_map[1].cells.b.get_meta("ply") == 1)
    game._on_history_clicked(0)
    assert(game.review_index == 0 and not game.postgame_review)
    assert(game._shown_board()[4][4] == "P" and game._shown_board()[1][4] == "p")
    game._review_step(0)
    game.undo_move()
    assert(game.history_table.row_map.size() == 1)
    assert(game.history_table.row_map[1].cells.b.disabled)
    var custom := [{"before":{"full":23,"turn":"b"},"san":"O-O","grade":"Best"},
        {"before":{"full":24,"turn":"w"},"san":"e8=Q+","grade":"Good"}]
    game.history_table.sync(custom,0,false)
    assert(game.history_table.row_map.has(23) and game.history_table.row_map[23].cells.w.disabled)
    assert(game.history_table.row_map[23].cells.b.get_meta("ply") == 0)
    assert(game.history_table.row_map.has(24))
    audio.set_effects_enabled(false)
    game.queue_free()
    await process_frame
    print("Player, evaluation and paired history tests passed")
    quit()
