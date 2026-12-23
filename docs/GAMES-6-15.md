# Games 6–15: the outer ring

The user asked (23 Dec 2026) to "keep going until all 15 games and all their levels" are built. The split between
sessions: the core worlds 1, 3 and 5 are built by the menu session; this file covers games 6–15.
The user chose "pick the looks, list them for review", so every look below is a first choice to review.

Every game:
- has **3 levels** played in order, a short dance between levels, and level dots on both sides of the robot;
- is one script `game/scripts/game_<id>.gd` (extends `play_level.gd`, which extends `belt_level.gd`), one scene
  `game/world_<id>.tscn` (opened from the menu) and one check `game/tests/check_<id>.gd`;
- needs no reading, works from every side of the round table, and lets several kids play at once;
- has real learning: the robot's memory is a small, honest version of the AI idea (no faking);
- keeps every motion calm (no fast flicker);
- has a voice line in EN, MS and ZH (`TEXT`, same keys) for later.

## Game 6: What comes next? (prediction)
*"The robot guesses what comes next from what it has seen."*

- **Level 1, you guess:** the wagons show a pattern (star, moon, star, moon, ...). The next empty wagon glows
  with a "?". Kids drop the shape that comes next; a wrong shape bounces back. Three fills per pattern, then the
  next pattern: AB, AAB, ABC.
- **Level 2, the robot guesses:** the wagons start empty and kids load them any way they like. Before each wagon,
  the robot shows its guess in a bubble, or a "?" when it has seen nothing like it. A right guess puts a star on the
  wagon. Repeat a pattern and it gets better; in the check, ABC repeated gave 6 stars out of 10, all at the end.
- **Level 3, the robot continues:** as kids load the train, the robot's guesses for every empty wagon show faintly.
  Tap the glowing engine and the robot finishes the train itself, like autocomplete. It can only continue the
  pattern once it has seen it go round.
- **How it learns** (`next_learner.gd`): it counts what came after the last two things and after the last one thing,
  and guesses the most common, using the longest context it has seen.
- **Pieces:** the shapes set in `things.gd` (star, moon, heart in levels 1–2; circle, square, triangle in level 3).
  It used fruit at first; changed to shapes so fruit stays world 2's.
