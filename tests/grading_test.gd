extends SceneTree
const Rating = preload("res://scripts/move_rating.gd")

func _init() -> void:
    var ranked := [{"move":1,"score":100}, {"move":2,"score":90}]
    for pair in [[90,"Excellent"], [50,"Good"], [-20,"Inaccuracy"], [-150,"Mistake"]]:
        assert(Rating.classify({"move":2,"score":pair[0]}, ranked) == pair[1], pair[1])
    assert(Rating.classify({"move":2,"score":-400,"reply_capture":true}, ranked) == "Blunder")
    assert(Rating.classify({"move":1,"score":100}, ranked, true) == "Book")
    assert(Rating.book_icon().get_width() == 18)
    print("grading_test PASS")
    quit()
