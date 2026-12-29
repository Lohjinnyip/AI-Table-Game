# The game (Godot 4.8)

Open `project.godot` in Godot and press **F5**. The mouse acts as one touch.
The game starts at the **menu**: tap a world to play it. Made so far: "Teach the robot" (world 2, training data)
and "Missing examples" (world 4, the garden hunt). The 5 core worlds sit on the inner ring and 10 more places on the
outer ring (15 in all, no scrolling); the ones not made yet are empty places that only wiggle. The rings turn slowly
and stop while a finger is down. In a world, **hold** a house button near the rim for 1 s to go
back to the menu (Escape on a PC). After 10 minutes with no touches, the game goes back to the menu by itself.
**Top stage:** after a game's last level comes one harder stage (stage 4; in world 2, stage 6), played again and again
with fresh picks until the house button or 10 minutes with no touches. Games 6–14 mark it with `top` in
`play_level.gd` (level_no stays at the last level; `stage_no()` gives 4); games 3, 4 and 5 with `top` on the level;
game 1 with round 4 in `LEVELS`; world 2 with `hard` (world.gd, level_weather.gd). Game 15 (sandbox) has none.
The pauses after a win are half what they were. `tests/check_top.gd` checks every top stage is harder.
**How to play:** level 1 of each world is a guided round. The soft ghost hand shows each step of one round, and a
kid does it (the hand never does a step itself). "How to play" shows at every seat for a few seconds as the first
step shows, then not again. Kids' touches always count. Steps are guided in different ways:
- while the level is teaching (until `_guide_taught()`, usually after the robot's first turn), the hand shows the
  next step as soon as the table has been quiet for a second;
- after that the kids work things out, and the hand only hints after 10 s without a goal.

Where the answer is the puzzle (Rock pool's stone, Busy road's wire, the gardener's vegetable), the teaching step
shows how, not which. No guided round on levels 2 and 3 or the top stage. `BeltLevel` runs it (`GUIDE_QUIET`,
`_update_tutorial`); a level gives the next step (`_tutorial_move()`, including taps on bells and levers; `"taps": n`
for a tap shown n times), when the hand may show (`_hand_ready()`), which level it is (`_demo_level()`) and when it
has taught everything (`_guide_taught()`). The words are `scripts/how_to_play.gd`; off in headless runs
(`BeltLevel.demos`). `tests/check_guide.gd` checks it in every game with 1 and 4 players.
World 2 plays levels 1 to 5, then stage 6 (harder magic moves) again and again. On a PC, press **1** to **6** to jump
straight to a level. To open world 2 without the menu, run `main.tscn`.

## Files
- `game.tscn`, `scripts/game.gd`: the start scene: the menu, then the chosen world, and back to the menu.
- `scripts/menu.gd`: the menu (placeholder look). The worlds and which ones are made are listed in `Menu.WORLDS`:
  to add a world, give its entry a scene (and a title in `TEXT`, or it shows its number). The first
  `INNER_COUNT` entries go on the inner ring, the rest on the outer ring.
- `scripts/pixel_screen.gd`, `shaders/pixel.gdshader`: the pixel look (28 Dec 2026). Everything is drawn into a
  view one pixel per art pixel (640 x 640 on the table) that uses the game's own 1080 coordinates, then shown on the
  whole screen with each art pixel 2 x 2 screen pixels and colours brightened a little (saturation 1.15). This
  replaced drawing at full size and picking art pixels from it (`pixel_pick`, removed 29 Dec 2026): 37 fps on the
  table at best, against 57 now. `PixelScreen.top` is a layer over it at the screen's full size: the menu's world
  names are drawn there, so they stay smooth (`shaders/menu_titles.gdshader` cuts holes for the gear buttons and
  the open settings panel, and fades them under veils). Touches and keys are passed into the view (`game.gd`).
  With it on, the crayon look is off. On a PC, P switches it off and on. In a window that isn't a whole number of
  screen pixels per art pixel (most PC windows), pixel borders blend over one screen pixel so every pixel looks the
  same size.
- `scripts/pixel_art.gd`, `shaders/pixel_art.gdshader`: real pixel art, built pixel by pixel at the table's art size
  from simple shapes (ellipses, boxes, polygons, arcs, lines; hard edges, soft coloured outlines, round shading lit
  from the top left, a shine), kept as textures. A layer made with `PixelArt.layer` draws them on the same art-pixel
  grid as the screen; turned, the picture is enlarged with Scale2x twice first (the RotSprite idea), so its outline
  stays clean. The pebble bot uses it in the pixel look (`Robot._draw_pixel_body`, its own layer under the glowing
  face). The same material with `texels = 2` is put on any canvas item that draws a pixel stamp (`Stamp.draw_xf`,
  `draw_parts`), so moving and turning pieces jump whole art pixels instead of rippling; on such an item it only
  touches stamp textures (sizes 2 more than a multiple of 4: pixel pages are 1026 square), and plain shapes and
  letters draw as normal. Stamps and pixel Baked pictures (`PixelArt.material(3)`) are drawn another way: the
  shape's edge is found under each art pixel from how much each texel is covered (linear filtering), and the
  outline and flat shadows are added on the screen's grid, so turning lines stay clean steps at any angle. No local
  arrays in these shaders (they spill to slow memory on the table's Mali GPU).
- `shaders/pixel_stamp.gdshader` (used by `scripts/stamp.gd`): with the pixel look on, every stamp (pieces, cards,
  critters, vehicles...) is made as pixel art: painted at 2 x 2 texels per art pixel, then each 2 x 2 turned into
  one art pixel that keeps small dark details, each colour patch shaded round, lit from the top left; alpha is how
  much of each texel the shape covers, and the outline (a light rim on pale things like cards) is drawn on the
  screen by `pixel_art.gdshader`. Big stamps (turning belts, shelves, mats) too. Not converted:
  the How to play pill (words) and soft glows (`Stamp.PIXEL_PLAIN`). A `Baked` with `pixel_art = true` (the menu's
  turning bubbles) is converted the same way (one texel per art pixel) and shown on the art-pixel grid; the menu's
  titles are a second, plain Baked in `PixelScreen.top`, left smooth so they stay easy to read. A Baked's texture is
  made at its own view's real resolution (the stage: art pixels).
- `scripts/mascot_pixels.gd`: the 14 game mascots as pixel art in the pebble bot's style (same shapes and colours
  as `mascots.gd`), built already shrunk by each design's FIT while the level opens; arms turn on their own while
  they swing, blinking bulbs are small pictures of their own.
- `scripts/home_button.gd`: the two hold-to-go-home house buttons shown during a world.
- `scripts/team.gd`: team play between tables on the same network: a shared star jar (off switch: `Team.ENABLED`).
- `scripts/settings_button.gd`: the two gear buttons on the menu's rim. A tap opens a panel to pick the language
  (English, Bahasa Melayu, 中文); `Menu.lang` keeps it. Chinese letters come from the system's font, added once as a
  fallback in `Menu.add_chinese_font()` (no font file in the project).
- `scripts/world.gd` (`main.tscn`): world 2. Runs its levels in order, and goes back to level 1 after 60 s with no touches.
- `scripts/belt_level.gd`: what every belt level shares: the table, the card belt, the baskets, multi-touch
  dragging, cups and elbows (touches that never move), the idle reset, and the tutorial hand's guided round ("How to play").
  `early_pics()` / `early_cards()` + `make_early_pics()`: pictures a level will show during play, made as it opens
  (a stamp made during play is a missed frame on the table). Cards show their piece plain (`Items.look`), so one
  picture serves every card of a kind.
- `scripts/tutorial_hand.gd`: the soft ghost hand: its repeating show (level 1's guided round and hints), and
  `play()`, a move done for real with touches the level answers like a finger's (used by the checks).
- `scripts/how_to_play.gd`: the "How to play" words on the rim at every seat as the guided round starts.
- `scripts/level_shop.gd`: world 2, level 1, "The fruit shop": animal customers ask for fruit (a picture bubble);
  kids hand it over, and the robot watches every fruit that changes hands; then it serves apple customers itself,
  and a "no thanks" teaches it. No baskets (the sorting version is in `../archive/world2-sorting-levels/`).
  Before anything is taught, the robot has a first go (it guesses wrong); that customer comes back first when it
  serves, and the win's thought shows both (`first_go`). With 2 to 4 players each memory shows the colour of the kid
  who taught it (`Players.COLOURS`, `Learner.add`'s seat); after a wrong serve the memory it chose by glows and it
  says "It looked like this one!" (`_show_why`, `Robot.why`). These parts are used by levels 2 and 3 too, except the
  first go.
- `scripts/seat_marks.gd`: each kid's colour on the table's rim at their seat (2 to 4 players), to match the dots on
  the memories they taught. On the rim so it works in any world; a level adds one.
- `scripts/level_shop_more.gd`: world 2, level 2, "More examples, better robot": two shop helpers; one naps while
  kids teach the other, then they race to serve customers (stars).
- `scripts/level_shop_rule.gd`: world 2, level 3, "You pick the rule": drop a rule token (red, round, has a leaf)
  on the robot and customers ask for that; teach, then the robot serves, twice. `scripts/rule_token.gd` is the token.
- `scripts/level_drive.gd`: world 2, level 4, "Copy me": kids drive a fruit cart round a road, then the robot
  drives a new road copying how they drove (three rounds: easy, medium, hard). `scripts/car.gd` is the cart; `scripts/copy_learner.gd` is the
  robot's driving memory. No belt or baskets: it draws its own table.
- `scripts/level_weather.gd`: world 2, level 5, "Magic moves": kids teach moves for the weather (2
  each), then draw moves to make weather; a move the robot doesn't know gets a "?" and kids teach it. Three rounds:
  2 weathers, then 3, then 4 (rain, sun, a rainbow, snow), the robot keeping what it learned.
  `scripts/move_learner.gd` is the robot's move memory (shape matching that works from every side of the table: it compares both where the points are and which way the finger heads, so a move never taught gets a "?").
- Team play with 2 to 4 players: when a goal is split into one part per kid, the round only goes on once every
  kid's part is in, shown by a small steady light at each seat (`Players.draw_part_lights`). Fruit shop: every kid's
  customer served while teaching (each teaching stretch). Magic moves: every kid has made a weather from their side
  in each round. Dress-up: every kid has dressed their own doll before the robot tests again. Copy me's one lap
  already passes every kid, and the garden's missing colour is one shared find, so those stay as they are.
- Every world goes easy, medium, hard, then easy again; only a finished round moves on, so a table left alone (or
  new visitors) starts easy. In world 2 each new kind of game starts easy: the shop's levels 1–3 climb, and copy me
  and magic moves each climb through their own three rounds.
- World 2 is new every run and harder level by level. The shop's fruit (`make_stock`, tried out with the real
  learner first) is clearly unlike apples in level 1, more apple-like in level 2's race, and level 3's round 2 tests
  the look-alikes. The roads in level 4 are new each run (`make_roads`), wigglier each round. In level 5 the weather
  pictures' places, their suggested moves and the teaching order change. `fixed = true` plays the old hand-picked
  set-ups (the plain checks use it); the `_random` checks cover the random ones.
- `scripts/level_garden.gd` (`world_missing.tscn`): world 4, "Missing examples", as a robot gardener: the robot
  waters the six plants it knows as the round's vegetable; the one colour it was never shown goes dry. Kids shake
  trees, bushes and crates for the missing example and show it to the robot, which then waters the dry plants.
  Three rounds, easy, medium, hard (1, 2, then 3 colours it never saw; only white mushrooms / only purple corn /
  only green peppers when fixed), each with its own look. A vegetable let go on the open table stays there (still
  its hiding place's one out), so kids can relay it through the middle; let go by its hiding place, it goes back.
- `scripts/level_testfix.gd` (`world_testing.tscn`): world 5, "Test and fix", as dress for the weather: pull a lever
  and the robot dresses five test dolls (five weather days that stay the same all round: a fair test) from what it
  remembers; kids dress their own doll for sun, rain or snow to show it more, test again, and watch the rows of
  lamps go green. Each run is new: round 1, a whole weather it was never shown (three places wrong on its dolls);
  round 2, harder, one piece it was never shown (one place wrong); round 3, hard, two pieces of two weathers.
  `fixed = true` plays the hand-picked rounds (never shown snow, then snow boots, then the sun hat and wellies). The clothes, doll and weather pictures are in
  `scripts/clothes.gd`. With 2 to 4 players ("same corner each", "a doll for each kid"): the five windows sit in a
  ring round the robot, and every kid has the same corner at their seat, upright for them (CORNER_*): three clothes
  nearer the middle, then three weather buttons, their own doll and their lever at their edge, and a part light.
  Every doll teaches the same robot. After the first test, a lever only starts a test once every kid has dressed
  their doll since the last one (their light is lit). No rug or wooden shelves with 2 to 4 players. A piece let go
  on the open table stays there for anyone to carry on (at most 6, kept off the robot, levers, buttons, lights and
  windows; its shelf place fills again); let go by the shelf, it goes back. Speed: every picture it shows during
  play is made while it opens and kept (`_level_pics`); the dolls are layers (body, each piece, the marks of their
  feeling), so a few pictures show every outfit. Add a new picture there, or it is made during play (a stutter).
  `scripts/rest_spot.gd` works out where a thing let go comes to rest (pushed just clear of the tap spots).
- `scripts/level_clues.gd` (`world_clues.tscn`): world 3, "Find the clues": switch clues on and off and watch the
  robot re-sort eight bugs (the bug pieces in `things.gd`); colour misleads, so the right clue has to be found.
  `scripts/clue_learner.gd` is the robot that only looks at the clues switched on.
- `scripts/level_rules.gd` (`world_rules.tscn`): world 1, "Rules or learning?", as two cooks: the rule cook follows a
  recipe card the kids build from ingredient steps and stops at an ingredient the pantry doesn't have; the learning
  cook watches the kids make sandwiches and makes new ones in that style, even with new ingredients.
- Outer ring, games 6–10 (rules, how each learns and its look: `docs/GAMES-6-15.md`). Each is a scene of its own and
  extends `scripts/play_level.gd` (the robot, three levels in order, a dance between levels, the end);
  `scripts/piece.gd` is a card drawn by a function.
  - `scripts/game_next.gd` (`world_next.tscn`): game 6, "What comes next?": fill a toy train's pattern; the robot
    predicts the next wagon (`scripts/next_learner.gd`, counting what came after what).
  - `scripts/game_trying.gd` (`world_trying.tscn`): game 7, "Learn by trying": a robot pup finds a treat on a grid by
    trying and getting a reward (Q-learning), then round puddles (kids can move them), then again when the treat
    moves.
  - `scripts/game_questions.gd` (`world_questions.tscn`): game 8, "Yes or no?": question stones on forks send sea
    animals to their pools (a decision tree); in level 3 the robot chooses its own questions.
  - `scripts/game_helpers.gd` (`world_helpers.tscn`): game 9, "Tiny helpers": wire clue lamps to helpers that vote
    road, sky or sea for each vehicle (a one-layer neural network); in level 3 it learns its own wires.
  - `scripts/game_mistakes.gd` (`world_mistakes.tscn`): game 10, "Spot the mistakes": find the robot's wrong tags in a
    pet parade, fix the wrong photo in its memory that caused them, then answer when it asks.
- Outer ring, games 11–15 (same base, `scripts/play_level.gd`; rules and looks in `docs/GAMES-6-15.md`):
  - `scripts/game_groups.gd` (`world_groups.tscn`): game 11, "Find the groups", as draw loops: kids draw loops round
    plants that go together, then the robot draws its own loops on a messy field (`scripts/group_learner.gd`,
    k-means), by colour or by shape. Other plants every run.
  - `scripts/game_draw.gd` (`world_draw.tscn`): game 12, "Draw and guess": trace outlines on paper pads to teach the
    robot, then it guesses kids' drawings (`scripts/doodle_learner.gd`, a small picture grid and nearest match).
  - `scripts/game_make.gd` (`world_make.tscn`): game 13, "Make something new": put two critters on the plates and an
    egg hatches a new mix of them (generative); make the critters wished for (`scripts/critter_card.gd`: hats).
  - `scripts/game_suggest.gd` (`world_suggest.tscn`): game 14, "You might like": picnic mats; the robot suggests food
    from what is on a mat, then from friends who like the same, then steers away from a "no".
  - `scripts/game_free.gd` (`world_free.tscn`): game 15, "Toy room", a sand tray with no goal (28 Dec 2026): a finger
    draws grooves that stay; every kid's tray holds a bucket (castles), rake, spade (holes and heaps), smoother,
    watering can (wet sand; water runs downhill and fills holes and grooves, then soaks away), car (drives along
    grooves) and ball (rolls down slopes); things lie buried and come up when the sand is rubbed. Everything has its
    own sound (scratch, crunch, pat-pat, pour, splash, putt-putt ...). The
    robot loops alike things that lie together, live, and copies a reaction (dance, nap, spin, keep still) taught to
    one thing onto the things that look like it (nearest neighbour). The sand is a small height map (and a second
    one for wetness and water) shaded by `shaders/sand.gdshader`.
- `scripts/learner.gd`: the robot's learning (nearest neighbour over picture clues).
- `scripts/items.gd`: the picture items, their clues, and placeholder art.
- `scripts/robot.gd`, `scripts/card.gd`: the robot and the cards.
- `scripts/sfx.gd`: placeholder sounds made in code (`Sfx.play("pop")`), once per app run: soft tones, and shaped
  noise for the sand tray (sand, water); swap them for recordings later.
- `tools/` (left out of the app): `install_on_table.ps1` builds a release APK and installs it on the table (old copy
  uninstalled first, home icon put back); `speed_check.ps1` measures smoothness on the table with `speed_probe.gd`
  (see the project README, section 10, step 12); `table_common.ps1` and `home_icon.sh` are shared by both;
  `show_level.gd` and `item_gallery.gd` are art checks.

## Checks
Run only the check for what you changed (from this folder):

```
godot --headless --path . --script res://tests/check_learner.gd
godot --headless --path . --script res://tests/check_shop.gd
godot --headless --path . --script res://tests/check_shop_more.gd
godot --headless --path . --script res://tests/check_shop_rule.gd
godot --headless --path . --script res://tests/check_shop_random.gd
godot --headless --path . --script res://tests/check_shop_players.gd
godot --headless --path . --script res://tests/check_shop_teach.gd
godot --headless --path . --script res://tests/check_level4.gd
godot --headless --path . --script res://tests/check_level5.gd
godot --headless --path . --script res://tests/check_drive_random.gd
godot --headless --path . --script res://tests/check_weather_random.gd
godot --headless --path . --script res://tests/check_drive_players.gd
godot --headless --path . --script res://tests/check_weather_players.gd
godot --headless --path . --script res://tests/check_world.gd
godot --headless --path . --script res://tests/check_feel.gd
godot --headless --path . --script res://tests/check_play.gd
godot --headless --path . --script res://tests/check_menu.gd
godot --headless --path . --script res://tests/check_language.gd
godot --headless --path . --script res://tests/check_top.gd
godot --headless --path . --script res://tests/check_guide.gd
godot --headless --path . --script res://tests/check_missing.gd
godot --headless --path . --script res://tests/check_missing_random.gd
godot --headless --path . --script res://tests/check_missing_players.gd
godot --headless --path . --script res://tests/check_testing.gd
godot --headless --path . --script res://tests/check_testing_random.gd
godot --headless --path . --script res://tests/check_testing_players.gd
godot --headless --path . --script res://tests/check_rest.gd
godot --headless --path . --script res://tests/check_clues.gd
godot --headless --path . --script res://tests/check_rules.gd
godot --headless --path . --script res://tests/check_next.gd
godot --headless --path . --script res://tests/check_trying.gd
godot --headless --path . --script res://tests/check_questions.gd
godot --headless --path . --script res://tests/check_helpers.gd
godot --headless --path . --script res://tests/check_mistakes.gd
godot --headless --path . --script res://tests/check_groups.gd
godot --headless --path . --script res://tests/check_draw.gd
godot --headless --path . --script res://tests/check_make.gd
godot --headless --path . --script res://tests/check_make_toys.gd
godot --headless --path . --script res://tests/check_suggest.gd
godot --headless --path . --script res://tests/check_free.gd
godot --headless --path . --script res://tests/check_turn.gd
godot --headless --path . --script res://tests/check_toys.gd
godot --headless --path . --script res://tests/check_team_play.gd
```

Each prints `ok` / `FAIL` per check and exits with code 1 if any fail.
