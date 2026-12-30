extends "res://scripts/level_shop.gd"
## World 2, level 2: "More examples, better robot", in the fruit shop (training data).
##
## Teach:    two robot helpers (A above the middle, B below) both watch the first 2 fruits that change hands. Then
##           robot A yawns and naps, and kids keep serving customers until robot B has seen 4 of each.
## Race:     robot A wakes up. Now the robots serve: A serves the customer on the left, B the one on the right, 3
##           apple customers each, from the same shelf. A right fruit on the first try earns a star; a "no thanks"
##           means it has to try again (no learning during the race, to keep it fair). The robot that saw more
##           examples gets more stars.
## Catch up: now robot B naps, and kids serve customers until robot A has also seen 4 of each.
## Rematch:  2 more customers each. Now both robots do well. A short celebration, then the world moves on.
##
## The learning is real (nearest neighbour, as in level 1). Only the race shelf is picked on purpose: fruit that
## robot A would mistake for an apple but robot B knows, so the difference shows.
##
## A step harder than level 1 (fixed off, make_stock): kids teach with fruit that looks more like apples (between
## LIKE_GAP and EASY_GAP from the nearest apple: mango, pear, tomato, peach, orange...), the race uses that same
## fruit plus a closer look-alike or two; the rematch serves the look-alikes both robots were taught with.

const ROBOT_Y := 195.0
const NAP_AFTER := 2            # robot A naps after this many examples
const A_WANT := 1               # empty slots robot A shows before its nap
const WANT_EACH := 4            # examples of each kind a robot sees before it serves
const RACE_COUNT := 3
const REMATCH_COUNT := 2
const STAR_IN := 132.0          # the stars sit on the robot's inner side, this far from its centre
const BETWEEN_SECONDS := 2.5
## With 2 to 4 players (docs/PLAYERS-PLAN.md) the customers stand in front of the seats, so the two helpers move to
## the gaps between them (angles from the centre, ROBOT_Y out; level frame, seat 1 at the bottom), still roughly
## opposite each other: 2 players, left and right; 3, lower left and lower right; 4, the two diagonals.
const ROBOT_ANGLES := {2: [PI, 0.0], 3: [PI * 5.0 / 6.0, PI / 6.0], 4: [-PI * 3.0 / 4.0, PI / 4.0]}
## Which helper serves each customer spot in the races: the one nearer it (1 player: A the left, B the right; 2: A
## seat 1, B seat 2; 3: A seats 1 and 2, B seat 3; 4: A seats 2 and 3, B seats 1 and 4).
const OWNERS := {1: [0, 1], 2: [0, 1], 3: [0, 0, 1], 4: [1, 0, 0, 1]}

const TEXT_MORE := {
	"en": {"more": "More examples help AI learn better."},
	"ms": {"more": "Lebih banyak contoh membantu AI belajar lebih baik."},
	"zh": {"more": "例子越多，AI 学得越好。"},
}

var stage := "teach_both"   # teach_both, teach_b, to_race, race, after_race, teach_a, to_rematch, rematch, done
var stars: Array = [[], []]  # per robot: true (right first time) or false, one per customer served
var star_total := 0          # how many star places to show (0 before the first race)
var go_pending := false


func _make_robots() -> void:
	for r in 2:
		_add_robot(robot_spot(r), Learner.new())
	_place_robots()


## Where helper `r` stands: above and below the middle with 1 player, between the seats with more (ROBOT_ANGLES).
func robot_spot(r: int) -> Vector2:
	if Players.count <= 1:
		return CENTRE + Vector2(0, -ROBOT_Y if r == 0 else ROBOT_Y)
	return CENTRE + Vector2.from_angle(ROBOT_ANGLES[Players.count][r]) * ROBOT_Y


func _place_robots() -> void:
	for r in robots.size():
		robots[r].position = robot_spot(r)
		robots[r].look_at_pos = CENTRE
		robots[r].face_toward(CENTRE + (robots[r].position - CENTRE) * 3.0)


