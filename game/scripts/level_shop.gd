extends BeltLevel
## World 2, level 1: "The fruit shop" (training data: the robot learns from the examples it sees).
## Pok Pok "Shops"-style pretend play, not sorting: the robot runs a fruit stall in the middle of the table. Fruit
## goes round on the turning shelf at the edge. Animal customers walk up on the left and right, each with a
## picture bubble of what they want.
##
## Teach: kids find what each customer wants on the shelf and hand it over (drag, or flick it to them). Some
##        customers want an apple (any apple), others a banana, grapes, a pear, ... A customer takes the right
##        fruit happily, and politely says no to the wrong one (it goes back on the shelf). The robot watches
##        every fruit that changes hands and remembers it as an apple or not an apple (its memory ring).
## Try:   once it has 3 of each, the shelf gets new fruit, and every customer wants an apple. Now the robot serves:
##        it takes the nearest fruit it thinks is an apple (a dashed line shows which memory reminded it), and
##        hands it over. A "no thanks" teaches it too, and kids can step in and hand the right apple. Done after
##        the robot serves 4 apples right.
## Done:  the results pop in, a short celebration, then the next level. No timers, no fail screens.
##
## Every run is different (fixed off): the customers are random animals, and each round makes a new stock for the
## shelf (make_stock): which apples and which other fruit come while kids teach, and which while the robot serves.
## A stock is played out first with the real Learner (stock_score) and made again until it plays fairly.
## Difficulty goes up hill through the world:
##   level 1: the other fruit is always clearly unlike an apple (EASY_GAP), and the robot serves fruit it wasn't
##            shown (a fair test it nearly always passes).
##   level 2: the fruit kids teach with looks more like apples (LIKE_GAP..EASY_GAP), so the robot that saw only 2
##            loses the race (plus a closer look-alike or two: cherry, mango, pear); the rematch serves the
##            look-alikes both robots were taught with, so both do well.
##   level 3: round 1 serves the fruit least like the kids' rule; round 2 the look-alikes for the rule.

## Customers are any pet or farm animal (Things.SETS, so new kinds there join in), except these, which don't make
## sense walking into a shop.
const NOT_CUSTOMERS: Array[String] = ["goldfish"]
const CUST_R := 58.0
const BUBBLE_R := 34.0
const BUBBLE_OUT := Vector2(0, -98)
## With 2 to 4 players each customer stands in front of a seat, facing that kid; their wish bubble sits beside them
## (towards the counter it would cover the robot's memory), on the side away from a helper robot.
const BUBBLE_SIDE := Vector2(96, -36)
const WALK_SECONDS := 1.2
const COME_BACK := 1.0        # seconds an empty spot waits for the next customer
const HAPPY_SECONDS := 1.1
const NO_SECONDS := 1.0
const TEACH_EACH := 3          # examples of each kind before the robot serves
const KEEP_EACH := 4           # the robot keeps at most this many of each while kids teach
const TRY_RIGHT := 4
const THINK_SECONDS := 1.1
const SERVE_GAP := 1.0
const GUESS_AFTER := 4.0       # seeing no apple this long, the robot takes its best guess anyway
const DONE_SECONDS := 5.0    # (was 10: the user asked for half the wait after a win)
## How unlike the nearest apple a fruit is (Learner distance, plain colours): level 1's other fruit is at least
## EASY_GAP away; level 2 teaches with fruit between LIKE_GAP and EASY_GAP, and its rematch adds fruit nearer still.
const EASY_GAP := 1.1
const LIKE_GAP := 0.45
const STOCK_TRIES := 30        # stocks made before falling back to any fruit (as with fixed on)
const SIM_TRIES := 8           # robots taught and tested for each stock

const TEXT := {
	"en": {"learned": "The robot learned from your examples!"},
	"ms": {"learned": "Robot belajar daripada contoh kamu!"},
	"zh": {"learned": "机器人从你的例子中学会了！"},
}

enum Phase { TEACH, TO_TRY, TRY, DONE }

var phase := Phase.TEACH
var learner := Learner.new()
var robot: Robot
var robots: Array[Robot] = []          # level 1 has one robot (robot, learner); level 2 has two
var learners: Array[Learner] = []
var customers: Array = [null, null]   # one per spot: {animal, want, state, t}
var empty_for := [0.0, 0.0]
## The customer spots (docs/PLAYERS-PLAN.md). 1 player: two spots, left and right, as always. 2 to 4 players: one
## spot in front of each seat (Players.seats, the level's own frame: seat 1 at the bottom), so each kid serves the
## customer in front of them; the shelf (the belt) stays shared. Set at the start of each round (_setup_spots).
var seated := false                    # true with 2+ players
var spot_n := 2
var spot_angles: Array[float] = [PI, 0.0]
var spot_rot: Array[float] = [0.0, 0.0]     # each customer drawn upright for its seat (0 with 1 player)
var bubble_side: Array[float] = [1.0, 1.0]
var crate_angles: Array[float] = []
var wish_i := 0
var try_pending := false
## 2 to 4 players (team play, the user, 24 Dec 2026): each kid's part of the teaching is serving the customer in front
## of them. The robot only goes on to serve once every customer spot has been served by the kids (part lights).
const PART_LIGHT_R := 355.0          # between the customers and the turning shelf
var part_in: Array[bool] = []
var serves: Array = []                 # per robot, its serve in progress: {card, spot, step, t, pred}, or {}
var serve_waits: Array = []
var right := 0
var wrong := 0                         # the robot's "no thanks" serves
var results: Array[String] = []        # "right" (the robot served it) or "fixed" (kids helped)
## true: any fruit can come, as before (the checks use this). false: each round has its own stock (make_stock).
var fixed := false
## Whose example (the user, 29 Dec 2026, from test shots: "go with seat colours, keep the words, build it"): the seat of
## the kid handing a fruit over, while the robot sees it (-1: the robot's own serve, or 1 player). See _hand.
var _hand_seat := -1
## "It looked like this one!": after a wrong serve, the fruit it got wrong (per robot), for the dashed line to the
## memory that fooled it while that memory glows (Robot.why); the words are said once a round (_why_said).
const WHY_KEY := "training.why"
var _why_cards: Array = []
var _why_said := false
## The robot's first go (level 1 only, as play starts): before it is taught anything it has a go at an apple customer
## and gets it wrong (its memory is empty: it can only guess). When it serves, that customer comes back first, and it
## gets it right; the win's thought shows both (_talk_thought). Off in headless runs, so the checks play as before
## (a check turns it on). {step: wait, think, hand, no, done; t; card; spot; kind; animal; back; right}
static var first_go_on := DisplayServer.get_name() != "headless"
const FIRST_GO_PAUSE := 0.6     # seconds after the robot's question before it has its go
var first_go := {"step": "done"}
var _last_right := {}           # the last fruit the robot served right (the win's thought, if its customer never came back)
## This round's shelf: {teach_yes, teach_no, try_yes, try_no} (kinds), or empty for any fruit.
var stock := {}


func _ready() -> void:
	super()
	show_baskets = false
	_make_shop_layers()
	_make_robots()
	robot = robots[0]
	learner = learners[0]
	restart()
	if Players.count >= 2:
		add_child(SeatMarks.new())   # each kid's colour at their edge, to match the dots on their memories


## Level 1: one robot in the middle. Level 2 overrides this with two.
func _make_robots() -> void:
	_add_robot(CENTRE, learner)
	robots[0].look_at_pos = CENTRE + Vector2(0, 200)


func _add_robot(at: Vector2, l: Learner) -> void:
	var r := Robot.new()
	r.position = at
	r.learner = l
	add_child(r)
	robots.append(r)
	learners.append(l)
	serves.append({})
	serve_waits.append(0.0)


func restart() -> void:
	_cancel_serve()
	learner.clear()
	results.clear()
	right = 0
	wrong = 0
	wish_i = 0
	phase = Phase.TEACH
	phase_time = 0.0
	try_pending = false
	_setup_spots()
	reset_parts()
	robot.highlight = -1
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	stock = {} if fixed else make_stock()
	_reset_belt()
	_why_cards.clear()
	for r in robots:
		_why_cards.append(null)
		r.why = null
	_why_said = false
	_last_right = {}
	first_go = {"step": "wait", "t": 0.0} if _first_go_level() else {"step": "done"}
	talk_pictures(_talk_key(), _talk_names(), _talk_later())
	_early_seat_pics()
	talk_goal(_talk_key())


## Pictures shown during play for whose example and "It looked like this one!", made as the level opens: the seat
## dots (2 to 4 players), the glowing ring and the words.
func _early_seat_pics() -> void:
	var pics := []
	if seated:
		for i in Players.count:
			var seat := i
			pics.append([Robot.seat_dot_key(seat), Vector2.ONE * (Robot.SEAT_DOT_R + 3.0),
				func(): Robot.paint_seat_dot(cv, seat)])
	pics.append([Robot.WHY_RING_KEY, Vector2.ONE * (Robot.WHY_RING_R + 4.0), func(): Robot.paint_why_ring(cv)])
	if RobotTalk.on and not _why_said:
		for pic in talk.pictures([TalkLines.text(WHY_KEY, "say", lang)]):
			var paint: Callable = pic[2]
			pics.append([pic[0], pic[1], func(): paint.call(cv)])
	early_pics(pics)


