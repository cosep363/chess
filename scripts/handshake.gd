extends Control
# Lightweight 2D handshake drawn with shapes; no 3D assets.

signal finished
const DURATION := 1.85
const CONTACT := 0.66
const SOUND_PATH := "res://assets/sfx/handshake/"
const CUES := [[CONTACT, "contact"], [0.92, "movement"]]
const LINE := Color("#4a2c22")

var effects_service
var elapsed := 0.0
var done := false
var cue_index := 0
var player: AudioStreamPlayer
var sounds := {}

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    player = AudioStreamPlayer.new()
    add_child(player)
    for cue in CUES:
        sounds[cue[1]] = load(SOUND_PATH + cue[1] + ".wav")

func _process(delta: float) -> void:
    if done: return
    elapsed += delta
    var due := ""
    while cue_index < CUES.size() and elapsed >= CUES[cue_index][0]:
        due = CUES[cue_index][1]
        cue_index += 1
    var allowed: bool = effects_service != null and effects_service.effects_enabled and effects_service.effects_volume > 0
    if not allowed:
        player.stop()
    elif due != "":
        player.stream = sounds[due]
        player.volume_db = linear_to_db(effects_service.effects_volume / 100.0)
        player.play()
    queue_redraw()
    if elapsed >= DURATION: finish()

func _limb(from: Vector2, to: Vector2, width: float, color: Color) -> void:
    for pass_data in [[width + 6.0, LINE], [width, color]]:
        draw_line(from, to, pass_data[1], pass_data[0], true)
        draw_circle(from, pass_data[0] / 2.0, pass_data[1])
        draw_circle(to, pass_data[0] / 2.0, pass_data[1])

func _draw() -> void:
    var fade := 1.0 - smoothstep(1.55, DURATION, elapsed)
    draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72 * smoothstep(0.0, 0.25, elapsed) * fade))
    modulate.a = fade
    var unit := minf(size.x, size.y) / 500.0
    var t := clampf((elapsed - 0.08) / (CONTACT - 0.08), 0.0, 1.0)
    var approach := pow(1.0 - t, 3.0)
    var grip := smoothstep(CONTACT - 0.08, CONTACT + 0.2, elapsed)
    var shake := 0.0
    if elapsed > CONTACT and elapsed < 1.5:
        var beat := (elapsed - CONTACT) / 0.84
        shake = sin(beat * TAU * 2.5) * 22.0 * (1.0 - beat)
    var center := size / 2.0
    var glow := smoothstep(CONTACT, 1.1, elapsed)
    for i in range(10, 0, -1):
        draw_circle(center, (40.0 + i * 16.0) * unit, Color(1.0, 0.76, 0.35, 0.035 * glow))
    var left_skin := Color("#e8b08a")
    var right_skin := Color("#b97a56")
    # Left arm and palm.
    draw_set_transform(center + Vector2(-260 * approach, shake + 30 * approach) * unit, -0.14 * approach, Vector2.ONE * unit)
    _limb(Vector2(-260, 55), Vector2(-120, 15), 82, Color("#6b5547"))
    _limb(Vector2(-105, 12), Vector2(-80, 6), 66, Color("#f4ead8"))
    _limb(Vector2(-70, 4), Vector2(15, 4), 70, left_skin)
    _limb(Vector2(-35, -28), Vector2(25, -38), 26, left_skin)
    # Right hand is drawn on top so its fingers wrap the left palm.
    draw_set_transform(center + Vector2(260 * approach, shake + 30 * approach) * unit, 0.14 * approach, Vector2.ONE * unit)
    _limb(Vector2(260, 55), Vector2(120, 15), 82, Color("#5b3044"))
    _limb(Vector2(105, 12), Vector2(80, 6), 66, Color("#f4ead8"))
    _limb(Vector2(70, 4), Vector2(12, 8), 68, right_skin)
    for f in range(4):
        var knuckle := Vector2(30 - f * 4, -14 + f * 17)
        var open_tip := knuckle + Vector2(-66, -4)
        _limb(knuckle, open_tip.lerp(Vector2(-28 - f * 3, -2 + f * 16), grip), 17, right_skin)
    _limb(Vector2(40, -26), Vector2(-8, -36), 24, right_skin)
    draw_set_transform(Vector2.ZERO)

func _input(event: InputEvent) -> void:
    if (event is InputEventMouseButton or event is InputEventKey or event is InputEventScreenTouch) and event.pressed:
        get_viewport().set_input_as_handled()
        finish()

func finish() -> void:
    if done: return
    done = true
    player.stop()
    finished.emit()
    queue_free()

func cancel() -> void:
    if done: return
    done = true
    player.stop()
    queue_free()
