extends SceneTree
const R = preload("res://scripts/player_rating.gd")

func _init() -> void:
    var games := []
    assert(R.add(games, "a", 0, 2000, 1.0) and not R.add(games, "a", 0, 2000, 1.0))
    R.add(games, "b", 0, 2000, 1.0)
    assert(R.status(games, false) .begins_with("PROVISIONAL"))
    R.add(games, "c", 0, 2000, 1.0)
    assert(R.status(games, false).begins_with("PROVISIONAL") and R.status(games, true).begins_with("ESTIMATED"))
    var wins := R.estimate(games)
    assert(wins > 800 and wins < 2000)
    assert(R.status([], false) == "ELO: 800 (starting)")
    assert(R.estimate([{"opponent": 2800, "score": 1.0}]) < 1500)
    R.save_data({"games": games, "serial": 1}, "user://rating_test.cfg")
    assert(R.load_data("user://rating_test.cfg").games.size() == 3)
    print("rating_test PASS")
    quit()
