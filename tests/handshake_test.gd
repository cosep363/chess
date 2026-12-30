extends SceneTree
const Handshake = preload("res://scripts/handshake.gd")
class Effects:
    var effects_enabled := true
    var effects_volume := 50.0

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    var effects := Effects.new()
    var scene := Handshake.new()
    scene.effects_service = effects
    root.add_child(scene)
    scene.set_process(false)
    var completions := [0]
    scene.finished.connect(func(): completions[0] += 1)
    scene._process(0.50)
    assert(scene.cue_index == 0)
    scene._process(0.20)
    assert(scene.cue_index == 1 and scene.player.stream == scene.sounds.contact)
    effects.effects_volume = 25
    scene._process(0.30)
    assert(scene.cue_index == 2 and is_equal_approx(scene.player.volume_db,linear_to_db(0.25)))
    effects.effects_enabled = false
    scene._process(0.01)
    assert(not scene.player.playing)
    effects.effects_enabled = true
    scene.finish()
    scene.finish()
    assert(completions[0] == 1 and not scene.player.playing)
    await process_frame
    var canceled := Handshake.new()
    canceled.effects_service = effects
    root.add_child(canceled)
    canceled.set_process(false)
    canceled.finished.connect(func(): completions[0] += 1)
    canceled._process(0.70)
    canceled.cancel()
    assert(not canceled.player.playing and completions[0] == 1)
    await process_frame
    await create_timer(0.4).timeout
    print("Handshake timing, effects and cancellation tests passed")
    quit()
