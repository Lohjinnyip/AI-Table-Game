extends "res://scripts/level_clues.gd"
## World 3, "Bug hunt" (patterns and clues), as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: "make all 14
## world like sandbox but with tasks that is like up for the user to figureout with a little guide"; picks: the robot's
## wish as a picture in its thought cloud, a done wish makes the world grow).
##
## No rounds and nothing to finish. A garden, open from the start:
##   Play:   bugs crawl slowly about the garden. Kids pick them up and carry them anywhere, poke them (they hop; three
##           pokes and they spin), and flip the clue switches at any time (colour, spots, wings, legs, then stripes,
##           shell and size as the garden grows). The robot only looks at the clues switched on, and every flip makes
##           it sort again at once: the bugs it thinks are like its wish crawl into the clover ring round it, the rest
##           crawl out into the garden. A bug in the wrong place wears a "?".
##   Teach:  the switches are how kids teach it which clues matter. Kids can also fix it: carry a "?" bug to where it
##           belongs (into the ring, or out of it) and the robot thinks, a spark flies to a switch and it flips that
##           switch by itself (one step towards clues that work), then sorts again.
##   Wish:   the robot's thought cloud shows a bug ("find me all like this one") and three dots. Each wish a clue fools
##           the robot: it starts out looking at that clue only. Which clue fools it changes every wish (colour, size,
##           legs, wings, spots, stripes, shell: what it has seen makes that clue look right), and so does the bug.
##           When every bug sits where it belongs for a moment, a dot fills and two bugs crawl off while two new ones
##           crawl in, and the robot sorts them by itself (if the kids' clues only worked by luck, a new bug shows it).
##           Three dots: the wish comes true.
##   Grows:  a dance, the robot's lesson, a star, then a new look for the garden, one more clue switch for the first
##           three wishes, and something new to play with: a magnifying glass (carry it over a bug: the bug shows big
##           with its clues round the glass), a pond (drop a bug in: it floats round on a lily pad; tap it: ripples),
##           a bug hotel (tap it: a new bug crawls out and the robot sorts it; drop a bug in: it swaps for another).
## It can't get stuck: each wish is made so a mix of switches gets every bug of its whole pool right (and none with the
## fooling clue on), every bug that ever comes is from that pool, and fixing a bug moves the switches towards that mix.
## The hint hand shows the first switch to flip; after that it hints only after GUIDE_HINT_AFTER s without progress.

# ---------------------------------------------------------------- clues

## The clue switches in the order they come: the first OUT_ROW on the outer row (nearest the kid), the rest inside it.
const CLUE_ORDER: Array[String] = ["colour", "spots", "wings", "legs", "stripes", "shell", "size"]
const START_CLUES := 4
const OUT_ROW := 4
const KIND_CLUES: Array[String] = ["spots", "stripes", "wings", "legs", "shell"]   # Things "bugs" clues, features 4..8
const FEATURE_OF := {"colour": [0, 1, 2], "size": [3], "spots": [4], "stripes": [5], "wings": [6], "legs": [7],
	"shell": [8]}
## How much each clue counts when on: the looks (colour, size) strongly, so a look that fools the robot fools it even
## with other clues on; a body part that fools it counts TRAP_WEIGHT (it trusts the clue it was looking at most).
const PLAY_WEIGHT := {"colour": 5.0, "size": 6.0, "spots": 2.0, "stripes": 2.0, "wings": 2.0, "legs": 2.0, "shell": 2.0}
const TRAP_WEIGHT := 3.5
const PAINTS := ["df5454", "f5c242", "9cc9e8", "9ccb69", "e0a27a", "6f8fc4", "c7765a", "6cc0b8", "a99bd1", "eb9db0",
	"f2a649", "8f6bb0"]
const BIG := 1.2
const SMALL := 0.8
const GARDEN_START := [6, 7, 8]   # bugs in the garden as a wish starts, as the garden grows
const WISH_TRIES := 160           # random wishes tried for each fooling clue before trying the next clue
const WISH_DOTS := 3
const HOLD_SECONDS := 1.2         # every bug right this long: a dot
const CHEER_SECONDS := 2.6
const GUIDE_HINT_AFTER := 20.0
const TALK_KEY := "play_clues"

# ---------------------------------------------------------------- places

const RING_R := 212.0             # the clover ring round the robot: the bugs it thinks are like its wish
const RING_SLOTS := 12
const RING_GAP := 32.0            # degrees kept clear either side of straight up (the wish cloud is there)
const ZONE_R := 252.0             # a bug let go nearer than this is put "in the ring"
const GARDEN_IN := 284.0
const GARDEN_OUT := 316.0
const BUG_SCALE := 0.62
const HELD_SCALE := 0.8
const SORT_SPEED := 170.0         # px/s: a bug crawling to its new place after the robot sorts again
const CRAWL_SPEED := 26.0         # px/s: a bug pottering about the garden
const ARRIVE_SPEED := 150.0
const LEAVE_SPEED := 200.0
const BUG_MAX := 11
const OUT_R := 462.0              # the switch rows
const IN_R := 392.0
const OUT_STEP := 12.0            # degrees between switches
const IN_STEP := 14.0
const SW_R := 36.0
const TOY_R := 425.0
const TOY_ORDER: Array[String] = ["glass", "pond", "house"]
const TOY_HIT := 70.0
const GLASS_SEE := 52.0           # the glass shows a bug this close to its middle
const GLASS_STAY := 3.0           # seconds the glass stays where it was put down before it glides home
const BADGE_DIST := 84.0
const BADGE_STEP := 0.44
const POND_FLOAT := 36.0
const POND_MAX := 3
const DROP_POND := 81
const DROP_HOUSE := 82

## The garden's looks, one after another as it grows (one theme per world; README section 3).
const GARDEN_LOOKS := [
	{"name": "morning meadow", "grass": Color("cfe3b0"), "stripe": Color("c6dca6"), "patch": Color("b4d690"),
		"leaf": Color("93c47a"), "board": Color("e7cfa8"), "plate": Color("fbf0dc"), "decor": ["daisy", "tuft", "clover"]},
	{"name": "flower patch", "grass": Color("d5e5b3"), "stripe": Color("cbdea8"), "patch": Color("acd38c"),
		"leaf": Color("8cc084"), "board": Color("f0d4b8"), "plate": Color("fff3e6"), "decor": ["pink", "sun", "tuft"]},
	{"name": "pond side", "grass": Color("c5e1c0"), "stripe": Color("bad9b5"), "patch": Color("a3d0a0"),
		"leaf": Color("7fb88a"), "board": Color("cfe0c6"), "plate": Color("f6faef"), "decor": ["reed", "clover", "blue"]},
	{"name": "evening garden", "grass": Color("bccbb8"), "stripe": Color("b3c3ae"), "patch": Color("a3c296"),
		"leaf": Color("86a87c"), "board": Color("ddd2e8"), "plate": Color("faf6fd"), "decor": ["glow", "blue", "tuft"]},
	{"name": "autumn garden", "grass": Color("e2dcb0"), "stripe": Color("d9d2a4"), "patch": Color("cad08e"),
		"leaf": Color("b5b86c"), "board": Color("e9c9a0"), "plate": Color("fdf3e3"), "decor": ["leaf", "tuft", "sun"]},
]

var grow := 0                     # wishes come true this visit
var wish := 0                     # dots filled for this wish
var play := "play"                # "play", or "cheer" while a wish comes true
var cloud_pop := -1.0
var hold := 0.0                   # how long every bug has been right
var clues_out: Array[String] = []
var traps_used: Array[String] = []
var last_target := ""
var fixes := 0                    # bugs kids carried to where they belong (the robot learned from it)
var bug_info := {}                # BugCard -> {mode, goal, speed, side, wait, ph, slot, new, delay}
var leaving: Array[Card] = []
var slot_owner: Array = []
var toy_spots: Array[Vector2] = []
var toys := {}                    # name -> {pos, rot, in, wob}
var glass: Card = null
var glass_home := Vector2.ZERO
var glass_back_at := -1.0
var glass_bug: Card = null
var pond_bugs: Array[Card] = []
var pond_ripples: Array = []      # [pos, age]
var house_next := 0.0
var sparks: Array = []            # {from, to, t, clue}
var switch_pop := {}              # clue -> 0..1 while a new switch pops in
var highlight_t := 0.0
var scene_n := 0
var over: Node2D                  # drawn over the bugs: the glass's close-up and the robot's sparks


