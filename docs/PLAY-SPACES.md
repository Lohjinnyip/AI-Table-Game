# Play spaces

Since 30 Dec 2026 every world is a play space, like Pok Pok, instead of levels to finish.

The user's words, after a grown-up tester didn't understand the levels but liked the sandbox: "make all 14 world like
sandbox but with tasks that is like up for the user to figureout with a little guide ... pok pok its mostly all like
sandbox but they can just play around without finishing the task". From the user's booth test: kids don't read at all,
and they go to whatever looks most fun. Their picks were:

- the robot's tasks are a picture in its thought bubble, "simple as a picture book";
- a done task makes "the world grow and new things happening in the world", not a next level.

The first play space was world 2, Fruit shop (`scripts/level_shop_play.gd`, check `tests/check_shop_play.gd`). Read it
as the worked example. Toy room (world 15, `game_free.gd`) was already one.

## What a play space is

1. **Open play from the first second.** Everything is out and every touch does something: a piece hops, squishes,
   rolls, makes a sound. There's no screen to read, no "start", no fail, no timer, and nothing that must be done.
2. **The world's AI idea happens through play.** Kids teach the robot just by playing (examples, rules, clues,
   feedback). The robot then uses what it learned, on its own, where kids can see it and check it. When it's wrong,
   kids fix it and it learns. Each world keeps its own AI idea (menu.gd WORLDS) and its own theme.
3. **Wishes.** The robot's thought cloud (`WishCloud`, the same look in every world) shows a picture of something it
   wishes for: a thing to learn, a job to try, a thing to make. Its dots fill as it gets there. Kids may follow it or
   ignore it. A wish is never something only kids can finish by reading.
4. **The world grows.** When a wish comes true: a short dance, the robot's lesson line, then the world grows. It gets a
   new look or place and, for the first 2 or 3 wishes, something new to play with (a toy, a tool, a new corner). Then
   comes the next wish, different from the last (new things to learn, new mixes). It keeps growing and varying until
   the table is idle for 10 minutes, which restarts it.
5. **A little guide.** The tutorial hand (BeltLevel `_tutorial_move`) shows the first step once, as the space opens.
   After that it hints only when nobody has made progress for about 20 s and the table is quiet.
6. **Never stuck.** Whatever kids do, play goes on and the current wish can still come true: what a wish needs is
   always there or keeps coming, and a robot that is wrong learns from it. Each play space has a check that plays many
   wishes in a row by machine and fails if one stalls, with 1 to 4 players.

## How one is built

- File: `game/scripts/play_<id>.gd` (id from menu.gd WORLDS). game.gd opens it with `.new()` instead of the world's
  scene when the file exists. Extend the world's existing level script (`extends "res://scripts/game_next.gd"` and so
  on) and reuse its pieces, learner, drawing and checks' ideas. Don't edit the old level scripts: the levels stay as
  they are until the user says otherwise (other sessions work on them).
- Check: `game/tests/check_play_<id>.gd`. Run it headless; it must pass with 1, 2, 3 and 4 players.
- Words: the robot's lines go in the play script itself. Call `TalkLines.add("play_<id>", {...})` (and
  `TalkLines.add_names` for new names) before `talk_pictures`. Give 3 wordings of each part in EN, MS ("kamu", never
  "anda") and ZH, at most about 7 words each, in a calm "Now I know" tone that never orders kids about. The intro
  ("I'm an AI...") is BeltLevel's and comes by itself.
- Team jar: call `Team.star()` when a wish comes true.

## Rules every play space keeps (README and the user's standing rules)

- No missed frames during play on the table: every picture (stamps, cards, memories, wish clouds for each dot count)
  is made as the space opens or grows (`early_pics`, `early_cards`). A wish coming true counts as a stage change, so
  that is when the next wish's pictures are made.
- No jittery motion. Smooth glides, gentle sways and pops are fine; at most a slight shimmer (about 3 a second).
- Use the existing pieces only (12 kinds per theme, 19 fruit). Vary which are picked and their looks (colour or size
  of the same kind), but add no new kinds.
- Normal case, never ALL CAPS. Nothing to scroll.
- 1 to 4 players (Players): everything works at every seat, upright for the kid it faces.
- Scratch files stay out of `game/`.
