# Chess style research for AI profiles (researched 2026-12-31)

## How to read this
- **Fact** = stated by a page retrieved this session (the fetch tool returns summaries, not raw pages; several are stored copies).
- **Interp** = my inference, for bot design. Not a documented trait.
- **Recall** = my background knowledge, NOT verified this session. Treat as a lead to check.
- Research was cut short: WebFetch hit a usage limit (reset given as 5:50pm Asia/Singapore). Hambleton, Bok, Hess, Howell, Shirov and Melkumyan in particular are under-researched, not necessarily under-documented.
- Database opening counts are small, partial samples; several labels do not say which move order or defence was used. "Queen's Pawn Game" does not identify a system.
- No source gave measured rates for sacrifices, trades or endgames. Any slider values for those are design choices.

---

## Alexandra Botez — confidence: medium (openings), low (tendencies)
**Facts**
- WFM; peak FIDE 2092 (2016). Wikipedia calls her aggressive and adaptive and names the King's Indian Defence as most-played.
- chessgames.com list (colour not split): French McCutcheon 5, French C11 4, then Old Benoni, D02, Tarrasch French, QGD 3 each.
- Online blitz/bullet (chessbio; colour not split, labels as given): London System, Australian Defence, Amar Gambit, French (incl. Exchange and Advance), Amazon Attack. Amar Gambit is top in bullet with a lower score (40.6%).
- chessbio describes her as tactical, resourceful, often reaching endgames and fighting back from worse positions; no numbers support this.

**Repertoire (Interp, combining the above)**
- White: King's Indian Saemisch appears in two cited wins (against ...KID), so 1.d4/c4 main lines; offbeat systems online.
- vs 1.e4: French (McCutcheon). vs 1.d4: King's Indian.

**Tendencies (Interp):** attack and piece sacrifices willingly; risk high; plays long games (one 116-move win, Tromso 2014) so will grind/defend; no evidence on trade preference.

**Games**
- vs Anzel Solomons, Baku Olympiad 2016: bishop sacrifice after Solomons' tactical error, queen won on move 24, 1-0.
- Karsten – A. Botez, Reykjavik 2024: French McCutcheon, sacrifices then endgame conversion, 0-1.
- A. Botez – Nardoni, Sardinia 2024: KID Saemisch, 15.e5, 1-0 in 28.

**Weaknesses:** none documented in analysis. (The "Botez Gambit" = accidentally losing the queen is a running joke, not a measured trait.)

**Sources**
- https://en.wikipedia.org/wiki/Alexandra_Botez
- https://www.chessgames.com/player/alexandra_botez.html
- https://chessbio.com/u/alexandrabotez
- https://en.chessbase.com/post/alexandra-botez-is-spectacular-in-reykjavk-the-underdog
- https://chesstrapguide.com/learn/alexandra-botez-best-games/ (third-party site, moves not checked)

## Andrea Botez — confidence: low
**Facts**
- chessgames.com: 19 games 2010-2024, +6 -9 =4; FIDE 1676 (peak in database 1773). Mostly 1.d4 sidelines (A45/D00).
- Chess.com profile: describes herself as aggressive; favourite opening the London System.
- 365chess (9 games, Formentera 2024): White D00/A45; Black Accelerated Dragon Maroczy (2 games), King's Indian structures (3).

**Repertoire:** White London. vs 1.e4: Accelerated Dragon / Modern setups (small sample). vs 1.d4: King's Indian / fianchetto.

**Tendencies (Interp only):** aggressive by self-description; nothing documented on sacrifices, trades, defence, endgames.

**Games:** no analysed game found. Known results only, e.g. wins vs P. Clare and J. Fridjonsson (Reykjavik 2024, A45). A. Botez beat her in Sardinia 2024 (London, 33 moves).

**Weaknesses:** none documented. A lower rating is the only objective signal.

**Sources**
- https://www.chessgames.com/perl/chessplayer?pid=128735
- https://www.365chess.com/players/Andrea_Botez
- https://www.chess.com/players/andrea-botez

## Anna Cramling — confidence: medium (openings), low-medium (style)
**Facts**
- 365chess, White: QGD (D35, D31), Nimzo Classical (E32), KID Makogonov 5.h3 — i.e. 1.d4/c4. Black: Sicilian (B40, B30), vs Reti, D00.
- chessgames.com: 201 games, +62 -94 =45; Sicilian Taimanov among top lines.
- Blog summary: says she prefers 1.d4, learned openings from her mother Pia Cramling, calls herself aggressive especially online.
- Created the "Cow" (1.e3 d5 2.d3, knights to b3/g3; mirrored as Black) to avoid theory; a streaming/casual weapon, not her tournament repertoire.
- A Lichess author built a Queen's Gambit study from 2,100+ of her blitz games.

