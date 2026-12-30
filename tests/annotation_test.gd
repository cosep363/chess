extends SceneTree
func _initialize(): call_deferred("run")
func run():
    var g = load("res://scenes/main.tscn").instantiate()
    root.add_child(g)
    for i in 4: await process_frame
    var a = g.annotations
    a.toggle(Vector2i(6,4), Vector2i(4,4), Color.RED)
    a.toggle(Vector2i(6,3), Vector2i(4,3), Color.RED)
    assert(a.marks.size() == 2)
    a.toggle(Vector2i(4,4), Vector2i(4,4), Color.RED)
    assert(a.marks.size() == 1)
    var pages = g._paginate("word ".repeat(100))
    assert(pages.size() > 1 and pages[0].length() <= 140)
    print("annotation_test PASS")
    quit()