## A bug: no card, just the bug on a soft shadow (the "?" when the robot has it wrong).
class BugCard extends Card:
	func _what() -> String:
		return "bug %s %s" % [question, _pic()]

	func _rest_half() -> Vector2:
		return Vector2(76, 76) if question else Vector2(56, 56)

	func _face_half() -> Vector2:
		return _rest_half()

	func _paint_rest(ci: CanvasItem, ask: bool) -> void:
		_paint_card(ci, 0, ask)

	## The bug, and a big "?" on its corner while the robot has it wrong (big enough to read on a small bug).
	func _paint_card(ci: CanvasItem, _step: int, ask: bool) -> void:
		_paint_face(ci, 0)
		if ask:
			var p := Vector2(42, -42)
			ci.draw_circle(p, 30.0, Color("ff9f45"))
			ci.draw_string(ThemeDB.fallback_font, p + Vector2(-26, 15), "?", HORIZONTAL_ALIGNMENT_CENTER, 52, 44, Color.WHITE)

	func _paint_face(ci: CanvasItem, _step: int) -> void:
		var it := _pic()
		var r := 40.0 * float(it.get("size", 1.0))
		Items._ellipse(ci, Vector2(0, r * 0.68), r * 0.9, r * 0.3, Color(0, 0, 0, 0.12))
		Items.draw(ci, it, Vector2.ZERO, 40.0)

	func _draw() -> void:
		var stretch := Vector2.ONE
		if _squish > 0.0:
			var k := 1.0 - _squish / SQUISH_SECONDS
			var f := sin(k * TAU) * 0.13 * _squish_amount * (1.0 - k)
			stretch = Vector2(1.0 + f, 1.0 - f)
		if glow > 0.0:
			draw_circle(Vector2.ZERO, 60.0, Color(0.5, 0.95, 0.5, 0.35 * minf(glow, 1.0)))
		if _spin > 0.0:
			_draw_pop_stars()
		if lift > 0.0:
			draw_circle(Vector2(0, 22), 40.0, Color(0, 0, 0, 0.08 * lift))
		Stamp.draw(self, "card rest " + _what(), _rest_half(), _paint_rest.bind(question), Vector2(0, -14.0 * lift), 0.0,
			Color.WHITE, stretch)


## The magnifying glass: a toy kids carry (BeltLevel's dragging, as a card).
class GlassCard extends Card:
	func _look() -> Variant:
		return [roundi(lift * LIFT_STEPS)]

	func _draw() -> void:
		var stretch := Vector2.ONE
		if _squish > 0.0:
			var k := 1.0 - _squish / SQUISH_SECONDS
			var f := sin(k * TAU) * 0.13 * _squish_amount * (1.0 - k)
			stretch = Vector2(1.0 + f, 1.0 - f)
		Stamp.draw(self, "play clues glass", Vector2(62, 106), paint_glass, Vector2.ZERO, 0.0, Color.WHITE, stretch)

	static func paint_glass(ci: CanvasItem) -> void:
		ci.draw_circle(Vector2(3, 8), 54.0, Color(0, 0, 0, 0.08))
		ci.draw_line(Vector2(0, 46), Vector2(0, 92), Color("9c7b62"), 15.0)
		ci.draw_circle(Vector2(0, 93), 7.5, Color("9c7b62"))
		ci.draw_circle(Vector2.ZERO, 46.0, Color("dcecf6", 0.45))
		paint_rim(ci)

	static func paint_rim(ci: CanvasItem) -> void:
		ci.draw_arc(Vector2.ZERO, 50.0, 0, TAU, 48, Color("a8968a"), 10.0)
		ci.draw_arc(Vector2.ZERO, 34.0, PI * 1.05, PI * 1.45, 10, Color(1, 1, 1, 0.8), 5.0)


## The robot here: it looks only at the clues switched on (as ClueLearner), with size as a clue too.
class PlayLearner extends ClueLearner:
	const FEATS := {"colour": [0, 1, 2], "size": [3], "spots": [4], "stripes": [5], "wings": [6], "legs": [7],
		"shell": [8]}

	func clue_weights() -> Array:
		var w := []
		w.resize(9)
		w.fill(0.0)
		for c in FEATS:
			if on.get(c, false):
				for i in FEATS[c]:
					w[i] = float(weight.get(c, 2.0))
		return w


func _init() -> void:
	learner = PlayLearner.new()


func _ready() -> void:
	over = Node2D.new()
	over.z_index = 15
	over.draw.connect(_draw_over)
	add_child(over)
	super()


# ---------------------------------------------------------------- the robot's lines

static func add_lines() -> void:
	TalkLines.add_names({
		"c_colour": {"en": "colour", "ms": "warna", "zh": "颜色"},
		"c_size": {"en": "size", "ms": "saiz", "zh": "大小"},
		"c_spots": {"en": "spots", "ms": "bintik", "zh": "斑点"},
		"c_stripes": {"en": "stripes", "ms": "jalur", "zh": "条纹"},
		"c_wings": {"en": "wings", "ms": "sayap", "zh": "翅膀"},
		"c_legs": {"en": "legs", "ms": "kaki", "zh": "腿"},
		"c_shell": {"en": "shell", "ms": "cengkerang", "zh": "壳"},
	})
	TalkLines.add(TALK_KEY, {
		"goal": [
			{"en": "Which clue finds the {bug}?", "ms": "Petunjuk mana cari {bug}?", "zh": "哪个线索能找出{bug}？"},
			{"en": "Can {clue} find the {bug}?", "ms": "Boleh {clue} cari {bug}?", "zh": "{clue}能找出{bug}吗？"},
			{"en": "How do I spot the {bug}?", "ms": "Macam mana nak cam {bug}?", "zh": "我怎么认出{bug}？"}],
		"lesson": [
			{"en": "Now I know the {bug}'s clue.", "ms": "Sekarang saya tahu petunjuk {bug}.", "zh": "现在我知道{bug}的线索了。"},
			{"en": "Now I know. The {clue} fooled me.", "ms": "Sekarang saya tahu, {clue} tipu saya.", "zh": "现在我知道了，{clue}骗了我。"},
			{"en": "Now I look at better clues.", "ms": "Sekarang saya tengok petunjuk lebih baik.", "zh": "现在我会看更好的线索。"}]})


func _talk_key() -> String:
	return TALK_KEY


func _talk_names() -> Dictionary:
	return {"bug": target(), "clue": "c_" + str(cur.get("trap", "colour"))}


# ---------------------------------------------------------------- wishes (static, so the checks can test them)

static func bug_spec(kind: String, colour: Color, size: float, target_kind: String) -> Dictionary:
	return {"kind": kind, "apple": kind == target_kind, "colour": colour, "size": size, "plain_colour": colour,
		"plain_size": size}


static func _bits(m: int) -> int:
	var n := 0
	while m:
		n += m & 1
		m >>= 1
	return n


## The robot's score for every mix of `clues` switched on (bit i: clues[i] on) over `items`, with the wish's examples:
## the same sums, in the same order, as Learner.predict, so ties go the same way.
static func mask_scores(w: Dictionary, items: Array, clues: Array) -> PackedInt32Array:
	var ex_f := []
	var ex_l := []
	for it in w["yes"]:
		ex_f.append(Items.features(it))
		ex_l.append(true)
	for it in w["nots"]:
		ex_f.append(Items.features(it))
		ex_l.append(false)
	var fs := []
	for it in items:
		fs.append(Items.features(it))
	var weights: Dictionary = w["weights"]
	var out := PackedInt32Array()
	for mask in 1 << clues.size():
		var act := []   # [feature, weight], in feature order
		for i in 9:
			for b in clues.size():
				if mask & (1 << b) and i in FEATURE_OF[clues[b]]:
					act.append([i, float(weights[clues[b]])])
		var right := 0
		for j in items.size():
			var f: PackedFloat32Array = fs[j]
			var best := INF
			var label := true
			for e in ex_f.size():
				var g: PackedFloat32Array = ex_f[e]
				var s := 0.0
				for a in act:
					var d: float = (f[a[0]] - g[a[0]]) * float(a[1])
					s += d * d
				var dist := sqrt(s)
				if dist < best:
					best = dist
					label = ex_l[e]
			if label == items[j]["apple"]:
				right += 1
		out.append(right)
	return out


