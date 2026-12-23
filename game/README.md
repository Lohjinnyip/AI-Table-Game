# The game (Godot 4.8)

Open `project.godot` in Godot and press **F5**. The mouse acts as one touch.
The game starts at the **menu**: tap a world to play it. Only "Teach the robot" (world 2, training data) is made so
far. The 5 core worlds sit on the inner ring and 10 more places on the outer ring (15 in all, no scrolling); the
ones not made yet are empty places that only wiggle. The rings turn slowly and stop while a finger is down. In a world, **hold** a house button near the rim for 1 s to go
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
- `scripts/level_teach.gd`: world 2, level 1, "Teach the robot apples" (teach → try → done).
- `scripts/level_more.gd`: world 2, level 2, "More examples, better robot" (one robot naps → race → catch up → rematch).
- `scripts/level_rule.gd`: world 2, level 3, "You pick the rule" (drag a rule into the robot → teach → try, twice).
  `scripts/rule_token.gd` is the rule token (red, round, has a leaf).
- `scripts/learner.gd`: the robot's learning (nearest neighbour over picture clues).
- `scripts/items.gd`: the picture items, their clues, and placeholder art.
- `scripts/robot.gd`, `scripts/card.gd`: the robot and the cards.
- `scripts/sfx.gd`: placeholder sounds made in code (`Sfx.play("pop")`); swap them for recordings later.

## Checks
Run only the check for what you changed (from this folder):

```
godot --headless --path . --script res://tests/check_learner.gd
godot --headless --path . --script res://tests/check_level1.gd
godot --headless --path . --script res://tests/check_level2.gd
godot --headless --path . --script res://tests/check_level3.gd
godot --headless --path . --script res://tests/check_world.gd
godot --headless --path . --script res://tests/check_feel.gd
godot --headless --path . --script res://tests/check_play.gd
godot --headless --path . --script res://tests/check_menu.gd
```

Each prints `ok` / `FAIL` per check and exits with code 1 if any fail.
