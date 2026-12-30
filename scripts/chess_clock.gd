extends RefCounted
# Authoritative clock state; time comes from a monotonic timestamp, not frame deltas.

const CONTROLS := ["", "1+0", "3+0", "3+2", "5+0", "5+3", "10+0", "10+5", "15+0", "15+10", "30+0", "60+0"]

var left := {}
var increment := 0
var last := 0

func setup(control: String, now: int = Time.get_ticks_msec()) -> void:
    left = {}
    increment = 0
    last = now
    if control.is_empty(): return
    var parts := control.split("+")
    left = {"w": int(parts[0]) * 60000, "b": int(parts[0]) * 60000}
    increment = int(parts[1]) * 1000

func enabled() -> bool:
    return not left.is_empty()

# Returns true when the side to move has no time left.
func tick(color: String, running: bool, now: int = Time.get_ticks_msec()) -> bool:
    var elapsed := now - last
    last = now
    if not enabled() or not running: return false
    left[color] = maxi(0, left[color] - elapsed)
    return left[color] == 0

func add_increment(color: String) -> void:
    if enabled() and left[color] > 0: left[color] += increment

func state() -> Dictionary:
    return {"left": left.duplicate(), "increment": increment}

func restore(saved: Dictionary) -> void:
    if saved.is_empty(): return
    left = saved.left.duplicate()
    increment = saved.increment
    last = Time.get_ticks_msec()

func text(color: String) -> String:
    var ms: int = left[color]
    if ms < 10000: return "0:%04.1f" % (floorf(ms / 100.0) / 10.0)
    var seconds := int(ceil(ms / 1000.0))
    return "%d:%02d" % [seconds / 60, seconds % 60]
