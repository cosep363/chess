# Playing styles for AI profiles

Researched 2026-12-31. "Fact" = stated by a named source that was actually read. "Interpretation" = my inference. Where a game is cited from general chess knowledge rather than from a page read in this research, it is marked [recall] and should be checked against a database before being shipped as fact.

---

## 1. WittyAlien (Witty Alien)

**Identity (fact):** CM Volen Dyulgerov, a Bulgarian chess streamer/YouTuber, handle Witty_Alien, creator of the Alien Gambit. Chess.com Creator of the Month, July 2024. Announced on 2025-09-05 that he was stopping content (attackingchess.com). He was still playing in late 2026 (OTB-listed Titled Tuesday games dated 2026-12-22; NamuWiki events from 2026).

**White (fact):** mainly 1.e4.
- Alien Gambit vs Caro-Kann: 1.e4 c6 2.d4 d5 3.Nc3/Nd2 dxe4 4.Nxe4 Nf6 5.Ng5 h6 6.Nxf7
- Martian Gambit: ...4.Nxe4 Bf5 5.Ng5 Bg6 6.N1f3 h6 7.Ne6
- Smith-Morra Gambit vs the Sicilian
- Also seen: Scotch; offbeat tries (Mengarini 1.e4 e5 2.a3, Amar)

**Black vs 1.e4 (fact):** Caro-Kann (main weapon per chessbio); Elephant Gambit (1.e4 e5 2.Nf3 d5); Sicilian Najdorf and Australian Defence also mentioned by chessbio.
**Black vs 1.d4 (fact):** Englund Gambit (1.d4 e5). Vs Reti/Zukertort: 1.Nf3 g5 (Herrstrom Gambit).
No reliable frequency split exists. The chesshunter samples are tiny and self-contradictory.

**Tendencies**
- Initiative and material: very aggressive; sacrifices a piece by move 6-7 in his signature lines (fact).
- Trades: dislikes queen exchanges (fact, NamuWiki, a user-edited wiki).
- Calculation and time: relies on calculation; long thinks against strong defenders lead to time losses; premoves heavily under 5 seconds (NamuWiki).
- Risk: accepts objectively bad positions for practical chances. Stockfish about -2 after 6...Kxf7 (chesstrapguide). The same page counts 2,271 wins from 2,877 games (about 79%) after 6.Nxf7.
- Pawn structure / endgames / defence: no evidence. Interpretation: structure is secondary to king attack; chaos-seeking means weak simplification skill should NOT be assumed, only low preference for it.

**Games** (no move scores were verified)
- Attack/surprise: Smith-Morra vs Rainier Dominguez, Title Tuesday, January 2024, win (NamuWiki).
- vs Anna Cramling, Smith-Morra Siberian, Titled Tuesday 2026-12-22, win (chesshunter).
- Alien Gambit failing against accurate defence: exhibition vs Carlsen, 2026-11-08, loss (NamuWiki).
- Black offbeat play: Elephant Gambit vs IM Garg Aradhya, 2026-12-22, loss; Englund vs GM Leonardo Tristan, same day, loss (chesshunter).

**Weaknesses (documented, but by secondary/fan sources):** the gambit is unsound against 7...c5 or can be sidestepped with 5...Bf5 / 5...c5; time losses; large bullet rating swings; poor record against elite players.

**AI profile (interpretation):** book forces 1.e4 and the two gambits; high sacrifice and king-attack weight; negative weight on queen trades; moderate search depth with tactical bias; fast clock use that collapses when the attack stalls.

**Confidence:** high on identity and signature openings; medium on the wider repertoire; low on middlegame/endgame habits.

**Sources**
- https://www.chess.com/article/view/creator-of-the-month-witty-alien
- https://www.attackingchess.com/witty-alien-retires-leaving-behind-the-legacy-of-the-alien-gambit/
- https://chesstrapguide.com/learn/alien-gambit-guide-2026/
- https://en.namu.wiki/w/%EC%9C%84%ED%8B%B0%20%EC%97%90%EC%9D%BC%EB%A6%AC%EC%96%B8
- https://chessbio.com/u/witty_alien
- https://chesshunter.com/player/dyulgerov-volen-2918978
- https://witty-alien.lovable.app/

---

## 2. Bobby Fischer

