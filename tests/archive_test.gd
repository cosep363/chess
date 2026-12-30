extends SceneTree
const Archive = preload("res://scripts/game_archive.gd")
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.game_mode = "local"
    game._commit_move(game._moves_to_square(Vector2i(6,4),Vector2i(4,4))[0])
    game._commit_move(game._moves_to_square(Vector2i(1,4),Vector2i(3,4))[0])
    var path := "user://archive_test_" + str(OS.get_process_id()) + ".dat"
    assert(Archive.save_game(game._snapshot(),game.history,"local",0,false,"","",path) == OK)
    var saved := Archive.read_game(path)
    assert(not saved.is_empty() and saved.history.size() == 2)
    assert(saved.snapshot.board == game.board and saved.snapshot.turn == game.turn)
    saved.history[0].move.to = Vector2i(0,0)
    var file := FileAccess.open(path,FileAccess.WRITE)
    file.store_var(saved,false)
    file.close()
    assert(Archive.read_game(path).is_empty())
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    game.queue_free()
    await process_frame
    print("Archive round-trip and validation tests passed")
    quit()
