# World 2: training data

> Kid version: "AI learns from the examples we show it."

## What the research says (Dec 2026)

### How children learn that AI learns from examples
- **Most studies use ages 7–13.** We found almost no work with ages 5–6, so for them we lean on pictures, voice and very short levels,
  and we test with real kids.
- **Sorting is the proven activity.** Code.org's *AI for Oceans* (grades 3+) has kids label things "fish / not fish". The model then sorts
  new things on its own. Kids see that more examples make it better, and that wrong labels make it wrong.
  We take the idea only, not their ocean theme, characters or art.
- **Kids think the machine already knows things.** Children often assume the machine can do something without being taught. So each
  level should start with the robot clearly *not* knowing (a silly wrong guess), and only then let kids teach it.
- **Kids picture AI as a robot from films.** Our robot must feel like a friendly tool that learns, not alive and not scary. Show its
  "learning" as something you can see filling up with the examples kids gave it.
- **Show how sure the robot is.** Studies with Teachable Machine found that seeing confidence scores helps kids experiment.
  For young kids we use a picture of confidence instead of numbers, e.g. the robot looks unsure or sure.
- **Comparing helps.** Kids learn more when they compare their training examples with someone else's. That fits two players at one table.
- **Kids already guess the fix.** Children ages 8–13 expect mistakes and suggest "add more examples" or "fix the wrong ones". Let them do that.
- **Teach real learning, not fake.** Kids who build a data set, train and then test learn the idea best. So our robot really learns
  from the cards kids sort (a tiny "closest example" method). More cards genuinely help, and wrong cards genuinely confuse it.
- **Many kids, two robots.** The "comparing" finding is why level 2 puts two robots on the table to compare.

### What makes it fun for young kids
- Young kids aren't very goal-driven. They enjoy poking and silliness, so every touch should respond, and wrong answers should be funny.
- Break a goal into quick small steps with a clear payoff (each card sorted = a reaction).
- Repetition is fine, and they like it, as long as each round changes a little.
- Don't talk down to kids. "Breaking the rules" (teaching the robot wrong on purpose) is a joke kids love.

### Museum tables
- Mixed groups (kids with a parent, or kids of different ages) learn best, so design for co-op and for a parent standing alongside.
- Kids try new gestures more readily than adults, so drag, tap and flick should all do something sensible.
- Group dynamics are the known problem with multi-touch tables: one child can take over. The belt carries cards past every side of the table, so no one child holds them all.

## The levels

### Levels 1–3 are now a fruit shop (rebuilt 23 Dec 2026)
The user found that most of the games were sorting games, and asked for other kinds of play. Following Pok Pok's
"Shops" pretend play, levels 1–3 became a fruit shop. Fruit still goes round on the turning shelf at the edge, but
there are no baskets. Two animal customers (Things pets and farm animals) walk up where the baskets were, each with
a picture bubble of what they want. Kids find it on the shelf and hand it over. A customer takes the right fruit
happily (hearts), and politely says no thanks to a wrong one, which goes back on the shelf. The robot watches every
fruit that changes hands and remembers whether it was an apple. The old sorting levels are in
`archive/world2-sorting-levels/`.

### Level 1: the fruit shop (built)
1. **Teach:** customers take turns wanting an apple (any apple: the apple sign) and one other fruit (a banana, ...).
   Every fruit handed over, taken or not, is an example for the robot.
2. **Try:** with 3 of each, the shelf gets new fruit and every customer wants an apple. The robot serves: it takes
   the nearest fruit it thinks is an apple (a dashed line shows which memory reminded it). A fruit it has never
   seen that looks like one of its apples can fool it (a red tomato), and the "no thanks" teaches it. It never offers
   a customer the same fruit twice. If it sees no apple for 4 s, it takes its best guess. Kids can hand an apple
   any time. Done after 4 right serves; in checks it made 1–2 mistakes a game.

### Level 2: more examples, better robot (built)
Two robot helpers above and below the middle, as before.
1. **Teach:** both watch the first 2 fruits that change hands, then robot A naps; kids serve until B has seen 4 of each.
2. **Race:** A serves the customer on the left, B the one on the right, 3 apple customers each. A right fruit on the
   first try earns a star. Nobody learns during the race. The race shelf is picked on purpose: fruit A would take for
   an apple but B knows isn't. In checks: B 3 stars, A 0–1.
3. **Catch up:** B naps, kids serve until A has seen 4 of each. **Rematch:** 2 customers each.

### Level 3: you pick the rule (built)
1. **Choose:** the red, round and leaf tokens ride the shelf; drag one onto the robot, or toss it gently (a hard
   swipe slides back). That's what the shop sells today: a sign by the robot shows it, and "yes" customers show the
   rule's picture in their bubble.
2. **Teach and try:** as in level 1, with the rule instead of "apple" (learned clue weights, as before). The robot
   serves 3 right.
3. **Round 2:** the robot forgets, and kids pick one of the two other rules. The "same picture, different rule" ghost
   card of the sorting version isn't in the shop yet.

