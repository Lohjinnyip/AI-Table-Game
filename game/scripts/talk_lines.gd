class_name TalkLines
extends RefCounted
## The robot's goal and lesson lines for every level (RobotTalk; docs/ROBOT-TALK.md has them with the thought pictures,
## for review). Keys: "<world id>.<level>" ("top" for the stage that repeats at the end). EN, MS ("kamu", never "anda")
## and ZH share keys; a language missing a line falls back to English.
## The user, 29 Dec 2026: "go with both, name things and vary the wording. then it must be the same answer as the
## variation of the stage answer. example the stage should be apple then it should display the question of what is
## apple". So a part may be a list of wordings, one picked as the level opens (BeltLevel.talk_pictures); the lesson
## uses the goal's wording number. {slots} in a line are filled with this round's things (NAMES).

## Lines and names a world keeps in its own script (the play spaces, 30 Dec 2026: each world's file says its own
## lines, so the worlds being built at once never edit this file together). Same shape as LINES and NAMES; a key or
## id here never replaces one in LINES or NAMES. Register them with add() and add_names() before talk_pictures.
static var more := {}
static var more_names := {}


static func add(key: String, entry: Dictionary) -> void:
	more[key] = entry


static func add_names(names: Dictionary) -> void:
	more_names.merge(names)


static func _entry(key: String) -> Dictionary:
	return LINES[key] if LINES.has(key) else more.get(key, {})


