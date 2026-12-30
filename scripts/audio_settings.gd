extends Window

var service
var box: VBoxContainer
var message: Label
var source: OptionButton
var url_edit: LineEdit
var provider_row: VBoxContainer

func _ready() -> void:
    title = "Audio and board settings"
    size = Vector2i(600, 720)
    min_size = Vector2i(520, 420)
    unresizable = true
    transient = true
    exclusive = true
    close_requested.connect(queue_free)
    preload("res://scripts/ui_surfaces.gd").window_surface(self)
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    add_child(scroll)
    if get_parent() is Control: scroll.theme = get_parent().theme
    var margin := MarginContainer.new()
    margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
    for edge in ["margin_left","margin_right","margin_top","margin_bottom"]:
        margin.add_theme_constant_override(edge, 18)
    scroll.add_child(margin)
    box = VBoxContainer.new()
    box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    box.add_theme_constant_override("separation", 10)
    margin.add_child(box)
    _heading("Coach voice")
    _check("Enable voice", service.voice_enabled, func(v): service.set_voice_enabled(v))
    _slider("Voice volume", "voice_volume", service.voice_volume)
    var frequency := OptionButton.new()
    for name_ in service.FREQUENCIES: frequency.add_item(name_)
    frequency.select(service.frequency)
    frequency.item_selected.connect(func(i):
        service.frequency = i
        if i == 3: service.stop_speech()
        service.save_preferences()
    )
    box.add_child(_label("Commentary frequency"))
    box.add_child(frequency)
    _check("Reveal alternatives in automatic hints", service.hints_enabled, func(v):
        service.hints_enabled = v
        service.save_preferences()
    )
    if service.voices.is_empty():
        box.add_child(_label("No English system voice was detected. Text feedback remains available."))
    if not service.voices.is_empty():
        var picker := OptionButton.new()
        picker.add_item("Automatic · coach profile")
        for voice in service.voices: picker.add_item(voice)
        picker.select(service.voices.find(service.voice_id) + 1 if service.voice_id in service.voices else 0)
        picker.item_selected.connect(func(i):
            service.stop_speech()
            service.voice_id = "" if i == 0 else service.voices[i - 1]
            service.save_preferences()
        )
        box.add_child(_label("System voice"))
        box.add_child(picker)
    _heading("Board")
    for setting in [["Move animations", "move_animations"], ["Drag animations", "drag_animations"],
        ["Live rating badges", "live_badges"], ["Legal move indicators", "legal_indicators"],
        ["Reduced motion", "reduced_motion"]]:
        var property: String = setting[1]
        _check(setting[0], service.get(property), func(v):
            service.set(property, v)
            service.save_preferences()
        )
    _heading("Chess sounds")
    _check("Enable piece sounds", service.effects_enabled, func(v): service.set_effects_enabled(v))
    _slider("Effects volume", "effects_volume", service.effects_volume)
    _heading("In-game music")
    box.add_child(_label("Use the player below the board to choose a bundled playlist or your own audio. Playback starts only when you enable it."))
    var files := Button.new()
    files.text = "Choose local tracks…"
    files.pressed.connect(_choose_files)
    box.add_child(files)
    _slider("Music volume", "music_volume", service.music_volume)
    _check("Mute music", service.music_muted, func(v): service.set_music_muted(v))
    _check("Lower music during speech", service.duck_enabled, func(v):
        service.duck_enabled = v
        service.save_preferences()
    )
    _heading("Provider availability")
    box.add_child(_label("YouTube requires a visible embedded player and permitted videos. This Godot desktop build has no embedded browser."))
    box.add_child(_label("Spotify Web Playback SDK requires a supported browser, authorization and Premium eligibility. This build does not connect Spotify accounts."))
    box.add_child(_label("Use the bundled original tracks or audio files you have permission to play. No external website is opened."))
    message = _label("")
    box.add_child(message)
    service.notice.connect(_notice)
    var close := Button.new()
    close.text = "Done"
    close.pressed.connect(queue_free)
    box.add_child(close)
    close.grab_focus()

func _label(text: String) -> Label:
    var l := Label.new()
    l.text = text
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return l

func _heading(text: String) -> void:
    box.add_child(HSeparator.new())
    var l := _label(text)
    l.add_theme_font_size_override("font_size", 20)
    box.add_child(l)

func _check(text: String, value: bool, callback: Callable) -> void:
    var button := CheckButton.new()
    button.text = text
    button.button_pressed = value
    button.toggled.connect(callback)
    box.add_child(button)

func _slider(text: String, property: String, value: float) -> void:
    var label := _label(text + " · " + str(roundi(value)) + "%")
    box.add_child(label)
    var slider := HSlider.new()
    slider.min_value = 0
    slider.max_value = 100
    slider.step = 1
    slider.value = value
    slider.value_changed.connect(func(v):
        label.text = text + " · " + str(roundi(v)) + "%"
        if property == "music_volume":
            service.set_music_volume(v)
        else:
            service.set(property, v)
            service.save_preferences()
    )
    box.add_child(slider)

func _choose_files() -> void:
    var dialog := FileDialog.new()
    dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILES
    dialog.access = FileDialog.ACCESS_FILESYSTEM
    dialog.filters = PackedStringArray(["*.mp3, *.ogg, *.wav ; Audio files"])
    dialog.files_selected.connect(func(files): service.set_files(files))
    dialog.files_selected.connect(func(_files): message.text = service.music_status)
    dialog.canceled.connect(dialog.queue_free)
    dialog.files_selected.connect(func(_files): dialog.queue_free())
    add_child(dialog)
    dialog.popup_centered_ratio(0.8)

func _notice(text: String) -> void:
    message.text = text