### Level 4: copy me (built)
Decided with the user (23 Dec 2026): not sorting this time. Kids drive, and the robot copies them (see "Beyond
sorting" below for the research).
1. **Teach:** a wiggly road goes round the table, with a little blue fruit cart on a chequered start line and two
   arrows showing the way. Kids drive the cart with a finger for one lap, passing it round the table. The cart
   follows the finger along the road and can't jump across the table. A trail of dots shows where it went, and a
   ring round the robot fills as it watches.
2. **Robot drives:** the road changes shape. The robot's own peach cart drives one lap of the new road by itself,
   copying the kids. Careful driving gives a careful robot, zigzags give zigzags, and driving on the grass gives a
   robot on the grass. When its cart leaves the road the robot says "oops", but nothing marks it wrong: the point is
   that it copies.
3. **Round 2:** the robot forgets, kids teach it again on another road (maybe silly this time), and it drives again.
   Voice line for later: "The robot copies what you show it."

How the robot learns: every few steps it remembers a moment: where the cart was across the road, how it was moving
sideways, and whether the road ahead bent out or in. It also remembers what the kid did next: the sideways move
and the speed. When it drives, it blends what the kid did in the 4 most similar moments. Nothing about good
driving is built in. In the check, careful driving gave 100% of the lap on the road, a zigzag crossed the middle 14
times, and driving on the grass gave only 13% on the road.

Open: kids who drive the wrong way get no lap (the arrows are the only hint); a voice line could help.

### Level 5: magic moves (built)
Decided with the user (23 Dec 2026): teach a magic move, and each move makes weather on the fruit stall.
1. **Teach:** three weather pictures sit round the robot: rain, sun and a rainbow. One at a time glows, with two
   empty slots showing a faint suggested move (a swirl, a zigzag, an arch). Kids draw any move they like, anywhere
   on the table, and each drawing shrinks into a slot. Two moves per weather. Tapping another weather teaches that
   one instead. Several kids can draw at once.
2. **Play:** kids draw a move, and the robot makes the weather of the remembered move it looks most like. Rain is
   soft ripples all over the table, sun is a warm glow with slow rays, and the rainbow is a ring of colour round the
   table. Everything fades in and out; nothing flashes. A dashed line shows which remembered move it matched.
3. **A move it never saw:** if a move is unlike every remembered one, it waits in a bubble with a "?", with dashed
   lines to the three weathers. Tapping one teaches it, and from then on that move works too. The lesson: the robot
   knows the moves you showed it, and only those.
4. **Done:** after 6 weathers, with each kind made at least once (or after 10).

How the robot learns: each move is cut into 32 evenly spaced points, centred, scaled to the same size, and turned to
a standard angle, so a move drawn from the other side of the table, or bigger or smaller, still matches. It is
compared with every remembered move, forwards and backwards, and the closest one wins. If even the closest is too
far off, the robot doesn't know the move. In tests with wobbly drawings, 89 of 90 known moves were matched right. A
circle was "unknown" when only swirls, zigzags and arches had been taught. A straight line counts as a zigzag,
which is what it looks most like.

Voice line for later: "The robot knows the moves you showed it." (EN, MS, ZH in the level's TEXT.)

### Still open
- How the robot shows what it learned: a ring of 3 + 3 pictures (built) or a see-through belly. The user isn't sure yet:
  try both with kids.
- Art style, mascot look, voice lines and sounds (ask first).
- Ideas for later levels: many kinds of apples (overlaps world 4), and kids making up their own rule.

## Beyond sorting: research for level 4 (23 Dec 2026)

Levels 1–3 are all sorting. The user asked for other kinds of play that still teach "AI learns from the examples we
show it". The ideas: copy me (driving), teach a magic move, draw and guess, build like me, and play like me (rhythm).

### What we found
- **Kids think of "show it how" by themselves.** In a study where children aged 8–13 designed their own teachable
  machines, some chose learning by demonstration without being told about it. Others stuck with sorting.
  Cognimates describes kids teaching a robot by showing it how to draw or move.
- **Ages 4–6 can learn more than sorting.** PopBots (MIT) taught 4–6 year olds three ideas with a robot they train:
  rules, sorting by examples (supervised learning), and making new things (generative AI).
- **No study checks whether young kids understand "copy me" learning.** We found nothing that measures it for ages
  5–7. We have to test it with kids.
- **A robot that copies you copies your mistakes too.** Student projects that teach a car to drive by copying a player
  found that the car learns the player's mistakes as well. For us that is the lesson, and the joke: wobbly driving
  makes a wobbly robot.
- **Pictures are easier to check than moves.** In a Teachable Machine study, kids could quickly look over picture
  examples, but not movement examples. So if kids teach moves or drawings, the robot should show each example
  as a picture kids can see, like the memory pictures in levels 1–3.
- **Young kids draw roughly with a finger.** At ages 2–5, drawing with a finger makes sharp corners and fine detail
  harder than drawing with a marker. Touch input is also read least reliably for the youngest kids. Drawing or move
  games must use big, simple shapes and forgive wobbles. One upside: our robot learns from each kid's own drawings,
  so it learns their wobbly swirl, not a perfect one.
- **Sharing one thing on a table causes fights.** On shared touch tables, children argue over screen space and over
  shared objects. What helps: each child gets their own area or role, and a single shared object that is passed
  around leads to natural turn-taking. Our sorting levels avoided the problem because the belt carries cards to
  every side. A driving level with one car would bring it back, so give each side its own car, or pass the car round.
- **Museum AI exhibits that work are hands-on and creative.** Northwestern's museum AI exhibits (DataBites, where kids
  make their own pizza and sandwich examples, and LuminAI, a dancing AI partner) are built on three things: using
  the body, making something, and working together. They got children and parents talking about AI. Visitors also
  want something a bit amazing, not everyday technology.
- **For ages 5–8, research recommends using the body.** The AI4K12 guidelines suggest body-based activities for
  K–2. There is still little research for this age, so we test with real kids.

### What this means for the ideas
| Idea | Fit with the research | Risks |
|---|---|---|
| Copy me (driving) | Strong: shows the robot doing what it was shown, mistakes included. Kids think of it by themselves. | One car causes fights: give each side its own car. |
| Teach a magic move | Good: uses the body and is a little magical. | Finger moves are rough at 5–6: keep the shapes big, and show each example as a picture. |
| Draw and guess | Good: kids make their own examples, as in DataBites. | Same finger-drawing risk. Close to sorting: the robot still sorts the drawings. |
| Build like me | Good for "AI makes new things from examples" (PopBots taught this to 4–6 year olds). | That is a different idea from "learns from examples". It fits game 13, "Make something new", better. |
| Play like me (rhythm) | Fun and uses the body. Also an "AI makes new things" idea. | The table may be loud. Shows the idea less clearly than driving. |

**Fit with the 15-game plan (dev log, 23 Dec 2026):** "Draw and guess" is already its own game (12), "Make something
new" (13) covers build like me, and the plan has no sound or voice games because the hall is noisy, which rules out
rhythm. That leaves **copy me (driving)** and **teach a magic move** for level 4 of this world.

### Sources (level 4 research)
- [Exploring AI Problem Formulation with Children via Teachable Machines](https://arxiv.org/html/2402.18688v1)
- [Kids teach AI a little humanity with Cognimates](https://www.media.mit.edu/posts/kids-teach-ai-a-little-humanity-with-cognimates/)
- [PopBots (MIT Media Lab)](https://www.media.mit.edu/publications/popbots-eaai19/), [PopBots CHI paper](https://robots.media.mit.edu/wp-content/uploads/sites/7/2019/02/CHI__PopBots_cameraready.pdf)
- [Exploring Machine Teaching with Children](https://arxiv.org/pdf/2109.11434)
- [AI car game: a car taught by imitating the player](https://zantorym.github.io/ai-car-details.html)
- [Young children copying shapes with finger, stylus and marker](https://pmc.ncbi.nlm.nih.gov/articles/PMC7069367)
- [Touch input from children aged 4–7](https://init.cise.ufl.edu/wp-content/uploads/sites/378/2017/03/chen-et-al-ICMI2020.pdf)
- [Woodward et al. 2018: territories and roles for children on a touch table](https://www.cise.ufl.edu/~esmaeili/assets/Woodward_et_al___2018.pdf)
- [Olson et al. 2011: children's conflict and turn-taking on a multi-touch table](https://ccl.northwestern.edu/testsite/2011/p29-olson.pdf)
- [Multiple-touch vs single-touch for children's collaboration](https://oro.open.ac.uk/19510)
- [Museum Exhibits to Foster AI Literacy (Northwestern)](https://www.creativeinterfaces.northwestern.edu/project/453), [DataBites paper](https://par.nsf.gov/servlets/purl/10526805)
- [Middle schoolers' feedback on AI museum exhibits (Georgia Tech)](https://hg.gatech.edu/node/675196)
- [Early AI literacy for ages 4–6 (Springer)](https://link.springer.com/article/10.1007/s44436-026-00030-w)

### Sources
- [AI for Oceans (Code.org)](https://code.org/oceans), [lesson plan](https://curriculum.code.org/hoc/plugged/9/)
- [Exploring Machine Teaching with Children](https://arxiv.org/pdf/2109.11434)
- [Exploring AI Problem Formulation with Children via Teachable Machines](https://arxiv.org/pdf/2402.18688)
- [ChemAIstry: teaching model training in K-8](https://rrpress.utsa.edu/items/d6d36d70-ce84-4866-a673-d1e4a2ea5865)
- [Youth perceptions of AI](https://arxiv.org/pdf/2404.00728.pdf)
- [Google: designing engaging apps for kids](https://developers.google.com/building-for-kids/designing-engaging-apps)
- [Applying a developmental lens to games for preschoolers](https://igi-global.com/chapter/applying-a-developmental-lens-to-educational-game-designs-for-preschoolers/293663)
- [DeepTree museum tabletop study](https://scholar.harvard.edu/sites/scholar.harvard.edu/files/chiashen/files/pn564-blocka1-with-header.pdf)
- [Tangible vs multi-touch museum exhibit](https://tidal.northwestern.edu/media/files/pubs/horn-chi-2012.pdf)
