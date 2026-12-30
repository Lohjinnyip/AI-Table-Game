extends "res://scripts/level_rules.gd"
## World 1, "Two cooks", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: every world "like sandbox but
## with tasks that is like up for the user to figureout with a little guide"; the robot's wishes as a picture in its
## thought cloud; a wish come true makes the world grow).
##
## A busy little kitchen, open from the start, with nothing to finish:
##   Play:   stack any sandwich from the pantry onto the robot cook's teaching plate (four layers make one). The robot
##           keeps it (its newest three sit by it) and at once makes one itself, in the style it learned. The rule
##           cook follows its recipe card (written as the kitchen opens; drag an ingredient onto a step to change it,
##           tap a step to rub it out). The bell: both cooks make a sandwich. Finished sandwiches can be picked up off
##           the cooks' plates: to the robot (it eats it), onto the teaching plate (it learns it), to a customer, into
##           the toaster. An ingredient let go on the table stays there for a teammate to carry on.
##   Lesson: the pantry delivery changes now and then (one filling runs out, another of the same kind comes: the crate
##           glides off and the bin glows). The rule cook stops with a "?" at a step its card names that isn't there
##           any more: a rule only knows what was written. The robot makes one in the same style with what there is.
##   Wishes: the robot's WishCloud, one picture, three dots. Three kinds, in turn and then mixed:
##           style: a sandwich picture (sweet inside, green and red, ...): filled each time the robot makes one in
##             that style (it copies the kinds of the examples it keeps, so its older examples must be outnumbered);
##           rule: the rule cook with a sandwich: filled each time the rule cook finishes one (deliveries come often:
##             kids fix its card);
##           cafe: a happy customer: filled by each customer handed a sandwich with what their bubble shows (the rule
##             cook makes it exactly from its card; the robot copies a style and may use a lookalike: check first).
##   Grows:  each wish come true: a dance, the lesson line, a star, then a new kitchen look and a new pantry; the first
##           time a toaster, the second time a cafe table where customers come and sit. The robot keeps its examples.
## Never stuck: every kind of filling is always on the shelf (a delivery swaps a filling for another of its kind), the
## card can always be rewritten, the customers' fillings are never delivered away, and a robot with the wrong style
## learns from the next examples. The hint hand shows teaching the first sandwich, then only after a quiet while.

const Rules := preload("res://scripts/level_rules.gd")

const TALK_STYLE := "play_rules"         # the robot's lines for each kind of wish
const TALK_CARD := "play_rules.card"
const TALK_CAFE := "play_rules.cafe"
const WISH_DOTS := 3
const CHEER_SECONDS := 2.6
const PLAY_HINT_AFTER := 20.0            # after the first sandwich, the hand hints only after this long without progress
const LAYER_HALF := Vector2(30, 30)      # one ingredient layer's picture (plates, cards, the robot's memory)
const LAYER_R := 27.0
const DELIVER_EVERY := 3                 # a delivery comes with every this many-th cook ...
const DELIVER_EVERY_RULE := 2            # ... and more often while the robot wishes the rule cook could finish one
const SANDWICH_SCALE := 0.8              # a sandwich card resting on the table
## The sandwich styles a wish may ask for (the kind of thing in each layer, bottom first). The first wish of a visit
## picks one of the first EASY.
const STYLES := [
	["bread", "green", "protein", "bread"],
	["bread", "sweet", "sweet", "bread"],
	["bread", "red", "green", "bread"],
	["bread", "protein", "red", "bread"],
	["bread", "protein", "protein", "bread"],
	["bread", "green", "red", "protein"],    # no lid
	["bread", "sweet", "protein", "bread"],
	["green", "bread", "red", "bread"],      # a silly one: green under the bread
]
const EASY := 3
## The kitchen's looks, one more each time it grows (one theme: a cafe kitchen). Floor and its pattern, the worktops'
## top and wooden edge, and the rule cook's colours.
const PLAY_LOOKS := [
	{"floor": Color("f5f2ea"), "tile": Color("dfeaf2"), "counter": Color("f8f0e1"), "wood": Color("d9b48a"),
		"rule": Color("9cc9e8"), "rule_dark": Color("7fb0d6"), "pattern": "check"},     # sky check
	{"floor": Color("f7f0ee"), "tile": Color("efdfe6"), "counter": Color("f6ecdc"), "wood": Color("c9a27a"),
		"rule": Color("b39ddb"), "rule_dark": Color("9a84c7"), "pattern": "planks"},    # lavender planks
	{"floor": Color("f2f5ee"), "tile": Color("dcefe2"), "counter": Color("f8f1e1"), "wood": Color("d2ac80"),
		"rule": Color("8cc084"), "rule_dark": Color("74ad6c"), "pattern": "dots"},      # mint dots
	{"floor": Color("f8f0e7"), "tile": Color("f5dcc8"), "counter": Color("fbf2e4"), "wood": Color("cf9f74"),
		"rule": Color("f2a649"), "rule_dark": Color("de9236"), "pattern": "diamonds"},  # peach diamonds
	{"floor": Color("f7f4e6"), "tile": Color("f1e8bd"), "counter": Color("f9f3e2"), "wood": Color("c8a27c"),
		"rule": Color("e58fa6"), "rule_dark": Color("d27891"), "pattern": "check"},     # lemon check
]
## The toys that come as the kitchen grows, in order.
const TOYS: Array[String] = ["toaster", "cafe"]
const TOASTER_AT := Vector2(0, 160)      # below the bell, between the cooks (shared kitchen place, see kit())
const TOASTER_HALF := Vector2(70, 56)
const TOASTER_R := 60.0
const TOAST_SECONDS := 1.6
const TOAST_OUT := Vector2(118, -10)     # where a toasted sandwich lands, from the toaster
const CAFE_R := 432.0                    # the customer's place from the middle
const BUBBLE_R := 425.0                  # their wish bubble
const CUST_SCALE := 0.78
const CUST_GAP := 1.4                    # seconds between one customer leaving and the next walking in
const PLAY_CUST_COLS := [Color("f6b48f"), Color("b39ddb"), Color("8cc084"), Color("f2a649"), Color("9cc9e8"),
	Color("e58fa6")]

var grow := 0                    # wishes come true this visit
var deco := 0                    # the kitchen's look now (PLAY_LOOKS)
var deco_base := 0               # this visit's first look
var wish := {}                   # {kind: style/rule/cafe, pattern (style), pic (style)}
var dots := 0
var play := "play"               # "play", or "cheer" while a wish comes true
var cloud_pop := -1.0            # seconds since the wish cloud popped (a wish came true), or -1
var used_styles: Array = []
var last_kind := ""
var lesson := {}                 # what the robot's thought bubble shows with its lesson: {kind, list}
var cook_rule := false           # the rule cook takes part in this cook
var cook_robot := false          # the robot does
var want_bell := false           # a cook asked for while one was going on (or during the dance)
var want_robot := false
var cooks := 0                   # cooks this visit
var cooks_since := 0             # cooks since the last delivery
var toys := {}                   # toy -> {in (0..1 popping in)}
var toast := {}                  # {t, layers} while the toaster toasts
var toaster_wobble := 0.0
var cafe_fill: Array = []        # the fillings customers ask for this pantry (never delivered away)
var cafe_orders: Array = []      # their orders, in turn
var cafe_i := 0
var cust := {}                   # the customer now: {state: walk/wait/unsure/happy/leave, t, order, col}
var cust_gap := 0.0
var served_list: Array = []      # sandwiches customers took during this wish (its lesson's thought picture)
var bin_new: Array[float] = []   # seconds of glow left round a bin a delivery just filled
var crates: Array = []           # delivery crates gliding off: [bin, t]
var mem_wobble := [0.0, 0.0, 0.0]