## One random try at a wish for bug `t` where clue `trap` fools the robot: what it has seen ("yes", "nots"), every bug
## that may come ("pool") and the picture of its wish ("sign": [colour, size]). {} if this bug can't have this trap.
static func _wish_try(t: String, trap: String) -> Dictionary:
	var others: Array = Things.SETS["bugs"].filter(func(k): return k != t)
	others.shuffle()
	var paints: Array[Color] = []
	for h in PAINTS:
		paints.append(Color(h))
	paints.shuffle()
	var weights: Dictionary = PLAY_WEIGHT.duplicate()
	if trap in KIND_CLUES:
		weights[trap] = TRAP_WEIGHT
	var w := {"target": t, "trap": trap, "yes": [], "nots": [], "pool": [], "weights": weights}
	match trap:
		"colour":
			# It saw the bug in one colour and the others in another; in the garden both come in both.
			var ca: Color = paints[0]
			var cb := _far_paint(paints, ca)
			var ca2 := _near_paint(paints, ca, [cb])
			var cb2 := _near_paint(paints, cb, [ca, ca2])
			var d1: String = others[0]
			var d2: String = others[1]
			for i in 3:
				w["yes"].append(bug_spec(t, ca, 1.0, t))
			for d in [d1, d2, d1]:
				w["nots"].append(bug_spec(d, cb, 1.0, t))
			for lk in [[t, ca], [t, cb], [t, cb2], [t, ca2], [t, cb], [d1, cb], [d1, ca], [d2, ca2], [d2, cb2], [d1, ca2]]:
				w["pool"].append(bug_spec(lk[0], lk[1], 1.0, t))
			w["sign"] = [ca, 1.0]
		"size":
			# It saw the bug big and the others small; in the garden both come in both sizes.
			var d1: String = others[0]
			var d2: String = others[1]
			for i in 3:
				w["yes"].append(bug_spec(t, paints[i], BIG, t))
			for i in 3:
				w["nots"].append(bug_spec([d1, d2, d1][i], paints[3 + i], SMALL, t))
			var looks := [[t, BIG], [t, SMALL], [t, SMALL], [t, SMALL], [d1, SMALL], [d1, BIG], [d2, BIG], [d2, BIG],
				[d1, BIG], [t, BIG]]
			for i in looks.size():
				w["pool"].append(bug_spec(looks[i][0], paints[(6 + i) % paints.size()], looks[i][1], t))
			w["sign"] = [paints[0], BIG]
		_:
			# A body part: it only saw other bugs that differ in it, so every bug alike in it looks right to it.
			var i := KIND_CLUES.find(trap)
			var tv: float = Things.KINDS[t]["clues"][i]
			var far: Array = others.filter(func(k): return absf(float(Things.KINDS[k]["clues"][i]) - tv) >= 0.5)
			var same: Array = others.filter(func(k): return absf(float(Things.KINDS[k]["clues"][i]) - tv) < 0.25)
			if far.is_empty() or same.is_empty():
				return {}
			for j in 3:
				w["yes"].append(bug_spec(t, paints[j], 1.0, t))
				w["nots"].append(bug_spec(far[j % far.size()], paints[3 + j], 1.0, t))
			var kinds := [t, t, t, t, same[0], same[0], same[1 % same.size()], same[2 % same.size()], far[0],
				far[1 % far.size()]]
			for j in kinds.size():
				w["pool"].append(bug_spec(kinds[j], paints[(6 + j) % paints.size()], 1.0, t))
			w["sign"] = [paints[0], 1.0]
	return w


## Whether try `w` is a fair wish with switches `clues`: some mix of body-part clues (no look, the trap off) gets every
## bug of the pool right (one clue alone, or with `pair` only two together); no mix with the trap on does; and a garden
## of `n` bugs from the pool where the robot, looking at the trap only, gets at least two wrong. Fills in "garden",
## "answers" (the mixes that work), "clues".
static func _judge_wish(w: Dictionary, clues: Array, n: int, pair: bool) -> bool:
	var trap: String = w["trap"]
	if not trap in clues:
		return false
	var tb := 1 << clues.find(trap)
	var looks := 0
	for k in ["colour", "size"]:
		if k in clues:
			looks |= 1 << clues.find(k)
	var pool: Array = w["pool"]
	var ps := mask_scores(w, pool, clues)
	var answers: Array[int] = []
	for mask in ps.size():
		if ps[mask] < pool.size():
			continue
		if mask & tb:
			return false
		if mask & looks == 0:
			answers.append(mask)
	if answers.is_empty():
		return false
	var single := answers.any(func(m): return _bits(m) == 1)
	var two := answers.any(func(m): return _bits(m) == 2)
	if (pair and (single or not two)) or (not pair and not single):
		return false
	for g in 24:
		var garden := pool.duplicate()
		garden.shuffle()
		garden = garden.slice(0, n)
		while garden.size() < n:
			garden.append(pool.pick_random())
		var yes := garden.filter(func(it): return it["apple"]).size()
		if yes < 2 or garden.size() - yes < 2:
			continue
		var gs := mask_scores(w, garden, clues)
		if gs[tb] > n - 2:
			continue
		var fooled := true
		for mask in gs.size():
			if mask & tb and gs[mask] >= n:
				fooled = false
				break
		if not fooled:
			continue
		w["garden"] = garden
		w["answers"] = answers
		w["clues"] = clues.duplicate()
		w["pair"] = pair
		return true
	return false


## A wish for this far grown, with these switches out: the first of `traps` (fooling clues, in the order to try) that
## makes a fair wish, for a bug other than `avoid`. The hand-made one if none does (it never should).
static func make_wish(grow_n: int, clues: Array, traps: Array, avoid := "") -> Dictionary:
	var n: int = GARDEN_START[mini(grow_n, GARDEN_START.size() - 1)]
	var pair := grow_n >= 3 and randf() < 0.5
	var kinds: Array = Things.SETS["bugs"].duplicate()
	for trap in traps:
		for attempt in WISH_TRIES:
			kinds.shuffle()
			var t: String = kinds[0] if kinds[0] != avoid else kinds[1]
			var w := _wish_try(t, trap)
			if w.is_empty():
				continue
			if _judge_wish(w, clues, n, pair and attempt < WISH_TRIES / 2):
				w["tries"] = attempt + 1
				return w
	return fallback_wish(clues)


## The hand-made wish: red ladybirds and blue beetles seen, both in both colours in the garden; spots tell them apart.
static func fallback_wish(clues: Array) -> Dictionary:
	var t := "ladybird"
	var red := Color("df5454")
	var blue := Color("6f8fc4")
	var w := {"target": t, "trap": "colour", "yes": [], "nots": [], "pool": [], "weights": PLAY_WEIGHT.duplicate(),
		"sign": [red, 1.0], "tries": -1}
	for i in 3:
		w["yes"].append(bug_spec(t, red, 1.0, t))
		w["nots"].append(bug_spec("beetle", blue, 1.0, t))
	for lk in [[t, red], [t, blue], [t, Color("8fbfe0")], [t, red], ["beetle", blue], ["beetle", red],
			["beetle", Color("e9684b")], ["beetle", blue]]:
		w["pool"].append(bug_spec(lk[0], lk[1], 1.0, t))
	w["garden"] = w["pool"].duplicate()
	w["clues"] = clues.duplicate()
	var answers: Array[int] = []
	var ps := mask_scores(w, w["pool"], clues)
	var cb := 1 << clues.find("colour")
	for mask in ps.size():
		if ps[mask] == w["pool"].size() and not mask & cb:
			answers.append(mask)
	w["answers"] = answers
	return w


# ---------------------------------------------------------------- the space

func restart() -> void:
	add_lines()
	round_id += 1
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	bugs.clear()
	leaving.clear()
	bug_info.clear()
	pond_bugs.clear()
	pond_ripples.clear()
	sparks.clear()
	slot_owner.clear()
	slot_owner.resize(RING_SLOTS)
	toys.clear()
	glass = null
	glass_bug = null
	glass_back_at = -1.0
	grow = 0
	look = 0
	wish = 0
	play = "play"
	cloud_pop = -1.0
	hold = 0.0
	flips = 0
	fixes = 0
	clues_out.assign(CLUE_ORDER.slice(0, START_CLUES))
	traps_used.clear()
	last_target = ""
	switch_pop.clear()
	switch_wobble = {}
	_lay_out()
	scene_n += 1
	robot.celebrate = false
	robot.highlight = -1
	robot.set_mood("idle", 0.0)
	_new_wish()
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


## The switch boards (one at every seat; with 1 player also one opposite) and the three spots for toys, in the gaps.
func _lay_out() -> void:
	board_angles = []
	var s0 := rad_to_deg(Players.seats[0])
	if Players.count == 1:
		board_angles = [s0, s0 + 180.0]
	else:
		for s in Players.count:
			board_angles.append(rad_to_deg(Players.seats[s]))
	toy_spots.clear()
	for k in TOY_ORDER.size():
		var best_a := 0.0
		var best := -INF
		for i in 72:
			var a := i * TAU / 72.0
			var p := CENTRE + Vector2.from_angle(a) * TOY_R
			var room := INF
			for b in board_angles.size():
				for j in CLUE_ORDER.size():
					room = minf(room, p.distance_to(_switch_place(b, j, CLUE_ORDER.size() - OUT_ROW)))
			for q in toy_spots:
				room = minf(room, p.distance_to(q))
			room -= absf(angle_difference(a, PI / 2.0)) * 3.0   # (a tie goes to the side nearest seat 1)
			if room > best + 0.01:
				best = room
				best_a = a
		toy_spots.append(CENTRE + Vector2.from_angle(best_a) * TOY_R)


## Switch `i` (CLUE_ORDER) on board `b`, with `inner` switches on the inner row (centred).
func _switch_place(b: int, i: int, inner: int) -> Vector2:
	var r := OUT_R if i < OUT_ROW else IN_R
	var slot := i if i < OUT_ROW else i - OUT_ROW
	var count := OUT_ROW if i < OUT_ROW else maxi(inner, 1)
	var step := OUT_STEP if i < OUT_ROW else IN_STEP
	var a: float = board_angles[b] + ((count - 1) / 2.0 - slot) * step   # the first on the kid's left
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * r


func switch_pos(board: int, i: int) -> Vector2:
	return _switch_place(board, i, clues_out.size() - OUT_ROW)


func switch_at(p: Vector2) -> String:
	for b in board_angles.size():
		for clue in clues_out:
			if p.distance_to(switch_pos(b, CLUE_ORDER.find(clue))) <= SW_R + 8.0:
				return clue
	return ""