## This level's key for the robot's lines (TalkLines; the levels built on this one have their own).
func _talk_key() -> String:
	return "training.1"


## The robot's thought bubble when the level is won: its first go (wrong, crossed) and now (right, ticked), after its
## first go; else the apples it was shown, over the fruit that weren't apples.
func _talk_thought() -> Callable:
	if first_go.has("kind") and (first_go.has("right") or not _last_right.is_empty()):
		return before_after(Items.plain(first_go["kind"]), first_go.get("right", _last_right))
	var yes := []
	var no := []
	for e in learner.examples:
		(yes if e["label"] else no).append(e["item"])
	return talk_rows([yes, no], [Color("8cc084"), Color("e27d8c")])


## A thought picture of "before and after": the thing it first picked (crossed), an arrow, and now (ticked).
static func before_after(before: Dictionary, after: Dictionary) -> Callable:
	var was := Items.look(before)
	var now := Items.look(after)
	return func(ci: CanvasItem, at: Vector2, r: float):
		var l := at + Vector2(-r * 0.5, -r * 0.05)
		var rr := at + Vector2(r * 0.5, -r * 0.05)
		Items.stamp(ci, was, l, r * 0.3)
		Items.stamp(ci, now, rr, r * 0.3)
		var brown := Color("c79a6b")
		ci.draw_line(at + Vector2(-r * 0.12, -r * 0.05), at + Vector2(r * 0.1, -r * 0.05), brown, 5.0)
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(r * 0.2, -r * 0.05), at + Vector2(r * 0.08, -r * 0.17),
			at + Vector2(r * 0.08, r * 0.07)]), brown)
		var y := at.y + r * 0.45
		var red := Color("e27d8c")
		ci.draw_line(Vector2(l.x - 11, y - 11), Vector2(l.x + 11, y + 11), red, 6.0)
		ci.draw_line(Vector2(l.x + 11, y - 11), Vector2(l.x - 11, y + 11), red, 6.0)
		ci.draw_polyline(PackedVector2Array([Vector2(rr.x - 13, y), Vector2(rr.x - 3, y + 10), Vector2(rr.x + 14, y - 11)]),
			Color("6fa866"), 6.0)


## A thought picture of rows of things (up to 4 a row), each row after a little dot in its colour (`marks`).
func talk_rows(rows: Array, marks: Array) -> Callable:
	var shown := []
	for row in rows:
		shown.append((row as Array).slice(0, 4))
	return func(ci: CanvasItem, at: Vector2, r: float):
		for j in shown.size():
			var y := at.y + (j - (shown.size() - 1) / 2.0) * r * 0.72
			if j < marks.size():
				ci.draw_circle(Vector2(at.x - r * 1.0, y), r * 0.09, marks[j])
			for i in shown[j].size():
				Items.stamp(ci, shown[j][i], Vector2(at.x - r * 0.62 + i * r * 0.5, y), r * 0.23)


# ---------------------------------------------------------------- the stock (a new shelf every run)

## Level 1's stock: 3 of the 5 apples and 4 other fruit to teach with, then 4 more other fruit the robot hasn't
## seen while it serves, all clearly unlike apples. Made again until a robot taught from it serves well.
func make_stock() -> Dictionary:
	var apples := Items.kinds(true)
	var far: Array[String] = []
	for k in Items.kinds(false):
		if apple_gap(k) >= EASY_GAP:
			far.append(k)
	for attempt in STOCK_TRIES:
		apples.shuffle()
		far.shuffle()
		var s := {"teach_yes": apples.slice(0, 3), "teach_no": far.slice(0, 4), "try_yes": apples.duplicate(),
			"try_no": far.slice(4, 8)}
		if _wish_kinds(s["teach_no"]).size() < 2:
			continue
		var sc := stock_score(s, TEACH_EACH, TEACH_EACH)
		if sc.x >= 0.8 and sc.y >= 0.9:
			return s
	return {}


## The kinds in a stock's list, as Array[String] (stock lists are plain arrays).
static func _typed(a: Array) -> Array[String]:
	var out: Array[String] = []
	out.assign(a)
	return out


## The other fruit customers may ask for (not the ball: it's a toy).
static func _wish_kinds(a: Array) -> Array[String]:
	var out := _typed(a)
	out.erase("ball")
	return out


## How unlike the nearest of `yes` a kind is (Learner distance between plain colours and sizes, weights `w`).
static func apple_gap(kind: String, yes: Array = Items.kinds(true), w: Array = Learner.WEIGHTS) -> float:
	var f := Items.features(Items.KINDS[kind].merged({"kind": kind}))
	var d := INF
	for y: String in yes:
		if y != kind:
			d = minf(d, Learner.distance(f, Items.features(Items.KINDS[y].merged({"kind": y})), w))
	return d


## Plays a stock out SIM_TRIES times: a robot shown `n_yes` and `n_no` random fruit from the teach lists is tested
## on every kind in the try lists (`try_no_key`). Returns (share of yes fruit it takes as yes, share of the others it
## takes as no). `clues`: the robot works out which clues matter (level 3).
func stock_score(s: Dictionary, n_yes: int, n_no: int, try_no_key := "try_no", clues := false) -> Vector2:
	var yes_ok := 0
	var yes_n := 0
	var no_ok := 0
	var no_n := 0
	var ty: Array = s["teach_yes"]
	var tn: Array = s["teach_no"]
	for t in SIM_TRIES:
		var l := Learner.new()
		l.learn_clues = clues
		for i in n_yes:
			l.add(Items.make(ty[randi() % ty.size()]), true)
		for i in n_no:
			l.add(Items.make(tn[randi() % tn.size()]), false)
		for k: String in s["try_yes"]:
			yes_n += 1
			if l.predict(Items.make(k))["label"]:
				yes_ok += 1
		for k: String in s[try_no_key]:
			no_n += 1
			if not l.predict(Items.make(k))["label"]:
				no_ok += 1
	return Vector2(float(yes_ok) / maxi(yes_n, 1), float(no_ok) / maxi(no_n, 1))


## The kinds the shelf deals now (the teach lists while kids teach, the try lists while the robot serves), or
## empty for any fruit.
func _shelf_kinds(want_yes: bool) -> Array[String]:
	var key := ("try_" if phase == Phase.TRY else "teach_") + ("yes" if want_yes else "no")
	return _typed(stock.get(key, []))


# ---------------------------------------------------------------- customers

func spot_pos(b: int) -> Vector2:
	if not seated:
		return basket_pos(b == 0)
	return CENTRE + Vector2.from_angle(spot_angles[b]) * BASKET_OFFSET


## Where a fruit handed to customer `b` lands (just in front of them).
func hand_pos(b: int) -> Vector2:
	return spot_pos(b) + Vector2(0, 14).rotated(spot_rot[b])


## The customer spots for this round, from Players (see `seated`), and the crates' places.
func _setup_spots() -> void:
	seated = Players.count >= 2
	if seated:
		spot_n = Players.count
		spot_angles.clear()
		for i in spot_n:
			spot_angles.append(Players.seats[i] + _spot_shift(i))
		spot_rot.clear()
		for i in spot_n:
			spot_rot.append(Players.facing(i))
	else:
		spot_n = 2
		spot_angles.assign([PI, 0.0])
		spot_rot.assign([0.0, 0.0])
	customers = []
	basket_open = []
	basket_hover = []
	for i in spot_n:
		customers.append(null)
		basket_open.append(0.0)
		basket_hover.append(0.0)
	_reset_empty_for()
	# Crates of greens: the four corners, or with 3 players the gaps between the seats; never under a helper robot
	# or crowding a customer's doormat.
	crate_angles.clear()
	var at: Array[float] = []
	for k in 4:
		at.append(PI / 4.0 + k * PI / 2.0)
	if seated and spot_n == 3:
		at.clear()
		for i in 3:
			at.append(spot_angles[i] + PI / 3.0)
	for a in at:
		var clear := true
		for r in robots:
			if r.position.distance_to(CENTRE) > 1.0 and absf(angle_difference(a, (r.position - CENTRE).angle())) < 0.35:
				clear = false
		for b in spot_n:
			if (CENTRE + Vector2.from_angle(a) * CRATE_R).distance_to(spot_pos(b)) < 150.0:
				clear = false
		if clear:
			crate_angles.append(a)
	bubble_side.clear()
	for b in spot_n:
		bubble_side.append(_pick_bubble_side(b))


## How far customer spot `b` stands to one side of its seat (radians; it stays upright for its seat). Level 1: none.
func _spot_shift(_b: int) -> float:
	return 0.0