const LINES := {
	# The intro, once a visit, before the first world's first question (the user, 29 Dec 2026: kids must learn what AI
	# is, how to use it and how to teach it; picked "a short intro, once"). Its thought picture: examples go in, the
	# robot learns, an answer comes out (BeltLevel._intro_thought).
	"intro": {"say": {"en": "I'm an AI. I learn from examples.", "ms": "Saya AI. Saya belajar daripada contoh.",
		"zh": "我是AI，我从例子中学习。"}},
	"rules.1": {
		"goal": [
			{"en": "How do I make a sandwich?", "ms": "Macam mana nak buat sandwic?", "zh": "三明治怎么做？"},
			{"en": "Can you show me a sandwich?", "ms": "Boleh tunjuk saya satu sandwic?", "zh": "可以给我看一个三明治吗？"},
			{"en": "What goes in a sandwich?", "ms": "Apa ada dalam sandwic?", "zh": "三明治里放什么？"}],
		"lesson": [
			{"en": "I used {new}. I learned from you.", "ms": "Saya guna {new}. Saya belajar daripada kamu.", "zh": "我用了{new}，是跟你学的。"},
			{"en": "Your sandwich taught me. I used {new}.", "ms": "Sandwic kamu ajar saya. Saya guna {new}.", "zh": "你的三明治教了我，我用了{new}。"},
			{"en": "{new} fits, just like yours.", "ms": "{new} pun sesuai, macam kamu punya.", "zh": "{new}也可以，跟你的一样。"}]},
	"rules.2": {
		"goal": [
			{"en": "Can the rule cook make new ones?", "ms": "Boleh tukang masak peraturan buat yang baru?", "zh": "规则厨师会做新的吗？"},
			{"en": "What if something runs out?", "ms": "Kalau ada yang habis?", "zh": "如果有东西用完了呢？"},
			{"en": "Which cook can make a new one?", "ms": "Tukang masak mana boleh buat yang baru?", "zh": "哪个厨师能做新的？"}],
		"lesson": [
			{"en": "Examples help me make new ones.", "ms": "Contoh bantu saya buat yang baru.", "zh": "例子帮我做出新的。"},
			{"en": "I used {new}. It's the same kind.", "ms": "Saya guna {new}. Jenisnya sama.", "zh": "我用了{new}，是同一类的。"},
			{"en": "Examples taught me. {new} works too.", "ms": "Contoh ajar saya. {new} pun boleh.", "zh": "例子教了我，{new}也行。"}]},
	"rules.3": {
		"goal": [
			{"en": "Who fixes the rule cook's card?", "ms": "Siapa betulkan kad tukang masak itu?", "zh": "谁来改规则厨师的卡片？"},
			{"en": "The rule cook is stuck. Why?", "ms": "Tukang masak peraturan tersekat. Kenapa?", "zh": "规则厨师卡住了，为什么？"},
			{"en": "Who can help the rule cook?", "ms": "Siapa boleh tolong tukang masak peraturan?", "zh": "谁能帮规则厨师？"}],
		"lesson": [
			{"en": "Now I know. People write the rules.", "ms": "Sekarang saya tahu. Orang yang tulis peraturan.", "zh": "现在我知道了，规则是人写的。"},
			{"en": "Now I know. Its card had no {new}.", "ms": "Sekarang saya tahu. Kadnya tiada {new}.", "zh": "现在我知道了，它的卡片上没有{new}。"},
			{"en": "You wrote {new} on its card.", "ms": "Kamu tulis {new} pada kadnya.", "zh": "你把{new}写在它的卡片上了。"}]},
	# The top stage is the job (the user, 29 Dec 2026: kids learn how to USE AI): the robot serves customers; kids ask
	# on its ticket and check what it makes. "guess" and "fix" are said during play (once a visit).
	"rules.top": {
		"goal": [
			{"en": "A customer! What should I make?", "ms": "Ada pelanggan! Saya patut buat apa?", "zh": "有客人！我该做什么？"},
			{"en": "The cafe is open. What do they want?", "ms": "Kafe sudah buka. Mereka nak apa?", "zh": "咖啡馆开门了，他们要什么？"},
			{"en": "Can you tell me the order?", "ms": "Boleh beritahu saya pesanannya?", "zh": "可以告诉我点了什么吗？"}],
		"lesson": [
			{"en": "Clear asks help me make it right.", "ms": "Minta dengan jelas bantu saya buat betul.", "zh": "说清楚，我就能做对。"},
			{"en": "You asked, I made, you checked.", "ms": "Kamu minta, saya buat, kamu semak.", "zh": "你来点，我来做，你来检查。"},
			{"en": "Now I know. People check AI's work.", "ms": "Sekarang saya tahu. Orang semak apa AI buat.", "zh": "现在我知道了，人会检查AI做的东西。"}],
		"guess": {"en": "Some was missing, so I guessed.", "ms": "Ada yang tiada, jadi saya teka.", "zh": "有的没说，我就猜了。"},
		"fix": {"en": "Oh, they look alike. I'll fix it.", "ms": "Oh, nampak sama. Saya betulkan.", "zh": "哦，它们很像。我来改。"}},

	"training.1": {
		"goal": [
			{"en": "Which fruit is an apple?", "ms": "Buah mana satu epal?", "zh": "哪个水果是苹果？"},
			{"en": "Can you show me apples?", "ms": "Boleh tunjuk saya epal?", "zh": "可以给我看看苹果吗？"},
			{"en": "Is this an apple, or not?", "ms": "Ini epal, atau bukan?", "zh": "这是苹果吗？"}],
		"lesson": [
			{"en": "Now I know apples from your examples.", "ms": "Sekarang saya kenal epal daripada contoh kamu.", "zh": "看了你的例子，现在我认识苹果了。"},
			{"en": "I see. These are all apples.", "ms": "Oh, semua ini epal.", "zh": "我明白了，这些都是苹果。"},
			{"en": "I learned apples from what you gave.", "ms": "Saya belajar epal daripada pemberian kamu.", "zh": "你给我的，教我认识了苹果。"}]},
	# World 2 as a play space (level_shop_play.gd): the fruit the robot wants to learn changes each wish.
	"shop_play": {
		"goal": [
			{"en": "Can you show me {fruit+s}?", "ms": "Boleh tunjuk saya {fruit}?", "zh": "可以给我看看{fruit}吗？"},
			{"en": "Which ones are {fruit+s}?", "ms": "Yang mana satu {fruit}?", "zh": "哪些是{fruit}？"},
			{"en": "I want to learn {fruit+s}.", "ms": "Saya nak belajar kenal {fruit}.", "zh": "我想认识{fruit}。"}],
		"lesson": [
			{"en": "Now I know {fruit+s} from your examples.", "ms": "Sekarang saya kenal {fruit} daripada contoh kamu.", "zh": "看了你的例子，现在我认识{fruit}了。"},
			{"en": "I see. These are all {fruit+s}.", "ms": "Oh, semua ini {fruit}.", "zh": "我明白了，这些都是{fruit}。"},
			{"en": "I learned {fruit+s} from what you gave.", "ms": "Saya belajar {fruit} daripada pemberian kamu.", "zh": "你给我的，教我认识了{fruit}。"}]},
	"training.2": {
		"goal": [
			{"en": "Which robot will learn more?", "ms": "Robot mana akan belajar lebih?", "zh": "哪个机器人学得更多？"},
			{"en": "One robot naps. Who learns more?", "ms": "Satu robot tidur. Siapa belajar lebih?", "zh": "一个机器人睡着了，谁学得多？"},
			{"en": "How many apples should I see?", "ms": "Berapa epal patut saya tengok?", "zh": "我该看多少个苹果？"}],
		"lesson": [
			{"en": "More examples help me learn more.", "ms": "Lebih banyak contoh, lebih banyak saya belajar.", "zh": "例子越多，我学得越多。"},
			{"en": "Seeing more examples helps a robot.", "ms": "Lebih banyak contoh bantu robot.", "zh": "看得越多，机器人学得越好。"},
			{"en": "Now I know. More is better.", "ms": "Sekarang saya tahu. Lebih banyak lebih baik.", "zh": "现在我知道了，越多越好。"}]},
	"training.3": {
		"goal": [
			{"en": "What should I sell?", "ms": "Apa patut saya jual?", "zh": "我该卖什么？"},
			{"en": "What should my shop sell today?", "ms": "Kedai saya patut jual apa hari ini?", "zh": "我的店今天卖什么？"},
			{"en": "Which rule should I learn?", "ms": "Peraturan mana patut saya belajar?", "zh": "我该学哪个规则？"}],
		"lesson": [
			{"en": "Now I know {rule}.", "ms": "Sekarang saya kenal {rule}.", "zh": "现在我认识{rule}了。"},
			{"en": "You picked {rule}, so I learned it.", "ms": "Kamu pilih {rule}, jadi saya belajar.", "zh": "你选了{rule}，我就学会了。"},
			{"en": "I learn what you pick. Today, {rule}.", "ms": "Saya belajar apa kamu pilih. Hari ini, {rule}.", "zh": "你选什么我就学什么，今天是{rule}。"}]},
	"training.4": {
		"goal": [
			{"en": "How do I drive this road?", "ms": "Macam mana nak pandu di jalan ini?", "zh": "这条路怎么开？"},
			{"en": "Can you show me how to drive?", "ms": "Boleh tunjuk saya cara memandu?", "zh": "可以教我怎么开车吗？"},
			{"en": "Where should my cart go?", "ms": "Kereta buah saya patut ke mana?", "zh": "我的小车该往哪儿开？"}],
		"lesson": [
			{"en": "Now I know. I watched you drive.", "ms": "Sekarang saya tahu. Saya tengok kamu pandu.", "zh": "现在我会了，我看你开的。"},
			{"en": "I drove just like you showed me.", "ms": "Saya pandu macam kamu tunjuk.", "zh": "我照你教的开了。"},
			{"en": "I copied your driving, step by step.", "ms": "Saya tiru cara kamu pandu, sedikit demi sedikit.", "zh": "我一步一步学你开车。"}]},
	"training.5": {
		"goal": [
			{"en": "What's the move for {weather}?", "ms": "Gerakan apa untuk {weather}?", "zh": "{weather}用什么动作？"},
			{"en": "How do I make {weather}?", "ms": "Macam mana nak buat {weather}?", "zh": "怎样变出{weather}？"},
			{"en": "Can you show me how to make {weather}?", "ms": "Boleh tunjuk cara buat {weather}?", "zh": "可以教我怎么变出{weather}吗？"}],
		"lesson": [
			{"en": "Now I know the move for {weather}.", "ms": "Sekarang saya tahu gerakan untuk {weather}.", "zh": "现在我知道{weather}的动作了。"},
			{"en": "Your move makes {weather} now.", "ms": "Gerakan kamu buat {weather} sekarang.", "zh": "现在你的动作能变出{weather}了。"},
			{"en": "I remember the moves you showed.", "ms": "Saya ingat gerakan yang kamu tunjuk.", "zh": "我记得你教的动作。"}]},
	"training.top": {
		"goal": [
			{"en": "Can I learn all four weathers?", "ms": "Boleh saya belajar keempat-empat cuaca?", "zh": "我能学会四种天气吗？"},
			{"en": "Four weathers. Can I make them all?", "ms": "Empat cuaca. Boleh saya buat semua?", "zh": "四种天气，我都能变出来吗？"},
			{"en": "Rain, sun, rainbow, snow. Which move?", "ms": "Hujan, matahari, pelangi, salji. Gerakan mana?", "zh": "雨、太阳、彩虹、雪，用哪个动作？"}],
		"lesson": [
			{"en": "Now I know all four. Examples help.", "ms": "Sekarang saya tahu keempat-empatnya. Contoh membantu.", "zh": "四种我都会了，例子帮了我。"},
			{"en": "More moves taught me more weathers.", "ms": "Lebih banyak gerakan ajar saya lebih banyak cuaca.", "zh": "动作越多，我会的天气越多。"},
			{"en": "I learned every move you showed.", "ms": "Saya belajar setiap gerakan kamu.", "zh": "你教的每个动作我都学会了。"}]},
	"training.why": {"say": {"en": "It looked like this one!", "ms": "Nampak macam yang ini!", "zh": "它看起来像这个！"}},

	"clues.1": {
		"goal": [
			{"en": "How do I spot the {bug}?", "ms": "Macam mana nak cari {bug}?", "zh": "我怎么找出{bug}？"},
			{"en": "Which one is the {bug}?", "ms": "Yang mana satu {bug}?", "zh": "哪一只是{bug}？"},
			{"en": "How do I know the {bug}?", "ms": "Macam mana nak kenal {bug}?", "zh": "我怎么认出{bug}？"}],
		"lesson": [
			{"en": "Now I know. A clue finds the {bug}.", "ms": "Sekarang saya tahu. Petunjuk cari {bug}.", "zh": "现在我知道了，线索帮我找到{bug}。"},
			{"en": "I see. That clue shows the {bug}.", "ms": "Oh, petunjuk itu tunjuk {bug}.", "zh": "我明白了，那个线索指出了{bug}。"},
			{"en": "Now I know the {bug}'s clue.", "ms": "Sekarang saya tahu petunjuk {bug}.", "zh": "现在我知道{bug}的线索了。"}]},
	"clues.2": {
		"goal": [
			{"en": "Is colour a good clue?", "ms": "Warna petunjuk yang bagus?", "zh": "颜色是好线索吗？"},
			{"en": "Does {colour} mean {bug}?", "ms": "Adakah {colour} bermakna {bug}?", "zh": "{colour}就是{bug}吗？"},
			{"en": "Which clue shows the {bug}?", "ms": "Petunjuk mana tunjuk {bug}?", "zh": "哪个线索能找出{bug}？"}],
		"lesson": [
			{"en": "Now I look for better clues.", "ms": "Sekarang saya cari petunjuk yang lebih baik.", "zh": "现在我会找更好的线索。"},
			{"en": "{colour} isn't the clue. I see now.", "ms": "{colour} bukan petunjuknya. Sekarang saya faham.", "zh": "{colour}不是线索，现在我懂了。"},
			{"en": "Now I look past the colour.", "ms": "Sekarang saya tengok lebih daripada warna.", "zh": "现在我不只看颜色了。"}]},
	"clues.3": {
		"goal": [
			{"en": "Is one clue enough?", "ms": "Cukupkah satu petunjuk?", "zh": "一个线索够吗？"},
			{"en": "How do I find the {bug} now?", "ms": "Macam mana nak cari {bug} sekarang?", "zh": "现在我怎么找出{bug}？"},
			{"en": "Which clues show the {bug}?", "ms": "Petunjuk mana tunjuk {bug}?", "zh": "哪些线索能找出{bug}？"}],
		"lesson": [
			{"en": "Now I know. Two clues work together.", "ms": "Sekarang saya tahu. Dua petunjuk bekerjasama.", "zh": "现在我知道了，两个线索一起用。"},
			{"en": "Two clues found the {bug} together.", "ms": "Dua petunjuk sama-sama cari {bug}.", "zh": "两个线索一起找到了{bug}。"},
			{"en": "I see. The {bug} needs two clues.", "ms": "Oh, {bug} perlukan dua petunjuk.", "zh": "我明白了，找{bug}要两个线索。"}]},
	"clues.top": {
		"goal": [
			{"en": "Which two clues matter?", "ms": "Dua petunjuk mana yang penting?", "zh": "哪两个线索最重要？"},
			{"en": "Which two clues find the {bug}?", "ms": "Dua petunjuk mana cari {bug}?", "zh": "哪两个线索能找出{bug}？"},
			{"en": "Can we find the {bug}'s clues?", "ms": "Boleh kita cari petunjuk {bug}?", "zh": "我们能找到{bug}的线索吗？"}],
		"lesson": [
			{"en": "Now I know which clues matter.", "ms": "Sekarang saya tahu petunjuk mana yang penting.", "zh": "现在我知道哪些线索重要了。"},
			{"en": "Now I know the {bug}'s two clues.", "ms": "Sekarang saya tahu dua petunjuk {bug}.", "zh": "现在我知道{bug}的两个线索了。"},
			{"en": "Good clues help me find the {bug}.", "ms": "Petunjuk bagus bantu saya cari {bug}.", "zh": "好线索帮我找到{bug}。"}]},

	"missing.1": {
		"goal": [
			{"en": "Why are some plants dry?", "ms": "Kenapa ada pokok yang kering?", "zh": "为什么有些植物干了？"},
			{"en": "Did I water every {veg}?", "ms": "Sudahkah saya siram semua {veg}?", "zh": "每个{veg}我都浇水了吗？"},
			{"en": "Why is that {veg} so dry?", "ms": "Kenapa {veg} itu kering?", "zh": "那个{veg}为什么干了？"}],
		"lesson": [
			{"en": "I'd never seen {colour} {veg+s}.", "ms": "Saya tak pernah nampak {veg} {colour}.", "zh": "我从没见过{colour}的{veg}。"},
			{"en": "Now I know {colour} {veg+s} too.", "ms": "Sekarang saya kenal {veg} {colour} juga.", "zh": "现在我也认识{colour}的{veg}了。"},
			{"en": "{colour} ones are {veg+s} too.", "ms": "Yang {colour} pun {veg} juga.", "zh": "{colour}的也是{veg}。"}]},
	"missing.2": {
		"goal": [
			{"en": "Which colours haven't I seen?", "ms": "Warna apa yang saya belum nampak?", "zh": "哪些颜色我没见过？"},
			{"en": "Which {veg+s} did I miss?", "ms": "{veg} mana yang saya terlepas?", "zh": "我漏了哪些{veg}？"},
			{"en": "Are there more {veg} colours?", "ms": "Ada lagi warna {veg}?", "zh": "{veg}还有别的颜色吗？"}],
		"lesson": [
			{"en": "Now I know those colours too.", "ms": "Sekarang saya kenal warna itu juga.", "zh": "现在那些颜色我也认识了。"},
			{"en": "Now {colour} {veg+s} get water too.", "ms": "Sekarang {veg} {colour} pun dapat air.", "zh": "现在{colour}的{veg}也有水喝了。"},
			{"en": "There are many {veg} colours.", "ms": "Ada banyak warna {veg}.", "zh": "{veg}有很多种颜色。"}]},
	"missing.3": {
		"goal": [
			{"en": "What am I missing?", "ms": "Apa yang saya terlepas?", "zh": "我漏了什么？"},
			{"en": "Which {veg+s} have I never seen?", "ms": "{veg} mana yang saya tak pernah nampak?", "zh": "哪些{veg}我从没见过？"},
			{"en": "Why do I skip some {veg+s}?", "ms": "Kenapa saya tertinggal sesetengah {veg}?", "zh": "为什么我漏掉了一些{veg}？"}],
		"lesson": [
			{"en": "I learn from what I've seen.", "ms": "Saya belajar daripada apa yang saya nampak.", "zh": "我从见过的东西里学习。"},
			{"en": "Now I've seen {colour} {veg+s} too.", "ms": "Sekarang saya dah nampak {veg} {colour}.", "zh": "现在我见过{colour}的{veg}了。"},
			{"en": "New examples taught me more {veg+s}.", "ms": "Contoh baru ajar saya lebih banyak {veg}.", "zh": "新例子让我认识更多{veg}。"}]},
	"missing.top": {
		"goal": [
			{"en": "Which kinds am I missing?", "ms": "Jenis apa yang saya terlepas?", "zh": "我漏了哪些种类？"},
			{"en": "How many {veg} colours are there?", "ms": "Ada berapa warna {veg}?", "zh": "{veg}有几种颜色？"},
			{"en": "Can I water every {veg} now?", "ms": "Boleh saya siram semua {veg} sekarang?", "zh": "现在我能给每个{veg}浇水吗？"}],
		"lesson": [
			{"en": "More kinds help me get it right.", "ms": "Lebih banyak jenis bantu saya jadi betul.", "zh": "种类越多，我越能做对。"},
			{"en": "Now I know every {veg} colour.", "ms": "Sekarang saya tahu semua warna {veg}.", "zh": "现在我认识每种颜色的{veg}了。"},
			{"en": "Many colours help me get it right.", "ms": "Banyak warna bantu saya jadi betul.", "zh": "颜色越多，我越能做对。"}]},

	"testing.1": {
		"goal": [
			{"en": "Did I dress them right?", "ms": "Betulkah saya pakaikan mereka?", "zh": "我给他们穿对了吗？"},
			{"en": "Are my dolls ready for today?", "ms": "Anak patung saya sedia untuk hari ini?", "zh": "我的娃娃准备好了吗？"},
			{"en": "Shall we test my dolls?", "ms": "Jom uji anak patung saya?", "zh": "我们来测试我的娃娃吧？"}],
		"lesson": [
			{"en": "Now I know clothes for {day}.", "ms": "Sekarang saya tahu baju untuk {day}.", "zh": "现在我知道{day}穿什么了。"},
			{"en": "Testing showed me what {day} need.", "ms": "Ujian tunjuk apa yang {day} perlukan.", "zh": "测试让我知道{day}要穿什么。"},
			{"en": "I tested, you fixed {day} clothes.", "ms": "Saya uji, kamu betulkan baju {day}.", "zh": "我测试，你帮我改好了{day}的衣服。"}]},
	"testing.2": {
		"goal": [
			{"en": "Is a piece missing?", "ms": "Ada bahagian yang hilang?", "zh": "少了一件吗？"},
			{"en": "Which doll looks unsure?", "ms": "Anak patung mana nampak tak selesa?", "zh": "哪个娃娃不舒服？"},
			{"en": "What does each doll need?", "ms": "Apa yang setiap anak patung perlukan?", "zh": "每个娃娃需要什么？"}],
		"lesson": [
			{"en": "Now I know: {piece} for {day}.", "ms": "Sekarang saya tahu: {piece} untuk {day}.", "zh": "现在我知道了：{day}要用{piece}。"},
			{"en": "Testing helped me find {piece}.", "ms": "Ujian bantu saya jumpa {piece}.", "zh": "测试帮我找到了{piece}。"},
			{"en": "Now I pack {piece} for {day}.", "ms": "Sekarang saya bawa {piece} untuk {day}.", "zh": "现在{day}我会带上{piece}。"}]},
	"testing.3": {
		"goal": [
			{"en": "How do I get better?", "ms": "Macam mana saya boleh jadi lebih baik?", "zh": "我怎样变得更好？"},
			{"en": "Is anything missing this time?", "ms": "Ada apa-apa yang tertinggal kali ini?", "zh": "这次少了什么吗？"},
			{"en": "Can we test again and again?", "ms": "Boleh kita uji lagi dan lagi?", "zh": "我们能一次又一次测试吗？"}],
		"lesson": [
			{"en": "Now I know: test, fix, test again.", "ms": "Sekarang saya tahu: uji, betulkan, uji lagi.", "zh": "现在我知道了：测试，改正，再测试。"},
			{"en": "Now I know {piece} and {piece2}.", "ms": "Sekarang saya tahu {piece} dan {piece2}.", "zh": "现在我知道{piece}和{piece2}了。"},
			{"en": "Each test helped me fix more.", "ms": "Setiap ujian bantu saya baiki lagi.", "zh": "每次测试都帮我改得更好。"}]},
	"testing.top": {
		"goal": [
			{"en": "Am I ready for every weather?", "ms": "Saya sedia untuk semua cuaca?", "zh": "我准备好应对所有天气了吗？"},
			{"en": "Sun, rain and snow. Am I ready?", "ms": "Panas, hujan dan salji. Saya sedia?", "zh": "晴天、雨天、雪天，我准备好了吗？"},
			{"en": "What if the weather changes?", "ms": "Kalau cuaca berubah?", "zh": "如果天气变了呢？"}],
		"lesson": [
			{"en": "Now I'm ready. Testing helped me.", "ms": "Sekarang saya sedia. Ujian membantu saya.", "zh": "现在我准备好了，测试帮了我。"},
			{"en": "Now every doll is dressed right.", "ms": "Sekarang semua anak patung berpakaian betul.", "zh": "现在每个娃娃都穿对了。"},
			{"en": "I tested and learned every weather.", "ms": "Saya uji dan belajar setiap cuaca.", "zh": "我测试过，学会了每种天气。"}]},

	"next.1": {
		"goal": [
			{"en": "What comes next?", "ms": "Apa yang seterusnya?", "zh": "接下来是什么？"},
			{"en": "{s1}, {s2}... what comes next?", "ms": "{s1}, {s2}... apa seterusnya?", "zh": "{s1}、{s2}……接下来是什么？"},
			{"en": "Is there a pattern here?", "ms": "Ada corak di sini?", "zh": "这里有规律吗？"}],
		"lesson": [
			{"en": "Now I know. It's a pattern.", "ms": "Sekarang saya tahu. Ia satu corak.", "zh": "现在我知道了，这是一个规律。"},
			{"en": "I see the {s1} and {s2} pattern.", "ms": "Saya nampak corak {s1} dan {s2}.", "zh": "我看出了{s1}和{s2}的规律。"},
			{"en": "Patterns repeat. Now I see them.", "ms": "Corak berulang. Sekarang saya nampak.", "zh": "规律会重复，现在我看出来了。"}]},
	"next.2": {
		"goal": [
			{"en": "Can I guess the next wagon?", "ms": "Boleh saya teka gerabak seterusnya?", "zh": "我能猜出下一节车厢吗？"},
			{"en": "Which wagon comes next?", "ms": "Gerabak mana seterusnya?", "zh": "下一节车厢是什么？"},
			{"en": "Can you make a pattern for me?", "ms": "Boleh buat corak untuk saya?", "zh": "可以给我排一个规律吗？"}],
		"lesson": [
			{"en": "Patterns help me guess what's next.", "ms": "Corak bantu saya teka yang seterusnya.", "zh": "规律帮我猜下一个。"},
			{"en": "I guessed it from your pattern.", "ms": "Saya teka daripada corak kamu.", "zh": "我从你的规律猜出来了。"},
			{"en": "Your pattern taught me what's next.", "ms": "Corak kamu ajar saya apa seterusnya.", "zh": "你的规律教我下一个是什么。"}]},
	"next.3": {
		"goal": [
			{"en": "Can I finish your pattern?", "ms": "Boleh saya habiskan corak kamu?", "zh": "我能接完你的规律吗？"},
			{"en": "Shall I finish your train?", "ms": "Boleh saya habiskan kereta api kamu?", "zh": "我来接完你的火车好吗？"},
			{"en": "What would come after yours?", "ms": "Apa datang selepas yang kamu buat?", "zh": "你的后面接什么？"}],
		"lesson": [
			{"en": "I guess from what I saw.", "ms": "Saya teka daripada apa yang saya nampak.", "zh": "我从看到的去猜。"},
			{"en": "I finished it from your pattern.", "ms": "Saya habiskan dengan corak kamu.", "zh": "我照你的规律接完了。"},
			{"en": "Now I know. Patterns help me guess.", "ms": "Sekarang saya tahu. Corak bantu saya teka.", "zh": "现在我知道了，规律帮我猜。"}]},
	"next.top": {
		"goal": [
			{"en": "Can I guess long patterns?", "ms": "Boleh saya teka corak panjang?", "zh": "我能猜长的规律吗？"},
			{"en": "A long train! What comes next?", "ms": "Kereta api panjang! Apa seterusnya?", "zh": "好长的火车！接下来是什么？"},
			{"en": "More shapes now. Can I keep up?", "ms": "Lebih banyak bentuk. Boleh saya ikut?", "zh": "形状更多了，我跟得上吗？"}],
		"lesson": [
			{"en": "Now I know long patterns too.", "ms": "Sekarang saya tahu corak panjang juga.", "zh": "现在长的规律我也会了。"},
			{"en": "Long patterns repeat too. I see.", "ms": "Corak panjang pun berulang. Saya faham.", "zh": "长的规律也会重复，我懂了。"},
			{"en": "I found the long train's pattern.", "ms": "Saya jumpa corak kereta api panjang.", "zh": "我找到了长火车的规律。"}]},

	"trying.1": {
		"goal": [
			{"en": "How does the puppy find the treat?", "ms": "Macam mana anak anjing cari ganjaran?", "zh": "小狗怎么找到奖励？"},
			{"en": "Where is the treat, puppy?", "ms": "Di mana ganjaran, anak anjing?", "zh": "小狗，奖励在哪里？"},
			{"en": "Can the puppy learn the way?", "ms": "Boleh anak anjing belajar jalannya?", "zh": "小狗能学会这条路吗？"}],
		"lesson": [
			{"en": "Trying again and again helps it learn.", "ms": "Cuba dan cuba lagi bantu ia belajar.", "zh": "一次又一次尝试，帮它学会。"},
			{"en": "Treats show it the right way.", "ms": "Ganjaran tunjuk jalan yang betul.", "zh": "奖励告诉它哪条路对。"},
			{"en": "Each try taught it a little more.", "ms": "Setiap cubaan ajar ia sedikit lagi.", "zh": "每试一次，它就多学一点。"}]},
	"trying.2": {
		"goal": [
			{"en": "Can the puppy miss the puddles?", "ms": "Boleh anak anjing elak lopak?", "zh": "小狗能避开水坑吗？"},
			{"en": "Puddles! Which way now, puppy?", "ms": "Lopak! Jalan mana sekarang, anak anjing?", "zh": "有水坑！小狗，走哪边？"},
			{"en": "How does the puppy stay dry?", "ms": "Macam mana anak anjing tak basah?", "zh": "小狗怎样才不会弄湿？"}],
		"lesson": [
			{"en": "It remembers what worked.", "ms": "Ia ingat apa yang berjaya.", "zh": "它记得什么有用。"},
			{"en": "It learned the dry way by trying.", "ms": "Ia belajar jalan kering dengan mencuba.", "zh": "它试着试着，学会了走干的路。"},
			{"en": "It tried, and it remembered.", "ms": "Ia mencuba, dan ia ingat.", "zh": "它试过了，也记住了。"}]},
	"trying.3": {
		"goal": [
			{"en": "The treat moved! Now what?", "ms": "Ganjaran dah pindah! Sekarang?", "zh": "奖励换地方了！怎么办？"},
			{"en": "Oh! Where did the treat go?", "ms": "Eh! Ganjaran pergi mana?", "zh": "咦！奖励去哪儿了？"},
			{"en": "Can the puppy find the new spot?", "ms": "Boleh anak anjing cari tempat baru?", "zh": "小狗能找到新地方吗？"}],
		"lesson": [
			{"en": "It learns again by trying.", "ms": "Ia belajar lagi dengan mencuba.", "zh": "它再试一次来学。"},
			{"en": "It tried again and found it.", "ms": "Ia cuba lagi dan jumpa.", "zh": "它再试一次，找到了。"},
			{"en": "New spot, new tries. It learned.", "ms": "Tempat baru, cubaan baru. Ia belajar.", "zh": "新地方，再试试，它学会了。"}]},
	"trying.top": {
		"goal": [
			{"en": "Can it find the long way?", "ms": "Boleh ia cari jalan yang jauh?", "zh": "它能找到远路吗？"},
			{"en": "A long way! Can the puppy do it?", "ms": "Jalan jauh! Boleh anak anjing buat?", "zh": "好远的路！小狗能做到吗？"},
			{"en": "So many puddles. Which way?", "ms": "Banyak lopak. Jalan mana?", "zh": "好多水坑，走哪边？"}],
		"lesson": [
			{"en": "Now I know. AI learns by trying.", "ms": "Sekarang saya tahu. AI belajar dengan mencuba.", "zh": "现在我知道了，AI 靠尝试来学。"},
			{"en": "Many tries found the long way.", "ms": "Banyak cubaan jumpa jalan jauh.", "zh": "试了很多次，找到了远路。"},
			{"en": "Trying and treats taught it the way.", "ms": "Cubaan dan ganjaran ajar ia jalannya.", "zh": "尝试和奖励教会了它。"}]},

	"questions.1": {
		"goal": [
			{"en": "How do I sort these animals?", "ms": "Macam mana nak asingkan haiwan ini?", "zh": "这些动物怎么分？"},
			{"en": "{a} or {b}? How can I tell?", "ms": "{a} atau {b}? Macam mana nak tahu?", "zh": "{a}还是{b}？我怎么分？"},
			{"en": "Which pool is for the {a}?", "ms": "Kolam mana untuk {a}?", "zh": "{a}去哪个水池？"}],
		"lesson": [
			{"en": "Now I know. One yes-or-no question.", "ms": "Sekarang saya tahu. Satu soalan ya atau tidak.", "zh": "现在我知道了，一个是或否的问题。"},
			{"en": "One question tells {a} from {b}.", "ms": "Satu soalan bezakan {a} dan {b}.", "zh": "一个问题就能分开{a}和{b}。"},
			{"en": "A yes-or-no question sorted them.", "ms": "Soalan ya atau tidak asingkan mereka.", "zh": "一个是或否的问题分开了它们。"}]},
	"questions.2": {
		"goal": [
			{"en": "Three animals. Which questions?", "ms": "Tiga haiwan. Soalan mana?", "zh": "三只动物，问什么？"},
			{"en": "{a}, {b}, {c}. How do I sort them?", "ms": "{a}, {b}, {c}. Macam mana nak asingkan?", "zh": "{a}、{b}、{c}，怎么分？"},
			{"en": "Can questions sort three animals?", "ms": "Boleh soalan asingkan tiga haiwan?", "zh": "问题能分开三只动物吗？"}],
		"lesson": [
			{"en": "Questions in a row sort lots.", "ms": "Soalan berturut-turut asingkan banyak.", "zh": "一个接一个的问题能分很多。"},
			{"en": "Two questions sorted all three.", "ms": "Dua soalan asingkan ketiga-tiganya.", "zh": "两个问题分开了三只。"},
			{"en": "One question, then another. I see.", "ms": "Satu soalan, kemudian satu lagi. Saya faham.", "zh": "一个问题接一个问题，我懂了。"}]},
	"questions.3": {
		"goal": [
			{"en": "Can I pick the questions?", "ms": "Boleh saya pilih soalannya?", "zh": "我能自己选问题吗？"},
			{"en": "Which question should I ask first?", "ms": "Soalan mana patut saya tanya dulu?", "zh": "我先问哪个问题？"},
			{"en": "Can I learn questions from you?", "ms": "Boleh saya belajar soalan daripada kamu?", "zh": "我能从你这里学会问问题吗？"}],
		"lesson": [
			{"en": "I picked them from your examples.", "ms": "Saya pilih daripada contoh kamu.", "zh": "我从你的例子里选的。"},
			{"en": "Your pools showed me what to ask.", "ms": "Kolam kamu tunjuk soalan mana nak tanya.", "zh": "你的水池告诉我该问什么。"},
			{"en": "Your examples taught me good questions.", "ms": "Contoh kamu ajar saya soalan yang bagus.", "zh": "你的例子教我问好问题。"}]},
	"questions.top": {
		"goal": [
			{"en": "Can questions sort four animals?", "ms": "Boleh soalan asingkan empat haiwan?", "zh": "问题能分开四只动物吗？"},
			{"en": "Four animals! Which questions now?", "ms": "Empat haiwan! Soalan mana sekarang?", "zh": "四只动物！现在问什么？"},
			{"en": "How do I decide where they go?", "ms": "Macam mana saya pilih ke mana mereka pergi?", "zh": "我怎么决定它们去哪里？"}],
		"lesson": [
			{"en": "Now I know. Questions help AI decide.", "ms": "Sekarang saya tahu. Soalan bantu AI memutuskan.", "zh": "现在我知道了，问题帮 AI 做决定。"},
			{"en": "A few questions sorted all four.", "ms": "Beberapa soalan asingkan keempat-empatnya.", "zh": "几个问题就分开了四只。"},
			{"en": "I ask questions, one by one.", "ms": "Saya tanya soalan, satu demi satu.", "zh": "我一个一个地问问题。"}]},

	"helpers.1": {
		"goal": [
			{"en": "How does my helper spot flyers?", "ms": "Macam mana pembantu saya kenal yang terbang?", "zh": "我的小帮手怎么认出会飞的？"},
			{"en": "Which ones can fly, helper?", "ms": "Yang mana boleh terbang, pembantu?", "zh": "小帮手，哪些会飞？"},
			{"en": "How do the wires help?", "ms": "Macam mana wayar membantu?", "zh": "这些线有什么用？"}],
		"lesson": [
			{"en": "Each wire is a little vote.", "ms": "Setiap wayar ialah satu undian kecil.", "zh": "每根线都是一小票。"},
			{"en": "The wires helped it spot flyers.", "ms": "Wayar bantu ia kenal yang terbang.", "zh": "这些线帮它认出会飞的。"},
			{"en": "Thick wires count more. I see.", "ms": "Wayar tebal lebih dikira. Saya faham.", "zh": "粗的线算得更多，我懂了。"}]},
	"helpers.2": {
		"goal": [
			{"en": "Can three helpers work together?", "ms": "Boleh tiga pembantu bekerjasama?", "zh": "三个小帮手能一起合作吗？"},
			{"en": "Road, sky or sea. Who knows?", "ms": "Jalan, langit atau laut. Siapa tahu?", "zh": "路上、天上还是海里？谁知道？"},
			{"en": "Where does each one go?", "ms": "Setiap satu pergi ke mana?", "zh": "每一个去哪里？"}],
		"lesson": [
			{"en": "Tiny helpers vote together.", "ms": "Pembantu kecil mengundi bersama.", "zh": "小帮手一起投票。"},
			{"en": "Each helper votes. Together they know.", "ms": "Setiap pembantu mengundi. Bersama mereka tahu.", "zh": "每个小帮手投一票，一起就知道了。"},
			{"en": "Three little votes make one answer.", "ms": "Tiga undian kecil jadi satu jawapan.", "zh": "三张小票合成一个答案。"}]},
	"helpers.3": {
		"goal": [
			{"en": "Are my wires right?", "ms": "Betulkah wayar saya?", "zh": "我的线连对了吗？"},
			{"en": "Can you fix my wires?", "ms": "Boleh kamu betulkan wayar saya?", "zh": "你能帮我修好线吗？"},
			{"en": "Which wire should change?", "ms": "Wayar mana patut ditukar?", "zh": "哪根线该改？"}],
		"lesson": [
			{"en": "Your fixes made my wires better.", "ms": "Pembetulan kamu jadikan wayar saya lebih baik.", "zh": "你的修改让我的线更好了。"},
			{"en": "Now my wires are right.", "ms": "Sekarang wayar saya betul.", "zh": "现在我的线连对了。"},
			{"en": "Small changes made better votes.", "ms": "Perubahan kecil buat undian lebih baik.", "zh": "小小的改动让投票更好。"}]},
	"helpers.top": {
		"goal": [
			{"en": "Can the helpers get all ten?", "ms": "Boleh pembantu dapat kesemua sepuluh?", "zh": "小帮手能认出全部十个吗？"},
			{"en": "So many! Can my helpers sort them?", "ms": "Banyaknya! Boleh pembantu saya asingkan?", "zh": "好多啊！小帮手能分好吗？"},
			{"en": "Who goes on the road?", "ms": "Siapa pergi ke jalan?", "zh": "谁走马路？"}],
		"lesson": [
			{"en": "Many tiny votes make one answer.", "ms": "Banyak undian kecil jadi satu jawapan.", "zh": "很多小票，合成一个答案。"},
			{"en": "All the little votes worked together.", "ms": "Semua undian kecil bekerjasama.", "zh": "所有小票一起合作。"},
			{"en": "Many helpers, one good answer.", "ms": "Banyak pembantu, satu jawapan bagus.", "zh": "很多小帮手，一个好答案。"}]},

	"mistakes.1": {
		"goal": [
			{"en": "Did I tag the pets right?", "ms": "Betulkah tanda nama haiwan saya?", "zh": "我给宠物标对了吗？"},
			{"en": "Are my name tags right?", "ms": "Betulkah tanda nama saya?", "zh": "我的名牌对吗？"},
			{"en": "Can you check my tags?", "ms": "Boleh kamu periksa tanda saya?", "zh": "你能检查我的名牌吗？"}],
		"lesson": [
			{"en": "Checking helps me get it right.", "ms": "Semakan kamu bantu saya jadi betul.", "zh": "检查帮我做对。"},
			{"en": "You checked, and now they're right.", "ms": "Kamu periksa, dan sekarang betul.", "zh": "你检查过，现在都对了。"},
			{"en": "Your checks fixed my tags.", "ms": "Semakan kamu betulkan tanda saya.", "zh": "你的检查改好了我的名牌。"}]},
	"mistakes.2": {
		"goal": [
			{"en": "Is one name wrong?", "ms": "Ada satu nama yang salah?", "zh": "有一个名字错了吗？"},
			{"en": "Did I learn {tag+s} right?", "ms": "Betulkah saya belajar {tag}?", "zh": "我学对{tag}了吗？"},
			{"en": "Do all my {tag} photos match?", "ms": "Semua gambar {tag} saya sama?", "zh": "我的{tag}照片都一样吗？"}],
		"lesson": [
			{"en": "Now I know. Good examples matter.", "ms": "Sekarang saya tahu. Contoh yang betul penting.", "zh": "现在我知道了，好例子很重要。"},
			{"en": "Oh, that photo shows a {pet}.", "ms": "Oh, gambar itu {pet}.", "zh": "哦，那张照片是{pet}。"},
			{"en": "Now the {pet} photo has its name.", "ms": "Sekarang gambar {pet} ada nama betul.", "zh": "现在{pet}的照片名字对了。"}]},
	"mistakes.3": {
		"goal": [
			{"en": "What are these pets?", "ms": "Haiwan apa ini?", "zh": "这些是什么宠物？"},
			{"en": "I'm not sure about these. Are you?", "ms": "Saya tak pasti. Kamu pasti?", "zh": "这些我不确定，你知道吗？"},
			{"en": "Who are these new pets?", "ms": "Siapa haiwan baru ini?", "zh": "这些新宠物是谁？"}],
		"lesson": [
			{"en": "It's OK to say \"I don't know\".", "ms": "Tak apa cakap \"Saya tak tahu\".", "zh": "说“我不知道”也没关系。"},
			{"en": "When I'm unsure, I can ask.", "ms": "Bila tak pasti, saya boleh tanya.", "zh": "不确定的时候，我可以问。"},
			{"en": "You told me. Now I know them.", "ms": "Kamu beritahu. Sekarang saya kenal.", "zh": "你告诉了我，现在我认识它们了。"}]},
	"mistakes.top": {
		"goal": [
			{"en": "Who checks my answers?", "ms": "Siapa periksa jawapan saya?", "zh": "谁检查我的答案？"},
			{"en": "So many pets! Can you help me?", "ms": "Banyaknya haiwan! Boleh tolong saya?", "zh": "好多宠物！你能帮我吗？"},
			{"en": "Which names should I check?", "ms": "Nama mana patut saya periksa?", "zh": "我该检查哪些名字？"}],
		"lesson": [
			{"en": "People check my answers.", "ms": "Manusia periksa jawapan saya.", "zh": "人来检查我的答案。"},
			{"en": "With your help, every name is right.", "ms": "Dengan bantuan kamu, semua nama betul.", "zh": "有你帮忙，每个名字都对了。"},
			{"en": "People help AI get it right.", "ms": "Manusia bantu AI jadi betul.", "zh": "人帮助 AI 做对。"}]},

	"groups.1": {
		"goal": [
			{"en": "Which plants are alike?", "ms": "Pokok mana yang sama?", "zh": "哪些植物很像？"},
			{"en": "Which plants go with the {plant}?", "ms": "Pokok mana sama dengan {plant}?", "zh": "哪些植物和{plant}是一组？"},
			{"en": "Can you loop the ones that match?", "ms": "Boleh kamu bulatkan yang sama?", "zh": "你能把一样的圈起来吗？"}],
		"lesson": [
			{"en": "Now I know. Alike things make groups.", "ms": "Sekarang saya tahu. Yang sama jadi kumpulan.", "zh": "现在我知道了，像的东西放一组。"},
			{"en": "Every {plant} is in one group.", "ms": "Semua {plant} dalam satu kumpulan.", "zh": "所有{plant}都在一组里。"},
			{"en": "You found groups. Now I can too.", "ms": "Kamu jumpa kumpulan. Sekarang saya pun boleh.", "zh": "你找到了分组，现在我也会了。"}]},
	"groups.2": {
		"goal": [
			{"en": "How many groups should I find?", "ms": "Berapa kumpulan patut saya cari?", "zh": "我该找几个组？"},
			{"en": "How many loops should I draw?", "ms": "Berapa gelung patut saya lukis?", "zh": "我该画几个圈？"},
			{"en": "Can I group them by myself?", "ms": "Boleh saya kumpulkan sendiri?", "zh": "我能自己分组吗？"}],
		"lesson": [
			{"en": "I found groups without names.", "ms": "Saya jumpa kumpulan tanpa nama.", "zh": "没有名字，我也找到了分组。"},
			{"en": "The right number made good groups.", "ms": "Nombor yang betul buat kumpulan bagus.", "zh": "圈数对了，分组就好了。"},
			{"en": "I grouped them with no names.", "ms": "Saya kumpulkan tanpa nama.", "zh": "没有名字，我也分好了。"}]},
	"groups.3": {
		"goal": [
			{"en": "Colour or shape?", "ms": "Warna atau bentuk?", "zh": "颜色还是形状？"},
			{"en": "{c1} and {c2}. Colour or shape?", "ms": "{c1} dan {c2}. Warna atau bentuk?", "zh": "{c1}和{c2}，按颜色还是形状？"},
			{"en": "Can I group them two ways?", "ms": "Boleh saya kumpulkan dua cara?", "zh": "我能用两种方法分组吗？"}],
		"lesson": [
			{"en": "Different clues make different groups.", "ms": "Petunjuk lain, kumpulan lain.", "zh": "线索不同，分组也不同。"},
			{"en": "Both ways work. Colour or shape.", "ms": "Dua-dua cara boleh. Warna atau bentuk.", "zh": "两种分法都对：颜色或形状。"},
			{"en": "Now I know two ways to group.", "ms": "Sekarang saya tahu dua cara kumpul.", "zh": "现在我知道两种分组方法了。"}]},
	"groups.top": {
		"goal": [
			{"en": "Can I find the groups myself?", "ms": "Boleh saya cari kumpulan sendiri?", "zh": "我能自己找出分组吗？"},
			{"en": "More plants! How should I group them?", "ms": "Lebih banyak pokok! Macam mana nak kumpul?", "zh": "更多植物！我该怎么分组？"},
			{"en": "Shape groups or colour groups?", "ms": "Kumpulan bentuk atau warna?", "zh": "按形状还是按颜色分？"}],
		"lesson": [
			{"en": "Now I know. AI can find groups.", "ms": "Sekarang saya tahu. AI boleh cari kumpulan.", "zh": "现在我知道了，AI 会自己分组。"},
			{"en": "I found the groups by myself.", "ms": "Saya jumpa kumpulan sendiri.", "zh": "我自己找到了分组。"},
			{"en": "Same plants, two kinds of groups.", "ms": "Pokok sama, dua jenis kumpulan.", "zh": "同样的植物，两种分组。"}]},

	"draw.1": {
		"goal": [
			{"en": "What do these pictures look like?", "ms": "Gambar ini rupa macam apa?", "zh": "这些画是什么样子？"},
			{"en": "Can you trace these for me?", "ms": "Boleh kamu surih ini untuk saya?", "zh": "你能帮我描这些画吗？"},
			{"en": "How do I draw these?", "ms": "Macam mana nak lukis ini?", "zh": "这些怎么画？"}],
		"lesson": [
			{"en": "Your drawings help me learn.", "ms": "Lukisan kamu bantu saya belajar.", "zh": "你的画帮我学习。"},
			{"en": "Your lines taught me these pictures.", "ms": "Garisan kamu ajar saya gambar ini.", "zh": "你描的线教会我这些画。"},
			{"en": "I learned from every line you drew.", "ms": "Saya belajar daripada setiap garisan kamu.", "zh": "你画的每一笔我都学了。"}]},
	"draw.2": {
		"goal": [
			{"en": "Can I guess your drawing?", "ms": "Boleh saya teka lukisan kamu?", "zh": "我能猜出你画的吗？"},
			{"en": "What did you draw?", "ms": "Kamu lukis apa?", "zh": "你画了什么？"},
			{"en": "Is it the one I think?", "ms": "Betulkah apa yang saya fikir?", "zh": "是我想的那个吗？"}],
		"lesson": [
			{"en": "I guess from drawings I learned.", "ms": "Saya teka daripada lukisan yang saya belajar.", "zh": "我从学过的画里猜。"},
			{"en": "I matched it to drawings I know.", "ms": "Saya padankan dengan lukisan yang saya tahu.", "zh": "我把它和我认识的画对比。"},
			{"en": "Your drawings helped me guess.", "ms": "Lukisan kamu bantu saya teka.", "zh": "你的画帮我猜。"}]},
	"draw.3": {
		"goal": [
			{"en": "What else can I learn to draw?", "ms": "Apa lagi saya boleh belajar lukis?", "zh": "我还能学画什么？"},
			{"en": "Can I learn the {d1} and the {d2}?", "ms": "Boleh saya belajar {d1} dan {d2}?", "zh": "我能学会{d1}和{d2}吗？"},
			{"en": "What does the {d1} look like?", "ms": "{d1} rupa macam mana?", "zh": "{d1}长什么样？"}],
		"lesson": [
			{"en": "New examples teach me new things.", "ms": "Contoh baru ajar saya benda baru.", "zh": "新例子教我新东西。"},
			{"en": "Now I know the {d1} and the {d2}.", "ms": "Sekarang saya kenal {d1} dan {d2}.", "zh": "现在我认识{d1}和{d2}了。"},
			{"en": "New drawings taught me the {d1}.", "ms": "Lukisan baru ajar saya {d1}.", "zh": "新的画教会我{d1}。"}]},
	"draw.top": {
		"goal": [
			{"en": "Can I learn new doodles?", "ms": "Boleh saya belajar lukisan baru?", "zh": "我能学新的涂鸦吗？"},
			{"en": "Can I learn the {d1} and the {d2}?", "ms": "Boleh saya belajar {d1} dan {d2}?", "zh": "我能学会{d1}和{d2}吗？"},
			{"en": "More doodles! Can I keep learning?", "ms": "Lebih banyak lukisan! Boleh saya terus belajar?", "zh": "更多涂鸦！我能继续学吗？"}],
		"lesson": [
			{"en": "Now I know new doodles.", "ms": "Sekarang saya tahu lukisan baru.", "zh": "现在我会新的涂鸦了。"},
			{"en": "Now I can guess the {d1} too.", "ms": "Sekarang saya boleh teka {d1} juga.", "zh": "现在我也能猜出{d1}了。"},
			{"en": "Every drawing teaches me something new.", "ms": "Setiap lukisan ajar saya benda baru.", "zh": "每幅画都教我新东西。"}]},

	"make.1": {
		"goal": [
			{"en": "What if I mix two critters?", "ms": "Kalau saya campur dua makhluk?", "zh": "两只小怪物混在一起会怎样？"},
			{"en": "Which two should I mix?", "ms": "Dua mana patut saya campur?", "zh": "我该混哪两只？"},
			{"en": "What will hatch if I mix?", "ms": "Apa akan menetas kalau saya campur?", "zh": "混在一起会孵出什么？"}],
		"lesson": [
			{"en": "Now I know. Mixing makes new ones.", "ms": "Sekarang saya tahu. Campuran buat yang baru.", "zh": "现在我知道了，混一混就有新的。"},
			{"en": "A new critter, made from yours.", "ms": "Makhluk baru, daripada makhluk kamu.", "zh": "一只新的小怪物，来自你的。"},
			{"en": "It's new, but it looks like yours.", "ms": "Ia baru, tapi macam makhluk kamu.", "zh": "它是新的，但像你的。"}]},
	"make.2": {
		"goal": [
			{"en": "Can I make these wishes?", "ms": "Boleh saya buat hajat ini?", "zh": "我能做出这些愿望吗？"},
			{"en": "Can I make a {paint} critter?", "ms": "Boleh saya buat makhluk {paint}?", "zh": "我能做出{paint}的小怪物吗？"},
			{"en": "A wish for {paint}! How?", "ms": "Hajat {paint}! Macam mana?", "zh": "想要{paint}的！怎么做？"}],
		"lesson": [
			{"en": "I make them from what I've seen.", "ms": "Saya buat daripada apa yang saya nampak.", "zh": "我用见过的东西来做。"},
			{"en": "Your {paint} critter helped me make it.", "ms": "Makhluk {paint} kamu bantu saya.", "zh": "你的{paint}小怪物帮了我。"},
			{"en": "I mixed {paint} from your critters.", "ms": "Saya campur {paint} daripada makhluk kamu.", "zh": "我用你的小怪物混出了{paint}。"}]},
	"make.3": {
		"goal": [
			{"en": "Can hats mix too?", "ms": "Topi pun boleh dicampur?", "zh": "帽子也能混吗？"},
			{"en": "Can I make one with a {hat}?", "ms": "Boleh saya buat yang ada {hat}?", "zh": "我能做一只戴{hat}的吗？"},
			{"en": "Where does a {hat} come from?", "ms": "{hat} datang dari mana?", "zh": "{hat}从哪里来？"}],
		"lesson": [
			{"en": "Hats mix too, from your examples.", "ms": "Topi pun boleh campur, daripada contoh kamu.", "zh": "帽子也能混，来自你的例子。"},
			{"en": "The {hat} came from your critters.", "ms": "{hat} itu datang daripada makhluk kamu.", "zh": "{hat}来自你的小怪物。"},
			{"en": "Mixing gave the new one a {hat}.", "ms": "Campuran beri yang baru {hat}.", "zh": "混合让新的小怪物有了{hat}。"}]},
	"make.top": {
		"goal": [
			{"en": "Can I make all six wishes?", "ms": "Boleh saya buat keenam-enam hajat?", "zh": "我能做出全部六个愿望吗？"},
			{"en": "Six wishes! Can we make them all?", "ms": "Enam hajat! Boleh kita buat semua?", "zh": "六个愿望！我们都能做出来吗？"},
			{"en": "So many wishes. Where do I start?", "ms": "Banyak hajat. Saya mula di mana?", "zh": "好多愿望，我从哪里开始？"}],
		"lesson": [
			{"en": "AI makes new things from examples.", "ms": "AI buat benda baru daripada contoh.", "zh": "AI 用例子做出新东西。"},
			{"en": "Every new one came from yours.", "ms": "Setiap yang baru datang daripada kamu punya.", "zh": "每只新的都来自你的。"},
			{"en": "Your examples made every new one.", "ms": "Contoh kamu buat setiap yang baru.", "zh": "你的例子做出了每一只新的。"}]},

	"suggest.1": {
		"goal": [
			{"en": "What food do you like?", "ms": "Kamu suka makanan apa?", "zh": "你喜欢什么食物？"},
			{"en": "What's on your picnic mat?", "ms": "Apa ada atas tikar kamu?", "zh": "你的野餐垫上有什么？"},
			{"en": "Can I guess what you'd like?", "ms": "Boleh saya teka apa kamu suka?", "zh": "我能猜你喜欢什么吗？"}],
		"lesson": [
			{"en": "Now I know what food you like.", "ms": "Sekarang saya tahu makanan kesukaan kamu.", "zh": "现在我知道你喜欢什么了。"},
			{"en": "I suggested food like yours.", "ms": "Saya cadang makanan macam kamu punya.", "zh": "我推荐了和你的一样的食物。"},
			{"en": "Your food helped me suggest more.", "ms": "Makanan kamu bantu saya cadang lagi.", "zh": "你的食物帮我推荐更多。"}]},
	"suggest.2": {
		"goal": [
			{"en": "Who likes what you like?", "ms": "Siapa suka apa yang kamu suka?", "zh": "谁和你喜欢一样的？"},
			{"en": "Which friend is like you?", "ms": "Kawan mana macam kamu?", "zh": "哪个朋友和你像？"},
			{"en": "What would your friends pick?", "ms": "Apa kawan kamu akan pilih?", "zh": "你的朋友会选什么？"}],
		"lesson": [
			{"en": "Friends like you help me suggest.", "ms": "Kawan macam kamu bantu saya cadang.", "zh": "和你像的朋友帮我推荐。"},
			{"en": "Alike friends help me suggest food.", "ms": "Kawan yang serupa bantu saya cadang.", "zh": "相像的朋友帮我推荐食物。"},
			{"en": "Friends who match help me suggest.", "ms": "Kawan yang sepadan bantu saya cadang.", "zh": "相配的朋友帮我推荐。"}]},
	"suggest.3": {
		"goal": [
			{"en": "What if you don't like it?", "ms": "Kalau kamu tak suka?", "zh": "不喜欢的话呢？"},
			{"en": "Did I get it right?", "ms": "Betulkah cadangan saya?", "zh": "我推荐得对吗？"},
			{"en": "Is this one for you?", "ms": "Ini untuk kamu?", "zh": "这个适合你吗？"}],
		"lesson": [
			{"en": "\"No thanks\" teaches me too.", "ms": "\"Tak nak\" pun mengajar saya.", "zh": "“不用了”也能教我。"},
			{"en": "Your yes and no both teach me.", "ms": "Ya dan tidak kamu sama-sama ajar saya.", "zh": "你的要和不要都在教我。"},
			{"en": "Now I know what to skip.", "ms": "Sekarang saya tahu apa nak langkau.", "zh": "现在我知道该跳过什么了。"}]},
	"suggest.top": {
		"goal": [
			{"en": "Can I learn what you like?", "ms": "Boleh saya belajar apa kamu suka?", "zh": "我能学会你喜欢什么吗？"},
			{"en": "New food! What will you like?", "ms": "Makanan baru! Apa kamu suka?", "zh": "新食物！你会喜欢什么？"},
			{"en": "Shall I suggest something?", "ms": "Nak saya cadang sesuatu?", "zh": "要我推荐点什么吗？"}],
		"lesson": [
			{"en": "Your yes and no teach me.", "ms": "Ya dan tidak kamu mengajar saya.", "zh": "你的要和不要教会了我。"},
			{"en": "Now my suggestions fit you better.", "ms": "Sekarang cadangan saya lebih sesuai.", "zh": "现在我的推荐更适合你了。"},
			{"en": "I learn more with every answer.", "ms": "Saya belajar lagi dengan setiap jawapan.", "zh": "每个回答都让我学得更多。"}]},

	"free.1": {
		"goal": [
			{"en": "Can I guess from just a few?", "ms": "Boleh saya teka daripada sikit saja?", "zh": "只看几个我能猜吗？"},
			{"en": "Can you teach me a few things?", "ms": "Boleh kamu ajar saya sedikit?", "zh": "你能教我几样东西吗？"},
			{"en": "Which ones are alike?", "ms": "Yang mana sama?", "zh": "哪些是一样的？"}],
		"lesson": [
			{"en": "Now I can guess the rest.", "ms": "Sekarang saya boleh teka yang lain.", "zh": "现在其余的我也能猜了。"},
			{"en": "A few examples, and I guessed more.", "ms": "Sedikit contoh, dan saya teka lagi.", "zh": "几个例子，我就猜出更多了。"},
			{"en": "You taught some. I guessed the rest.", "ms": "Kamu ajar sedikit. Saya teka yang lain.", "zh": "你教了几个，其余的我猜出来了。"}]},
}