## A finished sandwich, picked up off a cook's plate (or out of the toaster). Its picture is a blank card and one
## ingredient picture per layer (made as the kitchen opens), so no new picture is made for each sandwich.
class PlaySandwichCard extends Card:
	const R := preload("res://scripts/level_rules.gd")

	func _look() -> Variant:
		return [roundi(lift * LIFT_STEPS), item["sandwich"], item.get("toasted", false)]

	func _draw() -> void:
		Card._make_blanks(self)
		var stretch := Vector2.ONE
		if _squish > 0.0:
			var k := 1.0 - _squish / SQUISH_SECONDS
			var f := sin(k * TAU) * 0.13 * _squish_amount * (1.0 - k)
			stretch = Vector2(1.0 + f, 1.0 - f)
		if _spin > 0.0:
			_draw_pop_stars()
		var step := roundi(lift * LIFT_STEPS)
		if step == 0:
			Stamp.draw(self, "play sw rest", Card._blank_half(0), func(ci: CanvasItem): Card._paint_blank_step(ci, 0),
				Vector2.ZERO, 0.0, Color.WHITE, stretch)
		else:
			Stamp.draw(self, "card blank %d" % step, Card._blank_half(step),
				func(ci: CanvasItem): Card._paint_blank_step(ci, step), Vector2.ZERO, 0.0, Color.WHITE, stretch)
		var toasted: bool = item.get("toasted", false)
		var tint := Color(1.0, 0.84, 0.64) if toasted else Color.WHITE
		var layers: Array = item["sandwich"]
		for j in layers.size():
			var k: String = layers[j]
			Stamp.draw(self, "play layer " + k, Vector2(30, 30),
				func(ci: CanvasItem): R.Ingredients.draw(ci, k, Vector2.ZERO, 27.0),
				Vector2(0, 20 - j * 13.0) * stretch, 0.0, tint, stretch)
		if toasted:
			Stamp.draw(self, "play toast marks", Vector2(40, 30), PlaySandwichCard.paint_marks, Vector2.ZERO, 0.0,
				Color.WHITE, stretch)

	## Grill lines across a toasted sandwich.
	static func paint_marks(ci: CanvasItem) -> void:
		for i in 3:
			var y := -12.0 + i * 12.0
			ci.draw_line(Vector2(-30, y + 6), Vector2(30, y - 6), Color(0.45, 0.27, 0.12, 0.55), 4.0)


func restart() -> void:
	_add_lines()
	round_id += 1
	round_i = 0
	look = 0   # (the old levels' look; this kitchen's look is `deco`)
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	loose.clear()
	resting.clear()
	seat_uses.clear()
	job = false
	learner.shown.clear()
	many = Players.count >= 3
	ks = MANY_SCALE if many else 1.0
	bin_r = MANY_BIN_R if many else BIN_R
	robot.position = kit(ROBOT_AT)
	robot.scale = Vector2.ONE * ks
	bin_angles = many_bin_angles() if many else BIN_ANGLES
	grow = 0
	deco_base = randi() % PLAY_LOOKS.size()
	deco = deco_base
	used_styles.clear()
	last_kind = ""
	toys.clear()
	toast = {}
	cust = {}
	cust_gap = 0.0
	served_list.clear()
	crates.clear()
	bin_new.clear()
	for i in 9:   # (the most bins: 3 kids)
		bin_new.append(0.0)
	show_plate.clear()
	rule_plate.clear()
	robot_plate.clear()
	robot_plan.clear()
	rule_stuck = -1
	cook_step = 0
	cook_time = 0.0
	cook_rule = false
	cook_robot = false
	want_bell = false
	want_robot = false
	cooks = 0
	cooks_since = 0
	runs = 0
	taught = 0
	_flying = 0
	phase = Phase.SETUP
	phase_time = 0.0
	idle_time = 0.0
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	_new_pantry()
	_early_always()
	_start_wish()
	goal_at = time


func _add_lines() -> void:
	TalkLines.add(TALK_STYLE, {
		"goal": [
			{"en": "Can you show me this kind?", "ms": "Boleh tunjuk saya jenis ini?", "zh": "可以给我看这种吗？"},
			{"en": "How do you make this one?", "ms": "Macam mana kamu buat yang ini?", "zh": "这个怎么做？"},
			{"en": "Can I learn this style?", "ms": "Boleh saya belajar gaya ini?", "zh": "我能学会这种做法吗？"}],
		"lesson": [
			{"en": "Now I know. I copied your style.", "ms": "Sekarang saya tahu. Saya tiru gaya kamu.", "zh": "现在我知道了，我学了你的做法。"},
			{"en": "Your examples taught me this style.", "ms": "Contoh kamu ajar saya gaya ini.", "zh": "你的例子教会了我这种做法。"},
			{"en": "Now I know. New things fit too.", "ms": "Sekarang saya tahu. Benda baru pun sesuai.", "zh": "现在我知道了，新的东西也能用。"}]})
	TalkLines.add(TALK_CARD, {
		"goal": [
			{"en": "Can the rule cook finish one?", "ms": "Boleh tukang masak peraturan siapkan satu?", "zh": "规则厨师能做完一个吗？"},
			{"en": "Why did the rule cook stop?", "ms": "Kenapa tukang masak peraturan berhenti?", "zh": "规则厨师为什么停下了？"},
			{"en": "What is on its card?", "ms": "Apa ada pada kadnya?", "zh": "它的卡片上写了什么？"}],
		"lesson": [
			{"en": "Now I know. People write the rules.", "ms": "Sekarang saya tahu. Orang tulis peraturan.", "zh": "现在我知道了，规则是人写的。"},
			{"en": "Now I know. It only knows its card.", "ms": "Sekarang saya tahu. Ia cuma tahu kadnya.", "zh": "现在我知道了，它只知道卡片上的。"},
			{"en": "Now I know. You fixed its card.", "ms": "Sekarang saya tahu. Kamu betulkan kadnya.", "zh": "现在我知道了，你改好了它的卡片。"}]})
	TalkLines.add(TALK_CAFE, {
		"goal": [
			{"en": "A customer! What do they want?", "ms": "Ada pelanggan! Mereka nak apa?", "zh": "有客人！他们要什么？"},
			{"en": "Can we make their order?", "ms": "Boleh kita buat pesanan mereka?", "zh": "我们能做他们点的吗？"},
			{"en": "Who can make this order?", "ms": "Siapa boleh buat pesanan ini?", "zh": "谁能做这个？"}],
		"lesson": [
			{"en": "Now I know. We check before serving.", "ms": "Sekarang saya tahu. Kita semak dulu.", "zh": "现在我知道了，上菜前要检查。"},
			{"en": "Now I know. I look closely at orders.", "ms": "Sekarang saya tahu. Saya tengok pesanan betul-betul.", "zh": "现在我知道了，我要看清楚点了什么。"},
			{"en": "Now I know. Rules and learning both help.", "ms": "Sekarang saya tahu. Peraturan dan belajar membantu.", "zh": "现在我知道了，规则和学习都有用。"}]})


# ---------------------------------------------------------------- the pantry, the card and the wishes

## A new pantry (as the kitchen opens or grows): the rule cook gets a card written for it, and the customers'
## fillings are picked from it.
func _new_pantry() -> void:
	pantry = deal_pantry(3 if Players.count == 3 else 2)
	seen = pantry.duplicate()
	swapped.clear()
	var fill := _fillings()
	fill.shuffle()
	var two := [fill[0]]
	for k in fill:   # a second filling of another kind
		if INGREDIENTS[k]["role"] != INGREDIENTS[two[0]]["role"]:
			two.append(k)
			break
	card = ["bread", two[0], two[1], "bread"]
	card_start = card.duplicate()
	rule_stuck = -1
	# The customers' fillings: three of different kinds where it can, never delivered away.
	cafe_fill.clear()
	for k in fill:
		if cafe_fill.size() < 3 and not cafe_fill.any(func(o): return INGREDIENTS[o]["role"] == INGREDIENTS[k]["role"]):
			cafe_fill.append(k)
	for k in fill:
		if cafe_fill.size() < 3 and not k in cafe_fill:
			cafe_fill.append(k)
	cafe_orders = [[cafe_fill[0], cafe_fill[1]], [cafe_fill[1], cafe_fill[2]], [cafe_fill[0], cafe_fill[2]]]
	cafe_orders.shuffle()
	if grow >= 4:   # later on, one customer wants all three
		cafe_orders.insert(randi() % 3 + 1, cafe_fill.duplicate())
	cafe_i = 0


## The next wish: a sandwich style first, then the rule cook, then (the cafe has come) customers; after that a mix,
## never the same kind twice in a row, and never a style already wished for this visit (until all have been).
func _start_wish() -> void:
	var kind := "style"
	if grow == 1:
		kind = "rule"
	elif grow == 2 and toys.has("cafe"):
		kind = "cafe"
	elif grow > 2:
		var kinds := ["style", "rule", "cafe"].filter(func(k): return k != last_kind and (k != "cafe" or toys.has("cafe")))
		kind = kinds[randi() % kinds.size()]
	last_kind = kind
	wish = {"kind": kind}
	dots = 0
	served_list.clear()
	if kind == "style":
		var pool := []
		for i in (EASY if grow == 0 else STYLES.size()):
			if not i in used_styles:
				pool.append(i)
		if pool.is_empty():
			used_styles.clear()
			pool = range(STYLES.size())
		var s: int = pool[randi() % pool.size()]
		used_styles.append(s)
		wish["pattern"] = STYLES[s]
		wish["pic"] = _style_pic(STYLES[s])
	_early_wish()
	var key := _talk_key()
	talked.erase(key + " goal")
	talked.erase(key + " lesson")
	talk_pictures(key, {}, [])
	talk_goal(key)