## The first customers come one after another, not all at once.
func _reset_empty_for() -> void:
	empty_for = []
	for i in spot_n:
		empty_for.append(COME_BACK - 0.3 * (1.0 - float(i) / (spot_n - 1)))


## Where a seated customer's wish bubble goes: beside them (side 1 or -1), or above them as with 1 player (side 0),
## whichever is first to have room (helper robots and their memory, the counter, crates, the customers, the bubbles
## already placed). 1 player: above, as always.
func _pick_bubble_side(b: int) -> float:
	if not seated:
		return 1.0
	var keep_clear := []   # [centre, radius]
	for r in robots:
		if r.position.distance_to(CENTRE) < 1.0:
			keep_clear.append([CENTRE, COUNTER_R + 14.0])
			continue
		for label in [true, false]:   # a helper's memory (it holds up to 4 a side)
			for rank in 4:
				keep_clear.append([r.transform * r._slot_pos(label, rank, 4), 26.0])
		keep_clear.append([r.position, 108.0])
	for a in crate_angles:
		keep_clear.append([CENTRE + Vector2.from_angle(a) * CRATE_R, 46.0])
	for k in spot_n:
		if k != b:
			keep_clear.append([spot_pos(k), CUST_R + 8.0])
	for k in bubble_side.size():
		keep_clear.append([_bubble_at(k, bubble_side[k]), BUBBLE_R])
	var best := 1.0
	var best_room := -INF
	for side: float in [1.0, -1.0, 0.0]:
		var w := _bubble_at(b, side)
		var room := INF
		for kc in keep_clear:
			room = minf(room, w.distance_to(kc[0]) - kc[1] - BUBBLE_R)
		if room >= 6.0:
			return side
		if room > best_room:
			best_room = room
			best = side
	return best


## Customer `b`'s bubble in its own frame, on `side` (0: above).
func _bubble_local(side: float) -> Vector2:
	return BUBBLE_OUT if side == 0.0 else Vector2(side * BUBBLE_SIDE.x, BUBBLE_SIDE.y)


## Where customer `b`'s bubble would be on the table, on `side`.
func _bubble_at(b: int, side: float) -> Vector2:
	return spot_pos(b) + _bubble_local(side).rotated(spot_rot[b])


## Customer `b`'s wish bubble, in the customer's own (upright) frame.
func bubble_out(b: int) -> Vector2:
	return _bubble_local(bubble_side[b]) if seated else BUBBLE_OUT


func customer_pos(b: int) -> Vector2:
	var cu: Dictionary = customers[b]
	var at := spot_pos(b)
	var outside := CENTRE + (at - CENTRE).normalized() * (TABLE_R + 70.0)
	match cu["state"]:
		"walk":
			return outside.lerp(at, ease(clampf(cu["t"] / WALK_SECONDS, 0.0, 1.0), -2.0))
		"leave":
			return at.lerp(outside, ease(clampf(cu["t"] / WALK_SECONDS, 0.0, 1.0), -2.0))
	return at


## Does a customer who wants `want` take this fruit? `want` is "apple" (any apple) or one kind.
func wants(item: Dictionary, want: String) -> bool:
	return item["apple"] if want == "apple" else item["kind"] == want


## What the next customer wants. While kids teach, apples and other fruit take turns; when the robot serves,
## everyone wants an apple.
func _next_wish() -> String:
	if phase != Phase.TEACH:
		return "apple"
	wish_i += 1
	if wish_i % 2 == 1:
		return "apple"
	var others: Array[String] = _other_kinds()
	others.shuffle()
	for c in belt:
		if c.item["kind"] in others:
			return c.item["kind"]
	return others[0]


## The kinds an "apple" customer takes, and the kinds other customers ask for. Level 3 changes "apple" to the
## kids' rule (red, round, has a leaf).
func _yes_kinds() -> Array[String]:
	var s := _shelf_kinds(true)
	return s if not s.is_empty() else Items.kinds(true)


func _other_kinds() -> Array[String]:
	var s := _wish_kinds(_shelf_kinds(false))
	return s if not s.is_empty() else _wish_kinds(Items.kinds(false))


func _customers_open() -> bool:
	return phase in [Phase.TEACH, Phase.TRY]


## The animals that can come into the shop.
static func animals() -> Array[String]:
	var out: Array[String] = []
	for s in ["pets", "farm"]:
		for k: String in Things.SETS[s]:
			if not k in NOT_CUSTOMERS:
				out.append(k)
	return out


func _new_customer(b: int) -> void:
	var pool := animals()
	for k in spot_n:   # nobody twice at once
		if k != b and customers[k] != null:
			pool.erase(customers[k]["animal"])
	var want := _next_wish()
	customers[b] = {"animal": pool[randi() % pool.size()], "want": want, "state": "walk", "t": 0.0, "refused": []}
	if phase == Phase.TRY and first_go.has("animal") and not first_go.has("back") and first_go["animal"] in pool:
		customers[b]["animal"] = first_go["animal"]   # the robot's first go: the same customer, now it has learned
		customers[b]["back"] = true
		first_go["back"] = true
	_make_sure_on_belt(want)


## The shelf always has something the customer wants (so nobody waits for fruit that never comes). With 3 or 4
## customers at once, one for each who wants it.
func _make_sure_on_belt(want: String) -> void:
	var need := 1
	if spot_n > 2:
		need = 0
		for cu in customers:
			if cu != null and cu["want"] == want and not cu["state"] in ["happy", "leave"]:
				need += 1
	var have := 0
	for c in belt:
		if wants(c.item, want):
			have += 1
	while have < need:
		var kinds: Array[String] = [want]
		if want == "apple":
			kinds = _yes_kinds()
		var c := _new_card(Items.make(kinds[randi() % kinds.size()]), CENTRE + Vector2.from_angle(_belt_gap()) * BELT_R)
		c.belt_angle = (c.position - CENTRE).angle()
		c.scale = Vector2.ONE * 0.1
		belt.append(c)
		have += 1


func _step_customers(delta: float) -> void:
	for b in spot_n:
		var cu = customers[b]
		if cu == null:
			empty_for[b] += delta
			if empty_for[b] >= COME_BACK and _customers_open():
				_new_customer(b)
			continue
		cu["t"] += delta
		match cu["state"]:
			"walk":
				if cu["t"] >= WALK_SECONDS:
					cu["state"] = "wait"
					cu["t"] = 0.0
			"no":
				if cu["t"] >= NO_SECONDS:
					cu["state"] = "wait"
					cu["t"] = 0.0
			"happy":
				if cu["t"] >= HAPPY_SECONDS:
					cu["state"] = "leave"
					cu["t"] = 0.0
			"leave":
				if cu["t"] >= WALK_SECONDS:
					customers[b] = null
					empty_for[b] = 0.0
	if spot_n > 2 and _customers_open():   # 3 or 4 at once: keep each one's fruit coming
		for b in spot_n:
			if is_waiting(b):
				_make_sure_on_belt(customers[b]["want"])


func is_waiting(b: int) -> bool:
	return customers[b] != null and customers[b]["state"] in ["wait", "no"]


# ---------------------------------------------------------------- hooks

## The customers stand where the baskets would be: a fruit let go over one is handed to them.
func basket_at(p: Vector2) -> int:
	for b in spot_n:
		if is_waiting(b) and p.distance_to(spot_pos(b)) <= CUST_R * 1.6:
			return b
	return -1


## A quick flick towards a customer hands it over too (BeltLevel's, for any number of spots).
func _flick_target(p: Vector2, vel: Vector2) -> int:
	if vel.length() < FLICK_SPEED:
		return -1
	var dir := vel.normalized()
	var best := -1
	var best_along := FLICK_REACH
	for b in spot_n:
		var to := spot_pos(b) - p
		var along := to.dot(dir)
		if along <= 0.0 or along > best_along:
			continue
		if absf(to.cross(dir)) <= BASKET_R * 1.4:
			best_along = along
			best = b
	return best


## While a fruit is held every customer spot opens up, and the one under it a bit more (BeltLevel's, for any number
## of spots).
func _update_basket_hints(delta: float) -> void:
	var holding := false
	var over := []
	for i in spot_n:
		over.append(false)
	for t in touches.values():
		var c: Card = t["card"]
		if c == null or not is_instance_valid(c):
			continue
		holding = true
		var b := basket_at(t["pos"])
		if b >= 0 and b < spot_n:
			over[b] = true
	for i in mini(spot_n, basket_open.size()):
		basket_open[i] = move_toward(basket_open[i], 1.0 if holding else 0.0, delta * 4.0)
		basket_hover[i] = move_toward(basket_hover[i], 1.0 if over[i] else 0.0, delta * 8.0)


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if phase in [Phase.TEACH, Phase.TRY]:
		for c in belt:
			if c.state == "belt":
				out.append(c)
	return out


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) > Robot.BODY_R + 10:
		return false
	robot.set_mood("giggle", 0.6)
	if phase == Phase.DONE and phase_time > 2.0:
		_done()
	return true


