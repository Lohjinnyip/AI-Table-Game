# Toy play: making the games feel like Pok Pok, not a card game

Written 28 Dec 2026 for the user, from research on Pok Pok and a look at all 15 games. These are possibilities to choose from.
**Built so far:** game 15 is a sand tray (the README chat, 28 Dec); game 13 has the trial (eggs to crack,
hatchlings that hop; 28 Dec, see the dev log); every game has the small toys C, D and H (pieces answer a
poke, press-press-pop, the roly-poly robot; 28 Dec). Everything else here is not built yet.

---

## 1. What makes Pok Pok fun

1. **Things are toys, not answers.** You poke, drag, flip, crank and plop. Their own words: "switches to flip,
   gears to grind, blobs to plop together, and bells to ring".
2. **Every touch does something you can see and hear.** It isn't only when you do the "right" thing. Poking is
   the reward.
3. **Cause and effect you can repeat.** Flip a switch and a light comes on; do it again and it happens again.
   Kids learn how a thing works by doing it twenty times.
4. **Build it, then knock it over.** In their Blocks toy you build anything and knock it down, and you clear
   the board by dragging things into a "black hole". Knocking down is as much fun as building.
5. **Kids are in charge.** No instructions, no text, no fail. The child picks what to do next, and the toy
   follows.
6. **Calm and hand-made.** Soft sounds that were really recorded, slow animations, gentle colours. Busy but never
   loud or flashy.

## 2. Why ours feels like a card game

Almost every game has the same loop: **pick up a card → drop it on a slot → the robot reacts.** The pieces are
drawn as cards (a rounded box with a picture on it), they glide to fixed places, and most touches only work when
they are the next correct move. Between moves there is nothing to play with. Sounds are placeholder beeps made in
code.

Our games have a goal, and should keep it (README section 3). The fix is to **keep the puzzle but surround it
with toys**: things to poke, push, stack, break and make, which still work whether or not they help the puzzle.

---

## 3. One "toy layer" for every game

These are built once and shared by all 15 games.

| # | What | What kids feel | Size of job |
|---|---|---|---|
| A | **Things, not cards.** Pieces lie on the table as themselves (a crab is a crab, with a soft shadow), with no card box round them. | "I'm holding a real thing." | Medium, and a big visual change: **your choice** |
| B | **Light physics.** A thrown thing slides, bumps others, bounces off the rim and settles. Stacks wobble and can topple. | Moving things around is fun by itself. | Medium |
| C | **Every thing answers a poke in its own way.** A fish flaps, a ball bounces, a bell rings, a bug curls up. | Curiosity is rewarded everywhere. | Small to medium (a list per piece set) |
| D | **"Press, press, press... POP".** Repeated taps build up to a payoff: an egg cracks on the 3rd tap, a balloon grows then pops softly, a bud opens. | The best kind of anticipation. | Small |
| E | **Break it (gently).** Knock towers over, pop bubbles, take bites, crack, crumple paper, scatter petals. Everything falls slowly. Nothing flashes or shakes. | Destroying is allowed and funny. | Medium |
| F | **Make more.** Tap a basket, box or seed bag and more things pour out. A tap fills a jug. A stamp makes marks. | Kids add to the world. | Small |
| G | **Little machines.** Levers, cranks, buttons and switches with a visible chain reaction (crank, then a belt moves, then something drops). | Cause and effect. | Medium |
| H | **The robot is a toy too.** Poke it and it blinks or giggles. Tickle it and it wiggles. Drag a finger and its eyes follow. | The main character feels friendly. | Small |
| I | **Real soft sounds** instead of code beeps: plops, taps, crinkles, splashes, wooden clacks. | This is the biggest single "feel" upgrade. | Depends on where the sounds come from: **your choice** |

---

## 4. Ideas for each game

Each game keeps its AI lesson. These are things to add around it: **move**, **add**, **break**, **poke**.
★ = the one idea that would change the game the most.