## The style's picture: a pantry ingredient of each kind (two of a kind: two different ones, where there are).
func _style_pic(pattern: Array) -> Array:
	var out := []
	var used := {}
	for role in pattern:
		var of := pantry.filter(func(k): return INGREDIENTS[k]["role"] == role)
		var pick: String = of[0] if not of.is_empty() else "bread"
		for k in of:
			if not used.has(k):
				pick = k
				break
		used[pick] = true
		out.append(pick)
	return out


func _talk_key() -> String:
	match wish.get("kind", "style"):
		"rule":
			return TALK_CARD
		"cafe":
			return TALK_CAFE
	return TALK_STYLE


static func roles_of(layers: Array) -> Array:
	return layers.map(func(k): return INGREDIENTS[k]["role"] if INGREDIENTS.has(k) else "")


## What the robot would make now, or [] if it has no examples yet.
func robot_would_make() -> Array:
	return [] if learner.shown.is_empty() else learner.make(pantry)


func _dot() -> void:
	if play != "play":
		return
	dots += 1
	goal_at = time
	Sfx.play("happy", 1.2)
	if dots >= WISH_DOTS:
		_cheer()


## The wish came true: a dance, the lesson line (with what it learned in its thought bubble), a star.
func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	goal_reached()   # (a star in the team jar)
	var list: Array
	match wish["kind"]:
		"style":
			list = learner.shown.duplicate(true)
		"rule":
			list = [card.duplicate()]
		_:
			list = served_list.duplicate(true)
	lesson = {"kind": wish["kind"], "list": list}
	talk_lesson(_talk_key(), _talk_thought)


## The kitchen grows: a new look and pantry, a new toy the first two times, and the next wish.
func _grow() -> void:
	grow += 1
	deco = (deco_base + grow) % PLAY_LOOKS.size()
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	for c in resting.duplicate():
		_vanish(c)
	resting.clear()
	show_plate.clear()
	rule_plate.clear()
	robot_plate.clear()
	rule_stuck = -1
	toast = {}
	if not cust.is_empty() and cust["state"] != "leave":   # off home happy; new customers for the new pantry
		cust["state"] = "leave"
		cust["t"] = 0.0
	_new_pantry()
	var n := mini(grow, TOYS.size())
	for i in n:
		if not toys.has(TOYS[i]):
			toys[TOYS[i]] = {"in": 0.0}
			cust_gap = 0.6
	_early_always()
	Sfx.play("sparkle")
	_start_wish()
	goal_at = time


# ---------------------------------------------------------------- places

func toaster_pos() -> Vector2:
	return kit(TOASTER_AT)


## The customer's and their bubble's angles: the left edge with 1 or 2 kids (customer below, bubble above); with 3 or 4,
## the widest gap between the kids' shelves and the house buttons, side by side.
func cafe_angles() -> Array:
	if Players.count <= 2:
		return [deg_to_rad(168.0), deg_to_rad(192.0)]
	var avoid: Array = Players.seats.duplicate()
	avoid.append_array(HomeButton.SPOT_ANGLES)
	var best := 0.0
	var best_room := -1.0
	for k in 72:
		var a := k * TAU / 72.0
		var room := INF
		for b in avoid:
			room = minf(room, absf(angle_difference(a, b)))
		if room > best_room:
			best_room = room
			best = a
	return [best - deg_to_rad(12.0), best + deg_to_rad(12.0)]


func cust_pos() -> Vector2:
	return CENTRE + Vector2.from_angle(cafe_angles()[0]) * CAFE_R


## Their wish bubble: right above them with 1 or 2 kids; beside them with 3 or 4.
func order_pos() -> Vector2:
	if Players.count <= 2:
		return cust_pos() + Vector2(0, -170) * cust_scale() / CUST_SCALE
	return CENTRE + Vector2.from_angle(cafe_angles()[1]) * BUBBLE_R


## The bubble's turn: its tail points at the customer.
func order_rot() -> float:
	return (cust_pos() - order_pos()).angle() - PI / 2.0


## Upright for the kid at the bottom with 1 or 2 kids; with 3 or 4, read from the rim it stands by.
func cafe_rot(p: Vector2) -> float:
	return facing(p) if many else 0.0


func cust_scale() -> float:
	return CUST_SCALE * (0.85 if many else 1.0)


func wish_pos() -> Vector2:
	return CENTRE + WishCloud.AT * ks + (Vector2(26, 0) if many else Vector2.ZERO)   # (clear of the card with 3 or 4)


## The cloud's size: a little smaller in the shared kitchen of 3 or 4 kids (not as small as the rest of it).
func wish_scale() -> float:
	return 0.8 if many else 1.0   # (WishCloud is 1.45x now: 0.8 still reads, clear of the card)


# ---------------------------------------------------------------- cooking

## A cook: with the bell, both cooks; after a sandwich is shown, the robot alone. Asked while one is going on (or
## during a dance), it comes after.
func request_cook(with_rule: bool) -> void:
	if phase == Phase.COOK or play != "play" or _flying > 0:
		if with_rule:
			want_bell = true
		else:
			want_robot = true
		return
	_start_cook(with_rule)


func ring() -> void:
	bell_ring = 0.6
	Sfx.play("tada", 1.4)
	goal_at = time
	request_cook(true)


func _start_cook(with_rule: bool) -> void:
	var robot_can := not learner.shown.is_empty()
	if not with_rule and not robot_can:
		return
	cooks += 1
	cooks_since += 1
	if cooks > 1 and cooks_since >= (DELIVER_EVERY_RULE if wish.get("kind") == "rule" else DELIVER_EVERY):
		deliver(with_rule)
	cook_rule = with_rule
	cook_robot = robot_can
	if with_rule:
		rule_plate.clear()
		rule_stuck = -1
	if robot_can:
		robot_plate.clear()
		robot_plan = learner.make(pantry)
		robot.set_mood("think", 0.8)
	else:
		robot.set_mood("think", 1.0)   # nothing learned yet: it looks at its teaching plate
		robot.look_at_pos = show_pos()
		show_wobble = 1.0
	runs += 1
	phase = Phase.COOK
	cook_step = 0
	cook_time = 0.0


## A delivery: one filling runs out and another of its kind comes (two at once later, while the rule cook is the
## wish). It takes, where it can, one the rule cook's card names (so the rule cook meets it), then one the robot
## learned; never one the customers ask for.
func deliver(rule_too := true) -> void:
	cooks_since = 0
	var protect: Array = cafe_fill if toys.has("cafe") else []
	var order := []
	if rule_too or wish.get("kind") == "rule":
		order.append_array(card)
	for s in learner.shown:
		order.append_array(s)
	var rest := _fillings()
	rest.shuffle()
	order.append_array(rest)
	var count := 2 if grow >= 3 and wish.get("kind") == "rule" else 1
	var done := []
	for k in order:
		if done.size() >= count:
			break
		if k == "" or not k in pantry or k in done or k in protect or INGREDIENTS[k]["role"] == "bread":
			continue
		var role: String = INGREDIENTS[k]["role"]
		var fresh: Array = INGREDIENTS.keys().filter(func(o): return INGREDIENTS[o]["role"] == role and not o in pantry)
		if fresh.is_empty():
			continue
		var unseen := fresh.filter(func(o): return not o in seen)
		var to: String = (unseen if not unseen.is_empty() else fresh).pick_random()
		for i in pantry.size():
			if pantry[i] == k:
				pantry[i] = to
				bin_wobble[i] = 1.2
				bin_new[i] = 3.0
				crates.append([i, 0.0])
		seen.append(to)
		swapped[k] = to
		done.append(k)
	if not done.is_empty():
		deliveries += 1
		Sfx.play("sparkle", 0.9)