func _has_progress() -> bool:
	return phase != Phase.TEACH or learner.examples.size() > 0


## The tutorial hand: world 2's first level only (levels 2 and 3 extend this script, and get none), while kids
## teach. Not while the robot serves: then it's the robot's turn.
func _tutorial_on() -> bool:
	return _hand_ready() and (get_script() as Script).resource_path.get_file() == "level_shop.gd"


func _hand_ready() -> bool:
	return phase == Phase.TEACH and first_go["step"] == "done"


## Which level (BeltLevel: the guided round's words; only world 2's first level has a guided round, _tutorial_on).
func _demo_level() -> Variant:
	return 0


## The guided round (BeltLevel.GUIDE_QUIET) shows serving the first customer at once; after that the kids read what
## each customer wants themselves, with a hint after 10 s.
func _guide_taught() -> bool:
	return learner.examples.size() > 0


## What to do next: hand a waiting customer the fruit they want, from the shelf. With 2 to 4 kids, a customer at a
## seat whose part isn't in yet first (that kid is the one the robot waits for).
func _tutorial_move() -> Dictionary:
	var order: Array = range(spot_n)
	order.sort_custom(func(x, y): return _spot_needs(x) and not _spot_needs(y))
	for b in order:
		if not is_waiting(b):
			continue
		for c in belt:
			if c.state == "belt" and wants(c.item, customers[b]["want"]):
				return {"from": c.position, "to": spot_pos(b), "card": c}
	return {}


func _spot_needs(b: int) -> bool:
	return b < part_in.size() and not part_in[b]


func _drop(c: Card, b: int) -> void:
	if b < 0 or not is_waiting(b):
		_back_on_belt(c)
		return
	belt.erase(c)
	_fly(c, hand_pos(b), func(): _hand(c, b, false))


func _back_on_belt(c: Card) -> void:
	c.tweened = false
	c.state = "belt"
	c.target_scale = 1.0
	c.belt_angle = (c.position - CENTRE).angle()
	if not c in belt:
		belt.append(c)


## A fruit reaches customer `b` (from a kid, or from robot `r` when `by_robot`).
func _hand(c: Card, b: int, by_robot: bool, r := 0) -> void:
	if not is_instance_valid(c):
		return
	var cu = customers[b]
	if cu == null:
		_back_on_belt(c)
		return
	var item: Dictionary = c.item
	var ok := wants(item, cu["want"])
	var first_try: bool = cu["refused"].is_empty()
	_hand_seat = b if seated and not by_robot else -1   # each customer stands at its own kid's seat
	_robot_sees(item, by_robot, r)
	_hand_seat = -1
	if by_robot:
		_robot_served(r, ok, first_try)
	if ok and not by_robot and phase == Phase.TEACH and b < part_in.size():
		part_in[b] = true   # this kid's part is in
	if ok:
		cu["state"] = "happy"
		cu["t"] = 0.0
		goal_reached()   # a customer served: the tutorial hand waits again
		c.tweened = true
		var tw := create_tween()
		tw.tween_property(c, "scale", Vector2.ZERO, 0.35).set_delay(0.25)
		tw.tween_callback(c.queue_free)
		if phase == Phase.TRY and cu["want"] == "apple":
			results.append("right" if by_robot else "fixed")
		if by_robot:
			right += 1
			robots[r].set_mood("happy", 0.9)
			if phase == Phase.TRY and cu["want"] == "apple":
				_last_right = item
				if cu.get("back", false) and not first_go.has("right"):
					first_go["right"] = item
	else:
		cu["state"] = "no"
		cu["t"] = 0.0
		cu["refused"].append(item["kind"])
		c.wobble = 0.5
		_back_on_belt(c)
		if by_robot:
			wrong += 1
			robots[r].set_mood("oops", 1.0)
			_show_why(r, c)
	if by_robot:
		serves[r] = {}
		serve_waits[r] = 0.0


## Robot `r` served a customer: right or not, and on its first try for that customer or not (level 2 counts stars).
func _robot_served(_r: int, _ok: bool, _first_try: bool) -> void:
	pass


## The robot watches every fruit that changes hands, and remembers whether it was an apple.
func _robot_sees(item: Dictionary, by_robot: bool, _r := 0) -> void:
	var label: bool = item["apple"]
	if phase == Phase.TEACH:
		if learner.count(label) >= KEEP_EACH:
			return
		learner.add(item, label, _hand_seat)
		robot.look_at_pos = robot.position + robot.memory_pos(learner.examples.size() - 1)
		robot.set_mood("happy", 0.5)
		if learner.count(true) >= TEACH_EACH and learner.count(false) >= TEACH_EACH:
			try_pending = true
	elif by_robot or not label or learner.predict(item)["label"] != label:
		# Serving: a "no thanks", or an apple the robot wouldn't have picked, teaches it something new.
		learner.forget_wrong(item["kind"], label)
		learner.add(item, label, _hand_seat)


## Robot `r` got fruit `c` wrong: the memory that fooled it glows, with a dashed line from the fruit, and (once a
## round) it says "It looked like this one!". It really chose by that memory (the most alike one: Learner.predict).
func _show_why(r: int, c: Card) -> void:
	var ex = serves[r].get("ex")
	if ex == null or not learners[r].examples.any(func(e): return is_same(e, ex)):
		return
	robots[r].why = ex
	robots[r].why_left = Robot.WHY_SECONDS
	_why_cards[r] = c
	if not _why_said:
		_why_said = true
		talk.say(TalkLines.text(WHY_KEY, "say", lang))


## Where robot `r`'s memory `ex` is drawn (level coordinates), or INF if it no longer remembers it.
func _memory_spot(r: int, ex: Variant) -> Vector2:
	var ex_list: Array = learners[r].examples
	for i in ex_list.size():
		if is_same(ex_list[i], ex):
			return robots[r].position + robots[r].memory_pos(i)
	return Vector2.INF


## World 2's first level has the robot's first go (see first_go); levels 2 and 3 extend this script and don't.
func _first_go_level() -> bool:
	return first_go_on and (get_script() as Script).resource_path.get_file() == "level_shop.gd"


## The robot's first go: after its question, it picks a fruit that isn't an apple for an apple customer (it knows
## nothing yet, so it guesses), thinks a moment with a "?", hands it over, and the customer says no. Kids teaching
## first, or serving that customer meanwhile, simply skip it.
func _step_first_go(delta: float) -> void:
	var step: String = first_go["step"]
	if step == "done":
		return
	first_go["t"] += delta
	match step:
		"wait":
			if not learner.examples.is_empty():
				first_go = {"step": "done"}
				return
			if talk.reading():
				first_go["t"] = 0.0
				return
			if first_go["t"] < FIRST_GO_PAUSE:
				return
			for b in spot_n:
				var cu = customers[b]
				if cu == null or cu["state"] != "wait" or cu["want"] != "apple":
					continue
				var pick: Card = null
				for c in belt:
					if c.state == "belt" and not wants(c.item, "apple") and (pick == null or
							c.position.distance_to(spot_pos(b)) < pick.position.distance_to(spot_pos(b))):
						pick = c
				if pick == null:
					return
				pick.state = "picked"
				pick.target_scale = 1.15
				pick.glow = THINK_SECONDS
				pick.question = true
				robot.look_at_pos = pick.position
				robot.set_mood("think", THINK_SECONDS)
				first_go = {"step": "think", "t": 0.0, "card": pick, "spot": b, "kind": pick.item["kind"],
					"animal": cu["animal"]}
				return
		"think":
			var c: Card = first_go["card"]
			var b: int = first_go["spot"]
			if not is_instance_valid(c):
				first_go = {"step": "done"}
				return
			if not is_waiting(b):   # a kid served that customer meanwhile
				c.question = false
				_back_on_belt(c)
				first_go = {"step": "done"}
				return
			if first_go["t"] >= THINK_SECONDS:
				c.question = false
				belt.erase(c)
				robot.look_at_pos = spot_pos(b)
				first_go["step"] = "hand"
				_fly(c, hand_pos(b), _first_go_hand.bind(c, b))
		"no":
			if first_go["t"] >= NO_SECONDS:
				first_go["step"] = "done"


## The robot's first go reaches the customer: a polite no. It is only a guess, so it teaches the robot nothing (the
## kids' examples do that), and it doesn't count as a wrong serve.
func _first_go_hand(c: Card, b: int) -> void:
	if not is_instance_valid(c):
		first_go["step"] = "done"
		return
	var cu = customers[b]
	if cu != null and is_waiting(b):
		cu["state"] = "no"
		cu["t"] = 0.0
		robot.set_mood("oops", 1.0)
	c.wobble = 0.5
	_back_on_belt(c)
	first_go["step"] = "no"
	first_go["t"] = 0.0


# ---------------------------------------------------------------- play

