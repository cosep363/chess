extends SceneTree

func _initialize() -> void:
    call_deferred("run_tests")

func run_tests() -> void:
    var factory = load("res://scripts/tournament.gd")
    for seed_number in range(30):
        var event = factory.new()
        event.reset(9, seed_number)
        for round_index in range(9):
            assert(event.simulate_round(), "Pairing must complete")
            var total := 0.0
            for p in event.players:
                total += p.score
                assert(p.opponents.size() == round_index + 1)
                var unique := {}
                for opponent in p.opponents:
                    assert(not unique.has(opponent), "No repeat opponents")
                    unique[opponent] = true
            assert(total == (round_index + 1) * 8.0)
        assert(not event.simulate_round())
        var again = factory.new()
        again.reset(9, seed_number)
        for i in range(9): again.simulate_round()
        assert(event.rounds == again.rounds, "Seeded simulations must be reproducible")
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game._on_mode_selected(2)
    await process_frame
    assert(not game.game_ui.visible)
    game.tournament_view._all()
    assert(game.tournament_view.event.rounds.size() == 7)
    game._exit_tournament()
    assert(game.game_ui.visible)
    print("Tournament tests passed")
    quit()
