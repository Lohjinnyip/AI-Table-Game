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

## Customers are any pet or farm animal (Things.SETS, so new kinds there join in), except these, which don't make
## sense walking into a shop.
const NOT_CUSTOMERS: Array[String] = ["goldfish"]
const CUST_R := 58.0
const BUBBLE_R := 34.0
const BUBBLE_OUT := Vector2(0, -98)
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
const DONE_SECONDS := 10.0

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
var wish_i := 0
var try_pending := false
var serves: Array = []                 # per robot, its serve in progress: {card, spot, step, t, pred}, or {}
var serve_waits: Array = []
var right := 0
var wrong := 0                         # the robot's "no thanks" serves
var results: Array[String] = []        # "right" (the robot served it) or "fixed" (kids helped)


func _ready() -> void:
	super()
	show_baskets = false
	_make_robots()
	robot = robots[0]
	learner = learners[0]
	restart()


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
	customers = [null, null]
	empty_for = [COME_BACK - 0.3, COME_BACK]
	robot.highlight = -1
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	_reset_belt()


# ---------------------------------------------------------------- customers

func spot_pos(b: int) -> Vector2:
	return basket_pos(b == 0)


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
	return Items.kinds(true)


func _other_kinds() -> Array[String]:
	var out := Items.kinds(false)
	out.erase("ball")
	return out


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
	var other: Dictionary = customers[1 - b] if customers[1 - b] != null else {}
	var pool := animals()
	pool.erase(other.get("animal", ""))
	var want := _next_wish()
	customers[b] = {"animal": pool[randi() % pool.size()], "want": want, "state": "walk", "t": 0.0, "refused": []}
	_make_sure_on_belt(want)


## The shelf always has something the customer wants (so nobody waits for fruit that never comes).
func _make_sure_on_belt(want: String) -> void:
	for c in belt:
		if wants(c.item, want):
			return
	var kinds: Array[String] = _yes_kinds() if want == "apple" else [want]
	var c := _new_card(Items.make(kinds[randi() % kinds.size()]), CENTRE + Vector2.from_angle(_belt_gap()) * BELT_R)
	c.belt_angle = (c.position - CENTRE).angle()
	c.scale = Vector2.ONE * 0.1
	belt.append(c)


func _step_customers(delta: float) -> void:
	for b in 2:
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


func is_waiting(b: int) -> bool:
	return customers[b] != null and customers[b]["state"] in ["wait", "no"]


# ---------------------------------------------------------------- hooks

## The customers stand where the baskets would be: a fruit let go over one is handed to them.
func basket_at(p: Vector2) -> int:
	for b in 2:
		if is_waiting(b) and p.distance_to(spot_pos(b)) <= CUST_R * 1.6:
			return b
	return -1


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


func _drop(c: Card, b: int) -> void:
	if b < 0 or not is_waiting(b):
		_back_on_belt(c)
		return
	belt.erase(c)
	_fly(c, spot_pos(b) + Vector2(0, 14), func(): _hand(c, b, false))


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
	_robot_sees(item, by_robot, r)
	if by_robot:
		_robot_served(r, ok, first_try)
	if ok:
		cu["state"] = "happy"
		cu["t"] = 0.0
		c.tweened = true
		var tw := create_tween()
		tw.tween_property(c, "scale", Vector2.ZERO, 0.35).set_delay(0.25)
		tw.tween_callback(c.queue_free)
		if phase == Phase.TRY and cu["want"] == "apple":
			results.append("right" if by_robot else "fixed")
		if by_robot:
			right += 1
			robots[r].set_mood("happy", 0.9)
	else:
		cu["state"] = "no"
		cu["t"] = 0.0
		cu["refused"].append(item["kind"])
		c.wobble = 0.5
		_back_on_belt(c)
		if by_robot:
			wrong += 1
			robots[r].set_mood("oops", 1.0)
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
		learner.add(item, label)
		robot.look_at_pos = robot.position + robot.memory_pos(learner.examples.size() - 1)
		robot.set_mood("happy", 0.5)
		if learner.count(true) >= TEACH_EACH and learner.count(false) >= TEACH_EACH:
			try_pending = true
	elif by_robot or not label or learner.predict(item)["label"] != label:
		# Serving: a "no thanks", or an apple the robot wouldn't have picked, teaches it something new.
		learner.forget_wrong(item["kind"], label)
		learner.add(item, label)


# ---------------------------------------------------------------- play

