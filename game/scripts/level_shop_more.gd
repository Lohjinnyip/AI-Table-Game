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

const ROBOT_Y := 195.0
const NAP_AFTER := 2            # robot A naps after this many examples
const A_WANT := 1               # empty slots robot A shows before its nap
const WANT_EACH := 4            # examples of each kind a robot sees before it serves
const RACE_COUNT := 3
const REMATCH_COUNT := 2
const STAR_IN := 132.0          # the stars sit on the robot's inner side, this far from its centre
const BETWEEN_SECONDS := 2.5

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
		_add_robot(CENTRE + Vector2(0, -ROBOT_Y if r == 0 else ROBOT_Y), Learner.new())
		robots[r].look_at_pos = CENTRE
		robots[r].face_toward(CENTRE + (robots[r].position - CENTRE) * 3.0)


func restart() -> void:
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
		learners[r].add(item, label)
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


## Robot A serves the customer on the left, robot B the one on the right.
func _spot_for(r: int) -> int:
	var cu = customers[r]
	if cu != null and cu["state"] == "wait" and cu["want"] == "apple":
		return r
	return -1


## The race shelf: fruit robot A would take for an apple but robot B knows isn't, and apples robot B knows.
func _pick_kind(want_apple: bool, kinds_on_belt: Array) -> String:
	if stage != "race":
		return super(want_apple, kinds_on_belt)
	var pool := Items.kinds(want_apple)
	pool.shuffle()
	var rank := func(k: String) -> int:
		var item := Items.make(k)
		var a: bool = learners[0].predict(item)["label"]
		var b: bool = learners[1].predict(item)["label"]
		var good := (a and not b) if not want_apple else b
		return (0 if good else 2) + (1 if k in kinds_on_belt else 0)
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
			if go_pending and not _any_held() and not _busy_customers():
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
	_clear_belt()
	for b in 2:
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
		for b in 2:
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


func _draw_stars(r: int) -> void:
	if star_total == 0:
		return
	var inward := (CENTRE - robots[r].position).normalized()
	for i in star_total:
		var p := robots[r].position + inward * STAR_IN + Vector2((i - (star_total - 1) / 2.0) * 38.0, 0)
		if i < stars[r].size():
			_star(p, 15.0, Color("f7d46b") if stars[r][i] else Color("d9cbb8"), stars[r][i])
		else:
			_star(p, 15.0, Color("d9cbb8"), false)


func _star(p: Vector2, r: float, col: Color, filled: bool) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var a := -PI / 2 + k * PI / 5
		pts.append(p + Vector2.from_angle(a) * (r if k % 2 == 0 else r * 0.45))
	if filled:
		draw_colored_polygon(pts, col)
	else:
		pts.append(pts[0])
		draw_polyline(pts, col, 3.0)
