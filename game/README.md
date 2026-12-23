# The game (Godot 4.8)

Open `project.godot` in Godot and press **F5**. The mouse acts as one touch.
The game starts at the **menu**: tap a world to play it. Made so far: "Teach the robot" (world 2, training data)
and "Missing examples" (world 4, the garden hunt). The 5 core worlds sit on the inner ring and 10 more places on the
outer ring (15 in all, no scrolling); the ones not made yet are empty places that only wiggle. The rings turn slowly
and stop while a finger is down. In a world, **hold** a house button near the rim for 1 s to go
back to the menu (Escape on a PC). After 60 s with no touches, the game goes back to the menu by itself.
World 2 plays level 1, then 2, then 3, then back to level 1. On a PC, press **1**, **2** or **3** to jump straight to
a level. To open world 2 without the menu, run `main.tscn`.

## Files
- `game.tscn`, `scripts/game.gd`: the start scene: the menu, then the chosen world, and back to the menu.
- `scripts/menu.gd`: the menu (placeholder look). The worlds and which ones are made are listed in `Menu.WORLDS`:
  to add a world, give its entry a scene (and a title in `TEXT`, or it shows its number). The first
  `INNER_COUNT` entries go on the inner ring, the rest on the outer ring.
- `scripts/home_button.gd`: the two hold-to-go-home house buttons shown during a world.
- `scripts/world.gd` (`main.tscn`): world 2. Runs its levels in order, and goes back to level 1 after 60 s with no touches.
- `scripts/belt_level.gd`: what every belt level shares: the table, the card belt, the baskets, multi-touch
  dragging, cups and elbows (touches that never move), and the idle reset.
- `scripts/level_shop.gd`: world 2, level 1, "The fruit shop": animal customers ask for fruit (a picture bubble);
  kids hand it over, and the robot watches every fruit that changes hands; then it serves apple customers itself,
  and a "no thanks" teaches it. No baskets (the sorting version is in `../archive/world2-sorting-levels/`).
- `scripts/level_shop_more.gd`: world 2, level 2, "More examples, better robot": two shop helpers; one naps while
  kids teach the other, then they race to serve customers (stars).
- `scripts/level_shop_rule.gd`: world 2, level 3, "You pick the rule": drop a rule token (red, round, has a leaf)
  on the robot and customers ask for that; teach, then the robot serves, twice. `scripts/rule_token.gd` is the token.
  `scripts/rule_token.gd` is the rule token (red, round, has a leaf).
- `scripts/level_drive.gd`: world 2, level 4, "Copy me": kids drive a fruit cart round a road, then the robot
  drives a new road copying how they drove (twice). `scripts/car.gd` is the cart; `scripts/copy_learner.gd` is the
  robot's driving memory. No belt or baskets: it draws its own table.
- `scripts/level_weather.gd`: world 2, level 5, "Magic moves": kids teach a move for rain, sun and a rainbow (2
  each), then draw moves to make weather; a move the robot doesn't know gets a "?" and kids teach it.
  `scripts/move_learner.gd` is the robot's move memory (shape matching that works from every side of the table).
- `scripts/level_garden.gd` (`world_missing.tscn`): world 4, "Missing examples", as a robot gardener: the robot
  waters the six plants it knows as the round's vegetable; the one colour it was never shown goes dry. Kids shake
  trees, bushes and crates for the missing example and show it to the robot, which then waters the dry plants.
  Two rounds that take turns (only white mushrooms / only purple corn), each with its own look.
- `scripts/level_testfix.gd` (`world_testing.tscn`): world 5, "Test and fix", as dress for the weather: pull a lever
  and the robot dresses five test dolls (the same five weather days every time) from what it remembers; kids
  dress their own doll for sun, rain or snow to show it more, test again, and watch the rows of lamps go green
  (round 1: never shown snow; round 2: never shown snow boots). The clothes, doll and weather pictures are in
  `scripts/clothes.gd`.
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
  - `scripts/game_free.gd` (`world_free.tscn`): game 15, "Free play", a sandbox with no goal: things from four games
    to put anywhere; the robot loops alike things that lie together, live, and copies a reaction (dance, nap, spin,
    keep still) taught to one thing onto the things that look like it (nearest neighbour).
- `scripts/learner.gd`: the robot's learning (nearest neighbour over picture clues).
- `scripts/items.gd`: the picture items, their clues, and placeholder art.
- `scripts/robot.gd`, `scripts/card.gd`: the robot and the cards.
- `scripts/sfx.gd`: placeholder sounds made in code (`Sfx.play("pop")`); swap them for recordings later.

## Checks
Run only the check for what you changed (from this folder):

```
godot --headless --path . --script res://tests/check_learner.gd
godot --headless --path . --script res://tests/check_shop.gd
godot --headless --path . --script res://tests/check_shop_more.gd
godot --headless --path . --script res://tests/check_shop_rule.gd
godot --headless --path . --script res://tests/check_level4.gd
godot --headless --path . --script res://tests/check_level5.gd
godot --headless --path . --script res://tests/check_world.gd
godot --headless --path . --script res://tests/check_feel.gd
godot --headless --path . --script res://tests/check_play.gd
godot --headless --path . --script res://tests/check_menu.gd
godot --headless --path . --script res://tests/check_missing.gd
godot --headless --path . --script res://tests/check_testing.gd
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
godot --headless --path . --script res://tests/check_suggest.gd
godot --headless --path . --script res://tests/check_free.gd
godot --headless --path . --script res://tests/check_turn.gd
```

Each prints `ok` / `FAIL` per check and exits with code 1 if any fail.