func _step(delta: float) -> void:
	_step_customers(delta)
	match phase:
		Phase.TEACH:
			_step_first_go(delta)
			_move_belt(delta, true)
			var a := learner.count(true)
			var n := learner.count(false)
			robot.want_pulse = [a < TEACH_EACH and n >= TEACH_EACH, n < TEACH_EACH and a >= TEACH_EACH]
			if try_pending and all_parts_in() and not _any_held() and not _busy_customers():
				_start_try()
		Phase.TO_TRY:
			if phase_time > 1.3:
				phase = Phase.TRY
				phase_time = 0.0
				_reset_belt()
		Phase.TRY:
			_move_belt(delta, true)
			_step_serve(delta)
			if right >= TRY_RIGHT and serves[0].is_empty():
				_finish()
		Phase.DONE:
			_move_belt(delta, false)
			if phase_time > DONE_SECONDS:
				_done()


## A new stretch of teaching: every kid's part light goes out (only with 2 to 4 players).
func reset_parts() -> void:
	part_in.clear()
	if seated:
		for b in spot_n:
			part_in.append(false)


## Every kid's customer has been served while teaching (always true with 1 player).
func all_parts_in() -> bool:
	return part_in.all(func(x): return x)


func _busy_customers() -> bool:
	for cu in customers:
		if cu != null and cu["state"] in ["happy", "no"]:
			return true
	return false


func _start_try() -> void:
	try_pending = false
	robot.want_pulse = [false, false]
	phase = Phase.TO_TRY
	phase_time = 0.0
	_clear_belt()
	robot.set_mood("dance", 1.2)
	# The customers waiting for other fruit go home; apple customers come next.
	for b in spot_n:
		if customers[b] != null and customers[b]["want"] != "apple":
			customers[b]["state"] = "leave"
			customers[b]["t"] = 0.0


## The shelf deals from this round's stock (any fruit with fixed on). While the robot serves, it mostly gets kinds
## the kids didn't teach (a fair test of what it learned).
func _pick_kind(want_apple: bool, kinds_on_belt: Array) -> String:
	var pool := _shelf_kinds(want_apple)
	if pool.is_empty():
		if phase != Phase.TRY:
			return super(want_apple, kinds_on_belt)
		pool = Items.kinds(want_apple)
	pool.shuffle()
	if phase != Phase.TRY:
		pool.sort_custom(func(x, y): return int(x in kinds_on_belt) < int(y in kinds_on_belt))
		return pool[0]
	var taught := {}
	for e in learner.examples:
		taught[e["item"]["kind"]] = true
	pool.sort_custom(func(x, y): return int(taught.has(x) or x in kinds_on_belt) < int(taught.has(y) or y in kinds_on_belt))
	return pool[0]


## The robots that serve right now (level 1: the one robot, once it is its turn).
func serving_robots() -> Array[int]:
	var out: Array[int] = [0]
	return out


## Which waiting customer robot `r` serves next (-1 for none): level 1, any apple customer nobody is serving yet.
func _spot_for(r: int) -> int:
	for b in spot_n:   # the robot's first-go customer, back again, first (see first_go): it waits while they walk up
		var cu = customers[b]
		if cu == null or not cu.get("back", false) or first_go.has("right"):
			continue
		if cu["state"] == "walk":
			return -1
		if cu["state"] == "wait" and cu["want"] == "apple" and not serves.any(func(sv): return sv.get("spot", -1) == b):
			return b
	for b in spot_n:
		var cu = customers[b]
		if cu == null or cu["state"] != "wait" or cu["want"] != "apple":
			continue
		var taken := false
		for k in serves.size():
			if k != r and serves[k].get("spot", -1) == b:
				taken = true
		if not taken:
			return b
	return -1


func _step_serve(delta: float) -> void:
	for r in serving_robots():
		_step_robot_serve(r, delta)


func _step_robot_serve(r: int, delta: float) -> void:
	var sv: Dictionary = serves[r]
	if sv.is_empty():
		serve_waits[r] += delta
		if serve_waits[r] < SERVE_GAP:
			return
		var b := _spot_for(r)
		if b >= 0:
			_choose(b, r)
		return
	sv["t"] += delta
	var c: Card = sv["card"]
	if not is_instance_valid(c) or customers[sv["spot"]] == null:
		_cancel_serve(r)
		return
	if sv["step"] == "think" and sv["t"] >= THINK_SECONDS:
		robots[r].highlight = -1
		sv["step"] = "hand"
		belt.erase(c)
		robots[r].look_at_pos = spot_pos(sv["spot"])
		var spot: int = sv["spot"]
		_fly(c, hand_pos(spot), func(): _hand(c, spot, true, r))


## Robot `r` takes the nearest fruit to customer `b` that it thinks is an apple (like a busy shopkeeper), so a
## fruit it has never seen that looks like one of its apples can fool it. It doesn't offer a fruit that customer
## already said no to. If it sees no apple for a while, it takes its best guess.
func _choose(b: int, r := 0) -> void:
	var l: Learner = learners[r]
	var refused: Array = customers[b]["refused"]
	var best: Card = null
	var best_score := INF
	var best_pred := {}
	for c in belt:
		if c.state != "belt" or c.item["kind"] in refused:
			continue
		var pred := l.predict(c.item)
		var score: float = c.position.distance_to(spot_pos(b))
		if not pred["label"]:
			if serve_waits[r] < GUESS_AFTER:
				continue
			score = 10000.0 + _apple_distance(c.item, l)   # best guess: the fruit most like one of its apples
		if score < best_score:
			best_score = score
			best = c
			best_pred = pred
	if best == null:
		return
	best.state = "picked"
	best.target_scale = 1.15
	best.glow = THINK_SECONDS
	robots[r].highlight = best_pred["index"]
	robots[r].look_at_pos = best.position
	robots[r].set_mood("think", THINK_SECONDS)
	serves[r] = {"card": best, "spot": b, "step": "think", "t": 0.0, "pred": best_pred,
		"ex": l.examples[best_pred["index"]] if best_pred["index"] >= 0 else null}   # (for _show_why)


func _apple_distance(item: Dictionary, l: Learner) -> float:
	var f := Items.features(item)
	var w := l.clue_weights()
	var d := INF
	for e in l.examples:
		if e["label"]:
			d = minf(d, Learner.distance(f, e["features"], w))
	return d


## Stops robot `r`'s serve (or every robot's, with -1): a fruit it was about to pick goes back on the shelf.
func _cancel_serve(r := -1) -> void:
	for k in serves.size():
		if r >= 0 and k != r:
			continue
		var sv: Dictionary = serves[k]
		if not sv.is_empty() and is_instance_valid(sv["card"]) and sv["step"] == "think":
			_back_on_belt(sv["card"])
		serves[k] = {}
		serve_waits[k] = 0.0
		robots[k].highlight = -1


func _finish() -> void:
	phase = Phase.DONE
	phase_time = 0.0
	robot.set_mood("dance", 3.0)
	robot.celebrate = true
	talk_lesson(_talk_key(), _talk_thought(), _talk_won_names())
	for b in spot_n:
		if customers[b] != null and customers[b]["state"] != "happy":
			customers[b]["state"] = "leave"
			customers[b]["t"] = 0.0


# ---------------------------------------------------------------- drawing

## What moves, every frame, over the scenery and the shelf (see _shelf_layer): the touch ripples, the customers, the
## robot's dashed "this reminded me" line, the part lights and the result dots.
var _early_trim := Color(0, 0, 0, 0)   # the shop trim whose customer pictures were queued (see early_pics)


