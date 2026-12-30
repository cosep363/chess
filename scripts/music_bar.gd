extends VBoxContainer

signal settings_requested
signal appearance_requested
signal layout_changed
const Library = preload("res://scripts/music_library.gd")
var service
var main_row: BoxContainer
var transport_row: HFlowContainer
var tools_row: HBoxContainer
var compact_tools: HBoxContainer
var metadata: HBoxContainer
var art: TextureRect
var title_label: Label
var artist_label: Label
var toggle: CheckButton
var play: Button
var previous: Button
var next: Button
var mute: Button
var volume: HSlider
var expand_button: Button
var extras: VBoxContainer
var playlist: OptionButton
var tracks: OptionButton
var seek: HSlider
var extra_volume: HSlider
var progress: ProgressBar
var time_label: Label
var expanded := false
var compact := false
var medium := false
var layout_initialized := false
var updating := false
var dragging_seek := false
var tick := 0.0
var track_signature := ""

func _ready() -> void:
    add_theme_constant_override("separation", 5)
    main_row = BoxContainer.new()
    main_row.add_theme_constant_override("separation", 8)
    add_child(main_row)
    metadata = HBoxContainer.new()
    metadata.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    main_row.add_child(metadata)
    art = TextureRect.new()
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    art.custom_minimum_size = Vector2(38,38)
    metadata.add_child(art)
    var text_box := VBoxContainer.new()
    text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    text_box.add_theme_constant_override("separation", 0)
    metadata.add_child(text_box)
    title_label = Label.new()
    title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    title_label.clip_text = true
    text_box.add_child(title_label)
    artist_label = Label.new()
    artist_label.add_theme_font_size_override("font_size", 12)
    artist_label.modulate = Color("#b8c7d0")
    artist_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    artist_label.clip_text = true
    text_box.add_child(artist_label)
    progress = ProgressBar.new()
    progress.show_percentage = false
    progress.custom_minimum_size.y = 3
    progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
    text_box.add_child(progress)
    transport_row = HFlowContainer.new()
    transport_row.add_theme_constant_override("h_separation", 5)
    transport_row.add_theme_constant_override("v_separation", 3)
    main_row.add_child(transport_row)
    toggle = CheckButton.new()
    toggle.text = "Music"
    toggle.tooltip_text = "Enable or disable music"
    toggle.toggled.connect(service.set_music_enabled)
    transport_row.add_child(toggle)
    previous = _button("Prev", "Previous track", service.previous_track)
    play = _button("Play", "Play or pause music", func(): service.play_pause())
    next = _button("Next", "Next track", service.next_track)
    mute = _button("Mute", "Mute or unmute music", func(): service.set_music_muted(not service.music_muted))
    for button in [previous,play,next,mute]: transport_row.add_child(button)
    volume = HSlider.new()
    volume.custom_minimum_size.x = 85
    volume.tooltip_text = "Music volume"
    volume.value_changed.connect(service.set_music_volume)
    transport_row.add_child(volume)
    expand_button = _button("More", "Expand music player", func():
        expanded = not expanded
        extras.visible = expanded
        if compact or medium: volume.visible = expanded
        expand_button.text = "Less" if expanded else "More"
        expand_button.tooltip_text = "Collapse music player" if expanded else "Expand music player"
        layout_changed.emit()
    )
    transport_row.add_child(expand_button)
    tools_row = HBoxContainer.new()
    tools_row.add_theme_constant_override("separation", 5)
    main_row.add_child(tools_row)
    tools_row.add_child(_button("Board", "Board and gameplay settings", func(): appearance_requested.emit()))
    tools_row.add_child(_button("Audio", "Audio settings and local files", func(): settings_requested.emit()))
    for tool in tools_row.get_children(): tool.visible = false
    compact_tools = HBoxContainer.new()
    add_child(compact_tools)
    extras = VBoxContainer.new()
    extras.visible = false
    add_child(extras)
    var selectors := HBoxContainer.new()
    extras.add_child(selectors)
    var list_label := Label.new()
    list_label.text = "Playlist"
    selectors.add_child(list_label)
    playlist = OptionButton.new()
    for name_ in Library.PLAYLISTS: playlist.add_item(name_)
    playlist.item_selected.connect(service.set_playlist)
    selectors.add_child(playlist)
    tracks = OptionButton.new()
    tracks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tracks.tooltip_text = "Select a track"
    tracks.item_selected.connect(service.select_track)
    selectors.add_child(tracks)
    var timeline := HBoxContainer.new()
    extras.add_child(timeline)
    seek = HSlider.new()
    seek.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    seek.step = 0.1
    seek.tooltip_text = "Seek within the current track"
    seek.drag_started.connect(func(): dragging_seek = true)
    seek.drag_ended.connect(func(_changed):
        dragging_seek = false
        service.seek_music(seek.value)
    )
    seek.value_changed.connect(func(v):
        if not updating and not dragging_seek: service.seek_music(v)
    )
    timeline.add_child(seek)
    time_label = Label.new()
    timeline.add_child(time_label)
    extra_volume = volume
    service.music_changed.connect(refresh)
    service.notice.connect(_notice)
    resized.connect(_adapt)
    _adapt()
    refresh()

