extends SceneTree
const Book = preload("res://scripts/opening_book.gd")
const Flags = preload("res://scripts/country.gd")

func _init() -> void:
    for name in Book.PLAYERS.keys() + ["Rookie", "Vector"]:
        for side in Book.repertoire(name):
            for key in side: assert(Book.LINES.has(key))
        assert(not Book.options(name, []).is_empty())
        assert(not Book.options(name, ["e2e4"]).is_empty() and not Book.options(name, ["d2d4"]).is_empty())
    assert(Book.options("Magnus Carlsen", ["h2h4"]).is_empty())
    for code in Flags.FILES: assert(Flags.flag(code).get_height() == 24)
    assert(Flags.flag("USA").get_width() > Flags.flag("NOR").get_width())
    print("opening_test PASS")
    quit()