func _slot_pos(i: int) -> Vector2:
	var a := -90.0 + RING_GAP + i * (360.0 - 2.0 * RING_GAP) / (RING_SLOTS - 1)
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * RING_R


## A fresh wish: a new bug, a new clue that fools the robot, the switches set to that clue only, its examples, and a
## new garden of bugs crawling in (the old ones crawl away).
func _new_wish() -> void:
	var traps := _trap_order()
	cur = make_wish(grow, clues_out, traps, last_target)
	last_target = cur["target"]
	traps_used.append(cur["trap"])
	learner.clear()
	learner.weight = (cur["weights"] as Dictionary).duplicate()
	for it in cur["yes"]:
		learner.add(it.duplicate(), true)
	for it in cur["nots"]:
		learner.add(it.duplicate(), false)
	learner.on = {cur["trap"]: true}
	for clue in clues_out:
		switch_wobble[clue] = 0.6
	wish = 0
	hold = 0.0
	for c in bugs.duplicate():
		_send_away(c)
	pond_bugs.clear()
	glass_bug = null
	var garden: Array = cur["garden"]
	for i in garden.size():
		var at := _way_in(i)
		var c := _spawn_bug(garden[i], at)
		bug_info[c]["delay"] = 0.35 + i * 0.18
		c.target_scale = 0.0
	_resort()
	best = score()
	_make_pics()


## The fooling clues to try for the next wish: not the last one, ones not used this visit first, in a random order.
func _trap_order() -> Array:
	var last: String = traps_used[-1] if not traps_used.is_empty() else ""
	var options: Array = clues_out.filter(func(c): return c != last)
	options.shuffle()
	var fresh: Array = options.filter(func(c): return not c in traps_used)
	var old: Array = options.filter(func(c): return c in traps_used)
	return fresh + old


## Where a bug comes in from: the bug hotel's door, or the rim beside one of the toy spots.
func _way_in(i: int) -> Vector2:
	var spot: Vector2 = toy_spots[i % toy_spots.size()]
	var a := (spot - CENTRE).angle() + (0.24 if (i / toy_spots.size()) % 2 == 0 else -0.24)
	return CENTRE + Vector2.from_angle(a) * 478.0


func _spawn_bug(spec: Dictionary, at: Vector2) -> Card:
	var c := BugCard.new()
	c.item = spec.duplicate()
	c.position = at
	c.target_pos = at
	c.snap_rotation(facing(at))
	c.scale = Vector2.ONE * 0.2
	c.target_scale = BUG_SCALE
	c.follow = 10.0
	c.state = "bug"
	add_child(c)
	bugs.append(c)
	bug_info[c] = {"mode": "walk", "goal": at, "speed": ARRIVE_SPEED, "side": null, "wait": 0.0, "ph": randf() * TAU,
		"slot": -1, "new": true, "delay": 0.0}
	return c


## A bug crawls off the table (its wish is over, or it makes room).
func _send_away(c: Card) -> void:
	for t in touches.values():
		if t["card"] == c:
			t["card"] = null
	_free_slot(c)
	bugs.erase(c)
	pond_bugs.erase(c)
	if glass_bug == c:
		glass_bug = null
	bug_info.erase(c)
	leaving.append(c)
	c.question = false
	c.state = "leave"
	c.z_index = 0
	c.lifted = false
	c.follow = 3.0
	c.target_scale = 0.3
	c.set_meta("gone_at", time + 1.0)
	var d := c.position - CENTRE
	c.target_pos = CENTRE + (d.normalized() if d.length() > 1.0 else Vector2.DOWN) * 600.0


func _free_slot(c: Card) -> void:
	if not bug_info.has(c):
		return
	var s: int = bug_info[c]["slot"]
	if s >= 0 and slot_owner[s] == c:
		slot_owner[s] = null
	bug_info[c]["slot"] = -1


# ---------------------------------------------------------------- the robot sorts

func mask_now() -> int:
	var clues: Array = cur.get("clues", clues_out)
	var m := 0
	for b in clues.size():
		if learner.on.get(clues[b], false):
			m |= 1 << b
	return m


## The switch one flip towards the nearest mix that works ("" if the switches are on one already): the fooling clue
## off first, then a clue to switch on, then one to switch off.
func fix_clue() -> String:
	var clues: Array = cur.get("clues", clues_out)
	var now := mask_now()
	var goal := -1
	var fewest := 99
	for m in cur.get("answers", []):
		var d := _bits(m ^ now)
		if d < fewest:
			fewest = d
			goal = m
	if goal < 0 or fewest == 0:
		return ""
	var diff := goal ^ now
	var tb := clues.find(cur["trap"])
	if tb >= 0 and diff & (1 << tb):
		return clues[tb]
	for b in clues.size():
		if diff & (1 << b) and goal & (1 << b):
			return clues[b]
	for b in clues.size():
		if diff & (1 << b):
			return clues[b]
	return ""


## Every bug goes where the robot now thinks it belongs (the ring, or the garden); a wrong one wears a "?".
func _resort() -> void:
	for c in bugs:
		var info: Dictionary = bug_info[c]
		var yes: bool = learner.predict(c.item)["label"]
		c.question = yes != c.item["apple"]
		if info["side"] == yes:
			continue
		info["side"] = yes
		if info["mode"] in ["held", "pond", "fix"]:
			continue
		_send_home(c, SORT_SPEED if not info["new"] else ARRIVE_SPEED)


## The bug crawls to its side: a free place on the ring nearest it, or a spot in the garden near it.
func _send_home(c: Card, speed: float) -> void:
	var info: Dictionary = bug_info[c]
	_free_slot(c)
	if info["side"]:
		var best := -1
		var best_d := INF
		for s in RING_SLOTS:
			if slot_owner[s] == null and _slot_pos(s).distance_to(c.target_pos) < best_d:
				best_d = _slot_pos(s).distance_to(c.target_pos)
				best = s
		if best < 0:
			best = randi() % RING_SLOTS
		slot_owner[best] = c
		info["slot"] = best
		info["goal"] = _slot_pos(best)
	else:
		info["goal"] = _garden_spot(c.target_pos, 1.4 if info["new"] else 0.3)   # (newcomers spread all round)
	info["mode"] = "walk"
	info["speed"] = speed


## A spot in the garden band near `p` (within `spread` radians round), clear of the toys and other bugs if it can be.
func _garden_spot(p: Vector2, spread: float) -> Vector2:
	var a0 := (p - CENTRE).angle()
	var pick := Vector2.ZERO
	for k in 10:
		var a := a0 + randf_range(-spread, spread) * (1.0 + k * 0.3)
		pick = CENTRE + Vector2.from_angle(a) * randf_range(GARDEN_IN, GARDEN_OUT)
		var ok := toys.values().all(func(t): return pick.distance_to(t["pos"]) > TOY_HIT + 40.0)
		for c in bugs:
			if bug_info.has(c) and bug_info[c]["goal"].distance_to(pick) < 64.0 and c.target_pos.distance_to(p) > 1.0:
				ok = false
		if ok:
			break
	return pick


func flip(clue: String) -> void:
	if not clue in clues_out:
		return
	learner.on[clue] = not learner.on.get(clue, false)
	flips += 1
	switch_wobble[clue] = 0.0
	Sfx.play("pop", 1.1 if learner.on[clue] else 0.85)
	robot.set_mood("think", 0.5)
	_resort()
	var s := score()
	if s > best:
		best = s
		goal_at = time   # progress: the hint hand waits again


# ---------------------------------------------------------------- wishes come true

func _step_wish(delta: float) -> void:
	var arriving := bugs.any(func(c): return bug_info[c]["new"])
	if arriving or score() < bugs.size():
		hold = 0.0
		return
	hold += delta
	if hold >= HOLD_SECONDS:
		hold = 0.0
		_dot()


func _dot() -> void:
	wish += 1
	goal_at = time
	best = score()
	Sfx.play("sparkle")
	robot.set_mood("happy", 0.8)
	for c in bugs:
		if c.item["apple"]:
			c.glow = 1.2
	if wish >= WISH_DOTS:
		_cheer()
		return
	_swap()


## Two bugs crawl off (one like the wish, one not) and two new ones of the same kinds crawl in from the pool; the robot
## sorts them by itself as they come. If the switches only work by luck, one of them is a bug they get wrong.
func _swap() -> void:
	var free: Array = bugs.filter(func(c): return bug_info[c]["mode"] in ["garden", "ring", "walk"])
	free.shuffle()
	var labels := []
	for want in [true, false]:
		for c in free:
			if c.item["apple"] == want:
				labels.append(want)
				_send_away(c)
				break
	for want in labels:
		_bring_in(_newcomer(want), _way_in(randi() % 6), true)


## A bug from the wish's pool, like the wish or not: one the robot gets wrong if the switches only work by luck.
func _newcomer(want: bool) -> Dictionary:
	var pool: Array = cur["pool"].filter(func(it): return it["apple"] == want)
	if not mask_now() in cur["answers"]:
		var breakers := pool.filter(func(it): return learner.predict(it)["label"] != it["apple"])
		if not breakers.is_empty():
			return breakers.pick_random()
	return pool.pick_random()