## With 4 players the helpers stand on the diagonals, and each of their memory columns points at a seat: so each
## customer stands a little to one side of their seat (still in that kid's slice, upright for them), clear of it.
const SHIFT_4 := 0.3


func _spot_shift(b: int) -> float:
	if Players.count == 4:
		return SHIFT_4 if b % 2 == 0 else -SHIFT_4
	return 0.0


## The helper that serves customer spot `b` in the races.
func owner_of(b: int) -> int:
	return OWNERS[spot_n if seated else 1][b]


func _talk_key() -> String:
	return "training.2"


func restart() -> void:
	_place_robots()   # before the shop's restart: the customers' bubbles keep clear of the helpers
	stage = "teach_both"
	stars = [[], []]
	star_total = 0
	go_pending = false
	for l in learners:
		l.clear()
	super()
	for r in robots.size():
		robots[r].highlight = -1
		robots[r].want_pulse = [false, false]
		robots[r].set_mood("idle", 0.0)
	robots[0].want_each = A_WANT
	robots[1].want_each = WANT_EACH


## Level 2's stock: 4 apples and 4 look-alike fruit to teach with; the race serves those same kinds (robot B knew
## them, robot A only saw 2 fruits) and up to 2 of the closest look-alikes (the race shelf still deals fruit A gets
## wrong and B gets right first, _pick_kind); the rematch ("rematch_no") serves only the fruit both were taught with, so
## both robots do well. Made again until robot B beats a robot that saw 2 fruits, and a robot that saw 4 of each
## does well in the rematch.
func make_stock() -> Dictionary:
	var apples := Items.kinds(true)
	var mid: Array[String] = []
	var near: Array[String] = []
	for k in Items.kinds(false):
		var g := apple_gap(k)
		if g >= LIKE_GAP and g < EASY_GAP + 0.05:
			mid.append(k)
		if g < LIKE_GAP + 0.2:   # the closest look-alikes: cherry, mango, pear
			near.append(k)
	for attempt in STOCK_TRIES:
		apples.shuffle()
		mid.shuffle()
		var teach_no: Array = mid.slice(0, 4)
		var closer: Array = near.filter(func(k): return not k in teach_no)
		closer.shuffle()
		var s := {"teach_yes": apples.slice(0, 4), "teach_no": teach_no, "try_yes": apples.duplicate(),
			"try_no": teach_no + closer.slice(0, 2), "rematch_no": teach_no.duplicate()}
		if _wish_kinds(teach_no).size() < 2:
			continue
		var a := stock_score(s, 1, 1)
		var b := stock_score(s, WANT_EACH, WANT_EACH)
		var re := stock_score(s, WANT_EACH, WANT_EACH, "rematch_no")
		if b.x >= 0.75 and b.y >= 0.75 and a.x + a.y + 0.3 <= b.x + b.y and re.x >= 0.75 and re.y >= 0.75:
			return s
	return {}


func asleep(r: int) -> bool:
	return robots[r].mood() in ["sleep", "yawn", "stir"]


func is_teaching() -> bool:
	return stage in ["teach_both", "teach_b", "teach_a"]


func _full(r: int) -> bool:
	return learners[r].count(true) >= WANT_EACH and learners[r].count(false) >= WANT_EACH


func _nap(r: int) -> void:
	robots[r].want_pulse = [false, false]
	robots[r].highlight = -1
	robots[r].set_mood("yawn", 1.4, "sleep")


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if is_teaching():
		for c in belt:
			if c.state == "belt":
				out.append(c)
	return out


func _on_touch(p: Vector2) -> void:
	for r in robots.size():
		if not asleep(r):
			robots[r].face_toward(p)


func _on_hold(p: Vector2) -> void:
	for r in robots.size():
		if not asleep(r):
			robots[r].look_at_pos = p


