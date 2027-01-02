"""Measure playing tendencies and opening repertoires from real PGN files.

Usage: python3 analyze_games.py GAMES_DIR [CAPABLANCA_PGN]
GAMES_DIR holds <Player>/<Player>.pgn. Writes game_stats.md next to this file and
../scripts/repertoire_data.gd. The game files themselves are not kept in the project.
"""
import chess, chess.pgn, glob, json, os, random, statistics, sys, collections

NAMES = {"Fischer": "Bobby Fischer", "Tal": "Mikhail Tal", "Capablanca": "José Raúl Capablanca",
         "Carlsen": "Magnus Carlsen", "Nakamura": "Hikaru Nakamura", "Caruana": "Fabiano Caruana",
         "Ding": "Ding Liren", "Firouzja": "Alireza Firouzja", "Giri": "Anish Giri",
         "So": "Wesley So", "Nepomniachtchi": "Ian Nepomniachtchi"}
VALUE = {chess.PAWN: 1, chess.KNIGHT: 3, chess.BISHOP: 3, chess.ROOK: 5, chess.QUEEN: 9, chess.KING: 0}
SAMPLE, BOOK_PLIES = 1200, 20


def surname(header):
    return header.split(",")[0].split()[0].strip() if header.strip() else ""


def material(board, color):
    return sum(VALUE[p.piece_type] * (1 if p.color == color else -1) for p in board.piece_map().values())


def weak_pawns(board, color):
    files = collections.Counter(chess.square_file(s) for s in board.pieces(chess.PAWN, color))
    return sum((n - 1) + (n if not (files[f - 1] or files[f + 1]) else 0) for f, n in list(files.items()))


def measure(game, color):
    board = game.board()
    moves = list(game.mainline_moves())
    diffs, castles, m = [material(board, color)], {}, collections.Counter()
    structure = None
    endgame = False
    for ply, move in enumerate(moves):
        mine = board.turn == color
        if board.is_castling(move):
            castles[board.turn] = chess.square_file(move.to_square) > 4
        captured = board.piece_at(move.to_square)
        mover = board.piece_at(move.from_square)
        if mine and ply < 60 and captured and mover and VALUE[captured.piece_type] == VALUE[mover.piece_type] > 1:
            m["trades"] += 1
        if mine and ply < 50 and mover and mover.piece_type == chess.PAWN and chess.square_file(move.to_square) >= 6:
            rank = chess.square_rank(move.to_square) if color else 7 - chess.square_rank(move.to_square)
            their_king = board.king(not color)
            if rank >= 3 and their_king is not None and chess.square_file(their_king) >= 5:
                m["storm"] = 1
        board.push(move)
        if mine and ply < 80 and board.is_check():
            m["checks"] += 1
        diffs.append(material(board, color))
        if ply == 59:
            m["queenless"] = int(not board.pieces(chess.QUEEN, True) and not board.pieces(chess.QUEEN, False))
            structure = weak_pawns(board, color) - weak_pawns(board, not color)
        if not endgame and sum(1 for p in board.piece_map().values() if p.piece_type not in (chess.PAWN, chess.KING)) <= 4:
            endgame = True
    first = 0 if color else 1
    for i in range(first + 12, min(len(moves) - 5, 70), 2):
        if diffs[i + 5] <= diffs[i] - 2:
            m["sacrifice"] = 1
            break
    result = game.headers.get("Result", "*")
    score = {"1-0": 1.0, "0-1": 0.0, "1/2-1/2": 0.5}.get(result)
    if score is not None and not color:
        score = 1 - score
    return {"sacrifice": m["sacrifice"], "trades": m["trades"], "storm": m["storm"], "checks": m["checks"],
            "queenless": m["queenless"], "opposite": int(len(castles) == 2 and castles[True] != castles[False]),
            "weak": structure, "endgame": endgame, "score": score, "plies": len(moves)}


def player_data(path, who):
    games = []
    with open(path, encoding="utf-8", errors="replace") as handle:
        while True:
            game = chess.pgn.read_game(handle)
            if game is None:
                break
            if game.errors or "FEN" in game.headers:
                continue
            white, black = surname(game.headers.get("White", "")), surname(game.headers.get("Black", ""))
            if (white == who) == (black == who):
                continue
            games.append((game, white == who))
    return games


