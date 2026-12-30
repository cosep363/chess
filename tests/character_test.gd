extends SceneTree

const Art = preload("res://scripts/character_art.gd")
const Profile = preload("res://scripts/fifu_profile.gd")
const HomeProfile = preload("res://scripts/home_profile.gd")
const PATH := "user://character_test.cfg"

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    if FileAccess.file_exists(PATH): DirAccess.remove_absolute(PATH)
    # Bad or missing saved values fall back to a valid look.
    assert(Art.complete({}) == Art.DEFAULT)
    var odd := Art.complete({"hair": 99, "skin": -4, "eyewear": "x"})
    assert(odd.hair == Art.HAIR_STYLES.size() - 1 and odd.skin == 0 and odd.eyewear == Art.DEFAULT.eyewear)

    # Every option draws, and changes both the portrait and the full body.
    for part in Art.PARTS:
        for view in ["portrait", "full"]:
            var seen := {}
            for i in range(part[2].size()):
                var look: Dictionary = Art.DEFAULT.duplicate()
                look[part[0]] = i
                var image: Image = Art.texture(look, 210, view).get_image()
                assert(image.get_height() == 210 and not image.is_invisible())
                seen[hash(image.get_data())] = true
            assert(seen.size() == part[2].size(), "%s options must look different (%s)" % [part[0], view])

    var main = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    for i in 3: await process_frame
    main.home_profile = HomeProfile.new()
    main.home_profile.storage_path = "user://character_home_test.cfg"
    main._open_home()
    var home = main.home_screen
    home.career_path = PATH
    home.customize_button.pressed.emit()
    await process_frame
    var editor = home.customize_screen
    editor.cycle("hair", -1)
    assert(editor.look.hair == Art.HAIR_STYLES.size() - 1, "Cycling wraps around")
    editor.close()
    await process_frame
    assert(Profile.open(PATH).look.is_empty(), "Cancel does not save")

    home.customize_button.pressed.emit()
    await process_frame
    editor = home.customize_screen
    editor.cycle("hair", 2)
    editor.cycle("hair_color", 3)
    editor.cycle("eyewear", 1)
    editor.cycle("skin", 3)
    var chosen: Dictionary = editor.look.duplicate()
    editor.save()
    await process_frame
    assert(Profile.open(PATH).look == chosen)
    assert(home.customize_button.icon == Art.texture(chosen, 80))

    # Recording a game keeps the look, and the tournament shows the same character.
    var career = Profile.open(PATH)
    career.record_game({"id": "x", "opponent": 2000, "score": 1.0, "moves": []})
    career.save()
    assert(Profile.open(PATH).look == chosen)
    main._on_mode_selected(2)
    var view = main.tournament_view
    view.profile_path = PATH
    view._play()
    main._return_to_tournament()
    var me: Dictionary = view.event.players[view.event.human_id]
    assert(view._avatar(me) == Art.texture(chosen, 28))
    var other: Dictionary = view.event.players[(view.event.human_id + 1) % 16]
    assert(view._avatar(other) != view._avatar(me))
    view._play()
    main._show_player_card(true)
    await process_frame
    var shown := false
    for node in main.player_card.find_children("*", "TextureRect", true, false):
        if node.texture == Art.texture(chosen, 140): shown = true
    assert(shown, "The player card shows the customized portrait")
    main.queue_free()
    await create_timer(0.5).timeout
    for file in [PATH, "user://character_home_test.cfg"]:
        if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
    print("Character tests passed")
    quit()