func _cook_tick(delta: float) -> void:
	cook_time += delta
	if cook_time < LAYER_SECONDS or _flying > 0:
		return
	cook_time = 0.0
	if cook_step >= LAYERS:
		_finish_cook()
		return
	if cook_rule and rule_stuck < 0:   # the rule cook: the step's ingredient, if the pantry has it
		var k: String = card[cook_step]
		var b := pantry.find(k) if k != "" else -1
		if b < 0:
			rule_stuck = cook_step
			rule_shake = 0.8
			step_wobble[cook_step] = 1.5
			Sfx.play("oops", 0.9)
		else:
			_send(k, b, true)
	if cook_robot:   # the robot: what its learned style picks
		var rk: String = robot_plan[cook_step]
		var rb := pantry.find(rk)
		if rb >= 0:
			robot.look_at_pos = bin_pos(rb)
			_send(rk, rb, false)
	cook_step += 1


func _finish_cook() -> void:
	phase = Phase.SETUP
	var rule_done := cook_rule and rule_stuck < 0 and rule_plate.size() == LAYERS
	var robot_done := cook_robot and robot_plate.size() == LAYERS
	if robot_done:
		robot.set_mood("happy", 0.8)
	if rule_done:
		rule_shake = 0.25
	cook_rule = false
	cook_robot = false
	goal_at = time
	match wish.get("kind"):
		"style":
			if robot_done and roles_of(robot_plate) == wish["pattern"]:
				_dot()
		"rule":
			if rule_done:
				_dot()


## The robot keeps a sandwich it was shown (its newest SHOWN_MAX) and makes one itself.
func _taught(layers: Array) -> void:
	learner.shown.append(layers.duplicate())
	while learner.shown.size() > SHOWN_MAX:
		learner.shown.pop_front()
	taught += 1
	goal_at = time
	robot.set_mood("happy", 0.8)
	Sfx.play("tada", 1.1)
	request_cook(false)


func _add_shown(c: Card, kind: String) -> void:
	c.queue_free()
	show_plate.append(kind)
	goal_at = time
	show_wobble = 0.3
	robot.look_at_pos = show_pos()
	if show_plate.size() >= LAYERS:
		var layers := show_plate.duplicate()
		show_plate.clear()
		_taught(layers)


# ---------------------------------------------------------------- touches

func _touch_down(index: int, p: Vector2) -> void:
	# A finished sandwich is picked up off a cook's plate.
	for side in [true, false]:
		var layers: Array = rule_plate if side else robot_plate
		var busy := phase == Phase.COOK and (cook_rule if side else cook_robot)
		if not busy and layers.size() == LAYERS and (not side or rule_stuck < 0) \
				and p.distance_to(plate_pos(side)) <= (PLATE_R + 10.0) * ks and bin_at(p) < 0:
			var c := sandwich_card(layers, false)
			c.position = p
			c.target_pos = p
			c.snap_rotation(facing(p))
			c.set_meta("from", side)
			add_child(c)
			loose.append(c)
			layers.clear()
			break
	super(index, p)


func sandwich_card(layers: Array, toasted: bool) -> PlaySandwichCard:
	var c := PlaySandwichCard.new()
	c.item = {"kind": "", "ingredient": "", "sandwich": layers.duplicate(), "toasted": toasted, "apple": false,
		"colour": Color("e8c48c"), "size": 1.0}
	return c


func _tap(p: Vector2) -> bool:
	if p.distance_to(robot.position) <= Robot.BODY_R * ks + 10:
		robot.set_mood("giggle", 0.6)
		return true
	if p.distance_to(CENTRE) <= BELL_R + 12.0:
		ring()
		return true
	if toys.has("toaster") and p.distance_to(toaster_pos()) <= TOASTER_R * ks:
		toaster_wobble = 0.5
		Sfx.play("bonk" if toast.is_empty() else "tink", 1.2)
		return true
	if toys.has("cafe") and (p.distance_to(cust_pos()) <= 70.0 * ks or p.distance_to(order_pos()) <= 70.0 * ks):
		order_wobble = 0.6
		Sfx.play("boop", 1.3)
		return true
	for i in learner.shown.size():
		if p.distance_to(memory_pos(i)) <= 34.0:
			mem_wobble[i] = 0.6
			robot.look_at_pos = memory_pos(i)
			Sfx.play("boop", 1.2 + 0.1 * i)
			return true
	var s := step_at(p)
	if s >= 0:
		if card[s] != "":
			card[s] = ""   # tap a written step to rub it out
			if s == rule_stuck:
				rule_stuck = -1
			goal_at = time
			Sfx.play("back", 0.9)
		else:
			step_wobble[s] = 0.4
			Sfx.play("poke", 0.7)
		return true
	if p.distance_to(show_pos()) <= PLATE_R * ks:
		if not show_plate.is_empty():
			show_plate.pop_back()   # tap the teaching plate to take its top layer off
			Sfx.play("back", 0.9)
		else:
			Sfx.play("poke", 0.7)
		show_wobble = 0.4
		return true
	if p.distance_to(kit(RULE_AT)) <= 70.0 * ks:
		rule_shake = 0.4
		Sfx.play("poke", 0.6)
		return true
	return false


## Something let go (see the top of this file for where things go).
func _drop(c: Card, _b: int) -> void:
	loose.erase(c)
	resting.erase(c)
	idle_time = 0.0
	if c is PlaySandwichCard:
		_drop_sandwich(c)
		return
	var p := c.target_pos
	var kind: String = c.item["ingredient"]
	var s := step_at(p)
	if s >= 0:
		card[s] = kind
		if s == rule_stuck:
			rule_stuck = -1   # fixed: the rule cook stops frowning
			rule_shake = 0.2
		_note_seat(c)
		goal_at = time
		step_wobble[s] = 0.3
		Sfx.play("pop", 1.1)
		_vanish(c)
		return
	if p.distance_to(show_pos()) <= PLATE_R * ks + 30.0 and show_plate.size() < LAYERS:
		_note_seat(c)
		_fly(c, show_pos(), func(): _add_shown(c, kind))
		return
	if p.distance_to(robot.position) <= Robot.BODY_R * ks + 20.0:   # a nibble for the robot
		_fly(c, robot.position, func():
			c.queue_free()
			robot.set_mood("happy", 0.8))
		return
	if toys.has("toaster") and p.distance_to(toaster_pos()) <= TOASTER_R * ks:
		toaster_wobble = 0.5   # only sandwiches go in: it hops back out
		Sfx.play("bonk", 1.1)
		c.target_pos = toaster_pos() + Vector2(-TOAST_OUT.x, TOAST_OUT.y) * ks
		_rest(c)
		return
	if bin_at(p) >= 0 or p.distance_to(CENTRE) > TABLE_R - 30.0:
		_vanish(c)
		return
	_rest(c)


func _drop_sandwich(c: PlaySandwichCard) -> void:
	var p := c.target_pos
	var layers: Array = c.item["sandwich"]
	if toys.has("cafe") and cust_here() and (p.distance_to(cust_pos()) <= 90.0 * ks or p.distance_to(order_pos()) <= 80.0 * ks):
		_serve(c)
		return
	if p.distance_to(robot.position) <= Robot.BODY_R * ks + 30.0:   # the robot eats it
		_fly(c, robot.position, func():
			c.queue_free()
			robot.set_mood("dance" if c.item.get("toasted", false) else "happy", 1.2))
		return
	if toys.has("toaster") and toast.is_empty() and not c.item.get("toasted", false) \
			and p.distance_to(toaster_pos()) <= TOASTER_R * ks + 10.0:
		_fly(c, toaster_pos(), func():
			c.queue_free()
			toast = {"t": 0.0, "layers": layers.duplicate()}
			Sfx.play("pour", 1.4))
		return
	if p.distance_to(show_pos()) <= PLATE_R * ks + 30.0 and show_plate.is_empty():   # shown a whole sandwich
		_fly(c, show_pos(), func():
			c.queue_free()
			show_wobble = 0.3
			_taught(layers))
		return
	for side in [true, false]:   # back onto an empty cook's plate
		var plate: Array = rule_plate if side else robot_plate
		var busy := phase == Phase.COOK and (cook_rule if side else cook_robot)
		if not busy and plate.is_empty() and p.distance_to(plate_pos(side)) <= (PLATE_R + 20.0) * ks:
			_fly(c, plate_pos(side), func():
				c.queue_free()
				plate.append_array(layers))
			return
	if bin_at(p) >= 0 or p.distance_to(CENTRE) > TABLE_R - 30.0:
		_vanish(c)
		return
	_rest(c)


func _release(c: Card) -> void:
	super(c)
	if c is PlaySandwichCard:
		c.target_scale = SANDWICH_SCALE