## The `part` ("goal" or "lesson") of level `key` in `lang`; English if that language isn't written yet; "" if none.
## `pick`: which wording (a part may hold a list of them: the goal's wording i goes with the lesson's wording i).
## `names`: what fills the line's {slots}: slot -> a NAMES id, or {en, ms, zh} words.
static func text(key: String, part: String, lang: String, pick := 0, names := {}) -> String:
	var words := _wording(key, part, pick)
	var t: String = words.get(lang, words.get("en", ""))
	for slot in names:
		t = t.replace("{%s+s}" % slot, name(names[slot], lang, true)).replace("{%s}" % slot, name(names[slot], lang))
	if lang != "zh" and t.length() > 0:
		t = t[0].to_upper() + t.substr(1)   # (a line may start with a name: "Purple was new to me.")
	return t


## How many wordings level `key` has (its goal's).
static func wordings(key: String) -> int:
	var w = _entry(key).get("goal", {})
	return w.size() if w is Array else 1


## The wordings of `key` whose {slots} `names` can all fill (every one if none needs more than it has).
static func fitting(key: String, names: Dictionary) -> Array:
	var out := []
	for i in wordings(key):
		var ok := true
		for part in ["goal", "lesson"]:
			var en: String = _wording(key, part, i).get("en", "")
			var at := en.find("{")
			while at >= 0 and ok:
				ok = names.has(en.substr(at + 1, en.find("}", at) - at - 1).trim_suffix("+s"))
				at = en.find("{", at + 1)
		if ok:
			out.append(i)
	return out