func _bring_in(spec: Dictionary, at: Vector2, watched: bool) -> Card:
	var c := _spawn_bug(spec, at)
	var info: Dictionary = bug_info[c]
	info["side"] = learner.predict(c.item)["label"]
	c.question = info["side"] != c.item["apple"]
	_send_home(c, ARRIVE_SPEED)
	info["new"] = true
	if watched:   # the robot looks at the new bug and at the memory it matched
		robot.look_at_pos = at
		robot.highlight = learner.predict(c.item)["index"]
		highlight_t = 1.2
		robot.set_mood("think", 0.6)
	return c


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	hold = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	for c in bugs:
		c.glow = 1.6
	goal_reached()   # (a star in the team jar)
	talk_lesson(TALK_KEY, _talk_thought())


## The wish came true: a new look, one more switch and a new toy (while there are any), and the next wish.
func _grow() -> void:
	grow += 1
	look = grow % GARDEN_LOOKS.size()
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	robot.highlight = -1
	if grow <= TOY_ORDER.size():
		_add_toy(TOY_ORDER[grow - 1])
	if clues_out.size() < CLUE_ORDER.size():
		var clue: String = CLUE_ORDER[clues_out.size()]
		clues_out.append(clue)
		switch_pop[clue] = 0.0
	scene_n += 1
	_new_wish()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


# ---------------------------------------------------------------- toys

func _add_toy(name: String) -> void:
	var at: Vector2 = toy_spots[TOY_ORDER.find(name)]
	toys[name] = {"pos": at, "rot": facing(at), "in": 0.0, "wob": 0.0}
	if name == "glass":
		glass = GlassCard.new()
		glass.item = {"kind": "glass"}
		glass.position = at
		glass.target_pos = at
		glass.snap_rotation(facing(at))
		glass.scale = Vector2.ONE * 0.2
		glass.target_scale = 1.0
		glass.state = "glass"
		add_child(glass)
		glass_home = at


func toy_at(p: Vector2) -> String:
	for name in toys:
		if name != "glass" and p.distance_to(toys[name]["pos"]) <= TOY_HIT:
			return name
	return ""


func basket_at(p: Vector2) -> int:
	match toy_at(p):
		"pond":
			return DROP_POND
		"house":
			return DROP_HOUSE
	return -1


func _flick_target(_p: Vector2, _vel: Vector2) -> int:
	return -1


func _update_basket_hints(_delta: float) -> void:
	pass


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in bugs:
		if not bug_info[c]["new"] or bug_info[c]["delay"] <= 0.0:
			out.append(c)
	if glass != null:
		out.append(glass)
	return out


## A finger on a switch flips it, even with a bug close by.
func _card_at(p: Vector2) -> Card:
	if switch_at(p) != "":
		return null
	return super(p)


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		return true
	var clue := switch_at(p)
	if clue != "":
		flip(clue)
		return true
	match toy_at(p):
		"pond":
			pond_ripples.append([p, 0.0])
			toys["pond"]["wob"] = 0.6
			Sfx.play("plip", randf_range(0.9, 1.15))
			return true
		"house":
			toys["house"]["wob"] = 0.6
			Sfx.play("poke", 0.8)
			_house_bug()
			return true
	return false


## A new bug crawls out of the bug hotel (with a full garden, one crawls in first). The robot sorts it at once.
func _house_bug() -> void:
	if time < house_next or play != "play":
		return
	house_next = time + 0.8
	if bugs.size() >= BUG_MAX:
		var free: Array = bugs.filter(func(c): return bug_info[c]["mode"] in ["garden", "ring"])
		if free.is_empty():
			return
		_into_house(free.pick_random())
	var yes := bugs.filter(func(c): return c.item["apple"]).size()
	var want := true if yes < 3 else (false if bugs.size() - yes < 3 else randf() < 0.5)
	_bring_in(_newcomer(want), toys["house"]["pos"] + Vector2(0, 50).rotated(toys["house"]["rot"]), true)
	Sfx.play("pop", 1.2)


func _into_house(c: Card) -> void:
	_send_away(c)
	c.target_pos = toys["house"]["pos"]
	c.target_scale = 0.1
	c.follow = 6.0


func _on_hold(p: Vector2) -> void:
	for t in touches.values():
		var c = t["card"]
		if c == null or not is_instance_valid(c):
			continue
		if c == glass:
			glass_back_at = -1.0
			c.target_scale = 1.05
		elif bug_info.has(c) and bug_info[c]["mode"] != "held":
			var info: Dictionary = bug_info[c]
			_free_slot(c)
			pond_bugs.erase(c)
			info["mode"] = "held"
			info["new"] = false
			c.target_scale = HELD_SCALE
			robot.highlight = learner.predict(c.item)["index"]
			highlight_t = 99.0
	robot.look_at_pos = p


func _release(c: Card) -> void:
	super(c)
	if bug_info.has(c):
		c.target_scale = BUG_SCALE
		c.follow = 10.0
	highlight_t = minf(highlight_t, 0.6)


func _drop(c: Card, b: int) -> void:
	if c == glass:
		c.state = "glass"
		glass_back_at = time + GLASS_STAY
		return
	if not bug_info.has(c):
		return
	var info: Dictionary = bug_info[c]
	c.state = "bug"
	match b:
		DROP_POND:
			if pond_bugs.size() >= POND_MAX:
				var first: Card = pond_bugs.pop_front()
				_send_home(first, SORT_SPEED)
			pond_bugs.append(c)
			info["mode"] = "pond"
			c.target_scale = 0.5
			pond_ripples.append([toys["pond"]["pos"], 0.0])
			Sfx.play("splash", 1.1)
			return
		DROP_HOUSE:
			_into_house(c)
			Sfx.play("pop", 0.9)
			var yes := bugs.filter(func(x): return x.item["apple"]).size()
			var want := true if yes < 3 else (false if bugs.size() - yes < 3 else randf() < 0.5)
			_bring_in(_newcomer(want), toys["house"]["pos"] + Vector2(0, 50).rotated(toys["house"]["rot"]), true)
			return
	var p := c.target_pos
	var said_yes := p.distance_to(CENTRE) < ZONE_R
	var robot_yes: bool = learner.predict(c.item)["label"]
	var truth: bool = c.item["apple"]
	info["side"] = robot_yes
	if said_yes != robot_yes and said_yes == truth and play == "play":
		_learn_from_fix(c)
	elif said_yes == robot_yes:
		if said_yes:
			_send_home(c, SORT_SPEED)
		else:   # it stays about where it was put
			info["goal"] = CENTRE + (p - CENTRE).normalized() * clampf(p.distance_to(CENTRE), GARDEN_IN, GARDEN_OUT)
			info["mode"] = "walk"
			info["speed"] = SORT_SPEED
	else:
		_send_home(c, SORT_SPEED)   # the robot doesn't think so: it crawls back


## A kid put a bug the robot had wrong where it belongs: the robot looks at it and at the memory that fooled it, then a
## spark flies to the switch one step towards clues that work, and it flips that switch itself.
func _learn_from_fix(c: Card) -> void:
	var info: Dictionary = bug_info[c]
	info["mode"] = "fix"
	info["goal"] = c.target_pos
	fixes += 1
	goal_at = time
	robot.look_at_pos = c.position
	robot.highlight = learner.predict(c.item)["index"]
	highlight_t = 1.0
	robot.set_mood("think", 0.8)
	var clue := fix_clue()
	if clue == "":
		info["mode"] = "walk"
		_send_home(c, SORT_SPEED)
		return
	var board := 0
	for k in board_angles.size():
		if switch_pos(k, CLUE_ORDER.find(clue)).distance_to(c.position) < switch_pos(board, CLUE_ORDER.find(clue)).distance_to(c.position):
			board = k
	sparks.append({"from": c.position, "to": switch_pos(board, CLUE_ORDER.find(clue)), "t": 0.0, "clue": clue, "bug": c})


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
		t["wob"] = maxf(0.0, t["wob"] - delta)
	for r in pond_ripples:
		r[1] += delta
	pond_ripples = pond_ripples.filter(func(r): return r[1] < 1.2)
	for k in switch_pop.keys():
		switch_pop[k] = minf(1.0, switch_pop[k] + delta / 0.6)
	if glass != null:
		var held := touches.values().any(func(t): return t["card"] == glass)
		if not held and glass_back_at >= 0.0 and time > glass_back_at:
			glass_back_at = -1.0
			glass.follow = 4.0
			glass.target_pos = glass_home
			glass.target_rot = facing(glass_home)
		elif held:
			glass.follow = 30.0
		glass_bug = null
		if glass.position.distance_to(glass_home) > 30.0 or held:
			var best_d := GLASS_SEE
			for c in bugs:
				var d := c.position.distance_to(glass.position)
				if d < best_d and bug_info[c]["mode"] != "held":
					best_d = d
					glass_bug = c
	var still := []
	for s in sparks:
		s["t"] += delta
		if s["t"] < 0.7:
			still.append(s)
			continue
		var c = s["bug"]
		if fix_clue() == s["clue"]:   # (unless the kids or another fix got there first)
			flip(s["clue"])   # the robot flips it itself
		if is_instance_valid(c) and bug_info.has(c) and bug_info[c]["mode"] == "fix":
			bug_info[c]["mode"] = "walk"
			bug_info[c]["side"] = null
			_resort()
	sparks = still


