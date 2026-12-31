extends SceneTree

const Profile = preload("res://scripts/fifu_profile.gd")
const Art = preload("res://scripts/character_art.gd")
const Podium = preload("res://scripts/podium.gd")
const PATH := "user://podium_test.cfg"

func _initialize() -> void:
    call_deferred("run")

func frames(count: int = 3) -> void:
    for i in count: await process_frame

func run() -> void:
    if FileAccess.file_exists(PATH): DirAccess.remove_absolute(PATH)
    var career = Profile.open(PATH, "")
    career.look = {"hair": 4, "hair_color": 3, "eyewear": 2, "skin": 4}
    career.save()
    # Figures follow each icon: drawn likenesses differ from silhouettes, poses differ.
    var drawn: Image = Art.opponent_figure("Magnus Carlsen", 210).get_image()
    assert(drawn.get_data() != Art.opponent_figure("Magnus Carlsen", 210, "cheer").get_image().get_data())
    assert(drawn.get_data() != Art.opponent_figure("Ding Liren", 210).get_image().get_data())
    for name in ["Ding Liren", "Wesley So", "Hou Yifan"]:
        var icon: Color = load("res://scripts/country.gd").avatar(name, 32).get_image().get_pixel(16, 1)
        var figure: Color = Art.opponent_figure(name, 210).get_image().get_pixel(36, 100)
        for channel in 3: assert(absf(icon[channel] - figure[channel]) < 0.02, "Figure colour follows the icon")

    var main = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await frames()
    main._on_mode_selected(2)
    var view = main.tournament_view
    view.profile_path = PATH
    view._next()
    await frames()
    assert(view.podium == null and not view.replay_button.visible, "No ceremony before the last round")
    view._all()
    await frames()
    var podium = view.podium
    assert(is_instance_valid(podium) and view.replay_button.visible)
    var top: Array = view.event.standings()
    assert(podium.winners.size() == 3)
    for i in 3:
        assert(podium.winners[i].name == top[i].name and not podium.winners[i].you)
    assert(podium.column(1) < podium.column(0) and podium.column(0) < podium.column(2))
    # Third is awarded first, the champion last.
    podium.time = Podium.AWARD[2] + Podium.DROP
    assert(podium.has_medal(2) and not podium.has_medal(1) and not podium.has_medal(0))
    podium.skip()
    assert(podium.has_medal(0) and not podium.skip_button.visible)
    await frames()
    podium.close()
    await frames()
    view._refresh()
    await frames()
    assert(not is_instance_valid(view.podium), "Only opens by itself once")
    view.replay_button.pressed.emit()
    await frames()
    assert(is_instance_valid(view.podium))
    view.hide()
    await frames()
    assert(view.podium == null)
    view.show()
    await frames()
    assert(view.podium == null, "Returning does not replay it")

    # A new tournament in which the player finishes on the podium.
    view._reset()
    view.event.enter_player()
    view.event.players[view.event.human_id].name = "Ada"
    while view.event.rounds.size() < view.event.total_rounds - 1:
        view.event.prepare_round()
        view.event.finish_round("1–0" if view.event.human_pair().white == view.event.human_id else "0–1")
    view.hide() # the last game is played on the board screen
    view.event.prepare_round()
    assert(view.report_match("1–0" if view.event.human_pair().white == view.event.human_id else "0–1"))
    await frames()
    assert(view.podium == null, "Waits until the standings are on screen")
    view.show()
    await frames()
    podium = view.podium
    assert(is_instance_valid(podium))
    var mine: Array = podium.winners.filter(func(w): return w.you)
    assert(mine.size() == 1 and mine[0].name == "Ada")
    var place: int = podium.winners.find(mine[0])
    assert(view.event.standings()[place].id == view.event.human_id)
    assert(podium.figures[place][0] == Art.texture(career.look, 630, "full"), "The player's own character")
    assert(Profile.open(PATH).tournaments[-1].placement == place + 1)
    assert(Profile.open(PATH).look == career.look)

    main.queue_free()
    await create_timer(0.5).timeout
    DirAccess.remove_absolute(PATH)
    print("Podium tests passed")
    quit()
