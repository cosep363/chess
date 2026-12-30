extends SceneTree
const Clock = preload("res://scripts/chess_clock.gd")

func _init() -> void:
    var c = Clock.new()
    c.setup("3+2", 0)
    var ok: bool = not c.tick("w", true, 1000) and c.left.w == 179000 and c.left.b == 180000
    c.add_increment("w")
    ok = ok and c.left.w == 181000
    c.tick("b", false, 9000)
    ok = ok and c.left.b == 180000 and c.tick("b", true, 999000) and c.left.b == 0
    c.setup("", 0)
    ok = ok and not c.tick("w", true, 5000)
    print("clock_test ", "PASS" if ok else "FAIL")
    quit(0 if ok else 1)