# ---------------------------------------------------------------- every frame

func _step(delta: float) -> void:
	for k in switch_wobble.keys():
		switch_wobble[k] = maxf(0.0, switch_wobble[k] - delta)
	if highlight_t > 0.0:
		highlight_t -= delta
		if highlight_t <= 0.0:
			robot.highlight = -1
	_step_bugs(delta)
	_step_toys(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	match play:
		"play":
			_step_wish(delta)
		"cheer":
			if phase_time > CHEER_SECONDS and not talk.reading():
				_grow()
	over.queue_redraw()


func _step_bugs(delta: float) -> void:
	for c in bugs:
		var info: Dictionary = bug_info[c]
		var walking := false
		if info["delay"] > 0.0:
			info["delay"] -= delta
			if info["delay"] <= 0.0:
				c.target_scale = BUG_SCALE
			continue
		match info["mode"]:
			"walk":
				walking = true
				c.target_pos = _crawl(c.target_pos, info["goal"], info["speed"] * delta)
				if c.target_pos.distance_to(info["goal"]) < 0.5:
					info["new"] = false
					info["mode"] = "ring" if info["side"] else "garden"
					info["wait"] = randf_range(0.6, 2.6)
			"garden":
				info["wait"] -= delta
				if info["wait"] <= 0.0:
					info["goal"] = _garden_spot(c.target_pos, 0.3)
					info["mode"] = "walk"
					info["speed"] = CRAWL_SPEED
			"ring":
				var ph: float = info["ph"]
				c.target_pos = _slot_pos(info["slot"]) + Vector2(sin(time * 0.6 + ph), cos(time * 0.45 + ph)) * 5.0
			"pond":
				c.target_pos = toys["pond"]["pos"] + Vector2.from_angle(time * 0.35 + info["ph"]) * POND_FLOAT
		if info["mode"] != "held":
			c.target_rot = facing(c.target_pos) + (sin(time * 5.0 + info["ph"]) * 0.07 if walking else 0.0)
	for c in leaving.duplicate():
		if not is_instance_valid(c):
			leaving.erase(c)
		elif time > float(c.get_meta("gone_at", 0.0)):
			leaving.erase(c)
			c.queue_free()


## One step from `p` towards `to`, round the table (so a bug never crawls over the robot).
func _crawl(p: Vector2, to: Vector2, step: float) -> Vector2:
	var a := (p - CENTRE).angle()
	var r := p.distance_to(CENTRE)
	var ga := (to - CENTRE).angle()
	var gr := to.distance_to(CENTRE)
	var da := angle_difference(a, ga)
	var dr := gr - r
	var total := Vector2(da * maxf(r, gr), dr).length()
	if total <= step or total < 0.001:
		return to
	var f := step / total
	return CENTRE + Vector2.from_angle(a + da * f) * (r + dr * f)


func _has_progress() -> bool:
	return grow > 0 or flips > 0 or fixes > 0 or wish > 0


func _tutorial_on() -> bool:
	return _hand_ready()


func _hand_ready() -> bool:
	return play == "play"


func _demo_level() -> Variant:
	return 0


func _guide_taught() -> bool:
	return flips > 0 or fixes > 0 or grow > 0


## The hand taps the switch that helps (on seat 1's board): at once as the space opens, later only after a long quiet.
func _tutorial_move() -> Dictionary:
	if play != "play" or _any_held():
		return {}
	if _guide_taught() and time - goal_at < GUIDE_HINT_AFTER:
		return {}
	var clue := fix_clue()
	if clue == "":
		return {}
	return {"at": switch_pos(0, CLUE_ORDER.find(clue))}


func _scenery_key() -> Array:
	return [look, lang, Players.count, Players.seats.duplicate(), scene_n]


# ---------------------------------------------------------------- pictures, made as the space opens or grows

func _make_pics() -> void:
	var cards := []
	for spec in cur["pool"]:
		for q in [false, true]:
			var c := BugCard.new()
			c.item = spec.duplicate()
			c.question = q
			cards.append(c)
	early_cards(cards)
	var pics := []
	var plate: Color = GARDEN_LOOKS[look]["plate"]
	for clue in clues_out:
		for on in [false, true]:
			pics.append(_play_switch_pic(clue, on, plate))
		for state in _badge_states(clue):
			pics.append(["play clues badge %s %s" % [clue, state], Vector2(24, 24), _paint_badge.bind(clue, state)])
	for w in WISH_DOTS + 1:
		pics.append([_wish_key(w), WishCloud.HALF, _paint_wish.bind(w)])
	pics.append(["play clues glass rim", Vector2(58, 58), func(): GlassCard.paint_rim(cv)])
	pics.append(["play clues glass", Vector2(62, 106), func(): GlassCard.paint_glass(cv)])
	pics.append(["play clues pond", Vector2(80, 80), _paint_pond])
	pics.append(["play clues pond lily", Vector2(24, 24), _paint_lily])
	pics.append(["play clues house", Vector2(56, 66), _paint_house])
	for e in learner.examples:
		for hl in [false, true]:
			var pic: Array = robot.memory_pic(e["item"], e["label"], hl)
			var paint: Callable = pic[2]
			pics.append([pic[0], pic[1], func(): paint.call(cv)])
	early_pics(pics)


func _badge_states(clue: String) -> Array:
	match clue:
		"colour":
			return ["any"]
		"size":
			return ["big", "small", "mid"]
	return ["on", "off"]


func _badge_state(clue: String, it: Dictionary) -> String:
	match clue:
		"colour":
			return "any"
		"size":
			var s: float = it["size"]
			return "big" if s > 1.1 else ("small" if s < 0.9 else "mid")
	return "on" if float(Things.KINDS[it["kind"]]["clues"][KIND_CLUES.find(clue)]) >= 0.5 else "off"


func _play_switch_pic(clue: String, on: bool, plate: Color) -> Array:
	return ["play clues switch %s %s %s" % [clue, on, plate.to_html()], Vector2(SW_R + 2, SW_R + 2),
		_paint_play_switch.bind(clue, on, plate)]


func _wish_key(w: int) -> String:
	var sg: Array = cur["sign"]
	return "play clues wish %s %s %.2f %d" % [target(), (sg[0] as Color).to_html(), sg[1], w]


func _paint_wish(w: int) -> void:
	var sg: Array = cur["sign"]
	var pic := {"kind": target(), "colour": sg[0], "size": minf(sg[1], 1.0)}
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, r: float): Items.draw(ci, pic, at, r), w, WISH_DOTS)


## What the robot learned, for its thought bubble: the wish's bug, the clue that fooled it crossed out, and the clues
## it looked at when the wish came true, lit.
func _talk_thought() -> Callable:
	var plate: Color = GARDEN_LOOKS[look]["plate"]
	var sg: Array = cur["sign"]
	var item := {"kind": target(), "colour": sg[0], "size": 1.0}
	var bug := ["play clues thought %s %s" % [target(), (sg[0] as Color).to_html()], Vector2.ONE * THOUGHT_BUG * 1.8,
		func(): Items.draw(cv, item, Vector2.ZERO, THOUGHT_BUG)]
	var row := [[_play_switch_pic(cur["trap"], false, plate), true]]
	for clue in clues_out:
		if learner.on.get(clue, false) and clue != cur["trap"]:
			row.append([_play_switch_pic(clue, true, plate), false])
	early_pics([bug] + row.map(func(e): return e[0]))
	return func(ci: CanvasItem, at: Vector2, r: float):
		var s := r / 62.4
		var n := row.size()
		var size: float = [0.62, 0.62, 0.62, 0.5, 0.4, 0.34][mini(n, 5)] * s
		var step := (108.0 / maxf(n - 1, 1.0) if n > 2 else 60.0) * s
		Stamp.draw(ci, bug[0], bug[1], _stamp_paint.bind(bug[2]), at + Vector2(0, -26) * s, 0.0, Color.WHITE,
			Vector2.ONE * (22.0 / THOUGHT_BUG) * s)
		for j in n:
			var p := at + Vector2((j - (n - 1) / 2.0) * step, 24.0 * s)
			var pic: Array = row[j][0]
			Stamp.draw(ci, pic[0], pic[1], _stamp_paint.bind(pic[2]), p, 0.0, Color.WHITE, Vector2.ONE * size)
			if row[j][1]:
				var cr := SW_R * size
				ci.draw_arc(p, cr, 0, TAU, 24, Color("d64545"), 3.0 * s)
				ci.draw_line(p + Vector2(-0.7, 0.7) * cr, p + Vector2(0.7, -0.7) * cr, Color("d64545"), 3.0 * s)


# ---------------------------------------------------------------- drawing