func _button(text: String, tip: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.tooltip_text = tip
    button.pressed.connect(action)
    return button

func _adapt() -> void:
    if main_row == null or tools_row == null: return
    var width := get_viewport_rect().size.x
    var small := width < 760
    var mid := width >= 760 and width < 950
    if layout_initialized and small == compact and mid == medium: return
    layout_initialized = true
    compact = small
    medium = mid
    main_row.vertical = small
    transport_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL if small else Control.SIZE_SHRINK_END
    transport_row.custom_minimum_size.x = 0 if small else (430 if mid else 525)
    var destination: Control = metadata if small else main_row
    if tools_row.get_parent() != destination: tools_row.reparent(destination, false)
    compact_tools.visible = false
    var timeline: Control = extras.get_child(1)
    var volume_parent: Control = timeline if small or mid else transport_row
    if volume.get_parent() != volume_parent: volume.reparent(volume_parent, false)
    volume.custom_minimum_size.x = 55 if small else 85
    volume.visible = not (small or mid) or expanded
    art.custom_minimum_size = Vector2(28,28) if small else Vector2(38,38)

func refresh() -> void:
    if play == null: return
    updating = true
    toggle.set_pressed_no_signal(service.music_enabled)
    play.text = "Pause" if service.transport == "playing" else ("Loading" if service.transport == "loading" else "Play")
    play.disabled = service.transport == "loading"
    mute.text = "Unmute" if service.music_muted else "Mute"
    volume.set_value_no_signal(service.music_volume)

    title_label.text = str(service.track_metadata.get("title", "Music"))
    artist_label.text = str(service.track_metadata.get("artist", "Local library"))
    if service.transport == "error": artist_label.text = service.music_status
    art.texture = service.current_cover
    playlist.select(service.playlist_index)
    if service.paths.is_empty(): playlist.set_item_disabled(2, true)
    else: playlist.set_item_disabled(2, false)
    var signature := str(service.playlist_index) + ":" + str(service.paths)
    if signature != track_signature:
        track_signature = signature
        tracks.clear()
        for item in service.playlist_tracks(): tracks.add_item(str(item.title))
    if tracks.item_count > 0: tracks.select(service.track_index)
    _update_progress()
    updating = false

func _process(delta: float) -> void:
    tick += delta
    if tick >= 0.2:
        tick = 0
        _update_progress()

func _update_progress() -> void:
    if seek == null: return
    var length: float = service.music_length()
    var pos: float = service.music_position()
    var was_updating := updating
    updating = true
    seek.max_value = maxf(0.1,length)
    seek.editable = length > 0
    if not dragging_seek: seek.set_value_no_signal(pos)
    progress.max_value = maxf(1,length)
    progress.set_value_no_signal(pos)
    time_label.text = "%d:%02d / %d:%02d" % [int(pos)/60,int(pos)%60,int(length)/60,int(length)%60]
    updating = was_updating

func _notice(text: String) -> void:
    artist_label.text = text
