extends RefCounted

static func normalize(text: String) -> String:
    var result := text.replace("\n", ". ").replace("→", " to ")
    result = result.replace("O-O-O", "Queenside castle").replace("O-O", "Kingside castle")
    for symbol in ["Q", "R", "B", "N"]:
        var names := {"Q":"queen", "R":"rook", "B":"bishop", "N":"knight"}
        result = result.replace("=" + symbol, " promotes to " + str(names[symbol]))
    var pieces := {"K":"King", "Q":"Queen", "R":"Rook", "B":"Bishop", "N":"Knight"}
    var numbers := ["one", "two", "three", "four", "five", "six", "seven", "eight"]
    var pawn_capture := RegEx.new()
    pawn_capture.compile("\\b([a-h])x([a-h])([1-8])([+#]?)")
    var captures := pawn_capture.search_all(result)
    for i in range(captures.size()-1, -1, -1):
        var m: RegExMatch = captures[i]
        var suffix := " checkmate" if m.get_string(4) == "#" else (" check" if m.get_string(4) == "+" else "")
        var replacement := m.get_string(1).to_upper() + " takes " + m.get_string(2).to_upper() + " " + str(numbers[int(m.get_string(3))-1]) + suffix
        result = result.substr(0, m.get_start()) + replacement + result.substr(m.get_end())
    var move_re := RegEx.new()
    move_re.compile("\\b([KQRBN])(?:[a-h1-8])?(x| to )?([a-h])([1-8])([+#]?)")
    var matches := move_re.search_all(result)
    for i in range(matches.size()-1, -1, -1):
        var m: RegExMatch = matches[i]
        var verb := " takes " if m.get_string(2) == "x" else " to "
        var suffix := " checkmate" if m.get_string(5) == "#" else (" check" if m.get_string(5) == "+" else "")
        var replacement: String = pieces[m.get_string(1)] + verb + m.get_string(3).to_upper() + " " + str(numbers[int(m.get_string(4))-1]) + suffix
        result = result.substr(0, m.get_start()) + replacement + result.substr(m.get_end())
    var square_re := RegEx.new()
    square_re.compile("\\b([a-h])([1-8])\\b")
    matches = square_re.search_all(result)
    for i in range(matches.size()-1, -1, -1):
        var m: RegExMatch = matches[i]
        result = result.substr(0, m.get_start()) + m.get_string(1).to_upper() + " " + str(numbers[int(m.get_string(2))-1]) + result.substr(m.get_end())
    return result.replace("O-O-O", "Queenside castle").replace("O-O", "Kingside castle").replace("  ", " ")
