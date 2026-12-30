extends RefCounted

static func describe(reason: String, winner: String, player_color: String, player_name: String, opponent: String, plies: int, history: Array) -> Dictionary:
    var outcome := "Draw"
    if winner != "":
        outcome = "Victory" if winner == player_color else "Defeat"
    var heading := outcome + " — " + reason
    if reason == "Resignation":
        heading = outcome + (" — You resigned" if winner != player_color else " — Opponent resigned")
    var summary := "Review the moves that changed the position."
    var worst_loss := 0
    var worst_ply := -1
    for i in range(history.size()):
        var color := "w" if i % 2 == 0 else "b"
        if color != player_color: continue
        var item: Dictionary = history[i]
        var loss: int = maxi(0, int(item.ranked[0].score) - int(item.analysis.score))
        if loss > worst_loss:
            worst_loss = loss
            worst_ply = i
    if worst_ply >= 0 and worst_loss >= 100:
        summary = "A position worth reviewing is " + str(history[worst_ply].san) + ". Compare the opponent's forcing replies."
    return {"heading":heading, "reason":reason, "winner":winner,
        "player":player_name, "opponent":opponent, "moves":int(ceil(plies / 2.0)),
        "summary":summary, "focus_ply":worst_ply}