func _draw() -> void:
	var trim: Color = _shop_look()["trim"]
	if trim != _early_trim:
		# Every customer, on its mat and alone (shaking its head), made as the level opens: each new animal was made
		# when it first came in or was handed a fruit, a missed frame on the table (29 Dec 2026).
		_early_trim = trim
		var pics := []
		for a in animals():
			pics.append(["shop customer %s %s" % [a, trim.to_html()], Vector2.ONE * 70.0, _paint_customer.bind(a, trim, 0)])
			pics.append(["shop animal %s" % a, Vector2.ONE * 70.0, _paint_animal.bind(a)])
		early_pics(pics)
	if not is_same(stock, _early_stock) or _early_extra() != _early_was:
		_early_fruit_cards()
	make_early_pics()
	for rp in ripples:
		var k: float = rp[1] / 0.6
		cv.draw_arc(rp[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)
	_make_steps()
	for b in spot_n:
		if customers[b] != null:
			_draw_customer(b)
	# While a robot thinks, show which remembered example the fruit reminds it of.
	for r in serves.size():
		var sv: Dictionary = serves[r]
		if sv.get("step", "") == "think" and is_instance_valid(sv["card"]) and sv["pred"]["index"] >= 0:
			_dashed_line(sv["card"].position, robots[r].position + robots[r].memory_pos(sv["pred"]["index"]), Color("eeb050"), 5.0)
	# After a wrong serve: from the fruit to the memory that fooled it, while that memory glows (see _show_why).
	for r in mini(_why_cards.size(), robots.size()):
		var wc = _why_cards[r]
		if robots[r].why == null or wc == null or not is_instance_valid(wc):
			continue
		var mp := _memory_spot(r, robots[r].why)
		if mp != Vector2.INF:
			_dashed_line(wc.position, mp, Color("eeb050"), 5.0)
	if seated and phase == Phase.TEACH:
		_draw_part_lights(part_in, PART_LIGHT_R)
	if phase == Phase.DONE:
		_draw_result_dots(results, phase_time)


var _early_stock: Variant = null   # the stock whose fruit pictures were queued (see _early_fruit_cards)
var _early_was := ""


## Every fruit picture this round's stock can show during play, made as the round starts (see early_pics). Each was
## made the first time it showed, a missed frame on the table (29 Dec 2026): a fruit card the kids didn't teach with
## (dealt on the robot's shelf, 4 to 8 missed frames as its turn began), a fruit's picture in the robot's memory (as
## it's taught) and a customer's wish bubble (as they walk in). With the robot's first go, also the cards it may pick,
## with their "?" (another picture).
func _early_fruit_cards() -> void:
	_early_stock = stock
	_early_was = _early_extra()
	var kinds := {}
	for v in stock.values():
		if v is Array:
			for k in v:
				if k is String and Items.KINDS.has(k):
					kinds[k] = true
	if kinds.is_empty():
		for k in Items.KINDS:
			kinds[k] = true
	var cards := []
	var pics := []
	for k in kinds:
		var label := _early_label(k)
		var c := Card.new()
		c.item = Items.plain(k)   # (no random numbers: the game's deals stay the same)
		c.item["apple"] = label
		cards.append(c)
		if first_go["step"] != "done" and not label:
			var q := Card.new()
			q.item = c.item.duplicate()
			q.question = true
			cards.append(q)
		for hl in [false, true]:
			var pic: Array = robots[0].memory_pic(c.item, label, hl)
			var paint: Callable = pic[2]
			pics.append([pic[0], pic[1], func(): paint.call(cv)])
	# The wish bubbles: "apple" or a kind another customer asks for, at each customer's bubble spot; a "no thanks"
	# (an apple customer handed something else) too.
	var spots := {}
	for b in spot_n:
		spots[bubble_out(b)] = true
	var wants: Array[String] = ["apple"]
	wants.append_array(_other_kinds())
	for bp: Vector2 in spots:
		for want in wants:
			for no in ([false, true] if want == "apple" else [false]):
				pics.append(["shop bubble %s %s %d %d" % [_wish_key(want), no, roundi(bp.x), roundi(bp.y)],
					Vector2.ONE * 62.0, _paint_bubble.bind(want, bp, no)])
	# A served customer's hearts, and (2 to 4 players) a kid's part light coming on.
	pics.append(["shop heart", Vector2(12, 12), _draw_heart.bind(Vector2.ZERO, 9.0, Color("e27d8c"))])
	if seated:
		for on in [false, true]:
			pics.append(["part light %s" % on, Vector2.ONE * (Players.LIGHT_R * 1.9 + 2.0), _paint_part_light.bind(on)])
	early_cards(cards)
	early_pics(pics)


## Whether a kind counts as "apple" this round (level 3: the kids' rule), and what else its pictures depend on.
func _early_label(k: String) -> bool:
	return Items.KINDS[k]["apple"]


func _early_extra() -> String:
	return ""


## Speed: a customer is a few stamps (one picture a frame each, see Stamp) instead of 30-60 shapes: the dots round
## them, their round mat with the animal (mat and animal apart while the mat grows or the animal shakes its head),
## and the wish bubble (with its tail) or the hearts. Drawn in the same order and places as before.
func _draw_customer(b: int) -> void:
	var cu: Dictionary = customers[b]
	var p := customer_pos(b)
	var tilt := 0.0
	if cu["state"] == "no":   # a slow, gentle head shake
		tilt = sin(cu["t"] / NO_SECONDS * TAU * 1.5) * 0.12 * (1.0 - cu["t"] / NO_SECONDS)
	# "Hand it here": a ring of dots that turns slowly round a waiting customer while a fruit is held (it grows in a
	# few steps, one stamp each).
	var open: float = basket_open[b] if is_waiting(b) else 0.0
	if open > 0.0:
		var q := ceilf(open * 6.0) / 6.0
		# Only the ring the dots lie on is drawn (Stamp.draw_ring): the square round it is see-through, but its pixels
		# still cost the table's GPU, for every waiting customer, all the time a fruit is held.
		Stamp.draw_ring(cv, "shop dots %.2f" % q, Vector2.ONE * (CUST_R + 28.0), _stamp_paint.bind(_paint_dots.bind(q)),
			p, time * 0.6, CUST_R + 15.0, CUST_R + 29.0)
	# The customer, its bubble and hearts are drawn in its own frame: upright for its seat (just upright with 1 player).
	var rot: float = spot_rot[b]
	var trim: Color = _shop_look()["trim"]
	var hq := roundi(basket_hover[b] * 4.0)   # the mat grows in a few steps while a fruit is over it
	if tilt == 0.0 and hq == 0:
		stamp("shop customer %s %s" % [cu["animal"], trim.to_html()], Vector2.ONE * 70.0,
			_paint_customer.bind(cu["animal"], trim, 0), p, rot)
	else:
		stamp("shop customer mat %s %d" % [trim.to_html(), hq], Vector2.ONE * 70.0, _paint_customer.bind("", trim, hq), p, rot)
		stamp("shop animal %s" % cu["animal"], Vector2.ONE * 70.0, _paint_animal.bind(cu["animal"]), p, rot + tilt)
	if cu["state"] in ["walk", "leave"]:
		return
	# The wish bubble, or hearts when served.
	var bp := bubble_out(b)
	if cu["state"] == "happy":
		var k: float = cu["t"] / HAPPY_SECONDS
		for i in 3:
			var hp := bp + Vector2((i - 1) * 26.0, 10.0 - k * 30.0 - i * 6.0)
			stamp("shop heart", Vector2(12, 12), _draw_heart.bind(Vector2.ZERO, 9.0, Color("e27d8c")), p + hp.rotated(rot), rot,
				Color(1, 1, 1, 1.0 - k * 0.7))
		return
	var no: bool = cu["state"] == "no"
	stamp("shop bubble %s %s %d %d" % [_wish_key(cu["want"]), no, roundi(bp.x), roundi(bp.y)], Vector2.ONE * 62.0,
		_paint_bubble.bind(cu["want"], bp, no), p + bp.rotated(rot), rot)


## The pictures a customer shows in steps while a fruit is held (the dots growing, the mat growing under a fruit) are
## made when the level opens and kept: made on the first pick-up, one or two a frame, they were a stutter on the
## table. See-through while being made (nothing shows); once made, nothing more is drawn here.
func _make_steps() -> void:
	var trim: Color = _shop_look()["trim"]
	for k in range(1, 7):
		var q := k / 6.0
		var key := "shop dots %.2f" % q
		if not Stamp.has(key):
			Stamp.keep(key)
			Stamp.draw(cv, key, Vector2.ONE * (CUST_R + 28.0), _stamp_paint.bind(_paint_dots.bind(q)), CENTRE, 0.0,
				Color(1, 1, 1, 0))
	for hq in 5:
		var key := "shop customer mat %s %d" % [trim.to_html(), hq]
		if not Stamp.has(key):
			Stamp.keep(key)
			Stamp.draw(cv, key, Vector2.ONE * 70.0, _stamp_paint.bind(_paint_customer.bind("", trim, hq)), CENTRE, 0.0,
				Color(1, 1, 1, 0))


## The dots round a waiting customer, `q` grown (drawn round (0, 0); the stamp turns them).
func _paint_dots(q: float) -> void:
	for i in 16:
		cv.draw_circle(Vector2.from_angle(i * TAU / 16.0) * (CUST_R + 22.0), 5.0 * q, Color("eeb050", 0.75 * q))


## A customer's round mat (`hq` of 4 grown) with its trim and shine, and the animal on it (none for "").
func _paint_customer(animal: String, trim: Color, hq: int) -> void:
	cv.draw_circle(Vector2(0, 6), CUST_R, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, CUST_R * (1.0 + 0.02 * hq), Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, CUST_R, 0, TAU, 40, trim, 4.0)
	cv.draw_arc(Vector2.ZERO, CUST_R - 12.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.8), 5.0)   # a small shine
	if animal != "":
		_paint_animal(animal)


func _paint_animal(animal: String) -> void:
	Things.draw(cv, Things.plain(animal), Vector2(0, 4), CUST_R * 0.78)   # plain: make() would jitter