# ---------------------------------------------------------------- the cafe

func cust_here() -> bool:
	return not cust.is_empty() and cust["state"] in ["wait", "unsure"]


## A sandwich for the customer: everything in their bubble is in it (they beam, then go), or not (a puzzled look; the
## sandwich stays on the table, to give to someone else).
func _serve(c: PlaySandwichCard) -> void:
	var layers: Array = c.item["sandwich"]
	var want: Array = cust["order"]
	if want.all(func(k): return k in layers):
		_fly(c, cust_pos(), func():
			c.queue_free()
			cust["state"] = "happy"
			cust["t"] = 0.0
			served_list.append(layers.duplicate())
			Sfx.play("tada", 1.2)
			robot.set_mood("happy", 1.0)
			goal_at = time
			if wish.get("kind") == "cafe":
				_dot())
		return
	cust["state"] = "unsure"
	cust["t"] = 0.0
	order_wobble = 1.0
	Sfx.play("back", 0.9)
	c.target_pos = cust_pos() + (CENTRE - cust_pos()).normalized() * 130.0 * ks
	_rest(c)


func _step_cafe(delta: float) -> void:
	if not toys.has("cafe"):
		return
	order_wobble = maxf(0.0, order_wobble - delta)
	if cust.is_empty():
		cust_gap -= delta
		if cust_gap <= 0.0 and play == "play":
			var col: Color = PLAY_CUST_COLS[cafe_i % PLAY_CUST_COLS.size()]
			cust = {"state": "walk", "t": 0.0, "order": cafe_orders[cafe_i % cafe_orders.size()], "col": col}
			cafe_i += 1
		return
	cust["t"] += delta
	match cust["state"]:
		"walk":
			if cust["t"] >= WALK_SECONDS:
				cust["state"] = "wait"
		"unsure":
			if cust["t"] >= UNSURE_SECONDS:
				cust["state"] = "wait"
		"happy":
			if cust["t"] >= HAPPY_SECONDS:
				cust["state"] = "leave"
				cust["t"] = 0.0
		"leave":
			if cust["t"] >= WALK_SECONDS:
				cust = {}
				cust_gap = CUST_GAP


# ---------------------------------------------------------------- the frame

func _step(delta: float) -> void:
	rule_shake = maxf(0.0, rule_shake - delta)
	bell_wobble = maxf(0.0, bell_wobble - delta)
	bell_ring = maxf(0.0, bell_ring - delta)
	show_wobble = maxf(0.0, show_wobble - delta)
	toaster_wobble = maxf(0.0, toaster_wobble - delta)
	for i in LAYERS:
		step_wobble[i] = maxf(0.0, step_wobble[i] - delta)
	for i in bin_wobble.size():
		bin_wobble[i] = maxf(0.0, bin_wobble[i] - delta)
	for i in bin_new.size():
		bin_new[i] = maxf(0.0, bin_new[i] - delta)
	for i in 3:
		mem_wobble[i] = maxf(0.0, mem_wobble[i] - delta)
	for cr in crates:
		cr[1] += delta
	crates = crates.filter(func(cr): return cr[1] < 1.0)
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	idle_time += delta
	_step_cafe(delta)
	if not toast.is_empty():
		toast["t"] += delta
		if toast["t"] >= TOAST_SECONDS:
			var c := sandwich_card(toast["layers"], true)
			toast = {}
			c.position = toaster_pos()
			c.target_pos = toaster_pos() + TOAST_OUT * ks
			c.snap_rotation(facing(c.target_pos))
			c.scale = Vector2.ONE * 0.3
			c.target_scale = SANDWICH_SCALE
			add_child(c)
			_rest(c)
			Sfx.play("flag")
	if phase == Phase.COOK:
		_cook_tick(delta)
	elif play == "play" and _flying == 0:
		if want_bell:
			want_bell = false
			want_robot = false
			_start_cook(true)
		elif want_robot:
			want_robot = false
			_start_cook(false)
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading() and phase != Phase.COOK and _flying == 0:
		_grow()


func _has_progress() -> bool:
	return grow > 0 or taught > 0 or runs > 0 or card != card_start


func _hand_ready() -> bool:
	return play == "play" and phase != Phase.COOK and _flying == 0


func _tutorial_on() -> bool:
	return _hand_ready()


func _demo_level() -> Variant:
	return 0


## The guided round teaches stacking a sandwich on the teaching plate; once one is shown, the hand only hints.
func _guide_taught() -> bool:
	return taught > 0 or grow > 0


func _tutorial_move() -> Dictionary:
	if _guide_taught() and time - goal_at < PLAY_HINT_AFTER:
		return {}
	if not loose.is_empty():
		return {}
	return next_move()


## The next step towards the wish (what the hint hand shows; the checks play it): {from, to, carry or card} to carry,
## {at} to tap, or {} to wait.
func next_move() -> Dictionary:
	if phase == Phase.COOK or play != "play" or _flying > 0:
		return {}
	match wish.get("kind", "style"):
		"style":
			var would := robot_would_make()
			if not would.is_empty() and roles_of(would) == wish["pattern"] and show_plate.is_empty():
				return {"at": CENTRE}
			var role: String = wish["pattern"][mini(show_plate.size(), LAYERS - 1)]
			return _tut_carry(_bin_with_role(role), show_pos())
		"rule":
			var m := _card_fix(["bread", "green", "protein", "bread"])
			return m if not m.is_empty() else {"at": CENTRE}
		"cafe":
			if not cust_here():
				return {}
			var want: Array = cust["order"]
			for side in [true, false]:
				var layers: Array = rule_plate if side else robot_plate
				if layers.size() == LAYERS and want.all(func(k): return k in layers) and (not side or rule_stuck < 0):
					var from := plate_pos(side)
					return {"from": from, "to": cust_pos(), "carry": _tut_sandwich.bind(layers.duplicate(), facing(from))}
			for c in resting:
				if c is PlaySandwichCard and is_instance_valid(c) and not c.tweened and want.all(func(k): return k in c.item["sandwich"]):
					return {"from": c.position, "to": cust_pos(), "card": c}
			var target: Array = ["bread"] + want + ["bread"] if want.size() == 2 else ["bread"] + want
			for i in LAYERS:
				if card[i] != target[i]:
					return _tut_carry(pantry.find(target[i]), step_pos(i))
			return {"at": CENTRE}
	return {}


## The rule cook's card, mended: a step naming something gone gets what came instead (or another of its kind); an
## empty step gets what `plain` says for it. {} if the card is fine.
func _card_fix(plain: Array) -> Dictionary:
	for i in LAYERS:
		var k: String = card[i]
		if k != "" and k in pantry:
			continue
		var b := -1
		if k == "":
			b = _bin_with_role(plain[i])
		else:
			b = pantry.find(swapped.get(k, ""))
			if b < 0:
				b = _bin_with_role(INGREDIENTS[k]["role"])
		return _tut_carry(b, step_pos(i))
	return {}


func _tut_sandwich(layers: Array, rot: float) -> Card:
	var c := sandwich_card(layers, false)
	c.snap_rotation(rot)
	return c


# ---------------------------------------------------------------- pictures

