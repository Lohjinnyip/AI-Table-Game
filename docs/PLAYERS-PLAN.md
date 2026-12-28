# Plan: 1 to 4 players (24 Dec 2026)

**Asked:** "plan the seats with the other chats, meaning each time the user want to play a game, it will pop up
asking how many players. then the game will adjust to how much players is there"

**The user chose:**
- **Seats spread evenly.** The kid who taps the number is player 1, and the others are spaced evenly round the table.
- **Own slice each.** With more players, each kid gets their own pile in the slice in front of them, and everyone
  teaches the one robot in the middle.

## How it plays

1. A kid taps a game on the start menu.
2. A pop-up asks **how many players**. It has round buttons showing 1, 2, 3 and 4 little crayon kids, with a small
   number on each. These are pictures, not words. There is no "up" on the table, so the set of four buttons appears
   **once near each edge**, each set facing its own edge. The middle shows four kids round a little table. It fades
   in slowly, the tapped button swells a little, and nothing flashes. (Built: `scripts/player_picker.gd`.)
3. The point the kid tapped becomes **seat 1**. The other seats are spread evenly round the table:

   | Players | Seats (angles from seat 1) |
   |---------|----------------------------|
   | 1 | 0 |
   | 2 | 0, 180° (opposite) |
   | 3 | 0, 120°, 240° |
   | 4 | 0, 90°, 180°, 270° |

4. The game starts, laid out for that many players.
   - **1 player:** the whole table is theirs, and the game turns to face their seat.
   - **2 players:** each kid gets the half in front of them.
   - **3 or 4 players:** each kid gets the slice in front of them.
   - The robot always stays shared in the middle, and every player's prompts face their own edge.
5. The question comes back **every time** a game is chosen. It also comes back after the 10-minute idle reset.
   Turning the game by hand (a rim hold) still works and turns the seats with it.

## Shared pieces (built once, used by every game)

- `scripts/players.gd`, class `Players` (data only, no drawing):
  - `count` (1 to 4) and `seats`, the seat angles.
  - `setup(count, tap_angle)`.
  - `seat_of(pos)`, the nearest seat.
  - `slice(i)`, the start and end angles of player i's slice.
  - `facing(i)`, the angle that makes player i's things upright.
  - `spots(n, i)`: n places spread across player i's slice, for dealing piles.
- `scripts/player_picker.gd` is the pop-up.
  - It emits `picked(count, tap_angle)`.
  - Any words are in en, ms and zh, and the Malay uses "kamu".
- `game.gd` shows the picker after `menu.chosen`, calls `Players.setup`, then opens the world.
- `belt_level.gd` gets a hook, `_players_ready()`. Every game reads `Players` when a round starts (in
  `restart` or `_start_level`).

## Each game (owner adapts it; first ideas, owners decide)

| # | Game | Owner | First idea for 2 to 4 players |
|---|------|-------|-------------------------------|
| 1 | Two cooks | README | Each kid gets their own pantry shelf section; both cooks stay shared. 3 or 4 kids: the same shelf at every seat (3 bins each with 3, 2 with 4), the shared kitchen on one round counter in the middle |
| 2 | Fruit shop, levels 1–5 | Godot | The fruit stays on the shared belt, and each seat gets its own customer spot (1 to 4); in level 2's race, robot A serves odd seats and robot B even seats. Level 4 (drive): one cart passed slice to slice like a relay, each kid driving their part of the lap. Level 5 (weather): already open to any finger; at most a hint in each slice |
| 3 | Find the clues | art | Bugs are dealt into each slice; clue stones stay in the middle |
| 4 | Robot gardener | Godot | The 6 hiding spots are dealt by slice |
| 5 | Dress for the weather | Godot | Each kid gets a few shelf slots in their slice. Open: one shared doll, or one doll per seat (with its own weather buttons) feeding the one robot memory |
| 6 | What comes next | art | Each kid gets their own pile of shapes to load wagons |
| 7 | Learn by trying | art | Each kid gets a puddle and treat helper spot in their slice |
| 8 | Yes or no | art | Each kid gets their own sea animals; the question stones are shared |
| 9 | Tiny helpers | art | The parade is shared, and each kid gets their own helper switches |
| 10 | Pet show | art | Each slice gets its own pets to check |
| 11 | Draw loops | README | Plants are spread over the slices; everyone draws loops |
| 12 | Draw and guess | art | Each kid gets their own trace or draw pad |
| 13 | Critter hatchery | art | Each kid gets their own shelf section and their own wish |
| 14 | Picnic | art | It already has 4 mats: use 1 to 4 of them, one per seat |
| 15 | Toy room (sand tray) | README | Each kid gets their own things to start with in their slice, their own buried things there, and the same tray at their seat (bucket, rake, spade, smoother, watering can, car, ball), clear of the house buttons; anyone can draw anywhere in the sand |

**Rules for every game**
- Upright for the owner's edge.
- No reaching across: each kid's pile sits in their own slice.
- The level can still be won with any player count.
- Pieces dealt per player stay within what the robot can tell apart (see the random checks).
- Kids never scroll.

## Turning the game, and which frame the seats are in (decided 24 Dec)

- **The picker turns the game so seat 1 is at the bottom.** `Players.turn` = tap angle − 90°, snapped to a whole quarter turn (changed 24 Dec at the user's ask: every game sits square on the table), so seat 1 is the side nearest the tap. The wiring passes it to
  `BeltLevel.shared_turn`, so inside every level seat 1 is always at PI / 2 (the bottom). The others sit at fixed
  places from there: 180° for 2 players, ±120° for 3, ±90° and 180° for 4. Every level lays out for those few seat
  sets, and 1 player looks exactly as it does today. `Players.table_seat(i)` gives where a seat really is on the table.
- **A rim hold turns the game only with 1 player** (the user: "yes that is ok"). With 2 or more, `Players.can_turn()`
  is false, and belt_level's rim-hold turn does nothing. Belts that turn by a hold on the belt itself are not affected.

## Order

1. **Done 24 Dec (art session):** `players.gd`, `player_picker.gd` and `tests/check_players.gd` (31 checks pass).
   These are new files only, because other sessions are working in belt_level.gd and most game files.
2. **After the tutorial hand (README) and the world 2 and game 5 random work (Godot) are done:** the README session
   wires the picker into `game.gd` and the hook into `belt_level.gd`. **Done 24 Dec** (`game.gd`; the rim-hold turn
   checks `Players.can_turn()`; games read `Players` when a round starts, so no separate hook was needed).
3. **Each owner adapts their games.** Each game's checks also play with 1, 2, 3 and 4 players and check that every
   player gets pieces in their own slice, facing them, and that the level can still be won. **Games 1, 11 and 15
   done 24 Dec** (README session; see the dev log): check_rules_players, check_groups_players, check_free_players.
4. **Test on the real table** with 4 kids. That includes how many touches it tracks: 8 or more are needed.