## The wish bubble round (0, 0), with its tail back to the customer at -bp, and the red "no" mark after a no thanks.
func _paint_bubble(want: String, bp: Vector2, no: bool) -> void:
	var tail := bp.normalized()
	cv.draw_line(tail * (CUST_R - 4.0) - bp, -tail * (BUBBLE_R - 4.0), Color("fffaf2"), 10.0)
	cv.draw_circle(Vector2(0, 4), BUBBLE_R, Color(0, 0, 0, 0.07))      # the bubble's soft shadow
	cv.draw_circle(Vector2.ZERO, BUBBLE_R, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, BUBBLE_R, 0, TAU, 32, Color("e0cdb4"), 3.0)
	cv.draw_arc(Vector2.ZERO, BUBBLE_R - 8.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.9), 4.0)   # and a shine
	_draw_wish(want, Vector2.ZERO)
	if no:
		var m := Vector2(BUBBLE_R * 0.8, -BUBBLE_R * 0.7)
		cv.draw_circle(m, 12.0, Color("e27d8c"))
		cv.draw_line(m + Vector2(-5, -5), m + Vector2(5, 5), Color.WHITE, 3.0)
		cv.draw_line(m + Vector2(5, -5), m + Vector2(-5, 5), Color.WHITE, 3.0)


## Everything that changes how a wish looks in its bubble (level 3 adds the kids' rule).
func _wish_key(want: String) -> String:
	return want


## What a customer wants, in their bubble: any apple (the apple sign) or one kind of fruit.
func _draw_wish(want: String, at: Vector2) -> void:
	if want == "apple":
		_draw_apple_sign(at + Vector2(0, -2), 0.6, true)
	else:
		Items.draw(cv, Items.KINDS[want].merged({"kind": want, "size": 1.0}), at + Vector2(0, 2), 22.0)


func _draw_heart(p: Vector2, r: float, col: Color) -> void:
	cv.draw_circle(p + Vector2(-r * 0.5, 0), r * 0.6, col)
	cv.draw_circle(p + Vector2(r * 0.5, 0), r * 0.6, col)
	cv.draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 1.05, r * 0.15), p + Vector2(r * 1.05, r * 0.15), p + Vector2(0, r * 1.2)]), col)


# ---------------------------------------------------------------- the shop (drawing only)
# World 2's map bubble: peach (menu.gd THEME_RIM "training", e58f6a) with an apple and a pear. The table is a little
# fruit shop: a floor, the belt as a wooden shelf with crate slats and price tags (it still turns with the cards),
# a doormat where each animal customer stands, a counter round the robot (level 2: a round mat under each helper),
# and crates of fresh greens in the corners. Each level is its own look (SHOP_LOOKS, by `look`); only the shelf
# moves, with the belt.

const SHOP_ACCENT := Color("e58f6a")
const SHOP_LOOKS := [
	{"floor": [Color("fbf1e4"), Color("f7e3d2")], "tile": 72.0, "shelf": Color("e8d3b5"), "slat": Color("d6bb95"),
		"mat": Color("f6c4a8"), "trim": Color("e9c8ad"), "edge": "awning"},     # morning: peach tiles, an awning
	{"floor": [Color("f3e5cf"), Color("ecdcc2")], "tile": 0.0, "shelf": Color("e3cba7"), "slat": Color("cfb28a"),
		"mat": Color("bfdcb4"), "trim": Color("e3cfb0"), "edge": "bunting"},    # market day: wooden planks, bunting
	{"floor": [Color("f1ecf4"), Color("e7dff0")], "tile": 80.0, "shelf": Color("decab3"), "slat": Color("c9af8f"),
		"mat": Color("ddd2ee"), "trim": Color("dccfe6"), "edge": "lights"},     # evening: lilac tiles, party lights
]
const SHOP_FLOOR_R := 368.0     # the floor inside the shelf
const COUNTER_R := 182.0        # between the robot's memory ring and the customers, clear of the result dots
const COUNTER_GAP := 0.45       # the counter opens towards each customer (left and right)
const CRATE_R := 312.0

var _shop_floor := {}           # per look: the floor's pieces, cut to the circle once


func _shop_look() -> Dictionary:
	return SHOP_LOOKS[look % SHOP_LOOKS.size()]


## Speed (BeltLevel.scenery): the shop is drawn in three layers, all under the customers and cards, in the same
## order as before. At the bottom the still scenery (floor, crates, counter, doormats, the shelf's planks); then the
## moving part of the shelf, on its own layer as one turning picture (the slats and price tags turn with the belt, and
## the shelf's back board and front lip are drawn over the slats' ends); then the edge decoration and the wooden rim,
## still again (they hang over the slats' outer ends, so they can't go in the bottom layer).
var _shelf_layer: Node2D
var _edge: Baked
var _edge_look := -1


func _make_shop_layers() -> void:
	_shelf_layer = Node2D.new()
	_shelf_layer.show_behind_parent = true   # behind the level's own drawing, just over the scenery
	_shelf_layer.draw.connect(_draw_on.bind(_shelf_layer, _draw_shelf_moving))
	add_child(_shelf_layer)
	_edge_look = look
	_edge = Baked.new(func(ci: CanvasItem): _draw_on(ci, _paint_edge))
	_edge.ring = Vector2(468.0, 548.0)   # the decoration and rim reach in to ~477: show only that ring (GPU time)
	_edge.show_behind_parent = true   # over the shelf layer (later in the tree), still under everything else
	add_child(_edge)


## Draws with `fn` on canvas `ci` (the helpers all draw on `cv`).
func _draw_on(ci: CanvasItem, fn: Callable) -> void:
	cv = ci
	fn.call()
	cv = self
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _process(delta: float) -> void:
	super(delta)
	_shelf_layer.queue_redraw()
	if look != _edge_look:   # the edge decoration follows the look
		_edge_look = look
		_edge.rebake()


## The scenery also follows where the customers, crates and robots stand (set at each round's start, from Players).
func _scenery_key() -> Array:
	var at := []
	for r in robots:
		at.append(r.position)
	return super() + [spot_n, seated, spot_angles.duplicate(), spot_rot.duplicate(), crate_angles.duplicate(), at]


## The still scenery, drawn once per look (BeltLevel.scenery): the floor, the crates of greens, the counter (or the
## helpers' mats), the doormats and the shelf's planks.
func _paint_scenery() -> void:
	var lk := _shop_look()
	cv.draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	var fl: Array = _floor_pieces(lk)
	for f in fl:
		cv.draw_colored_polygon(f[0], f[1])
	cv.draw_arc(CENTRE, SHOP_FLOOR_R, 0, TAU, 128, Color(0, 0, 0, 0.05), 8.0)
	# Crates of fresh greens on the floor, in the corners (upright for the nearest side; _setup_spots places them).
	for k in crate_angles.size():
		var cp := CENTRE + Vector2.from_angle(crate_angles[k]) * CRATE_R
		cv.draw_set_transform(cp, facing(cp), Vector2.ONE)
		_draw_crate(k)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The counter round the robot, open towards each customer; in level 2, a round mat under each helper.
	if robots.size() == 2:
		for r in robots:
			cv.draw_circle(r.position + Vector2(0, 5), 108.0, Color(0, 0, 0, 0.05))
			cv.draw_circle(r.position, 108.0, lk["mat"].lerp(Color("fffaf2"), 0.55))
			_dashed_circle(r.position, 96.0, Color(SHOP_ACCENT, 0.55), 3.0, 40)
	else:
		var opens: Array[float] = []   # the counter opens towards each customer spot
		for a in spot_angles:
			opens.append(fposmod(a, TAU))
		opens.sort()
		for i in opens.size():
			var a0: float = opens[i] + COUNTER_GAP
			var a1: float = (opens[i + 1] if i + 1 < opens.size() else opens[0] + TAU) - COUNTER_GAP
			cv.draw_arc(CENTRE + Vector2(0, 5), COUNTER_R, a0, a1, 40, Color(0, 0, 0, 0.07), 26.0)
			cv.draw_arc(CENTRE, COUNTER_R, a0, a1, 40, Color("e6cfae"), 24.0)
			cv.draw_arc(CENTRE, COUNTER_R + 8.0, a0, a1, 40, SHOP_ACCENT.lerp(Color("fffaf2"), 0.25), 6.0)   # a peach trim
			cv.draw_arc(CENTRE, COUNTER_R - 7.0, a0 + 0.05, a1 - 0.05, 40, Color(1, 1, 1, 0.35), 3.0)
			for a in [a0, a1]:
				cv.draw_circle(CENTRE + Vector2.from_angle(a) * COUNTER_R, 12.0, Color("e6cfae"))
	# A doormat where each customer stands (there even when the spot is empty).
	for b in spot_n:
		var mp := Vector2.ZERO   # drawn in the spot's own frame, upright for its seat
		cv.draw_set_transform(spot_pos(b), spot_rot[b], Vector2.ONE)
		var pts := PackedVector2Array([mp + Vector2(-80, -72), mp + Vector2(80, -72), mp + Vector2(80, 72), mp + Vector2(-80, 72)])
		var sh := PackedVector2Array()
		for q in pts:
			sh.append(q + Vector2(0, 5))
		Things._soft_poly(cv, sh, 16.0, Color(0, 0, 0, 0.06))
		Things._soft_poly(cv, pts, 16.0, lk["mat"])
		for y in [-54.0, 54.0]:
			cv.draw_line(mp + Vector2(-62, y), mp + Vector2(62, y), SHOP_ACCENT.lerp(lk["mat"], 0.35), 6.0)
		for j in 9:
			for y in [-76.0, 76.0]:
				var fx := -64.0 + j * 16.0
				cv.draw_line(mp + Vector2(fx, y), mp + Vector2(fx, y + (-7.0 if y < 0 else 7.0)), lk["mat"].darkened(0.12), 3.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	cv.draw_arc(CENTRE, BELT_R, 0, TAU, 128, lk["shelf"], 132.0)   # the shelf's planks
	for g in [-34.0, 2.0, 36.0]:   # faint wood grain
		cv.draw_arc(CENTRE, BELT_R + g, 0, TAU, 128, lk["shelf"].darkened(0.04), 2.0)


## The edge decoration of this look and the wooden rim (still; drawn once per look on their own layer, see
## _shelf_layer).
func _paint_edge() -> void:
	match _shop_look()["edge"]:
		"awning":
			_draw_awning()
		"bunting":
			_draw_bunting()
		"lights":
			_draw_lights()
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)


