# Development log

Newest first. Each entry: what was asked, what changed, what is still open.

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

**Still open:** how world 4 plays (asking the user, with Pok Pok-style options).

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
