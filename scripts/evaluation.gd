extends RefCounted
# Backup evaluation, used for grading, the evaluation bar and when Stockfish is missing.
# Scores are centipawns from the given side's point of view.
const VALUES := {"p":100, "n":320, "b":330, "r":500, "q":900, "k":0}
const PHASE := {"n":1, "b":1, "r":2, "q":4}
const PASSED := [0,5,10,20,35,60,100,0]

static func evaluate(b: Array, color: String) -> int:
    # Pawns per file (padded on both sides) with their ranks counted from their own side.
    var pawns := [[[],[],[],[],[],[],[],[],[],[]], [[],[],[],[],[],[],[],[],[],[]]]
    var phase := 0
    var minors := 0
    var mating := 0
    for r in range(8):
        for c in range(8):
            var p: String = b[r][c]
            if p == ".": continue
            var kind := p.to_lower()
            phase += PHASE.get(kind, 0)
            if kind in ["n","b"]: minors += 1
            elif kind != "k": mating += 1
            if kind == "p":
                var side := 0 if p == "P" else 1
                pawns[side][c+1].append(7-r if side == 0 else r)
    if mating == 0 and minors <= 1: return 0
    var middle := minf(phase / 24.0, 1.0)
    var total := 0
    var bishops := [0,0]
    for r in range(8):
        for c in range(8):
            var p: String = b[r][c]
            if p == ".": continue
            var side := 0 if p == p.to_upper() else 1
            var kind := p.to_lower()
            var rank := 7-r if side == 0 else r
            var center := 7 - (absi(2*c-7) + absi(2*r-7)) / 2
            var own: Array = pawns[side]
            var other: Array = pawns[1-side]
            var value: int = VALUES[kind]
            match kind:
                "p":
                    var central := c >= 2 and c <= 5
                    # Wing pawns gain from advancing mainly in the ending.
                    value += int((rank-1) * (6.0 if central else 6.0 - middle * 4.0)) + (center * 3 if central else 0)
                    if own[c].is_empty() and own[c+2].is_empty(): value -= 15
                    if own[c+1].any(func(other_rank): return other_rank < rank): value -= 15
                    var passed := true
                    for file in [c, c+1, c+2]:
                        for their_rank in other[file]:
                            if 7 - their_rank > rank: passed = false
                    if passed: value += int(PASSED[rank] * (1.5 - middle * 0.5))
                "n": value += (center-3) * 10
                "b":
                    value += (center-3) * 5 - (10 if rank == 0 else 0)
                    bishops[side] += 1
                "r":
                    if rank == 6: value += 20
                    if own[c+1].is_empty(): value += 20 if other[c+1].is_empty() else 10
                "q": value += (center-3) * 2
                "k":
                    var safety := 0
                    if rank > 1: safety -= 60
                    elif c <= 2 or c >= 6:
                        safety += 20
                        for file in [c, c+1, c+2]:
                            if file < 1 or file > 8: continue
                            if not own[file].any(func(pawn_rank): return pawn_rank <= 2): safety -= 30
                    value += int(safety * middle + (center-3) * 12 * (1.0 - middle))
            total += value if side == 0 else -value
    if bishops[0] >= 2: total += 35
    if bishops[1] >= 2: total -= 35
    return total if color == "w" else -total

static func _cheapest_attacker(b: Array, target: Vector2i, side: String) -> Vector2i:
    var best := Vector2i(-1,-1)
    var lowest := 100000
    for r in range(8):
        for c in range(8):
            var p: String = b[r][c]
            if p == "." or (p == p.to_upper()) != (side == "w"): continue
            var kind := p.to_lower()
            var value: int = 20000 if kind == "k" else VALUES[kind]
            if value >= lowest: continue
            var dr := target.x - r
            var dc := target.y - c
            var hits := false
            match kind:
                "p": hits = dr == (-1 if side == "w" else 1) and absi(dc) == 1
                "n": hits = absi(dr * dc) == 2
                "k": hits = maxi(absi(dr), absi(dc)) == 1
                _:
                    var diagonal := absi(dr) == absi(dc) and dr != 0
                    var straight := (dr == 0) != (dc == 0)
                    if (diagonal and kind != "r") or (straight and kind != "b"):
                        var step := Vector2i(signi(dr), signi(dc))
                        var at := Vector2i(r,c) + step
                        while at != target and b[at.x][at.y] == ".": at += step
                        hits = at == target
            if hits:
                best = Vector2i(r,c)
                lowest = value
    return best

# Material "side" can win by capturing on the square, if both sides then recapture sensibly.
static func exchange(b: Array, square: Vector2i, side: String) -> int:
    var victim: String = b[square.x][square.y]
    if victim == "." or (victim == victim.to_upper()) == (side == "w"): return 0
    var from := _cheapest_attacker(b, square, side)
    if from.x < 0: return 0
    var after: Array = b.duplicate()
    after[from.x] = after[from.x].duplicate()
    after[square.x] = after[square.x].duplicate()
    after[square.x][square.y] = after[from.x][from.y]
    after[from.x][from.y] = "."
    var kind := victim.to_lower()
    var gain: int = 20000 if kind == "k" else VALUES[kind]
    return maxi(0, gain - exchange(after, square, "b" if side == "w" else "w"))
