extends Node

signal music_changed
signal changed
signal notice(text: String)

const PREFS := "user://coach_settings.cfg"
const SOURCES := ["Local files", "YouTube · external", "Spotify · external"]
const EFFECTS := ["select", "move", "capture", "castle", "promotion", "check", "finish"]
const FREQUENCIES := ["Minimal", "Balanced", "Frequent", "Off"]
const DEFAULT_URLS := ["", "https://www.youtube.com/", "https://open.spotify.com/"]

var prefs_path := PREFS
var premoves_enabled := true
var show_evaluation := true
var hide_competitive_eval := true
var show_captures := true
var show_material := true
var board_theme := 0
var piece_style := 0
var handshake_enabled := true
var move_animations := true
var drag_animations := true
var live_badges := true
var legal_indicators := true
var reduced_motion := false
var voice_id := ""
var voice_enabled := true
var voice_volume := 65.0
var frequency := 1
var hints_enabled := false
var effects_enabled := true
var effects_volume := 55.0
var music_enabled := false
var music_volume := 35.0
var music_muted := false
var music_source := 0
var playlist_index := 0
var transport := "stopped"
var track_metadata: Dictionary = {}
var current_cover: Texture2D
var music_worker := Thread.new()
var load_token := 0
var pending_file: Dictionary = {}
var worker_token := -1
var worker_play := false
var volume_save_delay := 0.0
const Catalog = preload("res://scripts/experience_catalog.gd")
const Library = preload("res://scripts/music_library.gd")
var duck_enabled := true
var paths := PackedStringArray()
var urls := PackedStringArray(DEFAULT_URLS)
var track_index := 0
var voices := PackedStringArray()
var music: AudioStreamPlayer
var effects: Array[AudioStreamPlayer] = []
var effect_streams := {}
var effect_counter := 0
var speech_grace := 0.0
var duck_level := 1.0
var loaded_path := ""
var music_status := "Choose local audio in Audio settings."

func _ready() -> void:
    if DisplayServer.get_name() != "headless":
        voices = DisplayServer.tts_get_voices_for_language("en")
        voices.sort()
    load_preferences()
    # Playback always requires a fresh user action after launch.
    music_enabled = false
    music = AudioStreamPlayer.new()
    add_child(music)
    music.finished.connect(_track_finished)
    for i in range(4):
        var player := AudioStreamPlayer.new()
        add_child(player)
        effects.append(player)
    for kind in EFFECTS:
        var variants: Array = []
        for i in range(3):
            var stream = load("res://assets/sfx/" + kind + "_" + str(i) + ".wav")
            if stream != null: variants.append(stream)
        effect_streams[kind] = variants
    _apply_music_volume()
    # Saved preferences never start playback without a fresh user action.

func load_preferences() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(prefs_path) != OK: return
    premoves_enabled = bool(cfg.get_value("gameplay", "premoves", true))
    show_evaluation = bool(cfg.get_value("gameplay", "evaluation", true))
    hide_competitive_eval = bool(cfg.get_value("gameplay", "hide_tournament_eval", true))
    show_captures = bool(cfg.get_value("gameplay", "captures", true))
    show_material = bool(cfg.get_value("gameplay", "material", true))
    board_theme = clampi(int(cfg.get_value("board", "theme", 0)), 0, 9)
    piece_style = clampi(int(cfg.get_value("board", "pieces", 0)), 0, 5)
    handshake_enabled = bool(cfg.get_value("board", "handshake", true))
    move_animations = bool(cfg.get_value("board", "moves", true))
    drag_animations = bool(cfg.get_value("board", "drag", true))
    live_badges = bool(cfg.get_value("board", "badges", true))
    legal_indicators = bool(cfg.get_value("board", "legal", true))
    reduced_motion = bool(cfg.get_value("board", "reduced_motion", false))
    voice_id = str(cfg.get_value("audio", "voice_id", ""))
    voice_enabled = bool(cfg.get_value("audio", "voice", true))
    voice_volume = float(cfg.get_value("audio", "voice_volume", 65))
    frequency = clampi(int(cfg.get_value("audio", "frequency", 1)), 0, 3)
    hints_enabled = bool(cfg.get_value("audio", "instructional_hints", false))
    effects_enabled = bool(cfg.get_value("audio", "effects", true))
    effects_volume = float(cfg.get_value("audio", "effects_volume", 55))
    music_enabled = bool(cfg.get_value("audio", "music", false))
    music_volume = float(cfg.get_value("audio", "music_volume", 35))
    music_muted = bool(cfg.get_value("audio", "music_muted", false))
    music_source = 0
    duck_enabled = bool(cfg.get_value("audio", "duck", true))
    paths = PackedStringArray(cfg.get_value("music", "paths", []))
    urls = PackedStringArray(cfg.get_value("music", "urls", DEFAULT_URLS))
    if urls.size() != 3: urls = PackedStringArray(DEFAULT_URLS)
    playlist_index = clampi(int(cfg.get_value("music", "playlist", 2 if not paths.is_empty() else 0)), 0, 2)
    if playlist_index == 2 and paths.is_empty(): playlist_index = 0
    track_index = clampi(int(cfg.get_value("music", "index", 0)), 0, maxi(0, playlist_tracks().size()-1))
    _set_metadata(selected_track())