**Repertoire:** White 1.d4 Queen's Gambit (occasional Cow online). vs 1.e4: Sicilian (Taimanov). vs 1.d4: not established (Recall/Interp: Nimzo/QGD-type).

**Tendencies (Interp):** principled classical development, attacks when online; no data on sacrifices, trades, endgames.

**Games:** vs Julisa Pasaribu, Baku Olympiad 2016, win (moves not reviewed). Loss to A. Salimova, Samarkand Olympiad 2026.

**Weaknesses:** none documented from real analysis. The Chess.com "Anna Cramling BOT" write-up (misses long-range tactics, cautious endgames) describes a bot, NOT her; do not treat as fact.

**Sources**
- https://www.365chess.com/players/Anna_Cramling_Bellon
- https://www.chessgames.com/perl/chessplayer?pid=154501
- https://www.chess.com/blog/Gaya_2005/do-you-know-anna-cramling-and-her-style-of-play
- https://lichess.org/@/Dsoul20/blog/play-the-queens-gambit-like-wfm-anna-cramling-stars-of-chess-series/lmUyn035
- https://www.chess.com/openings/The-Cow

## Eric Rosen — confidence: medium-high (openings, trickiness), low-medium (rest)
**Facts**
- IM. chessgames.com (292 games, +81 -67 =85). White: Queen's Pawn (39), Sicilian 26, English. Black: Sicilian 45 (Taimanov 15), QGD 16, Nimzo 12.
- Popularised the Stafford Gambit (1.e4 e5 2.Nf3 Nf6 3.Nxe5 Nc6); says he likes it for its dozens of traps.
- Says he likes experimenting and keeping a varied repertoire, and prepares against opponents (used Trompowsky prep, 1.d4 Nf6 2.Bg5, vs Cramling).

**Repertoire:** White 1.d4 systems (Recall: London, Trompowsky) and 1.e4 at times. vs 1.e4: Sicilian in tournaments, Stafford online (via 1...e5). vs 1.d4: QGD / Nimzo.

**Tendencies (Interp):** sets traps, speculative gambit in blitz, more sober over the board (the database is much more classical than the online image). Recall: known for stalemate tricks and swindles in lost positions — good bot feature, verify.

**Games:** E. Rosen vs S. Agdestein 2017, 1-0; E. Rosen vs S. Williams 2022, 1-0 (listed as notable; moves not reviewed). Online bullet win vs Carlsen (2018).

**Weaknesses:** self-reported long plateau near 2300; no specific chess weakness documented. Interp: Stafford is objectively unsound against correct defence.

**Sources**
- https://www.chessgames.com/player/eric_s_rosen.html
- https://chessmood.com/blog/eric-rosen
- https://en.wikipedia.org/wiki/Eric_Rosen_(chess_player)

## Aman Hambleton — confidence: medium-low (openings), low (style)
**Facts**
- chessgames.com, White: Queen's Pawn (42), Nimzo 17, King's Indian 15, QGD, Slav, Benoni — a 1.d4 player. Black: French (33), Queen's Pawn, Sicilian 16, Queen's Indian, Nimzo.

**Repertoire:** White 1.d4. vs 1.e4: French (main), Sicilian. vs 1.d4: Nimzo / Queen's Indian.

**Tendencies:** not documented in anything retrieved. Recall: London System association and streaming interest in gambits/traps; ran a long no-early-queen-trade/"building habits" instructional series, which reflects teaching, not his competitive style.

**Games:** wins listed without moves: A. Hambleton vs J. Friedel 2010; M. Amilal vs A. Hambleton 2022 (0-1).

**Weaknesses:** none documented.

**Sources**
- https://chessgames.com/perl/chessplayer?pid=111255

## Benjamin Bok — confidence: low
**Facts**
- Dutch GM (2014), peak 2645 (2019). Won the 2015 London Chess Classic FIDE Open with 8/9. Sells courses (bokchess.com; contents not retrieved).

**Repertoire:** not retrieved. **Tendencies:** not retrieved. **Games:** none reviewed (search shows Giri–Bok as a ChessBase game of the week and Sevian–Bok, Tata Steel 2016; content not read). **Weaknesses:** none documented.
- Interp for a placeholder only: a well-rounded, theory-literate GM with balanced sliders. Do not present as researched.

**To follow up**
- https://en.wikipedia.org/wiki/Benjamin_Bok
- https://chessgames.com/perl/chessplayer?pid=113413
- https://bokchess.com/courses
- https://en.chessbase.com/post/game-of-the-week-575-a-giri-vs-b-bok (seen in search only)

## Robert Hess — confidence: medium (openings), low (style)
**Facts**
- GM, peak 2639 (2012); beat Nakamura at Foxwoods 2009; second in the 2009 US Championship.
- chessgames.com (404 games). White mostly 1.e4 (Sicilian 57, French, Ruy Lopez, Caro-Kann). Black: Ruy Lopez 41, Nimzo 26, English, Pirc 13, Bogo-Indian 10.