- **Look (to review):** a little countryside railway (the art session's crayon pass), a different season each
  level: grass and things growing by the rim, a gravel bed, rounded sleepers, a rounded engine with soft puffs,
  rounded wagons. The shape cards wait on a paved platform ring inside the track, which turns slowly the other way
  so every side gets every shape. Menu rim: red.

## Game 7: Learn by trying (reward)
*"The robot learns by trying, and a treat tells it when it did well."*

- **Level 1:** a little robot pup on a start mat, a treat on the far side of a playroom rug (kids can drag the treat
  to any tile). Nobody shows the pup the way. It wanders at first, preferring tiles it hasn't tried, and once it
  finds the treat its next tries get shorter. Tiles glow where it expects a treat soon, and small arrows show the
  way it would go. In the check it learned in 6–10 tries.
- **Level 2:** three puddles block the way. Stepping in one is a splash ("not that way"), and the pup learns to go
  round. Kids can drag the puddles to other tiles.
- **Level 3:** once the pup knows the way, the treat rolls to a new tile. The pup first runs to the old place out of
  habit, then learns the new way.
- A level is won when the pup reaches the treat by a short way (at most 2 steps more than the shortest) twice in a
  row, or after 20 tries so nobody waits too long.
- **How it learns:** real Q-learning on a 7 × 7 grid. A treat is +1, a puddle is -1, and each step costs a little.
  After each try the pup "thinks back" over its trip from the end, so one treat teaches every step that led to it.
- **Watching:** kids mostly watch here, so this game waits 3 minutes with no touch (not 1) before starting fresh.
- **Look (to review):** a playroom rug of soft peach and cream tiles; a blue start mat; a round biscuit for the
  treat; blue puddles; the pup is a small peach robot like the big one. Glowing tiles are sun yellow, arrows are tan.
  Menu rim: sun yellow. No Things set is used (the pup isn't a pet: the README says AI is not alive).

## Game 8: Yes or no? (decision trees)
*"The robot asks yes-or-no questions to decide."*

- **Level 1:** sea animals swim out of a cave at the top, past the robot, along water channels to two little pools,
  one wanting fish and one wanting crabs. The robot's fork needs a question: kids drag one of five question stones
  onto it ("has fins?", "has legs?", "has claws?", "has stripes?", "has points?", shown as pictures). A yes goes
  along the channel with a tick, a no along the one with a cross. "Has claws?" sends the animals to the wrong pools
  (a "?" shows); "has fins?" or "has stripes?" works.
- **Level 2:** two forks and three pools (starfish, crab, fish): two questions, e.g. "points?" then "claws?".
- **Level 3, the robot asks:** kids drag one of each animal (fish, crab, octopus, starfish) into the pool they want
  it in. The robot tries every question and keeps the one that splits their examples best (flipping the tick if
  needed), then the animals swim. If no question fits the kids' choice (fish and crab together, for example), some
  go wrong and the robot waits until the kids move an animal.
- **How it learns:** a real (tiny) decision-tree learner: for each fork it counts how many examples each question
  sends the right way and picks the best. Clues come from the sea set in `things.gd` (yes if a clue is 0.75 or more).
- **Look (to review):** a rock pool: pale aqua water, a sandy edge, a few still bubbles, a grey cave at the top,
  lighter water channels, rock-ringed pools, cream question pebbles with coloured pictures (blue fin, lilac legs,
  red claw, orange stripes, yellow star), a green tick and a pink cross on each branch. Menu rim: sea blue-green.

## Game 9: Tiny helpers (neural networks, ages 9–12)
*"Many tiny helpers each vote, and together they decide."*

- **Level 1:** a vehicle pulls into a little station under the robot, and five clue lamps light up for it: wheels,
  wings, sail, water, big. Wires run from every lamp down to a tiny helper (the sky helper). Each wire has a knob
  just above the helper; tapping the knob changes the wire: none, thin green (one vote for), thick green (two),
  red (one vote against), none. A helper with one vote or more lights up, smiles, and the vehicle drives to its
  home. Wire "big" and the bus flies too ("?"); wire "wings" and only the plane does. A whole parade (plane, bus,
  boat, bike) going the right way wins.
- **Level 2:** three helpers: road, sky, sea. Every vehicle (bus, plane, boat, bike, tractor, train) needs exactly
  one helper lit. Wiring "big" to road makes the plane light two helpers, so it can't choose; wheels → road,
  wings → sky, water (or sail) → sea works. Red "against" wires are there for kids who wire it a harder way.
- **Level 3, the robot wires itself:** the wires start empty. The robot shows each vehicle; when it sends one the
  wrong way (or no helper lights), it waits and the vehicle wobbles gently, and kids drag the vehicle to its right
  home. Then every helper that was wrong moves its wires one step (a glow shows which wires changed). It is done
  when a whole parade goes right in a row: usually after about 4 corrections.
- **How it learns:** a real perceptron (one layer of tiny neurons, weights −1 to 2, threshold 1): wrong "no" adds a
  vote on each lit lamp's wire, wrong "yes" takes one away. Lamps come from the vehicles set in `things.gd` (a clue
  of 0.5 or more lights its lamp, so the plane's small wheels don't).
- **Look (to review):** a pale grey station floor with a grey road and cream dashes round the edge; cream lamps that
  turn sun yellow when lit (picture clues: two wheels, a blue wing, a sail, blue waves, a grey box for big); thin
  dashed grey wires when empty, green thin or thick, pink-red against; each knob also shows its vote as one dot,
  two dots or a minus, not only colour; cream round helpers with a little face that smiles when lit; homes below:
  a grey road disc, a pale blue sky with a cloud, a blue-green sea with waves. The layout faces one side of the
  table (like game 8). Menu rim: bus yellow.

## Game 10: Spot the mistakes (AI can be wrong; people are in charge)
*"Robots make mistakes. People check, and people are in charge."*

- **Level 1:** a pet show. Eight pets walk slowly round the table in a parade, and the robot in the middle has hung
  a picture tag on each one: its guess. Three tags are wrong (a cat tagged as a dog, ...). Kids tap a pet (or its
  tag) to check it: a wrong tag makes the robot say oops and fix it (a green ring stays), a right one gets a tick
  that fades. Three little stars by the robot fill as mistakes are found; find all three.
- **Level 2, why it went wrong:** the robot's memory photos sit round it, each with its own label tag. It tags each
  pet by the most alike photo, and one photo is labelled wrong (a cat photo labelled bunny), so every cat in the
  parade gets a bunny tag. Tapping a wrong pet marks it with a "!" and draws a dashed line to the photo the robot
  used, and that photo's label glows. Tapping a photo's label changes it (dog, cat, bunny, goldfish, bird, turtle,
  ...). Fix the photo to "cat" and every cat is tagged right: level won. Changing a good photo breaks other tags, and
  kids can change it back.
- **Level 3, the robot asks:** it only has photos of a dog, a cat and a bunny. A pet that isn't like any of them
  (goldfish, bird, turtle) gets a yellow "?" tag, and the parade waits. Tapping a pet opens six picture choices
  along the ring; the kids' answer becomes a new photo in its memory, so the next goldfish gets the right tag by
  itself. A wrong answer is believed too (both goldfish become cats) until a kid corrects it (the newest photo wins).
  Done when every pet is tagged right.
- **How it learns:** nearest neighbour over the pets' clues in `things.gd` (fur, feathers, fins, shell, long ears);
  in level 3 it asks when even the closest photo is far off (distance over 0.6).
- **Look (to review):** a warm cream pet-show floor with a sandy parade ring and faint paw prints; pets on cream
  round cards; tags are smaller round luggage tags (pale tan with a string hole) with a picture of the guess, or a
  sun-yellow "?" disc; memory photos are small cream discs round the robot, each joined to a tiny label tag; a pink
  "!" and pink dashed line for a spotted mistake, a green ring for a fixed one, a green tick for a right one.
  Menu rim: rose pink.

## Game 11: Find the groups (clustering), as draw loops
*"Nobody told the robot the names. It found the groups by itself!"*
Built by the menu session (games 11–15); rebuilt 23 Dec 2026 as "draw loops" (the user's pick: less sorting). Files:
`scripts/game_groups.gd`, `scripts/group_learner.gd`, `world_groups.tscn`, `tests/check_groups.gd`. Pieces: the
plants set. Every run picks other plants (and level 3 other colours); each level is harder than the one before.

- **Level 1, draw loops:** nine plants (three kinds, picked at random) lie about the lawn. Kids draw a loop with a
  finger round things that go together; plants can be dragged about too. A loop round all of one kind, and nothing
  else, stays and its plants bloom; a loop round a mix (or round nothing) fades away, and so does an open line. A
  loop that comes to hold a mix (a plant moved in) fades too. Every kind in its own loop: done.
- **Level 2, the robot draws loops:** a messy field with one kind more (four kinds, twelve plants). Round the robot
  lie stones with 2, 3 and 4 dots (on both sides). Tap one and the robot gathers the plants into that many loops by
  itself, step by step. Too few loops mix kinds (it looks puzzled); four gives every kind its own loop: done.
- **Level 3, loops by what?:** two flowers (only kinds whose "flower" clue is 1, so no pink leaves) in two colours,
  from pairs easy to tell apart (never yellow with orange, pink with purple). Tap the colour sign or the shape sign
  and the robot loops them by that. Both ways are right; done once both have been tried.
- **How it learns** (`group_learner.gd`, unchanged): real k-means. Seeds start on the things most unlike each other;
  each thing joins the seed it looks most like; seeds move to the middle of their groups; repeat until nothing moves.
  It only looks at the features it is given (level 3's signs pick colour or shape).
- **Look (to review):** a garden lawn (morning green, midday yellow-green, evening lilac by level) with grass tufts
  and a low hedge round the edge. Kids' loops are crayon lines in five soft colours; the robot's loops are soft,
  slightly uneven rings (fixed, never flickering). Stones are round pebbles with dots; level 3's signs are round
  plates (three paint dots; a plant outline). Menu bubble: a hand-drawn loop round two daisies, a leaf outside.
- **Check:** 27 checks, all passed, seeded (layout; an open line; a loop round a mix fades; a loop round one kind
  blooms and the others don't; a plant moved in makes it fade; level 1 done; 2 loops mix, 4 loops each one kind
  with its plants inside; flowers only and two colours; by colour, by shape; the end; a replay picks other plants;
  restart).

## Game 12: Draw and guess (recognising drawings)
*"The robot learned what things look like from our drawings!"*
Built by the menu session. Files: `scripts/game_draw.gd`, `scripts/doodle_learner.gd`, `world_draw.tscn`,
`tests/check_draw.gd`. Pieces: the doodles set (house, tree, kite, umbrella, cup) as the pictures to draw.

- **Four paper pads,** one per side of the table, each upright for the kid at that edge. Kids draw with a finger;
  several can draw at once, one per pad.
- **Level 1, trace:** each pad shows a dotted outline (house, tree, kite). Trace it and, after a short pause, it
  comes alive in colour; the robot keeps that drawing as an example. A trace has to follow the outline (a scribble
  over it doesn't count), and a big scribble wipes the page. Done once the robot has seen all three.
- **Level 2, the robot guesses:** each pad shows a little picture to draw. Draw it, lift your finger, and after a
  moment the robot shows its guess in a bubble (green ring: right; amber: wrong). Right or wrong, it keeps the
  drawing with its real name, so it gets better. Three right: done.
- **Level 3, something new:** draw an umbrella and a cup, which the robot has never seen. Its first guess is
  something it knows (it can only guess what it has learned), but it keeps that drawing, and next time it is right.
  Done once both are recognised.
- **How it learns** (`doodle_learner.gd`): nearest neighbour on pictures. Each drawing is fitted into a square and
  squeezed into an 8 x 8 grid of marks, softened a little; the guess is the remembered drawing whose grid is most
  alike. Probe: with one traced example of each, 150 of 150 messy free drawings were recognised.
- **Look (to review):** an art table: a plain cloth (sky blue, peach, lilac by level), four cream paper pads with
  a soft shadow and three crayons (red, blue, yellow) lying beside each, lines in dark crayon, dotted outlines in
  light brown. Menu rim: sky blue; bubble: a paper with a crayon house and a red crayon.
- **Check:** 16 checks, passed in 3 runs with random drawings (layout; tracing, scribbles, two at once; guesses;
  something new; the end; restart).

## Game 13: Make something new (generative)
*"The robot made new critters, but only out of the critters we showed it!"*
Built by the menu session. Files: `scripts/game_make.gd`, `scripts/critter_card.gd` (a card whose critter can wear
a hat), `world_make.tscn`, `tests/check_make.gd`. Pieces: the critters set, in six crayon colours, with hats drawn
by the game (party hat, flower, bow).

- **A critter hatchery:** critters on a shelf round the edge; two feeding plates above and below the robot. Put a
  critter on each plate; the robot thinks, then new critters hatch from six nests: every new mix of the two
  critters' looks (shape, colour, and in level 3 hat), never a copy of either. Two that look the same make nothing.
- **Level 1, mix two:** six critters with no hats. Feed two and see what hatches (two new ones). Hatched critters
  can be fed back in. Two hatchings: done.
- **Level 2, make a wish:** a wish cloud on each side of the robot shows a critter that isn't on the shelf (a pink
  spiky). Feed the two critters it can be made from. A wrong pair still hatches new critters; the wish waits.
  Three wishes: done.
- **Level 3, hats too:** critters wear hats, and the wishes need the right shape, colour and hat; a pair that
  differs in all three hatches six new critters. Three wishes: done.
- **How it makes things:** it splits what it has seen into parts (shape, colour, hat) and puts them together in
  new ways. That is the honest core of generative AI at this size: new things, made only out of what it learned.
  Show it only blue critters, and everything it makes is blue.
- **Hints:** after 12 s without a feed, two critters that would make the wish wiggle.
- **Look (to review):** a hatchery: a soft floor (cream, pale blue, pale pink by level), a wooden shelf band with a
  nest under each critter, straw nests with broken cream eggshells where critters hatch, cream feeding plates with
  a dotted ring when empty, and thought-cloud wishes. Menu rim: purple; bubble: a pink blob and a blue spiky with
  their pink spiky in an egg between them.
- **Check:** 19 checks, all passed (layout; the mixes; plates, swapping, going home; hatching; feeding a hatched
  one back; wishes; hats; the end; restart).

## Game 14: You might like (suggestions)
*"The robot suggests things from what we like, and what friends like us like!"*
Built by the menu session. Files: `scripts/game_suggest.gd`, `world_suggest.tscn`, `tests/check_suggest.gd`.
Pieces: the picnic food set (noodles, sandwich, juice, rice ball, watermelon, ice lolly); level 2's friends are
pets (dog, cat, bunny, bird).

- **A picnic:** food waits on plates round the edge (a fresh one appears when one is taken); each side of the table
  has a picnic mat (four, for one to four players). Put food you like on your mat and, after a moment, the robot
  puts a suggestion beside the mat. Drag it onto the mat for "yes, please" (a heart on the mat's rim), or anywhere
  else for "no, thanks" (it shrinks away, and the robot doesn't suggest it to that mat again). A mat holds four.
- **Level 1, more like this:** the robot suggests the food whose clues (bowl, bread, drink, cold, fruit) are most
  like something on your mat (noodles: a rice ball). Three yeses: done.
- **Level 2, friends like you:** four pets have their picnics out. The robot finds the friend whose picnic shares
  the most with yours (a dotted line to it) and suggests something that friend has that you don't (noodles: the
  dog's sandwich). Three yeses: done.
- **Level 3, no helps too:** a "no, thanks" now also pushes away foods like it, so the next suggestion is
  something different. Three yeses, one of them after a no: done.
- **How it learns:** level 1 is content-based recommending (alike by clues), level 2 is collaborative recommending
  (people like you), level 3 adds feedback from "no". All three are small but real.
- **Look (to review):** a picnic on a lawn (morning green, noon yellow-green, sunset peach by level), a sandy path
  with little plates round the edge, round gingham mats (pink, sky, sun, leaf), small round blankets for the pets'
  picnics, pink hearts. Menu rim: orange; bubble: a mat with a rice ball, a heart, and noodles beside it.
- **Check:** 16 checks, passed twice (layout; serving and refilling; suggestions; no and yes; friends; a no that
  steers; the end; restart).

## Game 15: Free play, as a sandbox
*"We showed the robot a few things, and it guessed the rest by itself!"*
Built by the menu session; rebuilt 23 Dec 2026 as a sandbox (the user's pick: less sorting). Files:
`scripts/game_free.gd`, `world_free.tscn`, `tests/check_free.gd` (`free_learner.gd` is no longer used). No levels,
no goal, nothing to finish: the table goes back to a fresh floor only after 10 minutes untouched.

- **Things to move:** sixteen things from four games picked at random each run (two kinds of each, two of each kind),
  each with its own slight tint. Kids put them anywhere on the floor.
- **The robot's live loops:** the robot watches all the time. Things that lie together (within 165 px) AND look alike
  to it get a soft loop round them, which eases in and out as things move. Lying together but not alike (another
  game's thing), or alike but far apart: no loop.
- **Teaching reactions:** eight stones round the robot (dance, nap, spin, keep still; each twice, so both sides reach
  one). Drag a stone onto a thing: it does that, with a solid badge. Then the robot guesses for everything nobody
  taught: each copies the reaction of the taught thing it looks most like (nearest neighbour), if it looks alike
  enough; the guesses appear one by one (most alike first) with a dotted badge. Teach a thing's twin something else
  and the robot changes its mind. A stone dropped on nothing just goes.
- **How it decides:** distance between Things.features (colour, size, the set's five clues), plus 1.0 when two things
  come from different games. Loops: under 0.45 (in practice: the same kind). Guesses: under 1.2 (the same kind,
  and about half the time another kind from the same game; never another game).
- **Calm motion:** dancing sways ±0.18 rad at 0.6 per second, spinning takes 5 s a turn, napping tilts and breathes
  (3%). The check measures it.
- **Look (to review):** the robot's playroom: a plain floor (cream, mint or lilac, picked per run), a round rug under
  the robot with the stones on it, a dashed stripe round the edge. Stones: rose (dance, a music note), blue (nap, a
  "z"), amber (spin, a turning arrow), grey (keep still, a dot). Menu bubble: two ducks in a loop and a dance stone.
  Mascot: Telly (art session's scripts/mascots.gd).
- **Check:** 19 checks, all passed, seeded (four games, two kinds, two of each; layout; alike things together get a
  loop that eases in; pulled apart it goes; another game's thing gets none; teach dance, the twin guesses dance, the
  unlike get nothing, one by one; the carried stone goes; teach the twin to nap; a stone on nothing; slow sway; never
  finishes; a replay puts out other things; restart).