func _tap(p: Vector2) -> bool:
	for r in robots.size():
		if p.distance_to(robots[r].position) <= Robot.BODY_R + 10:
			if not asleep(r):
				robots[r].set_mood("giggle", 0.6)
			if stage == "done" and phase_time > 2.0:
				_done()
			return true
	return false


func _has_progress() -> bool:
	return stage != "teach_both" or learners[1].examples.size() > 0


## The robots awake and learning watch every fruit that changes hands. During the race nobody learns.
func _robot_sees(item: Dictionary, _by_robot: bool, _r := 0) -> void:
	if not is_teaching():
		return
	var label: bool = item["apple"]
	var who: Array[int] = []
	match stage:
		"teach_both":
			who = [0, 1]
		"teach_b":
			who = [1]
		"teach_a":
			who = [0]
	for r in who:
		if learners[r].count(label) >= WANT_EACH:
			continue
		learners[r].add(item, label, _hand_seat)   # whose example (see LevelShop._hand_seat)
		robots[r].set_mood("happy", 0.5)
		robots[r].look_at_pos = robots[r].position + robots[r].memory_pos(learners[r].examples.size() - 1)
	match stage:
		"teach_both":
			if learners[0].examples.size() >= NAP_AFTER:
				stage = "teach_b"
				_nap(0)
		"teach_b":
			go_pending = _full(1)
		"teach_a":
			go_pending = _full(0)


func _robot_served(r: int, ok: bool, first_try: bool) -> void:
	if ok:
		stars[r].append(first_try)


func serving_robots() -> Array[int]:
	var out: Array[int] = []
	if stage in ["race", "rematch"]:
		var need := RACE_COUNT if stage == "race" else REMATCH_COUNT
		for r in 2:
			if stars[r].size() < need:
				out.append(r)
	return out


## Each helper serves the customers at its own spots (OWNERS): with 1 player robot A the left, robot B the right.
func _spot_for(r: int) -> int:
	for b in spot_n:
		if owner_of(b) != r:
			continue
		var cu = customers[b]
		if cu != null and cu["state"] == "wait" and cu["want"] == "apple":
			return b
	return -1


## The race shelf: fruit robot A would take for an apple but robot B knows isn't (if there is none, fruit B still
## knows isn't an apple), and apples robot B knows.
func _pick_kind(want_apple: bool, kinds_on_belt: Array) -> String:
	if stage != "race":
		return super(want_apple, kinds_on_belt)
	var pool := _shelf_kinds(want_apple)
	if pool.is_empty():
		pool = Items.kinds(want_apple)
	pool.shuffle()
	var rank := func(k: String) -> int:
		var item := Items.make(k)
		var a: bool = learners[0].predict(item)["label"]
		var b: bool = learners[1].predict(item)["label"]
		var score := 0 if b else 2   # an apple robot B knows
		if not want_apple:   # other fruit: A takes it for an apple and B knows better; else at least B knows better
			score = 0 if (a and not b) else (1 if not b else 2)
		return score * 2 + (1 if k in kinds_on_belt else 0)
	pool.sort_custom(func(x, y): return rank.call(x) < rank.call(y))
	return pool[0]


# ---------------------------------------------------------------- play

func _step(delta: float) -> void:
	_step_customers(delta)
	match stage:
		"teach_both", "teach_b", "teach_a":
			_move_belt(delta, true)
			var t := 1 if stage != "teach_a" else 0
			if stage != "teach_both":
				var a := learners[t].count(true)
				var n := learners[t].count(false)
				robots[t].want_pulse = [a < WANT_EACH and n >= WANT_EACH, n < WANT_EACH and a >= WANT_EACH]
			if go_pending and all_parts_in() and not _any_held() and not _busy_customers():
				_to_race("to_race" if stage == "teach_b" else "to_rematch")
		"to_race", "to_rematch":
			if phase_time > 1.3:
				stage = "race" if stage == "to_race" else "rematch"
				phase = Phase.TRY
				phase_time = 0.0
				star_total = RACE_COUNT if stage == "race" else REMATCH_COUNT
				stars = [[], []]
				_reset_belt()
		"race", "rematch":
			_move_belt(delta, true)
			_step_serve(delta)
			if serving_robots().is_empty() and serves[0].is_empty() and serves[1].is_empty() and not _busy_customers():
				_end_race()
		"after_race":
			_move_belt(delta, true)
			if phase_time > BETWEEN_SECONDS:
				stage = "teach_a"
				phase = Phase.TEACH
				phase_time = 0.0
				reset_parts()   # catching up: every kid serves again
				robots[0].want_each = WANT_EACH
				robots[0].set_mood("stir", 0.8)
				_nap(1)
		"done":
			_move_belt(delta, false)
			if phase_time > DONE_SECONDS:
				_done()