def summarise(games):
    rows = [measure(g, c) for g, c in random.Random(1).sample(games, min(SAMPLE, len(games)))]
    rows = [r for r in rows if r["score"] is not None and r["plies"] >= 20]
    mean = lambda values: statistics.fmean(values) if values else 0.0
    total = mean([r["score"] for r in rows])
    return {"games": len(games), "measured": len(rows),
            "sacrifice": mean([r["sacrifice"] for r in rows if r["score"] > 0]),
            "trades": mean([r["trades"] for r in rows]), "queenless": mean([r["queenless"] for r in rows if r["plies"] >= 60]),
            "storm": mean([r["storm"] for r in rows]), "checks": mean([r["checks"] for r in rows]),
            "opposite": mean([r["opposite"] for r in rows]),
            "weak": mean([r["weak"] for r in rows if r["weak"] is not None]),
            "endgame": mean([r["score"] for r in rows if r["endgame"]]) - total,
            "draws": mean([r["score"] == 0.5 for r in rows]), "score": total,
            "plies": mean([r["plies"] for r in rows])}


def repertoire(games):
    """Positions the player often reached, with the moves chosen there."""
    book = {}
    for color in (True, False):
        trees = collections.defaultdict(collections.Counter)
        for game, side in games:
            if side != color:
                continue
            prefix = []
            for ply, move in enumerate(game.mainline_moves()):
                if ply >= BOOK_PLIES:
                    break
                if (ply % 2 == 0) == color:
                    trees[" ".join(prefix)][move.uci()] += 1
                prefix.append(move.uci())
        floor = max(3, sum(1 for _, side in games if side == color) // 150)
        nodes = {}
        for prefix, counts in trees.items():
            total = sum(counts.values())
            kept = {mv: n for mv, n in counts.items() if n >= floor and n >= total * 0.12}
            if kept:
                nodes[prefix] = kept
        book["w" if color else "b"] = nodes
    return book


def scale(value, everyone):
    below = sum(v < value for v in everyone) + 0.5 * sum(v == value for v in everyone)
    return min(5, int(below / len(everyone) * 5) + 1)


def main():
    folder = sys.argv[1]
    paths = {os.path.basename(os.path.dirname(p)): p for p in glob.glob(folder + "/*/*.pgn")}
    if len(sys.argv) > 2:
        paths["Capablanca"] = sys.argv[2]
    stats, books = {}, {}
    for who, path in sorted(paths.items()):
        games = player_data(path, who)
        if len(games) < 100:
            continue
        stats[who] = summarise(games)
        if who in NAMES:
            books[NAMES[who]] = repertoire(games)
        print(who, len(games), flush=True)
    column = lambda key: [s[key] for s in stats.values()]
    z = {}
    for key in ("opposite", "storm", "checks", "queenless", "trades"):
        mean, sd = statistics.fmean(column(key)), statistics.pstdev(column(key)) or 1
        for who, s in stats.items():
            z[who, key] = (s[key] - mean) / sd
    attack = {w: z[w, "opposite"] + z[w, "storm"] + z[w, "checks"] for w in stats}
    trade = {w: z[w, "queenless"] + z[w, "trades"] for w in stats}
    here = os.path.dirname(os.path.abspath(__file__))
    lines = ["# Measured from real games", "",
             f"Computed by `analyze_games.py` over {len(stats)} players' game files; ratings are rank among those players (1 low, 5 high).",
             "Source: pgnmentor.com collections, mirrored on GitHub (Dragjon/chessdatabase, MIT; xydinesh/Games).",
             "Only measurements and opening moves are kept here, not the games.", "",
             "| Player | Games | Attack | Sacrifice | Trade | Structure | Endgame | Risk | Wins with material given up | Draws | Queens off by move 30 |",
             "|---|--|--|--|--|--|--|--|--|--|--|"]
    for who in sorted(stats):
        if who not in NAMES:
            continue
        s = stats[who]
        ratings = [scale(attack[who], list(attack.values())), scale(s["sacrifice"], column("sacrifice")),
                   scale(trade[who], list(trade.values())), scale(-s["weak"], [-v for v in column("weak")]),
                   scale(s["endgame"], column("endgame")), scale(-s["draws"], [-v for v in column("draws")])]
        lines.append(f"| {NAMES[who]} | {s['games']} | " + " | ".join(map(str, ratings)) +
                     f" | {s['sacrifice']:.0%} | {s['draws']:.0%} | {s['queenless']:.0%} |")
    lines += ["", "## Limits",
              "- Opponents and eras differ: old masters met much weaker fields, which raises win and risk figures.",
              "- \"Material given up\" means down two pawns or more a few moves later in a game that was not lost. It includes some ordinary exchanges sacrifices and some opponent errors.",
              "- Defence is not measured."]
    open(os.path.join(here, "game_stats.md"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    out = ["extends RefCounted",
           "# Generated by research/analyze_games.py from real games. Do not edit by hand.",
           "# name -> side -> moves so far (UCI) -> {move: times the player chose it}",
           "const BOOKS := " + json.dumps(books, ensure_ascii=False, separators=(",", ":"), sort_keys=True)]
    open(os.path.join(here, "..", "scripts", "repertoire_data.gd"), "w", encoding="utf-8").write("\n".join(out) + "\n")


if __name__ == "__main__":
    main()
