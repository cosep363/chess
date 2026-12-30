# Chess Coach Lab



A Godot 4 chess game with local, offline move analysis and four coaching personalities.



## Run

Open project.godot in Godot 4.4 or later and press F5. Select Vs Computer or Local 2 Player from the top menu. The computer plays Black.



The board uses tan and cream squares, coordinate labels, move markers and original solid vector chess pieces. Godot imports the SVG artwork automatically when you open the project in the editor.



## Learn

Click a piece and a dotted destination, or drag the piece onto a legal square. Every played move receives a review grade. Automatic commentary highlights selected moments. Choose a profile from the coaching menu.



- Hikaru Nakamura-inspired — practical calculation and pattern recognition.

- Magnus Carlsen-inspired — activity, central play and pawn structure.

- GothamChess-inspired — step-by-step checks and captures.

- WittyAlien-inspired — gambits, sacrifices and mating patterns.



The profiles are independent educational interpretations and have no affiliation with or endorsement from the named people. The profile source button opens the public material used for each profile.



Ask for a hint to see the current side's top-ranked move. Use the history arrows to review earlier positions and Live to return to play. Undo restores the previous position, or the last full turn against the computer.



## Commentary, results and review



The default commentary setting is Balanced. Audio & board offers Minimal, Balanced, Frequent and Off. The teacher considers legal threats, short-search evaluation changes, line tactics, game phases and recent topics. Cooldowns suppress routine or repeated notes. Automatic comments avoid revealing the top move unless instructional hints are enabled.



A result screen appears once when the game ends. It reports the actual termination reason and offers review, the final board and actions supported by the current mode. Results reopens it. In practice, Review can end the game early. Review provides move navigation, grade filters, a clickable evaluation graph, and explanations based on saved analysis. The graph shows a capped White-perspective short-search estimate, not a deep engine evaluation.



## Audio and in-game music

Open Audio & board on the bottom bar for independent voice, effects and music settings. Preferences are saved in user://coach_settings.cfg. System text-to-speech is optional and depends on installed voices. The named teachers are independent fictional coaching profiles.

The bottom music player starts off. Enable Music and use More to choose a playlist or track, seek, and adjust volume. Prev, Pause, Next and Mute work during play. Music continues across game screens and fades down during teacher speech when ducking is enabled. The app stops playback on exit.

Three original instrumental tracks and their artwork are included. To use your own licensed audio, select local MP3, Ogg Vorbis or WAV files in Audio & board. Files over 100 MB are rejected. Local files load in a background worker. Missing or unsupported files show an error and leave gameplay available. The optional music generator in tools/generate_music.py requires Python and ffmpeg; the bundled tracks are ready to play.

YouTube and Spotify playback are unavailable in this Godot desktop build. YouTube's supported IFrame API requires a visible embedded player. Spotify's Web Playback SDK requires a supported browser environment, authorization and eligible Premium access, and its playback rules apply. No account connection or external playback is simulated. Use bundled or licensed local audio in the game.