func save_preferences() -> void:
    var cfg := ConfigFile.new()
    for pair in [["voice", voice_enabled], ["voice_volume", voice_volume], ["frequency", frequency],
        ["instructional_hints", hints_enabled], ["effects", effects_enabled], ["effects_volume", effects_volume],
        ["music", music_enabled], ["music_volume", music_volume], ["music_muted", music_muted], ["source", music_source], ["duck", duck_enabled]]:
        cfg.set_value("audio", pair[0], pair[1])
    for pair in [["moves", move_animations], ["drag", drag_animations], ["badges", live_badges],
        ["legal", legal_indicators], ["reduced_motion", reduced_motion]]:
        cfg.set_value("board", pair[0], pair[1])
    for pair in [["premoves", premoves_enabled], ["evaluation", show_evaluation],
        ["hide_tournament_eval", hide_competitive_eval], ["captures", show_captures], ["material", show_material]]:
        cfg.set_value("gameplay", pair[0], pair[1])
    cfg.set_value("board", "theme", board_theme)
    cfg.set_value("board", "pieces", piece_style)
    cfg.set_value("board", "handshake", handshake_enabled)
    cfg.set_value("audio", "voice_id", voice_id)
    cfg.set_value("music", "paths", paths)
    cfg.set_value("music", "urls", urls)
    cfg.set_value("music", "index", track_index)
    cfg.set_value("music", "playlist", playlist_index)
    if cfg.save(prefs_path) != OK: notice.emit("Could not save audio preferences.")
    changed.emit()
    music_changed.emit()

func speech_active() -> bool:
    return not voices.is_empty() and (speech_grace > 0 or DisplayServer.tts_is_speaking())

static func effect_for(move: Dictionary, check: bool, finished: bool, capture: bool) -> String:
    if finished: return "finish"
    if move.promotion != "": return "promotion"
    if move.castle: return "castle"
    if check: return "check"
    if capture: return "capture"
    return "move"

static func duck_target(enabled: bool, speaking: bool) -> float:
    return 0.28 if enabled and speaking else 1.0

func _process(delta: float) -> void:
    if music_worker.is_started() and not music_worker.is_alive():
        var loaded: Dictionary = music_worker.wait_to_finish()
        if worker_token == load_token: _finish_load(loaded, worker_play)
        _start_file_worker()
    if volume_save_delay > 0:
        volume_save_delay -= delta
        if volume_save_delay <= 0: save_preferences()
    speech_grace = maxf(0, speech_grace - delta)
    var target := duck_target(duck_enabled, speech_active())
    var next := move_toward(duck_level, target, delta * (2.8 if target < duck_level else 0.85))
    if not is_equal_approx(next, duck_level):
        duck_level = next
        _apply_music_volume()

