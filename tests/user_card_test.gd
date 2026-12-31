extends SceneTree

const Profile = preload("res://scripts/fifu_profile.gd")
const Card = preload("res://scripts/player_card.gd")
const Tournament = preload("res://scripts/tournament.gd")
const PATH := "user://user_card_test.cfg"

func _initialize() -> void:
    call_deferred("run")

func rows(info: Dictionary) -> Dictionary:
    var result := {}
    for row in info.rows: result[row[0]] = row[1]
    return result

func move(grade: String, mine: bool = true) -> Dictionary:
    return {"grade": grade, "mine": mine}

func run() -> void:
    if FileAccess.file_exists(PATH): DirAccess.remove_absolute(PATH)
    assert(Card.ordinal(1) == "1st" and Card.ordinal(2) == "2nd" and Card.ordinal(3) == "3rd")
    assert(Card.ordinal(11) == "11th" and Card.ordinal(13) == "13th" and Card.ordinal(16) == "16th")
    var career = Profile.open("")
    var event = Tournament.new()

    # With nothing recorded, nothing is made up.
    var info := Card.info_for_user(career, event, "Ada")
    assert(info.name == "Ada" and info.rating == "FIFU 800" and info.elo_line == "Elo 800 · Starting")
    assert(info.style == "No title yet" and info.standing == "Not entered in this tournament")
    for label in ["Win rate", "Best finish", "Sound moves", "Brilliant", "Blunders / game"]:
        assert(rows(info)[label] == "—")

    career.record_game({"id": "old", "opponent": 2000, "score": 1.0})
    career.record_game({"id": "a", "opponent": 2000, "score": 0.0,
        "moves": [move("Best"), move("Blunder"), move("Brilliant"), move("Book"), move("Blunder", false)]})
    career.record_game({"id": "b", "opponent": 2000, "score": 0.5, "moves": [move("Good"), move("Mistake")]})
    info = Card.info_for_user(career, event, "Ada")
    var shown := rows(info)
    assert(shown["Games"] == "3" and shown["W · D · L"] == "1 · 1 · 1" and shown["Win rate"] == "33%")
    assert(shown["Sound moves"] == "67%" and shown["Brilliant"] == "1" and shown["Blunders / game"] == "0.5")
    assert("2 of 3" in info.note)
    assert(info.rating == "FIFU %d" % career.rating() and info.elo == career.rating())
    assert(info.elo_line.ends_with("Provisional"))

    career.record_tournament({"placement": 3})
    assert(career.title() == "FIFU Podium Finisher")
    career.serial += 1
    career.record_tournament({"placement": 1})
    assert(career.title() == "FIFU Champion" and career.best_placement() == 1)

    event.enter_player()
    for i in range(event.total_rounds):
        event.prepare_round()
        event.finish_round("1–0")
        info = Card.info_for_user(career, event, "Ada")
        assert(info.standing.ends_with("after round %d" % (i + 1)) or info.standing.begins_with("Finished"))
    assert(info.standing.begins_with("Finished"))

    # Both ways of opening the card show the saved numbers.
    career.path = PATH
    career.save()
    var main = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    for i in 3: await process_frame
    main._on_mode_selected(2)
    var view = main.tournament_view
    view.profile_path = PATH
    view.player_name = "Ada"
    for button in view.find_children("*", "Button", true, false):
        if button.text == "My player card": button.pressed.emit()
    await process_frame
    var grids: Array = view.find_children("CareerStats", "GridContainer", true, false)
    assert(grids.size() == 1 and grids[0].get_child(1).text == "3")
    view._play()
    main._show_player_card(true)
    await process_frame
    assert(main.player_card.find_children("CareerStats", "GridContainer", true, false).size() == 1)
    main.player_card.close()
    main.queue_free()
    await create_timer(0.5).timeout
    DirAccess.remove_absolute(PATH)
    print("User card tests passed")
    quit()