**Repertoire:** White 1.e4 main lines. vs 1.e4: 1...e5 (Ruy), sometimes Pirc. vs 1.d4: Nimzo / Bogo-Indian.

**Tendencies:** no published style analysis found. Interp: classical mainline player.

**Games:** R. Hess vs Tiviakov 2011 (1-0), vs Negi 2011 (1-0), vs Robson 2007 (1-0) — listed, moves not reviewed.

**Weaknesses:** none documented.

**Sources**
- https://www.chessgames.com/perl/chessplayer?pid=57258
- https://en.wikipedia.org/wiki/Robert_Hess_(chess_player)

## David Howell — confidence: medium (openings), medium-low (style)
**Facts**
- chessgames.com: +539 -264 =477, peak 2712. White: Sicilian 167, French 66 (incl. many Tarraschs), English 59, Ruy 58, Reti 41. Black: Ruy Lopez 167, Gruenfeld 121, Caro-Kann 57, English.
- ChessBase interview (British KO): admires Capablanca, Karpov (piece coordination) and Kramnik (opening creativity); kept solid as Black, mild pressure as White; says he had overpressed against Pert earlier; calls himself a bit of a perfectionist; has struggled against former coaches and unorthodox players such as Harikrishna.
- Co-authored material titled "Grind like a Grandmaster" with Carlsen appears in search (New In Chess); not read.

**Repertoire:** White 1.e4 mostly (also English/Reti). vs 1.e4: 1...e5 Ruy Lopez, also Caro-Kann. vs 1.d4: Gruenfeld.

**Tendencies (Interp):** solid, coordinated, comfortable in long games and endgames; moderate risk; accepts simplification. Recall: reputation for time trouble — unverified.

**Games:** D. Howell vs Carlsen 2009, draw; D. Howell vs M. Roiz 2015, 1-0 (moves not reviewed).

**Weaknesses (self-reported, dated):** overpressing as White; unorthodox opponents.

**Sources**
- https://www.chessgames.com/perl/chessplayer?pid=54691
- https://en.chessbase.com/post/interview-with-david-howell-british-ko-champ
- https://www.newinchess.com/media/wysiwyg/product_pdf/9177.pdf (seen in search only)

## Alexei Shirov — confidence: high (attacking style), medium (openings, partly Recall)
**Facts**
- Known for attacking, sacrificial chess (Tal comparisons); author of "Fire on Board".
- Cited games show King's Indian-type setup and Slav as Black.

**Repertoire (Recall, not verified this session):** White 1.e4, sharp Open Sicilians and Ruy Lopez. vs 1.e4: Sicilian (Sveshnikov) and 1...e5 sharp lines. vs 1.d4: Semi-Slav (Botvinnik), King's Indian / Gruenfeld.

**Tendencies:** attack very high, sacrifices for initiative and passed pawns, high risk (fact for attacking style; the passed-pawn detail is Recall). Strong dynamic endgames (a Chess.com article "Brilliant Endgames, Shirov Style" exists). Interp: avoids dull trades, values activity over material.

**Games**
- Topalov–Shirov, Linares 1998: 47...Bh3!! in an opposite-bishop ending, 0-1.
- Dvirnyy–Shirov, 2020 Online Olympiad: queen sacrifice, brilliancy prize, 0-1.

**Weaknesses (Interp/Recall):** risk can backfire against precise defence; historically poor score against Kasparov.

**Sources**
- https://en.wikipedia.org/wiki/Alexei_Shirov
- https://www.chess.com/article/view/endgames-shirov-style (seen in search only)

## Hrant Melkumyan — confidence: medium (openings), low (style)
**Facts**
- chessgames.com, White: Slav 44, QGD 41, Queen's Pawn 38, King's Indian 34, Gruenfeld 29, English 24 — 1.d4. Black: Ruy Lopez 77 (+32 closed), Gruenfeld 34, Caro-Kann 24, QGD.
- 365chess: Black lines include the Berlin (C65, C67) and Gruenfeld Exchange; White includes QGD Ragozin, Slav, Gruenfeld Exchange.
- Associated with ChessMood as a GM coach/player.

**Repertoire:** White 1.d4/c4 main lines. vs 1.e4: 1...e5 with the Berlin, also Caro-Kann. vs 1.d4: Gruenfeld, QGD.

**Tendencies (Interp from openings only):** theoretical, sound; Berlin implies comfort in early queen trades and endgames; low-moderate risk as Black. Recall: very strong speed player.

**Games:** Short–Melkumyan 2015, 0-1; Melkumyan–Dreev 2011, 1-0 (listed, moves not reviewed).

**Weaknesses:** none documented.

**Sources**
- https://www.chessgames.com/perl/chessplayer?pid=98978
- https://www.365chess.com/players/Hrant_Melkumyan