func _paint_scenery() -> void:
	var lk: Dictionary = GARDEN_LOOKS[look]
	cv.draw_circle(CENTRE, TABLE_R, lk["grass"])
	var y := -TABLE_R + 30.0
	var k := 0
	while y < TABLE_R - 20.0:   # soft mown stripes
		if k % 2 == 0:
			_band(y, minf(y + 72.0, TABLE_R - 1.0), TABLE_R - 4.0, lk["stripe"])
		y += 72.0
		k += 1
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	# The clover ring round the robot (the bugs it thinks are like its wish sit on it), with leaves along its edges.
	cv.draw_arc(CENTRE, RING_R, 0, TAU, 96, lk["patch"], 88.0)
	cv.draw_arc(CENTRE, RING_R, 0, TAU, 96, Color("6fa866", 0.12), 88.0)
	for i in 40:
		var a := i * TAU / 40.0
		for e in [-44.0, 44.0]:
			Items._ellipse(cv, CENTRE + Vector2.from_angle(a + (0.0 if e < 0 else TAU / 80.0)) * (RING_R + e), 10.0, 5.5,
				lk["leaf"], a + PI / 2.0)
	_paint_decor(lk)
	# The switch boards: wooden planks under each row, with a soft shadow and screws at the ends.
	var inner := clues_out.size() - OUT_ROW
	for b in board_angles.size():
		for row in ([[OUT_R, OUT_ROW, OUT_STEP]] + ([[IN_R, inner, IN_STEP]] if inner > 0 else [])):
			var a := deg_to_rad(board_angles[b])
			var rr: float = row[0]
			var half: float = deg_to_rad(float(row[2]) * (int(row[1]) - 1) / 2.0) + (SW_R + 14.0) / rr
			var edge: Color = Color(lk["board"]).darkened(0.12)
			cv.draw_arc(CENTRE + Vector2(0, 5), row[0], a - half, a + half, 24, Color(0, 0, 0, 0.08), 90.0)
			cv.draw_arc(CENTRE, row[0], a - half, a + half, 24, lk["board"], 90.0)
			cv.draw_arc(CENTRE, row[0] - 43.0, a - half, a + half, 24, edge, 4.0)
			cv.draw_arc(CENTRE, row[0] + 43.0, a - half, a + half, 24, edge, 4.0)
			for s in [-1.0, 1.0]:
				var sc: Vector2 = CENTRE + Vector2.from_angle(a + s * (half - 9.0 / row[0])) * row[0]
				cv.draw_circle(sc, 5.0, edge)
		for clue in clues_out:
			cv.draw_circle(switch_pos(b, CLUE_ORDER.find(clue)) + Vector2(0, 4), SW_R, Color(0, 0, 0, 0.09))


## A horizontal stripe of the lawn from y0 to y1 (from the middle), cut off at the round edge.
func _band(y0: float, y1: float, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for j in 9:
		var yy := lerpf(y0, y1, j / 8.0)
		pts.append(CENTRE + Vector2(-sqrt(maxf(r * r - yy * yy, 0.0)), yy))
	for j in 9:
		var yy := lerpf(y1, y0, j / 8.0)
		pts.append(CENTRE + Vector2(sqrt(maxf(r * r - yy * yy, 0.0)), yy))
	cv.draw_colored_polygon(pts, col)


## Little flowers, tufts and leaves on the lawn, in places that are the same every time for this look.
func _paint_decor(lk: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + look * 31
	var kinds: Array = lk["decor"]
	var placed := 0
	for tries in 200:
		if placed >= 30:
			break
		var a := rng.randf() * TAU
		var r := rng.randf_range(175.0, 495.0)
		var p := CENTRE + Vector2.from_angle(a) * r
		if absf(r - RING_R) < 50.0 or p.distance_to(CENTRE + WishCloud.AT) < 130.0:
			continue
		var clear := true
		for b in board_angles.size():
			for j in CLUE_ORDER.size():
				if p.distance_to(_switch_place(b, j, CLUE_ORDER.size() - OUT_ROW)) < 58.0:
					clear = false
		for q in toy_spots:
			if p.distance_to(q) < 100.0:
				clear = false
		if not clear:
			continue
		placed += 1
		var kind: String = kinds[rng.randi() % kinds.size()]
		var s := rng.randf_range(0.8, 1.2)
		match kind:
			"daisy", "pink", "sun", "blue":
				var petal: Color = {"daisy": Color("fffaf2"), "pink": Color("f3a6b8"), "sun": Color("f7d46b"),
					"blue": Color("a9c8ee")}[kind]
				for i in 5:
					cv.draw_circle(p + Vector2.from_angle(i * TAU / 5.0) * 6.0 * s, 5.0 * s, petal)
				cv.draw_circle(p, 4.0 * s, Color("eeb050") if kind != "sun" else Color("c98f58"))
			"tuft":
				var g: Color = Color(lk["grass"]).darkened(0.18)
				for i in 3:
					cv.draw_line(p + Vector2((i - 1) * 5.0, 0) * s, p + Vector2((i - 1) * 8.0, -14.0 + absf(i - 1) * 3.0) * s, g, 3.0)
			"clover":
				for i in 3:
					cv.draw_circle(p + Vector2.from_angle(-PI / 2.0 + i * TAU / 3.0) * 5.0 * s, 5.0 * s, Color(lk["leaf"]).darkened(0.08))
			"reed":
				cv.draw_line(p, p + Vector2(0, -22) * s, Color("7fa86a"), 3.0)
				Items._ellipse(cv, p + Vector2(0, -24) * s, 3.5 * s, 8.0 * s, Color("a8835f"))
			"glow":
				cv.draw_circle(p, 12.0 * s, Color(1.0, 0.96, 0.7, 0.22))
				cv.draw_circle(p, 4.0 * s, Color("f7e08a"))
			"leaf":
				var col: Color = [Color("e9a15a"), Color("d9774f"), Color("e6c15a")][rng.randi() % 3]
				var rot := rng.randf() * TAU
				Items._ellipse(cv, p, 11.0 * s, 6.0 * s, col, rot)
				cv.draw_line(p - Vector2.from_angle(rot) * 9.0 * s, p + Vector2.from_angle(rot) * 9.0 * s, col.darkened(0.2), 1.5)


func _draw() -> void:
	make_early_pics()
	var plate: Color = GARDEN_LOOKS[look]["plate"]
	_draw_toys()
	for c in pond_bugs:   # a lily pad under each floating bug
		cv.draw_circle(c.position + Vector2(0, 6), 26.0, Color("7fb36e"))
		cv.draw_circle(c.position + Vector2(0, 6), 21.0, Color("8cc084"))
	for b in board_angles.size():
		for clue in clues_out:
			var p := switch_pos(b, CLUE_ORDER.find(clue))
			var on: bool = learner.on.get(clue, false)
			var w: float = switch_wobble.get(clue, 0.0)
			var pop: float = switch_pop.get(clue, 1.0)
			var s := (1.0 + 0.25 * sin(pop * PI)) * minf(1.0, pop * 3.0)
			var pic := _play_switch_pic(clue, on, plate)
			Stamp.draw(cv, pic[0], pic[1], _stamp_paint.bind(pic[2]), p, facing(p) + sin(w * 20.0) * 0.18 * minf(w, 1.0),
				Color.WHITE, Vector2.ONE * s)
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)
	for r in pond_ripples:
		var k: float = r[1] / 1.2
		cv.draw_arc(r[0], 10 + 46 * k, 0, TAU, 32, Color(1, 1, 1, 0.6 * (1.0 - k)), 3.0)
	_draw_wish_cloud()


func _draw_toys() -> void:
	for name in toys:
		if name == "glass":
			continue
		var t: Dictionary = toys[name]
		var k: float = t["in"]
		var s := (1.0 + 0.25 * sin(k * PI)) * minf(1.0, k * 3.0)
		var wob: float = t["wob"]
		var rot: float = t["rot"] + sin(wob * 18.0) * 0.08 * minf(wob, 1.0)
		if s <= 0.01:
			continue
		if name == "pond":
			Stamp.draw(cv, "play clues pond", Vector2(80, 80), _stamp_paint.bind(_paint_pond), t["pos"], rot, Color.WHITE,
				Vector2.ONE * s)
			var fly: Vector2 = t["pos"] + Vector2.from_angle(time * 0.25) * 30.0   # a lily flower drifting round
			Stamp.draw(cv, "play clues pond lily", Vector2(24, 24), _stamp_paint.bind(_paint_lily), fly, time * 0.25, Color.WHITE, Vector2.ONE * s)
		else:
			Stamp.draw(cv, "play clues house", Vector2(56, 66), _stamp_paint.bind(_paint_house), t["pos"], rot, Color.WHITE,
				Vector2.ONE * s)


func _draw_wish_cloud() -> void:
	var at := CENTRE + WishCloud.AT
	if play == "play" and cloud_pop < 0.0:
		stamp(_wish_key(wish), WishCloud.HALF, _paint_wish.bind(wish), at + Vector2(0, WishCloud.bob(time)))
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():
		Stamp.draw(cv, _wish_key(WISH_DOTS), WishCloud.HALF, _stamp_paint.bind(_paint_wish.bind(WISH_DOTS)), at, 0.0,
			Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])


