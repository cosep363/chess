extends TextureRect
# Position follows the pointer immediately. A damped spring drives decoration only.
const MAX_TILT := 0.31
const MAX_OFFSET := 6.0
var decorative := true
var last_point := Vector2.ZERO
var last_ms := 0
var velocity := Vector2.ZERO
var tilt := 0.0
var angular_velocity := 0.0
var offset := Vector2.ZERO
var offset_velocity := Vector2.ZERO
var lift := 1.0
var shadow: Panel
var shadow_style: StyleBoxFlat

func setup(tex: Texture2D, extent: Vector2, point: Vector2, animate: bool) -> void:
    texture = tex
    expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    size = extent
    pivot_offset = extent/2
    position = point-extent/2
    last_point = point
    last_ms = Time.get_ticks_msec()
    decorative = animate
    z_index = 100
    if decorative:
        shadow = Panel.new()
        shadow_style = StyleBoxFlat.new()
        shadow_style.bg_color = Color(0.04,0.025,0.01,0.30)
        shadow_style.set_corner_radius_all(40)
        shadow_style.shadow_color = Color(0,0,0,0.32)
        shadow_style.shadow_size = 8
        shadow_style.shadow_offset = Vector2(2,5)
        shadow.add_theme_stylebox_override("panel",shadow_style)
        shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(shadow)
        shadow.position = extent*Vector2(0.20,0.78)
        shadow.size = extent*Vector2(0.60,0.12)
        shadow.pivot_offset = shadow.size/2

func track(point: Vector2) -> void:
    var now := Time.get_ticks_msec()
    var dt := clampf(float(now-last_ms)/1000.0,0.008,0.08)
    var raw := ((point-last_point)/dt).limit_length(2400)
    velocity = velocity.lerp(raw,1.0-exp(-dt/0.035))
    last_point = point
    last_ms = now
    position = point-size/2 + offset

func _process(delta: float) -> void:
    if not decorative: return
    if Time.get_ticks_msec()-last_ms > 35:
        velocity *= exp(-minf(delta,0.1)/0.055)
        if velocity.length_squared() < 1: velocity = Vector2.ZERO
    _advance(delta)

func _advance(delta: float) -> void:
    var goal := clampf(velocity.x/850.0,-1,1)*MAX_TILT
    var offset_goal := (-velocity/850.0).limit_length(1.0)*MAX_OFFSET
    # Small integration steps keep direction changes stable at uneven frame rates.
    var remaining := minf(delta,0.08)
    while remaining > 0.00001:
        var dt := minf(remaining,1.0/120.0)
        angular_velocity += ((goal-tilt)*185.0 - angular_velocity*18.0)*dt
        angular_velocity = clampf(angular_velocity,-5,5)
        tilt = clampf(tilt+angular_velocity*dt,-0.35,0.35)
        offset_velocity += ((offset_goal-offset)*155.0-offset_velocity*17.0)*dt
        offset = (offset+offset_velocity*dt).limit_length(MAX_OFFSET)
        remaining -= dt
    lift = lerpf(lift,1.20,1.0-exp(-minf(delta,0.08)/0.065))
    rotation = tilt
    scale = Vector2.ONE*lift
    position = last_point-size/2 + offset
    if shadow != null:
        shadow.rotation = -tilt*0.85
        shadow.position = size*Vector2(0.20,0.78) - offset*0.45