Provider references
- [YouTube IFrame API](https://developers.google.com/youtube/iframe_api_reference)
- [Spotify Web Playback SDK](https://developer.spotify.com/personal/documentation/web-playback-sdk)

Piece effects are original synthesized ceramic impacts. Their generator is in tools/generate_sfx.py.

## Evaluation and move history

The evaluation bar smoothly follows versioned background analysis from White's perspective. Reduced motion updates immediately. Pending analysis is neutral, and proven bounded-search mates display a mate score. The evaluator is a lightweight two-ply search with a bounded mate check, so assessments can miss deeper tactics.

History pairs White and Black moves by their actual full-move number. Click either move to review its exact position, or use the navigation controls to return to live play. Live history follows new moves unless you are reviewing an earlier position. Menu → Save game and Load saved game support one local or computer game slot. Tournament games are excluded.

The commentary and grades are based on a lightweight search. Tactical labels and positional assessments can be incomplete.

## FIFU Tournament



Choose FIFU Tournament from the game-mode menu. Select Chess all-stars or Creator invitational, then choose 5, 7 or 9 rounds. Simulate one round at a time or the whole event. The standings show points, Buchholz, wins, draws and losses. The round selector displays previous pairings and results.



To play, choose a roster and round count, then select Enter tournament and play before round one. You replace the final invitee. Play each round on the chessboard against the paired bot. You can play either color, pause to view standings, resume the same game, resign or offer a draw. Results are recorded automatically after checkmate, a recognized draw, resignation or an accepted draw offer. The other boards in that round are simulated.



The simulation uses illustrative strengths and seeded random results for the other boards. The roster is curated for recognition, not a measured popularity ranking. No real games or current ratings are being reported. New tournament starts a fresh event.



Pairings use a simplified Swiss-style algorithm that favors equal scores, avoids repeat opponents and balances colors where possible. Standings sort by points, Buchholz, wins and starting order. FIFU is an independent exhibition and has no FIDE endorsement or rating certification. It does not implement an official FIDE pairing system in full.



Reference material

- [FIDE basic Swiss rules](https://handbook.fide.com/chapter/C0401202507)

- [FIDE tie-break regulations](https://handbook.fide.com/chapter/TieBreakRegulations032026)

- [FIDE player ratings](https://ratings.fide.com/a_top.php)



## Board experience and ratings



Drag with a mouse or touch, or click a piece and its destination. Legal captures use rings and ordinary destinations use dots. Moves, castling and rejected drops animate, with sound on arrival. Promotion changes the piece after the move lands. Undo, new games and review cancel transient animation.



Audio & board includes independent move and drag animations, live badges, legal indicators and a reduced-motion switch. Review badges remain visible when live badges are disabled. Hover or select a badge for its explanation. Settings persist locally.



The evaluator searches each legal move and the opponent's legal replies with material and simple positional bonuses. Scores are relative to the mover. Ratings compare the played move with the top searched choice. A small set of standard opening prefixes receives Book labels. A rare Brilliant label requires a checking offer, a legal acceptance and a favorable additional response search. This is still a short-search estimate and cannot establish a sacrifice's soundness beyond the search horizon. Great marks a clear top choice, Best a tied or top choice, and Good a small loss. Inaccuracy, Mistake and Blunder use increasing score-loss thresholds. Blunder also requires a searched capture or a very negative score. All profiles share this evaluator.



System voice selection and voice volume are available in Audio & board. Voice availability and pronunciation depend on installed operating-system English voices. The game shows text even if speech is unavailable. Named teachers are independent fictional coaching profiles.



## Tests



Run `godot --headless --script res://tests/upgrade_test.gd` for commentary, speech notation, audio preferences, effect selection, result conditions and review navigation. Run `godot --headless --script res://tests/review_test.gd` for review navigation.

From the project directory, run godot --headless --script res://tests/smoke.gd with the Godot 4 executable. Run godot --headless --script res://tests/playable_tournament_test.gd to check playable rounds, pause/resume, result submission and board stability. Run godot --headless --script res://tests/tournament_test.gd to check tournament pairing, scores, reproducibility and mode navigation. The smoke test checks the initial legal move count, depth-two perft, ranking, move review and undo.



The underlying rules and board are adapted from the supplied project. The rules have not been tournament certified.



Run `godot --headless --script res://tests/experience_test.gd` for rating thresholds, opening recognition, animation completion and cancellation, castling visuals and flipped-board coordinates.


## Board settings and gameplay

Use **Board settings** to change the board theme and piece style independently, enable premoves, and control evaluation, captures, material and motion. Settings apply immediately and persist in the existing local configuration. **Reset to defaults** restores board and gameplay preferences.

While playing the computer or a FIFU opponent, select or drag one of your pieces to queue a premove. Select the same move again or press Escape to cancel. The game checks the queued move against the actual position before playing it. Promotion offers a piece choice. Local two-player games do not use premoves.

The evaluation bar shows a White-perspective estimate from the local two-ply evaluator. A bounded checking-line search can report a forced mate when it proves one within its search horizon. It is not a full-strength engine. Evaluation is hidden in FIFU by default and can be enabled in Board settings. Captured pieces come from move history. Material advantage is calculated from the actual board, including promotions.

Tab to the board and use arrow keys to move the cursor, then Enter or Space to select and move. Escape cancels a premove. Reduced motion skips the handshake and movement effects.

The endgame handshake is a two-second original 3D animation with articulated-looking finger poses, warm backlighting and synchronized soft Foley. Click, tap or press any key to skip and stop its audio immediately. It plays once per completed game and is skipped when reduced motion is enabled. Handshake audio follows the existing effects mute and volume controls. The meshes and sounds are included. Optional generators are tools/generate_hand.py, tools/generate_hand_nails.py and tools/generate_handshake_sfx.py, which use standard Python.

## Development

The position worker in scripts/analysis_service.gd analyzes a copied rules position from scripts/analysis_position.gd. Results are versioned and stale results are discarded. The live rules remain in scripts/main.gd. The worker uses a time-limited mate search and can leave mate distance unknown.

Board palettes and piece paths live in scripts/board_appearance.gd. The included original SVG assets are ready to use. To regenerate them, run tools/generate_appearance.py followed by tools/generate_piece_variants.py from Python. The latter restores the geometric piece designs.

Run godot --headless --script res://tests/premium_test.gd after importing the project in the editor. It covers premove execution and cancellation, special moves, material, evaluation, asset visibility and preferences.


Additional focused tests: godot --headless --script res://tests/player_history_test.gd and godot --headless --script res://tests/archive_test.gd.

Handshake timing, sound settings and cancellation can be checked with godot --headless --script res://tests/handshake_test.gd.


## Home screen and practice profiles

The game opens on the home screen. Enter a name and choose Play vs Bot, Play vs Coach, Local 1v1, or FIFU Tournament. Selecting a card changes setup only. Press Play to start. Use Menu → Home screen to return. A saved local or computer game can also be loaded from home.

Play vs Bot offers four tiers with three opponents each. The selected target Elo configures Stockfish strength or, below its supported Elo range, searched-variation selection. The ratings are estimates and have not been match-calibrated.

The ten teacher profiles use original coaching text and broad speech settings. The four named profiles are independent interpretations and do not use licensed recordings or voice clones. Speech uses installed English system voices, with profile-specific rate and pitch. If only one voice is installed, identities share that voice. Enable voice in Settings and use Voice preview on a teacher card. Text remains available without speech.

Local 1v1 supports names, color selection, random colors and optional board rotation. FIFU saves tournament standings and pending rounds locally. The active tournament board is saved while playing. Starting a new tournament replaces the current event.

Run godot --headless --script res://tests/home_experience_test.gd for home navigation, profile persistence, bot selection, local turns, drag handling and tournament resume.


## Elo opponents and drag swing

The ten coaches have individual target ratings. Their teaching text and speech profiles remain independent of playing strength. Coach openings include a small set of profile-specific replies.

| Teacher | Target Elo |
|---|---:|
| Hikaru Nakamura | 2800 |
| Magnus Carlsen | 2900 |
| GothamChess | 2300 |
| WittyAlien | 1500 |
| Rookfire | 2150 |
| Quiet Knight | 2050 |
| Endgame Sage | 1950 |
| Coach Clover | 1000 |
| Opening Atlas | 1750 |
| Vector | 2250 |

| Tier | Bots and target Elo |
|---|---|
| Beginner | Rookie 300, Scout 600, Apprentice 850 |
| Intermediate | Challenger 1100, Strategist 1500, Specialist 1900 |
| Advanced | Expert 2050, Master 2250, Elite 2450 |
| Supreme | Grandmaster 2550, Champion 2750, Legend 3000 |

The bundled Windows x86-64 Stockfish 19 executable runs as a separate UCI process. It reports UCI_Elo support from 1320 to 3190. At 1320 and above, the game enables UCI_LimitStrength and sets the target Elo, with Skill Level 20, one thread, 32 MB hash and 260–1100 ms of search time depending on the target. Below 1320 it searches up to eight variations and samples among plausible moves, increasing the allowed loss and variation at lower ratings. Difficulty does not adapt to the player's score. Target ratings are estimates, especially below 1320, and have not been calibrated with a large match series. Stockfish's internal Elo scale also differs from human FIDE ratings.

If the executable is missing or fails, the game uses the existing local evaluator and marks the opponent as a local fallback. Its strength is substantially lower. On other operating systems, supply a compatible Stockfish executable named engine/stockfish beside the application or in the project directory. On Unix, mark it executable. For a Godot export, keep the engine directory beside the exported executable. The included Windows binary, license, authors and corresponding source are in engine/. See engine/NOTICE.txt for provenance and source details. Stockfish is GPLv3 licensed.

The dragged piece follows the pointer immediately. Smoothed velocity drives a damped spring for rotation and a small trailing offset. Fast horizontal movement approaches an 18-degree lean, direction changes retain momentum, and the piece settles upright when held still. Pickup scales toward 120 percent with a moving shadow. Drop and return animations restore normal scale and rotation. Reduced motion disables the decorative swing.

Run godot --headless --script res://tests/elo_swing_test.gd for rating configuration, selection, engine legal moves and spring behavior. Native engine checks run when a compatible executable is available. The evaluation bar and move-review grades continue to use the existing local analysis service.
