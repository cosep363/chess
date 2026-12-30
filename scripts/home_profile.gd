extends RefCounted
const PATH := "user://home_profile.cfg"
var storage_path := PATH
var player := "Player"
var opponent := "Player 2"
var mode := 0
var bot := 3
var teacher := 0
var time_control := ""
var color := 0
var ai_color := 0
var pass_play := false

func load_profile(path: String = "") -> void:
    if path.is_empty(): path = storage_path
    var cfg := ConfigFile.new()
    if cfg.load(path) != OK: return
    player = str(cfg.get_value("home","player","Player")).strip_edges().left(24)
    opponent = str(cfg.get_value("home","opponent","Player 2")).strip_edges().left(24)
    mode = clampi(int(cfg.get_value("home","mode",0)),0,3)
    var old_bot := int(cfg.get_value("home","bot",2))
    var old_mapping := [1,2,3,4,5,7,8,9]
    bot = clampi(old_bot,0,11) if cfg.has_section_key("home","tier_version") else old_mapping[clampi(old_bot,0,7)]
    ai_color = clampi(int(cfg.get_value("home","ai_color",0)),0,2)
    time_control = str(cfg.get_value("home","time_control",""))
    teacher = clampi(int(cfg.get_value("home","teacher",0)),0,12)
    color = clampi(int(cfg.get_value("home","color",0)),0,2)
    pass_play = bool(cfg.get_value("home","pass_play",false))
    if player.is_empty(): player = "Player"
    if opponent.is_empty(): opponent = "Player 2"

func save_profile(path: String = "") -> Error:
    if path.is_empty(): path = storage_path
    player = player.strip_edges().left(24)
    opponent = opponent.strip_edges().left(24)
    if player.is_empty(): player = "Player"
    if opponent.is_empty(): opponent = "Player 2"
    var cfg := ConfigFile.new()
    for pair in [["player",player],["opponent",opponent],["mode",mode],["bot",bot],["teacher",teacher],["time_control",time_control],["ai_color",ai_color],["color",color],["pass_play",pass_play]]:
        cfg.set_value("home",pair[0],pair[1])
    cfg.set_value("home","tier_version",2)
    return cfg.save(path)