## The floor inside the shelf: soft tiles (or planks when "tile" is 0), cut to the circle once per look.
func _floor_pieces(lk: Dictionary) -> Array:
	var key := look % SHOP_LOOKS.size()
	if _shop_floor.has(key):
		return _shop_floor[key]
	var circle := PackedVector2Array()
	for j in 72:
		circle.append(CENTRE + Vector2.from_angle(j * TAU / 72.0) * SHOP_FLOOR_R)
	var out := []
	var cols: Array = lk["floor"]
	var tile: float = lk["tile"]
	if tile > 0.0:
		var n := int(ceil(SHOP_FLOOR_R / tile)) + 1
		for ix in range(-n, n):
			for iy in range(-n, n):
				var o := CENTRE + Vector2(ix, iy) * tile
				var sq := PackedVector2Array([o, o + Vector2(tile, 0), o + Vector2(tile, tile), o + Vector2(0, tile)])
				for cut in Geometry2D.intersect_polygons(sq, circle):
					out.append([cut, cols[(ix + iy) & 1]])
	else:
		var plank := 58.0
		var n := int(ceil(SHOP_FLOOR_R / plank)) + 1
		for iy in range(-n, n):
			var y0 := CENTRE.y + iy * plank
			var strip := PackedVector2Array([Vector2(0, y0), Vector2(1080, y0), Vector2(1080, y0 + plank - 3.0),
				Vector2(0, y0 + plank - 3.0)])
			for cut in Geometry2D.intersect_polygons(strip, circle):
				out.append([cut, cols[iy & 1]])
	# Under it all, one disc in the darker colour, so the gaps between planks read as seams.
	out.push_front([circle, cols[1].darkened(0.05)])
	_shop_floor[key] = out
	return out


## The belt as a wooden shop shelf: on the plank band (in the scenery), crate slats and little price tags that turn
## with the cards, a front lip on the inside and a back board on the outside. On its own layer, every frame, as one
## picture that turns (Stamp): the whole ring turns as one piece with the belt.
func _draw_shelf_moving() -> void:
	var lk := _shop_look()
	# Only the parts of the picture with something in them are drawn (the ring is mostly see-through), to save GPU time
	# on the table: the tags and front lip, the back board, and a strip along each slat. Keep in step with _paint_shelf.
	Stamp.draw_parts(cv, "shop shelf %s" % lk["slat"].to_html(), Vector2.ONE * (BELT_R + 72.0),
		_stamp_paint.bind(_paint_shelf.bind(lk)), CENTRE, time * BELT_SPEED,
		[["ring", BELT_R - 105.0, BELT_R - 48.0], ["ring", BELT_R + 56.0, BELT_R + 72.0],
		["spokes", 24, BELT_R - 48.0, BELT_R + 56.0, 12.0, 0.0]])


## The turning shelf round (0, 0), as it is at time 0.
func _paint_shelf(lk: Dictionary) -> void:
	for i in 24:
		var dir := Vector2.from_angle(i * TAU / 24.0)
		cv.draw_line(dir * (BELT_R - 60), dir * (BELT_R + 60), lk["slat"], 7.0)
	cv.draw_arc(Vector2.ZERO, BELT_R + 64.0, 0, TAU, 128, lk["slat"].darkened(0.08), 9.0)   # the back board
	cv.draw_arc(Vector2.ZERO, BELT_R - 64.0, 0, TAU, 128, lk["slat"], 12.0)                  # the front lip
	cv.draw_arc(Vector2.ZERO, BELT_R - 69.0, 0, TAU, 128, Color(1, 1, 1, 0.3), 2.0)
	for i in 12:   # a price tag hangs off the lip in front of every other crate
		var a := (i * 2 + 0.5) * TAU / 24.0
		var xf := Transform2D(a + PI / 2.0, Vector2.from_angle(a) * (BELT_R - 80.0))   # (no draw_set_transform in a stamp)
		Things._soft_poly(cv, xf * PackedVector2Array([Vector2(-15, -9), Vector2(15, -9), Vector2(15, 9), Vector2(-15, 9)]), 5.0,
			Color(0, 0, 0, 0.06))
		Things._soft_poly(cv, xf * PackedVector2Array([Vector2(-15, -10), Vector2(15, -10), Vector2(15, 8), Vector2(-15, 8)]), 5.0,
			Color("fffaf2"))
		cv.draw_circle(xf * Vector2(-6, -1), 4.0, SHOP_ACCENT)
		cv.draw_line(xf * Vector2(1, -1), xf * Vector2(9, -1), Color(SHOP_ACCENT, 0.6), 3.0)


## Morning: a peach-and-cream striped awning edge with scallops, just inside the wooden rim.
func _draw_awning() -> void:
	var n := 40
	for i in n:
		var a0 := i * TAU / n
		var col := SHOP_ACCENT.lerp(Color("fffaf2"), 0.35) if i % 2 == 0 else Color("fffaf2")
		cv.draw_arc(CENTRE, TABLE_R - 26.0, a0, a0 + TAU / n + 0.004, 6, col, 14.0)
		cv.draw_circle(CENTRE + Vector2.from_angle(a0 + TAU / n * 0.5) * (TABLE_R - 33.0), 11.0, col)


## A wooden crate of fresh greens (drawn round (0, 0), facing up).
func _draw_crate(k: int) -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-44, -24), Vector2(44, -24), Vector2(44, 34), Vector2(-44, 34)]),
		8.0, Color(0, 0, 0, 0.06))
	var greens := [Color("8cc084"), Color("9ccb69"), Color("6fa866")]
	for j in 5:   # leafy tops peeking out
		var x := -30.0 + j * 15.0
		cv.draw_circle(Vector2(x, -22.0 + (j % 2) * 4.0), 15.0, greens[(j + k) % 3])
	Things._soft_poly(cv, PackedVector2Array([Vector2(-44, -12), Vector2(44, -12), Vector2(44, 28), Vector2(-44, 28)]),
		7.0, Color("dcbf94"))
	for y in [0.0, 14.0]:
		cv.draw_line(Vector2(-40, y), Vector2(40, y), Color("c9a87c"), 3.0)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-12, 2), Vector2(12, 2), Vector2(12, 16), Vector2(-12, 16)]), 4.0,
		Color("fffaf2"))   # a price tag
	cv.draw_circle(Vector2(-4, 9), 3.0, SHOP_ACCENT)


func _dashed_circle(c: Vector2, r: float, col: Color, w: float, n: int) -> void:
	for k in n:
		var a := k * TAU / n
		cv.draw_arc(c, r, a, a + TAU / n * 0.55, 6, col, w)

## The kids' part lights (Players.draw_part_lights, the same look), each one picture a frame (Stamp): drawn live,
## their smooth rims cost ~90 us a frame on the PC with 4 players.
func _draw_part_lights(lit: Array, r: float) -> void:
	if Players.count < 2:
		return
	for i in Players.count:
		var on: bool = i < lit.size() and lit[i]
		stamp("part light %s" % on, Vector2.ONE * (Players.LIGHT_R * 1.9 + 2.0), _paint_part_light.bind(on),
			Players.light_pos(i, r))


func _paint_part_light(on: bool) -> void:
	if on:
		cv.draw_circle(Vector2.ZERO, Players.LIGHT_R * 1.9, Color(Players.LIGHT_ON, 0.25))
	cv.draw_circle(Vector2.ZERO, Players.LIGHT_R, Players.LIGHT_ON if on else Players.LIGHT_OFF)
	cv.draw_arc(Vector2.ZERO, Players.LIGHT_R, 0.0, TAU, 32, Players.LIGHT_RIM, 3.0, true)