func _to_race(next: String) -> void:
	go_pending = false
	stage = next
	phase = Phase.TO_TRY
	phase_time = 0.0
	for r in 2:
		robots[r].want_pulse = [false, false]
	robots[0 if next == "to_race" else 1].set_mood("stir", 0.8)
	if next == "to_rematch" and stock.has("rematch_no"):   # the rematch is a little trickier
		stock["try_no"] = stock["rematch_no"]
	_clear_belt()
	for b in spot_n:
		if customers[b] != null and customers[b]["want"] != "apple":
			customers[b]["state"] = "leave"
			customers[b]["t"] = 0.0


func _end_race() -> void:
	phase_time = 0.0
	if stage == "race":
		stage = "after_race"
		phase = Phase.TO_TRY
		var a := star_count(0)
		var b := star_count(1)
		robots[0].set_mood("happy" if a >= b else "oops", 1.2)
		robots[1].set_mood("happy" if b >= a else "oops", 1.2)
	else:
		stage = "done"
		phase = Phase.DONE
		for r in 2:
			robots[r].set_mood("dance", 3.0)
			robots[r].celebrate = true
		# The robot's thought: robot A's examples (it napped early) over robot B's longer row.
		var rows := []
		for l in learners:
			rows.append(l.examples.map(func(e): return e["item"]))
		talk_lesson(_talk_key(), talk_rows(rows, [Color("c9b8a4"), Color("8cc084")]))
		for b in spot_n:
			if customers[b] != null and customers[b]["state"] != "happy":
				customers[b]["state"] = "leave"
				customers[b]["t"] = 0.0


func star_count(r: int) -> int:
	return stars[r].count(true)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	super()
	for r in 2:
		_draw_stars(r)


## The race's stars (empty and won) too, made as the round starts (each was made at the race's first star, a missed
## frame on the table; 29 Dec 2026).
func _early_fruit_cards() -> void:
	super()
	var pics := []
	for filled in [false, true]:
		pics.append(["shop star %s" % filled, Vector2(17, 17), _star.bind(Vector2.ZERO, 15.0,
			Color("f7d46b") if filled else Color("d9cbb8"), filled)])
	early_pics(pics)


## The star places on robot `r`'s inner side; each star is one picture a frame (Stamp).
func _draw_stars(r: int) -> void:
	if star_total == 0:
		return
	var inward := (CENTRE - robots[r].position).normalized()
	var across := Vector2.RIGHT if not seated else inward.orthogonal()   # in a row across the robot's inner side
	for i in star_total:
		var p := robots[r].position + inward * STAR_IN + across * ((i - (star_total - 1) / 2.0) * 38.0)
		var filled: bool = i < stars[r].size() and stars[r][i]
		stamp("shop star %s" % filled, Vector2(17, 17), _star.bind(Vector2.ZERO, 15.0,
			Color("f7d46b") if filled else Color("d9cbb8"), filled), p)


func _star(p: Vector2, r: float, col: Color, filled: bool) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var a := -PI / 2 + k * PI / 5
		pts.append(p + Vector2.from_angle(a) * (r if k % 2 == 0 else r * 0.45))
	if filled:
		cv.draw_colored_polygon(pts, col)
	else:
		pts.append(pts[0])
		cv.draw_polyline(pts, col, 3.0)
