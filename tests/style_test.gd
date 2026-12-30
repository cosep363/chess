extends SceneTree
const Style = preload("res://scripts/play_style.gd")

func _init() -> void:
    var quiet := {"move":{"id":1},"score":20,"check":false,"capture":0,"development":false,"central":false,"piece":"p","exposed":false,"offer":false}
    var sharp := quiet.duplicate()
    sharp.merge({"move":{"id":2},"score":12,"check":true}, true)
    assert(Style.pick("Alireza Firouzja", 2700, [quiet, sharp], quiet.move) == sharp.move)
    assert(Style.pick("Wesley So", 2700, [quiet, sharp], quiet.move) == quiet.move)
    sharp.score = -200
    assert(Style.pick("Alireza Firouzja", 1000, [quiet, sharp], quiet.move) == quiet.move)
    print("style_test PASS")
    quit()