func _apply_music_volume() -> void:
    if music == null: return
    var linear := 0.0 if music_muted else clampf(music_volume / 100.0 * duck_level, 0.0, 1.0)
    music.volume_db = -80.0 if linear <= 0 else linear_to_db(linear)

func set_voice_enabled(enabled: bool) -> void:
    voice_enabled = enabled
    if not enabled: stop_speech()
    save_preferences()

func set_effects_enabled(enabled: bool) -> void:
    effects_enabled = enabled
    if not enabled:
        for player in effects: player.stop()
    save_preferences()

func stop_speech() -> void:
    if not voices.is_empty(): DisplayServer.tts_stop()
    speech_grace = 0

func speak(text: String, profile: int = 0, _manual: bool = false) -> bool:
    if not voice_enabled or voices.is_empty(): return false
    var index := clampi(profile,0,Catalog.TEACHER_META.size()-1)
    var meta: Dictionary = Catalog.TEACHER_META[index]
    var voice: String = voice_id if voice_id in voices else voices[index % voices.size()]
    # A single system utterance replaces any previous one.
    DisplayServer.tts_speak(ChessSpeech.normalize(text), voice, roundi(voice_volume),
        float(meta.pitch), float(meta.rate), 0, true)
    speech_grace = 1.0
    return true

const ChessSpeech = preload("res://scripts/chess_speech.gd")

func play_effect(kind: String) -> void:
    if not effects_enabled or effects_volume <= 0 or effects.is_empty(): return
    var variants: Array = effect_streams.get(kind, [])
    if variants.is_empty(): return
    var player: AudioStreamPlayer = effects[effect_counter % effects.size()]
    player.stream = variants[effect_counter % variants.size()]
    effect_counter += 1
    player.volume_db = linear_to_db(clampf(effects_volume / 100.0, 0.001, 1.0))
    player.play()

func set_source(source: int) -> void:
    if source != 0: notice.emit("Provider playback is unavailable in this desktop build. Choose an in-game playlist.")

# Retained for reading older preferences and validating legacy links.
func valid_provider_url(source: int, url: String) -> bool:
    if not url.begins_with("https://"): return false
    var host := url.get_slice("/", 2).to_lower()
    if source == 1: return host in ["youtube.com", "www.youtube.com", "music.youtube.com", "youtu.be"]
    if source == 2: return host == "open.spotify.com"
    return false

func open_provider() -> void:
    notice.emit("External playback is disabled. Select an in-game playlist.")

func playlist_tracks() -> Array:
    return Library.tracks(playlist_index, paths)

func selected_track() -> Dictionary:
    var tracks := playlist_tracks()
    return tracks[track_index] if track_index >= 0 and track_index < tracks.size() else {}

func _set_metadata(track: Dictionary) -> void:
    track_metadata = track.duplicate()
    current_cover = Library.cover(track_metadata)
    music_status = str(track.get("title", "No track selected"))

func set_playlist(index: int) -> void:
    if index < 0 or index >= Library.PLAYLISTS.size(): return
    if index == 2 and paths.is_empty():
        notice.emit("Add local audio files first.")
        return
    if index == playlist_index: return
    playlist_index = index
    track_index = 0
    _change_track()
    save_preferences()

func select_track(index: int) -> void:
    if index < 0 or index >= playlist_tracks().size() or index == track_index: return
    track_index = index
    _change_track()
    save_preferences()

func _change_track() -> void:
    var continue_playing := music_enabled and transport == "playing"
    var stay_paused := music_enabled and transport == "paused"
    _stop_transport()
    _set_metadata(selected_track())
    if continue_playing or stay_paused:
        _load_selected(continue_playing)
    else:
        transport = "stopped"
    music_changed.emit()

func _stop_transport() -> void:
    load_token += 1
    pending_file = {}
    if music != null:
        music.stop()
        music.stream = null
    transport = "stopped"

func set_music_enabled(enabled: bool) -> void:
    if enabled == music_enabled: return
    music_enabled = enabled
    if enabled:
        _load_selected(true)
    else:
        _stop_transport()
    save_preferences()