## Every picture the kitchen shows, whatever the pantry: each ingredient as a card, a bin and a layer; the plates,
## the card's steps, the sandwich card, the toys, the delivery crate; the rule cook for this look; the customers and
## their orders once the cafe is here. Made as the kitchen opens and each time it grows.
func _early_always() -> void:
	Card._make_styles()
	var cards := []
	var pics := []
	for k in INGREDIENTS:
		var c := IngredientCard.new()
		c.item = make_item(k)
		cards.append(c)
		pics.append(["rules bin %s" % k, Vector2(BIN_SIZE + 2.0, BIN_SIZE + 6.0), _paint_bin.bind(k)])
		pics.append(["play layer " + k, LAYER_HALF, _paint_layer.bind(k)])
	for teaching in [false, true]:
		pics.append(["play plate %s" % teaching, Vector2(PLATE_R + 2.0, PLATE_R + 7.0), _paint_plate_base.bind(teaching, false)])
	pics.append(["play plate empty", Vector2(PLATE_R + 2.0, PLATE_R + 7.0), _paint_plate_base.bind(true, true)])
	for i in LAYERS:
		for filled in [false, true]:
			for stuck in [false, true]:
				pics.append(["play step %d %s %s" % [i, filled, stuck], Vector2(STEP_R + 4.0, STEP_R + 16.0),
					_paint_step_base.bind(i, filled, stuck)])
	pics.append(["rules card paper", Vector2(150, 64), _paint_card_paper])
	pics.append(["play small", Vector2(36, 36), _paint_small_base])
	pics.append(["play sw rest", Card._blank_half(0), func(): Card._paint_blank_step(cv, 0)])
	pics.append(["play toast marks", Vector2(40, 30), func(): PlaySandwichCard.paint_marks(cv)])
	pics.append(["play crate", Vector2(30, 26), _paint_crate])
	for ready in [false, true]:
		pics.append(["rules bell %s" % ready, Vector2(BELL_R, BELL_R), _paint_bell.bind(ready)])
	var lk: Dictionary = PLAY_LOOKS[deco]
	for screen in [-2, -1, 0, 1, 2, 3, 4]:
		pics.append(["rules cook %s %s %d" % [lk["rule"].to_html(), lk["rule_dark"].to_html(), screen], Vector2(62, 99),
			_paint_rule_cook.bind(lk["rule"], lk["rule_dark"], screen)])
	if toys.has("toaster"):
		for on in [false, true]:
			pics.append(["play toaster %s" % on, TOASTER_HALF, _paint_toaster.bind(on)])
	if toys.has("cafe"):
		pics.append(["play cafe", Vector2(56, 56), _paint_cafe])
		for col in PLAY_CUST_COLS:
			for mood in ["wait", "happy", "unsure"]:
				pics.append(["rules customer %s %s" % [col.to_html(), mood], Vector2(66, 92), _paint_customer.bind(col, mood)])
		for o in cafe_orders:
			pics.append([_order_key(o), _order_half(o), _paint_play_order.bind(o.duplicate())])
	early_cards(cards)
	early_pics(pics)


## The wish cloud's pictures (each dot count), made as the wish starts (the kitchen opening or growing).
func _early_wish() -> void:
	var pics := []
	for d in WISH_DOTS + 1:
		pics.append([_wish_key(d), WishCloud.HALF, _paint_wish.bind(wish.duplicate(true), deco, d)])
	early_pics(pics)


func _draw() -> void:
	Card._make_blanks(self)
	super()
	_draw_bin_glow()
	if toys.has("toaster"):
		_draw_toaster()
	if toys.has("cafe"):
		_draw_cafe()
	_draw_wish_cloud()


func _draw_bin_glow() -> void:
	for i in mini(bin_new.size(), bin_angles.size()):
		if bin_new[i] > 0.0:
			var a := minf(bin_new[i], 1.0)
			cv.draw_arc(bin_pos(i), BIN_SIZE + 8.0, 0, TAU, 36, Color(Color("f7d46b"), 0.8 * a), 7.0)
	for cr in crates:   # the delivery crate glides off to the rim and fades
		var i: int = cr[0]
		if i >= bin_angles.size():
			continue
		var k: float = cr[1]
		var from := bin_pos(i)
		var to := CENTRE + (from - CENTRE).normalized() * (TABLE_R + 20.0)
		var e := k * k * (3.0 - 2.0 * k)
		Stamp.draw(cv, "play crate", Vector2(30, 26), _stamp_paint.bind(_paint_crate), from.lerp(to, e), facing(from),
			Color(1, 1, 1, 1.0 - k))


## A plate and its layers, bottom first, each a little higher (one picture for the plate, one per layer).
func _draw_plate(p: Vector2, layers: Array, teaching: bool) -> void:
	var w := sin(show_wobble * 24.0) * 0.15 * minf(show_wobble, 1.0) if teaching else 0.0
	var rot := facing(p) + w
	var key := "play plate empty" if teaching and layers.is_empty() else "play plate %s" % teaching
	_kstamp(key, Vector2(PLATE_R + 2.0, PLATE_R + 7.0), _paint_plate_base.bind(teaching, teaching and layers.is_empty()),
		p, rot, ks)
	for j in layers.size():
		var k: String = layers[j]
		_kstamp("play layer " + k, LAYER_HALF, _paint_layer.bind(k), p + Vector2(0, 21 - j * 14.0).rotated(rot) * ks, rot, ks)


func _paint_plate_base(teaching: bool, dots_too: bool) -> void:
	cv.draw_circle(Vector2(0, 5), PLATE_R, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, PLATE_R, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, PLATE_R - 8.0, 0, TAU, 40, Color("9cc9e8") if teaching else Color("e6d8c3"), 4.0)
	if dots_too:
		for j in LAYERS:   # four dotted spots: four layers make a sandwich
			cv.draw_arc(Vector2(0, 16 - j * 10.0), 12.0, 0, TAU, 12, Color("c9b8a4"), 2.0)


func _paint_layer(kind: String) -> void:
	Ingredients.draw(cv, kind, Vector2.ZERO, LAYER_R)


## The recipe card: its paper, and each step (a dotted ring or a filled circle, its number in dots) with its
## ingredient on top.
func _draw_card() -> void:
	var mid := (step_pos(0) + step_pos(LAYERS - 1)) / 2.0
	_kstamp("rules card paper", Vector2(150, 64), _paint_card_paper, mid, 0.0, ks)
	for i in LAYERS:
		var w := sin(step_wobble[i] * 24.0) * 0.25 * minf(step_wobble[i], 1.0)
		var filled: bool = card[i] != ""
		var stuck: bool = i == rule_stuck
		_kstamp("play step %d %s %s" % [i, filled, stuck], Vector2(STEP_R + 4.0, STEP_R + 16.0),
			_paint_step_base.bind(i, filled, stuck), step_pos(i), w, ks)
		if filled:
			var k: String = card[i]
			_kstamp("play layer " + k, LAYER_HALF, _paint_layer.bind(k), step_pos(i) + Vector2(0, 2).rotated(w) * ks, w,
				ks * 22.0 / LAYER_R)


func _paint_step_base(i: int, filled: bool, stuck: bool) -> void:
	if not filled:
		for j in 12:
			var a := j * TAU / 12.0
			cv.draw_arc(Vector2.ZERO, STEP_R - 3.0, a, a + TAU / 24.0, 4, Color("b8a58c"), 3.0)
	else:
		cv.draw_circle(Vector2.ZERO, STEP_R, Color("f3e6d0") if not stuck else Color("ffd9b0"))
		if stuck:
			cv.draw_arc(Vector2.ZERO, STEP_R + 2.0, 0, TAU, 32, Color("ff9f45"), 4.0)
	for j in i + 1:   # the step's number, as dots under it
		cv.draw_circle(Vector2((j - i / 2.0) * 9.0, STEP_R + 12.0), 3.2, Color("9c8466"))


func _draw_rule_cook(_lk: Dictionary) -> void:
	var lk: Dictionary = PLAY_LOOKS[deco]
	var p := kit(RULE_AT)
	var shake := sin(rule_shake * 50.0) * 6.0 * minf(rule_shake, 1.0)
	var screen := -2 if rule_stuck >= 0 else (mini(cook_step, LAYERS) if phase == Phase.COOK and cook_rule else -1)
	var body: Color = lk["rule"]
	var dark: Color = lk["rule_dark"]
	_kstamp("rules cook %s %s %d" % [body.to_html(), dark.to_html(), screen], Vector2(62, 99),
		_paint_rule_cook.bind(body, dark, screen), p + Vector2(shake, 0), facing(p), ks)


## One of the robot's kept sandwiches: a small plate and its layers (it hops when poked).
func _draw_small_sandwich(p: Vector2, layers: Array) -> void:
	var i := -1
	for j in learner.shown.size():
		if memory_pos(j).distance_to(p) < 1.0:
			i = j
	var s := 1.0 if Players.count < 3 else 0.58
	var hop := sin(mem_wobble[i] / 0.6 * PI) * 0.15 if i >= 0 else 0.0
	s *= 1.0 + hop
	var rot := facing(p) if Players.count < 3 else 0.0
	_kstamp("play small", Vector2(36, 36), _paint_small_base, p, rot, s)
	for j in layers.size():
		var k: String = layers[j]
		_kstamp("play layer " + k, LAYER_HALF, _paint_layer.bind(k), p + Vector2(0, 9 - j * 6.0).rotated(rot) * s, rot,
			s * 16.0 / LAYER_R)


func _paint_small_base() -> void:
	cv.draw_circle(Vector2.ZERO, 34.0, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, 34.0, 0, TAU, 32, Color("8cc084"), 3.0)