## A thing's name in `lang`: `id` is a NAMES id or {en, ms, zh} words; English if that language has none.
## `more`: the English for more than one ({slot+s} in a line): "pl" if given, else an "s" on the end. Malay and
## Chinese say the same either way.
static func name(id, lang: String, more := false) -> String:
	var words: Dictionary = id if id is Dictionary else NAMES.get(str(id), more_names.get(str(id), {"en": str(id)}))
	if more and lang == "en":
		return words.get("pl", words.get("en", "") + "s")
	return words.get(lang, words.get("en", ""))


## The colour a child would call `c`, as a NAMES id: by its hue, as a child sorts colours (nearest-colour matching
## calls a lavender "blue"). Pale and nearly grey: white or grey; dark orange: brown; light red: pink.
static func colour_id(c: Color) -> String:
	var h := c.h * 360.0
	if c.s < 0.18:
		return "white" if c.v > 0.85 else "grey"
	if h >= 330.0 or h < 15.0:
		return "pink" if c.s < 0.4 and c.v > 0.85 else "red"
	if h < 40.0:
		return "brown" if c.v < 0.78 else "orange"
	if h < 65.0:
		return "yellow"
	if h < 165.0:
		return "green"
	if h < 250.0:
		return "blue"
	if h < 290.0:
		return "purple"
	return "pink"