func play_pause(force_play: bool = false) -> void:
    if transport == "loading": return
    if transport == "playing" and not force_play:
        paused_position = music.get_playback_position()
        music.stream_paused = true
        transport = "paused"
    elif transport == "paused" and music.stream != null:
        music_enabled = true
        if music.playing: music.stream_paused = false
        else: music.play(paused_position)
        transport = "playing" if music.playing else "error"
    elif transport != "playing":
        music_enabled = true
        _load_selected(true)
    save_preferences()

var paused_position := 0.0

func _load_selected(play_now: bool) -> void:
    var track := selected_track()
    if track.is_empty():
        _fail("No tracks in this playlist.")
        return
    _stop_transport()
    _set_metadata(track)
    var path: String = track.path
    transport = "loading"
    paused_position = 0
    if path.begins_with("res://"):
        var stream = load(path)
        if stream is AudioStream: _finish_load({"stream":stream}, play_now)
        else: _fail("Bundled audio could not be loaded.")
    else:
        pending_file = {"path":path,"token":load_token,"play":play_now}
        _start_file_worker()
    music_changed.emit()

func _start_file_worker() -> void:
    if music_worker.is_started() or pending_file.is_empty(): return
    var job := pending_file
    pending_file = {}
    worker_token = job.token
    worker_play = job.play
    if music_worker.start(Library.load_file.bind(job.path)) != OK:
        _fail("Could not start audio loading.")

func _finish_load(result: Dictionary, play_now: bool) -> void:
    if result.has("error") or not result.get("stream") is AudioStream:
        _fail(str(result.get("error", "Audio could not be loaded.")))
        return
    music.stream = result.stream
    var metadata := selected_track()
    for key in ["title","artist","cover_bytes","cover_mime"]:
        if result.has(key): metadata[key] = result[key]
    _set_metadata(metadata)
    if play_now and music_enabled:
        music.play()
        transport = "playing" if music.playing else "error"
        if transport == "error": _fail("Audio playback could not start.")
    else:
        transport = "paused"
    music_changed.emit()

func _fail(message: String) -> void:
    transport = "error"
    music_enabled = false
    music_status = message
    notice.emit(message)
    music_changed.emit()

func set_files(files: PackedStringArray) -> void:
    _stop_transport()
    paths = files
    playlist_index = 2 if not paths.is_empty() else 0
    track_index = 0
    music_enabled = false
    _set_metadata(selected_track())
    save_preferences()

func next_track() -> void:
    _step_track(1)

func previous_track() -> void:
    if music != null and transport == "playing" and music.get_playback_position() > 3:
        seek_music(0)
    else:
        _step_track(-1)

func _step_track(direction: int) -> void:
    var tracks := playlist_tracks()
    if tracks.is_empty(): return
    track_index = posmod(track_index + direction, tracks.size())
    _change_track()
    save_preferences()

func _track_finished() -> void:
    if music_enabled and transport == "playing":
        track_index = (track_index + 1) % maxi(1, playlist_tracks().size())
        _load_selected(true)
        save_preferences()

func music_position() -> float:
    if transport == "paused" and not music.playing: return paused_position
    return music.get_playback_position() if music != null and music.playing else 0.0

func music_length() -> float:
    return music.stream.get_length() if music != null and music.stream != null else 0.0

func seek_music(seconds: float) -> void:
    if music == null or music.stream == null: return
    var pos := clampf(seconds, 0, maxf(0, music_length()-0.05))
    paused_position = pos
    if music.playing: music.seek(pos)
    music_changed.emit()

func set_music_volume(value: float) -> void:
    music_volume = clampf(value, 0, 100)
    _apply_music_volume()
    volume_save_delay = 0.5
    music_changed.emit()

func set_music_muted(muted: bool) -> void:
    music_muted = muted
    _apply_music_volume()
    save_preferences()

func _exit_tree() -> void:
    if volume_save_delay > 0: save_preferences()
    if music_worker.is_started(): music_worker.wait_to_finish()
    stop_speech()
    if music != null: music.stop()
    for player in effects: player.stop()