## Over the bugs: the glass's close-up (the bug under it, big, and its clues round the glass) and the robot's sparks.
func _draw_over() -> void:
	if glass != null and glass_bug != null and is_instance_valid(glass_bug):
		var gp := glass.position
		var rot := glass.rotation
		over.draw_circle(gp, 47.0, Color("fffaf2"))
		var c: BugCard = glass_bug
		Stamp.draw(over, "card rest " + c._what(), c._rest_half(), c._paint_rest.bind(c.question), gp, rot)
		Stamp.draw(over, "play clues glass rim", Vector2(58, 58), func(ci): GlassCard.paint_rim(ci), gp, rot)
		var n := clues_out.size()
		for j in n:
			var clue: String = clues_out[j]
			var p := gp + Vector2(0, -BADGE_DIST).rotated(rot + (j - (n - 1) / 2.0) * BADGE_STEP)
			var state := _badge_state(clue, c.item)
			Stamp.draw(over, "play clues badge %s %s" % [clue, state], Vector2(24, 24),
				_stamp_paint.bind(_paint_badge.bind(clue, state)), p, rot)
			if clue == "colour":
				over.draw_circle(p, 11.0, c.item["colour"])
	for s in sparks:
		var k: float = clampf(s["t"] / 0.7, 0.0, 1.0)
		var from: Vector2 = s["from"]
		var to: Vector2 = s["to"]
		for j in 4:
			var kk := clampf(k - j * 0.06, 0.0, 1.0)
			var e := kk * kk * (3.0 - 2.0 * kk)
			var p := from.lerp(to, e) + (to - from).orthogonal().normalized() * sin(e * PI) * 40.0
			over.draw_circle(p, 10.0 - j * 2.0, Color(1.0, 0.92, 0.5, 0.9 - j * 0.2))


# ---------------------------------------------------------------- painters

func _paint_play_switch(clue: String, on: bool, plate: Color) -> void:
	cv.draw_circle(Vector2.ZERO, SW_R, plate)
	cv.draw_arc(Vector2.ZERO, SW_R - 3.0, 0, TAU, 40, Color("6fa866") if on else Color("cbb89f"), 6.0)
	var knob := Vector2(0, 11) if on else Vector2(0, 20)
	cv.draw_line(Vector2(0, 27), knob, Color("a9795a"), 5.0)
	cv.draw_circle(knob, 6.5, Color("6fa866") if on else Color("b8a58c"))
	_paint_icon(clue, Vector2(0, -9), 0.9, "on")
	if not on:
		cv.draw_circle(Vector2.ZERO, SW_R - 6.0, Color(plate, 0.3))


## A clue's badge for the glass: its picture on a cream disc, ringed green when the bug has it, faded when not.
func _paint_badge(clue: String, state: String) -> void:
	var has := state in ["on", "big", "small", "any"]
	cv.draw_circle(Vector2(0, 2), 22.0, Color(0, 0, 0, 0.1))
	cv.draw_circle(Vector2.ZERO, 22.0, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, 20.0, 0, TAU, 32, Color("6fa866") if has else Color("cbb89f"), 4.0)
	if clue != "colour":
		_paint_icon(clue, Vector2.ZERO, 0.75, state)
	if not has:
		cv.draw_circle(Vector2.ZERO, 17.0, Color(1, 0.98, 0.95, 0.55))


## A clue's picture round `c`, `s` times its size (the switches' pictures; size shows big, small or both).
func _paint_icon(clue: String, c: Vector2, s: float, state: String) -> void:
	var ink := Color("6b5a50")
	match clue:
		"colour":
			cv.draw_circle(c + Vector2(-12, 4) * s, 8.0 * s, Color("df5454"))
			cv.draw_circle(c + Vector2(12, 4) * s, 8.0 * s, Color("9cc9e8"))
			cv.draw_circle(c + Vector2(0, -8) * s, 8.0 * s, Color("f7d46b"))
		"spots":
			cv.draw_circle(c, 14.0 * s, Color("e8d8c0"))
			for q in [Vector2(-6, -5), Vector2(6, -4), Vector2(-4, 6), Vector2(7, 6)]:
				cv.draw_circle(c + q * s, 3.5 * s, ink)
		"stripes":
			cv.draw_circle(c, 14.0 * s, Color("f5c242"))
			for x in [-6.0, 5.0]:
				var h: float = sqrt(14.0 * 14.0 - x * x) - 2.0
				cv.draw_line(c + Vector2(x, -h) * s, c + Vector2(x, h) * s, ink, 5.0 * s)
		"wings":
			Items._ellipse(cv, c + Vector2(-8, -2) * s, 9.0 * s, 12.0 * s, Color("9cc9e8"), -0.5)
			Items._ellipse(cv, c + Vector2(8, -2) * s, 9.0 * s, 12.0 * s, Color("9cc9e8"), 0.5)
			cv.draw_line(c + Vector2(0, -10) * s, c + Vector2(0, 12) * s, ink, 4.0 * s)
		"legs":
			cv.draw_circle(c, 7.0 * s, ink)
			for sx in [-1.0, 1.0]:
				for yy in [-6.0, 0.0, 6.0]:
					cv.draw_line(c + Vector2(5 * sx, yy) * s, c + Vector2(15 * sx, yy + 4.0) * s, ink, 3.0 * s)
		"shell":
			cv.draw_circle(c, 14.0 * s, Color("e0a27a"))
			var spiral := PackedVector2Array()
			for i in 24:
				var k := i / 23.0
				spiral.append(c + Vector2.from_angle(-PI / 2 + k * TAU * 1.5) * (12.0 - 10.0 * k) * s)
			cv.draw_polyline(spiral, Color("b0764e"), 3.0 * s)
		"size":
			var small := Color("f6b48f") if state != "big" else Color("e3d6c6")
			var big := Color("f6b48f") if state != "small" else Color("e3d6c6")
			cv.draw_circle(c + Vector2(-9, 5) * s, 6.0 * s, small)
			cv.draw_circle(c + Vector2(6, -1) * s, 11.0 * s, big)
			cv.draw_line(c + Vector2(-16, 13) * s, c + Vector2(17, 13) * s, ink, 2.5 * s)


func _paint_pond() -> void:
	cv.draw_circle(Vector2(0, 5), 72.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, 72.0, Color("b9a07e"))   # a muddy bank
	cv.draw_circle(Vector2.ZERO, 64.0, Color("7fb0d6"))
	cv.draw_circle(Vector2(-4, -4), 56.0, Color("9cc9e8"))
	cv.draw_arc(Vector2(-14, -14), 34.0, PI * 1.05, PI * 1.45, 10, Color(1, 1, 1, 0.55), 5.0)
	for lp in [[Vector2(30, 22), 13.0], [Vector2(-34, 26), 10.0]]:
		cv.draw_circle(lp[0], lp[1], Color("8cc084"))
		cv.draw_colored_polygon(PackedVector2Array([lp[0], lp[0] + Vector2(lp[1], -3), lp[0] + Vector2(lp[1], 4)]),
			Color("9cc9e8"))
	for i in 3:   # reeds at the bank
		var x := -48.0 + i * 7.0
		cv.draw_line(Vector2(x, -44), Vector2(x - 4 + i * 4, -74), Color("7fa86a"), 3.5)
		Items._ellipse(cv, Vector2(x - 4 + i * 4, -72), 3.5, 9.0, Color("a8835f"))


func _paint_house() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-40, 0), Vector2(40, 0), Vector2(40, 62), Vector2(-40, 62)]), 8.0,
		Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-38, -8), Vector2(38, -8), Vector2(38, 56), Vector2(-38, 56)]), 6.0,
		Color("d9b07e"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-50, -6), Vector2(0, -60), Vector2(50, -6)]), Color("c9775a"))
	cv.draw_line(Vector2(-50, -6), Vector2(50, -6), Color("b0644a"), 5.0)
	for row in [[Vector2(-20, 10), Vector2(0, 10), Vector2(20, 10)], [Vector2(-20, 34), Vector2(0, 34), Vector2(20, 34)]]:
		for q in row:
			cv.draw_circle(q, 7.0, Color("8a6a4e"))
			cv.draw_circle(q, 4.0, Color("5e4636"))
	cv.draw_circle(Vector2(0, -26), 8.0, Color("5e4636"))   # the door in the roof
	cv.draw_line(Vector2(-30, 48), Vector2(30, 48), Color("c39a6a"), 3.0)


## A water lily on its pad, drifting round the pond.
func _paint_lily() -> void:
	cv.draw_circle(Vector2(0, 4), 15.0, Color("7fb36e"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(0, 4), Vector2(15, 0), Vector2(15, 8)]), Color("9cc9e8"))
	for i in 6:
		Items._ellipse(cv, Vector2.from_angle(i * TAU / 6.0) * 6.0, 6.0, 3.5, Color("f3b6c6"), i * TAU / 6.0)
	cv.draw_circle(Vector2.ZERO, 3.5, Color("f7d46b"))