## The bell: always ready (it always does something); grey while the cooks cook.
func _draw_bell() -> void:
	var w := sin(bell_wobble * 20.0) * 0.2 * minf(bell_wobble, 1.0) + sin(bell_ring * 30.0) * 0.12 * minf(bell_ring, 1.0)
	var ready := phase != Phase.COOK and play == "play"
	stamp("rules bell %s" % ready, Vector2(BELL_R, BELL_R), _paint_bell.bind(ready), CENTRE, w)


## The robot's thought bubble with its lesson: the sandwiches it kept (a style), the rule cook's card (the rule), or
## what the customers took (the cafe).
func _talk_thought(ci: CanvasItem, c: Vector2, r: float) -> void:
	var list: Array = lesson.get("list", [])
	if lesson.get("kind") == "rule" and not list.is_empty():
		var steps: Array = list[0]
		for i in steps.size():
			var p := c + Vector2((i - 1.5) * r * 0.42, 0.0)
			ci.draw_circle(p, r * 0.19, Color("f3e6d0"))
			if steps[i] != "":
				var k: String = steps[i]
				Stamp.draw(ci, "play layer " + k, LAYER_HALF, _stamp_paint.bind(_paint_layer.bind(k)), p, 0.0, Color.WHITE,
					Vector2.ONE * r * 0.17 / LAYER_R)
		return
	var n := list.size()
	var s := 0.9 if n < 3 else 0.62
	for i in n:
		var p := c + Vector2((i - (n - 1) / 2.0) * r * 0.62, 0.0)
		Stamp.draw(ci, "play small", Vector2(36, 36), _stamp_paint.bind(_paint_small_base), p, 0.0, Color.WHITE,
			Vector2.ONE * s)
		var layers: Array = list[i]
		for j in layers.size():
			var k: String = layers[j]
			Stamp.draw(ci, "play layer " + k, LAYER_HALF, _stamp_paint.bind(_paint_layer.bind(k)),
				p + Vector2(0, 9 - j * 6.0) * s, 0.0, Color.WHITE, Vector2.ONE * s * 16.0 / LAYER_R)


# ---------------------------------------------------------------- the toys

func _pop_scale(name: String) -> float:
	var k: float = toys[name]["in"]
	var s := 1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0   # pops in, a little big, then settles
	return s * minf(1.0, k * 3.0)


## The toaster, below the bell: its lever down and its slots glowing while it toasts.
func _draw_toaster() -> void:
	var s := _pop_scale("toaster") * ks
	if s <= 0.01:
		return
	var w := sin(toaster_wobble * 24.0) * 0.12 * minf(toaster_wobble, 1.0)
	var on := not toast.is_empty()
	var held := false
	for tc in touches.values():
		var c: Card = tc["card"]
		if c != null and is_instance_valid(c) and c is PlaySandwichCard and c.position.distance_to(toaster_pos()) <= TOASTER_R * 1.6:
			held = true
	if held and not on:
		cv.draw_circle(toaster_pos(), (TOASTER_R + 8.0) * ks, Color("eeb050", 0.25))
	Stamp.draw(cv, "play toaster %s" % on, TOASTER_HALF, _stamp_paint.bind(_paint_toaster.bind(on)), toaster_pos(), w,
		Color.WHITE, Vector2.ONE * s)


func _paint_toaster(on: bool) -> void:
	var body := Color("ec9a86")
	Things._soft_poly(cv, PackedVector2Array([Vector2(-54, -26), Vector2(54, -26), Vector2(54, 50), Vector2(-54, 50)]), 22.0,
		Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-54, -34), Vector2(54, -34), Vector2(54, 42), Vector2(-54, 42)]), 22.0,
		body)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-54, 18), Vector2(54, 18), Vector2(54, 42), Vector2(-54, 42)]), 14.0,
		body.darkened(0.1))
	for x in [-22.0, 22.0]:   # the two slots, glowing while it toasts
		Things._soft_poly(cv, PackedVector2Array([Vector2(x - 16, -26), Vector2(x + 16, -26), Vector2(x + 16, -16),
			Vector2(x - 16, -16)]), 4.0, Color("ffb35c") if on else Color("6b5148"))
		if on:
			cv.draw_line(Vector2(x - 12, -21), Vector2(x + 12, -21), Color("ffd27a"), 3.0)
	cv.draw_circle(Vector2(-30, 2), 7.0, Color("fffaf2"))   # a dial
	cv.draw_line(Vector2(-30, 2), Vector2(-26, -2), body.darkened(0.3), 2.5)
	var ly := 26.0 if on else -6.0   # the lever on its side, down while it toasts
	cv.draw_line(Vector2(60, -18), Vector2(60, 34), body.darkened(0.2), 2.0)
	Things._soft_poly(cv, PackedVector2Array([Vector2(54, ly - 6), Vector2(66, ly - 6), Vector2(66, ly + 6), Vector2(54, ly + 6)]),
		4.0, Color("6b5148"))
	for x in [-36.0, 36.0]:   # little feet
		cv.draw_circle(Vector2(x, 44), 6.0, body.darkened(0.25))


## The cafe: a little round table at the table's edge, its customer at it, and their wish bubble.
func _draw_cafe() -> void:
	var s := _pop_scale("cafe")
	if s <= 0.01:
		return
	var home := cust_pos()
	var rot := cafe_rot(home)
	var cs := cust_scale()
	Stamp.draw(cv, "play cafe", Vector2(56, 56), _stamp_paint.bind(_paint_cafe), home + Vector2(0, 52).rotated(rot) * cs, rot,
		Color.WHITE, Vector2.ONE * cs * s)
	if cust.is_empty():
		return
	var k := 1.0
	var st: String = cust["state"]
	if st == "walk":
		k = clampf(cust["t"] / WALK_SECONDS, 0.0, 1.0)
	elif st == "leave":
		k = 1.0 - clampf(cust["t"] / WALK_SECONDS, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	var out_dir := (home - CENTRE).normalized()
	var at := home + out_dir * 120.0 * (1.0 - k) + Vector2(0, -20).rotated(rot) * cs
	var mood := "happy" if st in ["happy", "leave"] else ("unsure" if st == "unsure" else "wait")
	var shake := sin(cust["t"] * 14.0) * 0.12 * (1.0 - clampf(cust["t"] / 0.6, 0.0, 1.0)) if mood == "unsure" else 0.0
	var col: Color = cust["col"]
	Stamp.draw(cv, "rules customer %s %s" % [col.to_html(), mood], Vector2(66, 92),
		_stamp_paint.bind(_paint_customer.bind(col, mood)), at, rot + shake, Color(1, 1, 1, k), Vector2.ONE * cs)
	if st in ["wait", "unsure", "walk"]:
		var o: Array = cust["order"]
		var w := sin(order_wobble * 20.0) * 0.12 * minf(order_wobble, 1.0)
		var op := order_pos()
		Stamp.draw(cv, _order_key(o), _order_half(o), _stamp_paint.bind(_paint_play_order.bind(o.duplicate())), op,
			order_rot() + w, Color(1, 1, 1, k), Vector2.ONE * cs)


func _order_key(o: Array) -> String:
	return "play order %s" % [o]


const ORDER_STEP := 62.0   # between the fillings in a customer's bubble
const ORDER_W := 40.0      # the bubble's half width


func _order_half(o: Array) -> Vector2:
	return Vector2(ORDER_W + 4.0, (o.size() - 1) * ORDER_STEP / 2.0 + ORDER_W + 26.0)


## A customer's wish: a tall speech bubble with the fillings they want one above the other, its tail pointing down to
## them (narrow, so it fits by the table's edge).
func _paint_play_order(want: Array) -> void:
	var hh := (want.size() - 1) * ORDER_STEP / 2.0
	for pass_i in 2:   # its shadow, then the bubble
		var off := Vector2(0, 4) if pass_i == 0 else Vector2.ZERO
		var col := Color(0, 0, 0, 0.06) if pass_i == 0 else Color("fffdf7")
		cv.draw_circle(Vector2(0, -hh) + off, ORDER_W, col)
		cv.draw_circle(Vector2(0, hh) + off, ORDER_W, col)
		cv.draw_rect(Rect2(Vector2(-ORDER_W, -hh) + off, Vector2(ORDER_W * 2.0, hh * 2.0)), col)
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-12, hh + ORDER_W - 6), Vector2(12, hh + ORDER_W - 6),
		Vector2(0, hh + ORDER_W + 22)]), Color("fffdf7"))
	for i in want.size():
		var y := -hh + i * ORDER_STEP
		cv.draw_circle(Vector2(0, y), 30.0, Color("f3e6d0"))
		Ingredients.draw(cv, want[i], Vector2(0, y + 2), 25.0)
		if i > 0:   # a little "and" between them
			var m := Vector2(0, y - ORDER_STEP / 2.0)
			cv.draw_line(m + Vector2(-5, 0), m + Vector2(5, 0), Color("9c8466"), 2.5)
			cv.draw_line(m + Vector2(0, -5), m + Vector2(0, 5), Color("9c8466"), 2.5)