func _step(delta: float) -> void:
	_step_customers(delta)
	match phase:
		Phase.TEACH:
			_move_belt(delta, true)
			var a := learner.count(true)
			var n := learner.count(false)
			robot.want_pulse = [a < TEACH_EACH and n >= TEACH_EACH, n < TEACH_EACH and a >= TEACH_EACH]
			if try_pending and not _any_held() and not _busy_customers():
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
	for b in 2:
		if customers[b] != null and customers[b]["want"] != "apple":
			customers[b]["state"] = "leave"
			customers[b]["t"] = 0.0


## While the robot serves, the shelf mostly gets kinds the kids didn't teach (a fair test of what it learned).
func _pick_kind(want_apple: bool, kinds_on_belt: Array) -> String:
	if phase != Phase.TRY:
		return super(want_apple, kinds_on_belt)
	var taught := {}
	for e in learner.examples:
		taught[e["item"]["kind"]] = true
	var pool := Items.kinds(want_apple)
	pool.shuffle()
	pool.sort_custom(func(x, y): return int(taught.has(x) or x in kinds_on_belt) < int(taught.has(y) or y in kinds_on_belt))
	return pool[0]


## The robots that serve right now (level 1: the one robot, once it is its turn).
func serving_robots() -> Array[int]:
	var out: Array[int] = [0]
	return out


## Which waiting customer robot `r` serves next (-1 for none): level 1, any apple customer nobody is serving yet.
func _spot_for(r: int) -> int:
	for b in 2:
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
		_fly(c, spot_pos(spot) + Vector2(0, 14), func(): _hand(c, spot, true, r))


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
	serves[r] = {"card": best, "spot": b, "step": "think", "t": 0.0, "pred": best_pred}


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
	for b in 2:
		if customers[b] != null and customers[b]["state"] != "happy":
			customers[b]["state"] = "leave"
			customers[b]["t"] = 0.0


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	_draw_shop()
	for b in 2:
		if customers[b] != null:
			_draw_customer(b)
	# While a robot thinks, show which remembered example the fruit reminds it of.
	for r in serves.size():
		var sv: Dictionary = serves[r]
		if sv.get("step", "") == "think" and is_instance_valid(sv["card"]) and sv["pred"]["index"] >= 0:
			_dashed_line(sv["card"].position, robots[r].position + robots[r].memory_pos(sv["pred"]["index"]), Color("eeb050"), 5.0)
	if phase == Phase.DONE:
		_draw_result_dots(results, phase_time)


func _draw_customer(b: int) -> void:
	var cu: Dictionary = customers[b]
	var p := customer_pos(b)
	var tilt := 0.0
	if cu["state"] == "no":   # a slow, gentle head shake
		tilt = sin(cu["t"] / NO_SECONDS * TAU * 1.5) * 0.12 * (1.0 - cu["t"] / NO_SECONDS)
	# "Hand it here": a ring of dots that turns slowly round a waiting customer while a fruit is held.
	var open: float = basket_open[b] if is_waiting(b) else 0.0
	if open > 0.0:
		for i in 16:
			var a := i * TAU / 16.0 + time * 0.6
			draw_circle(p + Vector2.from_angle(a) * (CUST_R + 22.0), 5.0 * open, Color("eeb050", 0.75 * open))
	draw_circle(p + Vector2(0, 6), CUST_R, Color(0, 0, 0, 0.07))
	draw_circle(p, CUST_R * (1.0 + 0.08 * basket_hover[b]), Color("fffaf2"))
	draw_arc(p, CUST_R, 0, TAU, 40, _shop_look()["trim"], 4.0)
	draw_arc(p, CUST_R - 12.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.8), 5.0)   # a small shine
	draw_set_transform(p, tilt, Vector2.ONE)
	Things.draw(self, Things.plain(cu["animal"]), Vector2(0, 4), CUST_R * 0.78)   # plain: make() would jitter every frame
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if cu["state"] in ["walk", "leave"]:
		return
	# The wish bubble, or hearts when served.
	var bp := p + BUBBLE_OUT
	if cu["state"] == "happy":
		var k: float = cu["t"] / HAPPY_SECONDS
		for i in 3:
			var hp := bp + Vector2((i - 1) * 26.0, 10.0 - k * 30.0 - i * 6.0)
			_draw_heart(hp, 9.0, Color("e27d8c", 1.0 - k * 0.7))
		return
	draw_line(p + Vector2(0, -CUST_R + 4), bp + Vector2(0, BUBBLE_R - 4), Color("fffaf2"), 10.0)
	draw_circle(bp + Vector2(0, 4), BUBBLE_R, Color(0, 0, 0, 0.07))      # the bubble's soft shadow
	draw_circle(bp, BUBBLE_R, Color("fffaf2"))
	draw_arc(bp, BUBBLE_R, 0, TAU, 32, Color("e0cdb4"), 3.0)
	draw_arc(bp, BUBBLE_R - 8.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.9), 4.0)   # and a shine
	_draw_wish(cu["want"], bp)
	if cu["state"] == "no":
		draw_circle(bp + Vector2(BUBBLE_R * 0.8, -BUBBLE_R * 0.7), 12.0, Color("e27d8c"))
		draw_line(bp + Vector2(BUBBLE_R * 0.8 - 5, -BUBBLE_R * 0.7 - 5), bp + Vector2(BUBBLE_R * 0.8 + 5, -BUBBLE_R * 0.7 + 5), Color.WHITE, 3.0)
		draw_line(bp + Vector2(BUBBLE_R * 0.8 + 5, -BUBBLE_R * 0.7 - 5), bp + Vector2(BUBBLE_R * 0.8 - 5, -BUBBLE_R * 0.7 + 5), Color.WHITE, 3.0)


