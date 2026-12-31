extends SceneTree

const Pulse = preload("res://scripts/rating_pulse.gd")
const Rating = preload("res://scripts/move_rating.gd")

func _initialize() -> void:
    call_deferred("run")

func pulses(game) -> Array:
    return game.get_children().filter(func(node): return node.get_script() == Pulse and not node.is_queued_for_deletion())

func play(game, from: Vector2i, to: Vector2i) -> void:
    for m in game._all_legal_moves(game.turn):
        if m.from == from and m.to == to:
            game._commit_move(m)
            return
    assert(false, "Test move must be legal")

func run() -> void:
    # The shape of the animation, for any badge size.
    var shape := Pulse.new()
    shape.radius = 14.0
    shape.elapsed = Pulse.OFFSET + 0.05
    assert(shape.ring_alpha(0) > 0.0 and shape.ring_alpha(1) > 0.0, "Both rings visible together")
    var earlier := [shape.ring_radius(0), shape.ring_alpha(0)]
    shape.elapsed += 0.1
    assert(shape.ring_radius(0) > earlier[0] and shape.ring_alpha(0) < earlier[1], "Expands and fades")
    for ring in 2: assert(shape.ring_radius(ring) > shape.radius, "Rings stay outside the icon")
    shape.elapsed = Pulse.OFFSET + Pulse.DURATION
    assert(shape.ring_radius(0) > shape.ring_radius(1) and shape.ring_radius(1) > shape.radius)
    assert(shape.ring_alpha(0) == 0.0 and shape.ring_alpha(1) == 0.0)
    shape.free()

    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    for i in 3: await process_frame
    game.audio.live_badges = true
    game.audio.reduced_motion = false
    game.game_mode = "local"
    game.new_game()
    assert(pulses(game).is_empty())
    play(game, Vector2i(6,4), Vector2i(4,4))
    assert(pulses(game).size() == 1)
    var first = pulses(game)[0]
    assert(first.color == Color(Rating.COLORS[game.history[-1].grade]))
    # Redrawing the board neither restarts nor duplicates it.
    for i in 3: await process_frame
    game._refresh()
    await process_frame
    assert(pulses(game) == [first])
    assert(first.global_position.distance_to(game.badge_button.get_global_rect().get_center()) < 2.0)
    await create_timer(Pulse.DURATION + Pulse.OFFSET + 0.3).timeout
    assert(pulses(game).is_empty() and is_instance_valid(game.badge_button), "Ends, icon stays")
    game._refresh()
    assert(pulses(game).is_empty(), "No repeat while the icon is shown")
    play(game, Vector2i(1,4), Vector2i(3,4))
    assert(pulses(game).size() == 1)
    # Every classification has a colour and icon for it.
    for label in Rating.LABELS: assert(Rating.COLORS.has(label) and Rating.ICONS.has(label))
    # Looking back through the game never triggers it.
    for node in pulses(game): node.free()
    game._on_history_clicked(0)
    await process_frame
    assert(pulses(game).is_empty())
    game.audio.reduced_motion = true
    game.new_game()
    play(game, Vector2i(6,4), Vector2i(4,4))
    assert(pulses(game).is_empty())
    game.queue_free()
    await create_timer(0.4).timeout
    print("Rating pulse tests passed")
    quit()
