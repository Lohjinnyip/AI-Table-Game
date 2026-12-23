# Development log

Newest first. Each entry: what was asked, what changed, what is still open.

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