**1 Two cooks.** ★ Sandwiches really stack: layers drop on with a soft plop and wobble. A wrong sandwich topples
over in a silly way. Kids can take bites out of a finished sandwich (tap, tap, crumbs). Bread pops out of a toaster
lever. Pantry things roll if dropped on the floor.

**2 Fruit shop.** Fruit rolls and bumps on the shelf. ★ A juicer on the stall: drop fruit in and press, press,
press for juice. Customers giggle when poked. Kids can stack a fruit pyramid on the stall and knock it over.
*Drive:* honk the horn, splash through puddles, knock cones over (the robot copies that too!). *Weather:* poke a
cloud to make it rain on the table. Snow piles up into a snowman that kids can build.

**3 Bug hunt.** ★ A magnifier kids drag over a bug shows its spots, stripes or legs big, so finding the clue
becomes a toy. Bugs crawl about and scurry away from a finger. Lift a leaf or stone to find more bugs. Tickle a
bug and it rolls on its back.

**4 Robot gardener.** ★ Dig a hole with a finger and drop in a seed, and a plant grows when watered. Pull up weeds
with a stretch and a pop. Tilt a watering can that kids hold. Pull a carrot out of the ground (it stretches, then
pops out).

**5 Dress the doll.** Dolls react while you play: they shiver, fan themselves, jump in puddles. ★ Fling clothes
off the doll and they land in a pile. A washing line to pin clothes on. Shake the window to make snow fall.

**6 Train ride.** ★ Push the train with a finger (a real toy train, gentle speed). Wagons couple and uncouple with
a click. Toss shapes into wagons, or knock them off. A crossing gate lever, a whistle, a tunnel.

**7 Robot puppy.** ★ Kids build the maze themselves from soft blocks, and knock walls down to open a new way (the
pup has to learn again). Throw a ball, pet the pup (tail wag), stomp a puddle to splash.

**8 Rock pool.** ★ Draw the water channels with a finger instead of having them fixed. Drop pebbles for ripples.
Lift rocks to find a crab. Fish nibble a finger left in the water. Pop bubbles.

**9 Busy road.** ★ Plug the wires in by dragging them like cables, and pull them out again. Tap a vehicle to honk.
Vehicles that go the wrong way bump softly into cones (boing) instead of only being wrong.

**10 Pet show.** Pet a pet (it purrs or wags). ★ Tags are stickers: peel one off a pet and stick it on another.
Bath time with bubbles to pop. A slow confetti cannon at the end (soft paper that falls gently, no flashing).

**11 Flower meadow.** ★ Blow on a dandelion (swipe) and its seeds float off and grow new flowers where they land.
Pick up and replant plants. Bees visit the loops kids draw.

**12 Art table.** ★ Crumple a finished drawing and toss it in the bin (press to crumple). Stamps, paint splats,
smudging two colours to mix them, stickers. A finished drawing hops off the page and walks around.

**13 Make a critter.** ★ Eggs crack open with press, press, press. Hatched critters wander, bump into each other
and nibble food. Poke one and it bounces. A nest to tuck them into.

**14 Picnic.** ★ Take bites of the food (tap, tap, crumbs), and ants come and carry the crumbs away. Pour a drink.
Stack sandwiches. A breeze lifts the napkins.

**15 Toy room.** Built differently (28 Dec): it became a sand tray. Fingers draw grooves; each kid has a bucket,
rake, spade, smoother, car and ball; things lie buried and come up when rubbed. (The first idea here was blocks to
stack and knock down with a ball, with a toy box to tip out.)

---

## 5. Assets: what we would need, and what is possible

**Art (Claude draws it, soft crayon as now).** None of this is new piece kinds, so the cap of 12 per theme + 19
fruit stays. These are props and effects:
- **Props**, 4–6 per world, about 70 in all: a juicer, a toaster, a magnifier, a watering can, a toy box, blocks,
  a ball, a crossing gate, a washing line, eggs, a stamp set, and so on.