func _paint_cafe() -> void:
	Items._ellipse(cv, Vector2(0, 6), 50.0, 44.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, 46.0, Color("fffaf2"))
	for i in 8:   # a striped cloth
		var a := i * TAU / 8.0
		cv.draw_arc(Vector2.ZERO, 30.0, a, a + TAU / 16.0, 6, Color(THEME, 0.7), 28.0)
	cv.draw_circle(Vector2.ZERO, 14.0, Color("fffaf2"))
	cv.draw_circle(Vector2(0, -2), 6.0, Color("e58fa6"))   # a little flower in the middle
	cv.draw_circle(Vector2(0, -2), 2.5, Color("f7d46b"))


func _paint_crate() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-26, -14), Vector2(26, -14), Vector2(26, 22), Vector2(-26, 22)]), 5.0,
		Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-26, -18), Vector2(26, -18), Vector2(26, 18), Vector2(-26, 18)]), 5.0,
		Color("d9b07e"))
	for y in [-6.0, 6.0]:
		cv.draw_line(Vector2(-24, y), Vector2(24, y), Color("c39a69"), 2.5)
	Items._ellipse(cv, Vector2(-8, -20), 9.0, 5.0, Color("8cc084"), -0.4)   # a leaf poking out
	Items._ellipse(cv, Vector2(6, -21), 8.0, 5.0, Color("6fa866"), 0.4)


# ---------------------------------------------------------------- the wish cloud

func _wish_key(d: int) -> String:
	var k: String = wish.get("kind", "style")
	var what := ""
	match k:
		"style":
			what = str(wish["pic"])
		"rule":
			what = str(deco)
	return "play wish %s %s %d" % [k, what, d]


func _draw_wish_cloud() -> void:
	var at := wish_pos()
	if play == "play" and cloud_pop < 0.0:
		Stamp.draw(cv, _wish_key(dots), WishCloud.HALF, _stamp_paint.bind(_paint_wish.bind(wish.duplicate(true), deco, dots)),
			at + Vector2(0, WishCloud.bob(time)), 0.0, Color.WHITE, Vector2.ONE * wish_scale())
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():   # a wish came true: the cloud swells and fades
		Stamp.draw(cv, _wish_key(WISH_DOTS), WishCloud.HALF,
			_stamp_paint.bind(_paint_wish.bind(wish.duplicate(true), deco, WISH_DOTS)), at, 0.0, Color(1, 1, 1, sw[1]),
			Vector2.ONE * sw[0] * wish_scale())


## The robot's wish (WishCloud): a sandwich style, the rule cook finishing a sandwich, or a happy customer.
func _paint_wish(w: Dictionary, look_i: int, d: int) -> void:
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, r: float): _paint_wish_pic(ci, w, look_i, at, r), d, WISH_DOTS)


func _paint_wish_pic(ci: CanvasItem, w: Dictionary, look_i: int, at: Vector2, r: float) -> void:
	match w.get("kind", "style"):
		"style":
			var pic: Array = w["pic"]
			Items._ellipse(ci, at + Vector2(0, r * 0.62), r * 1.15, r * 0.42, Color("efe3cf"))   # a plate under it
			for j in pic.size():
				Ingredients.draw(ci, pic[j], at + Vector2(0, r * 0.45 - j * r * 0.36), r * 0.78)
		"rule":
			var lk: Dictionary = PLAY_LOOKS[look_i]
			Stamp.paint_transform(ci, Transform2D(0.0, Vector2.ONE * r / 92.0, 0.0, at + Vector2(-r * 0.45, r * 0.05)))
			_paint_rule_cook(lk["rule"], lk["rule_dark"], 4)
			Stamp.paint_transform(ci, Transform2D.IDENTITY)
			var sw := ["bread", "lettuce", "cheese", "bread"]
			var p := at + Vector2(r * 0.75, r * 0.35)
			ci.draw_circle(p + Vector2(0, r * 0.1), r * 0.45, Color("efe3cf"))
			for j in sw.size():
				Ingredients.draw(ci, sw[j], p + Vector2(0, r * 0.12 - j * r * 0.18), r * 0.36)
		"cafe":
			Stamp.paint_transform(ci, Transform2D(0.0, Vector2.ONE * r / 70.0, 0.0, at + Vector2(0, r * 0.15)))
			_paint_customer(PLAY_CUST_COLS[0], "happy")
			Stamp.paint_transform(ci, Transform2D.IDENTITY)


# ---------------------------------------------------------------- the scenery

## The still scenery for this look: the floor and its pattern, the rim, the worktops (or the shared counter), the
## shelves, the herb pot and tea towel (until the cafe takes their place), the bell's shadow. No round dots (no levels).
func _paint_scenery() -> void:
	var lk: Dictionary = PLAY_LOOKS[deco]
	cv.draw_circle(CENTRE, TABLE_R, lk["floor"])
	_paint_floor(lk)
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	cv.draw_arc(CENTRE, TABLE_R - 24.0, 0, TAU, 160, Color(THEME, 0.55), 4.0)
	if many:
		_draw_counter(lk)
	else:
		for side in [RULE_AT, ROBOT_AT]:
			_draw_worktop(CENTRE + side, lk)
	for s in shelf_spans():
		_draw_shelf(deg_to_rad(s[0]), deg_to_rad(s[1] - s[0]))
	if Players.count <= 2 and not toys.has("cafe"):
		_draw_kitchen_bits()
	cv.draw_circle(CENTRE + Vector2(0, 5), BELL_R, Color(0, 0, 0, 0.08))


func _scenery_key() -> Array:
	return super() + [deco, toys.has("cafe")]


func _paint_floor(lk: Dictionary) -> void:
	var col: Color = lk["tile"]
	var inside := func(q: Vector2, h: float) -> bool: return q.distance_to(CENTRE) + h < TABLE_R - 30.0
	match lk["pattern"]:
		"planks":   # long boards, staggered, a few a shade lighter
			for row in range(-7, 7):
				var y := row * 74.0 + 37.0
				var off := 90.0 if row % 2 == 0 else 0.0
				for k in range(-4, 4):
					var q := CENTRE + Vector2(k * 180.0 + off, y)
					if not inside.call(q, 95.0):
						continue
					var c2: Color = col if (row + k) % 3 != 0 else col.lerp(lk["floor"], 0.45)
					Things._soft_poly(cv, PackedVector2Array([q + Vector2(-86, -32), q + Vector2(86, -32), q + Vector2(86, 32),
						q + Vector2(-86, 32)]), 8.0, c2)
		"dots":
			for gy in range(-7, 7):
				for gx in range(-7, 7):
					var q := CENTRE + Vector2(gx * 92.0 + (46.0 if gy % 2 == 0 else 0.0), gy * 80.0)
					if inside.call(q, 30.0):
						cv.draw_circle(q, 24.0 + 1.5 * sin(gx * 2.1 + gy * 1.3), col)
		"diamonds":
			for gy in range(-8, 8):
				for gx in range(-8, 8):
					if (gx + gy) % 2 != 0:
						continue
					var q := CENTRE + Vector2(gx * 64.0, gy * 64.0)
					if not inside.call(q, 64.0):
						continue
					var h := 58.0
					Things._soft_poly(cv, PackedVector2Array([q + Vector2(0, -h), q + Vector2(h, 0), q + Vector2(0, h),
						q + Vector2(-h, 0)]), 8.0, col)
		_:   # a soft check, as before
			for gx in range(-6, 6):
				for gy in range(-6, 6):
					if (gx + gy) % 2 == 0:
						var q := CENTRE + Vector2(gx * 90.0 + 45.0, gy * 90.0 + 45.0)
						if q.distance_to(CENTRE) < TABLE_R - 70.0:
							var h := 40.0 + 1.5 * sin(gx * 2.3 + gy * 1.7)
							Things._soft_poly(cv, PackedVector2Array([q + Vector2(-h, -h), q + Vector2(h, -h), q + Vector2(h, h),
								q + Vector2(-h, h)]), 9.0, col)