**White (fact):** 1.e4 almost exclusively (Suetin). Ruy Lopez; Sozin (6.Bc4) vs the Sicilian; 4.c3 vs Caro-Kann (first game vs Petrosian, Match of the Century, 1970); early f4/g4 vs the Pirc; later additions King's Indian Attack, 1.b3, King's Gambit, and in 1972 1.c4 (game 6 vs Spassky). No frequencies found.
**Black vs 1.e4 (fact):** Sicilian Najdorf, including 6.Bg5 e6 7.f4 (Poisoned Pawn lines) [the ...Qb6 detail is recall]; Alekhine's Defence from about 1970.
**Black vs 1.d4 (fact):** King's Indian mainly; also Gruenfeld and Modern Benoni (the latter when he had a points cushion).

**Tendencies**
- Initiative: active, counterattacks rather than defends passively; answers threats with threats (Suetin). Games: the Taimanov match 1971, games 1 and 3; vs Donald Byrne 1956 (queen sacrifice); vs Robert Byrne 1963/64 (21 moves).
- Sacrifice vs grabbing: often grabs pawns at real risk (Suetin: Kurajca-Fischer, Zagreb 1970). Sacrifices are calculated, not speculative (interpretation; Suetin says he preferred clear plans to "irrational" play).
- Kingside g4 pawn thrusts: vs Bertok and vs Udovcic, Zagreb 1970.
- Trades and endgames: willingly steers into endgames with a small edge and converts (Suetin). Games: Taimanov 1971 game 4; vs Geller, Palma 1970; vs Saidy 1964 (knight vs bishop). Bishop skill: Chess.com article singles out Taimanov 1971 game 4.
- Structure: strict classical, clear plans (Suetin). Interpretation: prefers sound structure as White, accepts dynamic weaknesses in the KID/Najdorf as Black.
- Defence: tenacious in worse endings (vs Korchnoi and Brown, Zagreb 1970); defends by counterplay.
- Time use: not documented in any source read. Interpretation only if the AI needs it: no time-trouble trait.

