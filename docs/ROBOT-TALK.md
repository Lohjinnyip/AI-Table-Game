# Robot talk: what each level is about

As each level opens, the robot in the middle asks the kids a short **question**, as if asking for help ("Which fruit
is an apple?"). When they've done the task, it gives the **answer**: the AI idea in a few words. It never gives
orders. Its thought bubble shows a picture made from what the kids just did. Every level has its own lines.

Second draft (29 Dec 2026). The user found the first draft too long and too bossy ("like ordering the kids instead of
teaching"), and picked: a wonder question from the robot at the start, the answer when the task is done.

Answers, third pass (29 Dec 2026): the user felt the answers sounded "like the AI is fighting something" (they opened
with "Yes!" or "No!", used blame and limit words, set things against each other). They are now in the calm "Now I
know" style the user picked: the robot quietly says what it learned. Rules for every answer:
- no "Yes!" or "No!" at the start, and no "!" at all;
- no blame or limit words (tricked, wrong, only, in charge);
- nothing pitted against anything (cook against cook, robot against robot);
- at most 7 words.

Wordings and names (29 Dec 2026): the user asked "go with both, name things and vary the wording. then it must be
the same answer as the variation of the stage answer. example the stage should be apple then it should display the
question of what is apple". So:
- Every level has three wordings. One is picked at random as the level opens, and the answer is always the one
  written with that question (a row below).
- Where the round has one thing to name (the bug to find, the robot's vegetable, the rule the kids chose), the lines
  name it: `{veg}` in a line is this round's vegetable, in the kid's language. A wording whose names the round
  doesn't have is never picked, so a round with nothing to name uses a plain wording.
- Every picture is still made as the level opens, never in play. Where the answer names something the kids choose
  later (the rule, the delivered filling), the picture for each thing it could be is made then.

**How it shows:**
- A speech bubble for every seat, facing that kid, close round the robot (225 from it), with a long tail pointing at
  it (the user: "the dialog must be pointing toward the robot", then "make the dialog stick closer to the robot").
- The thought bubble floats by the robot with the answer: above it when that is free, else in a gap between the
  speech bubbles.
- Each line stays for 3.5 to 7 seconds, long enough to read aloud, then fades. Nothing to tap, and play never stops.
- On a game's first level the question comes first, then "How to play".
- The next level waits until the answer has been read.
- The top stage (the level that repeats at the end) says its lines only the first time.

---

## The intro (once a visit)

Before the first question of a visit, the robot says what it is: "I'm an AI. I learn from examples." (MS: "Saya AI.
Saya belajar daripada contoh."; ZH: "我是AI，我从例子中学习。"). Its thought picture plays out for about 5 seconds:
three fruit glide into a little robot face, its eyes light up, and a green tick comes out (examples in, answer out).
The user picked this on 29 Dec 2026: kids must learn what AI is, how to use it and how to teach it.

## 1. Two cooks (rules vs learning)

**Play space (since 30 Dec 2026, `play_rules.gd`):** the world opens as a busy kitchen that never closes. Three kinds
of wish come in turn, then mixed, each with its own lines (below).

Wish: a sandwich style to learn. Key `play_rules`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Can you show me this kind? | Now I know. I copied your style. |
|  | How do you make this one? | Your examples taught me this style. |
|  | Can I learn this style? | Now I know. New things fit too. |
| MS | Boleh tunjuk saya jenis ini? | Sekarang saya tahu. Saya tiru gaya kamu. |
|  | Macam mana kamu buat yang ini? | Contoh kamu ajar saya gaya ini. |
|  | Boleh saya belajar gaya ini? | Sekarang saya tahu. Benda baru pun sesuai. |
| ZH | 可以给我看这种吗？ | 现在我知道了，我学了你的做法。 |
|  | 这个怎么做？ | 你的例子教会了我这种做法。 |
|  | 我能学会这种做法吗？ | 现在我知道了，新的东西也能用。 |

Wish: the rule cook finishing a sandwich from its card. Key `play_rules.card`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Can the rule cook finish one? | Now I know. People write the rules. |
|  | Why did the rule cook stop? | Now I know. It only knows its card. |
|  | What is on its card? | Now I know. You fixed its card. |
| MS | Boleh tukang masak peraturan siapkan satu? | Sekarang saya tahu. Orang tulis peraturan. |
|  | Kenapa tukang masak peraturan berhenti? | Sekarang saya tahu. Ia cuma tahu kadnya. |
|  | Apa ada pada kadnya? | Sekarang saya tahu. Kamu betulkan kadnya. |
| ZH | 规则厨师能做完一个吗？ | 现在我知道了，规则是人写的。 |
|  | 规则厨师为什么停下了？ | 现在我知道了，它只知道卡片上的。 |
|  | 它的卡片上写了什么？ | 现在我知道了，你改好了它的卡片。 |

Wish: a happy customer at the cafe. Key `play_rules.cafe`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | A customer! What do they want? | Now I know. We check before serving. |
|  | Can we make their order? | Now I know. I look closely at orders. |
|  | Who can make this order? | Now I know. Rules and learning both help. |
| MS | Ada pelanggan! Mereka nak apa? | Sekarang saya tahu. Kita semak dulu. |
|  | Boleh kita buat pesanan mereka? | Sekarang saya tahu. Saya tengok pesanan betul-betul. |
|  | Siapa boleh buat pesanan ini? | Sekarang saya tahu. Peraturan dan belajar membantu. |
| ZH | 有客人！他们要什么？ | 现在我知道了，上菜前要检查。 |
|  | 我们能做他们点的吗？ | 现在我知道了，我要看清楚点了什么。 |
|  | 谁能做这个？ | 现在我知道了，规则和学习都有用。 |

The levels below are kept as they were.

Names: `{new}`: the first filling a delivery brought (said at the win; every possible one is made as the round opens).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | How do I make a sandwich? | I used {new}. I learned from you. | The sandwich the kids built |
|  | Can you show me a sandwich? | Your sandwich taught me. I used {new}. |  |
|  | What goes in a sandwich? | {new} fits, just like yours. |  |
| 2 | Can the rule cook make new ones? | Examples help me make new ones. | The two sandwiches |
|  | What if something runs out? | I used {new}. It's the same kind. |  |
|  | Which cook can make a new one? | Examples taught me. {new} works too. |  |
| 3 | Who fixes the rule cook's card? | Now I know. People write the rules. | The fixed card beside a sandwich |
|  | The rule cook is stuck. Why? | Now I know. Its card had no {new}. |  |
|  | Who can help the rule cook? | You wrote {new} on its card. |  |
| Top (the job) | A customer! What should I make? | Clear asks help me make it right. | The sandwiches it served |
|  | The cafe is open. What do they want? | You asked, I made, you checked. |  |
|  | Can you tell me the order? | Now I know. People check AI's work. |  |

During the job (once a visit): a slot left empty, "Some was missing, so I guessed."; its one mix-up handed back,
"Oh, they look alike. I'll fix it."

## 2. Fruit shop (training data)

**Play space (since 30 Dec 2026, `level_shop_play.gd`):** the world opens as one shop that never ends. Each wish
(the robot's thought cloud) is a new fruit to learn, so these lines come once per fruit. `{fruit}`: apple, banana,
grapes, pear or orange (`f_apple`, `banana`, `f_grapes`, `f_pear`, `f_orange` in NAMES). Key `shop_play`.

| | Question (a new fruit) | Answer (the wish comes true) |
|---|---|---|
| EN | Can you show me {fruit+s}? | Now I know {fruit+s} from your examples. |
|  | Which ones are {fruit+s}? | I see. These are all {fruit+s}. |
|  | I want to learn {fruit+s}. | I learned {fruit+s} from what you gave. |
| MS | Boleh tunjuk saya {fruit}? | Sekarang saya kenal {fruit} daripada contoh kamu. |
|  | Yang mana satu {fruit}? | Oh, semua ini {fruit}. |
|  | Saya nak belajar kenal {fruit}. | Saya belajar {fruit} daripada pemberian kamu. |
| ZH | 可以给我看看{fruit}吗？ | 看了你的例子，现在我认识{fruit}了。 |
|  | 哪些是{fruit}？ | 我明白了，这些都是{fruit}。 |
|  | 我想认识{fruit}。 | 你给我的，教我认识了{fruit}。 |

The five levels below are kept (key 0 on a PC, and their checks).

Names: `{rule}`: the rule the kids chose (level 3). `{weather}`: the first weather they teach (level 5).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | Which fruit is an apple? | Now I know apples from your examples. | Its memory: the apples and not-apples it was shown |
|  | Can you show me apples? | I see. These are all apples. |  |
|  | Is this an apple, or not? | I learned apples from what you gave. |  |
| 2 | Which robot will learn more? | More examples help me learn more. | Two rows of examples, a short one and a long one |
|  | One robot naps. Who learns more? | Seeing more examples helps a robot. |  |
|  | How many apples should I see? | Now I know. More is better. |  |
| 3 | What should I sell? | Now I know {rule}. | The rule sign with the fruit that fit it |
|  | What should my shop sell today? | You picked {rule}, so I learned it. |  |
|  | Which rule should I learn? | I learn what you pick. Today, {rule}. |  |
| 4 | How do I drive this road? | Now I know. I watched you drive. | The path the kids drove |
|  | Can you show me how to drive? | I drove just like you showed me. |  |
|  | Where should my cart go? | I copied your driving, step by step. |  |
| 5 | What's the move for {weather}? | Now I know the move for {weather}. | Each weather with the move drawn for it |
|  | How do I make {weather}? | Your move makes {weather} now. |  |
|  | Can you show me how to make {weather}? | I remember the moves you showed. |  |
| Top | Can I learn all four weathers? | Now I know all four. Examples help. | All four weathers with their moves |
|  | Four weathers. Can I make them all? | More moves taught me more weathers. |  |
|  | Rain, sun, rainbow, snow. Which move? | I learned every move you showed. |  |

## 3. Bug hunt (patterns and clues)

**Play space (since 30 Dec 2026, `play_clues.gd`):** the world opens as a garden with clue switches. Each wish is a
bug to find ("find me all like this one"), and a clue that fools the robot at first. `{bug}`: the wish's bug.
`{clue}`: the clue that fools it (`c_colour`, `c_size`, `c_spots`, `c_stripes`, `c_wings`, `c_legs`, `c_shell`, added
by the play space). Key `play_clues`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Which clue finds the {bug}? | Now I know the {bug}'s clue. |
|  | Can {clue} find the {bug}? | Now I know. The {clue} fooled me. |
|  | How do I spot the {bug}? | Now I look at better clues. |
| MS | Petunjuk mana cari {bug}? | Sekarang saya tahu petunjuk {bug}. |
|  | Boleh {clue} cari {bug}? | Sekarang saya tahu, {clue} tipu saya. |
|  | Macam mana nak cam {bug}? | Sekarang saya tengok petunjuk lebih baik. |
| ZH | 哪个线索能找出{bug}？ | 现在我知道{bug}的线索了。 |
|  | {clue}能找出{bug}吗？ | 现在我知道了，{clue}骗了我。 |
|  | 我怎么认出{bug}？ | 现在我会看更好的线索。 |

The levels below are kept as they were.

Names: `{bug}`: the bug to find this round. `{colour}`: the colour that fools the robot (round 2).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | How do I spot the {bug}? | Now I know. A clue finds the {bug}. | The round's bug with the winning clue lit |
|  | Which one is the {bug}? | I see. That clue shows the {bug}. |  |
|  | How do I know the {bug}? | Now I know the {bug}'s clue. |  |
| 2 | Is colour a good clue? | Now I look for better clues. | The colour clue crossed out, the good clue lit |
|  | Does {colour} mean {bug}? | {colour} isn't the clue. I see now. |  |
|  | Which clue shows the {bug}? | Now I look past the colour. |  |
| 3 | Is one clue enough? | Now I know. Two clues work together. | The two clues lit together |
|  | How do I find the {bug} now? | Two clues found the {bug} together. |  |
|  | Which clues show the {bug}? | I see. The {bug} needs two clues. |  |
| Top | Which two clues matter? | Now I know which clues matter. | The winning clues |
|  | Which two clues find the {bug}? | Now I know the {bug}'s two clues. |  |
|  | Can we find the {bug}'s clues? | Good clues help me find the {bug}. |  |

## 4. Robot gardener (missing examples)

**Play space (since 30 Dec 2026, `play_missing.gd`):** the world opens as a garden that never closes. Each wish is a
look of the robot's vegetable it has never seen (a colour, a size or a shape), drooping in the beds. `{veg}`: the
wish's vegetable. `{look}`: the new look, a colour or `pm_tiny`, `pm_big`, `pm_long`, `pm_round` (added by the play
space). Key `play_missing`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Why is that {veg} so dry? | Now I know {look} {veg+s} too. |
|  | Have I seen every {veg}? | I only know what I've seen. |
|  | Which {veg+s} did I miss? | {look} ones are {veg+s} too. |
| MS | Kenapa {veg} itu kering? | Sekarang saya kenal {veg} {look} juga. |
|  | Sudahkah saya nampak semua {veg}? | Saya cuma tahu apa yang saya nampak. |
|  | {veg} mana yang saya terlepas? | Yang {look} pun {veg} juga. |
| ZH | 那个{veg}为什么干了？ | 现在我也认识{look}的{veg}了。 |
|  | 每种{veg}我都见过吗？ | 我只认识我见过的东西。 |
|  | 我漏掉了哪些{veg}？ | {look}的也是{veg}。 |

The levels below are kept as they were.

Names: `{veg}`: the robot's vegetable. `{colour}`: the first colour of it the robot never saw.

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | Why are some plants dry? | I'd never seen {colour} {veg+s}. | The new vegetable beside the ones it knew |
|  | Did I water every {veg}? | Now I know {colour} {veg+s} too. |  |
|  | Why is that {veg} so dry? | {colour} ones are {veg+s} too. |  |
| 2 | Which colours haven't I seen? | Now I know those colours too. | The vegetables it knows now, every colour |
|  | Which {veg+s} did I miss? | Now {colour} {veg+s} get water too. |  |
|  | Are there more {veg} colours? | There are many {veg} colours. |  |
| 3 | What am I missing? | I learn from what I've seen. | Every colour it was shown |
|  | Which {veg+s} have I never seen? | Now I've seen {colour} {veg+s} too. |  |
|  | Why do I skip some {veg+s}? | New examples taught me more {veg+s}. |  |
| Top | Which kinds am I missing? | More kinds help me get it right. | Every colour it was shown |
|  | How many {veg} colours are there? | Now I know every {veg} colour. |  |
|  | Can I water every {veg} now? | Many colours help me get it right. |  |

## 5. Dress the doll (testing and fixing)

**Play space (since 30 Dec 2026, `play_testing.gd`):** the world opens as a dressing room. Each wish is a trip under
the weather the robot is least ready for, and five test dolls must come out right. `{day}`: that weather (`day_sun`,
`day_rain`, `day_snow`). Key `play_testing`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Am I ready for {day}? | Now I know clothes for {day}. |
|  | Will my dolls be cosy there? | Now I know. Tests show my mistakes. |
|  | Can you test what I learned? | Now I know. Better examples fix me. |
| MS | Saya sedia untuk {day}? | Sekarang saya tahu baju untuk {day}. |
|  | Anak patung saya selesa di sana? | Sekarang saya tahu. Ujian tunjuk silap saya. |
|  | Boleh kamu uji apa saya belajar? | Sekarang saya tahu. Contoh baik betulkan saya. |
| ZH | 我准备好过{day}了吗？ | 现在我知道{day}穿什么了。 |
|  | 我的娃娃在那里会舒服吗？ | 现在我知道了，测试能找出我的错。 |
|  | 你能测试我学到的吗？ | 现在我知道了，更好的例子能改正我。 |

The levels below are kept as they were.

Names: `{day}`: the weather it was never shown (round 1). `{piece}`, `{piece2}`: the pieces it was never shown (rounds 2, 3).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | Did I dress them right? | Now I know clothes for {day}. | Its test lamps: amber at first, then all green |
|  | Are my dolls ready for today? | Testing showed me what {day} need. |  |
|  | Shall we test my dolls? | I tested, you fixed {day} clothes. |  |
| 2 | Is a piece missing? | Now I know: {piece} for {day}. | The piece the kids showed it |
|  | Which doll looks unsure? | Testing helped me find {piece}. |  |
|  | What does each doll need? | Now I pack {piece} for {day}. |  |
| 3 | How do I get better? | Now I know: test, fix, test again. | Test lamps getting greener row by row |
|  | Is anything missing this time? | Now I know {piece} and {piece2}. |  |
|  | Can we test again and again? | Each test helped me fix more. |  |
| Top | Am I ready for every weather? | Now I'm ready. Testing helped me. | A doll for every weather, dressed right |
|  | Sun, rain and snow. Am I ready? | Now every doll is dressed right. |  |
|  | What if the weather changes? | I tested and learned every weather. |  |

## 6. Train ride (prediction)

**Play space (since 30 Dec 2026, `play_next.gd`):** the toy train goes round from the first second. Each wish is a
pattern of shapes for the train, a little harder each time. No names. Key `play_next`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Can you start a pattern for me? | Now I know. I guess from patterns. |
|  | Shall I finish your pattern train? | Now I know how to finish it. |
|  | What comes next on the train? | Now I know what comes next. |
| MS | Boleh kamu mulakan corak untuk saya? | Sekarang saya tahu. Saya teka dari corak. |
|  | Boleh saya habiskan kereta api corak kamu? | Sekarang saya tahu cara habiskannya. |
|  | Apa seterusnya di kereta api? | Sekarang saya tahu apa seterusnya. |
| ZH | 你能帮我开始一个规律吗？ | 现在我知道了，我从规律去猜。 |
|  | 我来接完你的规律火车好吗？ | 现在我知道怎么接完了。 |
|  | 火车上接下来是什么？ | 现在我知道接下来是什么了。 |

The levels below are kept as they were.

Names: `{s1}`, `{s2}`: the two shapes of the first pattern (level 1).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | What comes next? | Now I know. It's a pattern. | A pattern of shapes, then a "?" turning into the right shape |
|  | {s1}, {s2}... what comes next? | I see the {s1} and {s2} pattern. |  |
|  | Is there a pattern here? | Patterns repeat. Now I see them. |  |
| 2 | Can I guess the next wagon? | Patterns help me guess what's next. | The train with its stars, the last ones all starred |
|  | Which wagon comes next? | I guessed it from your pattern. |  |
|  | Can you make a pattern for me? | Your pattern taught me what's next. |  |
| 3 | Can I finish your pattern? | I guess from what I saw. | The kids' wagons, then the robot's |
|  | Shall I finish your train? | I finished it from your pattern. |  |
|  | What would come after yours? | Now I know. Patterns help me guess. |  |
| Top | Can I guess long patterns? | Now I know long patterns too. | The long pattern |
|  | A long train! What comes next? | Long patterns repeat too. I see. |  |
|  | More shapes now. Can I keep up? | I found the long train's pattern. |  |

## 7. Robot puppy (learning by trying)

**Play space (since 30 Dec 2026, `play_trying.gd`):** the world opens as a playroom rug. Each wish is a tricky spot
for the treat, and the pup must reach it by a short way. No names. Key `play_trying`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Can the puppy reach that treat? | Now I know. Treats teach the way. |
|  | Where should the treat go? | It tried, got treats, got quicker. |
|  | Can the puppy learn the way there? | Now I know. Each try teaches more. |
| MS | Boleh anak anjing sampai ke ganjaran itu? | Sekarang saya tahu. Ganjaran ajar jalannya. |
|  | Ganjaran itu patut pergi ke mana? | Ia cuba, dapat ganjaran, jadi cepat. |
|  | Boleh anak anjing belajar jalan ke sana? | Sekarang saya tahu. Setiap cubaan ajar lagi. |
| ZH | 小狗能拿到那里的奖励吗？ | 现在我知道了，奖励教它认路。 |
|  | 奖励要放在哪里呢？ | 它试一试，得到奖励，越来越快。 |
|  | 小狗能学会去那里的路吗？ | 现在我知道了，每次尝试都学到更多。 |

The levels below are kept as they were.

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | How does the puppy find the treat? | Trying again and again helps it learn. | The way it learned, as arrows to the treat |
|  | Where is the treat, puppy? | Treats show it the right way. |  |
|  | Can the puppy learn the way? | Each try taught it a little more. |  |
| 2 | Can the puppy miss the puddles? | It remembers what worked. | The way round the puddles |
|  | Puddles! Which way now, puppy? | It learned the dry way by trying. |  |
|  | How does the puppy stay dry? | It tried, and it remembered. |  |
| 3 | The treat moved! Now what? | It learns again by trying. | The new way to the moved treat |
|  | Oh! Where did the treat go? | It tried again and found it. |  |
|  | Can the puppy find the new spot? | New spot, new tries. It learned. |  |
| Top | Can it find the long way? | Now I know. AI learns by trying. | The long way it found |
|  | A long way! Can the puppy do it? | Many tries found the long way. |  |
|  | So many puddles. Which way? | Trying and treats taught it the way. |  |

## 8. Rock pool (yes or no questions)

**Play space (since 30 Dec 2026, `play_questions.gd`):** the rock pool flows from the first second. Each wish is a set
of sea animals, each wanting its own pool. `{a}`: the wish's first animal. Key `play_questions`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Which question splits them? | Now I know. Yes or no sorts them. |
|  | Where does the {a} live? | Now I know which question splits them. |
|  | Can you show me who lives where? | Now I know. Your examples showed me. |
| MS | Soalan mana yang asingkan mereka? | Sekarang saya tahu. Ya atau tidak asingkan mereka. |
|  | {a} tinggal di mana? | Sekarang saya tahu soalan yang asingkan mereka. |
|  | Boleh kamu tunjuk siapa tinggal di mana? | Sekarang saya tahu. Contoh kamu tunjuk saya. |
| ZH | 哪个问题能分开它们？ | 现在我知道了，是或否能分开它们。 |
|  | {a}住在哪里？ | 现在我知道哪个问题能分开它们了。 |
|  | 你能告诉我谁住在哪里吗？ | 现在我知道了，是你的例子教我的。 |

The levels below are kept as they were.

Names: `{a}`, `{b}`, `{c}`: the sea animals in the pools (levels 1, 2).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | How do I sort these animals? | Now I know. One yes-or-no question. | The fork with its question and an animal each way |
|  | {a} or {b}? How can I tell? | One question tells {a} from {b}. |  |
|  | Which pool is for the {a}? | A yes-or-no question sorted them. |  |
| 2 | Three animals. Which questions? | Questions in a row sort lots. | The two forks and their questions |
|  | {a}, {b}, {c}. How do I sort them? | Two questions sorted all three. |  |
|  | Can questions sort three animals? | One question, then another. I see. |  |
| 3 | Can I pick the questions? | I picked them from your examples. | The question path it picked |
|  | Which question should I ask first? | Your pools showed me what to ask. |  |
|  | Can I learn questions from you? | Your examples taught me good questions. |  |
| Top | Can questions sort four animals? | Now I know. Questions help AI decide. | The whole question path |
|  | Four animals! Which questions now? | A few questions sorted all four. |  |
|  | How do I decide where they go? | I ask questions, one by one. |  |

## 9. Busy road (tiny helpers vote)

**Play space (since 30 Dec 2026, `play_helpers.gd`):** the road is busy from the first second. Each wish is one
vehicle (later two or three) for the helpers to send home. `{vehicle}`: the wish's first vehicle (`veh_<kind>`).
`{home}`: where it goes (`home_road`, `home_sky`, `home_sea`). Both are added by the play space. Key `play_helpers`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Where do {vehicle+s} go? | Now I know: {vehicle+s} go {home}. |
|  | Which helper knows {vehicle+s}? | Now I know. Tiny helpers vote together. |
|  | Can my helpers spot {vehicle+s}? | When I was wrong, my wires changed. |
| MS | {vehicle} pergi ke mana? | Sekarang saya tahu: {vehicle} pergi ke {home}. |
|  | Pembantu mana kenal {vehicle}? | Sekarang saya tahu. Pembantu kecil mengundi bersama. |
|  | Boleh pembantu saya kenal {vehicle}? | Bila saya salah, wayar saya berubah. |
| ZH | {vehicle}去哪里？ | 现在我知道了：{vehicle}去{home}。 |
|  | 哪个小帮手认识{vehicle}？ | 现在我知道了，小帮手一起投票。 |
|  | 我的小帮手能认出{vehicle}吗？ | 我错了，我的线就变一变。 |

The levels below are kept as they were.

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | How does my helper spot flyers? | Each wire is a little vote. | The helper with its wires: thick, thin or none |
|  | Which ones can fly, helper? | The wires helped it spot flyers. |  |
|  | How do the wires help? | Thick wires count more. I see. |  |
| 2 | Can three helpers work together? | Tiny helpers vote together. | The three helpers with their wires |
|  | Road, sky or sea. Who knows? | Each helper votes. Together they know. |  |
|  | Where does each one go? | Three little votes make one answer. |  |
| 3 | Are my wires right? | Your fixes made my wires better. | The wires it set |
|  | Can you fix my wires? | Now my wires are right. |  |
|  | Which wire should change? | Small changes made better votes. |  |
| Top | Can the helpers get all ten? | Many tiny votes make one answer. | All the helpers lit up |
|  | So many! Can my helpers sort them? | All the little votes worked together. |  |
|  | Who goes on the road? | Many helpers, one good answer. |  |

## 10. Pet show (AI can be wrong)

**Play space (since 30 Dec 2026, `play_mistakes.gd`):** the pet parade walks round the show ring from the first
second. Three kinds of wish, a new one each time, each with its own lines (below). No names.

Wish: a pet with its tag, to check. Key `play_mistakes_check`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Did I tag the pets right? | Now I know. Checks catch my mistakes. |
|  | Can you check my tags? | AI can be wrong. You checked. |
|  | Are my pet tags right? | Now I know. People check my work. |
| MS | Betulkah tanda haiwan saya? | Sekarang saya tahu. Semakan jumpa silap saya. |
|  | Boleh kamu periksa tanda saya? | AI boleh silap. Kamu sudah periksa. |
|  | Tanda haiwan saya betul? | Sekarang saya tahu. Manusia periksa kerja saya. |
| ZH | 我给宠物标对了吗？ | 现在我知道了，检查能找到我的错。 |
|  | 你能检查我的名牌吗？ | AI 会出错，你帮我检查了。 |
|  | 我的宠物名牌对吗？ | 现在我知道了，人来检查我的工作。 |

Wish: a pet with a "?" tag, one it doesn't know. Key `play_mistakes_ask`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | I don't know these pets. Do you? | Now I know. I can ask when unsure. |
|  | Who are these new pets? | It's OK to say "I don't know". |
|  | What is this pet? | Now I know them. You told me. |
| MS | Saya tak kenal haiwan ini. Kamu kenal? | Sekarang saya tahu. Saya boleh tanya. |
|  | Siapa haiwan baru ini? | Tak apa cakap "Saya tak tahu". |
|  | Haiwan apa ini? | Sekarang saya kenal. Kamu beritahu saya. |
| ZH | 这些宠物我不认识，你认识吗？ | 现在我知道了，不确定就可以问。 |
|  | 这些新宠物是谁？ | 说“我不知道”也没关系。 |
|  | 这是什么宠物？ | 现在我认识了，是你告诉我的。 |

Wish: a photo with a wrong label. Key `play_mistakes_photo`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Are my photos named right? | Now I know. Good examples matter. |
|  | Is one of my photos wrong? | Wrong examples made wrong tags. |
|  | Did I learn these right? | Now I know. You fixed my examples. |
| MS | Betulkah nama gambar saya? | Sekarang saya tahu. Contoh yang betul penting. |
|  | Ada gambar saya yang salah? | Contoh salah buat tanda salah. |
|  | Betulkah saya belajar ini? | Sekarang saya tahu. Kamu betulkan contoh saya. |
| ZH | 我的照片名字对吗？ | 现在我知道了，好例子很重要。 |
|  | 我有照片标错了吗？ | 错的例子，带来错的名牌。 |
|  | 这些我学对了吗？ | 现在我知道了，你改好了我的例子。 |

The levels below are kept as they were.

Names: `{pet}`: the pet in the photo with the wrong name; `{tag}`: the name it had (level 2).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | Did I tag the pets right? | Checking helps me get it right. | A pet with its tag fixed and a tick |
|  | Are my name tags right? | You checked, and now they're right. |  |
|  | Can you check my tags? | Your checks fixed my tags. |  |
| 2 | Is one name wrong? | Now I know. Good examples matter. | The photo with its right name |
|  | Did I learn {tag+s} right? | Oh, that photo shows a {pet}. |  |
|  | Do all my {tag} photos match? | Now the {pet} photo has its name. |  |
| 3 | What are these pets? | It's OK to say "I don't know". | A "?" pet, then the right name |
|  | I'm not sure about these. Are you? | When I'm unsure, I can ask. |  |
|  | Who are these new pets? | You told me. Now I know them. |  |
| Top | Who checks my answers? | People check my answers. | The pets, all named right |
|  | So many pets! Can you help me? | With your help, every name is right. |  |
|  | Which names should I check? | People help AI get it right. |  |

## 11. Flower meadow (finding groups)

**Play space (since 30 Dec 2026, `play_groups.gd`):** the world opens as a meadow. Each wish is 2 or 3 loops showing
how the robot wants the plants grouped this time. `{way}`: that way (`groups_way_colour`, `groups_way_shape`,
`groups_way_size`, `groups_way_type`, added by the play space). Key `play_groups`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Which plants go together? | Now I know. I found groups myself. |
|  | By {way}? Which plants go together? | Now I know. I grouped by {way}. |
|  | How many groups? Which way? | Now I know. Many ways to group. |
| MS | Pokok mana pergi bersama? | Sekarang saya tahu. Saya jumpa kumpulan sendiri. |
|  | Ikut {way}? Pokok mana sekumpulan? | Sekarang saya tahu. Saya kumpul ikut {way}. |
|  | Berapa kumpulan? Ikut cara mana? | Sekarang saya tahu. Banyak cara untuk kumpul. |
| ZH | 哪些植物是一组？ | 现在我知道了，我自己找到了分组。 |
|  | 按{way}？哪些植物是一组？ | 现在我知道了，我按{way}分了组。 |
|  | 分几组？按什么分？ | 现在我知道了，分组有很多方法。 |

The levels below are kept as they were.

Names: `{plant}`: one of the plants (level 1). `{c1}`, `{c2}`: the two colours (level 3).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | Which plants are alike? | Now I know. Alike things make groups. | The kids' loops |
|  | Which plants go with the {plant}? | Every {plant} is in one group. |  |
|  | Can you loop the ones that match? | You found groups. Now I can too. |  |
| 2 | How many groups should I find? | I found groups without names. | Its own loops |
|  | How many loops should I draw? | The right number made good groups. |  |
|  | Can I group them by myself? | I grouped them with no names. |  |
| 3 | Colour or shape? | Different clues make different groups. | The same plants grouped two ways |
|  | {c1} and {c2}. Colour or shape? | Both ways work. Colour or shape. |  |
|  | Can I group them two ways? | Now I know two ways to group. |  |
| Top | Can I find the groups myself? | Now I know. AI can find groups. | Its loops |
|  | More plants! How should I group them? | I found the groups by myself. |  |
|  | Shape groups or colour groups? | Same plants, two kinds of groups. |  |

## 12. Art table (recognising drawings)

**Play space (since 30 Dec 2026, `play_draw.gd`):** the world opens as an art table. Each wish is a doodle the robot
wants to see; from the fourth wish it asks for two at once (its own lines, below). `{d1}`, `{d2}`: the doodle with "a"
or "an" in English (`pd_a_<doodle>`, added by the play space; Malay and Chinese say just its name). `{n1}`, `{n2}`:
the doodle's name.

Wish: one doodle. Key `play_draw`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Can you show me {d1}? | Now I know {n1+s}. |
|  | What does {d1} look like? | Your drawings taught me {n1+s}. |
|  | Will you draw {d1} for me? | I only know what I've seen. |
| MS | Boleh kamu tunjukkan saya {n1}? | Sekarang saya kenal {n1}. |
|  | {n1} rupanya macam mana? | Lukisan kamu ajar saya {n1}. |
|  | Boleh kamu lukis {n1} untuk saya? | Saya cuma kenal apa yang saya lihat. |
| ZH | 你能给我看{n1}吗？ | 现在我认识{n1}了。 |
|  | {n1}长什么样？ | 你的画教会我认{n1}。 |
|  | 你能为我画{n1}吗？ | 我只认识我见过的东西。 |

Wish: two doodles. Key `play_draw2`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | Can I see {d1} and {d2}? | Now I know {n1+s} and {n2+s}. |
|  | What do {n1+s} and {n2+s} look like? | Your drawings taught me both. |
|  | Will you draw {d1} and {d2}? | I only know what I've seen. |
| MS | Boleh saya lihat {n1} dan {n2}? | Sekarang saya kenal {n1} dan {n2}. |
|  | {n1} dan {n2} rupa macam mana? | Lukisan kamu ajar saya kedua-duanya. |
|  | Boleh kamu lukis {n1} dan {n2}? | Saya cuma kenal apa yang saya lihat. |
| ZH | 能给我看{n1}和{n2}吗？ | 现在我认识{n1}和{n2}了。 |
|  | {n1}和{n2}长什么样？ | 你的画教会我认这两样。 |
|  | 你能画{n1}和{n2}吗？ | 我只认识我见过的东西。 |

The levels below are kept as they were.

Names: `{d1}`, `{d2}`: the new doodles (level 3, top).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | What do these pictures look like? | Your drawings help me learn. | The traced pictures, small |
|  | Can you trace these for me? | Your lines taught me these pictures. |  |
|  | How do I draw these? | I learned from every line you drew. |  |
| 2 | Can I guess your drawing? | I guess from drawings I learned. | A kid's drawing and its guess |
|  | What did you draw? | I matched it to drawings I know. |  |
|  | Is it the one I think? | Your drawings helped me guess. |  |
| 3 | What else can I learn to draw? | New examples teach me new things. | The new doodles it learned |
|  | Can I learn the {d1} and the {d2}? | Now I know the {d1} and the {d2}. |  |
|  | What does the {d1} look like? | New drawings taught me the {d1}. |  |
| Top | Can I learn new doodles? | Now I know new doodles. | Every doodle it knows |
|  | Can I learn the {d1} and the {d2}? | Now I can guess the {d1} too. |  |
|  | More doodles! Can I keep learning? | Every drawing teaches me something new. |  |

## 13. Make a critter (making something new)

**Play space (since 30 Dec 2026, `play_make.gd`):** the world opens as a hatchery. Each wish is a critter that isn't
on the shelf; a dot fills for each part of it the robot has seen. When it tries a wish too soon and gets it wrong, it
says an oops line (the last column). No names. Key `play_make`.

| | Question (a new wish) | Answer (the wish comes true) | Oops (it tried and missed) |
|---|---|---|---|
| EN | Can we make this new one? | Now I know. It came from yours. | Hmm. I haven't seen that yet. |
|  | Can I make a new critter? | I made it from what I saw. | I can only use what I've seen. |
|  | What can I make from yours? | I only mix what I've seen. | Hmm. Can you show me that one? |
| MS | Boleh kita buat yang baru ini? | Sekarang saya tahu. Ia datang daripada makhluk kamu. | Hmm. Saya belum nampak itu. |
|  | Boleh saya buat makhluk baru? | Saya buat daripada apa yang saya nampak. | Saya cuma boleh guna apa yang saya nampak. |
|  | Apa saya boleh buat daripada makhluk kamu? | Saya cuma campur apa yang saya nampak. | Hmm. Boleh kamu tunjuk yang itu? |
| ZH | 我们能做出这只新的吗？ | 现在我知道了，它来自你的小怪物。 | 嗯，我还没见过那个。 |
|  | 我能做一只新的小怪物吗？ | 我用我见过的做出来了。 | 我只能用我见过的。 |
|  | 用你的小怪物我能做什么？ | 我只会把见过的混在一起。 | 嗯，你能给我看看那个吗？ |

The levels below are kept as they were.

Names: `{paint}`: the first wish's colour (level 2). `{hat}`: the first wish's hat, if it has one (level 3).

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | What if I mix two critters? | Now I know. Mixing makes new ones. | Two critters, a plus, the new critter |
|  | Which two should I mix? | A new critter, made from yours. |  |
|  | What will hatch if I mix? | It's new, but it looks like yours. |  |
| 2 | Can I make these wishes? | I make them from what I've seen. | The wish and the critter that hatched |
|  | Can I make a {paint} critter? | Your {paint} critter helped me make it. |  |
|  | A wish for {paint}! How? | I mixed {paint} from your critters. |  |
| 3 | Can hats mix too? | Hats mix too, from your examples. | The mix with a hat |
|  | Can I make one with a {hat}? | The {hat} came from your critters. |  |
|  | Where does a {hat} come from? | Mixing gave the new one a {hat}. |  |
| Top | Can I make all six wishes? | AI makes new things from examples. | The critters it made |
|  | Six wishes! Can we make them all? | Every new one came from yours. |  |
|  | So many wishes. Where do I start? | Your examples made every new one. |  |

## 14. Picnic (suggestions)

**Play space (since 30 Dec 2026, `play_suggest.gd`):** the picnic is laid out from the start. Each wish is a kind of
food the robot wants to suggest (cold, bread, hot or sweet); each "yes, please" fills a dot. No names. Key
`play_suggest`.

| | Question (a new wish) | Answer (the wish comes true) |
|---|---|---|
| EN | What food do you like? | Now I know what you like. |
|  | Can I suggest something you like? | Your yes and no taught me. |
|  | What shall I suggest next? | Friends like you helped me suggest. |
| MS | Kamu suka makanan apa? | Sekarang saya tahu apa kamu suka. |
|  | Boleh saya cadang benda yang kamu suka? | Ya dan tidak kamu ajar saya. |
|  | Apa saya patut cadang lepas ini? | Kawan macam kamu bantu saya cadang. |
| ZH | 你喜欢什么食物？ | 现在我知道你喜欢什么了。 |
|  | 我能推荐你喜欢的东西吗？ | 你的要和不要教会了我。 |
|  | 下一个我推荐什么好呢？ | 和你像的朋友帮我推荐。 |

The levels below are kept as they were.

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | What food do you like? | Now I know what food you like. | A kid's food, then the alike food it suggested |
|  | What's on your picnic mat? | I suggested food like yours. |  |
|  | Can I guess what you'd like? | Your food helped me suggest more. |  |
| 2 | Who likes what you like? | Friends like you help me suggest. | Two mats alike, and the food it passed on |
|  | Which friend is like you? | Alike friends help me suggest food. |  |
|  | What would your friends pick? | Friends who match help me suggest. |  |
| 3 | What if you don't like it? | "No thanks" teaches me too. | A food crossed out, and a better one |
|  | Did I get it right? | Your yes and no both teach me. |  |
|  | Is this one for you? | Now I know what to skip. |  |
| Top | Can I learn what you like? | Your yes and no teach me. | The food kids said yes to |
|  | New food! What will you like? | Now my suggestions fit you better. |  |
|  | Shall I suggest something? | I learn more with every answer. |  |

## 15. Toy room (train your own robot)

Toy room was already a play space (`game_free.gd`) before the others; its lines are the ones below.

No levels and never won: the question as it opens, the answer once the kids have taught it 3 things.

| Level | Question (start) | Answer (win) | Thought picture |
|---|---|---|---|
| 1 | Can I guess from just a few? | Now I can guess the rest. | The things they taught it |
|  | Can you teach me a few things? | A few examples, and I guessed more. |  |
|  | Which ones are alike? | You taught some. I guessed the rest. |  |
---

## Malay and Chinese

Written 29 Dec 2026 from the English above (Malay says "kamu", never "anda"). The game's own words for things are
kept: petunjuk / 线索 (clue), ganjaran / 奖励 (reward), makhluk / 小怪物 (critter), contoh / 例子 (example). Each
level's three wordings are in the same order as in English.

The play spaces' lines have their Malay and Chinese in their own tables, in each world's section above.

### 1. Two cooks

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Macam mana nak buat sandwic? | Saya guna {new}. Saya belajar daripada kamu. | 三明治怎么做？ | 我用了{new}，是跟你学的。 |
|  | Boleh tunjuk saya satu sandwic? | Sandwic kamu ajar saya. Saya guna {new}. | 可以给我看一个三明治吗？ | 你的三明治教了我，我用了{new}。 |
|  | Apa ada dalam sandwic? | {new} pun sesuai, macam kamu punya. | 三明治里放什么？ | {new}也可以，跟你的一样。 |
| 2 | Boleh tukang masak peraturan buat yang baru? | Contoh bantu saya buat yang baru. | 规则厨师会做新的吗？ | 例子帮我做出新的。 |
|  | Kalau ada yang habis? | Saya guna {new}. Jenisnya sama. | 如果有东西用完了呢？ | 我用了{new}，是同一类的。 |
|  | Tukang masak mana boleh buat yang baru? | Contoh ajar saya. {new} pun boleh. | 哪个厨师能做新的？ | 例子教了我，{new}也行。 |
| 3 | Siapa betulkan kad tukang masak itu? | Sekarang saya tahu. Orang yang tulis peraturan. | 谁来改规则厨师的卡片？ | 现在我知道了，规则是人写的。 |
|  | Tukang masak peraturan tersekat. Kenapa? | Sekarang saya tahu. Kadnya tiada {new}. | 规则厨师卡住了，为什么？ | 现在我知道了，它的卡片上没有{new}。 |
|  | Siapa boleh tolong tukang masak peraturan? | Kamu tulis {new} pada kadnya. | 谁能帮规则厨师？ | 你把{new}写在它的卡片上了。 |
| Top (the job) | Ada pelanggan! Saya patut buat apa? | Minta dengan jelas bantu saya buat betul. | 有客人！我该做什么？ | 说清楚，我就能做对。 |
|  | Kafe sudah buka. Mereka nak apa? | Kamu minta, saya buat, kamu semak. | 咖啡馆开门了，他们要什么？ | 你来点，我来做，你来检查。 |
|  | Boleh beritahu saya pesanannya? | Sekarang saya tahu. Orang semak apa AI buat. | 可以告诉我点了什么吗？ | 现在我知道了，人会检查AI做的东西。 |
| (job) | Guessed: Ada yang tiada, jadi saya teka. | Mix-up: Oh, nampak sama. Saya betulkan. | 有的没说，我就猜了。 | 哦，它们很像。我来改。 |

### 2. Fruit shop

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Buah mana satu epal? | Sekarang saya kenal epal daripada contoh kamu. | 哪个水果是苹果？ | 看了你的例子，现在我认识苹果了。 |
|  | Boleh tunjuk saya epal? | Oh, semua ini epal. | 可以给我看看苹果吗？ | 我明白了，这些都是苹果。 |
|  | Ini epal, atau bukan? | Saya belajar epal daripada pemberian kamu. | 这是苹果吗？ | 你给我的，教我认识了苹果。 |
| 2 | Robot mana akan belajar lebih? | Lebih banyak contoh, lebih banyak saya belajar. | 哪个机器人学得更多？ | 例子越多，我学得越多。 |
|  | Satu robot tidur. Siapa belajar lebih? | Lebih banyak contoh bantu robot. | 一个机器人睡着了，谁学得多？ | 看得越多，机器人学得越好。 |
|  | Berapa epal patut saya tengok? | Sekarang saya tahu. Lebih banyak lebih baik. | 我该看多少个苹果？ | 现在我知道了，越多越好。 |
| 3 | Apa patut saya jual? | Sekarang saya kenal {rule}. | 我该卖什么？ | 现在我认识{rule}了。 |
|  | Kedai saya patut jual apa hari ini? | Kamu pilih {rule}, jadi saya belajar. | 我的店今天卖什么？ | 你选了{rule}，我就学会了。 |
|  | Peraturan mana patut saya belajar? | Saya belajar apa kamu pilih. Hari ini, {rule}. | 我该学哪个规则？ | 你选什么我就学什么，今天是{rule}。 |
| 4 | Macam mana nak pandu di jalan ini? | Sekarang saya tahu. Saya tengok kamu pandu. | 这条路怎么开？ | 现在我会了，我看你开的。 |
|  | Boleh tunjuk saya cara memandu? | Saya pandu macam kamu tunjuk. | 可以教我怎么开车吗？ | 我照你教的开了。 |
|  | Kereta buah saya patut ke mana? | Saya tiru cara kamu pandu, sedikit demi sedikit. | 我的小车该往哪儿开？ | 我一步一步学你开车。 |
| 5 | Gerakan apa untuk {weather}? | Sekarang saya tahu gerakan untuk {weather}. | {weather}用什么动作？ | 现在我知道{weather}的动作了。 |
|  | Macam mana nak buat {weather}? | Gerakan kamu buat {weather} sekarang. | 怎样变出{weather}？ | 现在你的动作能变出{weather}了。 |
|  | Boleh tunjuk cara buat {weather}? | Saya ingat gerakan yang kamu tunjuk. | 可以教我怎么变出{weather}吗？ | 我记得你教的动作。 |
| Top | Boleh saya belajar keempat-empat cuaca? | Sekarang saya tahu keempat-empatnya. Contoh membantu. | 我能学会四种天气吗？ | 四种我都会了，例子帮了我。 |
|  | Empat cuaca. Boleh saya buat semua? | Lebih banyak gerakan ajar saya lebih banyak cuaca. | 四种天气，我都能变出来吗？ | 动作越多，我会的天气越多。 |
|  | Hujan, matahari, pelangi, salji. Gerakan mana? | Saya belajar setiap gerakan kamu. | 雨、太阳、彩虹、雪，用哪个动作？ | 你教的每个动作我都学会了。 |

### 3. Bug hunt

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Macam mana nak cari {bug}? | Sekarang saya tahu. Petunjuk cari {bug}. | 我怎么找出{bug}？ | 现在我知道了，线索帮我找到{bug}。 |
|  | Yang mana satu {bug}? | Oh, petunjuk itu tunjuk {bug}. | 哪一只是{bug}？ | 我明白了，那个线索指出了{bug}。 |
|  | Macam mana nak kenal {bug}? | Sekarang saya tahu petunjuk {bug}. | 我怎么认出{bug}？ | 现在我知道{bug}的线索了。 |
| 2 | Warna petunjuk yang bagus? | Sekarang saya cari petunjuk yang lebih baik. | 颜色是好线索吗？ | 现在我会找更好的线索。 |
|  | Adakah {colour} bermakna {bug}? | {colour} bukan petunjuknya. Sekarang saya faham. | {colour}就是{bug}吗？ | {colour}不是线索，现在我懂了。 |
|  | Petunjuk mana tunjuk {bug}? | Sekarang saya tengok lebih daripada warna. | 哪个线索能找出{bug}？ | 现在我不只看颜色了。 |
| 3 | Cukupkah satu petunjuk? | Sekarang saya tahu. Dua petunjuk bekerjasama. | 一个线索够吗？ | 现在我知道了，两个线索一起用。 |
|  | Macam mana nak cari {bug} sekarang? | Dua petunjuk sama-sama cari {bug}. | 现在我怎么找出{bug}？ | 两个线索一起找到了{bug}。 |
|  | Petunjuk mana tunjuk {bug}? | Oh, {bug} perlukan dua petunjuk. | 哪些线索能找出{bug}？ | 我明白了，找{bug}要两个线索。 |
| Top | Dua petunjuk mana yang penting? | Sekarang saya tahu petunjuk mana yang penting. | 哪两个线索最重要？ | 现在我知道哪些线索重要了。 |
|  | Dua petunjuk mana cari {bug}? | Sekarang saya tahu dua petunjuk {bug}. | 哪两个线索能找出{bug}？ | 现在我知道{bug}的两个线索了。 |
|  | Boleh kita cari petunjuk {bug}? | Petunjuk bagus bantu saya cari {bug}. | 我们能找到{bug}的线索吗？ | 好线索帮我找到{bug}。 |

### 4. Robot gardener

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Kenapa ada pokok yang kering? | Saya tak pernah nampak {veg} {colour}. | 为什么有些植物干了？ | 我从没见过{colour}的{veg}。 |
|  | Sudahkah saya siram semua {veg}? | Sekarang saya kenal {veg} {colour} juga. | 每个{veg}我都浇水了吗？ | 现在我也认识{colour}的{veg}了。 |
|  | Kenapa {veg} itu kering? | Yang {colour} pun {veg} juga. | 那个{veg}为什么干了？ | {colour}的也是{veg}。 |
| 2 | Warna apa yang saya belum nampak? | Sekarang saya kenal warna itu juga. | 哪些颜色我没见过？ | 现在那些颜色我也认识了。 |
|  | {veg} mana yang saya terlepas? | Sekarang {veg} {colour} pun dapat air. | 我漏了哪些{veg}？ | 现在{colour}的{veg}也有水喝了。 |
|  | Ada lagi warna {veg}? | Ada banyak warna {veg}. | {veg}还有别的颜色吗？ | {veg}有很多种颜色。 |
| 3 | Apa yang saya terlepas? | Saya belajar daripada apa yang saya nampak. | 我漏了什么？ | 我从见过的东西里学习。 |
|  | {veg} mana yang saya tak pernah nampak? | Sekarang saya dah nampak {veg} {colour}. | 哪些{veg}我从没见过？ | 现在我见过{colour}的{veg}了。 |
|  | Kenapa saya tertinggal sesetengah {veg}? | Contoh baru ajar saya lebih banyak {veg}. | 为什么我漏掉了一些{veg}？ | 新例子让我认识更多{veg}。 |
| Top | Jenis apa yang saya terlepas? | Lebih banyak jenis bantu saya jadi betul. | 我漏了哪些种类？ | 种类越多，我越能做对。 |
|  | Ada berapa warna {veg}? | Sekarang saya tahu semua warna {veg}. | {veg}有几种颜色？ | 现在我认识每种颜色的{veg}了。 |
|  | Boleh saya siram semua {veg} sekarang? | Banyak warna bantu saya jadi betul. | 现在我能给每个{veg}浇水吗？ | 颜色越多，我越能做对。 |

### 5. Dress the doll

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Betulkah saya pakaikan mereka? | Sekarang saya tahu baju untuk {day}. | 我给他们穿对了吗？ | 现在我知道{day}穿什么了。 |
|  | Anak patung saya sedia untuk hari ini? | Ujian tunjuk apa yang {day} perlukan. | 我的娃娃准备好了吗？ | 测试让我知道{day}要穿什么。 |
|  | Jom uji anak patung saya? | Saya uji, kamu betulkan baju {day}. | 我们来测试我的娃娃吧？ | 我测试，你帮我改好了{day}的衣服。 |
| 2 | Ada bahagian yang hilang? | Sekarang saya tahu: {piece} untuk {day}. | 少了一件吗？ | 现在我知道了：{day}要用{piece}。 |
|  | Anak patung mana nampak tak selesa? | Ujian bantu saya jumpa {piece}. | 哪个娃娃不舒服？ | 测试帮我找到了{piece}。 |
|  | Apa yang setiap anak patung perlukan? | Sekarang saya bawa {piece} untuk {day}. | 每个娃娃需要什么？ | 现在{day}我会带上{piece}。 |
| 3 | Macam mana saya boleh jadi lebih baik? | Sekarang saya tahu: uji, betulkan, uji lagi. | 我怎样变得更好？ | 现在我知道了：测试，改正，再测试。 |
|  | Ada apa-apa yang tertinggal kali ini? | Sekarang saya tahu {piece} dan {piece2}. | 这次少了什么吗？ | 现在我知道{piece}和{piece2}了。 |
|  | Boleh kita uji lagi dan lagi? | Setiap ujian bantu saya baiki lagi. | 我们能一次又一次测试吗？ | 每次测试都帮我改得更好。 |
| Top | Saya sedia untuk semua cuaca? | Sekarang saya sedia. Ujian membantu saya. | 我准备好应对所有天气了吗？ | 现在我准备好了，测试帮了我。 |
|  | Panas, hujan dan salji. Saya sedia? | Sekarang semua anak patung berpakaian betul. | 晴天、雨天、雪天，我准备好了吗？ | 现在每个娃娃都穿对了。 |
|  | Kalau cuaca berubah? | Saya uji dan belajar setiap cuaca. | 如果天气变了呢？ | 我测试过，学会了每种天气。 |

### 6. Train ride

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Apa yang seterusnya? | Sekarang saya tahu. Ia satu corak. | 接下来是什么？ | 现在我知道了，这是一个规律。 |
|  | {s1}, {s2}... apa seterusnya? | Saya nampak corak {s1} dan {s2}. | {s1}、{s2}……接下来是什么？ | 我看出了{s1}和{s2}的规律。 |
|  | Ada corak di sini? | Corak berulang. Sekarang saya nampak. | 这里有规律吗？ | 规律会重复，现在我看出来了。 |
| 2 | Boleh saya teka gerabak seterusnya? | Corak bantu saya teka yang seterusnya. | 我能猜出下一节车厢吗？ | 规律帮我猜下一个。 |
|  | Gerabak mana seterusnya? | Saya teka daripada corak kamu. | 下一节车厢是什么？ | 我从你的规律猜出来了。 |
|  | Boleh buat corak untuk saya? | Corak kamu ajar saya apa seterusnya. | 可以给我排一个规律吗？ | 你的规律教我下一个是什么。 |
| 3 | Boleh saya habiskan corak kamu? | Saya teka daripada apa yang saya nampak. | 我能接完你的规律吗？ | 我从看到的去猜。 |
|  | Boleh saya habiskan kereta api kamu? | Saya habiskan dengan corak kamu. | 我来接完你的火车好吗？ | 我照你的规律接完了。 |
|  | Apa datang selepas yang kamu buat? | Sekarang saya tahu. Corak bantu saya teka. | 你的后面接什么？ | 现在我知道了，规律帮我猜。 |
| Top | Boleh saya teka corak panjang? | Sekarang saya tahu corak panjang juga. | 我能猜长的规律吗？ | 现在长的规律我也会了。 |
|  | Kereta api panjang! Apa seterusnya? | Corak panjang pun berulang. Saya faham. | 好长的火车！接下来是什么？ | 长的规律也会重复，我懂了。 |
|  | Lebih banyak bentuk. Boleh saya ikut? | Saya jumpa corak kereta api panjang. | 形状更多了，我跟得上吗？ | 我找到了长火车的规律。 |

### 7. Robot puppy

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Macam mana anak anjing cari ganjaran? | Cuba dan cuba lagi bantu ia belajar. | 小狗怎么找到奖励？ | 一次又一次尝试，帮它学会。 |
|  | Di mana ganjaran, anak anjing? | Ganjaran tunjuk jalan yang betul. | 小狗，奖励在哪里？ | 奖励告诉它哪条路对。 |
|  | Boleh anak anjing belajar jalannya? | Setiap cubaan ajar ia sedikit lagi. | 小狗能学会这条路吗？ | 每试一次，它就多学一点。 |
| 2 | Boleh anak anjing elak lopak? | Ia ingat apa yang berjaya. | 小狗能避开水坑吗？ | 它记得什么有用。 |
|  | Lopak! Jalan mana sekarang, anak anjing? | Ia belajar jalan kering dengan mencuba. | 有水坑！小狗，走哪边？ | 它试着试着，学会了走干的路。 |
|  | Macam mana anak anjing tak basah? | Ia mencuba, dan ia ingat. | 小狗怎样才不会弄湿？ | 它试过了，也记住了。 |
| 3 | Ganjaran dah pindah! Sekarang? | Ia belajar lagi dengan mencuba. | 奖励换地方了！怎么办？ | 它再试一次来学。 |
|  | Eh! Ganjaran pergi mana? | Ia cuba lagi dan jumpa. | 咦！奖励去哪儿了？ | 它再试一次，找到了。 |
|  | Boleh anak anjing cari tempat baru? | Tempat baru, cubaan baru. Ia belajar. | 小狗能找到新地方吗？ | 新地方，再试试，它学会了。 |
| Top | Boleh ia cari jalan yang jauh? | Sekarang saya tahu. AI belajar dengan mencuba. | 它能找到远路吗？ | 现在我知道了，AI 靠尝试来学。 |
|  | Jalan jauh! Boleh anak anjing buat? | Banyak cubaan jumpa jalan jauh. | 好远的路！小狗能做到吗？ | 试了很多次，找到了远路。 |
|  | Banyak lopak. Jalan mana? | Cubaan dan ganjaran ajar ia jalannya. | 好多水坑，走哪边？ | 尝试和奖励教会了它。 |

### 8. Rock pool

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Macam mana nak asingkan haiwan ini? | Sekarang saya tahu. Satu soalan ya atau tidak. | 这些动物怎么分？ | 现在我知道了，一个是或否的问题。 |
|  | {a} atau {b}? Macam mana nak tahu? | Satu soalan bezakan {a} dan {b}. | {a}还是{b}？我怎么分？ | 一个问题就能分开{a}和{b}。 |
|  | Kolam mana untuk {a}? | Soalan ya atau tidak asingkan mereka. | {a}去哪个水池？ | 一个是或否的问题分开了它们。 |
| 2 | Tiga haiwan. Soalan mana? | Soalan berturut-turut asingkan banyak. | 三只动物，问什么？ | 一个接一个的问题能分很多。 |
|  | {a}, {b}, {c}. Macam mana nak asingkan? | Dua soalan asingkan ketiga-tiganya. | {a}、{b}、{c}，怎么分？ | 两个问题分开了三只。 |
|  | Boleh soalan asingkan tiga haiwan? | Satu soalan, kemudian satu lagi. Saya faham. | 问题能分开三只动物吗？ | 一个问题接一个问题，我懂了。 |
| 3 | Boleh saya pilih soalannya? | Saya pilih daripada contoh kamu. | 我能自己选问题吗？ | 我从你的例子里选的。 |
|  | Soalan mana patut saya tanya dulu? | Kolam kamu tunjuk soalan mana nak tanya. | 我先问哪个问题？ | 你的水池告诉我该问什么。 |
|  | Boleh saya belajar soalan daripada kamu? | Contoh kamu ajar saya soalan yang bagus. | 我能从你这里学会问问题吗？ | 你的例子教我问好问题。 |
| Top | Boleh soalan asingkan empat haiwan? | Sekarang saya tahu. Soalan bantu AI memutuskan. | 问题能分开四只动物吗？ | 现在我知道了，问题帮 AI 做决定。 |
|  | Empat haiwan! Soalan mana sekarang? | Beberapa soalan asingkan keempat-empatnya. | 四只动物！现在问什么？ | 几个问题就分开了四只。 |
|  | Macam mana saya pilih ke mana mereka pergi? | Saya tanya soalan, satu demi satu. | 我怎么决定它们去哪里？ | 我一个一个地问问题。 |

### 9. Busy road

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Macam mana pembantu saya kenal yang terbang? | Setiap wayar ialah satu undian kecil. | 我的小帮手怎么认出会飞的？ | 每根线都是一小票。 |
|  | Yang mana boleh terbang, pembantu? | Wayar bantu ia kenal yang terbang. | 小帮手，哪些会飞？ | 这些线帮它认出会飞的。 |
|  | Macam mana wayar membantu? | Wayar tebal lebih dikira. Saya faham. | 这些线有什么用？ | 粗的线算得更多，我懂了。 |
| 2 | Boleh tiga pembantu bekerjasama? | Pembantu kecil mengundi bersama. | 三个小帮手能一起合作吗？ | 小帮手一起投票。 |
|  | Jalan, langit atau laut. Siapa tahu? | Setiap pembantu mengundi. Bersama mereka tahu. | 路上、天上还是海里？谁知道？ | 每个小帮手投一票，一起就知道了。 |
|  | Setiap satu pergi ke mana? | Tiga undian kecil jadi satu jawapan. | 每一个去哪里？ | 三张小票合成一个答案。 |
| 3 | Betulkah wayar saya? | Pembetulan kamu jadikan wayar saya lebih baik. | 我的线连对了吗？ | 你的修改让我的线更好了。 |
|  | Boleh kamu betulkan wayar saya? | Sekarang wayar saya betul. | 你能帮我修好线吗？ | 现在我的线连对了。 |
|  | Wayar mana patut ditukar? | Perubahan kecil buat undian lebih baik. | 哪根线该改？ | 小小的改动让投票更好。 |
| Top | Boleh pembantu dapat kesemua sepuluh? | Banyak undian kecil jadi satu jawapan. | 小帮手能认出全部十个吗？ | 很多小票，合成一个答案。 |
|  | Banyaknya! Boleh pembantu saya asingkan? | Semua undian kecil bekerjasama. | 好多啊！小帮手能分好吗？ | 所有小票一起合作。 |
|  | Siapa pergi ke jalan? | Banyak pembantu, satu jawapan bagus. | 谁走马路？ | 很多小帮手，一个好答案。 |

### 10. Pet show

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Betulkah tanda nama haiwan saya? | Semakan kamu bantu saya jadi betul. | 我给宠物标对了吗？ | 检查帮我做对。 |
|  | Betulkah tanda nama saya? | Kamu periksa, dan sekarang betul. | 我的名牌对吗？ | 你检查过，现在都对了。 |
|  | Boleh kamu periksa tanda saya? | Semakan kamu betulkan tanda saya. | 你能检查我的名牌吗？ | 你的检查改好了我的名牌。 |
| 2 | Ada satu nama yang salah? | Sekarang saya tahu. Contoh yang betul penting. | 有一个名字错了吗？ | 现在我知道了，好例子很重要。 |
|  | Betulkah saya belajar {tag}? | Oh, gambar itu {pet}. | 我学对{tag}了吗？ | 哦，那张照片是{pet}。 |
|  | Semua gambar {tag} saya sama? | Sekarang gambar {pet} ada nama betul. | 我的{tag}照片都一样吗？ | 现在{pet}的照片名字对了。 |
| 3 | Haiwan apa ini? | Tak apa cakap "Saya tak tahu". | 这些是什么宠物？ | 说“我不知道”也没关系。 |
|  | Saya tak pasti. Kamu pasti? | Bila tak pasti, saya boleh tanya. | 这些我不确定，你知道吗？ | 不确定的时候，我可以问。 |
|  | Siapa haiwan baru ini? | Kamu beritahu. Sekarang saya kenal. | 这些新宠物是谁？ | 你告诉了我，现在我认识它们了。 |
| Top | Siapa periksa jawapan saya? | Manusia periksa jawapan saya. | 谁检查我的答案？ | 人来检查我的答案。 |
|  | Banyaknya haiwan! Boleh tolong saya? | Dengan bantuan kamu, semua nama betul. | 好多宠物！你能帮我吗？ | 有你帮忙，每个名字都对了。 |
|  | Nama mana patut saya periksa? | Manusia bantu AI jadi betul. | 我该检查哪些名字？ | 人帮助 AI 做对。 |

### 11. Flower meadow

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Pokok mana yang sama? | Sekarang saya tahu. Yang sama jadi kumpulan. | 哪些植物很像？ | 现在我知道了，像的东西放一组。 |
|  | Pokok mana sama dengan {plant}? | Semua {plant} dalam satu kumpulan. | 哪些植物和{plant}是一组？ | 所有{plant}都在一组里。 |
|  | Boleh kamu bulatkan yang sama? | Kamu jumpa kumpulan. Sekarang saya pun boleh. | 你能把一样的圈起来吗？ | 你找到了分组，现在我也会了。 |
| 2 | Berapa kumpulan patut saya cari? | Saya jumpa kumpulan tanpa nama. | 我该找几个组？ | 没有名字，我也找到了分组。 |
|  | Berapa gelung patut saya lukis? | Nombor yang betul buat kumpulan bagus. | 我该画几个圈？ | 圈数对了，分组就好了。 |
|  | Boleh saya kumpulkan sendiri? | Saya kumpulkan tanpa nama. | 我能自己分组吗？ | 没有名字，我也分好了。 |
| 3 | Warna atau bentuk? | Petunjuk lain, kumpulan lain. | 颜色还是形状？ | 线索不同，分组也不同。 |
|  | {c1} dan {c2}. Warna atau bentuk? | Dua-dua cara boleh. Warna atau bentuk. | {c1}和{c2}，按颜色还是形状？ | 两种分法都对：颜色或形状。 |
|  | Boleh saya kumpulkan dua cara? | Sekarang saya tahu dua cara kumpul. | 我能用两种方法分组吗？ | 现在我知道两种分组方法了。 |
| Top | Boleh saya cari kumpulan sendiri? | Sekarang saya tahu. AI boleh cari kumpulan. | 我能自己找出分组吗？ | 现在我知道了，AI 会自己分组。 |
|  | Lebih banyak pokok! Macam mana nak kumpul? | Saya jumpa kumpulan sendiri. | 更多植物！我该怎么分组？ | 我自己找到了分组。 |
|  | Kumpulan bentuk atau warna? | Pokok sama, dua jenis kumpulan. | 按形状还是按颜色分？ | 同样的植物，两种分组。 |

### 12. Art table

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Gambar ini rupa macam apa? | Lukisan kamu bantu saya belajar. | 这些画是什么样子？ | 你的画帮我学习。 |
|  | Boleh kamu surih ini untuk saya? | Garisan kamu ajar saya gambar ini. | 你能帮我描这些画吗？ | 你描的线教会我这些画。 |
|  | Macam mana nak lukis ini? | Saya belajar daripada setiap garisan kamu. | 这些怎么画？ | 你画的每一笔我都学了。 |
| 2 | Boleh saya teka lukisan kamu? | Saya teka daripada lukisan yang saya belajar. | 我能猜出你画的吗？ | 我从学过的画里猜。 |
|  | Kamu lukis apa? | Saya padankan dengan lukisan yang saya tahu. | 你画了什么？ | 我把它和我认识的画对比。 |
|  | Betulkah apa yang saya fikir? | Lukisan kamu bantu saya teka. | 是我想的那个吗？ | 你的画帮我猜。 |
| 3 | Apa lagi saya boleh belajar lukis? | Contoh baru ajar saya benda baru. | 我还能学画什么？ | 新例子教我新东西。 |
|  | Boleh saya belajar {d1} dan {d2}? | Sekarang saya kenal {d1} dan {d2}. | 我能学会{d1}和{d2}吗？ | 现在我认识{d1}和{d2}了。 |
|  | {d1} rupa macam mana? | Lukisan baru ajar saya {d1}. | {d1}长什么样？ | 新的画教会我{d1}。 |
| Top | Boleh saya belajar lukisan baru? | Sekarang saya tahu lukisan baru. | 我能学新的涂鸦吗？ | 现在我会新的涂鸦了。 |
|  | Boleh saya belajar {d1} dan {d2}? | Sekarang saya boleh teka {d1} juga. | 我能学会{d1}和{d2}吗？ | 现在我也能猜出{d1}了。 |
|  | Lebih banyak lukisan! Boleh saya terus belajar? | Setiap lukisan ajar saya benda baru. | 更多涂鸦！我能继续学吗？ | 每幅画都教我新东西。 |

### 13. Make a critter

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Kalau saya campur dua makhluk? | Sekarang saya tahu. Campuran buat yang baru. | 两只小怪物混在一起会怎样？ | 现在我知道了，混一混就有新的。 |
|  | Dua mana patut saya campur? | Makhluk baru, daripada makhluk kamu. | 我该混哪两只？ | 一只新的小怪物，来自你的。 |
|  | Apa akan menetas kalau saya campur? | Ia baru, tapi macam makhluk kamu. | 混在一起会孵出什么？ | 它是新的，但像你的。 |
| 2 | Boleh saya buat hajat ini? | Saya buat daripada apa yang saya nampak. | 我能做出这些愿望吗？ | 我用见过的东西来做。 |
|  | Boleh saya buat makhluk {paint}? | Makhluk {paint} kamu bantu saya. | 我能做出{paint}的小怪物吗？ | 你的{paint}小怪物帮了我。 |
|  | Hajat {paint}! Macam mana? | Saya campur {paint} daripada makhluk kamu. | 想要{paint}的！怎么做？ | 我用你的小怪物混出了{paint}。 |
| 3 | Topi pun boleh dicampur? | Topi pun boleh campur, daripada contoh kamu. | 帽子也能混吗？ | 帽子也能混，来自你的例子。 |
|  | Boleh saya buat yang ada {hat}? | {hat} itu datang daripada makhluk kamu. | 我能做一只戴{hat}的吗？ | {hat}来自你的小怪物。 |
|  | {hat} datang dari mana? | Campuran beri yang baru {hat}. | {hat}从哪里来？ | 混合让新的小怪物有了{hat}。 |
| Top | Boleh saya buat keenam-enam hajat? | AI buat benda baru daripada contoh. | 我能做出全部六个愿望吗？ | AI 用例子做出新东西。 |
|  | Enam hajat! Boleh kita buat semua? | Setiap yang baru datang daripada kamu punya. | 六个愿望！我们都能做出来吗？ | 每只新的都来自你的。 |
|  | Banyak hajat. Saya mula di mana? | Contoh kamu buat setiap yang baru. | 好多愿望，我从哪里开始？ | 你的例子做出了每一只新的。 |

### 14. Picnic

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Kamu suka makanan apa? | Sekarang saya tahu makanan kesukaan kamu. | 你喜欢什么食物？ | 现在我知道你喜欢什么了。 |
|  | Apa ada atas tikar kamu? | Saya cadang makanan macam kamu punya. | 你的野餐垫上有什么？ | 我推荐了和你的一样的食物。 |
|  | Boleh saya teka apa kamu suka? | Makanan kamu bantu saya cadang lagi. | 我能猜你喜欢什么吗？ | 你的食物帮我推荐更多。 |
| 2 | Siapa suka apa yang kamu suka? | Kawan macam kamu bantu saya cadang. | 谁和你喜欢一样的？ | 和你像的朋友帮我推荐。 |
|  | Kawan mana macam kamu? | Kawan yang serupa bantu saya cadang. | 哪个朋友和你像？ | 相像的朋友帮我推荐食物。 |
|  | Apa kawan kamu akan pilih? | Kawan yang sepadan bantu saya cadang. | 你的朋友会选什么？ | 相配的朋友帮我推荐。 |
| 3 | Kalau kamu tak suka? | "Tak nak" pun mengajar saya. | 不喜欢的话呢？ | “不用了”也能教我。 |
|  | Betulkah cadangan saya? | Ya dan tidak kamu sama-sama ajar saya. | 我推荐得对吗？ | 你的要和不要都在教我。 |
|  | Ini untuk kamu? | Sekarang saya tahu apa nak langkau. | 这个适合你吗？ | 现在我知道该跳过什么了。 |
| Top | Boleh saya belajar apa kamu suka? | Ya dan tidak kamu mengajar saya. | 我能学会你喜欢什么吗？ | 你的要和不要教会了我。 |
|  | Makanan baru! Apa kamu suka? | Sekarang cadangan saya lebih sesuai. | 新食物！你会喜欢什么？ | 现在我的推荐更适合你了。 |
|  | Nak saya cadang sesuatu? | Saya belajar lagi dengan setiap jawapan. | 要我推荐点什么吗？ | 每个回答都让我学得更多。 |

### 15. Toy room

| Level | Malay question | Malay answer | Chinese question | Chinese answer |
|---|---|---|---|---|
| 1 | Boleh saya teka daripada sikit saja? | Sekarang saya boleh teka yang lain. | 只看几个我能猜吗？ | 现在其余的我也能猜了。 |
|  | Boleh kamu ajar saya sedikit? | Sedikit contoh, dan saya teka lagi. | 你能教我几样东西吗？ | 几个例子，我就猜出更多了。 |
|  | Yang mana sama? | Kamu ajar sedikit. Saya teka yang lain. | 哪些是一样的？ | 你教了几个，其余的我猜出来了。 |
---

## Names

What the {slots} can say (`TalkLines.NAMES`; the ids are the game's own). English plurals, where not just an "s",
in brackets. Colours are named by hue, as a child would (`TalkLines.colour_id`).

| Id | English | Malay | Chinese |
|---|---|---|---|
| red | red | merah | 红色 |
| orange | orange | oren | 橙色 |
| yellow | yellow | kuning | 黄色 |
| green | green | hijau | 绿色 |
| blue | blue | biru | 蓝色 |
| purple | purple | ungu | 紫色 |
| pink | pink | merah jambu | 粉红色 |
| white | white | putih | 白色 |
| brown | brown | coklat | 棕色 |
| bread | bread (bread) | roti | 面包 |
| lettuce | lettuce (lettuce) | daun salad | 生菜 |
| cucumber | cucumber | timun | 黄瓜 |
| tomato | tomato (tomatoes) | tomato | 番茄 |
| pepper | pepper | lada benggala | 甜椒 |
| cheese | cheese (cheese) | keju | 芝士 |
| egg | egg | telur | 鸡蛋 |
| chicken | chicken (chicken) | ayam | 鸡肉 |
| fish | fish (fish) | ikan | 鱼 |
| jam | jam (jam) | jem | 果酱 |
| honey | honey (honey) | madu | 蜂蜜 |
| banana | banana | pisang | 香蕉 |
| strawberry | strawberry (strawberries) | strawberi | 草莓 |
| rule_red | red fruit | buah merah | 红色的水果 |
| rule_round | round fruit | buah bulat | 圆圆的水果 |
| rule_leaf | fruit with a leaf | buah berdaun | 有叶子的水果 |
| w_rain | rain | hujan | 雨 |
| w_sun | sunshine | cahaya matahari | 阳光 |
| w_rainbow | a rainbow | pelangi | 彩虹 |
| w_snow | snow | salji | 雪 |
| carrot | carrot | lobak merah | 胡萝卜 |
| corn | corn (corn) | jagung | 玉米 |
| peapod | pea pod | kacang pis | 豌豆 |
| pumpkin | pumpkin | labu | 南瓜 |
| mushroom | mushroom | cendawan | 蘑菇 |
| broccoli | broccoli (broccoli) | brokoli | 西兰花 |
| potato | potato (potatoes) | kentang | 马铃薯 |
| eggplant | eggplant | terung | 茄子 |
| onion | onion | bawang | 洋葱 |
| cabbage | cabbage | kubis | 包菜 |
| radish | radish (radishes) | lobak | 萝卜 |
| day_sun | sunny days | hari panas | 晴天 |
| day_rain | rainy days | hari hujan | 雨天 |
| day_snow | snowy days | hari bersalji | 下雪天 |
| sunhat | a sun hat | topi matahari | 遮阳帽 |
| tshirt | a T-shirt | baju-T | T恤 |
| sandals | sandals | sandal | 凉鞋 |
| rainhat | a rain hat | topi hujan | 雨帽 |
| raincoat | a raincoat | baju hujan | 雨衣 |
| wellies | rain boots | but hujan | 雨靴 |
| woolhat | a wool hat | topi bulu | 毛线帽 |
| puffycoat | a puffy coat | kot tebal | 羽绒服 |
| snowboots | snow boots | but salji | 雪靴 |
| ladybird | ladybird | kumbang kura-kura | 瓢虫 |
| bee | bee | lebah | 蜜蜂 |
| butterfly | butterfly (butterflies) | rama-rama | 蝴蝶 |
| caterpillar | caterpillar | ulat | 毛毛虫 |
| snail | snail | siput | 蜗牛 |
| beetle | beetle | kumbang | 甲虫 |
| ant | ant | semut | 蚂蚁 |
| dragonfly | dragonfly (dragonflies) | pepatung | 蜻蜓 |
| grasshopper | grasshopper | belalang | 蚱蜢 |
| firefly | firefly (fireflies) | kelip-kelip | 萤火虫 |
| spider | spider | labah-labah | 蜘蛛 |
| pillbug | pill bug | serangga bola | 西瓜虫 |
| star | star | bintang | 星星 |
| heart | heart | hati | 爱心 |
| moon | moon | bulan | 月亮 |
| circle | circle | bulatan | 圆形 |
| square | square | segi empat | 正方形 |
| triangle | triangle | segi tiga | 三角形 |
| diamond | diamond | wajik | 菱形 |
| oval | oval | bujur | 椭圆形 |
| hexagon | hexagon | heksagon | 六边形 |
| plus | plus (pluses) | tambah | 加号 |
| arrow | arrow | anak panah | 箭头 |
| drop | drop | titisan | 水滴 |
| crab | crab | ketam | 螃蟹 |
| octopus | octopus (octopuses) | sotong kurita | 章鱼 |
| jellyfish | jellyfish (jellyfish) | obor-obor | 水母 |
| starfish | starfish (starfish) | tapak sulaiman | 海星 |
| whale | whale | ikan paus | 鲸鱼 |
| seahorse | seahorse | kuda laut | 海马 |
| shell | shell | cengkerang | 贝壳 |
| dolphin | dolphin | lumba-lumba | 海豚 |
| shrimp | shrimp (shrimp) | udang | 虾 |
| pufferfish | pufferfish (pufferfish) | ikan buntal | 河豚 |
| stingray | stingray | ikan pari | 魟鱼 |
| dog | dog | anjing | 狗 |
| cat | cat | kucing | 猫 |
| bunny | bunny (bunnies) | arnab | 兔子 |
| goldfish | goldfish (goldfish) | ikan emas | 金鱼 |
| bird | bird | burung | 小鸟 |
| turtle | turtle | kura-kura | 乌龟 |
| hamster | hamster | hamster | 仓鼠 |
| parrot | parrot | burung kakak tua | 鹦鹉 |
| mouse | mouse (mice) | tikus | 老鼠 |
| lizard | lizard | cicak | 蜥蜴 |
| frog | frog | katak | 青蛙 |
| hedgehog | hedgehog | landak | 刺猬 |
| daisy | daisy (daisies) | bunga daisi | 雏菊 |
| tulip | tulip | tulip | 郁金香 |
| sunflower | sunflower | bunga matahari | 向日葵 |
| mapleleaf | maple leaf (maple leaves) | daun mapel | 枫叶 |
| roundleaf | round leaf (round leaves) | daun bulat | 圆叶子 |
| longleaf | long leaf (long leaves) | daun panjang | 长叶子 |
| rose | rose | bunga ros | 玫瑰 |
| cactus | cactus (cactuses) | kaktus | 仙人掌 |
| clover | clover | semanggi | 三叶草 |
| fern | fern | paku pakis | 蕨 |
| bluebell | bluebell | bunga loceng biru | 风铃草 |
| oakleaf | oak leaf (oak leaves) | daun oak | 橡树叶 |
| house | house | rumah | 房子 |
| tree | tree | pokok | 树 |
| umbrella | umbrella | payung | 雨伞 |
| kite | kite | layang-layang | 风筝 |
| cup | cup | cawan | 杯子 |
| key | key | kunci | 钥匙 |
| sun | sun | matahari | 太阳 |
| rainbow | rainbow | pelangi | 彩虹 |
| hat | hat | topi | 帽子 |
| sock | sock | stoking | 袜子 |
| book | book | buku | 书 |
| clock | clock | jam | 时钟 |
| hat_party | party hat | topi parti | 派对帽 |
| hat_flower | flower hat | topi bunga | 花帽 |
| hat_bow | bow | reben | 蝴蝶结 |
| grey | grey | kelabu | 灰色 |

### Names the play spaces add

Each play space adds its own names in its script (`TalkLines.add_names`). English plurals, where not just an "s", in
brackets.

| Id | English | Malay | Chinese |
|---|---|---|---|
| c_colour | colour | warna | 颜色 |
| c_size | size | saiz | 大小 |
| c_spots | spots | bintik | 斑点 |
| c_stripes | stripes | jalur | 条纹 |
| c_wings | wings | sayap | 翅膀 |
| c_legs | legs | kaki | 腿 |
| c_shell | shell | cengkerang | 壳 |
| pm_tiny | tiny | kecil | 小小 |
| pm_big | big | besar | 大大 |
| pm_long | long | panjang | 长长 |
| pm_round | round | bulat | 圆圆 |
| veh_bus | bus (buses) | bas | 巴士 |
| veh_bike | bike | basikal | 自行车 |
| veh_tractor | tractor | traktor | 拖拉机 |
| veh_train | train | kereta api | 火车 |
| veh_plane | plane | kapal terbang | 飞机 |
| veh_boat | boat | perahu | 船 |
| veh_scooter | scooter | skuter | 滑板车 |
| veh_firetruck | fire engine | kereta bomba | 消防车 |
| veh_van | van | van | 面包车 |
| veh_helicopter | helicopter | helikopter | 直升机 |
| veh_hotair | hot-air balloon | belon udara panas | 热气球 |
| veh_submarine | submarine | kapal selam | 潜水艇 |
| home_road | on the road | jalan raya | 马路上 |
| home_sky | in the sky | langit | 天上 |
| home_sea | to sea | laut | 海里 |
| groups_way_colour | colour | warna | 颜色 |
| groups_way_shape | shape | bentuk | 形状 |
| groups_way_size | size | saiz | 大小 |
| groups_way_type | flower or leaf | bunga atau daun | 花或叶 |

`pd_a_<doodle>` (world 12): the doodle's name with "a" or "an" in English (a house, an umbrella); Malay and Chinese
use the plain name from the table above.

---

## Open questions for review

- Do the questions and answers read right? Every line is at most 8 words (a few play-space answers are 8, or 9 with a long name filled in).
- Should the robot's name appear ("Pebble"), or just "I"?
