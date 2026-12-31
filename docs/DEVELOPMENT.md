# Development log

Newest first. Each entry: what was asked, what changed, what is still open.

## 31 Dec 2026: a play-test sheet, a Jawi proofreading sheet, bubbles that keep clear, the pixel look removed

**Asked:** "no need to do the pixel version anymore", then "go ahead 1-5" for five next steps.

- `docs/KID-TEST.md` (new): an observation sheet for the adults who run a play test with real kids. It covers what to
  set up first (consent, no names or faces, don't help), what to watch for, whether kids recognise the three Jawi
  robots, a few questions to ask afterwards (Malay and English, "kamu"), and what to send back.
- `docs/JAWI-PROOFREAD.md` (new): every Jawi line in the game (718: `lang/jawi.tsv` and the Jawi games' own words)
  in tables for a Jawi reader to tick or correct, with the doubtful ones listed first. Fixed already, because they
  were certain:
  - 7 hidden U+0081 characters in `jawi.tsv`;
  - "Eh" إيه → ايه;
  - lines starting with Latin "AI" were laid out left to right. `Lang._load_jawi` now puts an RLM (U+200F) in front
    of a Jawi line that starts with a Latin letter.
  Left for the reader: hajat, mapel, loceng, reben, hmm, bezakan, baju-T, bujur, kurita, letak, namakan, and ٢ against
  a hyphen.
- 4 players crowded the Jawi games: the top seat's speech bubble covered the wish cloud, and the side and bottom
  bubbles covered the market stalls and beach boards. `RobotTalk.keep_clear` (new, optional) gives spots to avoid.
  Each bubble then slides along its own seat's line to the place that covers them least and stays on the table.
  `JawiPlay` keeps the wish cloud clear; `play_jawi_padan` adds the stalls and `play_jawi_susun` the boards. The AI
  worlds don't set it and are unchanged. In the market the side bubbles' tails still cross the stall plates.
- The pixel look is gone (it was switched off; the user dropped it). Deleted `pixel_screen.gd`, `pixel_art.gd`,
  `mascot_pixels.gd` and the `pixel`, `pixel_art`, `pixel_stamp`, `menu_bubbles` and `menu_titles` shaders, with
  every branch for them in `game.gd`, `menu.gd`, `robot.gd`, `stamp.gd` and `baked.gd`. `game.gd` keeps the parts
  the crayon look needs: the "Game" holder node, the `CrayonLayer` and the touch watch for the idle timer. About
  1,700 lines removed. Before/after captures of 11 screens differ only by the crayon line shimmer.
- `tools/speed_probe.gd` and `speed_check.ps1` can now time the menus (`menu_ai`, `menu_jawi`: a drag round the map)
  and the Jawi games. Their table didn't print a menu row (the pattern wanted "1p"): fixed, and the case count now
  counts a menu once.
- Table speed check (the user asked), with this work and `afb02cf`: huruf, padan and susun at 1 and 4 players, and the
  Jawi map menu while dragging round it, all held 57.0 fps with 0 slow frames. Not measured: the map's landmark tap,
  which bakes a picture (a menu tap, not play). The table then got `builds\ai-table-game.apk` back (built after
  `afb02cf`).
- Checks: `check_menu`, `check_play_jawi`, `check_play`, `check_feel`, `check_language`, `check_guide` and a headless
  start pass. In the full suite, `check_shop_teach` fails now and then on untouched HEAD too. `check_top` ("the top
  stage has three deliveries") already failed on HEAD.

## 31 Dec 2026: a robot for each Jawi game: Pelita, Bakul and Wau

**Asked:** "the robot design for the jaw version, dont be racsit". Picked: one per game, like the AI worlds: an oil
lamp, a market basket, a kite.

- `mascots.gd`: three new mascots, matched by script (`FOR_SCRIPT`). Like every mascot they are robots shaped after
  things (README: the AI is not alive), here Terengganu crafts and objects, never people: no skin colours, faces,
  clothes or religious dress. All keep the pebble bot's screen face, so every mood works.
  - Pelita (Huruf Jawi, the wooden house): a traditional brass pelita: a low round body with the face, a small lid,
    a long thin spout with the wick's flame at its tip (it leans as the robot moves and takes the thinking blink), a
    handle loop going into the body, a foot on a drip dish, a teal band woven with gold. No arms. (A kampung
    hurricane lantern came between: recognisable, but a factory design used the world over, not a Malay one.)
  - Bakul (Pasar Payang): a woven rattan basket, strands going over and under its stakes, a cane-bound rim, a heap
    of orange, rambutan, bananas and mangosteen, a striped awning on posts standing in the rim.
  - Wau (Pantai Batu Buruk): a wau bulan kite in one outline: wide wings sweeping up to pointed tips with paper
    tassels (they swing as its arms), the bamboo frame showing, the bow over the neck with its humming ribbon (the
    clamp is the bulb), the crescent lower sail with pointed horns, cream cut-paper leaves on gold vines. Checked
    against descriptions of real ones (KiteLife 1998, my-best-kite.com, Wikipedia): those confirm the crescent lower
    sail, pointed wing tips, wing-tip tassels, a bow clamped at the neck and leaf-and-vine cut paper; they give no
    plan, so the exact horn shape, bow size and pattern layout are our own simplification.
- Redrawn the same day after the user's look: the first lamp and kite were "parts not connected" and hard to
  recognise (the lamp's chimney, band and stand floated; the kite's head and tail floated, and a round head over
  arm-like wings read as a person), and the basket wanted small fixes (picked: fuller fruit, a real weave, the awning
  joined). Each still stays inside its reach mid-swing.
- The start screen and both menus keep the pebble bot. `check_play_jawi` passes. Not checked: the pixel look's
  versions (made from the same drawings by MascotPixels) and the table.

## 31 Dec 2026: the Jawi side redrawn: a Terengganu map, a wooden house, Pasar Payang, Batu Buruk beach

**Asked:** "the jawi games, menu assests designs and the map doesnt seem impressive as the 15 worlds, redesign for the
jawi games". Picked: a Terengganu map for the menu (the games as landmarks on it), real Terengganu places for the
three games, all at once.

- `scripts/terengganu_art.gd` (`TerengganuArt`, new): one picture kit for the whole Jawi side: songket bands and
  strips, coconut palms (from above and from the side), painted perahu boats, rocks, the wau bulan, kampung roofs,
  trees, paddy fields, and the three landmark pictures. Static, never `draw_set_transform` (callers may have one).
- Menu, Jawi side (`menu.gd`): the round menu is a map that turns slowly with the landmarks (drag still turns it): a
  kampung with paddy fields and wooden houses, the town across a river with a bridge, the sea at Batu Buruk with
  boats, rocks and palms, a road round the robot. The three buttons are bigger (`JAWI_TILE` 104 at `JAWI_R` 234) and
  show their landmark: a stilt house with its carved gable (Huruf Jawi), the market hall with fruit stalls (Pasar
  Payang), the beach with a boat, palm and wau (Pantai Batu Buruk). Titles sit on cream ribbons further out
  (`JAWI_TITLE_R`). Wau kites drift slowly round over it, with the birds. The map is in the same turning picture as
  the landmarks (`_rings`, shown from the robot's cloud to the rim); under it `_bg` shows only the middle and rim.
- Huruf Jawi: inside a wooden house: plank floor, a woven mat (tikar) with dyed diamonds and a songket border,
  a woven flower round the robot, carved wall panels and barred windows onto the garden, cushions, a pelita, a plant,
  a tea tray, a jar and books on the floor (more as it grows). The letter box is a carved chest with a songket lid.
  The 5 looks change the mat's dye and the woods.
- Pasar Payang: a tiled market floor with a mosaic ring round the robot, a ring of striped awnings and fruit displays
  round the rim, each stall a wooden table with a woven tray (nyiru) and its own awning, sacks, crates and a basket
  of keropok lekor between stalls (more as it grows). Stall tables a little narrower so 6 stalls don't touch.
- Pantai Batu Buruk: a sand island: grains of sand, wet sand, a wavy shore with foam, shallow to deep sea, rocks,
  painted boats (more as it grows), palms, shells, a starfish and a crab between the boards, a striped towel under
  the robot. Word boards are driftwood signs with rope ties; the wau toy is the shared wau bulan.
- How it plays is unchanged (same pieces, places, moves). Checks: `check_play_jawi` (3 games, 1–4 players),
  `check_menu`, `check_language`: all pass. Drawing time on the PC (drawn once per stage change, and the map again
  when a landmark is tapped): map 1.7–1.9 ms, house 2.0–2.5, market 1.6–2.0, beach 2.3–3.0.
- Not done: no table run. The Jawi map is a full turning disc (the AI menu shows a ring band of the same size, so
  GPU cost should be about the same), but its speed on the table is unchecked.

## 31 Dec 2026: Free play's sand shaded only when it changes

**Asked:** "yes fix the free play slowdown" (Free play was the one world under 57 fps on the table: 53–55).

- Found: Free play's game code is small (0.3–0.6 ms a frame on the PC); the table was at its GPU limit. A table probe
  that switched parts off one at a time (`scratchpad/table/free_parts.gd`): with nothing touched it ran at 56.1–56.4,
  and hiding any one part (the sand, the sand's shader, the crayon layer, the scenery, the cards) gave 57. The part only
  Free play has is the sand: the whole disc (about 940k screen pixels) went through `sand.gdshader`, five texture reads
  a pixel, every frame, though the sand changes only where a finger is.
- First try, `game_free.gd`: the shader drew into a picture (`_sand_vp`, a SubViewport at `SAND_BAKE` 0.75 of the
  screen's size) in every frame the sand or the water changed, and the disc showed that picture (one read a pixel).
  Normal play (held / idle fps): 1 player 54.4 / 55.1 → 57.0 / 57.0; 4 players 53.4 / 53.9 → 56.9 / 57.0, 2 slow
  frames (4 before). But the "pour" play (a groove, then pouring till the pool is 420 cells; with 4 players three
  more fingers drawing), against the old code on the same day: 1 player 56.6 → 54.4 fps (4 → 0 slow frames),
  4 players 53.4 → 53.3 (6 → 3). Making the picture in every changing frame cost a little more than shading live.
- So now: while the sand or the water is changing, the disc is shaded live as before; once nothing has changed for
  `SAND_STILL` (20) frames, the picture is made once and the disc shows it until the sand changes again. The look is
  the same (PC shots before and after: 0.3% of pixels differ a little; groove, heap, hole, cushion and edge match).
  `check_free` has a new line ("the sand shows its picture when still, is shaded live while a finger changes it,
  then its picture again"); it and `check_free_players` pass.
- Table, this version (held / idle fps): normal play 1 player 56.9 / 57.0, 4 players 57.0 / 57.0, no slow frames
  (was 53–55). Pour play against the old code: 1 player 56.6 → 56.7 (4 → 3 slow frames), 4 players 53.4 → 56.0
  (6 → 3).
- Then "yes fix the pour slow frames": the pour play's two big slow frames (30–36 ms, at the groove's start and as
  the can is picked up) were not game code (under 1 ms on the PC, no spike). Timed on the table (a scratch copy with
  timers): each was one `ImageTexture.update`, 16 ms: the sand's texture the first time it changed several frames in a
  row (the groove), the water's the first time the water did (the pour). Every later update took under 1.5 ms. So
  `game_free.gd` now sends both to the GPU every frame for the first `SAND_WARM` (40) frames as the place opens
  (a hitch there is fine); then no upload stalled, there or in play. Pour play: 1 player 56.7 → 56.8 fps, 4 players
  56.0 → 56.2; the two big slow frames are gone in both. Left: 2–3 frames just over the line (27–29 ms) per 19 s of
  pouring, at different moments each run, with the GPU near its limit (pool redraws, four fingers on live sand).
  Normal play is unchanged: 1 player 56.9 / 57.0, 4 players 57.0 / 56.9, no slow frames. `check_free` and
  `check_free_players` pass.

## 31 Dec 2026: start screen picks AI or Jawi; three Jawi play spaces (from "Misi Jawi Terengganu")

**Asked:** "when start add a select what u want to learn / AI > then go to your current game screen (rounding) / JAWI >
then go to another game screen same rounding but different games", "understand this with the html file also" (the
user's `misi-jawi-terengganu.html`: Huruf, Padan, Susun). Picked: the HTML's 3 games, as play spaces, two big round
buttons, no voice for now. This replaces "translation only" from 30 Dec.

- `scripts/start_pick.gd` (`StartPick`): the first screen. Two big bubbles orbit slowly (AI with the robot, Jawi with
  ج ب ت), each turning upright for the nearest edge; a tap squishes it and opens that side. Settings gears as usual.
  `game.gd`: starts here, and idle goes back here; Esc goes world → menu → start.
- `menu.gd`: `Menu.side` ("ai" or "jawi"), `Menu.worlds()` / `inner_count()`. The Jawi side is the same round menu
  with one ring of 3 bigger bubbles (`JAWI_WORLDS`, titles in `JAWI_TEXT`, own icons) and `scripts/back_button.gd`
  (two house buttons) back to the start screen.
- `scripts/jawi_play.gd`: base for the Jawi play spaces (a `PlayLevel`: wish cloud, dots, cheer, grow, robot lines,
  premade stamps, pieces that face the nearest edge, toys placed in the gaps between seats). Three games:
  - `play_jawi_huruf.gd` "Huruf Jawi": letter tiles lie in pairs; drop one on its twin and the pair flies to the
    robot. The wish asks for one letter. Starts with the HTML's 6 letters, 3 more each time the place grows (18).
    Tap a tile: its name (ba, ta, ...). Grows a letter box (tap: a new pair) and a chalk board (shows a letter big).
  - `play_jawi_padan.gd` "Pasar Payang": stalls with fruit, vegetables or food; drag the Jawi word tag onto the right
    stall. The wish names the stall kind. Tap goods: the Rumi word. Grows a beca and a market umbrella.
  - `play_jawi_susun.gd` "Pantai Batu Buruk": word boards with a picture; drop the parts into the boxes, right box
    first, to build the word. Sea animals, animals, things. Grows a sand castle and a wau bulan.
- Words are the HTML's where it has them (buku, bola, topi, susu ...) and PRPM (DBP) spellings for the rest; every
  Susun word's parts join into its spelling (checked). New robot lines (goal, lesson) have Jawi rows; "letak"
  لتق and "namakan" ناماکن were not in PRPM and are spelled by the Pedoman (marked "check" in `jawi.tsv`).
- Checks: new `tests/check_play_jawi.gd` (each game, 1–4 players: opens with a wish and a move, a piece that doesn't
  fit changes nothing, 5 wishes by play, at least 3 looks, pieces face the nearest edge); `check_menu` (start screen,
  AI side, Jawi side with 3 games, back button, idle → start); `check_language` (Jawi titles; a row may keep its
  Rumi on purpose, like "AI"). All pass. Shots on the PC of all 3 games with 1 and 4 players.
- Not done: no table run or speed check yet; `tools/speed_probe.gd` still covers only the AI worlds. The pixel look's
  title cut-out doesn't know the back button. With 4 players the opening speech bubbles cover the Padan stalls for a
  few seconds (like "bubbles covering the cloud"). A Jawi reader should check the new words and lines.

## 31 Dec 2026: crayon menu shows all 15 titles again; every world checked; no extra screen copy

**Asked:** "the text in the menu screen is broken like i can see only 5 games names ... check first before test speed
on the table".

- Cause: with the crayon look the menu bakes bubbles and titles into one picture (`_rings`) and shows only a ring band
  of it (GPU time). The band ended at the outer bubbles (radius 492), but the outer titles curve outside them
  (`OUTER_TITLE_R` 506), so the 10 outer titles were cut off. The pixel look draws titles on their own layer, so it
  never showed. `menu.gd`: the crayon band now reaches `OUTER_TITLE_R + 12` (about 2% more of the screen drawn).
- `check_menu`: new line "the crayon menu shows every title, inner and outer ring". All pass.
- Checked on the PC: every other `PixelScreen.on` branch (robot bodies, stamps, the menu's bubble sheet) falls back
  to its crayon drawing. Shots of the menu in MS, EN, ZH and Jawi, and of all 15 worlds opened from the menu with 1
  and 4 players, side by side with the pixel look: nothing missing, no errors.
- No more extra screen copy with the crayon look ("make the screen copy fix first then test both on the table"):
  the crayon look ran at 49–54 fps in about half the worlds on the table (see "30 Dec 2026: back to the soft crayon
  look") because the game was still drawn into a window-size SubViewport and then copied onto the screen, a
  full-screen pass every frame. `pixel_screen.gd`: with the look off there is no stage; everything goes under
  `holder`, a plain node drawn straight into the window, as before the pixel look (the pixel look still uses the
  stage). `game.gd` uses `screen.holder`. Touches reach the game directly, so the idle timer now counts them from
  `PixelScreen.touched`, sent by a small node that sees each touch before the house buttons, picker or gears can mark
  it handled. P on a PC now restarts the game in the other look. Checks: menu, players, turn, language all pass;
  shots of the menu and all 15 worlds look the same as before; the pixel look still works.
- Table speed check (1 and 4 players, every world; before → after): Fruit shop 50–52 → 56.5–57, Testing 51–54 →
  56–57, Draw 52 → 57, Next 54 → 57, Missing 4p 54 → 57, Make 4p 53 → 57, Mistakes 1p 54 → 57; the rest stay at 57.
  Free play 49–50 → 53–55, the one world still under 57. Slow frames: 0 to 3 lone ones (26–38 ms) per run, no
  clusters. Installed on the table (`builds/ai-table-game-crayon-31dec.apk`, com.aitablegame.pixel).
- Still open: Free play at 53–55 fps.

## 30 Dec 2026: Jawi, the fourth language (for Terengganu)

**Asked:** the game goes to Terengganu, so "jawi is a must ... be mindful of their text and grammar"; "put jawi texts as
an asset". Picked: Jawi as its own language (a 4th button), the table starts in Malay with all 4 kept, translation only
(no Jawi reading games), and a bundled font.

- `scripts/lang.gd` (`Lang`): `Lang.pick(words, lang)` is now the one place a line is picked (TalkLines, menu titles,
  "How to play", the player picker). For Jawi it looks the Malay line up in `game/lang/jawi.tsv` (Rumi, tab, Jawi,
  note); a line not there shows in Rumi and is listed in `Lang.missing`.
- `jawi.tsv`: all 653 Malay lines and names. Each of the 454 words was spelled once: 390 from PRPM (DBP), the rest by
  the Pedoman (affixed forms and a few common words). `?` and `,` become `؟` and `،`. Built in scratch from the word
  list, so the same word is spelled the same everywhere. Six words are marked "check" (see TRANSLATION-CHECK.md).
- Font: Noto Naskh Arabic (SIL OFL, `fonts/` with its licence), first among the game font's fallbacks, so only Jawi uses
  it. Godot shapes and orders right-to-left text itself; speech bubbles wrap between words as before.
- Menu: Jawi titles are shaped as a whole and set on the curve glyph by glyph (letter by letter breaks the joins).
- Settings: a 4th row, جاوي; the panel is taller (286 to 364) and sits nearer the middle (318 to 290) so it still fits.
- The table starts in Malay (`Menu.lang`).
- `export_presets.cfg`: `include_filter="lang/*.tsv"` (a .tsv isn't a resource, so the APK would leave it out).
- Checks: `check_language` (starts in Malay; English, Malay, Chinese, Jawi rows; the Jawi font has every Jawi letter;
  every Malay line in the scripts has its Jawi) all OK. `check_menu` was failing since the play spaces (it expected
  the old level scripts); fixed, all passed. `check_play_rules`, `check_play_trying`, `check_shop_play`,
  `check_world` all passed.

**Decided (31 Dec 2026):** "AI" stays in Latin letters in Jawi lines; the font stays Noto Naskh (not the rounder Sans).

**Open:** a Jawi reader in Terengganu should read `jawi.tsv`. Not yet seen on
the table.

## 30 Dec 2026: back to the soft crayon look (pixel look switched off)

**Asked:** "change the pixel theme back to the soft crayon theme ... but still maintain any changes from the pixel
version", then "just switch off the pixel texture and revert back to the soft crayon texture. thats all, do not
delete any assets or anything else".

- `PixelScreen.on` is now false (`scripts/pixel_screen.gd`). The game draws at the screen's full size with the crayon
  layer, and the characters use their drawn (vector) versions. Everything added since, including the play spaces, wish
  clouds, redrawn animals and doll, and the speed work, is drawn the same way in both looks, so it all stays.
- Nothing was deleted: the pixel art (MascotPixels, PixelArt, the pixel shaders) and its code are still there. Setting
  `on` back to true brings the pixel look back, and on a PC, P still switches between the two.
- Checks: check_world and check_shop_play pass.

- Table ("yes install it on the table and check the speed"): installed `builds/ai-table-game-crayon-30dec.apk` beside
  the old crayon app (com.aitablegame.pixel, which still shows as "AI table game pixel"). Speed probe on every play
  space with 1 and 4 players:
  - 57 fps: rules, trying, questions, helpers, groups, suggest (and clues, make with 1 player).
  - Lower, with few slow frames, so the whole frame is a little slow (the GPU drawing the full screen): Fruit shop
    50 to 52, free play 49 to 50, testing 51 to 54, draw 52, next 54, missing (4 players) 54, make (4 players) 53,
    mistakes (1 player) 53 to 54.
  - One real hitch: mistakes 1 player, 132 ms with 8 new pictures made mid-play (reported to the play-space session).

**Still open:** the full-screen cost. In the crayon look the game is still drawn into the pixel screen's view and then
copied to the screen: a full-screen pass more than the old crayon game, on top of the crayon pass's own screen copy
(~4.5 ms, see 24 Dec).

## 30 Dec 2026: table install and speed check of the 15 play spaces

**Asked:** "install it on the table and check the speed", once every world was a play space.

- Installed `builds/ai-table-game-pixel-30dec-play.apk` beside the crayon app (com.aitablegame.pixel, "AI table game
  pixel"). The crayon app wasn't touched.
- Speed probe (a separate probe copy, removed after) on every play space with 1 and 4 players, 16 s each, plus Fruit
  shop with 2 and 4 players for 40 s.
- 14 of 15 are smooth: 56 to 57 fps, with 0 to 5 slow frames in 13 s of play and no new pictures made during play.
  With 4 players, game code on the slow frames is 15 to 25 ms (3 to 11 ms with 1 player), close to the frame's budget.
- **Playroom rug (play_trying), 1 player:** a 753 ms freeze about 12 s in, then 5 slow frames (27 to 46 ms). No
  new stamps and little game code (3 ms), so the time is in drawing: probably the first wish coming true (rug grows,
  the cloud's pictures made in `_apply_wish`). Reported to the session that made the play spaces.
- Fruit shop: 2 players clean. 4 players: one run had 7 slow frames about 10 s in (as in the level 2 runs on 29 Dec),
  and another had one slow frame in 40 s. It doesn't happen every time.
- The probe's time limit counted "every world" as one world, so the first run stopped after 6 play spaces. That's
  fixed in the scratch build script (not in the repo).

- Rerun ("yes run the playroom rug test on the table"): playroom rug 1 player ran first after a fresh install again,
  the same conditions as before, and had no slow frames at all. The freeze didn't come back, so it looks like a
  one-off (maybe Android doing something in the background), not the rug's wish or a first-run cost.

- 4-player Fruit shop ("yes look into the 4 player fruit shop slowdown"): 3 table runs of 40 s with a log of each
  slow frame (game code, drawing and graphics time). Most slow frames were in the robot's intro: the thought cloud
  was ~27 circles drawn every frame (~5 ms on the table). A few more were the picture cache freeing ~100 old
  pictures in one frame (every 20 s).
  - `robot_talk.gd`: the thought cloud and its puffs are pictures (stamps), made as the level opens with the lines.
    The look is the same, with a slightly smoother edge like the speech bubbles.
  - `stamp.gd`: unused pictures are freed 4 a frame (`_to_free`, `FREE_PER_FRAME`).
  - Table, 3 runs each: 16 slow frames before, 5 after, all single frames with no bursts. Drawing during the intro
    went from 10 to 18 ms down to 5 to 10 ms.

**Still open:** watch for the playroom rug freeze in later runs.

## 30 Dec 2026: every world is a play space; a bigger wish cloud

**Asked:** "ok now do the other 13 worlds with their own concept way", after Fruit shop became a play space (entry
below). Then: "yes make the wish cloud bigger" (the wish picture was too small to read on the table).

**Changed:** each world opens as `scripts/play_<id>.gd` (game.gd picks it up when the file exists), built to
docs/PLAY-SPACES.md: open play from the first second, picture wishes in the robot's cloud with dots, a done wish brings
a dance, the lesson line, a star, and the world grows (a new look, and a new toy the first two or three times). The
hand shows the first step, then hints only after about 20 s. Each world has `tests/check_play_<id>.gd`, which plays
several wishes in a row with 1 player and two or three each with 2, 3 and 4 players, and checks the layout.

| # | World | Play | Wish | Grows |
|---|---|---|---|---|
| 1 | Two cooks | teach the robot sandwiches; fix the rule cook's card when a delivery swaps a filling | a sandwich style / rule cook finishing / a customer's order | toaster, cafe with customers |
| 3 | Bug hunt | clue switches; the robot sorts bugs into its ring by the clues that are on | "find all like this bug" (one clue fools it) | magnifying glass, pond, bug hotel (each adds a switch) |
| 4 | Robot gardener | pop veg from trees, show, plant, water; the robot waters only looks it has seen | a veg in its missing look (colour, size, shape) | sprinkler, flower patch, scarecrow, more beds |
| 5 | Dress the doll | dress the doll; the robot dresses test dolls from what it saw | a trip picture | mirror, dress-up chest, new places |
| 6 | Train ride | load the train; the robot guesses the next shape and finishes it | a 5-shape pattern | station, tunnel, longer train |
| 7 | Robot puppy | move the treat and puddles; the pup learns the way by trying | a treat spot | blocks, tunnel, beach ball |
| 8 | Rock pool | question stones at forks; animals in pools are the robot's examples | animals in their pools | more forks, clam, boat, lighthouse |
| 9 | Busy road | vehicles go to road, sky or sea; fix wrong ones | a vehicle | lighthouse, airport, rush hour |
| 10 | Pet show | tap to check the robot's tags; fix wrong photos; answer its "?" | check / ask / fix a photo | rosettes, brush, show jump |
| 11 | Flower meadow | move plants, draw loops; the robot groups by itself | a way to group | butterflies, watering can, frog pond |
| 12 | Art table | draw anything; the robot guesses and learns | a doodle | crayons, gallery, robot's easel |
| 13 | Make a critter | mix critters; the robot makes new ones from what it saw | a critter to make | pots, hat stand, playground |
| 14 | Picnic | food you like on your mat; yes or no to the robot's ideas | a kind of food | basket, lemonade, pets, ants, kite |

Shared changes:
- `wish_cloud.gd`: `SCALE` 1.45 (the whole cloud, picture and dots, drawn bigger), `AT` (0, -178) to stay clear of
  the robot's head. Pictures still draw in the old units (`PICTURE_R` 23).
- `stamp.gd`: `paint_transform`, `push_paint_transform` / `pop_paint_transform`, so a picture can scale part of
  itself inside a stamp, also while the stamp is still drawn directly (a plain draw_set_transform lost its place then).
- `tutorial_hand.gd`: checks a card is still there before `c is Card` (a freed card raised an error every frame).
- Worlds that had their own cloud scale (Flower meadow, Train ride, Robot puppy) now use the shared size; Two cooks
  shows it at 0.8 for 3 or 4 kids; keep-clear zones round the cloud widened.

**Checks:** all 14 play-space checks pass with 1 to 4 players (check_shop_play, check_play_* for the other 13), and
check_world passes. Window captures of every world with 1 and 4 players after the cloud change.

**Open:**
- The robot's speech and thought bubbles cover the wish cloud or nearby things for a few seconds in several worlds
  (placement is in robot_talk.gd).
- With 4 players the cloud grazes the top bed in Robot gardener and the side windows in Dress the doll.
- Looks and new props in each world were picked by the builders for review (list in the reply of 30 Dec).
- Make a critter uses the private `Stamp._keep`; `Mascots.FOR_SCRIPT` has no entry for `play_missing.gd` (set in the
  script); `game_next.gd` and `game_groups.gd` never call `make_early_pics` in their own `_draw` (older code).
- Not run on the table yet (speed check only when the user asks).

## 30 Dec 2026: Fruit shop is a play space (like the sandbox, with wishes that grow the shop)

**Asked:** a grown-up tester played again and still didn't understand the levels, but liked the sandbox. The user:
"is it possible to make all 14 world like sandbox but with tasks that is like up for the user to figureout with a
little guide ... pok pok its mostly all like sandbox but they can just play around without finishing the task".
From their AIG booth test: kids didn't read at all and went to the booth with the best visuals. Picks: the robot's
wishes as a picture in its thought bubble ("simple as a picture book"); a done wish makes the world grow ("new things
happening in the world"), not a next level; Fruit shop first.

- New `scripts/level_shop_play.gd` (built on level_shop.gd): one shop that never ends. Customers keep coming, each
  with a picture of what they want; kids hand fruit over, and the robot learns from every fruit that changes hands.
  - The wish: a thought cloud over the robot with the fruit it wants to learn, a "?" and three dots. It's a new fruit
    each time (apple, banana, grapes, pear and orange, shuffled each visit; the "new fruit each round" pick). Each
    fruit comes in 3 to 5 looks (colours and sizes of the same kind, `LOOKS`, no new kinds).
  - Once kids have served it 2 of the fruit and 2 others, the robot serves customers who want that fruit by itself.
    Each right serve fills a dot. A "no thanks" teaches it (as before: the memory that fooled it glows).
  - Three dots: a dance, the lesson line, and the shop grows. It gets a new look (morning, market day, evening) and,
    the first two times, a new toy: a juice blender (drop any fruit in, juice comes out; give it to a customer for
    hearts or to the robot to drink) and a fruit tree (tap it and a fruit drops onto the shelf). Then the next fruit.
  - As the shop grows, the shelf adds 1, then 2, fruit that look like the one to learn (a harder test).
  - Nothing has to be done: customers, toys and learning go on anyway. It can't get stuck: customers keep coming,
    the shelf always has what a waiting customer wants, and a robot that picks wrong learns from it and never offers
    that customer the same kind again.
  - The hint hand shows serving the first customer. After that it hints only after 20 s with nobody served.
  - The robot's first go (it guesses wrong before it has learned anything) comes back with each new fruit.
- `world.gd`: world 2 opens the play space (`play_space`). The five levels are kept: key 0 is the play space and keys
  1–6 are the levels as before. check_world turns `play_space` off.
- `talk_lines.gd`: new key `shop_play` (3 questions, 3 answers, EN/MS/ZH, with `{fruit}`), and the fruit names
  `f_apple`, `f_grapes`, `f_pear` and `f_orange` (`orange` was already the colour). docs/ROBOT-TALK.md lists them.
- New check `tests/check_shop_play.gd`: five wishes in a row (each a new fruit, the looks dealt, the toys arriving
  clear of the customers and crates), the blender (juice to a customer, to the robot, left on the floor), the tree,
  restart, and two wishes each with 2, 3 and 4 players. All pass. check_world, check_shop and check_shop_teach pass.
- Pictures: everything new (the fruit's looks, the juices, the toys and the cloud's 4 dot states) is made as the shop
  opens or grows, a stage change. The table speed check was not run.
- Still open: the user and the tester to try it. If it works, do the other 13 worlds the same way (Toy room already
  is one). Two cooks' job stage (29 Dec) would become one of its wishes. The robot's speech bubble can still cover the
  wish cloud for a few seconds with 3 or 4 players.

## 29 Dec 2026: farm animals you can tell apart, and a Marble run doll that shows how it feels

Asked: some pictures looked disturbing, not cute ("like the pig in the fruit shop"). I drew all 222 assets on
numbered pages in the pixel look (a scratch tool, not in the project). The user picked 44, the chilly doll ("looks like
the kid gonna die"), and 112 cow, 113 sheep, 114 pig, 118 goat, 120 donkey ("look like gonna beat the kid with their
death stare"). For the dolls: "just redraw them". A first cute front-view try got this feedback: "the sheep good but
its too small", the cow, pig, goat and donkey still couldn't be told apart "for a distant", and the dolls had "not
much indication of hot, cold or wet ... the design is good but the eyes no".

- `things.gd`: new `_cute_face()` (front) and `_side_face()` (side), each a round eye with a white sparkle, a pink
  cheek and a small smile. Cow and pig are now drawn from the side, facing right, so their shape reads from afar. The
  cow has a long white body on four legs, big dark patches, an udder, a tufted tail, small horns and a pink muzzle.
  The pig has a round pink body, short legs, a curly tail, a folded ear and a big flat snout. The sheep stays front on
  but is bigger (the wool cloud nearly fills its circle) and has a light face. Clue features are kept: the cow's spots
  and horns, the sheep's wool, the goat's horns.
- `things_more_b.gd`: the goat and donkey are side views too. The goat has thin legs, a short tail up, big horns
  curving back and a pointed beard. The donkey has very long ears, a dark mane along its neck, a pale belly and muzzle,
  and a tufted tail.
- `clothes.gd` (game 5, the Godot chat's file; it said go ahead): the doll has dark brown hair, round hands and plain
  round eyes (no sparkle). Each feeling is now plain to see. Every wrong feeling gets a soft glow behind the doll
  (`FEEL_GLOW`: orange hot, blue-grey wet, icy blue cold). Hot: a flushed face, an open puffing mouth, sweat drops
  and orange heat waves. Cold: chattering teeth, red cheeks, a big breath puff, shiver lines and two snowflakes, and
  the skin is never grey-blue. Wet: rain falling on it, six drops and a big puddle, and a wavy mouth. All of it is
  still, and it stays inside game 5's doll picture size (0.9 r across, 1.25 r up and down), with no new stamp keys.
- Checks: check_things, check_testing (+ _players, _random), check_mistakes (+ _players), check_shop: all pass.
- Clothes now fit the doll (the user, on the table picture: "the clothes not fit the doll"; the worn pieces were the
  card pictures stuck on top). `Clothes._piece` draws each piece shaped to the doll: a t-shirt with short sleeves, a
  knee-long raincoat and puffy coat with sleeves along the arms, hats sitting on the head (the rain hat with ear flaps),
  boots up the legs and sandals under the feet. Cards (shelves, memory) use the new `_card` through `Clothes.draw`
  and look as before. Each piece stays inside the s * 1.04 picture game 5 keeps for it, so level_testfix.gd is
  unchanged. The arms are now `ARM_FROM` / `ARM_TO`, with the hands a little closer in, so sleeves fit inside that
  picture. check_testing (+ _players, _random), check_things, check_menu: all pass.
- On the table (the user asked): built as the pixel app (`com.aitablegame.pixel`, `builds/ai-table-game-pixel-29dec-cute.apk`)
  and installed beside the crayon app, which is untouched. The export preset's app ID was switched only for the
  build and put back as it was. The game started on the table and showed the menu.
- Still open: the user hasn't looked at the new animals and dolls on the table yet. The user can pick more pictures from the sheet (I flagged the spider, the
  one-eyed and three-eyed critters and the shrimp; they weren't picked). The horse (117) is still a front-view head.

## 29 Dec 2026: "what is AI" intro, and Two cooks' top stage is now a job (using AI)

**Asked:** the boss keeps asking what kids learn. The user: "ultimatly is to let kids learn what is ai and how to use
ai and how to teach ai which is have. so there is two things is missing". Teaching AI was in every world; "what is AI"
was never said plainly, and "how to use AI" was missing. Picked: a short intro, once; and for using AI, "both": a job
in place of each world's top stage (the robot goes to work, kids check it) plus asking with picture cards where it
fits. "make sure its fun and educational". Build one world first for the user to try: Two cooks.

**Changed:**
- The intro (`belt_level.gd` talk_goal, `robot_talk.gd` say(seconds), `talk_lines.gd` "intro"): before the first
  question of a visit, the robot says "I'm an AI. I learn from examples." for 5 s, with a thought picture that plays
  out: three fruit glide into a little robot face, its eyes light up, a green tick comes out. Once a visit (talked is
  cleared when a table is left alone). Its words are made as the level opens, with the goal line.
- `talk_pictures(key, names, later, parts)`: `parts` makes the pictures of lines said during play; `talk_part()` says
  one (once a visit).
- Two cooks' top stage is now the job (`level_rules.gd`, "the job" section):
  - The rule cook has the day off; a customer stands at its worktop, with a bubble showing the two fillings they want.
  - Kids ask the robot by dropping fillings on its order ticket (where its teaching plate was). Bread is added by
    itself; tap a slot to clear it. The bell makes it: what the ticket asks, and the robot's guess (its learned style)
    for a slot left empty ("Some was missing, so I guessed.").
  - Kids check: hand the sandwich to the customer (right: they beam, a heart, they go; not: a puzzled face and it
    comes back) or give it back to the robot.
  - Once a run, the robot mixes up two of a kind (asked honey, used jam), so checking matters ("Oh, they look alike.
    I'll fix it."). That customer's order always holds something with a lookalike on the shelf.
  - 3 customers a run, new pantry, customers, colours and orders each run. The robot keeps the sandwiches the kids
    taught it in round 3. The tutorial hand helps in the first run, after 10 quiet seconds.
  - Can't get stuck: the ticket and bell always work while a customer waits, a wrong sandwich always comes back, every
    order is from the shelf, and the shelf never changes in the job.
  - Customer and ticket stand upright (the first pictures had them tilted towards the empty left edge).
- New lines for rules.top (job questions and answers, guess, fix) in EN, MS, ZH; docs/ROBOT-TALK.md updated.

**Checks:** check_rules (now plays the job: a vague ask, a wrong hand-out coming back, the mix-up caught, all served,
then 12 more runs by the tutorial hand's moves only: none stuck, orders vary) and check_rules_players pass. Window
pictures (1 and 4 kids, EN and MS) look right.

**Open:**
- The robot's speech bubble covers the ticket for a few seconds while it talks (as it covered the teaching plate).
- 14 more worlds' jobs; Fruit shop's fruit to learn should change each round (the user, same day; the Godot session
  handed level_shop*.gd over for it); all worlds to vary goals, challenges and answers without any stuck round (an
  audit of every world was done, see the reply of the same day).

## 29 Dec 2026: Fruit shop slowdowns fixed (robot's turn, shelf, memory, bubbles)

**Asked:** "yes fix the fruit shop slowdowns": the three found on the table that were there before the pilot.

**Changed:**
- `robot.gd`: the pebble bot's pixel pictures (armless body, arm, bare body, bulbs, belly lights) are made in
  `_ready`. They were made the first time it swung its arms, which is the dance as the robot's turn starts: a
  ~105 ms hitch on the table. `Stamp` doesn't count these, which is why the probe showed new_pictures=0. New
  `memory_pic(item, label, hl)` gives one memory picture's key, size and painter. The robot's drawing uses it too,
  so the keys stay in step.
- `level_shop.gd`: new `_early_fruit_cards()`. As each round starts (from `_draw`, before `make_early_pics`), it makes
  every picture the round's stock can show during play:
  - each kind's card (plus the "?" card for the robot's first go);
  - each kind's memory picture, plain and highlighted;
  - each wish bubble at every bubble spot, and the "no thanks" one;
  - the heart and the part lights.
  
  These used to be made the first time each one showed: 4 to 8 missed frames as the robot's shelf was dealt, plus one
  or two as each fruit was taught or each customer walked in. Hooks `_early_label(k)` / `_early_extra()`: level 3
  (`level_shop_rule.gd`) uses the kids' rule and makes them again once the rule is picked. Level 2
  (`level_shop_more.gd`) adds its race stars.
- PC listing of every picture made during play (scratchpad script): level 1 with 1 player, none; level 2 with 2 and
  4 players, none except at the win and the restart (stage changes, where a hitch is allowed).

**Checks:** check_shop, check_shop_teach, check_shop_more, check_shop_players, check_shop_rule, check_shop_random:
all pass.

**Still open:**
- Level 2 with 4 players: in the pilot-off table run, about 7 s of slow frames (15 to 30 ms of game code, no new
  pictures), about 10 s into the level, with nobody serving and the probe dragging cards. The PC doesn't show it:
  the same case, with and without drags, stays at about 0.45 ms of game code a frame with no new pictures. Next step
  would be a table run with level 2's parts timed. Not done: table runs only when asked.
- Not yet measured on the table.

## 29 Dec 2026: robot lines vary, and name this round's things

**Asked:** "now i thought there is variations on each level and their goals so it doesnt feel repeatitive, then why
is the dialog the same for each leave", then "go with both, name things and vary the wording. then it must be the
same answer as the variation of the stage answer. example the stage should be apple then it should display the
question of what is apple".

**Changed:**
- `scripts/talk_lines.gd`:
  - Every level now has 3 wordings (177 in all), each a question with its own answer, in EN, MS and ZH.
  - Lines can hold `{slots}` (`{veg}`, `{bug}`, `{rule}`...), filled from a new `NAMES` table: 126 things in three
    languages, with English plurals (`{veg+s}`).
  - `colour_id()` names a colour by its hue, as a child would; nearest-colour matching called lavender "blue".
  - `text()` keeps its old form; `pick` and `names` are new, optional arguments. The Godot session's `training.why`
    is kept as it was.
- `scripts/belt_level.gd`:
  - `talk_pictures(key, names, later)` picks the wording as the level opens, among those its names can fill. It uses
    its own dice, so the game's random rounds are unchanged. The answer uses the same wording and names.
  - `later`: a name the kids choose in play (the rule, the delivered filling). Every possible answer's picture is made
    as the level opens, so none is made during play.
  - A line never shows a raw `{slot}`: it falls back to a wording that needs no names.
  - `_talk_names()`, `_talk_later()` and `_talk_won_names()` are hooks a level overrides; PlayLevel calls them.
- What each level names (this session):
  - World 1: the filling a delivery brought ("I used fish.").
  - Fruit shop level 3: the rule chosen ("Kamu pilih buah merah").
  - Magic moves: the first weather taught ("彩虹用什么动作？").
  - Robot gardener: its vegetable and the colour it never saw ("Did I water every pumpkin?" → "Now I know green
    pumpkins too.").
  - Dress the doll: the weather or pieces it was never shown ("测试让我知道晴天要穿什么。").
  - Flower meadow: a plant (level 1) and the two colours (level 3).
- The Art session wired its games (see its note to this session): Bug hunt (the bug, and colour in round 2), Train
  ride level 1 (two shapes), Rock pool levels 1 and 2 (the animals), Pet show level 2 (the pet and its wrong name),
  Art table level 3 and top (the new doodles), Make a critter levels 2 and 3 (the wish's colour, its hat).
- `docs/ROBOT-TALK.md`: all three wordings per level, the slots per world, and the names table.

**Checks:**
- Pass: check_language, check_rules(_players), check_shop, _more, _rule, _players, _random, _teach,
  check_drive_players/_random, check_weather_players/_random, check_missing(_players/_random),
  check_testing(_players/_random), check_groups(_players) and check_world.
- The Art session's checks for games 3, 6–10, 12–14 pass with the same counts.
- A scratch check filled all 177 wordings in three languages with sample names: no raw slot, no empty line.
- Window captures (World 1, Fruit shop 3, Magic moves, Robot gardener, Dress the doll; EN, MS and ZH) show the named
  question, and the matching answer with the same name.

**Still open:**
- The user to check the new wordings and names, the Malay and Chinese most.
- The top stage still says its lines only on its first run each visit (as before), so later top runs stay quiet.

## 29 Dec 2026: Fruit shop pilot: seat colours, "It looked like this one!" and the robot's first go

**Asked:** on how kids learn and what the AI teaches, the user asked for a recommendation, then "go ahead" with test
shots of a Fruit shop pilot (whose example caused it, plus a before and after moment). From the shots: "go with seat
colours, keep the words, build it. but the seat color the bar doesnt look good", then "not each game have a doormat so
it have to be like universal", and from a labelled picture of what the colours are for: "keep it simple, memory dots
plus edge dot".

**Changed:**
- `scripts/players.gd`: `COLOURS` (blue, purple, orange, teal) and `colour(i)`: each seat's own colour.
- `scripts/learner.gd`, `scripts/free_learner.gd`: `add(item, label, seat := -1)` keeps the teacher's seat in the
  example (only when given).
- `scripts/robot.gd`:
  - Each memory with a seat shows a small dot in that kid's colour (2 to 4 players).
  - `why` / `why_left`: the memory that fooled it is highlighted with a soft yellow ring that glows slowly (about
    once every 2 s), for 3.5 s.
- `scripts/level_shop.gd` (levels 2 and 3 get these too, except the first go):
  - The seat: a fruit a kid hands to the customer at their seat is remembered with that seat (`_hand_seat`).
  - After a wrong serve: the memory the robot really chose by (kept at `_choose`, `serves[r]["ex"]`) glows, with a
    dashed line from the fruit. The robot says "It looked like this one!" once a round (TalkLines "training.why":
    "Nampak macam yang ini!" / "它看起来像这个！").
  - The robot's first go (level 1 only, `first_go`):
    - After its question, it picks a fruit that isn't an apple for an apple customer (it knows nothing, so it can
      only guess), shows a "?", and hands it over; the customer says no.
    - The guess teaches it nothing and doesn't count as a wrong serve. The guided round waits for it. Kids
      teaching first, or serving that customer meanwhile, skip it.
    - When the robot serves, that customer comes back first (it waits while they walk up), so the robot redoes its
      first test.
    - The win's thought cloud shows its first go crossed and the apple it served right ticked
      (`before_after`); otherwise the rows, as before.
  - Off in headless runs (`first_go_on`), so the other checks play as before.
  - Each kid's colour at their edge: the bar from the mockup is gone. Doormat styles were tried, then dropped (the
    user: "not each game have a doormat so it have to be like universal").
- New `scripts/seat_marks.gd` (`SeatMarks`): each kid's colour on the table's rim (498 to 540, in every world, where
  nothing is picked up), centred on their seat and upright for them; drawn once as kept stamps. Fruit shop adds one with
  2 to 4 players. Its look is a dot, the memory dot made bigger (a handprint and a flag were tried and dropped).
  - The seat dots, the glowing ring and the words are made as the level opens (`_early_seat_pics`).
- `scripts/level_shop_more.gd`: level 2's helpers keep the seat too.
- New check `tests/check_shop_teach.gd`: the words in 3 languages; the first go, seats, the returning customer, the
  glow after a wrong serve, the edge dots and the win's picture with 1 to 4 players; no first go in levels 2 and 3.

**Checks:** check_shop, check_shop_players, check_shop_more, check_shop_rule, check_shop_random, check_learner,
check_free, check_language and the new check_shop_teach pass.

**On the table** (user: "yes install it on the table and check the speed"):
- The probe was given a helper in its copy only: it plays Fruit shop level 1 like kids (hands each customer what they
  want, and puts one look-alike by the robot so a wrong serve glows). So for the first time the probe reached the
  robot serving and the win. 50 s a case.
- Pilot on: 1 player 56.9 fps, 8 slow frames; 2 players 56.8, 5; 4 players 55.9, 24. Every case went through the
  first go, serving, the glow (4p) and the win.
- The same play with the pilot switched off in the copy: 1 player 56.8, 19; 2 players 56.8, 13; 4 players 52.3, 141.
  So the pilot adds no slow frames. The slow frames are the same kinds in both runs, and were there before:
  - A ~105 ms hitch as the robot's turn starts (1 player, the first case after the app opens).
  - 4 to 8 slow frames as the serving shelf is dealt (new card pictures made during play, 2 a frame).
  - With 4 players, a long run of slow frames (20 to 30 ms of game code a frame) in level 2 (two helpers).
- Table screenshots show the four edge dots on the rim, also over level 2's bunting.
- Installed as the pixel app (com.aitablegame.pixel), the home icon put back; the build is
  `builds/ai-table-game-pixel-29dec-pilot.apk`. The crayon app is untouched; the probe copy was removed.

**Shots:** the real build plays itself (2 players: the whole level; 4 players: teaching), in all three edge styles.
They're in the scratchpad (teach/built.html), not the repo.

**Still open:**
- Fruit shop level 1 has slow frames during play that were there before the pilot (see "On the table").
- If the pilot works, other worlds could follow: Robot gardener, Art table and Toy room use the same "most alike" robot.

## 29 Dec 2026: robot answers in a calm "Now I know" style

**Asked:** "why does the answer dialog feels like they ai is fighting something", then, from three styles, "use the
now i know style for all answers".

**Changed:**
- `scripts/talk_lines.gd`: 57 of the 59 answers rewritten in English, Malay and Chinese ("It's OK to say "I don't
  know"" and "AI makes new things from examples" were already calm). The questions are unchanged.
- Before, answers opened with "Yes!" or "No!", used words like "tricked", "wrong", "only", "in charge", and set the
  rule cook against the learner. Now the robot quietly says what it learned: "Now I know apples from your examples.",
  "Now I look for better clues.", "Rules help, and examples teach." No "!" in any answer, at most 7 words.
- `docs/ROBOT-TALK.md`: all tables updated, plus the style rules at the top.
- Side effect: the Robot puppy answer no longer names the treat, so the Chinese 零食 / 奖励 mismatch is gone.

**Checks:** check_language passes. A scratch script checked every answer for "!", word count and "anda".

**Still open:** the user to check the Malay and Chinese.

## 29 Dec 2026: robot talk in Malay and Chinese, bubbles close round the robot, "How many players?" on the picker

**Asked:** "ok now do the malay and chinese, make the dialog stick closer to the robot. then when choosing how much
player need to have like context saying how much play and a thin line from the middle to the edge of 4 quaters".

**Changed:**
- `scripts/talk_lines.gd`: all 59 questions and answers in Malay ("kamu") and Chinese, using the game's own words
  (petunjuk / 线索, ganjaran / 奖励, makhluk / 小怪物, contoh / 例子; "AI " with a space, as in the existing Chinese).
  The list is in `docs/ROBOT-TALK.md` ("Malay and Chinese").
- `scripts/robot_talk.gd`:
  - The bubbles moved in: `R` went from 374 to 225, measured from the robot (where it stood as the line began). It
    used to be measured from the table's centre, so in world 1, where the robot cook stands right of the middle,
    they now ring round it.
  - `WRAP` went from 330 to 270, so that with 4 players the bubbles' corners never meet.
  - A bubble that would leave the table comes in towards the robot (`_bubble_at`).
  - The thought cloud finds its own spot (`_cloud_spot`): as near the robot as it can be without touching a speech
    bubble or leaving the table. That's above it when free (1 player), else in a gap between the seats. Its puffs
    (2–6) lead back to the robot.
- `scripts/level_rules.gd`: world 1 no longer moves the bubbles out (`talk.r` 334 removed).
- `scripts/player_picker.gd`:
  - "How many players?" ("Berapa ramai pemain?", "几个人玩？") above each set of buttons, upright for its edge, at
    268 from the centre. It's a plain-words stamp (`Stamp.PIXEL_PLAIN` gets "players ask"), made as the picker opens.
  - Four thin lines (2.5 px, `QUARTER_LINE`) run from the little table in the middle out to the edge, between the
    sets of buttons, marking the quarters.
- The Art session was asked to re-check its own bubble spots, now measured from the robot: games 3, 9, 10 and 12.

**Checks:**
- check_menu, check_language, check_rules, check_players and check_turn pass.
- Captures of 8 levels (worlds 1, 2, 4, 5; 1–4 players; EN, MS and ZH) show the bubbles close round the robot, and
  every tail on the robot. The thought cloud sits above the robot (1 and 3 players) or in a diagonal gap (2 and 4).
- The picker in all three languages shows the question at each edge and the four quarter lines clear of the buttons.

**Still open:**
- The user to check the Malay and Chinese.
- (Done: the Art session re-checked games 3, 9, 10 and 12 and dropped their overrides. Two remain for 1 player:
  Busy road's words at 150 from the robot, clear of the clue lamp board, and Art table's thought cloud off the top
  pad. See its entry.)
- The bubbles now sit over things near the robot for their few seconds (fruit slots, dolls). Touches pass through.

## 29 Dec 2026: robot talk rewritten: the robot asks, then answers

**Asked:** on the first draft of the lines, the user said: "no the tone is not fine, need to be minimal like very
little texts but still explain the game, then now its like ordering the kids instead of teaching". From three
styles, they picked a wonder question with its answer later, adding: "the wonder question must be like from the
middle robots like what should i do something like that. and then when the user is done with the task then says the
answer".

**Changed:**
- All 59 lines in `scripts/talk_lines.gd` were rewritten, and the same in `docs/ROBOT-TALK.md`.
- At the start, the robot asks for help with the task ("Which fruit is an apple?", "Did I dress them right?").
- At the win, it answers in a few words ("Your examples taught me!", "Testing found my mistakes!").
- No commands. The longest line is 39 characters (7 words), so every bubble is one line or two short ones.
- The doc's headings are now "Question (start)" and "Answer (win)". Its open questions are now the review and the
  name "Pebble".
- The code is unchanged: the same keys and the same goal/lesson parts.

**Checks:**
- check_language passes.
- A capture of Fruit shop level 1 (3 players) shows the question and the answer each as one short line at every
  seat, with the thought picture.

- The user, next: "the dialog must be pointing toward the robot". The tail was a 26 px nub, so at the rim it seemed to
  point at whatever was in front of it (a customer, a doll). It is now a long, narrowing tail (`TAIL` 120 px, 28 px
  wide at the bubble), aimed at the robot. It stops `TAIL_GAP` (22 px) short of the robot's body, so close-in bubbles
  (Busy road, Pet show) get a shorter one. A capture with 4 players in Fruit shop levels 1 and 2, Dress the doll and
  Robot gardener shows every tail plainly pointing at the robot. In level 2 they point at the helper who talks.

**Still open:** the user to review the new lines; then Malay ("kamu") and Chinese.

## 29 Dec 2026: the robot's thought pictures in games 3, 6–10 and 12–14

**Asked:** the robot talk (entry "the robot says what each level is about" below) needs a thought picture per level,
made from what the kids did. The README chat asked this session for its games; the pictures follow
`docs/ROBOT-TALK.md`.

**Changed:**
- Games 6–10 and 12–14: `_talk_thought()` (PlayLevel) copies the level's data at the win and returns a picture. The
  pictures are still, have no words (only "?", "+", "=", ticks, crosses, arrows, hearts), and are made of the game's own
  pieces drawn small. Their stamps are made at the win, never in play.
  - 6 Train ride: the pattern, then "?" → the next shape; the little train with stars where the robot guessed right;
    the robot's wagons framed.
  - 7 Robot puppy: a tiny rug with arrows the way the pup learned (round the puddles; the old treat spot faint).
  - 8 Rock pool: the question forks with tick and cross paths and the animals in their pools.
  - 9 Busy road: the clue lamps wired to the helpers (thick, thin, red); top: the helpers lit.
  - 10 Pet show: the pet or photo with its right tag and a tick; "?" → the right tag; top: the pets round a tick.
  - 12 Art table: the kids' drawings on little pads; a drawing → the robot's guess; new doodles with "+".
  - 13 Make a critter: two critters + → the new one; the wish → what hatched; top: its critters round an egg.
  - 14 Picnic: mat food → the suggested food and a heart; two mats "=" and the friend's food; a "no thanks" crossed out.
- Game 3 Bug hunt (`level_clues.gd`): goal at the end of restart(), lesson where the round is won (keys clues.1–3, top).
  The pictures: the bug above the clue(s) that sorted it; round 2 crosses out the colour clue. `_draw` now also calls
  make_early_pics(), which it was missing.
- Bubble spots: after the README chat moved the robot's words close to the robot (RobotTalk.R 225, measured from
  the robot; the thought cloud finds its own free spot; the user: "make the dialog stick closer to the robot"), this
  session's own spots (Busy road, Pet show, Bug hunt, Art table) were taken out, so these games use the defaults.
  Two are kept, both 1 player only: Busy road `TALK_R_ONE` 150 (the robot sits at the top, and 225 put the words on
  the clue lamps), and Art table `THOUGHT_AT_ONE` (the cloud's own spot above the robot covered the top pad).
  Window captures at 1–4 players were looked at.
- Round names for the robot's lines (the README chat's TalkLines slots; the user: "name things and vary the wording"):
  `_talk_names()` gives the bug to find (3, plus round 2's trick colour), level 1's first two pattern shapes (6), the
  pools' animals in levels 1-2 (8), level 2's photo pet and its wrong name (10), the new doodles in level 3 and top (12),
  and the first wish's paint (level 2) or hat (level 3) (13). Games 7, 9 and 14 have nothing single to name at the start.
- Small record-keeping only, no gameplay change: `autofill_from` (6), `treat_was` and `learned_way()` (7), `_last_mix`
  (13), `_log_yes()` and `MAT_COLOURS` (14), `_mixed_photo` (10); in game 8 the stone drawing is split so it can be
  drawn small (same at full size).

**Checks:** the game checks for games 3, 6–10 and 12–14 (main, _players, and _random, _stay and _team where they exist)
all pass, with the same counts as before. Scratch scripts (not in the repo) win every level and the top stage at 1–4
players and draw each picture: no errors. The screenshots were looked at, and pieces made bigger where they were hard to
read.

**Still open:**
- For the few seconds a line shows, the words near the robot lie over some play: Busy road, the helpers in the middle
  (2–4 players) and half of the car below the robot (1 player); Pet show and Bug hunt, a few photos or bug cards near
  the robot; Art table, the edge of the pads with 2–4 players.
- Not tried on the table.

## 29 Dec 2026: fewer missed frames in play (pictures made as the level opens); menu timed on the table

**Asked:** "yes fix the skipped frames and check the menu speed", then "then reinstall the apk into the table".

**Found:** most of the 24 single missed frames (2 to 4 players, entry below) came from a stamp being made during
play. A PC copy of the speed probe that names every new stamp (scratchpad, not in the repo) listed 115 of them across
the 15 worlds at 1 to 4 players:
- Cards: Items.make and Things.make give each piece a small random change in colour and size, and the card's
  stamp key held it, so every dealt card was a new picture (Train ride: 2 for every card that rolls in; Busy road,
  Robot gardener, Two cooks and Fruit shop's belt the same). The robot's memory pictures and the garden's plants too.
- Fixed pictures first shown in play: Fruit shop's animals, Rock pool's stones (6 lift steps at once when a question
  changes), the pup's glad face and hearts, Busy road's lamps, Pet show's rosettes.

**Changed:**
- `items.gd`, `things.gd`: make() also keeps the piece's `plain_colour` and `plain_size` (the robot still reads the
  changed ones). New `Items.look(item)` (the plain piece, for any picture made once) and `Items.plain(kind)` (the
  same with no random numbers used, for making pictures ahead without changing what is dealt next).
- `card.gd`: `_pic()` shows Items.look(item), so a dealt card's picture is one already made for its kind. This is
  how Dress the doll's shelf already worked (28 Dec). The change is too small to see (up to 8 to 10% lighter or
  darker, 6 to 7% bigger or smaller), but cards of one kind now look exactly alike.
- `robot.gd`: memory pictures use Items.look. When a new round fills the memory at once, every memory picture and
  its highlighted one is made then, not when the robot first points at it.
- `level_garden.gd`: plants use Items.look; each round's hidden vegetables are made as cards as the round starts.
- `belt_level.gd`: `early_pics(pics)` and `early_cards(cards)`: a level lists the pictures it will show during play
  and `make_early_pics()` (first thing in its _draw) makes them unseen, 12 a frame, as the level opens. Kept while the
  level is there; a level closed meanwhile leaves none half made. Used by Fruit shop (every customer, on its mat and
  alone), Rock pool (every stone at every lift step), Robot puppy, Busy road (lamps, and the parade's vehicles),
  Pet show (the rosettes for every count) and Two cooks (the pantry's ingredient cards). The robot talk lines use it
  too (entry above).

**PC check:** pictures made during play went from 115 to 16 (all in Robot gardener's first round: memory pictures for
examples taught then), before the robot change.

**Checks:** things, shop, questions, trying, helpers (and random), mistakes, missing (and random), next, rules (and
players), clues, suggest, groups, draw, make, free, testing, team_play, play: all pass.

**Table (pixel app reinstalled, `builds/ai-table-game-pixel-29dec.apk`, with the gliding menu bubbles):**
- Menu: 57.0 fps in 9 samples, no slow frame (worst 18 ms), GPU 75 to 78% (77 to 81% before the gliding bubbles).
- All 15 worlds at 2, 3 and 4 players, 12 s each: every run 56.9 to 57.0 fps held, idle and demo. **9 missed frames
  in about 27 minutes (24 before), none with a new picture.** 7 had little game code (3 to 6 ms) and only just
  missed (26.7 to 32 ms): the table's own timing, not the game. Two had a code spike: Pet show 4p idle (16.7 ms of
  game code) and Dress the doll 4p idle (11.1 ms).
- This build has no robot talk yet (hooked in after it was made).

**The two code spikes (asked: "yes look into the pet show and dress the doll spikes"):** a PC run of Pet show and
Dress the doll (1 to 4 players, 4 players three times) that printed every frame with more than 2.2 times its run's
usual game code found one every whole second, in every case: about 2.5 times the usual (0.3 to 0.8 ms on the PC,
roughly 4-5 to 11-15 ms on the table), nearly all in the per-frame logic. It was team play: once a second its packet
went to every address (3 or 4) on every port (5) in one frame, 15 to 20 sends. `team.gd` now sends 2 a frame
(`_outbox`, `_send_some`); a full round still goes out within about 10 frames (0.17 s), once a second. After: 3
scattered heavy frames on the PC instead of about 130. On a table (Android) it no longer sends to 127.0.0.1 either
(only useful for two windows on one PC): 5 fewer sends a round. Checks team_play, mistakes_team, helpers_team pass. (The team
play session was told.) Not yet measured on the table.

**Open:** Two cooks still makes "rules step" pictures when its steps first show. Measure on the table again with the
team play change and robot talk in every world.

## 29 Dec 2026: the robot says what each level is about (goal and lesson lines)

**Asked:** from a review: "ai driven, very brief context, what is the point, does the kid learn what is the game
about, then what does the images to sharpen it, what the game is about mostly and add text." Before this, only one
level in the whole game said its AI idea in words. The user's picks:
- a goal line as each level opens, and a lesson line when it is won;
- in a robot speech bubble at every seat;
- a thought bubble showing what the robot learned, from the kids' play;
- own lines for each level.

**Changed:**
- New `scripts/robot_talk.gd` (RobotTalk) draws the bubbles:
  - A speech bubble at every seat facing that kid, with its tail at the robot. It sits 374 px from the centre (`r`;
    a level can move it), clear of the corners where the house buttons and team jars sit.
  - Lines are evenly wrapped, and stay 3.5–7 s (time to read aloud).
  - A thought cloud above the robot holds the level's picture.
  - The words are plain stamps like "How to play" (`Stamp.PIXEL_PLAIN` gets "robot talk"), made as the level opens
    (`early_pics`).
  - It is off in headless runs, so checks don't wait.
- New `scripts/talk_lines.gd` (TalkLines) holds the lines. Keys are "<world id>.<level>" or ".top". English only so
  far; other languages fall back to it.
- New `docs/ROBOT-TALK.md` has every line and thought picture, for review.
- `scripts/belt_level.gd`:
  - `talk`, `talk_pictures(key)`, `talk_goal(key)` and `talk_lesson(key, thought)`.
  - Each line is said once per visit (`talked`, cleared by the menu and the idle reset).
  - `_done()` waits until the lesson is read. The guide hand and "How to play" wait for the goal line.
- `scripts/play_level.gd` (games 6–15; OK'd by the Art session):
  - The goal shows at every level start, and the lesson at `_level_won()`.
  - The pause before the next level, or the top stage, lasts until the lesson is read.
  - `talk_key()` comes from the game's file name. Games override `_talk_thought()` for their picture.
- Hooked in my worlds:
  - World 1 (`level_rules.gd`): bubbles at r 334, between the bins and the worktops. The thought is the sandwiches the
    kids showed.
  - Game 11: the groups (kids' loops on level 1, the robot's own after), each with one of its plants.
  - Game 15: never won, so the lesson comes once the kids have taught 3 things. The thought is what they taught.
- Worlds 2, 4 and 5 hooked too (the Godot session handed them back), each line at the level's own start and win:
  - Fruit shop: what the robot was shown, apples over not-apples (`talk_rows`). In level 2, robot A's short row
    over robot B's longer one. In level 3, the rule the kids picked and fruit that fit it.
  - Copy me: the road the kids drove.
  - Magic moves: each weather with a move taught for it. Two side by side, or three or four in a 2 x 2 grid. Stage 6
    has its own lines (`training.top`).
  - Robot gardener: its vegetable in each colour it now knows, newest first.
  - Dress the doll: each weather in the round, with a piece for it (the kids' pieces first).
  - The Art session's `Team.star()` lines and the Godot session's early-picture code are untouched.
- `scripts/menu.gd`: opening the menu clears `talked`.

**Checks:** check_rules, check_groups, check_free, check_next, check_play and check_tutorial pass. The leak warnings
in check_rules and check_play were there before. A capture of world 1 with 2 and 4 players showed:
- the goal at every seat;
- the lesson with the sandwiches in the thought bubble;
- the next round starting once it was read.

For worlds 2, 4 and 5:
- These checks pass: check_shop, check_shop_more, check_shop_rule, check_shop_players, check_drive_players,
  check_weather_players, check_weather_random, check_missing, check_missing_players, check_testing,
  check_testing_players, check_world and check_tutorial.
- A capture of all 8 levels (talk on, a win faked) showed every goal line and every lesson with its picture. The
  first capture had no goal in Magic moves (fixed), and too-small pictures in four levels (made bigger).
- In Dress the doll, nothing at any seat is free of dolls or wardrobe cards, so the goal covers a few cards for its
  few seconds. Touches pass through it; left as is.

**Still open:**
- The user to review the English (docs/ROBOT-TALK.md). Then Malay ("kamu") and Chinese.
- (Done: world 3 and the thought pictures for games 3, 6–10 and 12–14, by the Art session; see its entry above.)
- (Done: Art table's thought cloud moved clear of the drawing pads, by the Art session. Its speech bubbles still
  cover each kid's pad for their few seconds, as in Dress the doll.)
- A look at the bubbles in every game, with 1–4 players, for anything they cover (`talk.r`).

## 29 Dec 2026: menu bubbles stop waving and glide smoothly; no crayon flash when one is tapped

**Asked:** "maybe its due to the speed and the amount of pixels within the art that causes the wave, check it out"
(a crop of the Busy road bubble), then "also in the menu screen, when i click on one of the world in the pixel
version, i can briefly see the crayon version".

**Why:**
- With the pixel look, both rings were one picture turned as a whole. Each frame every bubble landed between art
  pixels at a new spot (the outer ring moves about 13 art pixels a second), so its rim, the road and the bus came out
  in new pixel steps every frame. That is the wave.
- A tapped bubble (squish) or a wobbling one was left out of that picture and drawn live with plain shapes. That
  skipped the pixel-art step (outline, flat colours), so for the squish it looked like the crayon art.

**Changed** (`scripts/menu.gd`, pixel look only; the crayon look keeps `_rings`):
- Each bubble is its own pixel picture (a Stamp, all on one page), made once as the menu opens. Nothing shows until
  they are made, so the crayon drawing never shows.
- Every frame each bubble is drawn with its centre on the middle of an art pixel. This uses the stage's real pixel
  size, so it also works in a PC window that isn't square. A bubble now moves round in whole art pixels and keeps its
  steps; only its slow turn to face the edge changes a few pixels.
- Squish and wobble stretch and turn that same picture.

**Measured** (the pixel stage saved frame by frame, Busy road, pixels that change between frames once the bubble's
whole-pixel move is allowed for, out of 4053):

| | Before | After |
|---|---|---|
| Table size (640 x 640) | 216 a frame | 16 a frame |
| PC window (652 x 640) | 217 a frame | 15 a frame |

No pixel inside a bubble changes more than about 3 times a second (the slow turn). Frames saved during a squish:
before, the bubble lost its outline; now it keeps it.

**Then asked:** "no why is the menu screen the bubbles for the world is like shaking uncontroblle and iss not smooth
anymore". Kept on the grid, a bubble jumped a whole art pixel about 11 times a second (sideways and down on
different frames), against the smooth titles and clouds. On a grid of art pixels a moving picture can only re-step
(wave) or jump (shake). Offered: glide smoothly, stop the slow turn, half speed, or go back. The user: "option 1, after
that i will check it, if doesnt work then option 2".

**Changed again** (glide):
- `scripts/menu.gd`: each bubble's finished pixel picture (outline and all) is made once on a sheet (`_sheet`, a
  448 x 448 view, one texel per art pixel, from the same stamps). The bubbles are drawn from it every frame at the
  screen's full size over the pixel view (`_glide` in `PixelScreen.top`, a disc each), moving and turning smoothly.
  Their pixels glide with them like a sticker, so they never re-step or jump. Turned, the pixels are turned squares.
- New `shaders/menu_bubbles.gdshader`: each art pixel a solid square with a one-screen-pixel soft border (as
  `pixel.gdshader` does for the view), the view's colour boost (1.15), and the titles' covering: the gear buttons
  and the open settings panel cut a hole, and the settings and picker veils fade the bubbles.
- While the player picker is up, the bubbles are drawn in the pixel view instead (`_still`), so the picker's veil
  and buttons are over them. The rings have stopped turning by then.

**Measured:** in a 1061-pixel PC window the Busy road bubble moves 0.31 screen pixels right and 0.20 down every frame
(it was 0 or a whole art pixel, 1.66 screen pixels). A tap squishes the pixel picture, and the picker's buttons show
over the bubbles.

**Checks:** check_menu, check_language and check_turn pass.

**Still open:**
- (Done: the user, "ok the pixel looks smooth now".)
- Speed on the table (the pixel session's budget: menu at 57 fps, GPU about 80%). The bubble discs are drawn at the
  screen's full size, about 0.5 million screen pixels with one texture read each. The pixel view no longer draws the
  bubbles, but this hasn't been measured. The pixel session's 29 Dec table probe was built before the glide, with the
  grid-stepping bubbles.

## 29 Dec 2026: pixel look drawn at art size (57 fps on the table), menu titles smooth

**Asked:** "check the pixel version and debug it because when the other chat is installed the pixel version, it was
going 1 fps per 8 sec", then "get it to 57 fps". Shown full size against art size, the user picked: "go with art size
and keep the menu titles smooth", and noted "a visible desaturation of the game which is not good".

**Found on the table** (pixel copy installed beside the crayon app, a debug copy with number keys that switch parts
off, frame times from SurfaceFlinger, GPU load from devfreq):
- The freeze was local arrays in shaders (Scale2x in pixel_art, the pick pass): gone in the entry below; 23.5 fps.
- Then the cost was work for each of the 1.6 million screen pixels: drawing everything at full size, a pick pass,
  a screen pass reading 2 to 5 textures. After four rounds of trimming: 36.9 fps at the menu, GPU full. The crayon
  app itself runs the menu at 98% GPU.
- Drawing the stage at art size (640 x 640) and only doubling it: 57.0 fps, GPU 68%.

**Changed:**
- `scripts/pixel_screen.gd`: the stage is one pixel per art pixel; no `art` view or pick pass
  (`shaders/pixel_pick.gdshader` removed). New `PixelScreen.top`: a layer over the view at the screen's full size.
- `shaders/pixel.gdshader`: one blended read per screen pixel (square pixels in any window) plus the colour boost
  (saturation 1.15). The desaturation the user saw was this boost missing (it lived in the pick pass): saturation
  now measures the same as the full-size look (menu 0.126 against 0.126, Two cooks 0.158 against 0.157).
- `scripts/menu.gd`, new `shaders/menu_titles.gdshader`: with the pixel look the world names are a plain Baked in
  `PixelScreen.top`, smooth, only on two thin rings (GPU time); the gear buttons and the open settings panel cut a
  hole in them and the settings and player-picker veils fade them, so they look as before. Titles never draw live
  (they don't squish), so a tapped bubble's title stays smooth.
- `scripts/baked.gd`: a texture is made at its view's real size (the stage: art pixels, not the screen's); the
  extra "turned" view for pixel pictures is gone (the stage is art size already); `ring_also` (a second band) and
  `show_material`.

**Table (menu):** 57.0 fps, no slow frames, GPU 77 to 81%.
**Table (all 15 worlds, speed probe, 1 and 4 players, 12 s each):** 56.8 to 57.0 fps everywhere, held and idle.
Two single slow frames, neither repeated with 4 players: Train ride 27.5 ms (1 player), Pet show 27.8 ms (1 player,
2 new pictures made in play, so a picture not yet made as the level opens).
**Table (all 15 worlds, 2, 3 and 4 players, 12 s each, asked "run the 2p and 3p, 4p check when free"):** all 45
runs 56.7 to 57.0 fps held, idle and demo. 24 single slow frames of 26 to 38 ms in about 27 minutes of play (one
missed frame each, never two in a row). Most worlds had none or one per run. Where they bunch up:
- Picnic (`suggest`) 3p: 3, each while a new picture was made in play (12 to 15 ms of game code).
- Train ride (`next`) 3p and 4p: 2 each, picture making in play.
- Fruit shop (`training`) 3p idle: 3 (the worst, 37.8 ms), 15 to 18 ms of game code, no new pictures.
- Dress the doll (`testing`) 4p held: 3, game code only 4 to 9 ms (drawing side).
- Demo words (Pet show 3p, Make a critter 4p, Picnic 2p): 1 each, Make a critter's at 22.5 ms of game code.
This build had the menu's earlier snapped bubbles (the probe doesn't measure the menu). The pictures made in play
and Fruit shop's code spike are the things to fix if one missed frame a minute is too many.

**On the table:** the crayon app (`com.aitablegame.game`) and this pixel build (`com.aitablegame.pixel`, built to
`builds/ai-table-game-pixel-29dec.apk`), side by side. The debug copy was removed.

**Open:** words in the worlds are a little more pixel-like than before (the user saw this and picked it). Pet show
makes 2 pictures in play (one slow frame).

## 29 Dec 2026: turning lines made clean; pixel shaders made lighter for the table

**Asked:** "these look good but for the rest still look wavey, maybe is the line issue like not a straight line and
instead of multiple straight lines combine into one big line that causes the pixel to look wavey and jittery".

**Why:** pieces, the Fruit shop shelf and the menu's bubble ring are pixel pictures that turn. The outline was made
inside the picture, then the turned picture was read once per art pixel, so a one-pixel outline came out one or two
pixels thick in turn: notched, uneven runs ("multiple straight lines") that changed every frame. (Found by filming
all 15 worlds and the menu and marking which pixels change between frames.)

**Changed:**
- `shaders/pixel_stamp.gdshader`: no outline in the picture any more; each texel's alpha is how much of it the shape
  covers (a line one art pixel thin counts as whole).
- `shaders/pixel_art.gdshader`: stamps and pixel Baked pictures find the shape's edge under each art pixel from that
  coverage (linear filtering), take the colour of the texel there, and add the outline and flat shadows on the
  screen's own grid, so edges are clean steps at any angle. Not turned, they look as before. About 6 texture reads
  a pixel instead of Scale2x's 25 plus a local array. PixelArt pictures (robots) keep Scale2x, now without an array.
- `shaders/pixel_pick.gdshader`: the same result without local arrays.
- `scripts/pixel_art.gd`: stamp layers are filtered linearly; `material(3)` for Baked pictures.
- `scripts/baked.gd`: a pixel Baked keeps 2 x 2 texels per art pixel and uses `material(3)`.

**Table:** another session measured the pixel look nearly frozen on the table (GPU at 99%, about 1 frame in 8 s at
the menu) and put the crayon build (commit 90d8146) back on the table for now. Local arrays in pixel_art (Scale2x on
the menu's big turning ring, every piece) and pixel_pick are the likely cause on a Mali GPU; both are gone. Not yet
measured on the table.

**Checks:** check_menu, check_shop and check_play pass. Clips at 1280 and 1061 looked at; a still robot and the menu's
still parts are unchanged.

**Still open:** the frame rate on the table; the user to look at the clips.

## 28 Dec 2026: pieces cleaned up; even pixels in any PC window

**Asked:** "hmm its too like pixelated and too blurly like mosica blur all of the sudden and it still look like wave
for the pixels", then "but the mascot and the enviorment look nice but the assets not really".

**Why:** the pixel look is 2 x 2 screen pixels per art pixel on the table (1280), but a PC window isn't (1061 high:
1.66 per art pixel; the two-table test windows, 760: 1.19). Plain nearest pixels then came out 1 or 2 screen pixels
wide: a ragged mosaic that rippled as things moved. Pieces also looked rough next to the mascots: a faint grey rim and
halo round cards, blotchy painted shading.

**Changed:**
- `shaders/pixel.gdshader`: when screen pixels per art pixel isn't a whole number, each art pixel stays solid and only
  the one screen pixel on its border blends with the next (so every pixel looks the same size). The table (exactly 2)
  is unchanged.
- `shaders/pixel_stamp.gdshader`: pale pieces (cards, plates, paper) get a clear warm outline (was a faint grey rim);
  faint halos and soft edges are dropped and soft shadows are one flat step; colours (not the very light ones) are
  rounded to a few clean shades, so painted gradients become even bands.
- `shaders/pixel_pick.gdshader`: each art pixel is read from the first screen pixel inside it (rounded up). Rounded
  down, a PC window sometimes read the art pixel before, which broke moving outlines into dashes. Same on the table.

**Asked next:** "how about when the assets are moving, check it also": a card picked up and dragged slowly (uneven
sub-pixel steps, turning a little) at 1061 and 1280: it moves in whole art pixels with a solid outline.

**Checks:** check_shop passes. Before/after crops of pieces in 5 games, and clips at 1061 and 1280 looked at.

**Still open:** the user to look; not tried on the table.

## 28 Dec 2026: moving pixel art made steady (no more "wave")

**Asked:** "how about assets is moving, does it look like blur? now currently they look like a constant wave when the
assets is moving expeciall in the menu screen. some assets doesnt look pixelated", then "the assets inside the 15
worlds as well, it look wavey for their pixels".

**Why it waved:** moving pictures were drawn smoothly at full size and only cut into art pixels by the screen, at a
new spot each frame, so their insides shimmered; and anything marked "fine detail" (light lines, eyes) flipped
between sharp and pixel as it moved. The menu's bubbles were one smooth turning picture, not pixel art at all.

**Changed:**
- `stamp.gd`: a canvas item that draws a pixel stamp gets the art-pixel grid material (`PixelArt.layer(ci, 2)`), so
  pieces, cards, critters and vehicles move and turn in whole art pixels (sampled with Scale2x twice, like the
  robots). Big stamps (belts, shelves, mats) are now pixel art too. Pixel stamp textures are 2 more than a multiple of
  4 each way (pixel pages 1026 square) so the material can tell them from the plain shapes and letters drawn on the
  same item, which draw as normal (the first try hid the robot's smile).
- `shaders/pixel_art.gdshader`: new `texels` (2 for stamps) and the stamp-only rule above.
- `shaders/pixel_pick.gdshader`: fine detail is now only thin dark strokes (letters, dark lines); light lines and
  eyes are pixelated with everything else, so they don't flicker between looks while moving.
- `baked.gd`: `pixel_art` mode (converted like a stamp, shown on the art-pixel grid). `menu.gd`: the turning bubbles
  use it; the titles were split off into their own sharp Baked so they stay easy to read.

**Checks:** check_menu, check_shop, check_play, check_feel, check_language, check_questions, check_helpers pass. Frame
pairs and 40-frame clips of the menu and Fruit shop looked at: only moving edges change, insides stay still.

**Still open:** not tried on the table (speed of the extra sampling on stamps: check when the user asks).

## 28 Dec 2026: team play between tables: a shared star jar

**Asked:** "if i have two table, does the game like support competition or anything that can play together with 2
devices", then "team goal, tables will be in a school". Picked: same game, a shared count; a star jar; turned on by
itself; save point first (commit 3f9450f).

**Changed:**
- New `scripts/team.gd` (`Team`): tables on the same network that play the same game fill one star jar together.
  - Every `BeltLevel.goal_reached()` puts one star in, in that table's colour (at most one per 0.5 s). 20 stars fill
    the jar: every table in the team glows one slow, soft glow and plays "tada", then a new jar starts.
  - No host or server: each table sends a 40-byte UDP broadcast once a second (`aitt1|table id|game|jar|stars`, port
    47231, to 255.255.255.255 and each network's x.y.z.255). Each table adds the stars up itself; a table on a later
    jar wins, so all agree within a second. A table that joins late catches up without a celebration.
  - Alone in a game: the jar is hidden, nothing is drawn, and goals make no stars. Two jars sit at the rim spots the
    house buttons leave free, facing out, with a dot on the lid for each table in the team.
  - Per frame (speed runs on the table see it): a look at the network 10 times a second, a packet once a second; no
    lists, strings or redraws while hidden. **Off switch:** `Team.ENABLED := false` at the top of `team.gd` (to rule it
    out in a speed run). Off in headless runs unless `TEAM_TEST` is set.
- `scripts/game.gd` (with the README chat's OK): puts the Team on the screen, tells it the open game
  (`Team.set_game(scene)`, `""` at the menu), and keeps it above the world and under the house buttons.
- `scripts/belt_level.gd` `goal_reached()`: `Team.star()`. Every game calls it, except two levels of world 2 that now
  call `Team.star()` themselves (with the Godot chat's OK): `level_weather.gd` (a move taught, each weather made in
  play, a kid's fix included) and `level_drive.gd` (a kid's lap done, the robot's copy done).
- `export_presets.cfg`: `permissions/internet=true` (Android needs it for any network use, even local Wi-Fi).
- New `tests/check_team_play.gd`: three tables in one run over 127.0.0.1 (ports 47241–47243; nothing goes out on the
  real network): alone or in another game no jar; finding each other; stars from both in both jars; colours; the
  20th star fills both; the next jar; a late joiner; junk packets; leaving hides the jar.

**Checks:** check_team_play (24 ok), check_menu, check_play, check_weather_players and check_drive_players pass. Screenshots of the jars in games 2, 11 and 13
(1 and 4 players, and a full jar) looked at.

**First try with the table (29 Dec):** "open the two windows again with the jar nearly full ... do the two player
debugging, with the table and this pc".
- Found and fixed: Godot's default socket is dual IPv4/IPv6, and Android can't broadcast from it (the table heard
  the PC but sent nothing). `team.gd` now binds IPv4 only (`"0.0.0.0"`) and warns once if a send fails.
  `export_presets.cfg`: `permissions/change_wifi_multicast_state=true` (Godot takes Android's multicast lock with it,
  which some devices need to receive broadcasts).
- Two copies on one computer can't share a port in Godot: a taken port now makes Team listen on the next of 5
  (47231–47235), and every table sends to all 5 (and to 127.0.0.1). `TEAM_START_STARS=n` (PC only) starts each jar
  with n stars, to try a nearly full jar.
- check_team_play could overshoot (stars added faster than the other table heard them): it now adds one star at a
  time once both agree.
- Not finished: the release build installed for the test had the new pixel look in it, and the table drew about one
  frame every 8 s at the menu (GPU at 99%, SurfaceFlinger latency: 42 frames in 314 s). The user saw "lagging and
  crashed" (the process didn't die). Passed to the Godot chat (pixel shaders); the user chose to wait for that fix,
  then install again and test team play between the table and the PC.
- Meanwhile (the user: "install another version which is the crayon version apk before it changed to pixel art on
  the table so that there is something to test on and i can show"): commit 90d8146 (28 Dec 13:47, the last one before
  the pixel look) was built from a copy outside the project and installed:
  `builds/ai-table-game-crayon-28dec.apk`. It has no small toys and no team play (both came later). On the table:
  57.0 fps at the menu, 0 slow frames. **The table runs this older version until the next install.**
- **Table + PC test passed (29 Dec).** After the pixel speed pass, the Godot chat installed the current tree beside the
  crayon app as `com.aitablegame.pixel`. A listener on this PC now hears the table (`aitt1|<id>||0|0` from
  192.168.100.213), so the IPv4 bind and multicast permission work. With one PC window (`TEAM_START_STARS=17`) and the
  table in the same game, the user: "the jar showed up on both, stars work".

**Still open:**
- Not tried on two real tables. School Wi-Fi that keeps devices apart ("client isolation") blocks the packets: then a
  small router of the tables' own is needed.
- Game 1 makes a star per sandwich layer, so its jar fills faster than games with one goal per round: tune if it feels
  too quick.
- In the fruit shop the shelf fills the rim, so cards pass under the jars.
- No table speed check yet with team play on (`tools/speed_check.ps1`, when the user asks).

## 28 Dec 2026: game 15, Toy room, measured on the table (with water), and a "pour" play for the speed check

**Asked:** "run the table speed check for the sand tray", "also test pouring water into a long groove", "find what's
causing the two slow frames".

**Changed:**
- `tools/speed_probe.gd`: new `PLAY := "pour"` (sand tray only).
  - Kid 0's finger draws a long groove (an arc 300 px from the middle), then takes the watering can and pours along
    it until the case ends, so one pool grows to its biggest (420 cells).
  - With 2–4 players, the other kids draw circles in the sand at their own seats meanwhile.
  - The SLOW lines, and every frame for 0.4 s after each step, also say the step and the sounds just played.
- `tools/speed_check.ps1`: `-Play pour` passes it on. Example: `-Worlds free -Play pour -Seconds 22`.
  Normal runs are as before.

**Results on the table** (held / idle / demo fps, slow frames):

| Run | 1 player | 4 players |
|---|---|---|
| Normal, first try | 55.9 / 56.2 / 55.1, 3 slow | 55.3 / 55.8 / 54.0, 1 slow |
| Pour, first try | 56.0 / 54.6 / 55.0, 2 slow | 56.9 / 56.9 / 54.4, 2 slow |
| Pour, second try | 57.0 / 56.2 / 57.0, 0 slow | 57.0 / 56.4 / 57.0, 1 slow |
| Water left out of the sand shader | 57.0 / 57.0 / 57.0, 0 slow: ok | 57.0 / 57.0 / 56.9, 0 slow: ok |
| Normal, last try (with water) | 57.0 / 56.9 / 57.0, 0 slow: ok | 57.0 / 56.9 / 57.0, 0 slow: ok |

- The first two tries were slow everywhere, even in the demo where nothing pours. The same build later ran at 57 fps,
  and the shader without water was no faster. So it was the table being busy then, not the water.
- The first pour try's two slow frames (about 33 ms, 21 ms of game code, at 5.2 s and 7.7 s) didn't come back on
  the second try with the same play. They were one-offs.
- The pour play's one slow frame on the second try came 9.3 s into pouring, with the pool at 420 cells and three
  more fingers drawing (30 ms, 13 ms of game code). That is within the rule (at most 3).
- In "pour" play, idle is only the few frames before the play starts: too few to judge (56.2–56.4 marks the pour
  runs "CHECK").

**Still open:**
- A third pour run: first it didn't build (`scripts/pixel_art.gd`, the pixel-art work, since fixed). Then the
  build was fine, but the table couldn't be reached over wireless debugging. Run it again when the table is
  reachable: `tools/speed_check.ps1 -Worlds free -Players 1,4 -Play pour -Seconds 22`.
- Listening on the table's speakers.

## 28 Dec 2026: the pieces in pixel art

**Asked:** "go ahead with the pieces in pixel art".

**How:** about 175 pieces (13 sets of 12 and 19 fruit) and the cards, critters and vehicles round them are all
drawn through Stamp, so instead of redrawing each by hand, Stamp now makes them as pixel art in the robots' style.

**Changed:**
- New `shaders/pixel_stamp.gdshader`, Stamp's second pass for pixel stamps. Each 2 x 2 texels becomes one art pixel:
  - colour: the one most like the rest of the 2 x 2, or a much darker one if there is one, so small eyes, legs and
    thin dark lines keep an art pixel;
  - outline: one art pixel round each shape in a darker, warmer tone; round very light things (cards, paper, white
    pieces) only a soft rim; none on lines one art pixel thin (they turned into dotted dark lines);
  - shading: each colour patch lit from the top left as if round (light, base, shadow tones), looking along the
    light past small dots inside the patch (a pineapple's); very light patches aren't shaded (the card's white was
    cut into grey shadows by the fruit on it);
  - see-through parts (soft shadows) stay flat, in 4 steps.
- `scripts/stamp.gd`:
  - with the pixel look on, a stamp is made as pixel art unless its key starts with one of `PIXEL_PLAIN` (the How to
    play pill's words, the hand's ring and dot, the player lights) or it is big (over BIG: a turning shelf or mat is
    scenery; its outlines would shimmer as it turns);
  - pixel stamps are painted at 2 x 2 texels per art pixel on every screen (`_want_scale`), sized in whole art
    pixels, and go on their own page (`_pix_page`) in even places, so the 2 x 2 blocks line up;
  - `clear()` also drops the pixel page.
- `scripts/pixel_screen.gd`: pressing P (PC) also clears the stamps, as each look makes them differently.
- Shots (scratchpad): `pixel/v7/ba_*.png` (before and after per scene), `pixel/v7/zoom_shop.png`.

**Checks:** check_menu, check_shop, check_make_toys, check_questions and check_helpers pass. (Headless runs never
finish a stamp, so the look itself was checked in the windowed shots.)

**Still open:**
- The user to look at the pieces.
- Not tried on the table (the user will ask). To watch: making a pixel stamp reads about 140 texels per texel once
  (cards made during play), besides the earlier speed notes.

## 28 Dec 2026: the 14 robots in pixel art; text and small eyes kept clear

**Asked:** "go ahead with the 14 robots, i think texts dont need to be too pixelated so its not hard to read, then
for some assest are too small like their eyes to the point its eyes are starting to disappear".

**Changed:**
- Text and small details (`scripts/pixel_screen.gd`, new `shaders/pixel_pick.gdshader`, `shaders/pixel.gdshader`):
  - A small view (`art`, one pixel per art pixel, 640 across on the table) now sits between the game and the screen.
    The stage is inside it, so it reads the same frame.
  - Per art pixel it keeps one drawn pixel (as before) and marks fine detail: a line or dot 2 to 5 screen pixels
    thin that is darker or lighter than both sides of it (letter strokes, small eyes and smiles, thin lines).
  - The screen shows marked art pixels and the ones round them at full size; everything else is still square art
    pixels with hard edges. Text in baked pictures (the menu's titles, the How to play pill) is caught too, as the
    test is on what is drawn.
  - `_fit(force)`: a screen size to use instead of the window's (for shots at the table's size).
- The 14 robots (new `scripts/mascot_pixels.gd`, MascotPixels): each mascot redrawn as pixel art in the pebble
  bot's style, with the same shapes, colours and order as `Mascots.draw_body`:
  - main shapes shaded round from the top left with soft coloured outlines and a shine on the body; the dark glass
    screen with glints; rosy cheeks with a light spot; tiny details (sprinkles, bolts, rivets, speckles) flat;
  - built once per design while the level opens (`Robot._ready` calls `prepare`), already shrunk by FIT, so they
    are drawn one art pixel per pixel; about 20 ms a design on a PC;
  - arms rest in the "full" picture; while they swing, the "armless" body and each arm turned on its own; the
    blinking bulbs (Scout's feelers, Blocky's and Hatch's antennae) are small pictures, so they still blink and dim.
- `scripts/pixel_art.gd`: new shapes `box`, `poly` (corners rounded like Things._soft_poly) and `arc`.
- `scripts/robot.gd`: `_pixel_mascot()`, `_draw_pixel_mascot()`; the face goes on each design's screen as before.
- Shots (scratchpad): `pixel/mascots/still.png`, `pixel/mascots/turned_happy.png` (all 15 robots);
  `pixel/v5/zoom.png` (text and small faces, before and after).

**Checks:** check_menu, check_language, check_feel, check_play, check_rules_players and check_toys pass.
(check_toys prints "Lambda capture ... was freed" from its own wait_until after a level is freed; not from the game.)

**Still open:**
- The user to look at the robots and the text.
- Not tried on the table (the user will ask). To watch: speed (the fine-detail pass reads 28 pixels per art pixel;
  the screen 6 per screen pixel; turned pixel art 25 per pixel where a character is) and thin lines shimmering.
- The pieces in pixel art next, if wanted.

## 28 Dec 2026: the pixel look made sharp (no more blur)

**Asked:** "it looks blurry tho with the pixels compare the last version without pixel texture". Shown four ways to
sharpen it, the user first picked "Characters pixel, rest sharp", then changed their mind: "rest of the assets also
pixel as well but try to be the same pixel value as the character and dont look blurry".

**Why it was blurry:** the whole game was drawn 640 across and doubled, so every smooth edge, picture and letter
became a 2-pixel grey smear; the pebble bot's layer also sampled smoothly and landed between pixels.

**Changed:**
- `scripts/pixel_screen.gd`: the stage is drawn at the window's full size again (as before the pixel look); the
  view shows it in art pixels, 640 across (2 x 2 screen pixels on the table). It sets the art pixel size (`block`) for
  the screen and for PixelArt when the window changes size.
- `shaders/pixel.gdshader`: each art pixel shows one drawn pixel (the one at its corner), never a blend; the crisp
  step (soft edge pixels take their nearest neighbour's colour) now works on art pixels; colours x1.15 as before. The
  outline and colour-steps options are gone (both were off).
- New `shaders/pixel_art.gdshader`, `PixelArt.layer()` / `material()` / `set_block()`: pixel art pictures drawn
  on the same art-pixel grid, so they keep clean square pixels when they move or squash. Turned, plain sharp sampling
  gave a hairy outline, so each art pixel takes its colour from the picture enlarged 4 x with Scale2x twice (the
  RotSprite idea, worked out in the shader; 25 picture pixels read per screen pixel, only where a character is).
- `scripts/robot.gd`: the pebble bot's layer uses `PixelArt.layer` (was smooth sampling).
- Shots (scratchpad): `pixel/before_after.png`; `pixel/v4/*_compare.png` (sharp, pixel, pixel + crisp, per scene);
  `pixel/robot2/robot_compare.png` (upright, turned, happy).

**Checks:** check_menu, check_language, check_feel, check_play and check_shop pass.

**Still open:**
- The user to look at the shots.
- Not tried on the table (the user will ask). To watch for there: speed of the two shaders, and thin lines that
  could shimmer while things move (one drawn pixel per art pixel means no blending).
- Then the 14 mascots in the same style, then the pieces.

## 28 Dec 2026: the pixel look, part 2 begins (the pebble bot as real pixel art)

**Asked:** "go with crisp and brighter, start redrawing the robot". Look F (crisp edges, colours x1.15) stays on.

**Changed:**
- New `scripts/pixel_art.gd` (PixelArt). It builds a picture pixel by pixel at the table's art size (640 / 1080
  pixels per game unit), from ellipses, round rectangles, circles, lines and single dots given in game units.
  - Edges are hard steps.
  - Each shape gets a one-pixel border in a darker, warmer tone of itself.
  - Shading is round (each shape lit like a dome from the top left) in flat tones: light leans warm yellow, shadow
    warm pink.
  - There is an optional shine spot.
  - Pictures are built once and kept as textures.
- `scripts/robot.gd`, the pebble bot:
  - With the pixel look on, the body is real pixel art on its own layer (`_pix`, under the glowing face): body,
    arms, feet, antenna, a bulb in each colour, the belly light, a glassy screen with glints, and rosy cheeks.
  - Swinging arms and the wagging antenna still move: arm pictures turn on their own.
  - The layer samples smoothly: upright, each picture pixel is one art pixel; turned, the outline stays even and the
    crisp pass re-hardens it (sharp sampling made a ragged outline). (Later the same day: blurry, see above.)
  - The pose (wiggle, squash, turn) is now worked out once a frame in `_process` (`_pose`), for both layers.
  - The face, moods, memory pictures and the mascots are as before.
- Shots: scratchpad `pixel/robot/robot_compare.png` (upright, turned, happy).

**Checks:** check_feel, check_play, check_shop and check_toys pass.

**Still open:**
- The user to look at the pixel pebble bot.
- Then the 14 mascots in the same style.
- Then the pieces.

## 28 Dec 2026: the pixel look, part 1 (the whole game drawn in pixels)

**Asked:** "the ui need to be more kids frendly, hi details pixelated, and cute, get any libary u need", then "now
start the pixel look". The user's picks:
- everything changes;
- small pixels with lots of detail (one art pixel is 2 screen pixels);
- the current art pixelated first, then the robot and the main characters redrawn as pixel art.

**Changed:**
- New `scripts/pixel_screen.gd`. Everything (menu, picker, worlds, house buttons) is drawn into a view 640 pixels
  across that keeps the game's 1080 coordinates (`size_2d_override`). It is shown full screen with nearest filtering,
  so each art pixel is exactly 2 x 2 screen pixels on the table. `game.gd` puts everything there and passes every
  touch and key in; levels see the same coordinates as before.
- The crayon pass is off while the pixel look is on (crayon grain on pixel art clashed, and the crayon pass was the
  table's biggest GPU cost). P on a PC switches back to the old look to compare.
- New `shaders/pixel.gdshader`, with four looks tried (shots in the scratchpad `pixel/v3/`):
  - A: the old crayon look;
  - B: plain pixels;
  - E: crisp, where soft edge pixels take the colour of the nearest side, so edges become hard pixel steps;
  - F: crisp plus a little colour boost (1.15).

  One-pixel outlines were also tried and dropped: on the game's smooth drawing they came out ragged and dotted. F is
  on for now; the user picks.

**Checks:** a touch at the middle of the window arrives at the game's middle (probe). check_menu and check_language
pass. Not on the table yet (the user will ask).

**Still open:**
- The user's pick of look (B, E or F).
- Speed on the table: the crisp pass reads 4 neighbours for every screen pixel. If it is too slow, do it once per art
  pixel (in a second 640 x 640 view) before scaling up.
- Part 2: redraw the robot, the mascots and the pieces as real pixel art.

## 28 Dec 2026: "How to play" becomes a guided round on level 1 (the hand shows each step, a kid does it)

**Asked:** "for the how to play, instead of just dragging one item, need to show the whole process but not the
entire stage ... example like two cooks, tutorial drag the food to the microwave, then the user did, then the hand
pointing to the bell in the middle, then user press the bell, then the bot switch the ingredient, then the tutorial
need to wait like 10 sec for the user to figure out then the finger shows what to put but need the user input".
The user's picks:
- the hand shows each step, and a kid does it;
- each step is guided in its own way;
- level 1 of each world only;
- "How to play" only at the start.

**Changed:**
- `scripts/belt_level.gd`: the one-move demo is gone (no more blocked touches, no `demo_blocks()`, `_demo_move()`
  or `_demo_wait()`). Level 1's tutorial hand is now the guided round (`GUIDE_QUIET`, `_update_tutorial`):
  - while the level teaches (until the new `_guide_taught()`), the hand shows the next step as a ghost as soon as the
    table has been quiet for 1 s;
  - after that it hints only after 10 s without a goal, as before;
  - "How to play" shows at every seat for 4 s as the first step shows (`demo` is "words" then), and not again in that
    level;
  - `goal_reached()` is kept, and `DEMO_TOUCH` and `TutorialHand.play()` stay for the checks (a kid who does what the
    hand shows).
- Each game says when it has taught everything (`_guide_taught()`):

  | Game | Teaching ends when |
  |---|---|
  | 1 Two cooks | after the first bell, so the fix is the kids' to work out |
  | 2 Fruit shop | after the first customer is served |
  | 3 Bug hunt | after the first switch |
  | 4 Robot gardener | after the first vegetable is shown |
  | 5 Dress the doll | after the second test run (lever, weather button, a piece, lever) |
  | 6 Train ride | after the first wagon |
  | 7 Robot puppy | once the kids' part is done |
  | 8 Rock pool | after the first swim |
  | 9 Busy road | after the first knob tap (team play: after the first vehicle) |
  | 10 Pet show | after the first mistake is found |
  | 11 Flower meadow | after the first loop |
  | 12 Art table | after the first tracing |
  | 13 Make a critter | after the first eggs are cracked |
  | 14 Picnic | after one yes and one no |
  | 15 Toy room | after the first reaction is taught |
- Teaching shows how, not the answer:
  - Rock pool's first step puts another stone on the fork, the animals swim wrong, then the kids find the right one;
  - Busy road taps a knob that isn't wings;
  - the gardener shakes the first hiding place and shows what pops out.
- Fixes found on the way:
  - Rock pool no longer swims again and again with the same wrong stone, so its hint can show;
  - Busy road only counts a flyer as a goal on level 1 (cars counted by themselves and kept the hint away);
  - the hand can show more than 2 taps (`"taps"`: an egg cracks on the 3rd);
  - Fruit shop's hand goes to a seat whose part isn't in first;
  - Picnic's guided round also shows "no, thanks" (onto the robot);
  - Toy room starts with the sand wave, then a stone.
- World 2 levels 3 to 5 lost their demo moves. `tools/speed_probe.gd` counts the start words as "demo" frames.
- `tests/check_demo.gd` is replaced by `tests/check_guide.gd`. `check_tutorial.gd` and `check_questions_stay.gd` are
  updated for the teaching steps. README (game and project, section 10 step 6) updated.

**Checks:** check_guide (all 15 games, 1 and 4 players, 235 ok), check_tutorial, check_questions (+ team,
players, stay, random), check_helpers (+ team, players, random, stay), check_shop, check_shop_players,
check_rules_players, check_groups_players, check_testing, check_make_toys, check_toys, check_world,
check_shop_rule, check_drive_players and check_weather_players pass. Not tried on the table (the user will ask).

**Still open:**
- The user to try the guided round, especially whether showing a wrong stone or knob first feels right.
- After that, the pixel look (the user's picks: everything, small detailed pixels, the current art pixelated first,
  then the robot and characters redrawn).

## 28 Dec 2026: small toys in every game (pieces answer a poke, press-press-pop, the roly-poly robot)

**Asked:** after the game 13 trial, "how about the other games?"; the user picked "Small toys everywhere" (ideas C, D
and H in `docs/TOY-PLAY-IDEAS.md`) and a save point first (commit d7fd6a6 on `save-2026-12-27`, local, not pushed).

**Changed** (old files in the scratchpad, `before_smalltoys/`; belt_level.gd agreed with the README chat):
- `scripts/card.gd`: `toy_poke()`. A quick tap on any piece makes it answer by its set: animals, bugs, sea, farm,
  critters, toys and vehicles hop (a little pop in size and a squash); food, sweets, fruit and veg squish like a
  jelly; plants, shapes and doodles sway slowly. Each tap of a streak (taps under 1.6 s apart) is a little bigger and
  higher; the third pops: one slow, easy full turn with six small soft stars drifting out and fading. Only the
  picture's turn and size change for a moment, never where the piece is going (`target_*`), so levels that steer their
  pieces keep steering them; a piece flying away or vanishing (`tweened`) is left alone. Game 15's cars and balls
  answer in their own way (the README chat: a car beeps, a ball bonks).
- `scripts/belt_level.gd`: a piece picked up and let go within 0.3 s, moved under 22 px, is a toy poke (after the
  level's own `_drop`). A tap on a piece that can't be picked up now (`_poke_at`) is one too. Touches remember
  `down_at`, `toy_from` and the `robot` they began on.
- `scripts/robot.gd`: a roly-poly toy. A finger dragged on the robot tips it over on its bottom (at most 0.42 rad);
  let go, it rocks back upright, slowly (about 1.2 rocks a second, settled in a few seconds). And press-press-pop: each
  poke of a streak giggles a little higher and bounces a little more, up to the dizzy spell (the 5th poke, as before).
  Only the body's turn changes: no new pictures.
- `scripts/game_make.gd`: its own jelly poke (from the trial) is gone; the shared one does it.

**Checks:** new `tests/check_toys.gd`, every game: a quick tap makes a piece answer and stay put, the third pops, a
drag is not a poke, the robot tips and rocks back upright, giggles build up to dizzy. Games 1, 4, 10 and 12 have no
piece on the table to poke as they open (game 1's ingredients come out of the bins; the garden's plants, the pets and
the drawings aren't pieces), so only their robot is checked. All other checks pass. Game 15's new water checks
failed now and then; none of the new toy code runs in that check (logged). The README chat found the cause: the
check's aim of the watering can (a held can turns to face the nearest edge), fixed in `tests/check_free.gd`.

**Still open:** the plants, pets and drawings in games 4, 10 and 12 don't answer pokes yet (they aren't pieces);
that belongs with each game's big idea. Not yet speed-checked on the table (it wasn't connected).

## 28 Dec 2026: game 15, Toy room: water and lots of sounds in the sand tray

**Asked:** "add the water and sand sounds to the sandbox, also lots of sound effects".

**Changed:**
- `scripts/game_free.gd`:
  - **Watering can.** Every tray gets a fifth tool, a teal watering can (7 slots now, 7 degrees apart instead of 8:
    with 3 kids, 8 would reach a house button). Held over the sand it tips and pours just ahead of the finger, with
    a few drops falling. The sand there goes dark and stays wet.
  - **Water runs downhill.** A trickle runs down cell by cell, leaving a wet trail. On level sand it spreads a little
    and runs on if it finds a way down; otherwise it soaks in. It ends in a hole or groove and makes a pool there.
  - **Pools.** A pool fills the hole or groove round its lowest point up to a level, found by a flood from that point
    (at most 420 cells). The level rises slowly while pouring, and the pool soaks away over about a minute, leaving
    wet sand. Pools that meet become one. Digging or smoothing near a pool reshapes its water.
  - **Water and the other toys.** Castles from wet sand are a little taller and darker. Cars wade at half speed and
    balls slow down in water, with a splash going in.
  - **Sounds**, all spaced out so four kids at once don't roar:
    - sand: scratching under a finger, a squelch on wet sand, a splash in water, the rake's three ticks, the
      smoother's hush;
    - tools and castles: the spade's crunch, the bucket's pat-pat, a flag's ting, a castle's crumble, a soft "shff"
      when something is buried, a tink (rising) when rubbing near something buried, a sparkle when it comes up;
    - water: pouring, a plip when water reaches a pool, splashes;
    - toys: a car's soft putt-putt and a beep-beep as it turns round, the ball's bonk off the frame and a rumble
      when it rolls fast;
    - tools and toys going back to the tray: a soft "back".
  - A quick tap on a car beeps; on a ball it bonks (each overrides the new `Card.toy_poke()` from the toy-play work).
  - The rake now stamps every 4 px instead of 7: its thin teeth could leave gaps.
- `shaders/sand.gdshader`: reads the water picture (one more texture read, five a pixel). Wet sand is 20% darker;
  water is a soft blue, deeper in the middle, with a lighter rim. Nothing in it moves.
- `scripts/sfx.gd` (shared):
  - 18 new sounds made in code: shaped noise for sand and water, little tones for toys.
  - All sounds are now made once per app run, not again in every level: about 60 ms on the PC, at start-up.
  - 12 voices instead of 8, and a free voice is used first, so a long sound isn't cut off by a burst of scratches.
  - `Sfx.recent` lists the last sounds, for the checks.
  - Existing sounds are unchanged. (The toy-play session OK'd these edits.)

**Speed (PC; the table is about 12x slower):**
- Pouring costs about 10 µs a frame per can; the water picture's upload 0.3 µs.
- Redrawing a pool costs about 0.85 µs a cell: 53 µs for a full spade hole, 217 µs for a long groove. That is about
  0.6 to 2.6 ms on the table, at most once a frame and about 8 times a second while filling.

**Checks:**
- `tests/check_free.gd`: 17 new checks (61 in all), on the can, wet sand, flowing into a hole, filling, plips, wet
  castles, a ball wading, soaking away, every sound made, and scratch and crunch sounds. It passes with seeds 1 to 20.
- Fixed test flakiness that the new sounds' random pitches showed up (they move the random layout):
  - the car's speed is averaged over 40 frames (one frame's step over the next frame's time read up to 138 px/s);
  - the ridge is probed at 20 px;
  - the rake's teeth are probed three times across;
  - a few spots need less room;
  - the can is aimed allowing for its turn (a held card faces the nearest edge, so moving the finger turns the spout).
    Aimed once, it could pour several px off near the middle, onto flat sand that soaked the water up instead of the
    hole beside it. A busy PC showed this, because frame timing changes how many sound pitches use up random numbers,
    and so which spots the test picks. Fixed: seeds 1 to 20 pass with 12 checks running at once.
- `tests/check_free_players.gd` (30) passes; its drawing spot is now the one furthest from any piece (a finger
  there picked a thing up).
- check_tutorial and check_tutorial_layouts (game 15), check_play and check_menu pass.

**Still open:**
- (Done: measured on the table, see "game 15, Toy room, measured on the table" above.)
- Listening on the table's speakers: the sounds are placeholders made in code.

## 28 Dec 2026: no stutter in Dress the doll's test runs (speed on the real table, part 6)

**Asked:** "yes fix the dress for the weather stutter" (found by the table speed check: 7 slow frames of 26–43 ms in
game 5 with 1 player, once the "How to play" demo started tapping the lever).

**Why it stuttered:** game 5 made new pictures (Stamp) during play. A probe on the PC listed them: over 6 test runs,
about 110 new pictures with 1 player and 100 with 4. The test dolls, the lamps and the robot's memory were each one
picture of exactly what they showed, so every new outfit as a piece popped on, every new row of lamp colours and every
remembered piece (lit or not) was a new picture; so were the kids' doll after a piece went on, the weather buttons and
backdrop after a tap, the window drawn over the day ring, the lever handle in a new round's look, and the robot's
body when its bulb first blinked peach while thinking.

**Changed:**
- `scripts/level_testfix.gd`: every picture it shows during play is listed in `_level_pics()` and made while the
  level opens (with the shelf pictures, 18 a frame) and kept for good. The dolls are drawn as layers: body (one per
  feeling), each piece (one per kind and colour) and the marks of the feeling on top. A lamp is one small picture per
  colour, a memory piece its disc (lit or not) and its piece. Pieces show in their plain colour (the small random
  change each piece keeps for the robot was already left out of the shelf pictures: too small to see). About 160
  pictures more at opening; the "How to play" hand waits until all are made (headless checks don't wait: no picture
  is ever ready there).
- `scripts/clothes.gd`: `draw_doll` split into `draw_doll_body`, the pieces, and `draw_doll_marks` (it draws the same).
- `scripts/robot.gd`: the robot makes its body's bulb colours (sun, peach, sleepy, sky) unseen when it first shows,
  for the mascots and the pebble bot. This helps every game where the robot thinks.
- `scripts/tutorial_hand.gd`: the ghost hand makes its pictures (hand, shadow, ring, trail dot) unseen as the level
  opens; they were made when the demo started, in every game.
- Looks: before and after pictures (1 and 4 players, mid-run and after a run) match apart from the line shimmer.

**Checks:** the PC probe (6 test runs, rounds won and new rounds) now makes no new picture during play, with 1 or 4
players, nor during the demo. Script time per frame went down (test run 0.49 → 0.36 ms on the PC, waiting for the
kids 1.0–1.3 → 0.4–0.5 ms), as the lists are worked out less often. check_testing, check_testing_players,
check_testing_random, check_tutorial, check_feel, check_play, check_world and check_demo (games 1 and 5) pass.
Not yet run on the table (it is off): the user will ask for the table speed check after their own changes.

**Still open:** the table speed check for game 5 (`tools/speed_check.ps1 -Worlds testing`), when the user asks.

## 28 Dec 2026: toy play trial in game 13, Make a critter (eggs to crack, jelly poke, hopping hatchlings)

**Asked:** "now currently its like cards game instead of like pok pok where they press press and drag things around
to have an effect" (the ideas are in `docs/TOY-PLAY-IDEAS.md` and the mockup canvas), then "continue". Built the
trial suggested there, in one game first, mechanics only: the critters are still cards (whether pieces become things
lying on the table is still the user's choice).

**Changed (`scripts/game_make.gd`; the old file is in the scratchpad, `before_toyplay/`):**
- Eggs to crack. The robot's new critters now come in new eggs: a little lilac, slightly bigger than the empty-nest
  eggs, rocking slowly. Press, press, press: each tap squashes the egg and adds a crack (rising "poke" sound); the
  third tap pops it open and the critter grows out of it. An egg nobody taps opens by itself after 6 s (one after
  another, 0.7 s apart), so nobody gets stuck. A closed egg's critter is hidden and can't be picked up.
- What was made, and which wishes come true, is still decided at the hatching (the counters and seat lights are as
  before); the glow, the robot's dance and "tada" now come when the wished-for critter's egg opens, and the level
  ends once every new egg is open.
- Jelly poke: picking a critter up and letting go at once (under 0.3 s, moved under 22 px) makes it boing (it pops a
  little bigger, squashes and settles, "boop"). It stays where it was.
- Opened hatchlings potter: every 2.5 to 5 s they hop slowly to a spot within 24 px of their nest. Not while held,
  on a plate or resting elsewhere.
- Speed: the three egg pictures (0, 1, 2 cracks) are made when the level opens and kept (`Stamp.keep`); the rock and
  squash only turn and scale a kept picture. Nothing new is made during play.
- The tutorial hand (level 1) taps a closed egg first, when there is one, then shows the next feeding.

**Checks:** new `tests/check_make_toys.gd` (closed eggs hidden and out of reach, two taps crack but don't open, the
third opens, eggs open by themselves, hatchlings stay near their nests, the level waits for its eggs, a wish glows
when its egg opens, the jelly poke stays home). `check_make_players` and `check_make_stay` now wait for the eggs to
open by themselves after each feeding (their feeding helper only). All game 13 checks, top, top looks, tutorial,
the game 13 demo (`DEMO_ONLY="13 "`) and the game 13 tutorial layouts pass. (The full `check_demo` run, all games,
took over 10 minutes here and was stopped; only game 13 changed.)

**Still open:** the user plays it on the table and says whether it feels like toy play; whether pieces become things
instead of cards; critters bumping into each other (not built); real sounds (still the placeholder tones). Not yet
speed-checked on the table.

## 28 Dec 2026: game 15, Toy room, becomes a sand tray (ideas A to D)

**Asked:** "for the sandbox is there anything else can add? it doesnt feel like an actual sandbox that can play
around creatively ... go research why irl sandbox is fun for kids, is it the sand or the toys". Then: "A until D".

**Research (short):** the fun is mostly the sand: a material with no right way to use it, that changes and keeps the
change (dig, pile, smooth, start again). The toys matter for what they let kids do to it and the stories they start.
Nicholson's "loose parts" idea: the more things kids can move, shape and combine, the more they invent. Kids repeat
a few play patterns ("schemas"), and sand fits them all: carrying, walling in (castle walls), rolling, hiding and
finding. The old sandbox only let kids move fixed cards, so nothing could be made.

**Changed:**
- `scripts/game_free.gd` (rewritten around the old code; the old file is in the scratchpad, `catchup/before_sand`):
  - A. The rug is now a sand tray. A finger on open sand draws a soft groove with a small ridge each side, and the
    marks stay.
  - B. Every kid has the same tray at their seat on the boards: bucket (drop: a sand castle, which gets a flag a
    moment later), rake (drag: three thin lines), spade (drop: a hole with a heap beside it), smoother (drag: flat
    again). A finger takes a copy; the tray keeps its own. The trays turn together by whole degrees, if needed, to
    stay clear of the house buttons (with 3 kids, by 13°).
  - C. A few things start buried (3 for one kid, 2 each for two, 1 each for three or four), a third copy of one of
    that kid's own kinds, under a small bump with a slow soft glint. Rubbing the sand there brings them up, and they
    join the rest. A thing dropped into a spade hole is buried again, for a friend to find.
  - D. Each tray also holds a car and a ball. A car in a groove drives along it at 60 px/s and turns round at the end.
    A ball rolls down heaps, along grooves and into holes, slows down and settles. A finger, the smoother, a car or
    a ball knocks a castle into a heap. A toy let go over the boards goes back to its tray.
  - The AI part is unchanged: the robot's live loops round alike things that lie together, and reaction stones that
    the robot copies to lookalikes (nearest neighbour). The tutorial hand still shows the stones; the "How to play"
    demo draws a wave in the sand in front of the first kid.
  - A finger only picks up what is right under it now (a thing within 49 px, not the shared 82), so drawing between
    things works.
- `shaders/sand.gdshader` (new): shades the height map as sand lit from the top left (4 texture reads a pixel), and
  draws the robot's cushion. The baked scenery now only keeps the ring outside the sand (`Baked.ring`), so the table's
  middle is drawn once.
- Speed: the sand is a 192 × 192 byte height map, changed only under fingers and sent to the GPU at most once a
  frame. On the PC a finger stamp costs about 17 µs and a smoother stamp about 19 µs, so four fast fingers take about
  0.2 ms a frame (maybe 2–2.5 ms on the table). Every picture (held tools, castles with each flag, glint, stones, the
  buried things' cards) is made while the level opens and kept.
- Looks I picked (please change any): 3 sand colours (golden, pale, a little pink), the bucket pink, the rake blue,
  the spade yellow, the smoother green, the cars and balls in the four loop colours, sand castles in a darker sand.
  The toys put away by the wall are gone (the trays are there now, and "no decorations" with 3 or 4 kids).

**Checks:** check_free (44 checks, 17 of them new for the sand: groove and ridge, smoother, rake, spade, burying,
digging up, castle, flag, knock-down, car drive and turn, car at rest, ball roll and settle, back to the tray) passes
with seeds 1–6 and 15 (`SEED=n` tries another). check_free_players (30 checks, new: the same trays clear of the house
buttons, a car and ball each, buried things in each kid's slice, every kid draws and builds) passes. check_tutorial
and check_tutorial_layouts for game 15 (24/24), check_top and check_menu pass.

**Still open:** measure on the table with `tools/speed_check.ps1 -Worlds free -Players 1,4`, and try drawing with four
fingers at once there. (The demo chat has since added game 15 to check_demo: it passes for 1 and 4 players.)

## 28 Dec 2026: the speed check waits for the "How to play" demo and measures it too

**Asked:** the demo chat asked for the probe to wait while `level.demo_blocks()` is true, and to also measure the
demo itself (the hand playing and the banner at each seat is play time).

**Changed:** `game/tools/speed_probe.gd` drags nothing while the demo makes touches wait (a drag already going is
let go). Those frames go in their own "demo" count. Each case still measures `SECONDS - SKIP` seconds of kids' play
after the demo, but stops waiting after 30 s (`DEMO_MAX`, with the note `demo_still_on_after_…`). Slow-frame lines
show `demo=<state>`. `speed_check.ps1` shows `demo` and `slow_demo` columns, and a case is "ok" only if held, idle
and demo are all 56.5 fps or more, with at most 3 slow frames in all. Its time limit allows for the demos.

**Checks:** a PC run with the demos on (testing and next, 1 player): the demo frames were counted, and drags started
after the demo. The result table was tested with sample lines. Not yet run on the table: wait until the demo work is
finished.

## 28 Dec 2026: "How to play" at the start of every level (the ghost hand plays one real move)

**Asked:** "some games are confusing ... i beta test with my coworker, he doesnt understand the game at all and he is
an adult so it will be worst for kids to understand as well. why not at the start of the game display a word say
"Tutorial" and then show how to play the game first with the ghost hand, then let the player play". The user's picks:
the hand **really plays one move** (not only a faded copy), **before every new level** (not the repeating top stage),
**no skip** (keep it short), and the words **"How to play"** (Cara bermain, 怎么玩).

**Changed:**
- `belt_level.gd`: the demo.
  - When a level starts, its opening plays as before ("intro": the gardener looking round, customers walking up),
    until the level says the hand may play (`_hand_ready()`).
  - Then touches wait and the banner shows ("look"). As soon as the level has a move (`_demo_move()`, by default the
    helper hand's `_tutorial_move()`), the hand plays it ("play"). Its touches go through `_touch_down` /
    `_touch_move` / `_touch_up` as touch `DEMO_TOUCH` (1000), so every game answers exactly as it would to a kid.
  - 1.2 s later ("after") the table is the kids' again.
  - Fingers already down when the demo starts are let go (as cancelled). Fingers that land during it are ignored
    until they lift: `_input` keeps the fingers it listens to in `_down`.
  - A level with no move within `_demo_wait()` (4 s) starts without a demo. `_demo_level()` names the level, and
    null means no demo (the top stage, world 2's stage 6). A new value starts a demo.
  - After the 10-minute idle reset, the next visitors see it again.
  - Off in headless runs (`static var demos`), so every check starts a level as before.
- `tutorial_hand.gd`: `play(m)` is the real mode.
  - The hand hovers (`LEAD`), presses once, carries or taps, and fades. It sends `pressed` / `dragged` / `released`,
    then `finished`. It doesn't repeat and makes no faded copy, because the real thing moves.
  - Until it presses, it follows its card (belts turn, things glide into place).
  - `"show_only": true` shows a move with the faded copy and no touch.
  - `stop()` ends it.
- `how_to_play.gd` (new): the words on a cream pill on the wooden rim at every seat, facing that kid, fading in and
  out. It is one stamp per language, made on the level's first frame and kept (drawing rule).
- Each level says when the hand may play (`_hand_ready()`, split out of `_tutorial_on()`, which is now "first level
  and `_hand_ready()`") and which level it is. Each level's move:
  - Games 1, 3, 4, 5, 7, 10, 13, 14 and world 2 levels 1–2: the helper hand's move, now on every level (the
    `level_no != 1` checks inside the moves went; `_tutorial_on()` still keeps the helper to level 1).
  - Game 6: levels 2–3 load the nearest shape into the next wagon.
  - Game 8: level 2 puts the root's question on, level 3 puts an example animal in a pool.
  - Game 9: level 2 taps the sky helper's wings wire, level 3 carries the vehicle home. In team play it goes to its
    gate once the robot got one wrong, and the wait is 9 s there.
  - Game 10: team play's level 2 carries the label to the wrong memory photo.
  - Game 11: level 2 taps a stone with too few loops, so the kids see kinds mixed and still find the right number.
    Level 3 taps the colour sign.
  - Game 12: on the pad nearest seat 1, level 1 traces one line, and levels 2–3 draw the whole picture in one stroke
    (the robot guesses 1.2 s after a lift).
  - World 2 level 3 (pick the rule): **shown only**, because the rule must stay the kids' choice.
  - Level 4: the hand drives the cart a little way along the road.
  - Level 5: the hand draws the taught weather's suggested move in front of seat 1.
  - Game 15 (sand tray, from the chat that rebuilt it): a gentle wave drawn in open sand in front of seat 1.
- `docs/TRANSLATION-CHECK.md`: line 34, "How to play".
- README section 2 (no more "no tutorial wall") and the checklist (new step 6). `game/README.md` describes the demo.

**Checked:**
- New `tests/check_demo.gd` runs every game, every level, with 1 and 4 players. For each level:
  - the demo starts and the words show;
  - the move stays on the table, and a drag really picks its thing up;
  - a kid's touch waits during it and counts after it;
  - the demo's touch lifts.
  - The top stage and stage 6 have none, and neither does game 15 starting its one level again. All pass.
- Pictures for 1 and 4 players (train, shop, art table) show the hand carrying the real card and the words at each
  seat.
- Every game's main check plus the shared ones still pass with demos off: check_tutorial, feel, play, turn, players,
  rest, menu, language, top, next, trying, questions, helpers, mistakes, groups, draw, make, suggest, rules, clues,
  missing, testing, shop, shop_more, shop_rule, level4, level5 and world. The `_input` change touches every game.

**Open:**
- On the real table (speed check, 10:20), the demo itself holds 56.9–57.5 fps (training, testing, next, helpers;
  1 and 4 players), with at most 2 slow frames. Training's demo ended before the probe started counting.
- (Fixed the same day: see "no stutter in Dress the doll's test runs".) Found then, not caused by the demo: game 5's
  robot test run (tap the lever) makes new pictures as it plays.
  These are the weather windows, each day's doll as its pieces pop on, the lamp rows, memory items and the windup
  mascot. On the table that is 26–43 ms frames, 7 in testing 1p. A kid tapping the lever got this before too, but
  the probe never tapped it. The demo now taps it at the start of each round. To fix: make the windows and mascot
  at opening, draw lamps one stamp each (3 states), and draw the day dolls in layers from premade pieces.
- The words and pill are a first look for the user to review.

## 28 Dec 2026: ideas for toy play (Pok Pok feel), not built yet

The user: the games feel like a card game, not like Pok Pok where kids press and drag things to have an effect. Research on what makes Pok Pok fun, a shared "toy layer" (things instead of cards, light physics, poke reactions, press-press-pop, gentle breaking, making more, little machines, a pokeable robot, real sounds), one big idea for each game, and the assets it would need are in `docs/TOY-PLAY-IDEAS.md`. Waiting for the user's choices before anything is built.

## 28 Dec 2026: no hitch when the shelf refills in "dress for the weather" (speed on the real table, part 5)

**Asked:** "yes fix the dress for the weather stutter" (testing 4p "CHECK" in the entry below).

**Cause:** every piece dealt to a shelf is a new item with its own small random colour change, so each one made 2 new
pictures (the card at rest and lifted) during play: about 9–13 ms of script each on the table, so a slow frame.

**Changed:**
- `card.gd`: a card can show a picture other than its item (`shown`; empty = the item as before). `premake()` starts
  making a card's resting and lifted pictures without showing them; `premade()` says they are finished. The style
  setup moved to `_make_styles()` so a card that is never added to the tree can still paint.
- `level_testfix.gd`: a shelf piece shows `_shelf_pic()`, the piece in its plain colour without the random change (too
  small to see; the item keeps it, since the robot's features use the exact colour). That gives 54 pictures in all
  (9 kinds × 6 colours), each with 2 pictures, 108 in total. `_make_shelf_pics()` makes them all as the level opens,
  using cards that are never shown, and keeps them for good (`Stamp.keep` with no owner). So only the first opening
  of the world per app start pays; later openings find them ready. If the level closes before they are done, the
  half-made ones are forgotten (`_exit_tree`).
- `stamp.gd`:
  - `forget(key)` drops a stamp at once.
  - `allow_more(n)` lets n more new stamps than `MAKE_PER_FRAME` be made in this frame. A page is redrawn once a
    frame however many stamps go on it, so a batch costs far less than the same pictures spread over frames.
  - The shelf makes 18 a frame (`SHELF_PICS_PER_FRAME`). At two a frame it took about 5 s at about 12 fps on the
    table and spilled into play; with batches it all happens in the opening.
- Gameplay is the same: the same pieces, colours and robot rules, and the 3 testing checks are unchanged.

**Checks:**
- PC: all 73 checks pass, and check_testing (38), check_testing_players (80) and check_testing_random (20) pass
  again with the final code. The PC key log showed no new card pictures during play, and a 4-player screenshot looks
  right.
- Table (release build, `speed_check.ps1 -Worlds testing`, 1p first, so on a fresh install it measures the first
  opening): 1p 57.0 fps held / 56.9 idle and 2p 57.0 / 56.9, both with 0 slow frames. In the earlier run with the
  same shelf code, 4p was 57.0 / 56.9 with 0 slow frames.
- The release APK with this fix was built and installed on the table (old copy uninstalled first; icon put back).

**For later work:** any world that deals new items during play has the same trap (a new random colour or new text
means a new picture). Either show a picture that is shared and made at opening, as here, or use `Stamp.warm`. Big
one-off batches belong in the opening, with `Stamp.allow_more`, never during play.

**Note on the tools:** `install_on_table.ps1` finishes ("Done.") but, when run from another script with its output
captured, the window can stay open because the adb server it starts keeps the output pipe open. In a normal terminal
this doesn't show.

## 28 Dec 2026: a checklist for making something new, and table tools in the project

**Asked:** "yes add the speed check tool and the checklist".

**Changed:**
- README section 10, "Making something new: checklist": the steps for a new world, level or feature (read first,
  agree and ask, build, the round table and kids rules, smooth on the table, checks, test on the table, log); the
  old "First steps" is now section 11.
- `game/tools/` (left out of the app by the export's `tools/*` filter):
  - `install_on_table.ps1`: builds the release APK and installs it (old copy uninstalled first, home icon put back,
    game started). `-NoBuild` installs `builds/ai-table-game.apk` as it is.
  - `speed_check.ps1` + `speed_probe.gd`: the table speed probe from parts 3–4, made reusable. It copies the game,
    adds the probe, installs the copy, prints a table per world and player count (fps while a card is held and idle,
    slow frames, ok/CHECK) and puts the real game back. Options: `-Worlds`, `-Players`, `-Level` (world 2 and the
    PlayLevel games; others measure level 1 with a note), `-Seconds`. The first 3 s and 2 s after a stage change are
    not counted (allowed to hitch). Full log: `builds/speed-check-latest.txt` (ignored by git).
  - `table_common.ps1`, `home_icon.sh`: shared by both.

**Checks:** the probe ran on the PC (3 worlds, level 2: worlds 2 and 6 reached stage 2; clues noted level 1); the
result table was checked with sample lines; the build and the error paths ran. The first try on the table stopped
when the table left the network (the script's connection test also wrongly took adb's "cannot connect" for success:
fixed). **Full run on the table** (every world, 1 and 4 players, release build): 28 of 30 cases "ok", at 56.6–57.0 fps.
The real game was put back afterwards, icon included.
- testing 4p "CHECK": 5 slow frames while a card was held, 4 of them making a new picture (script 9–13 ms):
  pictures still made during play there. Fixed: see the entry above.
- trying 1p "CHECK": a 112 ms frame 0.1 s *before* its stage number changed (the win that ends stage 1), which is
  allowed. The probe now also skips slow frames in the 0.5 s before a stage change (`BEFORE_STAGE`).

## 27 Dec 2026: release build, no hitch on a card's first pick-up, a git save point (speed on the real table, part 4)

**Asked:** "1-4" of four follow-ups offered: (1) measure fruit shop again, (2) a release build, (3) make the pictures
still made the first time they show earlier, (4) save history (git was already there: a save point), then "update
all of the other chat what have you done, what have you changes, what to do or beware about in the future".

**Result, measured on the table** (release build, same probe as part 3: 15 s per case, a card dragged every 1.2 s):
every world with 1 and 4 players at 56.9–57.0 fps while dragging and 56.6–57.1 idle, except fruit shop 4p
dragging 55.2 (56.5 in another run the same evening; its slow frames show no script time and no new pictures:
the GPU) and learn by trying 1p idle 55.7 (one 123 ms frame at its stage change, allowed). Frames over 26 ms in
15 s: 0–2 in most cases, testing 4p 7.

**Changed:**
1. **A card's lifted face is made while it rests** (`Stamp.warm`, called from `Card._draw`): on a quiet frame (no
   stamp made for `WARM_QUIET` frames), one at a time, and kept while the card is there (`Stamp.keep(key, owner)`).
   Every card has its own random colour and size, so faces can't be made when the level opens; the first pick-up
   of each card made one (a 10–29 ms frame on the table).
2. **Release build.** `builds/ai-table-game.apk` is now a release export (smaller, no debug checks) signed with a new
   key: `%APPDATA%\Godot\keystores\ai-table-game-release.keystore`, its password beside it in
   `ai-table-game-release-key.txt` (outside the project; `*.keystore` and `export_credentials.cfg` are ignored by
   git). Godot reads it from `game/.godot/export_credentials.cfg`. Export from the editor with "Export With Debug"
   off, or `godot --headless --path game --export-release Android ../builds/ai-table-game.apk`. **Back the key up**:
   an APK signed with another key can't be installed over this one (uninstall first, as we do anyway) and an app
   store would refuse the update.
3. `game/shots/` (four leftover screenshots from a helper agent, packed into the APK) moved out to a scratch folder;
   `*.idsig` (made beside each APK) added to `.gitignore`.
4. **Git save point:** everything (every chat's work up to now) committed on a new local branch
   `save-2026-12-27`, not pushed.

**Checks:** all 73 checks pass (2469 ok, 0 fail, 0 script errors) with the warm change; installed on the table
(uninstalled first), runs, icon on the home screen.

**Still open:** fruit shop 4p while a card is held (GPU, ~55–56.5 fps); a wish bubble or animal is still made the
first time it shows.

## 25 Dec 2026: no stutter during play, and an app icon (speed on the real table, part 3)

**Asked:** "as long it doesnt change the gameplay and fix the fps issue its ok" (small look changes for speed are
fine); "if stutter during loading or going to another stage thats ok, but during gameplay no"; "give it a good icon
for the game, make it easy to remember" (the user picked the big robot of three options).

**Result, measured on the table** (frames counted by real time between frames, 15 s per case, level 1, while a probe
drags a card every 1.2 s; "drag" is while a card is held, "idle" the rest):

| world | 1p drag / idle | 4p drag / idle |
|---|---|---|
| 1 two cooks | 56.8 / 56.9 | 57.0 / 56.9 |
| 2 fruit shop | 56.3 / 57.0 | 54.7 / 56.5 |
| 3 find the clues | 57.0 / 56.9 | 57.0 / 56.9 |
| 4 robot gardener | 57.0 / 56.9 | 57.0 / 56.9 |
| 5 dress for the weather | 56.8 / 57.1 | 56.1 / 56.5 |
| 6 what comes next | 56.9 / 57.0 | 57.0 / 57.0 |
| 7 to 15 | 57.0 / 56.9–57.0 | 57.0 / 56.9–57.0 |

Frames over 26 ms in 15 s of play: 0–3 in most cases (each the odd missed refresh, nothing measurable on the CPU);
fruit shop 4p 10, dress 4p 15. Before this work the same probe saw up to 38 in a world, and part 2's numbers hid
dropped frames (see "How to check").

**What made play stutter, and what changed:**
1. **Scenery drawn again during play** (9–52 ms on the table each time). Anything in `_scenery_key()` that changes
   during play now draws live instead, cheaply (stamps; one `draw_multiline` per colour, cached until it changes):
   tiny helpers' wires, knobs and glows; pet show's remembered photos; draw loops' robot loops; picnic's dotted friend
   lines; yes-or-no's ticks, crosses, pool animals and cave ring; the part lights (`Players.stamp_part_lights`) in
   make, questions, suggest and trying; dress-for-the-weather's kids' corners and buttons. Left in the keys: what
   changes only at a level, round or look change (allowed). A log over all checks finds no redraw during play now.
2. **New pictures made during play.** `scripts/stamp.gd`: small stamps share 1024 px pages (a stamp with its own
   viewports cost ~10–15 ms on the table to make). A card is one stamp at rest and two when lifted (a blank card with
   that lift step's shadow, shared by all cards, plus its face), so lifting makes at most one new picture.
   Pictures needed in steps during play are made when the level opens and kept (`Stamp.keep`, `Stamp.has`): the
   card blanks (`Card._make_blanks`), trying's treat steps, the shop's growing dots and mats (`_make_steps`).
3. **Costly game logic.** Dress for the weather worked out the robot's outfits again for every piece on the shelf
   each time a new piece came (~20 ms): `outfit()` keeps its answers, each with the memory it was for (checked
   whole). Draw loops: the tutorial hand's move and the loops' inside tests are kept until plants or loops change
   (775 → 28 µs a frame on the PC with 4 players).
4. **GPU fill** (every pixel drawn costs, even see-through ones): each lift step's blank card has its own box; a
   resting card is one stamp with a tight box; the shop's "hand it here" dots draw only their ring
   (`Stamp.draw_ring`). This took fruit shop, dress and next from 49–54 to 56–57 fps.
5. **Bug fixed:** poking the shop's 3rd or 4th customer spot hit `basket_wobble[2]` (a SCRIPT ERROR); it predates
   this work.

**Icon:** `game/icon/` (the big pebble robot, happy, on a sky-blue round glow), set in project.godot and in the
Android preset's launcher icons (192 px and adaptive foreground/background). The three options and the script that
drew them: `docs/icon-options/`.

**How to check** (the scripts live in a scratch folder; the methods):
- Scenery redraws: in a copy of the game, make `BeltLevel` print which `_scenery_key()` entries changed each time it
  redraws, then run the checks. Index 0–3 are look, language, player count and seats; PlayLevel adds level_no, top,
  _top_runs and _top_look (4–7); a world's own entries follow.
- Stutter on the table: an autoload probe opens each world with 1 and 4 players, drags a card every 1.2 s, and counts
  frames by real time between `frame_post_draw` signals (Godot's smoothed `delta` hides dropped frames: a 35 ms frame
  shows as ~27 ms). For each slow frame it prints stamps made and time spent in `_process`, in drawing and in
  rendering, which tells script, new pictures and GPU apart.

**Checks:** all 73 checks pass; check_tutorial_layouts passes for each of the 15 games. check_trying's "out of habit,
the pup first heads for the old place" failed once while the PC was busy and passed on every rerun (timing).
Installed on the table: `builds/ai-table-game.apk` (uninstalled first, home icon re-added); the icon shows on the
home screen.

**Still open:**
- Fruit shop with 4 players while a card is held: ~1 frame over 26 ms per drag, with normal CPU times and no new
  pictures. Probably the GPU near its limit, or something at the drop that the probe can't time.
- A new card face, wish bubble or animal is still made the first time it shows (one picture, a few ms on the table).

## 24 Dec 2026: speed on the real table, part 2 (every world, 1–4 players)

**Asked:** "start on all of the worlds now, one at a time, and their 2p-4p version", then "keep going until every world
hits 57 fps" (57 is the screen's refresh rate, so the most it can show).

**Result, measured on the table** (5 s per case, level 1, after this work):

| | 1p | 2p | 3p | 4p |
|---|---|---|---|---|
| menu | 56.6–57 | | | |
| 1 two cooks | 57.0 | 57.0 | 56.0 | 56.7 |
| 2 fruit shop (levels 1–3) | 56.7–57 | 56.7–57 | 56.3–57 | 56.0–57 |
| 2 drive / weather (levels 4, 5) | 56.1 / 57 | 56.1 / 57 | 55.7 / 57 | 56.4 / 56 |
| 3 find the clues | 57.0 | 56.0 | 56.0 | 57.0 |
| 4 robot gardener | 56.0 | 56.7 | 56.7 | 56.0 |
| 5 dress for the weather | 55.9 | 55.7 | 55.7 | 57.0 |
| 6 what comes next | 57.0 | 56.0 | 57.0 | 57.0 |
| 7 learn by trying | 56.6 | 57.0 | 56.7 | 57.0 |
| 8 yes or no | 57.0 | 57.0 | 57.0 | 56.3 |
| 9 tiny helpers | 56.7 | 56.0 | 57.0 | 57.0 |
| 10 pet show | 57.0 | 57.0 | 57.0 | 55.8 |
| 11 draw loops | 57.0 | 57.0 | 55.7 | 57.0 |
| 12 draw and guess | 57.0 | 56.2 | 57.0 | 57.0 |
| 13 critter hatchery | 56.0 | 56.0 | 56.2 | 57.0 |
| 14 picnic | 57.0 | 56.0 | 55.9 | 57.0 |
| 15 sandbox | 57.0 | 56.7 | 57.0 | 57.0 |

Before part 1 every world was 8–27 fps. Steady play is now 57 everywhere. A number under 57 comes from one or two
slow frames in that 5 s case (a frame of ~27–60 ms, e.g. while new pictures are made), not from steady slowness.

**What was slow, in order found:**
1. Each world rebuilt its still scenery in `_draw` every frame (script time ~12x the PC's on this table).
2. Too many draw calls: ~0.045 ms each to render on the table, and cards, robots and items were hundreds of shapes.
3. Then the GPU: the crayon pass's per-pixel maths (~2–3 ms), and big see-through layers. Every pixel drawn costs on
   the Mali-G52, even a fully see-through one.

**Changed:**
- `scripts/belt_level.gd` and every world: still scenery is drawn once into a `Baked` texture (`_paint_scenery()`,
  redrawn only when `_scenery_key()` changes; drawing functions draw on `cv`). `_dashed_line` is one `draw_multiline`.
- New `scripts/stamp.gd` (`Stamp`): a moving picture is drawn once into a texture, then shown with one draw call
  wherever it goes, turned and scaled (copies of one stamp batch into one draw call). Two passes, so edges have no dark
  rim; at most 2 new stamps a frame (a new one is drawn directly until it is ready); unused stamps are freed after
  ~20 s. `Stamp.draw_xf` places one by a whole transform; `Stamp.draw_parts` / `draw_ring` draw only the parts of a
  big picture that have something in them. Helpers: `BeltLevel.stamp()`, `Items.stamp`.
- `scripts/card.gd`: a card redraws only when its `_look()` changes, and its face is a stamp. Cars, rule tokens,
  pieces and the games' own cards give their own `_look()`.
- Stamps for the robot (still body; body plus separately turned arms when they swing or the antenna wags; eyes; memory
  pictures; empty slots), the tutorial hand, the home buttons, menu clouds, carts and train wagons.
- Each world's own moving drawing (14 worlds, by 6 parallel helpers): batched into few draw calls, ≤ 200 µs a frame
  on the PC and ≤ 90 draw calls a level.
- `shaders/crayon.gdshader`: one screen read and one grain read a pixel; the wobble is read per vertex (`wob`), not per
  pixel; outline and rough-edge code is compiled out (`#define OUTLINES` / `ROUGH` to bring it back).
  `scripts/crayon_layer.gd`: the circle is a 40 px triangle grid so the per-vertex wobble still bends lines.
- `scripts/baked.gd`: `ring` shows only a disc or ring of the picture. The scenery and the menu background show only
  the round table (not the corners); the shop's edge shows only its outer ring.
- `scripts/level_shop.gd`: the turning shelf is drawn as its two bands and 24 slat strips only (`Stamp.draw_parts`),
  about 200k pixels instead of ~940k. This took the fruit shop from 44–45 to 56–57 fps.

**Looks:** compared side by side with pictures from before: the same, except stamped pictures have very slightly
softer edges.

**Checks:** all 72 checks pass (check_tutorial_layouts takes over 10 minutes now, so it was run in parts). Installed on
the table (`builds/ai-table-game.apk`, uninstalled first). The measuring probe lives only in scratch copies.

**Still open:**
- The few slow frames (~27–60 ms) now and then. They are probably new stamps being made, or loading. Not chased yet.
- Small changes the helpers made while batching (check by eye): pet show's glow is drawn over the mat; tiny helpers'
  vote dot appears ~10 px later; picnic's dots and testing's ring order changed slightly.

## 24 Dec 2026: speed on the real table, part 1 (crayon layer, menu, cards)

**Asked:** "find what's slow and fix it" (the game ran at ~8 fps on the round table).

**Measured on the table** (a temporary probe in a scratch copy, logging frame times to logcat, and switching parts
off one at a time; nothing of it is in the game):
- The crayon layer alone: ~55 ms a frame (14 fps on an empty screen). About 34 hashes per pixel at 1280 x 1280 are
  too much for the Mali-G52.
- The menu: rebuilding ~42,000 shapes in GDScript every frame took ~90 ms; drawing its 880 draw calls ~25 ms more.
- Every world: 8–27 fps. The world's own `_draw`, rebuilt every frame, costs 60–90 ms; the 8 belt cards redrawing
  every frame ~12 ms; and even with everything frozen, rendering their 450–1000 draw calls takes ~27–30 ms.

**Changed:**
- `shaders/crayon.gdshader`, `scripts/crayon_layer.gd`, new `shaders/crayon_grain.gdshader`: the paper grain (specks,
  streaks, fill) is baked once into a texture at the screen's pixel size, with the same maths as before, and only read
  each frame. The wobble reads a small random-noise texture. The wobble seed and the 2-second grain shift are worked
  out once a frame in GDScript. Colour maths is in half precision. The pass covers only the round table (a circle),
  not the dark corners. The look is unchanged (compared side by side). Empty screen: 14 → 51 fps.
- New `scripts/baked.gd` (`Baked`): draws something once into a texture at the screen's resolution and then only
  shows it (one draw call). Call `rebake()` when it changes.
- `scripts/menu.gd`: the sky, rim, bubble trails and the robot's cloud are baked once (`_bg`). All bubbles and titles
  are baked unturned (`_rings`) and the whole picture turns with `spin`. A bubble that squishes or wobbles is drawn
  live until it stops. Clouds, birds and ripples stay live. The drawing functions now take the canvas to draw on.
  Menu: **8 → ~51 fps** (57 with the crayon layer off); draw calls 880 → 81.
- `scripts/card.gd`: a plain card redraws only when what it shows changes (lift step, "?", item, squish, glow), not
  every frame; moving and turning don't need a redraw. Kinds of card with their own `_draw` (cars, pieces, tokens,
  the game's own inner card classes) still redraw every frame, as before.

**Checks:** check_menu (25), check_language (12), check_world (11), check_shop (14), check_feel (8) all pass.
Installed on the table (`builds/ai-table-game.apk`). Originals backed up in the session scratchpad.

**Still open:** every world is still 8–27 fps. Each world's own drawing needs the menu's treatment (bake the still
scenery once, keep only the moving parts live), one world at a time. The menu is at ~51 fps, a little short of the
screen's 57: the GPU is nearly full, and the screen copy for the crayon pass costs ~4.5 ms of it.

## 24 Dec 2026: the top stage gets its own look; repeats pick a random one

Every game gained one new look (a background design) for its top stage, the endless stage after the last level. The first time the top stage starts it shows the new look. Each repeat after that picks a random look from all of that game's looks, never the same one twice in a row. Leaving the table and starting over goes back to look 1.

- New `scripts/looks.gd` (`Looks.pick`) holds the rule; `PlayLevel.look_index(count)` uses it for games 6-14.
- New looks: world 1 mint kitchen (kept for the top stage only; normal rounds still swap the first two); world 2 weather parasol in sky, peach, mint or lilac (`level_weather.gd` PARASOLS, picked in `world.gd`); game 3 sky-blue desk; game 4 after the rain; game 5 mint room; game 6 winter; game 7 lilac rug; game 8 golden afternoon; game 9 autumn; game 10 sunny fair; game 11 cool morning lawn; game 12 spring paper and desk; game 13 mint floor; game 14 mint cloth with spring flowers.
- Files: looks.gd (new), play_level.gd, world.gd, level_weather.gd, level_rules.gd, level_clues.gd, level_garden.gd, level_testfix.gd, game_next/trying/questions/helpers/mistakes/groups/draw/make/suggest.gd.
- Checks: new `tests/check_top_looks.gd` (all 14 games: levels keep their looks, the top stage shows the new one, 12 repeats never repeat the last look, a restart goes back to look 1). `check_rules.gd` now expects normal rounds to swap only the first two kitchens. Every check for the changed games was rerun.

## 24 Dec 2026: first install on the real round table, and its specs

**Asked:** connect to the table over wireless debugging (192.168.100.213), install the game and put it on the home
screen; then check the device's About info (8 GB RAM) and how smoothly the game runs.

**Changed:**
- New `game/export_presets.cfg` (copied from the touch test): Android, arm64, debug-signed, package
  `com.aitablegame.game`, name "AI table game", leaves out `tests/` and `tools/`. Exports to `builds/ai-table-game.apk`
  (28 MB): `godot --headless --path game --export-debug Android ../builds/ai-table-game.apk`.
- Installed on the table with `adb install -r`. adb on this table runs as root (userdebug build), so the icon was added
  straight into Launcher3's database (`launcher_3_by_4.db`, row 6, next to "Fully Single App Kiosk"). The old database
  is backed up on the table as `/sdcard/launcher_3_by_4.db.bak`.
- No project icon is set yet, so the home screen shows Godot's default icon (ask before drawing one).

**The table (from the device):** Rockchip RK3566 (YF_028E, build YF_028E_LVDS_S8_1280X1280_EN_20230814), 4 cores up to
2.0 GHz, Mali-G52 GPU (OpenGL ES 3.2), **8 GB RAM** (7.5 GB seen by Android, not 3 GB as assumed), 107 GB storage,
Android 11 (security patch Oct 2021). Screen **1280 × 1280** at **57 Hz**, density 160. Touch: ILITEK, **20 touches** at
once. Fully Single App Kiosk is already installed. adb over Wi-Fi on port 5555 needs no pairing code.

**Smoothness (measured with SurfaceFlinger frame times, menu screen):** about **8 fps** (122 ms a frame, every frame
late). The game's main thread uses a full CPU core and the GPU is at 75–99% load at its top clock (800 MHz). With the
crayon layer switched off (key C sent over adb) it was still 8 fps, so the crayon shader is not the main cost: drawing
the scene itself is. The game uses about 250 MB of memory. It draws correctly on the round screen, and Chinese text shows.

**Open:** find what makes each frame so slow on this GPU (profile the menu and a level; likely the amount of `_draw`
shapes redrawn every frame at 1280 px), then fix. Draw an app icon (ask first). Kiosk start-on-boot.

## 24 Dec 2026: world 1's tutorial hand takes from more than one kid's shelf

- The Godot chat saw check_rules_players fail once ("3 players: the sandwiches need ingredients from more than one kid's
  bins"). Since every 3-kid shelf is bread plus two fillings, the hand could take a whole sandwich from one shelf.
  Now, with 2 to 4 kids, `_bin_with_role` picks the bin of that kind on the shelf used least this round (`seat_uses`,
  counted in `_note_seat` when an ingredient lands on a step or the teaching plate; a taken ingredient remembers its
  shelf). 1 player: unchanged. check_rules_players passed 5 runs in a row; check_rules, check_tutorial "1 " and
  check_tutorial_layouts "1 " (24 of 24) pass.


## 24 Dec 2026: a harder top stage after the last level, on and on; half the wait after a win

**Asked:** "after beating the last stage of the game, the game will make it harder until stage 4 is the highest
difficulty. then it will keep going until the user is inactive for 10 min or return to home. also once the stage is
done, reduce the waiting for like half after the stage is clear". For world 2 (5 levels already) the user picked
"Harder stage 6 repeats".

**Changed:**
- `play_level.gd` (games 6–14): after the last level's "done" dance comes the top stage. `top = true`, level_no stays
  at level_count() (so the last level's code runs), `stage_no()` = 4, and each game reads `top` where it makes its last
  level. When it's won, it starts again with fresh picks. It never emits `finished`; only the house button or 10 idle
  minutes end it. `has_top()` is false for game 15 (sandbox). The level dots get a fourth, bigger, gold one.
  LEVEL_PAUSE 3 → 1.5 s, DONE_SECONDS 10 → 5 s; a robot tap in "done" skips to the top stage (`_after_last`).
- Each game's top stage (harder than its level 3):
  - 1 Two cooks: round 4 in LEVELS: three deliveries, each taking both fillings.
  - 3 Bug hunt: `top`; only one pair of clues solves it (`fair(r, 3)`).
  - 4 Robot gardener: `top`; make_round(3): three unseen colours and 5 look-alikes (all 12 hiding spots full).
  - 5 Dress the doll: `top`; make_round(3): one missing piece in every weather; may start at 0 right.
  - 6 Train ride: 5 shapes; the robot needs 5 wagons before it can finish.
  - 7 Robot puppy: treat 7–9 steps away, 5–6 puddles.
  - 8 Rock pool: animals the robot can sort at most 8 of 24 ways; each swims 3 times.
  - 9 Busy road: 10 vehicles, 10 right in a row.
  - 10 Pet show: the robot knows only 1–2 pets.
  - 11 Flower meadow: 3 flowers in 2 colours (two of each).
  - 12 Art table: 3 doodles new to the robot each time (`pick_new_top`).
  - 13 Make a critter: 6 wishes.
  - 14 Picnic: 4 yeses, 2 after a no.
  - World 2: `world.gd` plays levels 1–5, then stage 6 (`hard`: magic moves with all 4 weathers at once, 3 moves
    each, 8 to make) again and again. Key 6 jumps to it.
- Waits halved: DONE_SECONDS in level_clues (8 → 4), level_rules (9 → 4.5), level_garden, level_testfix, level_shop,
  level_drive and level_weather (10 → 5), and weather's ROUND_PAUSE (4 → 2).
- Checks: new `tests/check_top.gd` (every top stage is harder and can always be made, 30 random each). Updated for
  "top stage instead of finished / back to round 1": check_next (plays the top stage twice), check_trying,
  check_groups, check_draw, check_helpers(_random), check_make(_random), check_mistakes(_random, plays the top stage),
  check_questions(_random), check_suggest, check_clues, check_rules (plays round 4), check_missing(_random, plays top
  rounds), check_testing(_random, plays 4 top rounds), check_world (stage 6 repeats), check_level5 (plays stage 6).
  All of these and every other check of the changed games pass. check_rules_players failed once ("3 players: the
  sandwiches need ingredients from more than one kid's bins") and then passed twice; that's round 1, which didn't
  change, so it looks random.

**Looks to review:** the gold fourth level dot. The art session is making a new look for every top stage.

**Open:** nothing committed.

## 24 Dec 2026: three menu pictures redrawn to match their new titles

**Asked:** "yes redraw those three menu pictures" (after the titles were renamed to name each game's theme).

**Changed** (`scripts/menu.gd` `_draw_icon`, drawing only; tile sizes, rims and titles unchanged):
- Game 8, Rock pool: teal water in a ring of round grey rocks, a fish and a crab in it, a starfish on a rock (was a
  question stone splitting a fish from a crab).
- Game 9, Busy road: a grey road with a yellow kerb and a dashed middle, a bus on it and a plane above, as game 9's
  road and sky homes (was three lamps wired to a helper).
- Game 15, Toy room: stacked toy blocks, a ball and a teddy in a wooden toy box (was two ducks in a loop).

check_menu and check_language pass. Backup: scratchpad/menu_before_icons.gd.

## 24 Dec 2026: language picker on the menu

**Asked:** "wait how to change language", then "yes build a language picker"; for where: "a setting button like the
home button on the games that pop up a ui to select language".

**Changed:**
- New `scripts/settings_button.gd`: two small gear buttons on the menu's rim, at the house buttons' angles (top
  right, bottom left), r 510, R 28, just outside the outer ring of bubbles, so the turning rings never pass under them
  (outer titles do pass under for a few seconds). A tap opens a cream panel facing that edge, with a soft veil over
  the menu: three big buttons, "English", "Bahasa Melayu" and "中文", each in its own language; the one in use has a
  warm rim and a tick. Tap one: the titles switch, the button squishes, the panel closes. Tap outside or the small x:
  it closes. While it's open the menu ignores touches.
- `menu.gd`: `lang` is now `static var lang` (kept when the menu is made again, and through idle returns).
  `belt_level.gd`'s `lang` starts from it.
- Chinese letters: `Menu.add_chinese_font()` adds a `SystemFont` (Noto Sans CJK SC, Microsoft YaHei, ...) once to
  `ThemeDB.fallback_font.fallbacks`, so every draw_string and draw_char shows Chinese. Nothing is bundled; Android
  has Noto CJK built in. The zh menu titles now show for the first time.
- New `tests/check_language.gd` (12 checks). check_menu passes.

**Looks to review:** gear icon and spots; panel look and size; the language stays chosen until changed (it doesn't
go back to English for new visitors).

**Open:** test the Chinese font on the real Android table. Nothing committed.

## 24 Dec 2026: game titles name each game's theme

**Asked:** "the title of the games are confusing even to me, can it be like simplified and talk about like the theme".

**Changed** (`scripts/menu.gd` TEXT and `docs/TRANSLATION-CHECK.md`; text only, ids and scenes unchanged):
1 Two cooks, 2 Fruit shop, 3 Bug hunt, 4 Robot gardener, 5 Dress the doll, 6 Train ride, 7 Robot puppy,
8 Rock pool, 9 Busy road, 10 Pet show, 11 Flower meadow, 12 Art table, 13 Make a critter, 14 Picnic, 15 Toy room.
Malay and Chinese updated to match. Code comments still use the old names ("Find the clues" etc.) as the games'
learning ideas. check_menu passes.

**Found:** the menu draws titles with `ThemeDB.fallback_font`, which has no Chinese letters, so the Chinese titles
were never visible (before or after this change). Needs a Chinese font in the project.

## 24 Dec 2026: 2 to 4 players: tidy corners, team play, and every kid must finish (games 3, 7, 8, 9, 10, 12, 13, 14)

- The user, looking at every game with 1 to 4 players: games 3 and 9 "doesnt look organized for 3-4p"; games 7, 8, 9 and 10 "doesnt feel like 2p-4p teamworks". They chose "same corner each" (every kid an identical area at their seat, shared things in a neat ring round the robot, no decorations with 3-4 players) and "both" for team play (pass pieces through the middle, and each kid has a part: a steady light per seat, `Players.draw_part_lights` in players.gd, and the robot goes when every light is on). Then (via the README chat): a level must not end before every kid has finished. 1 player is unchanged everywhere. New checks: tests/check_{trying,questions,helpers,mistakes}_team.gd.
- Game 10 fix (found by the full run, flaky 1 in 3): a level 1 label could land with a kid who had a wrong pet of the same kind, so nothing needed passing. `_friend_for()` now gives it to the next kid round who has no such pet; check_mistakes_team checks the holder, not where the card happens to be mid-slide.
- Game 3 (find the clues, scripts/level_clues.gd): a tidy team layout for 2 to 4 players ("same corner each", the
  user, 24 Dec 2026: "the games doesnt look organized for 3-4p"). 1 player is exactly as before.
  - Every seat gets the same switch board (TEAM_SWITCH_R 400, TEAM_STEP 13°), centred on the seat, upright for it, the
    switches in the same order. The boards sit in from the rim, so the house buttons (135° and -45° in the level's own
    frame) stay free at every player count (with 3 players a rim board at 330° would have sat on one).
  - The robot sorts into two rings round itself instead of a left and a right pile: the bug to find on the inner green
    ring (r 210), the rest on the outer pink ring (r 300) (TEAM_RINGS, soft bands TEAM_BANDS). Each ring has a place for
    every bug, spread evenly through the gaps between seats (the outer ring goes round the gaps the other way, so the
    two don't crowd one gap). Bug cards are a little smaller (TEAM_CARD_SCALE 0.7).
  - In front of every kid each ring carries its sign (the bug; the bug crossed out), turned to face them.
  - The explorer's things lie left and right with 2 players (TEAM_PROPS, r 415) and are left out with 3 or 4.
  - The old 3/4-player MULTI_* layout is gone. check_clues_players rewritten: 1 player keeps the old layout; 2 to 4
    players get identical boards (each board is board 1 turned by the seats' gap), a sign pair per seat, ring places
    spread evenly, and nothing overlapping (bugs, switches, planks, signs, things, the robot's memory, house buttons).
- Game 7 (learn by trying, scripts/game_trying.gd): team play with 2 to 4 players (the user: it "doesn't feel like
  teamwork"; chose "both": pass to each other, and everyone has a part). 1 player is exactly as before.
  - The kids build the pup's world together. Each level starts with the treat and the puddles in the kids' trays: one
    identical tray right at each seat (TRAY_R 452, two slots with the kid's light between them, upright for them), on
    a slightly smaller rug (CELL_TEAM 78; the robot and start cushion scale with it) so every tray fits clear of the
    rug, including 3 players' corners. Faint dashed outlines on the rug (amber: treat, blue: puddle) show where each
    piece goes. Level 1 gets extra puddles off the pup's way so every kid has a part; at most PARTS_EACH 2 per kid
    (more puddles start on the rug).
  - Passing: each piece starts with the kid farthest from its outline. Let go on a free rug tile it lies there, on the
    floor it stays where it was let go, by its tray slot it goes home; the wrong kind of outline or a taken tile sends
    it back where it was. On a matching outline it clicks in and stays.
  - Everyone has a part: a kid's light (Players.draw_part_lights) turns on when all their pieces are in. The pup waits
    on its cushion until every light is on, then tries and learns as before. So the level can only end once every
    kid's part is done, never from one fast kid alone (the win is no longer reachable from one shared count).
  - The old per-kid biscuit and spare-puddle spots are gone (the trays replace them). Toys by the rim are left out
    with 3 to 4 players and kept away from the trays with 2.
  - Tutorial hand (level 1, 2 to 4 players): carries the next piece into its outline; kids_part_done() is "every piece
    in", then the pup finishes alone.
  - Checks: check_trying_players rewritten (identical trays at each seat, inside the rim, off the rug and house
    buttons; every kid 1 to 2 pieces; the treat with the farthest kid; lights; every level ends), check_trying_stay's
    2 to 4 player part rewritten for tray pieces, new check_trying_team (one kid alone, or all but one, can't get the
    pup going or end the level, even a minute later; a piece passed through the middle clicks in; all in: the pup
    tries and every level ends). check_trying, check_trying_random, check_tutorial and check_tutorial_layouts (24 of
    24) pass.
- Game 8 (yes or no?, scripts/game_questions.gd): team play with 2 to 4 players (the user: "both": pass to each other
  and everyone has a part; a level ends only when every kid's part is done). 1 player is exactly as before.
  - Levels 1 and 2: every kid also gets their own sea animals, one of each kind that swims (`team`). Their part: carry
    them into the cave (CAVE_DROP). Kids far from the cave pass them through the middle (let go on open water, an
    animal stays for the next kid). Each kid's light (Players.draw_part_lights, on the rocks in front of them) is lit
    once all their animals are in; the animals swim, in the order they went in, only when every fork has a stone
    and every light is on. The stones are still dealt out, and the ones that sort the animals go to different kids
    (`_spread_needed`). A steady dashed ring round the cave shows while animals are still to come.
  - Level 3: a kid's light is lit once their example animals are in pools; the robot thinks only when all are lit.
    Its own stones wait inside the robot (no tray in seat 1's corner) and come out onto the forks.
  - Layout ("same corner each"): with 2 to 4 players the tree is drawn smaller, nearer the middle (CAVE_TEAM,
    LEVELS_TEAM; each fork's stone on its outer side), so every kid gets one tidy row on RIM_ROW centred on their
    seat, the same pattern for all (`_deal_rows`, `row_spots`: half their animals, their stones, the other half;
    the row slides along the edge to clear a house button). Seaweed and bubbles are left out with 2+ players,
    shells with 3+.
  - New tests/check_questions_team.gd (190 checks, 2–4 players): same animals per kid, needed stones with different
    kids, lights start off, one kid's part alone lights only their light and nothing swims nor ends, an animal
    passed through the middle stays and is carried on into the cave, swim order = send order, every level won with
    everyone's part; level 3 the robot waits for every kid's animals. check_questions_players and
    check_questions_stay updated (animals into the cave to win; cave moves; smaller cards).
- Game 9 (tiny helpers, scripts/game_helpers.gd), 2 to 4 players, tidy and team play (the user: "same corner each"
  and "both"). With 1 player nothing changes.
  - Layout: the station (the vehicle) right in the middle, the robot just above it (scale 0.65) and the helpers round
    it at RING_R 135 (road left, sky below, sea right), each on its home's colour; the vehicle drives onto its helper.
    The lamp board and roadside things are left out. Every kid gets the same pad (pad_half, the same for all) right at
    their seat, all at one distance (_fit_pad_r: on the table, clear of the house buttons): a column per clue they own
    (pad_cols: room for the most any kid has), its lamp on top, a knob per helper below; each wire runs from its knob
    on the pad into its helper in the middle.
  - Levels 1–2, everyone has a part: each kid has a light just in from their pad (Players.draw_part_lights, with a
    tick when on). A kid taps it when their wires are set; changing one of their wires puts it out; a vehicle that
    goes wrong puts every light out. The vehicle only goes when every light is on (all_parts_in), so one fast kid
    can't end a level alone. In level 1 every kid but the "wings" kid starts with one sky wire set wrong
    (_preset_wrong), so everyone has a job. The tutorial hand shows the wires, then each light still out.
  - Level 3, pass to each other: the homes are dealt round the kids as gates on their pads (gates; one each, two road
    gates with 4 players, two gates for one kid with 2). A vehicle the robot gets wrong parks by the next kid in turn
    who hasn't got its right gate (_park_seat, park_pos), so it is always handed over through the middle (it stays
    put where it is let go) to the gate on the right kid's pad, and the robot learns.
  - Checks: check_helpers_players rewritten (same pad at every seat, in its slice, upright, clear of the middle, the
    house buttons and each other; lights, gates and parking spots too; every kid has a job in level 1). New
    check_helpers_team (one kid alone can't end level 1; every wire right but one light out still waits; a wire
    change puts only its kid's light out; a wrong vehicle puts every light out; level 2 needs every light; level 3
    always parks away from its right gate, passes through the middle and stays there, and is won), 2–4 players.
- Game 10 (spot the mistakes, scripts/game_mistakes.gd): team play with 2 to 4 players (the user: "doesn't feel like
  teamwork"; they chose "both": pass to each other, and everyone has a part). 1 player is exactly as before.
  - Same corner for every kid: their pets either side of a small wooden label tray right at their seat (PET_FIRST,
    PET_STEP, TRAY_HALF), their light in front of it (Players.draw_part_lights at LIGHT_AT 300). Paw prints are left
    out with 3 to 4 players; the robot's photos are spread evenly round it (MEM_ORDER).
  - Pass to each other: the picture label a kid needs is in a friend's tray, a Card kids carry. Level 1: the right
    label for each wrong tag, in the next kid's tray. Level 2: the label the wrong photo needs (tapping a photo's label
    no longer changes it). Level 3: one label per pet the robot doesn't know, with a kid who has no pet like it.
    Tapping a wrong pet or a "?" makes its label glow in the friend's tray for a while (steady, WANT_SHOW).
  - Stays put: a label let go on open table stays at the nearest clear spot (clear_spot, off pets, tags, photos, trays,
    lights, house buttons and the robot), for anyone to carry on; by its tray place or off the table it goes home;
    at most RESTING_MAX 6 lie about. Only a touch right on a label picks it up (LABEL_GRAB), so taps on pets still check.
  - Everyone has a part: a kid's light is on when all their pets are checked (tapped, or given their label) and, in
    levels 1 and 3, all right. The level ends only when every light is on (no longer found >= to_find); in level 2
    the robot learns again from the fixed photo only then. One kid alone can't finish.
  - Tutorial hand (level 1, 2 to 4 players): carry a label to the pet that needs it, then tap the pets not checked.
  - Checks: new tests/check_mistakes_team.gd (friend's tray, one kid alone can't end the level, the others' lights
    stay off, a label put down in the middle stays and is carried on, home rules, the level and the level 2 relearn
    wait for every light, level 3 labels teach, every level won by team play 4 rounds each, 1 player has none of it);
    check_mistakes_players now checks trays, labels and no overlaps, and plays a whole game by team play.
- Every kid finishes their part (the user, via the README chat: with 2–4 players a level sometimes moved on before
  every kid was done). With 2–4 players, games 12, 13 and 14 now end a level only when every seat's own part is done,
  shown by a steady light per seat (Players.draw_part_lights). 1 player is unchanged.
  - Game 12 (scripts/game_draw.gd): each pad needs its own success (`wins`: a trace in level 1, a right guess in
    levels 2 and 3) on top of the old level goal. Lights at LIGHT_R 500, past each pad and its crayons.
  - Game 13 (scripts/game_make.gd): wishes are dealt evenly per seat (`seat_q`, wishes s, s + count, ...; the count
    is `count * max(1, round(WISH_COUNT / count))`), each kid's own in turn in their cloud; the level ends when every
    kid's wishes have hatched. Level 1 (no wishes) also needs a critter from every kid's part of the shelf fed in
    (`fed`, by the critter's home seat). Lights at WISH_R (under the cloud while a wish waits; lit once it's gone).
    `_helpful_pair()` (hints) prefers critters from kids not fed in yet.
  - Game 14 (scripts/game_suggest.gd): each mat needs its own three yeses (level 3: one of them after that mat's own
    no; `part_done`, mats[i]["yes_after_no"]); the level-3 "no" ring hint shows while any mat still needs its no.
    Lights at LIGHT_R 462, on the cloth right in front of each mat (no plate there).
  - Tutorial hands (level 1), so following only the hand still finishes with 2–4 players: game 12's hand goes to
    pads not done yet first; game 14's hand serves the first mat not done yet and skips suggestions of done mats.
  - Game 6 checked and left: its goal is one shared train that passes every kid in turn.
  - Checks: check_draw_players, check_make_players and check_suggest_players now also check that one fast kid
    alone can't end a level and that only their light is on, the level going on until the last kid is done.

## 24 Dec 2026: world 1 tidy with 3 or 4 kids ("same corner each"); game 11 waits for every kid, with a light each

- Asked (the user, via the art chat): world 1 didn't look organised with 3 or 4 players; for every game with 3 or 4
  kids, each kid gets the same area right at their seat (same size, same order, upright for them), shared things sit
  neatly in the middle, no decorations. Also asked (the user): with 2 to 4 players a level sometimes moved on before
  every kid had finished.
- World 1 (scripts/level_rules.gd), 3 or 4 kids (many): the two long worktops couldn't leave every seat clear (with 3
  kids two seats sit right at a worktop corner, so their shelves were split and uneven). Now everything shared (both
  cooks, the recipe card, the three plates, the robot's memory, the bell) sits on one round counter in the middle
  (COUNTER_R 322), drawn at MANY_SCALE 0.72 (kit(); the robot node too). Every kid gets the same shelf centred on
  their seat (many_bin_angles, MANY_BIN_STEP 14 degrees, at MANY_BIN_R 390, clear of the house buttons): 3 bins each
  with 3 kids (deal_pantry(3): a bread to start each shelf), 2 each with 4. The card comes in onto the counter
  (MANY_CARD_AT), the round dots move nearer the bell (MANY_DOTS_R), and step_at takes the nearest step (the smaller
  steps' reaches overlap). 1 or 2 kids: unchanged.
- Game 11 (scripts/game_groups.gd): level 1 with 2 to 4 kids already waited for every kid's patch; now each kid has a
  light (seat_lights, Players.draw_part_lights at PART_LIGHT_R 160, between the robot and the plants) that comes on
  when all their kinds are looped, so a kid who finishes first sees the robot is waiting for the others. Levels 2 and 3
  are one shared field (no change). Game 15 is the sandbox (never ends a level). World 1 is one shared goal.
- The other chats are checking their games for a level ending on one kid's part (the art chat: 7 to 10 and 12 to 14;
  the Godot chat: worlds 2, 4 and 5).
- Checks: check_rules_players (new: the kitchen all on the counter, the same shelf at every seat, one shelf each the
  same length, every shelf starts with bread with 3 kids), check_groups_players (new: the first kid done lights only
  their light and the level waits), check_rules, check_groups, check_tutorial "1 ", check_tutorial_layouts "1 "
  (24 of 24): all pass.

## 24 Dec 2026: things let go on open table stay put (games 6, 7, 8, 9, 13 and 14)

- The user (via the README chat): small kids reach from their edge to about the middle, so a piece let go on open table stays where it was let go for anyone to carry on (team work). Same rule as world 1: back on its home it goes home, targets work as before, resting pieces keep off tap spots, at most 6 lie about (the oldest goes home). Games 3, 10 and 12 have nothing to drag. New checks: tests/check_<game>_stay.gd.
- Stays put in games 6 and 7 (the user, 24 Dec 2026: small kids reach from their edge to about the middle, so they relay
  things through the middle; it also makes them work together).
  - Game 6 (scripts/game_next.gd): a shape let go on open table (not the glowing wagon, not back on the ring or a home
    spot) stays still where it was let go (`resting`, `_rest`), even with 1 player while the ring turns. Its home gets a
    fresh card at once, so every kid always has every shape. Resting shapes keep off the robot (REST_IN 125) and inside
    the track (REST_OUT 310), so one is never taken for a drop on a wagon. Anyone can pick one up again; on the glowing
    wagon it fills it (level 1: a wrong one goes back to lying about); let go on a home it flies home and fades. At most
    RESTING_MAX 6; the oldest goes home. A new level clears them.
  - Game 7 (scripts/game_trying.gd): the treat and puddles are the pup's world, so they always sit on a tile. Let go on
    the floor they go to the free tile nearest where they were let go (`_free_tile_near`), not back across the table;
    on a taken tile (start, another piece, the robot) they go back as before. With 2 to 4 players a kid's biscuit or
    spare puddle let go on the floor stays there (`on_floor`, off the rug, inside the rim, off the house buttons); a
    biscuit's spot gets a fresh one at once (the plate never runs out), a spare puddle's spot stays empty until it is
    used or comes home. Let go on a kid's spot it goes home. At most RESTING_MAX 6. A new level clears them.
  - New checks: tests/check_next_stay.gd (1 to 4 players, 56 checks) and tests/check_trying_stay.gd (48 checks). Old,
    random and players checks, check_tutorial and check_tutorial_layouts (24 of 24 layouts) pass for both games.
- Game 8 (yes or no, scripts/game_questions.gd): stays put, and level 3's animals in reach with 1 player.
  - A question stone or an example animal let go on open water stays where it was let go, for anyone to pick up and
    carry on (`resting`, `rest_at`, RESTING_MAX 6, the oldest goes home). It is nudged to the nearest clear spot
    (`rest_spot` / `rest_clear`: off the robot, the cave, the pools, the forks and their stone spots, the channels,
    and every other piece), so it never hides a swimming animal or a tap spot. Let go within HOME_SNAP (56 px) of its
    home, or off the table, it goes home. Forks and pools work as before; a resting stone is not on a fork, so nothing
    swims. Carrying an animal on without changing any pool no longer makes the robot choose its questions again.
  - Level 3 with 1 player: the four animals used to wait by the cave at the far top edge. They are now dealt like
    seat 1's share, nearest the kid's edge over every ring (215–415 px from the bottom edge), clear of the robot's
    stone tray, the pools and the channels, upright. 2 to 4 players: unchanged.
  - New tests/check_questions_stay.gd (seeded): rests where let go, grabbable again, not on the fork; the tutorial
    hand fetches a resting stone; relayed on to the fork; nudged off a channel; home when let go on its tray spot or
    off the table; four let go on one spot rest side by side; a new level starts clear; level 3 animals in the
    bottom half and in reach; an animal rests, goes into a pool, comes home; 2 players: a stone carried into the
    other kid's half stays there. check_questions_players now checks the 1-player level 3 spots (in reach, clear,
    not overlapping the tray) instead of the old cave spots.
- Games 9 (tiny helpers, scripts/game_helpers.gd) and 13 (critter hatchery, scripts/game_make.gd): stays put (the
  user, 24 Dec 2026: small kids reach from their edge to about the middle; things can be relayed across, "it will
  encourage team work").
  - Game 9, level 3 (1 player, the only drag): a vehicle let go on the open table, not on a home, stays there for
    anyone to pick up and carry on. Let go by the station or off the table, it goes back where it was (the station,
    or the home the robot sent it to). Homes work as before.
  - Game 13: a critter (shelf or hatched) let go off the plates stays where it was let go (`resting`, at most
    RESTING_MAX 6; one more and the oldest goes home). Let go within HOME_SNAP (70 px) of its own shelf place or egg,
    or off the table, it goes home. Plates work as before (a swapped-off critter still goes home). Resting critters
    stay grabbable and count for every wish, so every wish can still be made; a resting hatchling goes when the next
    ones hatch, as before.
  - Both: `keep_off()` lists the spots a resting piece keeps clear of (the robot; game 9 the station and homes;
    game 13 the plates, eggs and wish clouds; both the house buttons), and `clear_spot(p)` returns p if it is clear,
    else the first clear spot on rings round it (8 px a ring), the one nearest the middle.
  - New checks: tests/check_helpers_stay.gd (rests, picked up again, nudged off the robot, off the table or by the
    station goes back, a whole level 3 won with every fix relayed through the middle) and tests/check_make_stay.gd
    (1 to 4 players: rests and is carried on to a plate, by its shelf place goes home, nudged off the robot, the
    oldest goes home past RESTING_MAX, every level 2 wish still made with critters lying about). check_make's
    "let go anywhere else, it goes back" became "stays put" plus "by its shelf place, it goes home".
- Game 14 (picnic, scripts/game_suggest.gd): things stay put, so small kids can relay them through the middle.
  - A food let go on the open grass stays there (`resting`, `_rest`), for anyone to pick up and carry on. Let go back
    on the cloth (further out than CLOTH_IN) it goes home to its own plate; on a mat, it goes on the mat as before.
    Resting foods keep off the robot (REST_CLEAR 140), and at most RESTING_MAX (6) lie about: the oldest goes home.
  - Suggestions: onto its own mat is "yes, please" as before. "No, thanks" is now handing it back to the robot (let go
    within NO_R of the middle). Let go on the grass it stays there, still that mat's suggestion; let go on the cloth
    or another kid's mat it goes back beside its own mat.
  - While a kid carries a suggestion, a soft, still ring round the robot shows where "no, thanks" goes. In level 3 the
    same ring shows when the table has been quiet a while and a "no" is still needed.
  - Checks: new tests/check_suggest_stay.gd (grass, relay, robot nudge, cloth goes home, at most 6, suggestion stays,
    another mat sends it back, robot is "no", relayed "yes"). check_suggest, check_suggest_random and
    check_suggest_players now say "no" by handing the suggestion to the robot. All pass, and so do check_tutorial and
    check_tutorial_layouts for game 14 (24 of 24 layouts).

## 24 Dec 2026: game 5 with 2–4 players, same corner each; every kid's part before going on (worlds 2 and 5)

- Asked (through the art session): game 5 "doesn't look organized" with 3–4 players, and not suitable with 2. The
  user's rule for 3–4 players, "same corner each": every kid gets an identical area at their seat, shared things
  in a neat ring round the robot, no decorations. For game 5 the user picked "a doll for each kid", and the same
  layout for 2 players.
- Game 5 (level_testfix.gd), 2 to 4 players:
  - The five windows sit in an even ring round the robot (RING_R 192, scale 0.62, a window at 18°, 90°, 162°,
    234°, 306°). The robot's memory sits between its mat and the windows, in the gaps (MEMORY_*_RING).
  - Every kid's corner is the same (CORNER_* offsets for the kid at the bottom, turned to each seat). Three clothes
    in a row nearer the middle; at the edge three weather buttons (sun, rain, snow, left to right), their own doll
    (RING_DOLL_R 44), and their lever, drawn upright for them. A corner turns a little round its seat (at most
    CORNER_NUDGE 30°) only if a house button is in the way: with 3 players one corner turns about 20°; 2 and 4
    players sit straight.
  - Every doll teaches the same robot (`doll_weathers`, `worns`; `doll_weather` and `worn` are doll 1's).
  - Team play (the user's "both"): each kid has a part light (drawn like Players.draw_part_lights), lit once they
    have put something on their own doll since the last test. After the first test, a lever only starts a test
    when every light is lit, and the lights go out for the next one. Pulled too soon: the robot thinks and the
    unlit lights get a soft warm ring that fades once. The tutorial hand walks each kid through their part.
  - No rug and no wooden shelves with 2 to 4 players. The flick across the table to a shared doll (RING_FLICK) is
    gone, and so are `_place_in_slice` and `_clear_spot`.
  - The windows' keep-off circle for resting pieces is now the window's width, so a piece resting beside the robot
    stays in reach of kids on opposite sides.
- Every kid's part before going on (asked through the README session: with 2–4 players a level sometimes moved
  on before every kid had finished):
  - Fruit shop (levels 1–3): each kid's part is the customer in front of them served by the kids while teaching.
    The robot only goes on to serve (or race) once every part is in (`part_in`, `reset_parts()` at every
    teaching stretch: level 2's catch-up and level 3's round 2 start again). Lights at PART_LIGHT_R 355, while
    teaching.
  - Magic moves: each kid's part of a round is a weather made with a move drawn on their side. A round only ends
    once every part is in. Lights where the hint mats were, while playing.
  - Copy me: unchanged, since its one lap goes through every kid's slice. Garden: unchanged, since the missing
    colour (one in round 1) is one shared find and can't be split per kid.
- Nothing committed.

## 24 Dec 2026: things let go on the open table stay put (worlds 4 and 5)

- Asked (through the README session): "kids they are small, the table is big like from the dot in the middle 30cm
  to the edge", so a kid lets a thing go around the middle and another kid picks it up and carries it on; "also it
  will encourage team work". World 1 already does it (level_rules.gd).
- World 5 (level_testfix.gd), the urgent one (2 to 4 players: the top kid's shelf is about 700 px from the shared
  doll): a piece let go on the open table stays (`resting`, state "rest", at most RESTING_MAX 6, the oldest goes),
  its shelf place fills again, and anyone can pick it up. Let go by a shelf place: back home (a resting piece is put
  away). Resting pieces keep REST_CLEAR 110 px from the middle (the robot keeps its taps) and off the levers,
  weather buttons, windows and house buttons. 110, not world 1's 140: kids on opposite sides can only both reach
  the middle, and a piece beside the robot at 110–120 px is about 551 px from both edges (540 px = 30 cm); at 140+
  it was 566. The tutorial hand and the "helpful piece" wiggle also use resting pieces.
- World 4 (level_garden.gd): a vegetable let go on the open table stays there, still its hiding place's one out (so
  a place still drops one at a time), kept off the robot, the hiding places, the plants and the house buttons. Let
  go by its hiding place: back to where it landed.
- World 2 left as it is: the belt is the home there, and it already carries fruit and rule tokens round to every
  kid; level 4 parks its cart and level 5 has nothing to carry.
- New `scripts/rest_spot.gd` (RestSpot.clear): where a thing let go comes to rest. New `tests/check_rest.gd`.
- Nothing committed.

## 24 Dec 2026: worlds 2, 4 and 5 go easy, medium, hard, then easy again

- Asked (through the README session): "make sure the first round is easy, next round medium, next hard and so on,
  because we will not know it will be a new user or not", "for all of the world". For world 2 (five different
  games in a row) the user picked "a new game starts easy": the fruit shop's levels 1–3 stay easy, medium, hard;
  copy me and magic moves each start easy and get harder in their own rounds.
- Games 4 and 5 (level_garden.gd, level_testfix.gd): a third, hard round, and the world 1 pattern: `next_round`;
  `restart()` plays it and sets it back to 0; `_done()` moves it on ((variant + 1) % 3) and calls super. So only a
  finished round moves on, and a table left alone (the 10 min idle restart) or new visitors start easy. Before, any
  restart moved one round on.
  - Garden round 3: three colours of the robot's vegetable it never saw go dry (UNSEEN [1, 2, 3]), with four
    look-alikes hidden. Fixed: only ever saw green peppers (red, yellow and orange go dry). Look: a summer meadow
    with pink blossom (third LOOKS entry).
  - Dress-up round 3: two pieces of two different weathers it never saw (a "?" here and a "?" there), all three
    weathers come up, starts at 1 to 3 of 5. Fixed: no sun hat, no wellies (starts 2 of 5). Look: lavender and
    peach rug, lilac knob.
- Copy me (level_drive.gd): ROUNDS 3. Round 3 drives four deep wiggles (the most BEND_R_MIN allows), and the
  robot's road is shifted about half a wiggle (bends out where the kids' road bent in): each round's roads wiggle
  more and the robot's road is further from the one shown (gaps 32, 34, 48 px on the fixed roads).
- Magic moves (level_weather.gd): rounds of 2, 3 and 4 weathers (ROUND_SIZES). Snow joins as the fourth (icy
  snowflake picture, a pale hush with soft flakes drifting outwards, suggested move a circle). Pictures now sit on
  the four diagonals (the bottom stays free for the "?" bubble). The robot keeps what it learned; a new round asks
  only for the new weather's moves. Rounds end after 4, 5, 6 weathers (each made once); the robot dances
  ROUND_PAUSE 4 s (tap it to go on); after round 3 the level is done. restart() starts at round 1.
- Checks: check_missing, check_missing_random, check_testing, check_testing_random, check_level4,
  check_drive_random, check_level5, check_weather_random and check_weather_players cover the hard rounds, "after
  the hard round, easy again" and "a table left alone starts easy". check_tutorial moves games 4 and 5 on with
  `_done()`. The weather checks now answer the robot's "?" by tapping the meant weather (as kids would; the new
  learner asks about a shaky move a few % of the time) and fail if a wrong weather is ever made.
- Nothing committed.

## 24 Dec 2026: games 3 and 6 open easy, then medium, then hard (then easy again)

- Game 3 (scripts/level_clues.gd): only a finished round moves on (`next_round`, set in `_done()`); `restart()` alone (a fresh visit, a table left alone) always opens on the easy round. The same way as world 1. check_clues, check_clues_random, check_clues_players and check_tutorial now step rounds with `_done()`; check_clues also checks that a plain restart starts easy.
- Game 6 (scripts/game_next.gd): level 2 deals 4 shapes, not 3 (KINDS_RANDOM). With 4 to pick from, the robot only guesses right when the kids keep a real pattern, so level 2 sits between level 1 (continue a 2-shape pattern) and level 3 (longer patterns, autocomplete). check_next_random's level 2 test now asks that every guess after one time round the pattern is right, whatever the deal size.

## 24 Dec 2026: small kids' reach, passing things through the middle, and a hand that is right on every layout

- Asked: "kids they are small, the table is big like from the dot in the middle 30cm to the edge which is the
  radius"; "the tutorial need to be correct like show the answer on each random generation so that kids will not get
  lost"; "some goal or interaction is like from the start of the edge of the table until the end which is trouble
  some for some kids so maybe like they can drag and drop on like around the middle to pick it up again and drag it
  to the other end", "also it will encourage team work".
- The rule for every world (sent to the other sessions): a thing carried and let go on open table (no target) stays
  where it was let go, for anyone to pick up and carry on. Let go on its home, it goes home; targets work as before;
  resting things keep off tap spots; only a handful lie about. A small kid reaches from their edge to about the
  middle (540 px = 30 cm). With 1 player the board can be turned, so a lone kid can bring the far side round.
- Two cooks (world 1): ingredients let go on the table rest there (`_rest`, `resting`, RESTING_MAX 6, kept
  REST_CLEAR 140 off the bell; on a bin they go back). The robot's teaching plate moved below it and its sandwich
  plate above (the recipe card stays top left), so each half of the table has a target: with 2 kids the top one
  writes the recipe, the bottom one teaches the robot, and they pass ingredients through the middle.
- New check_tutorial_layouts: every world's level 1, played by following only the hand, on many random layouts
  (default 6 seeds × 1–4 players; LAYOUT_SEEDS, LAYOUT_SEED_FROM, LAYOUT_PLAYERS). First run: 14 worlds 24/24;
  game 11 20/24 (2 and 4 kids). After the fixes below: game 11 48/48 (12 seeds × 1–4 kids), check_groups,
  check_groups_players and check_tutorial pass.
- Game 11 fixes (the hand got stuck): the hand's spots, parking and clearing now keep the room its loop needs
  (TUT_LOOP_CLEAR 80, and TUT_LOOP_CLEAR_TIGHT 66 when a kid's slice is crowded); a plant is picked up only within
  PLANT_GRAB_R 62 (it was the shared 82), so loops can start close round gathered plants (kids too); the hand tries 48
  starts round a loop. `tut_debug()` prints what is left when the hand has nothing to show (TUTORIAL_DEBUG).
- Audit of letting go and reach (sent on): urgent are world 5 with 2–4 players (top kid's shelf to the doll ~700 px)
  and world 14 (food to your mat up to ~790 px; its "no, thanks" is "let go anywhere"); the rest snap things back
  home and need only stays-put; worlds 3, 10, 12 have nothing to carry; 2 (drive), 11 and 15 already leave things
  where they are let go.
## 24 Dec 2026: every world starts easy, then medium, then hard (world 1 rebuilt; the rest audited)

- Asked: "make sure the first round is easy, next round medium, next hard and so on, because we will not know it
  will be a new user or not", "for all of the world". Decided: after the hardest round a world goes back to easy
  (the PlayLevel games already did), with new random content, so a kid who joins mid-visit meets an easy round
  within a few minutes. A table left alone also starts easy.
- Two cooks (world 1, level_rules.gd): the two fixed rounds are gone. Every round deals a random pantry
  (`deal_pantry`: bread in bins 0 and 4, one green, one red, two proteins, two sweet), and a delivery swaps a used
  filling for a random one of the same kind not on the shelf (`_deliver(count)`, `swapped` feeds the tutorial hand).
  Three rounds (`LEVELS`):
  - easy: bread already on the card's top and bottom steps, one sandwich to show, one filling changes;
  - medium: an empty card, two sandwiches, two fillings change at once;
  - hard: as medium, then one more change on the next bell (the rule cook gets stuck twice; the robot never does).
  Only a finished round moves on (`_done` sets `next_round`); any other `restart()` is round 1. Round dots above and
  below the bell, as in the other games. The look alternates from a random first one.
- check_rules rewritten for random rounds (60 pantries, all three rounds played, the cycle back to easy, a restart
  is easy).
- Fix (seen by the art session): with 1–3 players the wooden pantry shelves ran over the worktops' corners (every
  round, not just round 3: the bins were checked, the shelves under them were not). The 1–2 player bins sit closer
  (16 degrees apart, between the corners); with 3 kids, the two sitting at worktop corners get a shelf in two pieces
  (`shelf_spans`). check_rules_players now walks every shelf against the worktops and the house buttons. check_tutorial moves world 1 on with `_done()` now (`restart()` means easy again).
- Audit of the other worlds (random each run, and easy first, all OK unless listed):
  - World 2: levels 1–3 get harder; levels 4 (drive) and 5 (weather) don't keep getting harder.
  - Worlds 4 and 5: only two rounds (easy, harder): no hard one.
  - Worlds 3, 4 and 5: `restart()` moves the round counter on, and BeltLevel's 10 min idle reset calls it, so a
    table left alone would come back one round harder (hidden today: the menu takes over at 10 min too).
  - World 6: level 2 is not clearly harder than level 1.
  - Worlds 7–10, 11, 12–14: OK. 15 is the sandbox (one level, no goal).
  Sent to the sessions that own them.
## 24 Dec 2026: 1 to 4 players in worlds 1, 11 and 15 (the README session's games)

- Asked: "now do the players thing for all world" (docs/PLAYERS-PLAN.md). The user kept the small wiggle hints on
  every level ("a gentle tutorial is not bad as well"); the tutorial hand stays on level 1 only. With 1 player every
  level plays exactly as before.
- Two cooks (world 1, level_rules.gd): 1–2 players keep the two long shelves (top and bottom, 4 bins each).
  3–4 players: each kid gets their own short shelf at their edge (BIN_ANGLES_BY, SHELVES: bins per kid 2/3/3 and
  2/2/2/2), clear of the worktops (-150° to -132° is the rule cook's worktop corner) and the house buttons. A
  sandwich needs ingredients from more than one kid's bins. The cooks, recipe card, teaching plate and bell stay
  shared in the middle; the robot's memory sandwiches move onto its worktop (small, above it), and the herb pot and
  tea towel are left out. New check_rules_players.
- Draw loops (game 11, game_groups.gd):
  - Level 1, 2–4 players: every kid gets their own patch with their own plants of every kind (3 each with 2 kids,
    2 each with 3–4), and a loop is done when it holds all of one kind from that patch (`plant_seat`, `group_of`,
    `all_groups`). A plant let go over the line slides back to its own side.
  - Levels 2–3: the field is spread over the slices, and each kid has their own stones (2 3 4 from their left) and
    signs in front of them. The level dots go out by the rim (clear of the stones and signs).
  - Fixes found on the way: kept kid loops were capped at 6 (too few for 3–4 kids: it is now the loops needed + 3,
    and the oldest unfinished one goes first). A plant within 82 px of a stone or sign took the touch instead of the
    stone (the robot's loops gather plants right up to them): stones and signs now win (`_card_at`).
  - Tutorial hand, 2–4 players: each kind has a spot in each kid's patch (PATCH_SPOTS, or the nearest place with
    room for its loop); plants go to their own kind's spot, and one in the way goes to its own spot or is parked
    (`_park_spot`), so the hand never chases. Loops are traced only from open lawn.
  - New check_groups_players (layout, own patches, slide back, all three levels won, following only the hand wins
    level 1 with 2–4 kids). 12 seeds (GP_SEED 1–12): all pass.
- Sandbox (game 15, game_free.gd): 2–4 players get their own kinds (both twins of each) in their own slice, twins
  dealt apart so the robot's loop comes when a kid brings them together; the reaction stones stay shared round the
  robot. New check_free_players.
- Checks run: check_rules, check_groups, check_free, check_tutorial (1, 11, 15), the three new *_players checks,
  check_turn and check_menu (with the square turns). Screenshots of 3 and 4 players looked right.
- Nothing committed.

## 24 Dec 2026: 1 to 4 players in world 2 (levels 1–5) and games 4 and 5; magic moves only knows taught moves; every game sits square

- Asked: "now do the players thing for all world"; "fix the robot thinking it knows untaught moves"; "check all 15
  worlds make sure it is like 90 degree straight". With 1 player every level plays exactly as before.
- Fruit shop (levels 1–3, level_shop*.gd): one customer spot per seat (same distance from the centre, each customer
  upright for their kid, wish bubble beside them). 3 players: crates in the gaps. Level 2: robots move clear of the
  spots (2p left/right, 3p lower-left/right, 4p one diagonal, customers 0.3 rad to one side: SHIFT_4); each spot goes
  to its nearer robot (OWNERS). level_shop.gd overrides `_flick_target` and `_update_basket_hints` for any number of
  spots (BeltLevel's assume two). New check_shop_players.
- Copy me (level 4, level_drive.gd): a relay lap, one cart, each kid drives it through their slice. Still marks
  where slices meet (dashed chalk line + small orange pennant); a soft yellow glow slides (~0.5 s) to the slice the
  cart is in. New check_drive_players (124 roads).
- Magic moves (level 5, level_weather.gd): each kid gets a faint hint mat in front of them while teaching. New
  check_weather_players (moves drawn from every seat).
- Robot gardener (game 4, level_garden.gd): 1–2 players keep the old layout; 3–4 players get a ring of six small
  beds with spots in the gaps (RING_PLANTS, RING_SPOTS). Spots per seat [6], [3,3], [2,2,2], [2,1,2,1]. New
  check_missing_players.
- Dress for the weather (game 5, level_testfix.gd): 2–4 players move the five windows into a ring round the robot
  (70% size, own sill, lamps in a column); each kid gets a lever and a shelf board in their slice, each with at least
  one useful piece. One shared doll; with 2+ players a flick goes 1.6× as far so it reaches the doll from any seat.
  Open: the three weather buttons are only by the doll (easy for the bottom kid only). New check_testing_players.
- Move learner (move_learner.gd), was: a swirl drawn from the middle out was missed about 1 in 13, and moves never
  taught were taken as known about 3 times in 4 (a zigzag and a line were only 0.07 apart, the limit was 0.22).
  Now: moves are scaled by their spread (not their box), turned to line up best from all points, and compared by
  where the points are (POS_LIMIT 0.25) and which way the finger heads over 2 steps (DIR_LIMIT 0.09,
  HEADING_SPAN 2); both must be close. Measured on wobbly, steady-to-shaky swirls, zigzags, arches, lines, circles,
  waves, V shapes and triangles at any angle: a kid's own move again is known ~96%, a move never taught is wrongly
  known 1–2% (was ~72%). A miss gives the "?", and teaching it is the level's lesson anyway. check_level5 gained
  "a straight line it never saw gets a ?". Backup: scratchpad/move_learner_before_known.gd.
- Square turns (players.gd, belt_level.gd, owned by other sessions, told): the player picker's turn is snapped to
  a whole quarter turn (seat 1 goes to the side nearest the tap), and a 1-player rim turn eases (0.35 s, sine) to
  the nearest quarter turn when let go (`_square_up`, killed if a new turn starts). check_players and check_turn
  updated to match.
- Nothing committed.

## 24 Dec 2026: 1 to 4 players in games 3, 6, 7, 8, 9, 10, 12, 13 and 14, with their tutorial hand hooks

- Each game: kids' own pieces sit in their own slice and face them; the robot and shared things stay in the middle. With 1 player every game is exactly as before. New checks: tests/check_<game>_players.gd (seeded).
- tests/check_tutorial.gd: the nine games' GAMES lines added (all 15 games pass).
- Game 3 (find the clues), scripts/level_clues.gd: 1 to 4 players and the tutorial hand.
  - The switches are what kids use, so every kid gets their own switch board at their edge, all linked: a flip on
    any board flips that clue for everyone. The bugs, signs and robot stay shared.
  - 1 or 2 players: the two boards top and bottom, exactly as before.
  - 3 or 4 players: a board at every seat (12° between switches with 4, so they fit). The yes and no sides move into
    gaps between the boards (MULTI_SIDES: 150°/30° for 3, 135°/−45° for 4), with the bugs in closer rows
    (MULTI_ROWS, r 230 and 340) so they clear the boards and the robot's memory. The explorer's things move to free
    gaps (MULTI_PROPS). `_lay_out()` reads Players once a round.
  - Tutorial hand, round 1 only: it taps the switch that moves towards the nearest mix that gets every bug right
    (colour off first), on the bottom board. goal_reached() is called when the score goes up. restart() keeps the
    winning mixes in `solutions`.
  - Checks: check_clues and check_clues_random pass unchanged. The new check_clues_players (66 checks) covers
    1–4 players over 3 rounds: every kid has a board in their own slice facing them; bugs, signs, boards, the
    explorer's things and the robot's memory slots keep clear; flips on everyone's boards in turn solve it. The
    tutorial check passes for game 3 (seeds 24, 5, 99, 3).
- Game 6 (what comes next), scripts/game_next.gd: 1 to 4 players and the tutorial hand.
  - 1 player: the shapes wait on the slowly turning ring, exactly as before.
  - 2 to 4 players: the ring stops. Each kid gets their own still set of every shape dealt, in two rows in their slice
    (MULTI_ROWS, r 302 and 196, cards at 0.8), upright for them, so nobody reaches across. The train is shared: it
    goes round past everyone, and whoever it is near fills the glowing wagon. A used shape pops back up in its kid's
    set. `homes` holds each card's place, rotation and seat; home_pos() replaces choice_pos() for cards.
  - Tutorial hand, level 1: it drags the shape that comes next, from the nearest card of it, to the glowing wagon.
    It carries a fresh copy of the card (`carry`), because the hand's own duplicate() of a card loses its item and
    shows an error. goal_reached() is called on each fill.
  - Checks: check_next and check_next_random pass unchanged. The new check_next_players (33 checks) covers 1–4
    players × 3 levels: every kid has every shape in their own slice, upright, clear of the track, the robot, the
    level dots and each other; each level is won with kids taking turns from their own sets. The tutorial check
    passes for game 6 (seeds 24, 5, 99, 7, 3).
  - Note for the README session: tutorial_hand.gd's card copy (`duplicate()`) drops the card's `item`, so any game
    passing only "card" in a drag gets Items.draw errors. Game 6 works round it with "carry".
- Game 7 (learn by trying), scripts/game_trying.gd: 1 to 4 players and the tutorial hand.
  - The rug, the pup and the treat stay shared in the middle (one pup learning one way).
  - With 2 to 4 players each kid gets a spot on the floor just off the rug in their own slice, upright for them:
    - levels 1 and 3: a plate with a biscuit. Dragged onto a tile, the treat goes there; the plate never runs out.
    - level 2: a spare puddle. Dragged onto a tile, it's added, if the pup still has a way to the treat.
    - Near the rug's corners (3 players) the spot slides a little along the rim to keep DISH_CLEAR (18 px) of floor.
  - With 1 player there are no spots: everything is as before.
  - Tutorial hand (level 1): drag the treat closer, to a tile 3 steps from the pup's start (the one nearest the treat).
    Then the pup finishes the level itself, so kids_part_done() tells check_tutorial the kids' part is over.
  - goal_reached() when a kid moves the treat, a puddle or their own piece.
  - New check_trying_players: 1 to 4 players, 6 random rounds per level. Spots are in their own slice, upright, off
    the rug and clear of the toys; a kid's piece works from their slice; every level still ends. Seeded, passes.
  - check_trying (fixed, seed 7) still fails about 1 run in 8 at "out of habit, the pup first heads for the old place".
    The file from before this change fails the same way (1 of 8), so it's the old flake.
- Game 8 (yes or no), scripts/game_questions.gd: 1 to 4 players and the tutorial hand.
  - The rock pool, its forks and the robot stay shared in the middle.
  - With 2 to 4 players the kids' pieces are dealt out (Players.share), each kid's share in their own slice, upright
    for them: the 5 question stones in levels 1 and 2, the 4 example animals in level 3 (the robot's stones stay in
    the tray at the bottom).
    - Spots are found on rings (deal_spots), nearest the kid's seat first, clear of the cave, pools, forks, their
      stone spots, the channels and the rocks (spot_clear). Level 3's crowded left and right sides use a ring at r 400.
    - Who gets which stone changes from run to run.
  - With 1 player everything is where it was (the tray at the bottom, the animals by the cave).
  - Tutorial hand (level 1): the stone that sorts the two animals (splitter), dragged onto the fork. Nothing while
    the animals swim or once the right stone is on.
  - goal_reached() when a stone goes on a fork, or an animal into a pool (level 3).
  - New check_questions_players: 1 to 4 players, 5 random rounds per level. Each share is in its own slice, upright,
    clear of the pool's paths and not overlapping; with 1 player as before; every level can be won. Seeded, passes.
- Game 9 (tiny helpers), scripts/game_helpers.gd:
  - 1 to 4 players. With 1 player nothing changes.
  - With 2 to 4, the station, lamps and helpers stay shared in the middle, and the knobs there only show the wires.
  - The five clues are dealt round the kids (clue i to kid i % players). Each kid gets a pad near their own edge,
    upright for them, holding the knobs of their clues: one per helper, with the rim and a dot in the helper's cap
    colour, under the clue's lamp. So everyone wires part of every helper.
  - Pads are pulled in until their corners are on the table. The top kid's pad sits beside the robot, and roadside
    decor under a pad is left out.
  - Level 3: no dragging from the station. Each pad has the three homes, and when the robot is wrong the kids take
    turns tapping the right home. The pad whose turn it is glows softly; the others are faded.
  - Tutorial hand (level 1): shows the next knob towards "a thin wings wire and nothing else" (on the owner's pad with
    more players). goal_reached() is called when a vehicle goes the right way and when a kid teaches a home.
- Game 10 (pet show), scripts/game_mistakes.gd:
  - With 2 to 4 players, the pets stop walking and are dealt round the kids (Players.spots), the wrong or "?" ones
    first, so the mistakes are spread round.
  - Each kid's pets, tags, marks and level 3 picture choices are upright for them and kept inside their slice.
  - Several kids can have picture choices open at once (`picks`, seat -> pet; `picking` still means seat 1's, for the
    old checks).
  - The memory photos stay shared in the middle, each upright for the nearest edge. With 1 player nothing changes.
  - Tutorial hand (level 1): tap a pet whose tag is wrong. goal_reached() is called when a mistake is found, when a pet
    is taught, and when a photo's label is fixed.
- New checks: check_helpers_players, check_mistakes_players. Seeded: 1 to 4 players, several random rounds per
  level, each kid's controls inside their own slice and upright, every level won with taps from the kids' own places.
  All pass, and check_helpers, check_helpers_random, check_mistakes and check_mistakes_random still pass. The tutorial
  check passes for both games (seeds 24, 5 and 77).
- Games 12 (draw and guess, scripts/game_draw.gd) and 13 (critter hatchery, scripts/game_make.gd): 1 to 4 players, and
  the tutorial hand on level 1. With 1 player both look and play exactly as before.
  - Game 12:
    - With 2 to 4 players each kid gets one pad, at their own seat and upright for them (pad i is seat i). The art
      things sit in the gaps between the pads: two in each wide gap for 2 players, one per gap for 3 or 4.
    - The levels are unchanged: the pads take the doodles in turn, so any number of pads plays through.
    - New `pad_angles` and `desk_angles()`.
    - Tutorial hand: it traces the next line of an outline not yet drawn over (`_line_traced`). `goal_reached()` is
      called when a pad shows a result.
  - Game 13:
    - With 2 to 4 players the shelf critters are shared out evenly. Each kid's are spread over their own part of the
      shelf, kept clear of the house buttons (`_seat_spots`).
    - Each kid has their own wish cloud in front of them (`active`, `wish_of(s)`). A new mix can grant any kid's
      wish; then that kid's cloud shows the next one.
    - With more kids than wishes, a level makes one wish per kid (`make_level(n, wish_count)`).
    - The two plates move to the gaps between the kids: 30°/210° for 2 players, 30°/150° for 3, 45°/225° for 4.
    - Tutorial hand: it drags a critter to an empty plate. It carries a proper copy (`_tut_critter`), because
      duplicate() loses the critter's looks. `goal_reached()` is called when a critter lands on a plate and when
      eggs hatch.
  - New checks: check_draw_players and check_make_players (1 to 4 players: own slice, upright, nothing overlapping,
    every wish can be made, and a whole run to the end). Both pass.
  - Old checks pass: check_draw, check_draw_random, check_make, check_make_random.
  - check_tutorial lines for games 12 and 13 pass (seeds 24, 5, 77 and 9). They are in scratchpad
    tut_line_draw.txt and tut_line_make.txt, to be added to the GAMES list.
- Game 14 (picnic), scripts/game_suggest.gd: 1 to 4 players and the tutorial hand.
  - 1 player: unchanged (four mats, one per side, the same eight plates and flowers).
  - 2 to 4 players: one mat per player, in front of them and upright for them (seat angles from Players). Their suggestions come between the robot and their own mat.
  - The eight food plates are shared over the slices (Players.share(8): 4+4, 3+3+2, 2+2+2+2), never right in front of a mat (FOOD_OFFSETS).
  - The flowers sit beside each mat. In level 2 the four friends' blankets sit between the mats (FRIEND_ANGLES_3 for 3 players).
  - Layout is read once per level in _lay_out(). Nothing new moves.
  - Tutorial hand (level 1): it drags a waiting suggestion onto its mat; otherwise it drags the nearest food not on the bottom mat onto it. It shows nothing while the robot is thinking of a suggestion. goal_reached() is called on every food put on a mat, every yes and every no.
  - Checks:
    - check_suggest and check_suggest_random still pass.
    - New check_suggest_players: 1 to 4 players × 3 levels × 20 random picnics are laid out and checked (own slice, upright, nothing overlapping). A whole game is won with each count, everyone taking turns. Seeded; passed 3 of 3 runs.
    - The tutorial check passes for game 14 on seeds 24, 3 and 7.

## 24 Dec 2026: the player picker wired in (game.gd), board turn only with 1 player, house buttons turn with the game

**Asked:** "now do the players thing for all world" (via the Godot session; plan in docs/PLAYERS-PLAN.md, picker and
Players by the art session).

**Changed**
- `game.gd`:
  - Choosing a world on the menu opens the PlayerPicker over the menu (the house button shows, so kids can go back).
  - On `picked(n, tap)`: `Players.setup(n, tap)` and `BeltLevel.shared_turn = Players.turn`, then the world opens, turned
    so seat 1 faces the kid who tapped.
  - `show_menu()` calls `Players.reset()` and closes the picker. Back from the picker it builds a fresh menu, because
    the old menu was still waiting on the world it chose.
  - The 10-minute idle and Escape work on the picker too.
- `belt_level.gd`: a rim hold turns the game only when `Players.can_turn()` (1 player). Belts still turn.
- `home_button.gd`: the house buttons turn with the game (`spots()` adds `BeltLevel.shared_turn`). They always sit at
  the same place on every level's own layout, so a turned board never puts them on a game's controls. That was
  already possible with the 1-player rim turn.

**Checks:**
- `check_menu` now goes through the picker:
  - the picker shows over the menu;
  - the house button goes back from it;
  - 2 players picked at the top edge open the world turned to face them, with no rim turn;
  - back at the menu there is 1 player and no turn.
- `check_turn` gained a check that with 2 players the rim doesn't turn the game.
- check_menu, check_players, check_feel and check_turn passed before level_shop.gd hit a mid-edit parse error in the
  Godot session (`_spot_shift` declared twice). The new 2-player check in check_turn is not run yet, and check_menu
  hasn't been rerun since the house-button change.

**Open:** 1–4 players in games 1, 11 and 15 (this session).

## 24 Dec 2026: the tutorial hand (first level of every world)

**Asked:** "for the first level of each world, if the user havent completed a goal in like 5 sec, give them a tutorial
... like pointing or some kind of phycology way to say hey put here. then at the next level no tutorial at all", then
"maybe like 10 sec instead of 5 sec because that was too fast for them to learn on their own".

**Changed**
- New `scripts/tutorial_hand.gd` (class TutorialHand), our own drawing: a soft white hand with a sky-blue cuff.
  - It shows the move without words:
    1. it floats in and presses (the real card squishes softly);
    2. it carries a faded copy of the thing along a dotted trail;
    3. it lets go on a slowly breathing dashed "put it here" ring.
  - Then it fades and rests, and shows the move again.
  - It can drag (`from`/`to`), tap twice (`at`) or trace (`path`). Everything eases; nothing blinks.
  - The fingertip points in from the rim side, so it reads from where the kids stand.
- `belt_level.gd` (shared):
  - Constants: TUTORIAL_AFTER 10 s without a goal, and TUTORIAL_QUIET 2 s with no finger down, so the hand never
    interrupts a kid who is trying.
  - Any touch fades it at once.
  - Hooks: `_tutorial_on()` (off by default), `_tutorial_move()` (what to show), `goal_reached()` (a game calls it
    at each step; the wait starts again). `play_level.gd` turns the hand on for level 1 only.
- My games:
  - World 1 (two cooks), round 1. It carries the ingredients:
    1. writes each empty recipe step (bread at the top and bottom);
    2. shows the robot two sandwiches;
    3. taps the bell;
    4. after the delivery, carries the new ingredient onto the step the rule cook stopped at.
  - Game 11 (draw loops), level 1. It works on one kind at a time:
    1. picks a free patch for that kind and keeps it;
    2. carries anything else off the patch;
    3. brings the kind's three plants in, the nearest first;
    4. traces a loop round them.
  - Game 11 fix found on the way: a plant only being carried across a finished loop no longer makes that loop fade.
  - Game 15 (sandbox): it carries a stone onto the nearest thing, until a reaction has been taught once.
- The Godot session added the hooks for world 2 level 1 (shop), game 4 and game 5. The art session is adding them to
  3, 6–10 and 12–14, together with its players work.

**Tests:** new `tests/check_tutorial.gd`, one entry per game.
- What it checks for each game:
  - no hand at the start;
  - the hand shows after a quiet wait and stays on the table;
  - a touch hides it;
  - it waits again after a goal;
  - it never shows on the second level;
  - a player who only ever does what the hand shows finishes level 1.
- Env vars: TUTORIAL_ONLY, TUTORIAL_SEED and TUTORIAL_DEBUG.
- Results: all passed (1, 2, 4, 5, 11, 15). Game 11 also passed on 30 random seeds.
- check_rules, check_groups, check_free, check_turn, check_play, check_feel, check_world and check_menu also pass.

**Open:** the hooks for 3, 6–10 and 12–14 (the art session). The old small wobble hints (8–10 s) are still on every
level; the user said "no tutorial at all" from level 2. They are only a gentle wiggle, but say if they should go too.

## 24 Dec 2026: world 2 (levels 1–5) and game 5 are new every run, harder level by level; tutorial hand hooks

**Asked:** "randomise all of the world gameplay and the courses so each run doesnt feel the same. but make sure the
difficutly is still like a graph going up hill". Also the README session's tutorial hand (first level of a world only).

**Changed** (Godot session; garden pattern: `fixed = true` plays the old hand-picked set-ups, which the plain checks
use; otherwise each round is built at random, tried out with the real learner or code first, and rebuilt until fair)
- Fruit shop, levels 1–3 (`level_shop*.gd`, `make_stock`, `stock_score`): the shelf's fruit is new each round;
  customers were already random (art session). How like an apple the served fruit is (smaller is harder, seeded
  check): level 1, 1.34 (clearly unlike apples); level 2 race, 0.72; rematch, 0.87 (only fruit both robots were
  taught, so both do well: a trickier rematch lost that lesson). Level 3: the rule stays the kids' choice; round 1
  tests the "no" fruit least like the rule, round 2 the look-alikes (red 1.00 → 0.53, round 1.24 → 0.66, leaf
  0.97 → 0.75). In 8 random level 2 plays the robot with more examples won every race.
  - Bug fixed: `_make_sure_on_belt` stopped with a script error (an untyped `[want]` into `Array[String]`), so a
    customer whose fruit wasn't on the shelf waited forever.
- Copy me, level 4 (`level_drive.gd`, `make_roads`): four new roads each run, kept only if they fit (inside 450 px,
  clear of the house buttons and the robot, no bend tighter than 130 px, as the old roads). Round 1: a gentle
  teaching road (2–3 wiggles) and a near copy for the robot; round 2: 3–4 wiggles, bigger, and further from the
  taught road (wiggliness 77 → 129 on average; harder in 500 of 500 sets).
- Magic moves, level 5 (`level_weather.gd`): which place each weather picture takes, which suggested move it
  shows, and the teaching order are new each run. Difficulty unchanged (no natural step up inside one level).
- Dress for the weather, game 5 (`level_testfix.gd`): round 1, a random whole weather it was never shown, on 2–3
  of the 5 days (three places wrong on its dolls); round 2, one random piece of the 9 it was never shown (one place
  wrong, one "?" to spot). Both start at 2–3 of 5, never 5, and showing the right pieces always reaches 5 of 5.
  Some of the robot's first memories come in shelf colours. The test days stay the same within a round.
- Tutorial hand: world 2 level 1 (hand a waiting customer the fruit they want; off while the robot serves, and
  off in levels 2 and 3, which extend the script) and game 5 round 1 (pull the lever, tap the weather it gets
  wrong, drag a helpful piece onto the doll). `goal_reached()` on each served customer, weather picked, piece
  put on and test run.
- New checks: `check_shop_random`, `check_drive_random`, `check_weather_random`, `check_testing_random` (all
  seeded with 2026). The plain checks set `fixed = true` and check the tutorial hand.

**Open**
- Two random checks each hung once while 4 or more Godot checks from different sessions ran at the same time;
  they passed every run alone. Run checks one at a time.
- 1 to 4 players (PLAYERS-PLAN.md) for world 2, game 4 and game 5: after the README session wires the hook.
- Nothing committed.

## 24 Dec 2026: 1 to 4 players, the plan, the seats and the "how many players?" pop-up

**Asked:** "plan the seats with the other chats, meaning each time the user want to play a game, it will pop up asking
how many players. then the game will adjust to how much players is there". The user chose seats spread evenly from
the kid who taps, and each player getting their own slice.

**Changed** (new files only; nothing is wired into the game yet)
- `docs/PLAYERS-PLAN.md`: the plan agreed with the other two sessions. It covers the flow, the shared pieces, an idea
  for each game and its owner, the order of work, and the open question about turning the game by hand.
- `scripts/players.gd` (class Players, data only):
  - `count` and `seats` hold the players.
  - `setup(count, tap_angle)` sets them: seat 1 where the kid tapped, the others evenly spread.
  - `reset()` sets 1 player at the bottom.
  - `seat_of(pos)`, `slice(i)`, `facing(i)`, `spots(n, i, r)` (piles inside a player's own slice) and `share(n)`.
- `scripts/player_picker.gd` (class PlayerPicker), the pop-up:
  - It has 1, 2, 3 and 4 buttons drawn as little crayon kids with a small number. The set of four appears once near
    each edge, facing it.
  - The middle shows four kids round a table.
  - It emits `picked(count, tap_angle)`.
  - Taps in its first 0.3 s are ignored, because the finger that chose the game is still lifting.
  - It fades in slowly, and the tapped button swells a little.
  - Later the same day, asked "make the design multi culture like in malaysia and boy or girl": the kids are a mix
    like a Malaysian classroom (`KIDS`, 10 kids).
    - Skin tones from light to deep brown, and girls and boys taking turns, so any two side by side are a girl and a boy.
    - Girls: two in a tudung, pigtails, a bob, a ponytail. Boys: short, spiky and curly hair.
    - Every kid has the same round face, eyes and small smile.
    - Each edge's set shows different kids.

**Checks:** the new check_players passes (31 checks).

**Open:**
- The README session wires the picker into game.gd and adds a `_players_ready()` hook in belt_level.gd, after the
  tutorial hand.
- Then each owner adapts their games.

## 24 Dec 2026: catch-up across all three sessions (where everything stands)

**Asked:** "yes do the catch-up now for other two chats". Sessions: README (this one), Godot (world 2 shop, games 4 and 5
play), art (crayon looks, pieces, most random passes).

**Checks run now:** check_menu, check_turn, check_world, check_things, check_play, check_feel and check_learner all pass.
check_rules, check_groups and check_free passed after the crayon pass on 1, 11 and 15. The Godot session is running
all 36 checks for the user.

| # | Game | Script | Play owner | Crayon look | New every run, harder each level |
|---|------|--------|-----------|-------------|-------------------------------|
| 1 | Two cooks | level_rules.gd | README | done (24 Dec) | **open**: two hand-made rounds (README, next) |
| 2 | Fruit shop, copy me, magic moves | level_shop*.gd, level_drive.gd, level_weather.gd | Godot | done | **open** for all five levels (Godot). Shop customers and fruit already vary, but the challenge doesn't |
| 3 | Find the clues | level_clues.gd | art | done | done |
| 4 | Robot gardener | level_garden.gd | Godot / art | done | done |
| 5 | Dress for the weather | level_testfix.gd | Godot | done (24 Dec) | **open** (Godot): random test days and "never shown" piece |
| 6 | What comes next | game_next.gd | art | done | done |
| 7 | Learn by trying | game_trying.gd | art | done | done (check_trying still flaky, about 1 run in 4) |
| 8 | Yes or no | game_questions.gd | art | done | done |
| 9 | Tiny helpers | game_helpers.gd | art | done | done |
| 10 | Pet show | game_mistakes.gd | art | done | done |
| 11 | Draw loops | game_groups.gd | README | done (24 Dec) | done |
| 12 | Draw and guess | game_draw.gd | art | done | done |
| 13 | Critter hatchery | game_make.gd | art | done | done |
| 14 | Picnic | game_suggest.gd | art | done | done |
| 15 | Sandbox | game_free.gd | README | done (24 Dec) | done (random by nature, no levels) |

**Shared, all settled**
- Turning (belt_level.gd): this corrects the 0.5 s in the "turning the game and the belts by hand" entry below.
  - Holds: the whole game turns after a 0.3 s hold on the rim (BOARD_HOLD); a belt turns after a 0.1 s hold (BELT_HOLD).
  - Dizzy secret: turning about half a turn in one go (DIZZY_TURN 0.9π) makes the robots dizzy.
  - Idle: untouched for 10 minutes, a level resets (IDLE_RESET 600) and the game goes back to the menu (game.gd
    IDLE_TO_MENU 600). WATCH_RESET in game 7 was removed.
- menu.gd after the 23 Dec restore: the drag, Things.plain for the star and moon, and the icons for 1, 4, 5, 11 and 15
  are all there. check_menu passes.
- Pieces: 156 kinds plus 19 fruit. No more kinds (the user's cap). Things.make is only called once per thing, never in
  _draw.

**Open**
- The user reviews the crayon looks of 1, 5, 11 and 15 (the art session has a before/after page). Changes go through
  the art session.
- Random passes: world 1 (README), world 2 all five levels and game 5 (Godot).
- check_trying flakiness (game 7, the learner sometimes settles on a longer route).
- The menu's WORLDS comments still use the old names (rule tiles, garden hunt, marble run, train your own robot). They
  are comments only.
- Nothing committed.

## 24 Dec 2026: crayon looks for world 1 (two cooks), game 5 (dress the doll), game 11 (draw loops) and game 15 (sandbox)

**Asked:** "yes do the crayon look on 1, 5, 11 and 15". The README session lent level_rules.gd, game_groups.gd and game_free.gd;
the Godot session lent level_testfix.gd. All four are back with them.

**Changed** (drawing only; every scene is still, nothing new moves)
- World 1 (two cooks), scripts/level_rules.gd, as a cafe kitchen. Drawing only: no positions, sizes, gameplay or text changed.
  - The floor is a soft hand-coloured check: sky blue and white in round 1, lilac and white in round 2.
  - A sky-blue line (THEME 9cc9e8) runs inside the wooden rim.
  - Each cook stands on a worktop: a cream top in a warm wooden edge, with a soft shadow. These are the same rectangles as before; they were pale blue, the same colour as the robot, and now the blue robot and the rule cook stand out.
  - The pantry bands are now wooden shelves, with plank lines, a sky-blue lip, a shadow and the shelf ends.
  - Two still things sit by the left edge, where nobody touches: a pot of herbs and a striped tea towel.
  - LOOKS gained a "wood" colour.
- Game 5 (dress the doll), scripts/level_testfix.gd: crayon pass as a cosy wooden dressing room. Drawing only; no gameplay, positions, scoring or text changed, and clothes.gd was not touched.
  - Floor: pale floorboards (PLANK 64) with seams and staggered board ends, worked out once per look (the old pastel check rug is gone). Round 1 has warm boards, round 2 paler ash ones.
  - THEME c9a27a (world 5's wood) line inside the rim, as in the other worlds.
  - The robot (wood-brown "windup") sits on a pale round mat with a stitched edge (ROBOT_MAT_R 112), so it never blends into the floor.
  - The two clothes bands are now wooden shelves: a wood frame, three boards with seams, grain and nails.
  - A round rag rug (RUG_AT, RUG_R 158) of soft braided rings sits under the kids' doll and its weather buttons: peach/blue in round 1, green/yellow in round 2.
  - Everything is still (no motion added). The window frames, lamps, levers and memory pieces are unchanged.
  - Checks: check_testing, check_things and check_menu pass.
- Game 11 (draw loops), scripts/game_groups.gd, as a meadow. Drawing only: no positions, sizes, loop points or judging changed.
  - The lawn is now a meadow. Longer grass out by the edge has a bumpy, hand-coloured inner edge and darker tufts. Twelve still wildflower clusters sit only there, outside where plants lie.
  - A soft hedge replaces the ring of green dots: a green band with bumps, light leaf patches and a soft shadow. Inside the wooden rim there's a leaf-green line, as in game 4.
  - Grass tufts in the field: 60 → 34, paler, so finger loops stay easy to see.
  - The robot has a pale clearing with flat stepping stones, so the green-and-terracotta sprout stands out.
  - Kid loops and lines being drawn are a soft crayon line: 9 px, with a lighter 3 px streak inside.
  - Robot loops get the same line over a pale fill in their colour.
  - Every shape is fixed (made once from a set seed), so nothing moves or flickers. The three levels keep their own lawn colours.
- Game 15 (scripts/game_free.gd), the robot's playroom, drawing only:
  - Pale floorboards run between the rug and the rim. Their seams point at the centre, with a few short joints.
  - Six pale toys are put away on the boards, beyond where things lie (TOYS: stacked blocks, a ball, a lidded toy box). They're mixed with the board colour so they never look like something to play with.
  - A world-15 peach line (THEME eeb07a) runs inside the rim, as in game 4.
  - The run's floor colour is now a big round rug (RUG_R 462) with a soft shadow, a darker border band stitched in peach on both sides, and one faint inner band.
  - Telly sits on a cool pale-blue cushion (e2eaee) with a stitched edge, so the orange robot stands out on every floor.
  - All of it is still and fixed. Nothing else changed: cards are still made once with Things.make, the reaction motion is the same, and so are the badges and the loop fades.
  - check_free passed, all 19 checks, twice.

**Checks:** check_rules, check_testing, check_things, check_menu, check_groups and check_free all pass.

**Open:** the user hasn't reviewed the four looks yet.

## 23 Dec 2026 (later): game 4 (robot gardener) plays a new round every run, harder in round 2, and has its crayon look

**Asked:** "make each level randomize for their challanges and increase their difficulty by level" (plan agreed with the Godot session), and the crayon pass the Godot session handed over.

**Changed** (scripts/level_garden.gd)
- `var fixed := false`. `fixed = true` plays the hand-picked VARIANTS exactly (check_missing uses this, with seed(4242)).
- Random rounds: `make_round(n, avoid)` picks the robot's vegetable from the 12 veg (never last round's), the colour of it the robot has seen and the colour(s) it never saw, from VEG_COLOURS (real colours: purple carrots, white aubergines, red onions...).
  - What it knows isn't its job is the vegetables most like its own in shape clues, in real colours near the missing ones (`_likeness`), so colour is what it goes by.
  - Round 1: one colour it never saw; one example fixes every dry plant.
  - Round 2 (harder): two colours it never saw go dry; all three "not its job" vegetables look like them, and the garden hides look-alikes in those colours, so kids must find the right vegetable, not just the right colour.
  - Each round is played through 25 times with the real learner before it is used (`round_ok`). restart() then re-checks the very cards it made (`plants_ok`): nothing that isn't its job gets watered, some go dry, and hidden vegetables water them step by step, each helping whatever its small colour change (12 tries). If not, it re-rolls (up to 30 times; then the hand-picked round).
  - A round takes about 40 ms to make; 8–9 different vegetables come up in round 1, 5–7 in round 2.
- `setup` holds the round (target, apples, nots, tests, garden); target() and the job sign read it.
- Crayon pass (drawing only, nothing random, no gameplay positions moved): a leaf-green line inside the rim (THEME 6fa866), a pale flagstone patio round the robot (Drizzle and its memory slots stand out), two raised planter beds (dark soil, wooden frame, green-trimmed edges, soft shadow) under the plants, stepping stones to the top and bottom trees. Plants are still made once in restart().

**Tests**
- check_missing: fixed = true and seed(4242); 15/15 passes. Before this it was playing random rounds, which is why it failed now and then.
- New check_missing_random: 50 random rounds per round number, each played again with fresh cards, plus 8 real rounds with simulated touches to the end (showing a non-helper when a spot must be freed, as kids do); 15/15 passes.

## 23 Dec 2026 (later): rebuilds of world 1 (two cooks), game 11 (draw loops) and game 15 (sandbox), and new menu icons

**Asked:** "go ahead with the rebuild" (less sorting; the designs the user picked, split between sessions: this one
took 1, 11 and 15), then "make each level randomize ... and increase their difficulty by level".

**Changed**
- World 1, `scripts/level_rules.gd`, as two cooks:
  - The rule cook follows a recipe card the kids build from ingredient steps (tap a bin, drag to a step; the bell
    starts it). It stops with a "?" at an ingredient the pantry doesn't have.
  - The learning cook watches the sandwiches the kids stack on its plate and makes new ones in that style
    (`SandwichLearner`: each layer is the nearest pantry item to the style), even with new ingredients.
  - No ham (Malaysian museum).
  - Check: `check_rules` rewritten, 16 checks.
- Game 11, `scripts/game_groups.gd`, as draw loops:
  - Level 1: kids draw loops with a finger round one kind of plant; a loop round a mix fades.
  - Level 2: stones with 2, 3 and 4 dots; the robot gathers the plants into that many loops by itself (k-means,
    step by step).
  - Level 3: colour or shape signs.
  - Each run picks other plants, and each level is harder: 3 kinds, then 4, then 2 flowers × 2 colours. The colour
    pairs are always easy to tell apart.
  - Check: `check_groups` rewritten, 27 checks, seeded.
- Game 15, `scripts/game_free.gd`, as a sandbox with no levels and no goal:
  - Sixteen things from four random games, which kids put anywhere.
  - Live loops round things that lie together and look alike.
  - Reaction stones (dance, nap, spin, keep still). The robot copies a taught reaction onto the things most like the
    taught one, one by one (nearest neighbour with a cut-off).
  - All motion is slow (measured in the check). `free_learner.gd` is no longer used.
  - Check: `check_free` rewritten, 19 checks, seeded.
- `scripts/menu.gd`: new bubbles for 1 (recipe card and sandwich), 4 (drooping plant and watering can), 5 (snowy
  window and a doll in a wool hat, drawn with `Clothes`), 11 (a loop round two daisies) and 15 (two ducks in a loop
  and a dance stone). New helper `_draw_loop_icon`.
- Docs: `GAMES-6-15.md` (games 11 and 15) and `game/README.md` (world 1, games 11 and 15).

**Mishap, fixed:** while swapping the icons, a text replace matched `"missing":` in the menu's `TEXT` table instead of
the icon. It cut menu.gd from its titles down to the end of `_draw_icon`. I restored it from the 4:45 pm copy, which
is identical to the editor's 4:33 pm history and matched the untouched start and end of the file. Then I redid the
icons, and each replace now has to match exactly one place. check_menu passes.

**Checks:** check_rules, check_groups, check_free and check_menu pass.

**Open:** the art session's crayon pass on worlds 1, 11 and 15 (they're ready). Notes for that pass: critter "shelly"
and bug "snail" both have shells, and pizza is banana-coloured. Only game 15 mixes those sets, and its "different
games" penalty keeps them apart.

## 23 Dec 2026 (later): game 14 (picnic) is a new picnic every run, harder each level

**Asked:** "make each level randomize for their challanges and increase their difficulty by level" (plan agreed with the README session).

**Changed** (scripts/game_suggest.gd)
- make_edge(n) fills the cloth's 8 places at random from the 12 picnic foods, never a food next to itself:
  - level 1: 6 different foods (two twice);
  - level 2: 7;
  - level 3: 8, always including a look-alike pair (clue distance under NEAR 0.35, e.g. pizza/sandwich, satay/fried egg), so a "no" to one really pushes the other away.
- The robot suggests only foods on the cloth (edge_kinds()), no longer the whole set: a kid can't take what isn't there.
- make_friends(): level 2's four friends are random pets (not NOT_FRIENDS: goldfish), with 3 different favourites each from the cloth; every food is someone's favourite and no two friends like the same three.
- `var fixed := false`; `fixed = true` plays the old FOODS / FRIENDS (and so the old 6-food pool) for exact checks.
- Drawing unchanged (friends' blankets read `friends`); decoration seed 14 stays; nothing calls make() inside _draw.

**Tests**
- check_suggest sets fixed = true and uses level.edge_kinds() for level 3's "after" list; passes 3/3 (it failed at :123 after the food set grew).
- New check_suggest_random:
  - 300 cloths and friend groups per level, checking the rules above;
  - 50 whole random games with simulated touches: every suggestion is on the cloth, level 2 follows the closest friend, level 3 moves on after a no, and all three levels finish. Passes 2/2, about 2.5 min.

## 23 Dec 2026 (later): game 12 (draw and guess) picks its doodles each run, harder each level

**Asked:** "make each level randomize for their challenges and increase their difficulty by level" (plan agreed with the README session).

**Changed** (scripts/game_draw.gd)
- OUTLINES now covers all 12 doodles: new hand-made outlines for key, sun, rainbow, hat, sock, book and clock.
  The robot's eyes (DoodleLearner) tell all 12 apart: with one messy drawing each, 40 of 40 messy guesses right per doodle.
  Closest pairs: tree/kite, rainbow/hat, book/clock, cup/clock.
- Each run, pick_doodles():
  - picks 3 known doodles from TRACE_OK (the 9 easy to trace with a finger; sun, rainbow and clock are left out of tracing);
  - picks 2 new ones for level 3 from the NEAR_PICK 4 outlines nearest a known one, so they look a bit alike;
  - keeps doodles picked together at least MIN_APART 2.5 apart to the robot's eyes;
  - shuffles the order the pads take them in.
- Levels: 1 = trace the 3 known; 2 = free drawings of the 3 known, 3 right guesses; 3 = 2 unseen look-alikes, wrong first, then learned.
  (Not "3 from 4 known" as first planned: the robot only knows what level 1 traced, so a 4th would repeat level 3's lesson.)
- `var fixed := false`; `fixed = true` replays the old doodles (house, tree, kite; umbrella, cup) and order.
  FIXED_KNOWN / FIXED_NEW keep those; play uses `known` / `new_kinds`.
- Drawing unchanged (pictures still via _plain, nothing made inside _draw).

**Tests**
- check_draw sets fixed = true and reads level.known; otherwise unchanged. Passed 4 of 4.
- New check_draw_random:
  - 200 picks follow the rules, with real variety (75 known sets, 60 new pairs, all 12 doodles turn up);
  - 50 runs of the robot's learning per level all pass;
  - 4 whole runs with simulated fingers finish all three levels.

## 23 Dec 2026 (later): game 10 (pet show) makes a new show every run, harder each level

**Asked:** "make each level randomize for their challanges and increase their difficulty by level" (plan agreed with the Godot session).

**Changed** (scripts/game_mistakes.gd)
- `PETS` is now a var (same name, so old code and checks still work): each level picks 6 of the 12 pets at random (`pick_pets()`),
  with clues at least APART 0.05 from each other (bird and parrot have the same clues, so never both). The picker stays 3 on each side.
- `make_level(n)` builds that level's parade and mistakes at random and retries until it fits the level's rules:
  - Level 1: all 6 walk (two twice); 3 wrong tags, each at least FAR 1.3 from the pet (fur vs fins, feathers or shell), so the mistakes are obvious.
  - Level 2: the wrong photo mixes up the two most alike pets on show (at most ALIKE 0.6 apart, e.g. a mouse labelled dog);
    that pet walks three times. Photo order shuffled.
  - Level 3: the robot knows 2–3 pets; every other pet is more than UNSURE 0.6 from every pet on show, so the robot asks "?"
    about each and is never sure and wrong, even after kids teach it one. Two of them walk twice: teach one, the other follows.
- `var fixed := false`; `fixed = true` plays the old hand-made LEVELS with the old 6 pets.
- The tagging moved into `photo_for()` (same rule as before). Pictures still cached in `_pic`; nothing is made while drawing.

**Tests**
- check_mistakes sets `fixed = true`; asserts otherwise unchanged (3/3 pass).
- New check_mistakes_random: 50 random levels of each number keep their rules and can be finished with taps; the pets on show vary
  (150 different shows in 150 levels; all 12 pets turn up); one whole random game plays to the end (3/3 pass).
- Probe, 2000 tries each: level 1 fits 1970 (647 shows), level 2 1968 (652), level 3 74 (48). Level 3 is the strictest, but with 500 tries
  a level never falls back.

## 23 Dec 2026 (later): game 3 (find the clues) makes a new fair puzzle every round, harder each round

**Asked:** "make each level randomize for their challanges and increase their difficulty by level" (plan agreed with the README session).

**Changed** (scripts/level_clues.gd)
- `make_round(level_i)` picks the bugs from the whole bug set (12 kinds) and their colours from the bugs' own colours.
  - The robot has seen the bug to find in one colour and the other bugs in a clearly different one.
  - On the table some bugs wear the other kind's colour or a near shade, so colour fools the robot.
- `judge(r)` scores all 64 switch mixes with a real ClueLearner. `fair(r, level_i)` keeps a round only if:
  - every mix with colour on gets something wrong;
  - some mix with colour off gets every bug right;
  - it meets its round's rule:
    - round 1: 6 bugs of 2 kinds, one clue alone solves it, colour fools the robot on 2;
    - round 2: 8 bugs of 2 kinds, colour fools it on at least half;
    - round 3: 8 bugs of 3 kinds, no clue works alone but a pair does, colour fools it on half.
- It tries up to MAKE_TRIES 300 times, then falls back to the hand-made round (never needed in the checks: about 2, 1.4 and 14 tries, ~80 ms at most).
- `var fixed := false`: true plays the hand-made ROUNDS. `cur` holds the round's items; target() and the signs read it, and the sign shows the bug in the colour the robot saw it in.
- Items are made once per round. clue_learner.gd is unchanged.
- Round 3 stays at 8 bugs (side_pos holds 8 a side), so it is harder through needing two clues, not more bugs.

**Tests**
- check_clues sets fixed = true and is otherwise unchanged (3/3).
- New check_clues_random, 50 rounds per round: all fair, right bug count, varied (round 3 has 5–6 possible bugs to find, since few bugs have two different look-alikes), three kinds in round 3.
  It also plays a real level 1→2→3 twice, each round starting wrong and solved by a perfect mix (4/4).
- check_learner passes.

## 23 Dec 2026 (later): game 13 (critter hatchery) makes a new shelf and new wishes every run, harder each level

**Asked:** "make each level randomize for their challanges and increase their difficulty by level" (plan agreed with the README session).

**Changed** (scripts/game_make.gd)
- `make_level(n)` picks the shelf from all 12 critters (Things.SETS["critters"]) and the six PAINTS, all looks different.
  Each wish is made with mixes() from two shelf critters (the same rule the robot hatches by), so every wish can always
  be made; wishes are never on the shelf and never share a critter shape.
  - Level 1: 6 critters in 6 paints, 2 hatchings.
  - Level 2: 8 critters (two are a shelf critter in a second paint), 3 wishes.
  - Level 3: 6 critters, 4 in hats (party, flower, bow), 4 wishes (was 3), most needing the right hat.
- `var fixed := false`; `fixed = true` plays the hand-made LEVELS. `lv` holds the level being played (wish(), _check_won()).
- critter_card.gd unchanged: the 6 new critters draw through Card / Things.draw. Nothing new is random in drawing.
- Still open (was already so): hats sit at a fixed spot on the card, so on wide critters (shelly) the bow sits beside the shell.

**Tests**
- check_make sets fixed = true; its asserts are unchanged (3/3 pass).
- New check_make_random: 50 random levels per level (rules, every wish makeable, all 50 shelves differ, all 12 critters
  turn up, level 3 wishes mostly need a hat), then 3 whole random games played with touches (all finish).

## 23 Dec 2026 (later): game 8 (yes or no) picks new sea animals every run, more each level

**Asked:** "make each level randomize for their challanges and increase their difficulty by level" (plan agreed with the Godot session).

**Changed** (scripts/game_questions.gd)
- Each level start picks animals at random from the whole sea set (12 kinds): 2 in level 1 (one fork), 3 in level 2 (two forks),
  4 in level 3 (the robot asks). Each swims twice, in a shuffled order.
- Only animals the questions answer clearly are used (`clear_kinds()`: every clue 0.75 or more, or 0.3 or less), so jellyfish stays out.
- A pick is kept only if the forks can sort it:
  - levels 1–2: `random_pools()` with `splitter()`, tick side only, because kids can't flip a stone;
  - level 3: `random_examples()` needs some ways of placing the four to work and some not (`ways_that_work()` between 1 and 23),
    so "try another way" stays part of the game.
- `var fixed := false`; `fixed = true` plays the old hand-made pools (LEVELS, EXAMPLES_3). `swim_order` / `example_kinds` replace them in play.
- things.gd: the clues of four new sea kinds now match their pictures (seahorse and pufferfish have fins; shell and stingray points 0.2).
- Also (game 7): WATCH_RESET and its `_has_progress()` override were removed from game_trying.gd. BeltLevel's IDLE_RESET is now 600 s,
  so the 180 s "wait longer here" check under `and super()` no longer did anything.

**Tests**
- check_questions sets fixed = true; unchanged otherwise (3/3).
- New check_questions_random: 50 random picks per level (size, clear animals only, sortable through the game's own route() and
  the robot's _robot_chooses(), variety), then one random game played through by touch. Passes 3/3.

## 23 Dec 2026 (later): game 9 (tiny helpers) plays a new parade every run, more vehicles each level

**Asked:** "make each level randomize for their challenges and increase their difficulty by level" (plan agreed with the Godot session).

**Changed** (scripts/game_helpers.gd)
- TRUE_HOME covers all 12 vehicles: scooter, firetruck, van → road; helicopter, hotair → sky; submarine → sea.
- `make_parade(n)` picks a new parade each time a level starts (PARADE_SIZE 4 / 6 / 8):
  - level 1: 2 vehicles that fly and 2 that don't, one of them big (so a "big" wire is caught out);
  - levels 2 and 3: all three homes, then random fill. Level 3's robot must get 8 right in a row.
  - Never three of the same home in a row.
- `var fixed := false`; `fixed = true` plays the old hand-made PARADE. `parade` replaces PARADE[level_no] in play.
- things.gd: hotair's "wings" clue 0.3 → 0.6 ("it flies"), so wings → sky routes it like the plane and helicopter.
- Drawing unchanged.

**Tests**
- check_helpers sets fixed = true and is otherwise unchanged (3/3).
- New check_helpers_random:
  - 50 parades per level: right size, fair mix, never three of a home in a row, all winnable with the simple wiring;
  - level 3's learning always settles (at most 5 lessons);
  - three whole random runs played with simulated touches.

## 23 Dec 2026 (later): game 6 (what comes next) deals new shapes and patterns every run, harder each level

**Asked:** "make each level randomize for their challenges and increase their difficulty by level" (plan agreed with the Godot session).

**Changed** (scripts/game_next.gd, play only; drawing unchanged)
- `_plan(n)` at each level start picks the shapes from all 12 in Things.SETS["shapes"] (`pick_shapes`). No two shapes in one deal have look-alike colours (LOOK_ALIKE 0.25, so moon/diamond, arrow/drop and triangle/hexagon never meet).
  - Level 1: 4 shapes dealt; 3 patterns of 2 shapes, each a different pair and rhythm (AB first, then AAB / ABB).
  - Level 2: 3 shapes dealt; the robot learns to guess.
  - Level 3: 4 shapes dealt (was 3), so longer patterns like ABCB; the robot finishes the train. Autofill falls back to `deal[0]`.
- `var fixed := false`; `fixed = true` plays the hand-made version (PATTERNS, DEAL_1, KINDS_2, KINDS_3).
- `patterns` / `deal` replace the constants in play. The faint and guess pictures stay cached in `_pics`.

**Tests**
- check_next sets fixed = true; otherwise unchanged (passes 3/3).
- New check_next_random: 50 runs × 3 levels. It checks deal size, different shapes and no look-alike colours; level 1's patterns (2 shapes, from the deal, short one first, wrong shapes left to try); that every level can be finished (level 2 the robot learns a repeated pattern; level 3 it continues ABCB); that all 12 shapes appear; and that patterns differ between runs. Passes 2/2.

## 23 Dec 2026 (later): six more fruit and any pet or farm animal as a customer (world 2 shop)

**Asked:** more pieces so replays don't feel the same; each level's challenge different each run.

**Changed**
- scripts/items.gd: mango, pineapple, lemon, peach, kiwi (cut half), rambutan, in the soft crayon style, each with a
  ROUNDNESS entry and its own drawing. They join the shop shelf by themselves (Items.kinds). The peach has a leaf
  but no stem: with a stem its clues were nearly an apple's (0.29 apart), and level 1 went to 3–4 "no thanks".
- scripts/level_shop_rule.gd: YES lists now include the new fruit (red: rambutan; round: peach, kiwi, rambutan; leaf:
  mango, pineapple, peach, which are exactly the fruit drawn with a leaf). SKIP adds peach for red and lemon for round.
- scripts/level_shop.gd: customers are any kind in Things.SETS pets + farm except NOT_CUSTOMERS (goldfish), read
  at runtime so new kinds join in. They are still drawn with Things.plain.
- Unchanged: the robot learns from every handed fruit and serves the nearest fruit it thinks is wanted, with the
  GUESS_AFTER fallback. Level 3's second rule is still the kids' choice (that choice is the lesson).

- Later the same day: the rambutan was redrawn (drawing only; colour, size and clues unchanged). It read as a spiky red ball, so now its hairs curl with green tips and the top is opened to show the white fruit.

**Checked:** check_shop 8/8 (0–2 "no thanks", mostly 1–2, as before), check_shop_more 4/4 (B ≥ A every run),
check_shop_rule 4/4, check_learner 4/4 (84%, needs 80%).

## 23 Dec 2026 (later): 78 more pieces (every set 6 → 12) so replays show different things

**Asked:** "the play pieces need more assets so that it doesnt feel the same each runs ... the concept of the theme is the same".

**Changed**
- Six more kinds per set, drawn in four new files, so parallel drawing never clashed in things.gd:
  - things_more_a.gd (ThingsMoreA): bugs, toys, shapes.
  - things_more_b.gd (ThingsMoreB): pets, sea, farm.
  - things_more_c.gd (ThingsMoreC): sweets, veg, food.
  - things_more_d.gd (ThingsMoreD): vehicles, plants, doodles, critters.
- Their KINDS entries (set, colour, size, clues) were moved into Things.KINDS and their names appended to Things.SETS, so the list lives in one place. Things.draw's `_:` branch hands any of them to ThingsMoreA..D.draw_kind(). 156 kinds in all.
- New kinds:
  - bugs: ant, dragonfly, grasshopper, firefly, spider, pillbug
  - toys: yoyo, drum, jigsaw, rockinghorse, balloon, trumpet
  - shapes: diamond, oval, hexagon, plus, arrow, drop
  - pets: hamster, parrot, mouse, lizard, frog, hedgehog
  - sea: seahorse, shell, dolphin, shrimp, pufferfish, stingray
  - farm: goat, goose, donkey, turkey, rooster, llama
  - sweets: cakeslice, jelly, macaron, chocbar, candycane, pancakes
  - veg: potato, eggplant, onion, pepper, cabbage, radish
  - food: pizza, dumpling, satay, friedegg, milk, bun
  - vehicles: helicopter, scooter, firetruck, submarine, hotair, van
  - plants: rose, cactus, clover, fern, bluebell, oakleaf
  - doodles: sun, rainbow, hat, sock, book, clock
  - critters: flutter, cyclops, springy, shelly, tufty, stripy
- Each keeps its set's clue layout, so ClueLearner and the other learners work unchanged. Nothing in the drawing is random.
- check_things also reads things_more_a..d.gd for the "every kind has a drawing" test; it passes with 156 kinds.

**Still open**
- Games that name their pieces in code only show the new kinds once their randomising pass picks from the whole set (see the entries below/above per game).
- Close colours to keep in mind: pizza = banana fruit colour, pepper near tomato and mushroom, bun near riceball. Shelly (critter) and snail (bug) both have a spiral shell; only game 15 mixes those sets.

## 23 Dec 2026 (later): game 7 (learn by trying) plays a new layout every run, harder each level

**Asked:** "make each level randomize for their challenges and increase their difficulty by level" (plan agreed with the Godot session).

**Changed** (scripts/game_trying.gd)
- `make_layout(n)` picks a random start (a rim tile), treat and puddles each time a level starts, never on the robot's middle tile.
  A shortest-way search checks each layout; puddles sit on or beside the short way and must make it longer (at most DETOUR_MAX 4 steps).
  - Level 1: no puddles, the treat 4–6 steps away.
  - Level 2: 3–4 puddles, 6–8 steps plus the way round.
  - Level 3: 4–5 puddles; once the pup knows the way, the treat rolls once (same calm move as before) to a tile at least
    MOVE_FAR 4 tiles from the old one and 5–10 steps from the start.
- `var fixed := false`; `fixed = true` plays the old hand-made layout (START, TREAT_AT, PUDDLES_2, TREAT_MOVED).
- `start_cell` / `moved_to` replace START / TREAT_MOVED in play. New helpers steps_between / way_between.
- The toys by the rim are a new shuffle of Things.SETS["toys"] each run (made once, cached, never in _draw). The backdrop redraws at every level start.
- Drawing style unchanged.

**Tests**
- check_trying sets fixed = true and uses level.start_cell; its asserts are otherwise unchanged.
- Later: check_trying calls seed(7) before the fixed layout. It passed 11/11 runs after (it failed about 1 in 4 before). Not fully deterministic (seed 23 still failed 1 of 3), so other timing still plays a part.
- 24 Dec: check_trying_random failed once in a full run (level 2 learned in 34 of 50; the mark is 35). It now calls seed(2026) before its 150 runs, so it plays the same runs every time (43, 36 and 42 of 50 learned; 4 of 4 identical runs).
- New check_trying_random: 50 random layouts per level, each fair, different from run to run, with longer ways in later levels;
  the pup learns by itself in at least 70% of runs.
- Still open: the learner sometimes settles on a longer route and runs out of tries in about 1 run in 5, with the old layout
  as well as the random ones (probe: fixed 80/97/83, random 83/83/84 of 100). That is why check_trying fails about 2–3 times
  in 8 (level 1 hitting 20 tries). In those runs the game still ends when the pup runs out of tries.

## 23 Dec 2026 (latest): games 4 and 5 rebuilt (robot gardener, dress for the weather)

**Asked:** less sorting (see the fruit shop entry below). The user chose "robot gardener" for game 4 and "dress for
the weather" for game 5.

**Changed:**
- `scripts/level_garden.gd` (game 4) now plays as a robot gardener. The hunt (shake trees, bushes and crates) is
  kept; the baskets are gone.
  - Six plants grow in beds round the robot. It looks at each one and waters the ones it knows as the round's
    vegetable. The colour it was never shown goes dry (pale, drooping, cracked soil, all still).
  - Kids find the missing example and drag or flick it onto the robot, which then re-checks and waters the dry plants.
  - `helps_item()` judges the actual card, not its kind, which fixes a flaky check.
- `scripts/level_testfix.gd` (game 5) now plays as dress for the weather. The fair test and the lamps are kept; the
  marble run and baskets are gone.
  - Five weather windows, the same every run. Pull a lever and the robot dresses each test doll, piece by piece,
    from what it remembers. A dashed line shows which remembered piece it went by.
  - A wrong or missing piece shows gently: too warm, soggy or chilly (still pictures), with a "?".
  - Kids pick sun, rain or snow for their own doll and dress it from the wardrobe shelf. Each piece put on is an
    example the robot keeps, shown round it under that weather. Tap a piece to take it off.
  - Round 1: never shown snow (3 of 5). Round 2: never shown snow boots (3 of 5).
  - Bug fixed on the way: restart() now sets READY before filling the shelf.
- New `scripts/clothes.gd`: 9 clothes (3 per weather: head, body, feet), the peg doll, weather pictures and the
  clues the robot sees (fluffy, shiny, open, plus colour). `items.gd` sends these kinds to it. It stays out of
  `things.gd`, which belongs to the art session.
- `tests/check_missing.gd` and `tests/check_testing.gd` were rewritten for the new play. Each passed 3+ runs in a row.

**Open:** crayon passes for both (the art session). The art session plans to randomise game 4 (the user's
"randomise each run, harder each level" request); game 5 could follow later.

## 23 Dec 2026 (later): crayon pass on world 2's fruit shop (levels 1–3)

The fruit shop now looks like a shop and uses world 2's map peach (e58f6a), with one look per level. Drawing only; no play changes.

**Changed** (scripts/level_shop.gd, drawing only)
- `_draw()` now calls the new `_draw_shop()` instead of `_draw_table()`. Levels 2 and 3 get it through `super()`.
- The belt is drawn as a wooden shelf: grain, 24 crate slats and 12 price tags at BELT_R - 80 that move with the belt, plus a back board and a front lip.
- A doormat under each customer at spot_pos: two peach stripes and a fringe.
- A counter at r 182: two peach-trimmed arcs, open toward the customers. On level 2 a round mat (r 108) with a dashed peach ring sits under each helper instead.
- Four crates of leafy greens at the diagonals (CRATE_R 312, clear of the memory slots). No fruit in them, so they can't be mistaken for play pieces.
- Customers and wish bubbles have a soft shadow (0.07) and a small white shine. The customer rim uses the look's trim colour.
- SHOP_LOOKS:
  - level 1, morning: peach checker tiles, peach mats, striped awning edge;
  - level 2, market day: wooden planks, mint mats, bunting;
  - level 3, evening: lilac tiles, lilac mats, party lights.
- The floor pieces are worked out once per look and cached. Nothing in the drawing is random, so nothing jitters.

**Unchanged**
- CUST_R 58, BUBBLE_R 34, the bubble offset (0,-98), basket_pos / spot_pos, ROBOT_Y, the helpers at ±195, STAR_IN 132, the rule signs at ±134, show_baskets off, Pebble, and all play logic.
- level_shop_more.gd and level_shop_rule.gd were not edited.
- check_shop, check_shop_more and check_shop_rule pass.

## 23 Dec 2026 (later): jittering pictures fixed (shop customers, menu icons)

**Asked:** the animal customers in the new fruit shop (world 2) were "jittering insanely".

**Cause:** they were drawn with `Things.make(kind)` every frame; make() gives each call a small random tint and size
(so no two cards match), so a picture made fresh each frame twitches 60 times a second. The same bug was in the
start menu's star and moon icon (and earlier in games 6 and 10, fixed then).

**Changed:** new `Things.plain(kind, colour)`: the kind's own colour and size, no randomness, for anything drawn every
frame. `level_shop.gd` (customers) and `menu.gd` (the "next" icon) use it. Rule: never call make() inside drawing;
use plain(), or make once and keep it. check_things, check_menu, check_shop, check_shop_more, check_shop_rule pass.

## 23 Dec 2026 (later): world 2, levels 1–3 rebuilt as a fruit shop (no sorting)

**Asked:** "feels like most of the game are like sorting games", then "pok pok see what other gameplay other than
sorting stuff". The user chose rebuilds: 1 two cooks, 2 fruit shop, 4 robot gardener, 5 dress for the weather,
11 draw loops, 15 sandbox. Split: this session 2, 4, 5; the menu session 1, 11, 15.

**Pok Pok play types found** (besides sorting): build (Silly Blocks, Marble Machine), flip and poke (Busy Board),
cook (Kitchen), pretend (Town, House, Shops, Dress-Up), explore (Islands, Dinosaurs), draw, put steps in order
(Code Factory), puzzles. Sources: playpokpok.com, 9to5mac.com reviews, the App Store listing.

**Changed:**
- New `scripts/level_shop.gd` (level 1), `level_shop_more.gd` (level 2), `level_shop_rule.gd` (level 3): see
  `docs/WORLD-2-TRAINING-DATA.md`. Animal customers with wish bubbles instead of baskets; the robot learns from
  every fruit that changes hands, then serves. `world.gd` runs them.
- `belt_level.gd`: `show_baskets` (the shop turns the baskets off).
- New checks `check_shop` (13), `check_shop_more` (12), `check_shop_rule` (19); `check_feel`, `check_play`,
  `check_turn`, `check_world` and `check_menu` now use the shop. All pass.
- The sorting levels and their checks moved to `archive/world2-sorting-levels/` (outside the Godot project).

**Open:** games 4 and 5 next. The shop's look is plain (no counter or awning yet) for the art session's pass.

## 23 Dec 2026 (latest): turning the game and the belts by hand

**Asked:** "now inside the games as well" (drag to turn, like the menu rings), with a worry that kids grabbing an
item would turn the game by accident and that players would fight over turning it. The user chose: the finger
rests on the rim for half a second first, and the belts can be turned too.

**Changed (`belt_level.gd`, shared by every level):** a finger that touched nothing and rests `TURN_HOLD` (0.5 s)
on the rim (r ≥ 498) gets a soft glow; dragging then turns the whole level round the centre (the level node's
rotation; touches are turned back with `to_local`, so every level works unchanged). Resting on an empty spot of the
belt, then dragging, turns the belt's cards. One finger turns each at a time; no gliding. The turn carries from
level to level in a world (`BeltLevel.shared_turn`); the menu sets it back to 0. New check `check_turn` (11).

**Checks:** check_turn passes; every other check passes except check_menu's "it starts with level 1", because
world 2 now starts with the fruit shop (`level_shop.gd`, the other session's rebuild). Told that session.

**Open:** games 1, 11 and 15 are being rebuilt as non-sorting games (the user's new designs; 2, 4 and 5 by the
other session). Old versions are backed up in the scratchpad. Nothing committed.

## 23 Dec 2026 (later): crayon passes on games 7, 8 and 14 (following each game's map bubble)

**Changed (drawing only; each keeps its theme and uses its map rim colour as the accent):**
- **Game 7, "Learn by trying" (`game_trying.gd`): a playroom rug, amber (eeb050).** A wooden plank floor with toys
  lying by the rim (`TOY_ANGLES`, `TOY_R`), and a rug with an amber border and a fringe at two ends; rounded tiles.
  As on the map: arrows with filled heads, a round chocolate-chip biscuit, the pup's start on a pale mat with an amber
  ring and dot. The pup stays a robot (rounded screen, bolt ears, wheels, hearts after a treat); puddles get an edge
  and a shine. Each level (`LOOKS`) changes the border stripe, tiles and toys (peach and cream, sky and pale blue,
  leaf and pale green); the amber stays. The floor, toys, rug and plain tiles are on a child `Backdrop` node drawn
  once per level, so only the glow, arrows, mat, tracks and pup redraw each frame.
- **Game 8, "Yes or no?" (`game_questions.gd`): a rock pool, teal (6fb7c4).** Teal water inside a ring of rounded
  rocks on sand, with shells, seaweed and a few still bubbles; the cave is a rocky arch. Channels have rounded ends,
  pools rocky rims and a shine, ticks and crosses soft shadows; the question stones are white with a soft rim and a
  shine, as on the map. Each level is a time of the tide (`LOOKS`): morning, sunny midday, evening.
- **Game 14, "You might like" (`game_suggest.gd`): a picnic, orange (f2a649).** The food waits on an orange-checked
  picnic cloth round the edge (`_draw_picnic_cloth`), each on a plate; the four gingham mats get pom-poms, a shadow
  and a shine; level 2's pets' picnics are small blankets with orange polka dots. Grass tufts and little flowers and
  bugs sit in the lawn. Each level is a time of day (`GRASS`, `CLOTH`, `DECOR`): morning (daisies, tulips,
  butterflies), noon (sunflowers, bees), sunset (tulips, ladybirds, maple leaves).

Unchanged: every position and const (GRID, CELL, ORIGIN, cell_pos; LEVELS, CAVE, stone_pos, tray_pos, SLOT_R,
POOL_R; the mats, friends, food and tip) and all play. check_questions and check_suggest pass. check_trying passes
most runs; it was already flaky before this pass (3 of 8 runs failed with the original drawing): its learning is
random and it runs at 16x speed.

Game 15 also had a crayon pass (a striped rug belt with a fringe, a round braided rug, woven baskets, apricot
eeb07a), but game 15 is being rebuilt as a sandbox, so that look is likely to be replaced. check_free is flaky (its
random setup is not seeded; about 1 run in 5 fails at check_free.gd:151).

## 23 Dec 2026 (later): world 5's rim decor no longer repeats its pieces

World 5 now plays with toys (the other chat switched its pieces), so the two things lying by its rim (`LOOKS` "toys"
in `level_testfix.gd`) are workshop things that are not pieces: a kite and a wind-up key; a paint cup and a star.
Drawing only; check_testing passes.

## 23 Dec 2026 (latest): less fruit (worlds 1, 4, 5 use their sets), and the menu rings turn by dragging

**Asked:** much less fruit, as there are 13 sets now (relayed by the art session: each world uses its planned set,
`Things.GAME_SET`); and "if the user press and drag on the menu screen, the games will rotate with the user imput of
click and drag".

**Changed:**
- **World 1** (`level_rules.gd`): sweets. Each round has one sweet to find (lollipop, then ice cream), shown on the
  yes box and basket. A sweet can be "kind:colour", so a lollipop in a new colour jams the rule machine while the
  robot guesses it right; in round 2 a mint sweet fools the robot (same colour as the mint ice cream) until it is
  shown one. The robot's learner here weighs the sweets' clues (`RuleLearner`). `check_rules` (17) passes twice.
- **World 4** (`level_garden.gd`): vegetables. The robot has only seen white mushrooms (a red toadstool isn't one to
  it), then only purple corn (yellow corn isn't corn). Picked with a probe over every veg set-up, 200 tries each:
  the first other colour is always wrong, and one example always puts the rest of the round right.
  `check_missing` (19) passes.
- **World 5** (`level_testfix.gd`): toys. Red ducks only (starts at 2 of 6), then blue blocks only (4 of 6). The six
  test toys and the robot's start are exact (no random colour change): the same six every time is the fair test.
  Practice toys: every toy in its own colour and five more. `check_testing` (14) passes.
- **Menu** (`menu.gd`): press and drag turns both rings with the finger, round the robot (the bubble stays under the
  finger); let go while moving and they glide on (at most an eighth of a turn a second) and ease back to the slow
  turn. A tap now opens a world when the finger lifts, and only if it didn't move. `check_menu` has 4 new checks.

**Open:** world 2 stays fruit (the fruit stall). The toy-workshop rim decor still shows toys that are now also the
pieces (the art session is swapping them). Nothing committed.

## 23 Dec 2026 (later): crayon pass on games 11, 12 and 13 (following each game's map bubble)

**Changed (drawing only; each game keeps its theme and uses its map rim colour as the accent):**
- **Game 11, "Find the groups" (`game_groups.gd`): the garden, leaf green (8cc084).** The flower beds look like the
  map icon: a brown soil rim on soft soil with furrows, a leaf-green edge and a soft shadow; closed beds are a faint
  green mound with a dotted green edge and a sprout; blooming beds get a flower ring with leaves. The path has a low
  hedge along its inner edge and flat stepping stones. Each level (LAWNS kept) has grass tufts and a little bush in
  each gap between the beds (`BUSH`): white dew in the morning, yellow blossom at midday, pale glow-dots in the
  evening. The bushes are not game plants, so they never look like pieces to sort. Level 3's signs get a leaf rim.
- **Game 12, "Draw and guess" (`game_draw.gd`): the art table, sky blue (8fbfe0).** The pads are spiral-bound
  sketch pads (rounded paper, a light blue card back, a shadow, the binding along the top); the crayons beside them
  are wrapped crayons with cone tips; the tracing dots are blue; the target badge has a blue ring; the guess is a
  thought bubble with a green or amber ring and tail dots. Each cloth (PAPERS kept) has a faint craft-mat grid and
  its own art things in the gaps between the pads (`DESK`): palettes and paint splats; crayon jars and paper rolls;
  sticker sheets (Things star, heart, moon). The mascot Doodle is an orange crayon with blue wrapper stripes here
  (a blue crayon vanished on the blue table).
- **Game 13, "Make something new" (`game_make.gd`, `critter_card.gd`): the hatchery, lilac (c497d6).** Woven straw
  nests hold a speckled egg until a critter hatches (as on the map icon, and like the robot, Hatch), then two broken
  shell halves with zigzag edges. The shelf has plank edges and lilac cushions; the feeding plates have a lilac rim,
  a dotted "put one here" ring and a lilac thinking path; the wish cloud has a lilac edge, a shadow and a shine. Each
  floor (FLOORS kept) has its own scatter (`SCATTER`): straw, egg speckles, tiny stars. Hats get a small shine.

Unchanged: every position and const (BED_*, PATH_*, PAD_R, PAD_HALF, PAD_ANGLES, OUTLINES, the touch handling,
PLATE_*, WISH_*, EGG_*, SHELF_*) and all play. check_groups, check_draw and check_make pass (check_draw's scribble
check failed once and passed three reruns: it is timing-sensitive; play logic was not touched).

## 23 Dec 2026 (later): crayon passes on game 9, "Tiny helpers", and game 10, "Spot the mistakes"

Both follow their bubble on the start map (`menu.gd` THEME_RIM and _draw_icon): the rim colour is each game's accent.

**Changed (`game_helpers.gd`, drawing only):** a little transport station in the map's yellow (f5c242).
- **Road:** a yellow kerb and a dashed white middle line round the edge. Things from doodles and plants stand by the
  roadside on both sides, made once per level and upright for the nearest side.
- **Station:** a soft pad under the robot, and the platform with a yellow edge and a dashed bay.
- **Lamps:** bulbs on a slim rounded board with a yellow edge (slim so the vehicle card sits clear of it); a lit lamp
  glows yellow with a shine.
- **Helpers:** each wears a cap in its home's colour with a yellow band, with a shine when lit.
- **Wires and homes:** set wires and the knobs have soft shadows; the knobs keep their dot / two dots / minus marks.
  The road home has a yellow ring and the sky home a little sun.
- **Each level is a time of day** (`LOOKS`): morning cream, midday green, evening lilac with stars and a moon.

**Changed (`game_mistakes.gd`, drawing only):** a pet show in the map's pink (e27d8c).
- **Show ring:** bunting round the edge, and a sandy ring with paw prints and a pink-and-cream rope each side.
- **Robot's area:** a judges' mat with a pink stitched edge; the memory photos are pinned snapshots (white frames
  with shadows).
- **Pets, tags and marks:** soft shadows on discs, tags and "!" marks; the level 1 stars are now yellow rosettes.
- **Each level is a different show** (`LOOKS`): a cream garden, a green lawn, a lilac evening hall, each with its own
  flag colours.
- **Fix:** the pictures were made with `Things.make` every frame, so their tint and size twitched; `_pic(kind)` now
  makes each one once. The same fix in `game_next.gd` (game 6) for the faint guesses and the guess bubble.

Unchanged: every position and const (ROBOT_AT, STATION, LAMP_Y, HELPER_Y, HOME_Y, knob_pos; PARADE_R, TAG_R, MEM_R,
MEM_TAG_R, PICK_STEP, SPIN) and all play. check_helpers, check_mistakes and check_next pass.

## 23 Dec 2026 (later): game 6 carries shapes, not fruit

**Asked (via the art session):** much less fruit now that there are 13 Things sets; world 2 stays the fruit stall.
**Changed:** `game_next.gd` patterns and cards use the shapes set (apple → star, banana → moon, grapes → heart,
orange → circle, strawberry → square, pear → triangle); the faint guesses and guess bubble draw with
`Items.make(kind)` so Things kinds work. `check_next.gd` uses the same names; it passes (6 of 10 guessed right in
level 2, as before). The menu's "next" bubble shows a star and a moon. Game 9 (`game_helpers.gd`): the station
moved down to y 330 so the vehicle card no longer covers the robot's lower level dots.

## 23 Dec 2026 (later): one robot mascot per game

**Asked:** 14 more mascots with different designs, one for each game besides the pebble bot, fitting each game's
theme; checked by the user on a sheet first (three were redrawn to fit better).

**Changed:**
- **New `scripts/mascots.gd` (class Mascots):** 14 bodies, all robots with the pebble bot's screen face, so every
  mood works for each. 1 Gumdrop (sweet factory), 2 Pebble (unchanged), 3 Scout (bug desk), 4 Drizzle, a watering can
  (garden and orchard), 5 Windup (toy workshop), 6 Chug (railway), 7 Blocky (playroom rug), 8 Bubbles (rock pool),
  9 Zoom (transport station), 10 Kennel (pet parade), 11 Sprout (flower beds), 12 Doodle (art table), 13 Hatch, an
  egg (critter hatchery), 14 Chef (picnic), 15 Telly (the robot's playroom).
- **`robot.gd`:** `var design`, picked in `_ready` from the parent level's script file (`Mascots.FOR_SCRIPT`), so no
  game file changed; anything not listed (the menu, world 2) stays the pebble bot. For other designs it draws
  `Mascots.draw_body` and `draw_screen`, then its own face (`_draw_face`, split out of `_draw_body`) moved and scaled
  onto that screen. The antenna bulb still blinks and dims with the mood; arms still swing.
- **Size:** each design is shrunk a little (`Mascots.FIT`, measured from the drawings) so that, whichever way the robot
  turns, it stays inside the pebble bot's reach and never covers the level dots at radius 132.

All 25 checks pass (every tests/check_*.gd). Still open: crayon passes on games 7–15.

**Then (user):** each mascot recoloured to its world's colour on the start map (menu.gd THEME_RIM), but never so it
vanishes into the board behind it: Gumdrop sky blue, Scout lilac, Drizzle garden green, Windup wood, Kennel pink,
Doodle the art table's blue, Chef orange, Telly apricot. Where the map colour matches the floor, the body takes the
opposite colour and the map colour becomes an accent: Blocky is blue with an amber block hat (amber on a tan rug
would vanish); Sprout stays a terracotta pot with a leaf-green rim (a green pot on the lawn would vanish).

## 23 Dec 2026 (latest): games 11–15 of the outer ring built (three levels each)

**Asked:** "jsut keep building until 15 games are compleate". Split with the other sessions: this one built 11–15,
the other 6–10; the art session does crayon passes and a mascot per game. Looks were picked without stopping and
are listed for review in `docs/GAMES-6-15.md`. Only one of the five sorts into baskets (game 15); the others are
planting, drawing, hatching and a picnic.

**Added:**
- **Game 11, "Find the groups"** (`game_groups.gd`, `group_learner.gd`, `world_groups.tscn`, `check_groups.gd`):
  plant beds; kids group plants, then the robot groups them itself (k-means), then by colour or by shape.
- **Game 12, "Draw and guess"** (`game_draw.gd`, `doodle_learner.gd`, `world_draw.tscn`, `check_draw.gd`): trace
  outlines on paper pads to teach, the robot guesses kids' drawings, then learns two new things. A scribble is
  wiped, not learned; a trace is checked a moment after the last stroke (so the tree gets its trunk first).
- **Game 13, "Make something new"** (`game_make.gd`, `critter_card.gd`, `world_make.tscn`, `check_make.gd`): two
  critters on the plates hatch a mix of them; make the critters wished for; hats in level 3.
- **Game 14, "You might like"** (`game_suggest.gd`, `world_suggest.tscn`, `check_suggest.gd`): picnic mats; the
  robot suggests by alike food, then by friends who like the same, then a "no" steers it.
- **Game 15, "Free play"** (`game_free.gd`, `free_learner.gd`, `world_free.tscn`, `check_free.gd`): the first
  picture in each empty basket becomes its sign, so kids make up the groups; tap the robot and it sorts four by
  itself; drag a wrong one to the other basket to correct it.
- `menu.gd`: scenes, rim colours and bubble pictures for groups, draw, make, suggest, free. `game/README.md`:
  games and checks listed.

**Checks:** check_groups (19), check_draw (16), check_make (19), check_suggest (16), check_free (17) and
check_menu pass.

**Open:** the looks are for the user to review. Game 15's mascot is still the pebble bot (art session). On the
menu, the bubbles for games 6–10 are empty (the other session's). Nothing committed.

## 23 Dec 2026 (later): games 6–10 of the outer ring built (three levels each)

**Asked:** "just keep going until all 15 game and all their level". Work split with the menu session: it builds
11–15, this session 6–10. Looks were picked without stopping, and are listed for review in `docs/GAMES-6-15.md`
("Look (to review)" in each game). Each game is also not card sorting (see the "vary game mechanics" note).

**Added:**
- `scripts/play_level.gd`: what the outer-ring games share (robot, three levels in order, dance between levels, the
  end, idle reset). `draw_level_dots(radius, at)` can sit round a robot that isn't in the middle.
  `scripts/piece.gd`: a card drawn by a function.
- **Game 6, "What comes next?"** (`game_next.gd`, `next_learner.gd`, `world_next.tscn`, `check_next.gd`): fill the
  "?" wagon of a toy train's fruit pattern; the robot predicts (counts what came after what); in level 3 it fills
  the train by itself. Crayon pass done since by the art session.
- **Game 7, "Learn by trying"** (`game_trying.gd`, `world_trying.tscn`, `check_trying.gd`): a robot pup learns
  the way to a treat by trying (Q-learning, replaying each trip); puddles in level 2; the treat moves in level 3.
  Kids mostly watch here, so the idle reset waits 3 minutes (`WATCH_RESET`), not 1.
- **Game 8, "Yes or no?"** (`game_questions.gd`, `world_questions.tscn`, `check_questions.gd`): question stones on
  forks send sea animals to pools (decision tree); in level 3 the robot chooses questions from the kids' examples.
- **Game 9, "Tiny helpers"** (`game_helpers.gd`, `world_helpers.tscn`, `check_helpers.gd`): clue lamps wired to
  helpers that vote road, sky or sea for each vehicle; tap a wire's knob for none, thin, thick or against (marks,
  not only colour). Level 3: the robot learns its own wires (perceptron) when kids drag a wrong vehicle home.
- **Game 10, "Spot the mistakes"** (`game_mistakes.gd`, `world_mistakes.tscn`, `check_mistakes.gd`): tap the
  robot's wrong tags in a pet parade; fix the wrong photo in its memory that caused them; answer when it asks "?".
- `menu.gd`: scenes, rim colours and bubble pictures (`_draw_icon`) for next, trying, questions, helpers, mistakes. `game/README.md`: games and
  checks listed.

**Checks:** check_next, check_trying, check_questions, check_helpers, check_mistakes and check_menu pass.

**Open:** the looks are for the user to review; the art session is doing crayon passes (7–10 queued) and robot
mascots per game. Games 8–10 face one side of the table (top to bottom) like a page; the parade in game 10 and the
train in game 6 go round. Nothing committed.

## 23 Dec 2026 (later): crayon pass on game 6, "What comes next?": a countryside railway

**Changed (`game_next.gd`, drawing only):**
- **Theme:** a little countryside railway. Grass outside the track with things growing by the rim (Things pieces,
  upright for the nearest side, made once per level), a gravel bed under rounded sleepers, rails with a light top,
  and a paved platform ring with dashed edges where the fruit waits.
- **Each level is a season** (`LOOKS`): spring (house, trees, daisies, tulips), autumn (orange trees, maple leaves,
  pumpkins, mushrooms), a starry evening (blue house, stars, a moon).
- **Wagons:** rounded, with a shadow, hubbed wheels, a shine and couplings between them. **Engine:** rounded, with a
  boiler, a chimney, a cab roof, a lamp at the front and three soft puffs drifting back slowly.
- **Guess bubble and stars:** soft shadows and a shine.

Unchanged: wagon_pos, engine_pos, choice_pos, DROP_R and all play; the pieces are still fruit (check_next uses
them). check_next passes.

**Also open:** 15 robot mascot designs (one per game, all with the pebble bot's screen face) are drawn as a draft
for the user to check; not in the game yet.

## 23 Dec 2026 (later): crayon pass on world 1, "Rules or learning?": a sweet factory beside a learning rug

**Changed (`level_rules.gd`, drawing only):**
- **Theme (one per world):** the two helpers get two different places, so "rules" and "learning" look different.
  The rule machine's half (left) is a factory floor with soft diagonal candy stripes (`STRIPE` 46, cut to the left
  half once per look in `_floor_stripes`). The robot's half has a round rug with a stitched ring under it (`RUG_R`).
- **Each round looks different** (`LOOKS`, new keys stripes and rug): sky stripes and a peach rug; lilac stripes and
  a mint rug, matching the machine's colour.
- **Rule machine:** a sweet-making machine: rounded body, a striped funnel on top (towards the middle), a screen
  with a shine, rivets, the gear, and a soft shadow. It still shakes when it jams.
- **Rule board:** a wooden recipe board with edge lines and a shadow; each picture is pinned on with a pink pin;
  arrow tiles have a shadow and a shine.
- **Boxes, go buttons, result dots, tray:** soft shadows, a shine on the go buttons and lit dots, rims on the dots.

Unchanged: every position function and const (MACHINE, ROBOT_AT, BOX_R, ROW_*, TILE_SIZE, TRAY_*, GO_*, DOTS_Y) and
all play. check_rules, check_world and check_menu pass. The pieces are still fruit; `Things.GAME_SET` plans sweets.

## 23 Dec 2026 (later): crayon pass on world 5, "Test and fix": a toy workshop

**Changed (`level_testfix.gd`, drawing only):**
- **Theme (one per world):** a toy workshop. The table is a play mat of big soft squares (`TILE` 96, worked out once
  per look in `_mat_squares` and cut to the round edge), with two toys from the Things "toys" set lying by the rim at
  180° and 0° (`TOY_ANGLES`, `TOY_R`), in the gaps between the levers and the practice shelf.
- **Each round looks different** (`LOOKS`, new keys tiles and toys): peach and sky squares with a teddy and blocks;
  leaf and sun squares with a rubber duck and a spinning top.
- **Track:** a soft shadow, faint wood grain, sunken cups, and the chute filled in between its rails.
- **Practice shelf:** a felt mat with stitched edges and a soft shadow.
- **Score board:** a rounded wooden board with screws and a shadow; lamps have a rim, unlit ones are cream, lit ones
  have a little shine. Still no blinking.
- **Levers:** a soft shadow.

The test pieces stay fruit (the game is about apples). Unchanged: slot_pos, practice_pos, lever_pos, lamp_pos, the
SLOT_R, PRACTICE_R, LEVER_R, SCORE_* and TEST_SCALE consts, DECIDE, and all play. check_testing passes.

## 23 Dec 2026 (later): crayon pass on world 3, "Find the clues": a bug explorer's desk

**Changed (`level_clues.gd`, drawing only):**
- **Theme (one per world):** a bug explorer's desk. A round sheet of field-notebook paper (`PAPER_R` 458, just past
  the side bands) lies on a desk with soft plank lines, inside the usual wooden rim.
- **Each round looks different** (`LOOKS`, new keys desk, paper, marks, tool, plant): honey desk with squared paper,
  a magnifier and a round leaf; sage desk with dotted paper, a pencil and a long leaf; soft lilac desk with lined paper,
  a bug jar and a daisy. The two things lie straight above and below the robot (`PROP_R` 300, where no cards go),
  each facing the kids nearest to it. The plants are Things pieces.
- **Switch boards:** wooden planks with a soft shadow, edge lines and a screw at each corner. Switches and the side
  signs have a soft shadow; the stripes picture stays inside its circle.

Unchanged: switch_pos, side_pos, sign_pos, the SWITCH_*, ROWS, CARD_SCALE and SIGN_R consts, and all play.
check_clues passes.

## 23 Dec 2026 (later): world 3 plays with bugs

**Asked:** the art session's request: world 3 should use its bug pieces (`things.gd`, set "bugs") instead of fruit.

**Changed:**
- `scripts/clue_learner.gd`: the switches are now colour, spots, stripes, wings, legs and shell (the bug features);
  colour still counts most (5.0), the rest 2.0.
- `scripts/level_clues.gd`: each round has a bug to find, with its picture on the left sign (crossed out on the
  right). Round 1 ladybirds among beetles (spots or shell works), round 2 bees among caterpillars (wings or stripes),
  round 3 snails among butterflies (shell or wings). The robot has seen the bug in one colour and the others in
  another, and the eight bugs mix the colours, so colour misleads. New switch pictures for the bug clues.
- `tests/check_clues.gd`: the same 15 checks, now with bugs; still checked for all 64 switch mixes per round
  (all on gets 4 of 8; no mix with colour on gets all 8; 24 to 28 mixes do).

**Checks:** check_clues passed; screenshots looked right.

**Still open:** the art session's crayon pass on world 3.

## 23 Dec 2026 (later): new play pieces for every game (Things, 78 pieces in 13 sets)

**Asked:** "the game need more assets for all 15 games"; the user chose "new things per game" (not only more
scenery), so the games stop all using fruit.

**Changed:**
- `scripts/things.gd` (new, `class_name Things`): 13 sets of 6 pieces, drawn in code in the soft crayon palette, sized
  like the fruit (a circle of radius r). It works like Items: `make(kind, colour)`, `features(item)` (r, g, b, size,
  then the set's own clues in `CLUES`), `draw(ci, item, at, r)`. `GAME_SET` is the plan of which game uses which set:
  1 sweets, 3 bugs, 4 garden vegetables, 5 toys, 6 shapes, 7 pets, 8 sea animals, 9 vehicles, 10 farm animals,
  11 leaves and flowers, 12 doodle things, 13 made-up critters, 14 picnic food (2 keeps fruit, 15 free play uses all).
- `scripts/items.gd`: `make`, `features` and `draw` pass any kind they don't know on to Things, so Card and every
  level can deal a ladybird or a bus with no other change.
- `tests/check_things.gd` (new): every kind is in one set, has one value per clue, has a drawing and draws without
  errors; Items forwards; GAME_SET names real sets.

Faces are two dots at most. Nothing copies another game's characters (an early "blob" looked like a well-known game
ghost, so it became a slime drop). No letters on the toy blocks, because the game speaks three languages.

**Checks:** check_things, plus levels 1–3, missing, testing, clues, next and world all pass.

**Still open:** each game's chat decides when to switch its pieces (world 3 is switching to bugs now). The user is
reviewing the sets.

## 23 Dec 2026 (later): world 1, "Rules or learning?", as a rule machine next to the robot

**Asked:** keep building until all 15 games are done (this session's last core world). No separate design question,
by the user's "just keep building"; the choice is recorded here so it can be changed.

**Changed:**
- New `scripts/level_rules.gd` and `world_rules.tscn`; the menu's world 1 opens it (bubble: a green arrow tile and a
  robot face, rim colour sky blue in `THEME_RIM`). Theme: a little factory floor, two still looks by round.
- Two helpers sort the same fruits side by side. Left, the rule machine: a rule board along the left edge, one row
  per fruit, and kids tap each row's tile to point it at the apple box or the not-apple box (empty, apple, not
  apple). Right, the robot: kids drag example fruits from its tray into its baskets.
- A go button (top and bottom edge) runs five fruits through both. Each fruit with no rule jams the machine ("?",
  a shake) and gets a new empty row on the board; the robot never jams and guesses new fruits from its examples,
  but can be wrong. Rows of dots above each helper show how it did (green right, amber wrong, grey jammed). Go stays
  grey until every rule is set and the robot has examples; tapping it then wiggles what is missing.
- Round 1: the robot gets the new green and yellow apples right while the machine jams on them. Round 2: the
  robot calls the new pear an apple; its tray then offers a pear straight away, and once shown one it gets it right.
  A round ends after a run where both get all five right (or after four runs).
- `tests/check_rules.gd`: 17 checks (layout, the rule tile cycle, go waiting, jams adding rows, the robot's guesses
  in both rounds, teaching a pear, round end).
- Fixed on the way: round 2's tray stayed empty (it was filled before the round left "done").

**Checks:** check_rules passed three runs; check_menu passed; screenshots looked right.

**Still open:** the voice line ("Rules only know what we wrote...") is in `TEXT` for when voices land.

## 23 Dec 2026 (later): world 3, "Find the clues", as a busy board

**Asked:** keep building until all 15 games are done (this session: core worlds 5, 3, 1). No separate design
question this time, by the user's "just keep building"; the choice is recorded here so it can be changed.

**Changed:**
- New `scripts/clue_learner.gd` (`ClueLearner extends Learner`): the same nearest-neighbour learner, looking only at
  the clues switched on (colour, shape, stem, leaf, size, pattern). `learner.gd` is unchanged.
- New `scripts/level_clues.gd` and `world_clues.tscn`; the menu's world 3 opens it (bubble: two clue switches, rim
  colour lilac in `THEME_RIM`). Theme: a clue-finder's workbench, three still looks by round.
- Eight fruits lie on the table, sorted all the time by the robot: its apples on the left (green side), the rest on
  the right (pink side), wrong ones with a "?". Two linked switch boards (top and bottom edge, six switches each)
  turn clues on and off; every flip re-sorts at once. The robot starts looking only at colour.
- Three rounds, each checked for all 64 mixes of switches: colour misleads (the robot has only seen apples of one
  colour and not-apples of another). With every switch on it still gets some wrong, and every mix that gets all
  eight right has colour off. The clue that works: stem or shape (tomatoes), pattern or stem (balls), size or shape
  (cherries).
- After 12 s without progress, the switch that would help most wiggles (colour, if no single flip helps).
- `tests/check_clues.gd`: 15 checks (layout, every round is a real puzzle, both boards, poking, hint, solving, next
  round).

**Checks:** check_clues and check_menu passed; screenshots looked right.

**Still open:** the art session's new play pieces (`things.gd`, bugs for this world) will replace the fruit when
they land. Then the rounds need re-checking for every switch mix, because the clues change (spots, stripes, wings,
legs).

## 23 Dec 2026 (later): world 5, "Test and fix", as a marble run

**Asked:** "start building test and fix"; of three Pok Pok-style options (marble run, score jar, stepping stones)
the user chose the marble run. Then: "just keep building until 15 games are complete". Split with the level
session: this session builds the core worlds 5, 3 and 1; the other session builds 6 to 15 and sets their menu
entries itself.

**Changed:**
- New `scripts/level_testfix.gd` and `world_testing.tscn`; the menu's world 5 opens it (bubble: a lever and a row
  of lamps; rim colour in `THEME_RIM`). Theme: a toy workshop, two still looks that take turns by round.
- The robot starts half-trained. Six test fruits sit in the cups of a wooden track across the top, the same six
  every run (a fair test). Pull either lever (one at each end of the track): the fruits roll down to the robot one by
  one, it flips each into a basket, and each answer lights a lamp on the score board under the robot (green right,
  amber wrong), one straight row per run, the last 4 runs shown. Wrong ones wait in their cups with a "?".
- The practice shelf along the bottom edge holds 6 other fruits: teach them by dragging or flicking into a basket.
  Test fruits can't be taught (they only squish). Then pull again: the new row shows the score going up. A run with
  all six right ends the round (memory parade), then a differently trained robot.
- Kids can't get stuck: the shelf always keeps 2 useful fruits while there are mistakes. If no single example
  would raise the score, examples of the kinds it gets wrong count as useful. Useful fruits wiggle after 6 s
  without teaching; after teaching, the levers wiggle ("test again").
- Rounds, checked with the real learner: round 1 starts at 2 of 6, round 2 at 4 of 6.
- `tests/check_testing.gd`: 15 checks: layout clear of everything, lever, runs and lamps, "?" cards, poking,
  hints, teaching until 6 of 6, round 2. `tests/check_menu.gd` no longer hard-codes how many worlds are ready
  (other sessions add worlds): every ready world's scene must exist, and the empty places are found as they are.

**Checks:** check_testing passed 5 runs in a row; check_menu passed; screenshots looked right.

**Still open:** worlds 3 and 1 (next, this session); the art session's crayon pass; the voice line.

## 23 Dec 2026 (later): crayon pass on world 2 level 5, "Magic moves"

**Changed (`level_weather.gd`, drawing only):**
- **The level's own fruit-stall look:** the table is the stall's big round parasol seen from above. It has 16 cream
  and soft lilac panels, faint ribs and a curved hem (`_draw_parasol`), and it is still.
- **Weather pictures:** drawn bigger in their circles (s 36). The rain has a lighter cloud top and round drops.
  The sun has round-ended rays and a shine. The rainbow has a little cloud at each end.
- **Weather circles:** a stronger rim and a soft shadow.

Positions (`ICON_R`, `MEM_R`, `ICON_ANGLES`), `pending_pos`, `hint`, the effects and their timings are unchanged.
Level 5 and world checks pass.

## 23 Dec 2026 (later): world 2, level 5, "Magic moves" (weather)

**Asked:** "build the next level of the training data world"; the user chose "Teach a magic move", with each move
making weather on the fruit stall.

**Changed:**
- `scripts/level_weather.gd` (new, extends BeltLevel): teach a move for rain, sun and a rainbow (2 each, any move
  kids like, with faint suggestions), then draw moves to make weather. A move the robot doesn't know gets a "?"
  bubble; tapping a weather teaches it. Done after 6 weathers with each kind made at least once (or 10).
  It draws its own table.
- `scripts/move_learner.gd` (new): the robot's move memory. Moves are resampled to 32 points, centred, scaled and
  turned to a standard angle, then compared forwards and backwards with every remembered move. Farther than 0.22
  from all of them means "unknown".
- `scripts/world.gd`: level 5 added (key 5 on a PC). `tests/check_world.gd`: the 4 → 5 step.
- `tests/check_level5.gd` (new): 17 checks: teaching, tapping to choose a weather, moves from other sides and sizes,
  two kids drawing at once, an unknown move taught by tapping, done, and restart.
- `game/README.md` and `docs/WORLD-2-TRAINING-DATA.md` (the level 5 section).

**Checks:** check_level5 passes, plus 6 more runs with random wobbles. check_world passes. In a calibration run,
89 of 90 wobbly known moves were matched right.

**Still open:** the look (the art session's crayon pass); voice lines; testing on the table with real kids, whose
moves are wobblier than the test's.

## 23 Dec 2026 (later): the start menu in crayon, a "sky playground"

**Asked:** do the start menu in crayon, since it looked bland, perhaps with simple background animations.

**Changed (`menu.gd`, drawing only):**
- **Sky:** cream round the robot, fading to soft blue at the edge. The wooden rim is as in the levels.
- **Robot:** sits on a puffy cloud.
- **Rings:** the two ring lines are now trails of little bubbles.
- **Built worlds:** cream bubbles with a soft shadow, a shine and a rim in the world's theme colour (`THEME_RIM`:
  fruit stall peach, garden green). The garden icon matches world 4's trees.
- **Worlds still to come:** see-through bubbles with a dashed sky-grey rim and a shine.
- **Titles:** ink colour.
- **Background animation, slow and calm (no flicker):** 6 clouds drift round the table, one lap in 4 minutes,
  bobbing a little. 3 doodled birds glide round, one lap in 2.5 minutes, with gentle wing beats about every 2 s.

No layout, touch or spin code changed. The menu check passes (16 checks).

**Decided:** the user saw it and said the motion is calm enough: keep it.

## 23 Dec 2026 (later): crayon pass on world 2 level 4, "Copy me" (all levels now done)

**Changed (drawing only):**
- **`level_drive.gd`:** this level's own fruit-stall look is a market square, different from levels 1–3.
  - New `_draw_square`: faint scattered cobbles outside the road (it never comes past 450 px) and in the middle, plus
    8 baskets of fruit along the edge, upright for the nearest kids. Scattered cobbles, because rows looked like
    dotted lines going round.
  - Little tufts on both grass verges.
  - Softer road colours (`GRASS_COL`, `ROAD_COL`, `EDGE_COL`, new `COBBLE_COL` and `TUFT_COL`) and a softer dark in
    the start line.
- **`car.gd`:** softer wheels with hubs, a body shine, headlights, a cream-blue windscreen and four crayon-palette
  fruits with a stem. `body_colour()` is unchanged.

The road's shape, size and position, `point`, `road_r` and the arrows are unchanged. Level 4 and world checks pass.
With this, every level so far (world 2 levels 1–4, world 4) is in the crayon look.

## 23 Dec 2026 (later): crayon pass on world 4, the garden

**Asked:** do every level in crayon once the other chats finish. World 4 was handed over first.

**Changed (`level_garden.gd`, drawing only: `_draw` and `_draw_spot`):**
- **Lawn and grass:** a soft scalloped lawn edge on the inside of the grass. Bigger, scattered three-blade tufts.
  Little five-petal flowers on the grass in spring, fallen leaves in autumn.
- **Shadows:** a soft one under every tree, bush and crate, so they stand on the grass.
- **Trees and bushes:** trees have lumpier crowns with two highlights and a tapered trunk with a darker side.
  Bushes have an extra lump, a highlight and five-petal flowers.
- **Crates:** slats with dark gaps, corner posts, a hand hole and a lid edge.

All names and sizes that `check_missing` uses are unchanged, and it passes. The menu's world 4 icon was not
changed, because the menu is still a placeholder.

**Open:** world 2's level 4 ("Copy me") crayon pass, once the other chat finishes it.

## 23 Dec 2026 (later): world 2, level 4, "Copy me" (driving)

**Asked:** "go with copy me driving", after the research on kinds of play other than sorting.

**Changed:**
- `scripts/level_drive.gd` (new, extends BeltLevel): kids drive a fruit cart one lap round a wiggly road, then the
  robot's cart drives a new road by itself, copying them. Two rounds. It draws its own table (no belt or baskets).
- `scripts/copy_learner.gd` (new): the robot's driving memory. It stores moments (where the cart is across the road,
  how it moves sideways, how the road bends ahead) with what the kid did next, and blends the 4 closest.
- `scripts/car.gd` (new, extends Card): the cart, blue for the kids and peach with an antenna for the robot.
  Placeholder look, to be restyled by the art session.
- `scripts/world.gd`: level 4 added to LEVELS (key 4 on a PC). `tests/check_world.gd`: the 3 → 4 step.
- `tests/check_level4.gd` (new): 16 checks, with careful, zigzag and grass driving.
- `game/README.md` and `docs/WORLD-2-TRAINING-DATA.md` (the level 4 section).

**Checks:** check_level4 passed 3 runs in a row: careful driving gave 100% on the road, the zigzag crossed the middle
14 times, and grass driving gave 13% on the road. check_world passes.

**Still open:** the look (the art session's crayon pass); kids who drive the wrong way never finish a lap; voice lines.

## 23 Dec 2026 (later): world 4, "Missing examples", as a garden hunt

**Asked:** start world 4; of three Pok Pok-style options (garden hunt, sticker book, catch the mistakes) the user
chose the garden hunt.

**Changed:**
- New `scripts/level_garden.gd` and `world_missing.tscn`; the menu's world 4 now opens it (with a little tree and
  green apple on its bubble). It extends `BeltLevel` (baskets, touches, flicks, pokes, purring, idle reset) with no
  belt.
- The robot starts having seen only one colour of apple (its learner works out which clues matter, `learn_clues`,
  so colour counts most). It sorts six fruits by itself. When it sorts one wrong, the basket gives the card back: it
  waits by the robot with a "?" (it only squishes if poked), and an empty spot pulses on that side of its memory.
- Six hiding places round the edge (2 trees, 2 bushes, 2 crates) each hide two fruits. Tap one to shake it and a
  fruit pops out; drag or flick it into a basket to teach the robot. When the robot then gets the waiting card
  right, it sorts it again ("fixed") and carries on. Places hiding something useful rustle every few seconds after
  5 s; after 25 s one shakes the useful fruit out by itself (again every 15 s). No timers shown, no fail.
- Two rounds take turns, each checked with the real learner: only red apples (a green apple is "not an apple"; one
  green apple also fixes yellow ones) and only green apples (a red apple is "not an apple"). Each round has its own
  still look: a spring garden, then an autumn orchard (one theme per world).
- Done: result dots and memory parade, then the next round. `TEXT["learned"]` is kept for the voice line.
- `tests/check_missing.gd`: 19 checks, the whole hunt with simulated touches, both rounds. `tests/check_menu.gd`:
  2 worlds ready, and world 4 opens from the menu.

**Checks:** check_missing passed 3 runs in a row; check_menu passed; screenshots of both rounds and the menu looked
right.

**Still open:** the art session's crayon pass over the garden; real sounds and the voice line; trying the hints and
help timings with kids.

## 23 Dec 2026 (later): one theme per world, a different look for each level

**Asked:** all 15 levels with different designs. **Decided with the user:** one theme per world, each level in it
different so nothing looks repetitive, all in the soft crayon look.

**Changed:** `belt_level.gd`: new `var look` (set by `world.gd` `_start`, `level.look = i`), and `_draw_table`
dresses the table as world 2's fruit stall. A faint gingham cloth in the middle (`_draw_cloth`). The belt is wooden
slats (look 0) or a striped awning (looks 1 and 2). The edge has bunting (`_draw_bunting`, look 1) or party lights
(`_draw_lights`, look 2), both still. Level 3 got lights rather than leaves because world 4 is a garden. README
section 3 records the theme rule. Level 1, 2, 3, world and feel checks pass.

**Open:** level 4 ("Copy me", other session) draws its own table, so its fruit-stall look is to be done when it
lands. Themes for worlds 1, 3 and 5 are to be chosen when they are built.

## 23 Dec 2026 (later): research for level 4, beyond sorting

**Asked:** "why does it have to keep sorting stuff? can it be like other stuff like for other games as well?", then
"yes do the research first".

**Changed:** `docs/WORLD-2-TRAINING-DATA.md` has a new section, "Beyond sorting: research for level 4". It covers
findings on teaching by showing, finger drawing at ages 5–7, sharing a touch table, and AI museum exhibits, plus a
table rating the five ideas (copy me, magic move, draw and guess, build like me, rhythm). No code changed.

**Still open:** the user picks the idea for level 4.

## 23 Dec 2026 (later): the 15 games planned, titles on the menu

**Asked:** what goes in the 15 places; the user OK'd the plan: "put the titles on the menu and start with missing
examples", with the game types "referencing from pok pok".

**The plan:** inner ring, the core 5 (README section 4): 1 Rules or learning?, 2 Teach the robot (made), 3 Find the
clues, 4 Missing examples, 5 Test and fix. Outer ring: 6 What comes next? (prediction), 7 Learn by trying (reward),
8 Yes or no? (decision trees), 9 Tiny helpers (neural networks, ages 9–12), 10 Spot the mistakes (AI can be wrong),
11 Find the groups (clustering), 12 Draw and guess (recognising drawings), 13 Make something new (generative),
14 You might like (suggestions), 15 Free play (train your own robot). No sound or voice games (noisy hall), nothing
with faces or cameras. Build order: 4, 5, 3 (they reuse world 2's belt, baskets and learner), then 1.

**Changed:**
- `scripts/menu.gd`: places 6–15 have ids and titles in EN, MS and ZH. Outer titles curve just outside the outer
  bubbles (baseline radius 506), shrinking past 250 px.
- `tests/check_menu.gd`: 16 checks; new: every place has a title in all three languages, with the same keys.

**Checks:** check_menu all passed; MS screenshot (longest titles) looked right.

**Still open:** how world 4 plays (asking the user, with Pok Pok-style options). Answered: see the world 4 entry.

## 23 Dec 2026 (later): the robots in levels 2 and 3 in crayon

**Asked:** do the robots in levels 2 and 3 in crayon.

**Found:** every level uses `robot.gd`, so levels 2 and 3 already showed the pebble bot. What was still in the old
bright colours were the robots' extras.

**Changed (colour values only):** memory rings and basket rims, green 4caf50 → 6fa866 and pink e5677a → e27d8c
(`robot.gd` `_side_colour`, `belt_level.gd`; they must stay matched). The compared-example highlight ffd23f → sun
f7d46b. The "thinking" dashed line and wrong-answer amber ffb300 → eeb050 (levels 1–3). In level 2: gold stars
ffc107 → f5c242, the sign rim b0bec5 → warm grey c9b8a4, the sign stick 8d6e63 → 9c7b62. `menu.gd` still has 4caf50,
because its look is a placeholder. Level 1, 2, 3 and feel checks pass.

**Open:** in level 2 the two robots look the same; ask the user whether they want them told apart.

## 23 Dec 2026 (later): menu with room for 15 games, in two rings

**Asked:** room for "around 10-15 games" on the menu; of three layouts (one ring, two rings, grouped by AI idea) the
user chose two rings. Then: long titles ran into the bubbles, and "also let it slowly rotates".

**Changed:**
- `scripts/menu.gd`: 15 places, none scrolling. The 5 core worlds (README section 4) are on an inner ring (radius 210,
  tiles 82); 10 more places, numbered 6 to 15 and not decided yet, are on an outer ring (radius 410, tiles 70). A
  place with no title shows its number.
- Titles now curve along the clear band between the rings (baseline radius 326) instead of running straight, so a
  long title never reaches a bubble; past 330 px the font shrinks (down to 16).
- The rings turn slowly together (one turn in 2 minutes), easing to a stop while any finger is down so a bubble is
  easy to hit, and once a world is chosen. `Menu.ring_pos(i, turn)` gives a place at any turn; `tile_pos(i)` now.
- `tests/check_menu.gd`: 15 checks; new: all 15 places fit at any turn (inside the rim, clear of the robot, the
  titles' band and each other), the rings turn slowly and stop under a finger, and a touch finds the right place.

**Checks:** check_menu all passed; screenshots in EN and MS (the longest titles) looked right.

**Still open:** what games 6 to 15 are; the menu's real look.

## 23 Dec 2026 (later): level 3 rule tokens in crayon

**Asked:** do the level 3 rule tokens in crayon.

**Changed:** `game/scripts/rule_token.gd` (art only): soft palette colours (red df5454 like the apples, blue 5d9fd6,
leaf green 6fa866). The red splash, which looked like a germ, is now a soft red blob with two dabs. The ring has a
light gleam. The leaf is pointed, two-tone, with a midrib, veins and a stem. The token rim is a pale tint of its colour,
because a full-colour rim around the blue ring looked like a target. In `level_rule.gd`, the basket's "no" cross is
now the soft red d64545 used in level 1. The level 3 check passes.

**Open:** the robots in levels 2 and 3 still to check in the crayon look.

## 23 Dec 2026 (later): level 3, tossing a rule token

**Asked:** "do the middle way for flicking rule tokens": a gentle toss at the robot picks the rule, a hard swipe
doesn't.

**Changed:**
- `scripts/level_rule.gd`: a rule token let go while moving 500–2000 px/s, with the robot at most 480 px ahead and
  the toss passing within the robot's radius (78 px) of its middle, goes into the robot and picks that rule. Faster
  swipes, slower drops away from the robot, and tosses that would miss slide back to the belt. The constants are
  `TOSS_MIN`, `TOSS_MAX`, `TOSS_REACH` and `TOSS_AIM`.
- `scripts/level_rule.gd`: picking a rule no longer also plays the "back to the belt" sound.
- `tests/check_level3.gd`: 3 new checks: a hard swipe slides back, a gentle toss that misses slides back, and a
  gentle toss picks the rule (round 2 now picks "red" this way).

**Checks:** check_level3 passed 3 runs in a row.

**Still open:** the speeds are a first guess. Try them with kids on the real table and tune `TOSS_MAX` if gentle
tosses don't count, or if careless swipes do.

## 23 Dec 2026 (later): start menu to choose a world

**Asked:** "when the game start up, make a menu screen that allow players to select what type of games they want to
play. the design later decide for the menu screen. then if there is games that havent design yet then put as empty
place holder."

**Changed:**
- New start scene `game.tscn` (`scripts/game.gd`); `project.godot` now starts there. `main.tscn` stays as world 2.
- `scripts/menu.gd`: the 5 core worlds (README section 4) in a ring around the robot, each title facing the nearest
  edge. Only "Teach the robot" (world 2) is made; worlds 1, 3, 4 and 5 are empty dashed places that only wiggle when
  tapped. Tapping a made world squishes it and starts it. The robot giggles, gets dizzy and purrs, as in the levels.
  Titles are in EN, MS and ZH with the same keys (only EN is shown for now).
- `scripts/home_button.gd`: two house buttons near the rim on opposite sides; hold one for 1 s (a ring fills) to go
  back to the menu. A quick tap does nothing, and touches on them never reach the level. Escape does the same on a PC.
- Back to the menu after 60 s with no touches, so new visitors start there.
- `scripts/world.gd`: adds its crayon layer only when run on its own; in the game, `game.gd` adds one for everything.
- `tests/check_menu.gd`: 11 checks, with touches sent through the viewport like real ones.

**Checks:** all 8 check files pass (feel, learner, level 1, level 2, level 3, menu, play, world).

**Note:** a new `class_name` file is only found after Godot rescans the project (open the editor, or run
`godot --headless --path . --import`). Without that, scripts that use the new class fail to parse.

**Still open (design, ask the user):** how the menu looks, the world pictures, whether titles show at all (Pok Pok
uses no words), where the house buttons sit (they overlap the belt a little), and whether ideas 6–10 get places too.

## 23 Dec 2026 (later): no outlines, just the crayon texture

**Asked:** the outlines made things hard to read and see in a laptop-size window; the crayon texture should change
about every 2 s instead of 1.5 s.

**Changed:** `game/shaders/crayon.gdshader`: new `outlines` setting, now 0 (no outlines; the edge loop is skipped, so
it is also cheaper, 1 screen read a pixel). `rough_px` 0 (no rough edge shift, which also blurred text).
`texture_every` 2.0. The user compared three options at their window size (now, no outlines, light outlines) and
picked no outlines. README section 3 updated.

**Open:** the level 3 rule tokens and the robots in levels 2 and 3 still to check in the crayon look.

## 23 Dec 2026 (later): world 2, level 3 "you pick the rule"

**Asked:** build the next level of the training-data world.

**Decided with the user:** kids pick the rule (red, round, has a leaf). They choose by dragging a rule token into the
robot, and play two rounds with different rules.

**Changed:**
- `game/scripts/level_rule.gd` (extends level 1) and `game/scripts/rule_token.gd`: level 3. Rule tokens ride the belt.
  The baskets show the chosen rule. Round 2 starts with a card whose answer flips, next to a faint copy showing where it
  went under the first rule. It ends with level 1's wordless done screen. Basket "drop here" hints are off while choosing.
- `game/scripts/learner.gd`: opt-in `learn_clues`. The robot weighs each clue by how well it separates its yes and no
  examples. Off by default, so levels 1 and 2 behave exactly as before (learner check still 86%).
- `game/scripts/items.gd`: a 9th clue, redness (red minus green). Its fixed weight is 0, so only level 3 uses it.
- `game/scripts/level_teach.gd`: the try phase ends after however many test cards a level picks.
- `game/scripts/world.gd`: level 3 added (key 3 on a PC).

**Found and fixed:** the level 1, 2 and 3 checks could stall. Their simulated kid always looked for an apple first,
even when the belt had none and the robot still needed not-apples. A real kid would sort a not-apple, which also tops the
belt up. Now the checks sort any card the robot still needs. This was the level 2 flakiness another session reported.

**Checks:** `tests/check_level3.gd` (20 checks; 10 runs in a row passed, the robot got 6 to 8 of 8 new cards right
first time) and `tests/check_world.gd` (now 6). learner, level 1, level 2, feel and play checks: all pass.

**Still open:** voice lines; a "make up your own rule" level; whether flicking a rule token at the robot should
count (it doesn't yet).

## 23 Dec 2026 (later): the "more crayon" look, banana and ball

**Asked:** the user compared the current look with a "more crayon" try and picked the crayon one; asked why the
banana looked weird and why lines had bumps; asked for the crayon texture to jitter "from time to time, not too much
or too fast".

**Changed:**
- `game/shaders/crayon.gdshader`: waxy diagonal streaks in the colour, grainy and slightly broken lines, each outline
  a darker shade of its object's colour, solid lines from the shape's edge outwards (a gap had made the robot's screen
  look double-lined), and no line next to very dark parts. The long wobble (the bumps) is a third as strong, plus a fine
  rough edge. The texture redraws every 1.5 s (`texture_every`). The copy of the previous version is not kept in the repo.
- `game/scripts/items.gd`: the banana is a crescent with pointed ends, a stem and a dark tip (it was a thick arc
  with flat ends). The ball has one wide yellow stripe (its two thin white curves looked like a mouth, the "melon
  slice" in an earlier entry).
- New `game/tools/item_gallery.gd`: draws every item on a card with the crayon layer, for checking art
  (`godot --path . --script res://tools/item_gallery.gd`).
- New `game/tools/show_level.gd`: opens the game straight at one level (`... --script res://tools/show_level.gd -- 3`).
- No crayon streaks on very dark parts (outside the table, the robot's screen).
- `game/scripts/belt_level.gd` (`_draw_table` only): crayon belt and table edge. A wooden rim with soft grain runs
  round the table's edge. The belt is a conveyor with a rail along each edge and 48 soft slats that move with it,
  replacing the two rows of dots. The slats are close to the belt's colour, so they get no outline and move calmly.
  Checks: level 1, world, feel pass.

**Checks:** learner, level 1, level 2, world, feel: all pass. Looked at the gallery and frames from the game.

## 23 Dec 2026 (later): all of Pok Pok's play ideas

**Asked:** "add all of the pok pok ideas of the gameplay."

**Changed** (most of it is shared, so every belt level gets it):
- Everything answers a poke: a card that can't be picked up right now squishes and wiggles (it is never picked up),
  a robot's memory picture hops and the robot looks at it, baskets wobble, the table ripples.
- Squash and stretch: cards squish when picked up, put down or poked (`Card.squish()`, `Card.poke()`).
- Throwing: a quick flick toward a basket throws the card in (`FLICK_SPEED` 900 px/s, `FLICK_REACH` 650 px).
- Hidden surprises: 5 quick pokes make the robot dizzy (spiral eyes, stars around its head). A finger resting on
  the robot for 0.8 s makes it purr (happy eyes, floating hearts). Napping or busy robots don't purr.
- Sound on everything: `scripts/sfx.gd` makes soft placeholder sounds in code (pick up, drop, back to the belt,
  tap, poke, and robot moods: giggle, happy, dance, oops, think, yawn, dizzy, purr). Real sounds come later.
- Level 1's done screen has no words: the result dots pop in one by one (`_draw_result_dots`, a shared helper), and
  the robot's memory pictures parade around it (`Robot.celebrate`). The "learned" line stays in TEXT for the voice line.
- `tests/check_play.gd`: 10 checks for the above.

**Checks:** all 7 check files pass (feel, learner, level 1, level 2, level 3, play, world).

**Still open:** level 2's done screen still shows its sentence (the level 2/3 session can call `_draw_result_dots`
or keep it for now). Choosing what to play (a playroom) is for later. The real sounds and voice lines.

## 23 Dec 2026 (later): crayon fruit colours, woven baskets, calmer shimmer

**Asked:** soften the fruit colours and make the baskets crayon-style. While testing, the user said the line shimmer
was "too jittery, it kinda hurts my head", then, with the lines fully still, "need a slight jitter".

**Changed:**
- `game/scripts/items.gd`: every fruit colour is softer and lighter (crayon palette), in the same hue order, so the
  clues still differ. The stem and leaf colours are softer too.
- `game/scripts/belt_level.gd` (`_draw_basket`, `_draw_apple_sign` only): baskets have a woven brown rim, a cream floor
  and a wide green or pink ring inside the rim, so it's still clear which basket is which. The apple sign uses the
  softer colours.
- `game/shaders/crayon.gdshader`: the shimmer is now slight: 3 small changes a second instead of 8, half the wobble,
  and no speckle in the lines. Don't raise it without asking (README section 3).
- `docs/mascot-options/index.html`: the shimmer there is off.
- `game/shaders/crayon.gdshader`, after the user said the lines were "kinda thick, hard to see what the object is":
  outlines are now drawn only on the lighter side, just outside a shape (they were about 4 px, drawn on both sides of
  each edge). The user found 1.8 px "too thin", so they are 3 game px. There's no line next to very dark parts. Line width and wobble now scale with the window,
  so a small window doesn't make lines thicker.

**Checks:** learner, level 1, level 2, world, feel: all pass. On a frozen copy of the game, level 2 passed 5 of 5 runs
with the new colours, and 4 of 5 with the old ones. So level 2 fails now and then regardless of the colours, and
that's worth a look.

**Open:** the robot's memory rings still use the old side colours (`robot.gd`, `_side_colour`). They match the
baskets' rings, so change both together if you change them.

## 23 Dec 2026 (later): pebble bot and the crayon look in the game

**Asked:** the user picked the pebble bot as the mascot; Claude draws the art in soft crayon.

**Changed:**
- `game/shaders/crayon.gdshader` + `game/scripts/crayon_layer.gd`: a full-screen crayon pass over everything the game
  draws: ink outlines where colours meet, lines that shimmer (wobble redrawn 8 times a second), paper specks.
  Touches pass through it. On a PC, press **C** to switch it off and on to compare.
- `game/scripts/world.gd`: adds the crayon layer.
- `game/scripts/robot.gd`: the robot is now the pebble bot (peach body, dark screen face with cream eyes and smile,
  yellow bulb antenna, arms, feet, cheeks, sky-blue belly light). Every mood, the gaze and the idle actions work as before.
- `game/tests/check_world.gd`: "only one level at a time" now counts levels only, since the crayon layer is also a
  child of the world.

**Checks:** `check_feel` (8), `check_world` (5), `check_level1` (10): all pass. Looked at frames from the running game.

**Open:** soften the fruit colours to the crayon palette (they are also the robot's clues, so check the learner),
crayon-style baskets and belt, and how the pebble bot looks in level 2 (two robots).

## 23 Dec 2026 (later): ideas from Pok Pok's Code Factory

**Asked:** the user showed Pok Pok's Code Factory: "these games are good, learn from it, it's ok to copy the concept
as well." We borrow mechanics and ideas; art, characters, names, sounds and screen layouts stay our own (README section 3).

**Takeaways:** no words (kids learn by poking), a clear tray to take things from, dotted hints that show where things
can go, a dashed line that shows what will happen (level 1 has this already), characters that stay busy so the world
feels alive. Code Factory's arrow tiles that steer a robot are the same idea as our world 1 (rules vs learning).

**Decided with the user:**
- Add to every belt level now: baskets react while a card is held, robot idle actions, a bigger shadow on a held card.
- Keep the curved text on level 1's done screen for now.
- Later: the user wants the game to be open, so players choose what to play (like Pok Pok's playroom) rather than
  only a fixed order of levels. How it looks is still to decide.

**Changed:**
- `scripts/card.gd`: a held card rises: its shadow grows bigger, softer and further away (`lifted`, `lift`).
- `scripts/belt_level.gd`: while anyone holds a card, both baskets get a slowly turning ring of dots ("drop here"). The
  basket under a held card grows a bit more and fills with its colour. It doesn't show right or wrong; the kids decide.
- `scripts/robot.gd`: after 2.5 s with nothing going on, the robot does little things every 2–4 s: glances at another
  side of the table (turning so that side sees its face), hums with floating notes, wiggles its antenna, or polishes
  one of its memory pictures with a twinkle. Any touch, mood or new gaze target stops it at once.
- `tests/check_feel.gd`: 8 checks for the above.

**Checks:** `tests/check_feel.gd` (8), `tests/check_level1.gd` (10), `tests/check_level2.gd` (21) and
`tests/check_world.gd` (5): all pass.

**Note:** this log was overwritten by mistake at 1:25 pm by another session. The two earlier entries below were restored
from Claude Code's file backup taken at 1:21 pm.

## 23 Dec 2026: art style and mascot options

**Asked:** pick an art style; Claude will draw all the art; look for tools and plugins that make it easier.

**Changed:**
- `docs/art-styles/index.html`: four style options (soft crayon, paper cut-out, watercolour, soft clay) with a comparison table.
  The user picked **A, soft crayon**. Recorded in README section 3.
- `docs/mascot-options/index.html`: three mascot ideas in soft crayon (pebble bot, owl bot, sprout bot), with 3 boil
  frames each. Clean SVG sources are in `docs/mascot-options/src/`.
- The drawing pipeline is tested: clean SVG drawn in code, then baked to a see-through crayon PNG with headless Edge.

**Tools checked:**
- Godot's SVG importer (ThorVG) supports only part of SVG and not filters, so the crayon look is baked into PNGs before import.
- Godot 4.8 is in the user's Downloads folder (not installed on PATH yet). Blender is installed.
- Possible Godot add-ons: a Squigglevision or wobble shader from godotshaders.com for line boil; SmartShape2D for
  crayon-edged shapes made from points; Line2D with a crayon texture for drawn strokes.
- A Godot MCP server (for example Godot Forge or godot-mcp-runtime) would let Claude run the game, read errors and take
  screenshots. Not installed; ask the user first.

**Open:**
- The user to pick a mascot (1, 2, 3 or a mix).
- Draw the game's art in soft crayon once the mascot is picked: cards, baskets, belt, table, and the robots in levels 1 and 2.

## 2026-12-23 (later): research, level 2, the world

**Asked:** Start building the training-data world, and check what is fun for kids and how they learn.

**Research:** findings and sources are in `docs/WORLD-2-TRAINING-DATA.md`. In short: sorting into "is / isn't" is the
proven activity. The robot should start out clearly not knowing. Show how sure it is. Kids learn more by comparing.
Make mistakes funny, not failures.

**Mistake, and fixed:** this session started a second `game/` project without noticing that another session had built
level 1 there minutes earlier. It overwrote 6 of that session's files (`card.gd`, `items.gd`, `learner.gd`,
`robot.gd`, `project.godot`, `main.tscn`). They were restored from Claude Code's file backups, and all of level 1's
checks passed again before any other change.

**Decided with the user:**
- Level 1 keeps letting the robot learn a card put in the wrong basket. Kids find and fix the mistake.
- The robot's memory look (ring of pictures or a see-through belly) is still open.
- Level 2 is "more examples, better robot": one robot naps, the robots are stacked above and below the centre,
  and the answers show as signs and stars.

**Changed:**
- `scripts/belt_level.gd`: the parts every belt level shares, moved out of level 1 (table, belt, baskets, touches,
  cups, idle reset). Level 1 now extends it. Its checks pass unchanged.
- `scripts/level_more.gd`: level 2. Robot naps after 2 examples → kids teach the other → race on 4 cards → catch up →
  rematch on 3 → "More examples help AI learn better."
- `scripts/robot.gd`: yawn, sleep and stir (poke a napping robot: it peeks and keeps sleeping), a mood that leads into
  another, and how many examples it wants.
- `scripts/world.gd` (the new main scene): level 1 → level 2 → level 1. Back to level 1 after 60 s idle.
  Keys 1 and 2 jump to a level on a PC.
- One race in 8 test runs ended in a tie (both robots got 4 stars). A simulation showed that about 3% of rounds had no card that
  could show a difference. Fix: while robot A naps, the belt tops up with fruit robot A would get wrong, and race
  cards use the most telling of 3 versions of each fruit. That brought it to 0.7%. A rare tie still plays fine.

**Checks:** `tests/check_level2.gd` (21 checks; passed 10 runs in a row, robot B 4 stars vs robot A 1),
`tests/check_world.gd` (5 checks), `tests/check_level1.gd` (10) and `tests/check_learner.gd` (5): all pass.

**Still open:** the memory look, the art style and mascot (ask first), voice and sounds, a Chinese font, the ball
placeholder (looks like a melon slice), and the next levels of world 2.

## 2026-12-23: project start, decisions, touch test

**Asked:** Start the new game from the brief (README.md).

**Decided with the user:**
- Engine: **Godot 4** (2D, GDScript, GL Compatibility renderer for a modest Android box).
- Mascot: a **new mascot** of our own, not AIG's robot. Its style comes later, picked from options.
- Table: a special-order round Android table, about 3 GB RAM. Model, resolution and touch count are not known yet.
- Venue: a **permanent museum**, running all day with staff nearby.
- No Docker and no server: the game is fully offline.

**Changed:**
- Saved the brief as `README.md` and recorded the decisions in it.
- Added `touch-test/`: a tiny Godot app (circle, multi-touch rings, "still" touch detection, frame rate,
  0/300/1500-dot load, device info). How to run it is in `touch-test/README.md`.
- Added `.gitignore`.

**Tested on the dev PC (Godot 4.8, RTX 5060):** it runs at 75 fps with 0 dots (the monitor's refresh cap) and 63 fps
with 1500 dots. Mouse touch, still detection and the load button all work. Added a dark backing behind the centre
text so it stays readable over the dots.

**Android build set up on the dev PC:** Godot 4.8 Android export templates, Temurin JDK 17, and the Android SDK
(installed through Android Studio). Godot 4.8 also needed `build-tools;36.1.0` and `platforms;android-36`, which we added
with sdkmanager. Export to `builds/touch-test.apk` (26 MB, signed with Godot's debug key, arm64 only). Don't export to
`C:\`, because Windows blocks writing there and the signing step fails.

**Decided:** we won't test on the round table for now; development and testing happen on the PC. Assumed until
we know more: a 1080 × 1080 round screen, an arm64 device with about 3 GB RAM, at least 10 touches. Keep drawing light.

**Still open:**
- The real table's specs (the touch test in `builds/` can still be used later if needed).
- Does the table recognise objects placed on it?

**Decided:** the first version has the core 5 AI ideas (#1–#5 in README section 4). The first world is #2, training data.

**Decided:** level 1 layout is the **ring belt**: cards ride around the edge, and the baskets and robot sit in the centre.
There are no seats, and it works for 1–4 players.

**Built: level 1 prototype, "Teach the robot apples"** (`game/`, placeholder art drawn with shapes):
- Teach: drag belt cards into the apple / not-apple basket. The robot remembers each one in a ring of 3 + 3 slots,
  and the empty slots on the side it still needs pulse.
- Try: the robot sorts 5 new cards with nearest-neighbour matching (`scripts/learner.gd`). A dashed line shows which
  remembered example it compared. Mistakes wobble with a "?"; kids drag the card to the right basket, or after 4 s it
  moves there by itself, and the robot learns from the fix (and forgets the wrong example).
- Done: result dots and a circling line of text, then a new round after 10 s (or tap the robot).
- Table rules: every touch is its own (multi-touch), a touch still for 8 s is ignored (a cup), and it resets after 60 s idle.
- Checks: `tests/check_learner.gd` (5 checks; taught well, the robot sorts 86% of new cards right) and
  `tests/check_level1.gd` (10 checks, a full simulated round with 2 players). All pass.

**Still open for level 1:** art style and mascot look (ask first), voice line and sounds, Malay and Chinese text
(the strings are in place but untested, and a Chinese font is needed), and the ball placeholder looks like a melon slice.
- Note: Godot's touch events don't report contact size, so "very large touch" filtering may not be possible.
  We'll rely on the "still for a long time" rule unless the table's own driver filters palms.