**Weaknesses (Suetin, written before the 1972 match, a Soviet preparer's view)**
- Double-edged positions with his own king exposed; underrates direct kingside attacks; all four losses in Suetin's period came from this.
- Too direct in complex strategic positions (vs Kovacevic; Palma 1970 games).
- Narrow opening concept; strategic risk as Black. Long-castling Sozin trouble vs Geller (Skopje 1969) and Larsen (Palma 1970).

**AI profile (interpretation):** narrow deep book; very high accuracy; high endgame technique; takes offered pawns; bishop preference; low speculative-sacrifice rate; slightly under-weights enemy attacks on its king.

**Confidence:** high for repertoire and endgame strength; medium for weaknesses (one contemporary adversarial source, read through a blog translation); low for time use.

**Sources**
- https://www.chess.com/blog/Spektrowski/aleksei-suetin-analyzes-bobby-fischers-games-prior-to-the-spassky-match-part-1-openings
- https://www.chess.com/blog/Spektrowski/aleksei-suetin-analyzes-bobby-fischers-games-prior-to-the-spassky-match-part-2
- https://www.chess.com/blog/Spektrowski/aleksei-suetin-analyzes-bobby-fischers-games-prior-to-the-spassky-match-part-3-conclusion
- https://en.wikipedia.org/wiki/Bobby_Fischer
- https://www.chess.com/article/view/fischers-bishops
- https://www.chesslab.academy/players/bobby-fischer/openings/

---

## 3. Mikhail Tal

**White (fact, chessgames.com repertoire counts):** 1.e4 main. Games by opening: vs Sicilian 362, Ruy Lopez 265 (Closed 167 listed separately/within), French 107, Caro-Kann 105; English 95. These are raw counts, not percentages.
Typical Sicilian setup: Be3, f4, Qf3, long castling (e.g. vs Larsen, Bled 1965, game 10).
**Black (fact, same source):** Sicilian 336; King's Indian 113; Modern Benoni 84; Nimzo-Indian 83; English 83; Queen's Pawn 74. Also the Pirc (firechess).

**Tendencies**
- Initiative and sacrifice: gives material for activity and open lines, especially vs an uncastled or stripped king (Wikipedia, academiatal). Games: Botvinnik-Tal, World Ch. 1960 game 6 (21...Nf4, piece); Tal-Larsen, Bled 1965 game 10 (16.Nd5); Tal-Smyslov, Candidates 1959.
- Complication seeking: Keres said he sought the greatest possible complications in every position (ChessBase article). Calculated deeply but was "extremely optimistic".
- Speculative risk: engines refute several sacrifices; they worked in practice (firechess, academiatal).
- Trades: interpretation: avoids simplification while attacking; keeps queens.
- Structure: interpretation: trades structure for piece activity (Benoni choice supports this).
- Defence/resilience: dangerous even in bad positions (ChessBase). He could also play quiet positions well (academiatal); his style became more positional later in his career (Wikipedia).
- Endgames: thin. No source read analysed them. Do not model as weak; interpretation only: medium-high.
- Time use: thin. No documented habit of chronic time trouble found.

**Weaknesses**
- Unsound sacrifices against cool defence (e.g. refutable in post-mortem; Keres won the 1962 Candidates game, Ruy Lopez C96).
- Botvinnik's 1961 rematch plan: steer into slow manoeuvring and endgames (Wikipedia). Tal lost the match 13-8; illness was also a factor.
- Health affected form (1961, 1962 Curacao withdrawal, late 1968-69).

**AI profile (interpretation):** high sacrifice bonus scaled by enemy king exposure; prefers high branching positions; avoids trades; accepts evaluation loss up to roughly a minor piece's partial compensation; more error-prone in quiet endgames than in tactics (from the Botvinnik plan, not measured).

**Confidence:** high for attacking style and repertoire; medium for weaknesses; low for endgames and time use.

**Sources**
- https://en.wikipedia.org/wiki/Mikhail_Tal
- https://chessgames.com/perl/chessplayer?pid=14380
- https://www.academiatal.com/en/blog/mikhail-tal
- https://en.chessbase.com/post/mikhail-tal-triumph-and-tragedy-part-ii
- https://www.firechess.com/players/mikhail-tal

---

## 4. Jose Raul Capablanca

**White (fact, chessgames repertoire counts):** Ruy Lopez 170; Orthodox QGD 82 plus other QGD 70; French 60; Queen's Pawn 58; Four Knights 41. So he used both 1.e4 and 1.d4; interpretation: more 1.d4 in later, match-level play.
**Black vs 1.e4:** Ruy Lopez defences (54, i.e. 1...e5), French 21, Caro-Kann 21.
**Black vs 1.d4:** Orthodox QGD 53, Queen's Pawn 42, Nimzo-Indian 20 (4.Qc2 is the Capablanca Variation).
Counts are raw totals.

**Tendencies**
- Simplicity and trades: excelled in simple positions; simplified when it helped (Wikipedia, academiatal). Small combinations to gain a positional edge: vs Villegas, Buenos Aires 1914 (18.Nxd7).
- Endgames: elite; early king activity, active rooks, rooks behind passers. Games: vs Tartakower, New York 1924 (rook ending); Janowski-Capablanca, New York 1916 (planning, bishop pair).
- Attack: played it when the position asked. Spielmann game, New York 1927 (brilliancy prize).
- Sacrifice: interpretation: rare and concrete (e.g. exchange or pawn for clear positional gain); not speculative.
- Defence: good technique; refuted Marshall's prepared gambit over the board, 1918.
- Structure: interpretation: avoids weaknesses, targets the opponent's.
- Risk: low-risk moves, rarely long variations (academiatal; a secondary claim).
- Time: very fast in youth, dominant at rapid; slower later with occasional time trouble (Wikipedia; lost to Flohr, Nottingham 1936, in time trouble).

**Weaknesses**
- Little opening study (he said so after 1909); narrow QGD use in 1927.
- Alekhine exploited small inaccuracies in long complex games (match 1927, 6-3, 25 draws; Kasparov's comment via Wikipedia).
- Later gross blunders; hypertension. First loss after an eight-year run: Reti, New York 1924.

**AI profile (interpretation):** strong static evaluation; prefers trades and low-branching positions; endgame strength maximum; very fast moves; shallow, accurate calculation; minimal speculative play.

**Confidence:** high for style and endgames (many agreeing sources); medium for repertoire counts and weaknesses.

**Sources**
- https://en.wikipedia.org/wiki/Jos%C3%A9_Ra%C3%BAl_Capablanca
- https://www.chessgames.com/player/Capablanca.html?kpage=20
- https://www.academiatal.com/en/blog/jose-raul-capablanca
- https://www.nickplayschess.com/p/why-you-should-study-jose-raul-capablanca

---

## 5. Magnus Carlsen

**Career repertoire (fact, chessgames counts):** White: vs Sicilian 394, Ruy Lopez 270, Queen's Pawn 163. Black: Sicilian 437, Ruy Lopez 303 (1...e5), QGD 137. Includes all time controls in their database.
Variations [recall, verify]: Sveshnikov Sicilian and Berlin as Black; Rossolimo, Catalan as White.

**Recent online sample (fact, chessscout: 463 games, 2026-10-01 to 2026-12-25; fast games, not classical)**
- White: 1.d4 46%, 1.e4 32%, 1.c4 9%, 1.Nf3 7%, 1.g3 2%.
- Black vs 1.e4: c5 47%, c6 22%, e5 16%, g6 15%.
- Black vs 1.d4: Nf6 44%, d5 23%, g6 19%, f5 14%.
Use the sample for a blitz profile and the career counts for a classical profile.

**Tendencies**
- Universality: varies openings, avoids heavily analysed lines, prefers positions needing understanding (ESPN, Wikipedia). Game 6 vs Nepomniachtchi 2021 left theory early and offered a pawn.
- Endgame grind: plays equal positions to the end. Games: vs Nepomniachtchi 2021 game 6 (136 moves; R+N and pawns vs Q, objectively drawn, won after an error); vs Anand 2013 games 5 and 6 [recall].
- Material/activity: willing to trade material for activity (ESPN). Queen sacrifice finish, vs Karjakin 2016 tiebreak game 4.
- Risk: switches between aggressive and very conservative by match situation: short draw vs Karjakin 2016 game 12; draw offer in a better position vs Caruana 2018 game 12 before winning rapid 3-0.
- Defence and accuracy: rare outright mistakes (ESPN).
- Structure and trades: interpretation: happy to trade into slightly better endings; flexible on structure.
- Time: elite in rapid and blitz (fact). No per-move clock data found.

**Weaknesses**
- Overreaching from equal positions: lost vs Karjakin 2016 game 8 (ESPN).
- Occasional over-caution (criticism, not a measured flaw).
- 2026: losses to Artemiev and Esipenko; 5th of 6 in a group at the Total Chess World Championship (Wikipedia). Too small a sample to define a trait.
- Recent online low points: as Black with 1...c6 (57%); Alekhine as White (7 games only, ignore).

**AI profile (interpretation):** broad randomised book; very low blunder rate; contempt against draws in equal endings; maximum endgame strength; situational risk parameter.

**Confidence:** high for style; medium-high for repertoire; low for weaknesses (no real structural weakness is documented).

**Sources**
- https://en.wikipedia.org/wiki/Magnus_Carlsen
- https://chessgames.com/perl/chessplayer?pid=52948
- https://chessscout.net/players/magnuscarlsen
- https://africa.espn.com/chess/story/_/id/32840390/magnus-carlsen-world-champion-best-chess-player
- https://en.chessbase.com/newsroom/post/understanding-before-moving-197-chess-history-in-a-nutshell-8?page=0

---

## 6. Hikaru Nakamura

**Career repertoire (fact, chessgames counts):** White: vs Sicilian 276, Ruy Lopez 176, Reti 152, QGD 119, Queen's Pawn 116, Gruenfeld 77. Black: Sicilian 253, Ruy Lopez 252 (1...e5), QGD 156, Queen's Pawn 123, King's Indian 114, Giuoco Piano 114.
As a prodigy: Najdorf and King's Indian; later broadened to 1.d4 and 1.c4 (Wikipedia).
**Online blitz sample (fact, chessdrills, 150 White / 149 Black games, period not stated):** White 1.b3 56 games, 1.e4 62. Black: Modern 42, Sicilian 20, QGD 13, King's Indian 10, Caro-Kann 8, Bogo 7, Benoni 6. On stream also joke openings (Bongcloud, Jerome) (Wikipedia). Model these only in a "streaming" mode.

**Tendencies**
- Defence: elite; pragmatic, sharp only when useful (attackingchess, citing Howell and Caruana). Example: saved a lost position vs So, Global Championship 2022.
- Kingside attack in the KID: Gelfand-Nakamura 2010; Beliavsky-Nakamura 2009; So-Nakamura, Sinquefield 2015 (rook sacrifice). These are older; his current classical play is more 1...e5 / QGD (interpretation from counts).
- Sacrifice: queen sacrifice vs Krasenkow, Barcelona 2007. Selective today (interpretation).
- Trades/structure/endgames: thin. Interpretation: comfortable trading into solid positions; strong practical endgames.
- Time: fast under pressure; top at blitz and bullet (fact). In classical "not a very fast player" (Giri). 67 minutes on move 13 vs Sindarov, Candidates 2026 (then erred with 13.h4 and lost).

**Weaknesses**
- Loose early middlegames (Giri); "too passive at times" (his own words).
- Preparation gaps in classical (Sindarov 2026).
- Blundered a drawn endgame vs Caruana, Candidates 2026.

**AI profile (interpretation):** strong defence and swindle weighting; flexible offbeat book in blitz; very fast move timer in blitz; small early-middlegame noise; draw acceptance higher than Carlsen's.

**Confidence:** high for blitz strength and repertoire history; medium for style (opinion article and Wikipedia); low for structure/endgame traits.

**Sources**
- https://en.wikipedia.org/wiki/Hikaru_Nakamura
- https://chessgames.com/perl/chessplayer?pid=10084
- https://www.chessdrills.com/top-players/hikaru
- https://www.attackingchess.com/the-relentless-improviser-hikaru-nakamuras-unique-playing-style/

---

## 7. Levy Rozman (GothamChess)

IM; FIDE peak 2421 (2018), 2318 in February 2026; stepped away July 2022, returned April 2024 (Wikipedia). His teaching repertoire (London, Caro-Kann, Italian) is not the same as his current play.

**Tournament games (fact, 365chess, 192 games 2009-2026, most-played codes)**
- White: Queen's pawn A45 12; English A13 7, A20 6; Gruenfeld D90 3.
- Black: Caro-Kann B12 12 and B10 5; A07 (vs Reti/KIA) 7; QGD D37 5.

**Recent online sample (fact, chessscout, 600 games, 2026-12-04 to 2026-12-30; casual speed play)**
- White: 1.d4 39%, 1.e4 23%, 1.c4 9%, 1.b3 8%, 1.Na3 7%. Trompowsky 15%.
- Black vs 1.e4: d5 32%, c6 31%, e6 25%, a6 13%.
- Black vs 1.d4: Na6 30%, g6 26%, b6 22%, d5 22%.
The odd moves look like stream experiments; use the tournament list for a "serious" profile.
**Popular image (fact, chesslab):** London and Caro-Kann, principled and repeatable.

**Tendencies**
- Initiative: tactical and attacking when the position allows (Anna Cramling and Ostrovskiy, chess.com). vs Alberto David, Spilimbergo 2024: kingside attack with a winning knight sacrifice vs the English Defence.
- Sacrifice: rook sacrifices vs Pia Cramling, Battle of Generations 2024 (including 11.Rxh7); rook sacrifice in "Levy vs The World" 2025 (crowd opponent).
- Complication: double fianchetto to complicate, match vs J. Song 2026 game 3.
- Time: "my biggest strength is somehow getting it done in time scrambles" (Rozman, match vs Song, 2026).
- Defence and endgame: fortress by knight sacrifice and a rook-ending win vs Cramling 2024; reached a Lucena win vs Song 2026. Engine found inaccuracies in conversion.
- Trades and structure: interpretation: solid Caro-Kann structures, comfortable in them.

**Weaknesses**
- Fatigue and lapses in concentration in long sessions (his own account, Cramling 2024).
- Wrong move order in a decisive attack (vs Song 2026 game 5, lost).
- Stress affected competitive play (reason for 2022 break).
- Interpretation: conversion inaccuracy.

**AI profile (interpretation):** classical mode: Caro-Kann, 1.d4/1.c4, moderate aggression, good time-scramble play, error rate rising with game length. Teaching mode: London and Italian, principled moves, low risk.

**Confidence:** medium for repertoire; medium-low for tendencies (mostly news reports of exhibition matches); low for endgames.

**Sources**
- https://en.wikipedia.org/wiki/Levy_Rozman
- https://www.365chess.com/players/Levy_Rozman
- https://chessscout.net/players/gothamchess
- https://chesslab.academy/players/levy-rozman/playing-style/
- https://www.chess.com/news/view/2024-battle-of-generations-day-5
- https://chess.com/news/view/rozman-continues-journey-to-gm-at-spilimbergo-masters-addresses-misogyny
- https://www.chess.com/news/view/gotham-song-1-17-2026

---

## Summary of confidence and gaps

| Player | Repertoire | Style | Weaknesses | Endgame / time use |
|---|---|---|---|---|
| WittyAlien | high (signature lines), medium (rest) | medium | medium (fan and wiki sources) | low |
| Fischer | high | high | medium | high / low |
| Tal | high | high | medium | low / low |
| Capablanca | medium-high | high | medium | high / medium |
| Carlsen | medium-high | high | low | high / low |
| Nakamura | medium-high | medium | medium | low / medium |
| Rozman | medium | medium-low | low-medium | low / medium |

General gaps: repertoire counts are raw database totals, not percentages, and each source counts differently; online samples cover short recent periods and fast time controls; pages were read through a fetch tool that summarises them, so quotes and move numbers should be spot-checked against a PGN before being shown to players. Trade and pawn-structure preferences are mostly interpretation for every player. The chessscout page for Nakamura (https://chessscout.net/players/hikaru) was not retrieved: the permission request was not answered in time.