static func _wording(key: String, part: String, pick: int) -> Dictionary:
	var w = _entry(key).get(part, {})
	if w is Array:
		return w[pick % w.size()] if not w.is_empty() else {}
	return w


## What the lines' {slots} can name. Malay: plain everyday words; Chinese: what a child would say.
const NAMES := {
	"red": {"en": "red", "ms": "merah", "zh": "红色"},
	"orange": {"en": "orange", "ms": "oren", "zh": "橙色"},
	"yellow": {"en": "yellow", "ms": "kuning", "zh": "黄色"},
	"green": {"en": "green", "ms": "hijau", "zh": "绿色"},
	"blue": {"en": "blue", "ms": "biru", "zh": "蓝色"},
	"purple": {"en": "purple", "ms": "ungu", "zh": "紫色"},
	"pink": {"en": "pink", "ms": "merah jambu", "zh": "粉红色"},
	"white": {"en": "white", "ms": "putih", "zh": "白色"},
	"grey": {"en": "grey", "ms": "kelabu", "zh": "灰色"},
	"brown": {"en": "brown", "ms": "coklat", "zh": "棕色"},
	"bread": {"en": "bread", "ms": "roti", "zh": "面包", "pl": "bread"},
	"lettuce": {"en": "lettuce", "ms": "daun salad", "zh": "生菜", "pl": "lettuce"},
	"cucumber": {"en": "cucumber", "ms": "timun", "zh": "黄瓜"},
	"tomato": {"en": "tomato", "ms": "tomato", "zh": "番茄", "pl": "tomatoes"},
	"pepper": {"en": "pepper", "ms": "lada benggala", "zh": "甜椒"},
	"cheese": {"en": "cheese", "ms": "keju", "zh": "芝士", "pl": "cheese"},
	"egg": {"en": "egg", "ms": "telur", "zh": "鸡蛋"},
	"chicken": {"en": "chicken", "ms": "ayam", "zh": "鸡肉", "pl": "chicken"},
	"fish": {"en": "fish", "ms": "ikan", "zh": "鱼", "pl": "fish"},
	"jam": {"en": "jam", "ms": "jem", "zh": "果酱", "pl": "jam"},
	"honey": {"en": "honey", "ms": "madu", "zh": "蜂蜜", "pl": "honey"},
	"banana": {"en": "banana", "ms": "pisang", "zh": "香蕉"},
	"f_apple": {"en": "apple", "ms": "epal", "zh": "苹果"},
	"f_grapes": {"en": "grapes", "ms": "anggur", "zh": "葡萄", "pl": "grapes"},
	"f_pear": {"en": "pear", "ms": "pir", "zh": "梨"},
	"f_orange": {"en": "orange", "ms": "oren", "zh": "橙子"},
	"strawberry": {"en": "strawberry", "ms": "strawberi", "zh": "草莓", "pl": "strawberries"},
	"rule_red": {"en": "red fruit", "ms": "buah merah", "zh": "红色的水果"},
	"rule_round": {"en": "round fruit", "ms": "buah bulat", "zh": "圆圆的水果"},
	"rule_leaf": {"en": "fruit with a leaf", "ms": "buah berdaun", "zh": "有叶子的水果"},
	"w_rain": {"en": "rain", "ms": "hujan", "zh": "雨"},
	"w_sun": {"en": "sunshine", "ms": "cahaya matahari", "zh": "阳光"},
	"w_rainbow": {"en": "a rainbow", "ms": "pelangi", "zh": "彩虹"},
	"w_snow": {"en": "snow", "ms": "salji", "zh": "雪"},
	"carrot": {"en": "carrot", "ms": "lobak merah", "zh": "胡萝卜"},
	"corn": {"en": "corn", "ms": "jagung", "zh": "玉米", "pl": "corn"},
	"peapod": {"en": "pea pod", "ms": "kacang pis", "zh": "豌豆"},
	"pumpkin": {"en": "pumpkin", "ms": "labu", "zh": "南瓜"},
	"mushroom": {"en": "mushroom", "ms": "cendawan", "zh": "蘑菇"},
	"broccoli": {"en": "broccoli", "ms": "brokoli", "zh": "西兰花", "pl": "broccoli"},
	"potato": {"en": "potato", "ms": "kentang", "zh": "马铃薯", "pl": "potatoes"},
	"eggplant": {"en": "eggplant", "ms": "terung", "zh": "茄子"},
	"onion": {"en": "onion", "ms": "bawang", "zh": "洋葱"},
	"cabbage": {"en": "cabbage", "ms": "kubis", "zh": "包菜"},
	"radish": {"en": "radish", "ms": "lobak", "zh": "萝卜", "pl": "radishes"},
	"day_sun": {"en": "sunny days", "ms": "hari panas", "zh": "晴天"},
	"day_rain": {"en": "rainy days", "ms": "hari hujan", "zh": "雨天"},
	"day_snow": {"en": "snowy days", "ms": "hari bersalji", "zh": "下雪天"},
	"sunhat": {"en": "a sun hat", "ms": "topi matahari", "zh": "遮阳帽"},
	"tshirt": {"en": "a T-shirt", "ms": "baju-T", "zh": "T恤"},
	"sandals": {"en": "sandals", "ms": "sandal", "zh": "凉鞋"},
	"rainhat": {"en": "a rain hat", "ms": "topi hujan", "zh": "雨帽"},
	"raincoat": {"en": "a raincoat", "ms": "baju hujan", "zh": "雨衣"},
	"wellies": {"en": "rain boots", "ms": "but hujan", "zh": "雨靴"},
	"woolhat": {"en": "a wool hat", "ms": "topi bulu", "zh": "毛线帽"},
	"puffycoat": {"en": "a puffy coat", "ms": "kot tebal", "zh": "羽绒服"},
	"snowboots": {"en": "snow boots", "ms": "but salji", "zh": "雪靴"},
	"ladybird": {"en": "ladybird", "ms": "kumbang kura-kura", "zh": "瓢虫"},
	"bee": {"en": "bee", "ms": "lebah", "zh": "蜜蜂"},
	"butterfly": {"en": "butterfly", "ms": "rama-rama", "zh": "蝴蝶", "pl": "butterflies"},
	"caterpillar": {"en": "caterpillar", "ms": "ulat", "zh": "毛毛虫"},
	"snail": {"en": "snail", "ms": "siput", "zh": "蜗牛"},
	"beetle": {"en": "beetle", "ms": "kumbang", "zh": "甲虫"},
	"ant": {"en": "ant", "ms": "semut", "zh": "蚂蚁"},
	"dragonfly": {"en": "dragonfly", "ms": "pepatung", "zh": "蜻蜓", "pl": "dragonflies"},
	"grasshopper": {"en": "grasshopper", "ms": "belalang", "zh": "蚱蜢"},
	"firefly": {"en": "firefly", "ms": "kelip-kelip", "zh": "萤火虫", "pl": "fireflies"},
	"spider": {"en": "spider", "ms": "labah-labah", "zh": "蜘蛛"},
	"pillbug": {"en": "pill bug", "ms": "serangga bola", "zh": "西瓜虫"},
	"star": {"en": "star", "ms": "bintang", "zh": "星星"},
	"heart": {"en": "heart", "ms": "hati", "zh": "爱心"},
	"moon": {"en": "moon", "ms": "bulan", "zh": "月亮"},
	"circle": {"en": "circle", "ms": "bulatan", "zh": "圆形"},
	"square": {"en": "square", "ms": "segi empat", "zh": "正方形"},
	"triangle": {"en": "triangle", "ms": "segi tiga", "zh": "三角形"},
	"diamond": {"en": "diamond", "ms": "wajik", "zh": "菱形"},
	"oval": {"en": "oval", "ms": "bujur", "zh": "椭圆形"},
	"hexagon": {"en": "hexagon", "ms": "heksagon", "zh": "六边形"},
	"plus": {"en": "plus", "ms": "tambah", "zh": "加号", "pl": "pluses"},
	"arrow": {"en": "arrow", "ms": "anak panah", "zh": "箭头"},
	"drop": {"en": "drop", "ms": "titisan", "zh": "水滴"},
	"crab": {"en": "crab", "ms": "ketam", "zh": "螃蟹"},
	"octopus": {"en": "octopus", "ms": "sotong kurita", "zh": "章鱼", "pl": "octopuses"},
	"jellyfish": {"en": "jellyfish", "ms": "obor-obor", "zh": "水母", "pl": "jellyfish"},
	"starfish": {"en": "starfish", "ms": "tapak sulaiman", "zh": "海星", "pl": "starfish"},
	"whale": {"en": "whale", "ms": "ikan paus", "zh": "鲸鱼"},
	"seahorse": {"en": "seahorse", "ms": "kuda laut", "zh": "海马"},
	"shell": {"en": "shell", "ms": "cengkerang", "zh": "贝壳"},
	"dolphin": {"en": "dolphin", "ms": "lumba-lumba", "zh": "海豚"},
	"shrimp": {"en": "shrimp", "ms": "udang", "zh": "虾", "pl": "shrimp"},
	"pufferfish": {"en": "pufferfish", "ms": "ikan buntal", "zh": "河豚", "pl": "pufferfish"},
	"stingray": {"en": "stingray", "ms": "ikan pari", "zh": "魟鱼"},
	"dog": {"en": "dog", "ms": "anjing", "zh": "狗"},
	"cat": {"en": "cat", "ms": "kucing", "zh": "猫"},
	"bunny": {"en": "bunny", "ms": "arnab", "zh": "兔子", "pl": "bunnies"},
	"goldfish": {"en": "goldfish", "ms": "ikan emas", "zh": "金鱼", "pl": "goldfish"},
	"bird": {"en": "bird", "ms": "burung", "zh": "小鸟"},
	"turtle": {"en": "turtle", "ms": "kura-kura", "zh": "乌龟"},
	"hamster": {"en": "hamster", "ms": "hamster", "zh": "仓鼠"},
	"parrot": {"en": "parrot", "ms": "burung kakak tua", "zh": "鹦鹉"},
	"mouse": {"en": "mouse", "ms": "tikus", "zh": "老鼠", "pl": "mice"},
	"lizard": {"en": "lizard", "ms": "cicak", "zh": "蜥蜴"},
	"frog": {"en": "frog", "ms": "katak", "zh": "青蛙"},
	"hedgehog": {"en": "hedgehog", "ms": "landak", "zh": "刺猬"},
	"daisy": {"en": "daisy", "ms": "bunga daisi", "zh": "雏菊", "pl": "daisies"},
	"tulip": {"en": "tulip", "ms": "tulip", "zh": "郁金香"},
	"sunflower": {"en": "sunflower", "ms": "bunga matahari", "zh": "向日葵"},
	"mapleleaf": {"en": "maple leaf", "ms": "daun mapel", "zh": "枫叶", "pl": "maple leaves"},
	"roundleaf": {"en": "round leaf", "ms": "daun bulat", "zh": "圆叶子", "pl": "round leaves"},
	"longleaf": {"en": "long leaf", "ms": "daun panjang", "zh": "长叶子", "pl": "long leaves"},
	"rose": {"en": "rose", "ms": "bunga ros", "zh": "玫瑰"},
	"cactus": {"en": "cactus", "ms": "kaktus", "zh": "仙人掌", "pl": "cactuses"},
	"clover": {"en": "clover", "ms": "semanggi", "zh": "三叶草"},
	"fern": {"en": "fern", "ms": "paku pakis", "zh": "蕨"},
	"bluebell": {"en": "bluebell", "ms": "bunga loceng biru", "zh": "风铃草"},
	"oakleaf": {"en": "oak leaf", "ms": "daun oak", "zh": "橡树叶", "pl": "oak leaves"},
	"house": {"en": "house", "ms": "rumah", "zh": "房子"},
	"tree": {"en": "tree", "ms": "pokok", "zh": "树"},
	"umbrella": {"en": "umbrella", "ms": "payung", "zh": "雨伞"},
	"kite": {"en": "kite", "ms": "layang-layang", "zh": "风筝"},
	"cup": {"en": "cup", "ms": "cawan", "zh": "杯子"},
	"key": {"en": "key", "ms": "kunci", "zh": "钥匙"},
	"sun": {"en": "sun", "ms": "matahari", "zh": "太阳"},
	"rainbow": {"en": "rainbow", "ms": "pelangi", "zh": "彩虹"},
	"hat": {"en": "hat", "ms": "topi", "zh": "帽子"},
	"sock": {"en": "sock", "ms": "stoking", "zh": "袜子"},
	"book": {"en": "book", "ms": "buku", "zh": "书"},
	"clock": {"en": "clock", "ms": "jam", "zh": "时钟"},
	"hat_party": {"en": "party hat", "ms": "topi parti", "zh": "派对帽"},
	"hat_flower": {"en": "flower hat", "ms": "topi bunga", "zh": "花帽"},
	"hat_bow": {"en": "bow", "ms": "reben", "zh": "蝴蝶结"},
}
