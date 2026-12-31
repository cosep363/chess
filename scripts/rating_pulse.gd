extends Control
# Two rings that spread once from a move rating badge and fade out, then free themselves.
# The board is rebuilt on every refresh, so this follows the current badge for its move
# instead of being a child of it.

const DURATION := 0.42 # each ring
const OFFSET := 0.07   # the second ring starts this much later
const REACH := [1.75, 1.45] # final size of each ring, relative to the badge

var game
var ply := 0
var color := Color.WHITE
var radius := 12.0
var elapsed := 0.0
var placed := false

func _init() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    z_index = 20
    visible = false

func _process(delta: float) -> void:
    var badge = game.badge_button
    if not is_instance_valid(badge) or not badge.is_inside_tree() or int(badge.get_meta("ply", -1)) != ply:
        queue_free()
        return
    # The new board is only laid out after the first frame.
    if not placed:
        placed = true
        return
    global_position = badge.get_global_transform() * (badge.size / 2.0)
    radius = badge.size.x / 2.0
    visible = badge.is_visible_in_tree()
    elapsed += delta
    if elapsed >= DURATION + OFFSET:
        queue_free()
        return
    queue_redraw()

# Progress of ring 0 or 1 from 0 to 1; negative before it has started.
func progress(ring: int) -> float:
    return minf(1.0, (elapsed - OFFSET * ring) / DURATION)

func ring_radius(ring: int) -> float:
    var eased := 1.0 - pow(1.0 - maxf(0.0, progress(ring)), 2.0)
    return radius * lerpf(1.08, REACH[ring], eased)

func ring_alpha(ring: int) -> float:
    var t := progress(ring)
    return 0.0 if t < 0.0 else 1.0 - t * t

func _draw() -> void:
    for ring in 2:
        if ring_alpha(ring) > 0.0:
            draw_arc(Vector2.ZERO, ring_radius(ring), 0, TAU, 48, Color(color, ring_alpha(ring)), 2.5 - ring * 0.5, true)