## What a customer wants, in their bubble: any apple (the apple sign) or one kind of fruit.
func _draw_wish(want: String, at: Vector2) -> void:
	if want == "apple":
		_draw_apple_sign(at + Vector2(0, -2), 0.6, true)
	else:
		Items.draw(self, Items.KINDS[want].merged({"kind": want, "size": 1.0}), at + Vector2(0, 2), 22.0)


func _draw_heart(p: Vector2, r: float, col: Color) -> void:
	draw_circle(p + Vector2(-r * 0.5, 0), r * 0.6, col)
	draw_circle(p + Vector2(r * 0.5, 0), r * 0.6, col)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 1.05, r * 0.15), p + Vector2(r * 1.05, r * 0.15), p + Vector2(0, r * 1.2)]), col)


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


func _draw_shop() -> void:
	var lk := _shop_look()
	draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	var fl: Array = _floor_pieces(lk)
	for f in fl:
		draw_colored_polygon(f[0], f[1])
	draw_arc(CENTRE, SHOP_FLOOR_R, 0, TAU, 128, Color(0, 0, 0, 0.05), 8.0)
	# Crates of fresh greens on the floor, in the four corners (upright for the nearest side).
	for k in 4:
		var cp := CENTRE + Vector2.from_angle(PI / 4.0 + k * PI / 2.0) * CRATE_R
		draw_set_transform(cp, facing(cp), Vector2.ONE)
		_draw_crate(k)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The counter round the robot, open towards each customer; in level 2, a round mat under each helper.
	if robots.size() == 2:
		for r in robots:
			draw_circle(r.position + Vector2(0, 5), 108.0, Color(0, 0, 0, 0.05))
			draw_circle(r.position, 108.0, lk["mat"].lerp(Color("fffaf2"), 0.55))
			_dashed_circle(r.position, 96.0, Color(SHOP_ACCENT, 0.55), 3.0, 40)
	else:
		for side in [0.0, PI]:
			var a0: float = side + COUNTER_GAP
			var a1: float = side + PI - COUNTER_GAP
			draw_arc(CENTRE + Vector2(0, 5), COUNTER_R, a0, a1, 40, Color(0, 0, 0, 0.07), 26.0)
			draw_arc(CENTRE, COUNTER_R, a0, a1, 40, Color("e6cfae"), 24.0)
			draw_arc(CENTRE, COUNTER_R + 8.0, a0, a1, 40, SHOP_ACCENT.lerp(Color("fffaf2"), 0.25), 6.0)   # a peach trim
			draw_arc(CENTRE, COUNTER_R - 7.0, a0 + 0.05, a1 - 0.05, 40, Color(1, 1, 1, 0.35), 3.0)
			for a in [a0, a1]:
				draw_circle(CENTRE + Vector2.from_angle(a) * COUNTER_R, 12.0, Color("e6cfae"))
	# A doormat where each customer stands (there even when the spot is empty).
	for b in 2:
		var mp := spot_pos(b)
		var pts := PackedVector2Array([mp + Vector2(-80, -72), mp + Vector2(80, -72), mp + Vector2(80, 72), mp + Vector2(-80, 72)])
		var sh := PackedVector2Array()
		for q in pts:
			sh.append(q + Vector2(0, 5))
		Things._soft_poly(self, sh, 16.0, Color(0, 0, 0, 0.06))
		Things._soft_poly(self, pts, 16.0, lk["mat"])
		for y in [-54.0, 54.0]:
			draw_line(mp + Vector2(-62, y), mp + Vector2(62, y), SHOP_ACCENT.lerp(lk["mat"], 0.35), 6.0)
		for j in 9:
			for y in [-76.0, 76.0]:
				var fx := -64.0 + j * 16.0
				draw_line(mp + Vector2(fx, y), mp + Vector2(fx, y + (-7.0 if y < 0 else 7.0)), lk["mat"].darkened(0.12), 3.0)
	_draw_shelf(lk)
	match lk["edge"]:
		"awning":
			_draw_awning()
		"bunting":
			_draw_bunting()
		"lights":
			_draw_lights()
	for i in 48:
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	for rp in ripples:
		var k: float = rp[1] / 0.6
		draw_arc(rp[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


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


## The belt as a wooden shop shelf: a plank band with crate slats and little price tags that turn with the cards,
## a front lip on the inside and a back board on the outside.
func _draw_shelf(lk: Dictionary) -> void:
	draw_arc(CENTRE, BELT_R, 0, TAU, 128, lk["shelf"], 132.0)
	for g in [-34.0, 2.0, 36.0]:   # faint wood grain
		draw_arc(CENTRE, BELT_R + g, 0, TAU, 128, lk["shelf"].darkened(0.04), 2.0)
	for i in 24:
		var a := i * TAU / 24.0 + time * BELT_SPEED
		var dir := Vector2.from_angle(a)
		draw_line(CENTRE + dir * (BELT_R - 60), CENTRE + dir * (BELT_R + 60), lk["slat"], 7.0)
	draw_arc(CENTRE, BELT_R + 64.0, 0, TAU, 128, lk["slat"].darkened(0.08), 9.0)   # the back board
	draw_arc(CENTRE, BELT_R - 64.0, 0, TAU, 128, lk["slat"], 12.0)                  # the front lip
	draw_arc(CENTRE, BELT_R - 69.0, 0, TAU, 128, Color(1, 1, 1, 0.3), 2.0)
	for i in 12:   # a price tag hangs off the lip in front of every other crate
		var a := (i * 2 + 0.5) * TAU / 24.0 + time * BELT_SPEED
		var tp := CENTRE + Vector2.from_angle(a) * (BELT_R - 80.0)
		draw_set_transform(tp, a + PI / 2.0, Vector2.ONE)
		Things._soft_poly(self, PackedVector2Array([Vector2(-15, -9), Vector2(15, -9), Vector2(15, 9), Vector2(-15, 9)]), 5.0,
			Color(0, 0, 0, 0.06))
		Things._soft_poly(self, PackedVector2Array([Vector2(-15, -10), Vector2(15, -10), Vector2(15, 8), Vector2(-15, 8)]), 5.0,
			Color("fffaf2"))
		draw_circle(Vector2(-6, -1), 4.0, SHOP_ACCENT)
		draw_line(Vector2(1, -1), Vector2(9, -1), Color(SHOP_ACCENT, 0.6), 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Morning: a peach-and-cream striped awning edge with scallops, just inside the wooden rim.
func _draw_awning() -> void:
	var n := 40
	for i in n:
		var a0 := i * TAU / n
		var col := SHOP_ACCENT.lerp(Color("fffaf2"), 0.35) if i % 2 == 0 else Color("fffaf2")
		draw_arc(CENTRE, TABLE_R - 26.0, a0, a0 + TAU / n + 0.004, 6, col, 14.0)
		draw_circle(CENTRE + Vector2.from_angle(a0 + TAU / n * 0.5) * (TABLE_R - 33.0), 11.0, col)


## A wooden crate of fresh greens (drawn round (0, 0), facing up).
func _draw_crate(k: int) -> void:
	Things._soft_poly(self, PackedVector2Array([Vector2(-44, -24), Vector2(44, -24), Vector2(44, 34), Vector2(-44, 34)]),
		8.0, Color(0, 0, 0, 0.06))
	var greens := [Color("8cc084"), Color("9ccb69"), Color("6fa866")]
	for j in 5:   # leafy tops peeking out
		var x := -30.0 + j * 15.0
		draw_circle(Vector2(x, -22.0 + (j % 2) * 4.0), 15.0, greens[(j + k) % 3])
	Things._soft_poly(self, PackedVector2Array([Vector2(-44, -12), Vector2(44, -12), Vector2(44, 28), Vector2(-44, 28)]),
		7.0, Color("dcbf94"))
	for y in [0.0, 14.0]:
		draw_line(Vector2(-40, y), Vector2(40, y), Color("c9a87c"), 3.0)
	Things._soft_poly(self, PackedVector2Array([Vector2(-12, 2), Vector2(12, 2), Vector2(12, 16), Vector2(-12, 16)]), 4.0,
		Color("fffaf2"))   # a price tag
	draw_circle(Vector2(-4, 9), 3.0, SHOP_ACCENT)


func _dashed_circle(c: Vector2, r: float, col: Color, w: float, n: int) -> void:
	for k in n:
		var a := k * TAU / n
		draw_arc(c, r, a, a + TAU / n * 0.55, 6, col, w)
