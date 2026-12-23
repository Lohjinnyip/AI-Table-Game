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

### Level 1: teach the robot apples (built)
Cards ride a belt around the edge. Kids drop them in the apple or not-apple basket, and the robot remembers each
one. With 3 of each, it sorts 5 new cards by itself. A card put in the wrong basket **is** learned (decided 23 Dec 2026):
the robot then makes a real mistake, and kids fix it by dragging the card to the right basket.

### Level 2: more examples, better robot (built)
Decided with the user (23 Dec 2026): one robot naps, the robots sit above and below the centre with the baskets
left and right, and answers show as signs and stars.
1. **Teach:** two robots watch the first 2 cards, then robot A yawns and naps. Kids teach robot B until it has 4 of each.
2. **Race:** robot A wakes up. Both sort the same 4 new cards. Each holds up an apple or a crossed-apple sign, the card
   goes to its right basket, and a right answer earns a star. The robot that saw more examples gets more stars.
3. **Catch up:** robot B naps, and kids teach robot A until it also has 4 of each.
4. **Rematch:** 3 more cards. Both robots now do well. Line: "More examples help AI learn better."

The learning is real. Two things make sure the race shows the difference:
- The race cards are picked to show it: cards robot B gets right and robot A gets wrong, plus one both get right.
- While robot A naps, the belt tops up with fruit robot A would get wrong.

In a simulation of 3000 rounds, races with no difference fell from 3.3% to 0.7%.

### Level 3: you pick the rule (built)
Decided with the user (23 Dec 2026): kids pick the rule by dragging a rule token into the robot, over two rounds.
1. **Choose:** three big tokens ride the belt: a red splash (red things), a circle (round things) and a leaf (things
   with a leaf). A kid drags one into the robot. The baskets change to that picture, crossed out on the "no" side.
   A gentle toss aimed at the robot also counts (decided with the user, 23 Dec 2026). A hard swipe, or a toss that
   would miss, slides back to the belt, so a careless swipe can't pick the rule by accident.
2. **Teach and try:** as in level 1, with cards sorted by the chosen rule. The robot needs 3 of each, then sorts 4 new cards.
3. **Round 2:** the robot empties its memory, and the two other rules come round. The first new card is one whose answer
   flips between the two rules. A faint copy with the first rule's badge shows where it went last time.
   Same picture, different rule. Voice line for later: "AI learns what people choose to teach it."

The robot works out from the examples which clue matters (learned clue weights), and it has a "how red is it" clue.
With fixed weights it sorted red things only 56% right (guessing), round 65%, leaf 80%. With learned weights it gets
red 86%, round 98%, leaf 99%. A few cards that are hard to call stay off the table for a rule (an orange-red apple
for "red", cherries for "round" and "leaf").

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
| Build like me | Good for "AI makes new things from examples" (PopBots taught this to 4–6 year olds). | That is a different idea from sorting. It may fit world 3 (patterns) better. |
| Play like me (rhythm) | Fun and uses the body. Also an "AI makes new things" idea. | The table may be loud. Shows the idea less clearly than driving. |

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