- **Break and change pictures**, drawn once and reused: a bitten-once and bitten-twice version of each food,
  cracked egg halves, crumbs, crumpled paper, petals, seeds, splashes, ripples, bubbles, soft confetti.
- **Reaction poses** for each piece set: curled-up bug, flapping fish, sleepy critter, and so on.

**Sound.** Claude cannot record real sounds. The options:
1. Keep making them in code: free and quick, but they will always sound like beeps.
2. Free sound libraries with a free-to-use licence (for example Kenney's packs, or the CC0 sounds on Freesound):
   real recordings, but we have to pick each sound and check its licence.
3. A sound designer or real recordings: the best, and closest to Pok Pok, but it costs money or time.

**What the table can handle** (from the table-speed work):
- Physics: Godot's 2D physics runs in fast engine code. Around 30–40 moving things at once should be fine, but it
  must be measured on the table with `game/tools/speed_check.ps1`.
- Every new picture made during play is a small hitch on the table. So break-pictures, crumbs and so on must be
  made when the level opens (the "no stutter during play" rule, README section 5).
- Big see-through effects cost the graphics chip. Crumbs and petals must be small, few and short-lived.

**Things to watch:**
- **Your no-flicker rule:** breaking must be slow and soft (things tip, roll and settle). No flashes, no screen
  shake, no fast sparkles.
- **4 kids at once:** one kid knocking over another kid's tower is funny once and upsetting the third time. Big
  "break" toys may need their own slice for each kid.
- **The lesson must stay clear:** toys sit around the puzzle, not on top of it. The robot's moves stay calm and
  easy to watch.
- The checks for each game will need updating as pieces change.

---

**Mockups (28 Dec 2026):** one board for each of the 15 worlds, showing the table as a toy with numbered ideas, plus an
overview board: https://claude.ai/artifact/XJXJQDUgz7FbHQeMbDty1T (only the user can open it until they share it).

---

## 6. A suggested order

1. **Try it in one game first.** (Game 15 is being rebuilt as a sand tray by the README chat, 28 Dec, which is
   already this kind of toy play.) Game 13, Make a critter, or 14, Picnic, would be good trials: cracking eggs and
   critters that bump about, or bites, crumbs and ants. You play it before anything else changes.
   **Done for game 13 (28 Dec):** eggs to crack (press, press, press), a jelly poke, hatchlings that hop about.
   The critters are still cards; bumping into each other is not built.
2. **Then the shared layer** (A–I above) for all games: the robot toy, poke reactions and press-press-pop first,
   because they are small and help everywhere.
3. **Then one ★ idea per game**, in the order you like best.

---

Sources: [Apple, Behind the Design: Pok Pok Playroom](https://developer.apple.com/news/?id=5bcex7xf) ·
[Pok Pok blog: how do kids learn through play](https://playpokpok.com/blog/how-do-kids-learn-through-play-b98c3ee08f49) ·
[GamesBeat: Pok Pok Playroom lets kids engage in open-ended play](https://gamesbeat.com/pok-pok-playroom-mobile-app-lets-kids-engage-in-open-ended-play/) ·
[SuperParent interview](https://www.superparent.com/?p=8504) ·
[TapSmart review](https://www.tapsmart.com/games/kids-family/pok-pok-playroom-review/) ·
[MacStories review](https://www.macstories.net/reviews/pok-pok-playroom-a-delightful-digital-toybox-for-kids/) ·
[Pok Pok on the App Store](https://apps.apple.com/app/id1550204730) ·
[Common Sense Media review](https://www.commonsensemedia.org/app-reviews/pok-pok-playroom) ·
[Game feel (Wikipedia)](https://Www.wikipedia.org/wiki/Game_feel) ·
[Smashing Magazine: building tactile UX](https://smashingmagazine.com/2026/08/building-tactile-ux-honoring-intentional-design-lottie/)
