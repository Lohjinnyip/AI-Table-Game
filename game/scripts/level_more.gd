extends BeltLevel
## World 2, level 2: "More examples, better robot" (training data).
##
## Teach:    two robots (A above the centre, B below) both watch the first 2 cards the kids sort. Then robot A
##           yawns and naps, and kids keep teaching robot B until it has 4 of each.
## Race:     robot A wakes up. Both robots sort the same 4 new cards: each holds up a sign (apple or not apple),
##           the card goes to its right basket, and a right answer earns a star. The robot that saw more
##           examples gets more stars.
## Catch up: now robot B naps, and kids teach robot A until it also has 4 of each.
## Rematch:  3 more new cards. Now both robots do well. A short celebration, then the world moves on.
##
## The learning is real (nearest neighbour, as in level 1). Only the race cards are picked on purpose: ones that
## show the difference, plus one that both robots get right, so the small robot isn't simply always wrong.

const ROBOT_Y := 195.0
const NAP_AFTER := 2            # robot A naps after this many examples
const A_WANT := 1               # empty slots robot A shows before its nap
const WANT_EACH := 4            # examples of each kind a robot needs before it races
const RACE_COUNT := 4
const REMATCH_COUNT := 3
const SIGN_OUT := 168.0         # the sign sits on the robot's outer side, past its antenna, this far from its centre
const STAR_IN := 100.0          # the stars sit on the robot's inner side, this far from its centre
const DONE_SECONDS := 10.0

const TEXT := {
	"en": {"more": "More examples help AI learn better."},
	"ms": {"more": "Lebih banyak contoh membantu AI belajar lebih baik."},
	"zh": {"more": "例子越多，AI 学得越好。"},
}

enum Phase { TEACH_BOTH, TEACH_B, TO_RACE, RACE, AFTER_RACE, TEACH_A, TO_REMATCH, REMATCH, DONE }

var phase := Phase.TEACH_BOTH
var learners: Array[Learner] = [Learner.new(), Learner.new()]
var robots: Array[Robot] = []
var go_pending := false          # the robot being taught has enough: race once nobody holds a card

# Race and rematch
var race_cards: Array[Dictionary] = []
var race_i := 0
var race_card: Card
var used_kinds := {}             # kinds already raced, so the rematch shows new ones
var step := ""
var step_time := 0.0
var predictions: Array = [{}, {}]
var signs_up := false
var stars: Array = [[], []]      # per robot: true (right) or false (wrong), one per race card
var star_total := 0              # how many star places to show (0 before the first race)


func _ready() -> void:
	super()
	for r in 2:
		var robot := Robot.new()
		robot.position = CENTRE + Vector2(0, -ROBOT_Y if r == 0 else ROBOT_Y)
		robot.learner = learners[r]
		robot.look_at_pos = CENTRE
		robot.face_toward(CENTRE + (robot.position - CENTRE) * 3.0)
		add_child(robot)
		robots.append(robot)
	restart()


func restart() -> void:
	step = ""
	signs_up = false
	if is_instance_valid(race_card):
		race_card.queue_free()
	race_card = null
	for l in learners:
		l.clear()
	stars = [[], []]
	star_total = 0
	race_cards.clear()
	used_kinds.clear()
	race_i = 0
	phase = Phase.TEACH_BOTH
	phase_time = 0.0
	go_pending = false
	for r in 2:
		robots[r].highlight = -1
		robots[r].want_pulse = [false, false]
		robots[r].set_mood("idle", 0.0)
	robots[0].want_each = A_WANT
	robots[1].want_each = WANT_EACH
	_reset_belt()


# ---------------------------------------------------------------- helpers

func asleep(r: int) -> bool:
	return robots[r].mood() in ["sleep", "yawn", "stir"]


## The robots that learn from a card dropped right now.
func learning_robots() -> Array[int]:
	var out: Array[int] = []
	match phase:
		Phase.TEACH_BOTH:
			out = [0, 1]
		Phase.TEACH_B:
			out = [1]
		Phase.TEACH_A:
			out = [0]
	return out


func is_teaching() -> bool:
	return phase in [Phase.TEACH_BOTH, Phase.TEACH_B, Phase.TEACH_A]


func _full(r: int) -> bool:
	return learners[r].count(true) >= WANT_EACH and learners[r].count(false) >= WANT_EACH


func _nap(r: int) -> void:
	robots[r].want_pulse = [false, false]
	robots[r].highlight = -1
	robots[r].set_mood("yawn", 1.4, "sleep")


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	return belt.duplicate() if is_teaching() else []


func _on_touch(p: Vector2) -> void:
	for r in 2:
		if not asleep(r):
			robots[r].face_toward(p)


func _on_hold(p: Vector2) -> void:
	for r in 2:
		if not asleep(r):
			robots[r].look_at_pos = p


func _tap(p: Vector2) -> bool:
	for r in 2:
		if p.distance_to(robots[r].position) <= Robot.BODY_R + 10:
			if asleep(r):
				robots[r].set_mood("stir", 0.7, "sleep")   # mumbles, peeks, keeps napping
			else:
				robots[r].set_mood("giggle", 0.6)
			if phase == Phase.DONE and phase_time > 2.0:
				_done()
			return true
	return false


## While robot A naps, the belt tops up with kinds robot A would get wrong, so the examples kids give robot B
## are likely to make a difference in the race. Kids still choose every card, and the learning stays real.
## (In a simulation of 3000 rounds this cut races with no difference from 3.3% to 0.7%.)
func _pick_kind(want_apple: bool, kinds_on_belt: Array) -> String:
	if phase != Phase.TEACH_B:
		return super(want_apple, kinds_on_belt)
	var pool := Items.kinds(want_apple)
	pool.shuffle()
	pool.sort_custom(func(x, y): return int(_a_knows(x)) < int(_a_knows(y)))
	for k in pool:
		if not k in kinds_on_belt:
			return k
	return pool[0]


func _a_knows(kind: String) -> bool:
	var item := Items.make(kind)
	return learners[0].predict(item)["label"] == item["apple"]


func _has_progress() -> bool:
	return phase != Phase.TEACH_BOTH or learners[1].examples.size() > 0


func _drop(c: Card, b: int) -> void:
	if not is_teaching():
		return
	if b < 0:
		c.state = "belt"
		c.belt_angle = (c.position - CENTRE).angle()
		return
	belt.erase(c)
	_fly(c, basket_pos(b == 0), func(): _learn(c, b == 0))


func _step(delta: float) -> void:
	match phase:
		Phase.TEACH_BOTH, Phase.TEACH_B, Phase.TEACH_A:
			_process_teach(delta)
		Phase.TO_RACE, Phase.TO_REMATCH:
			if phase_time > 1.5:
				phase = Phase.RACE if phase == Phase.TO_RACE else Phase.REMATCH
				_next_race()
		Phase.RACE, Phase.REMATCH:
			_process_race(delta)
		Phase.AFTER_RACE:
			if phase_time > 2.8:
				_start_teach_a()
		Phase.DONE:
			if phase_time > DONE_SECONDS:
				_done()


# ---------------------------------------------------------------- teach

func _learn(c: Card, apple: bool) -> void:
	for r in learning_robots():
		learners[r].add(c.item, apple)
		robots[r].set_mood("happy", 0.6)
		robots[r].look_at_pos = basket_pos(apple)
	c.queue_free()
	basket_glow[0 if apple else 1] = 1.0
	match phase:
		Phase.TEACH_BOTH:
			if learners[0].examples.size() >= NAP_AFTER:
				phase = Phase.TEACH_B
				_nap(0)
		Phase.TEACH_B:
			go_pending = _full(1)
		Phase.TEACH_A:
			go_pending = _full(0)


func _process_teach(delta: float) -> void:
	_move_belt(delta, not go_pending)
	# The robot being taught gently points at the side it still needs, once the other side is full.
	var r := 0 if phase == Phase.TEACH_A else 1
	var a := learners[r].count(true)
	var n := learners[r].count(false)
	robots[r].want_pulse = [a < WANT_EACH and n >= WANT_EACH, n < WANT_EACH and a >= WANT_EACH]
	if go_pending and not _any_held():
		go_pending = false
		robots[r].want_pulse = [false, false]
		if phase == Phase.TEACH_B:
			_start_race()
		else:
			_start_rematch()


func _start_race() -> void:
	phase = Phase.TO_RACE
	phase_time = 0.0
	_clear_belt()
	robots[0].set_mood("happy", 1.0)   # wakes up
	robots[1].set_mood("dance", 1.2)
	_begin_race(RACE_COUNT, true)


func _start_teach_a() -> void:
	phase = Phase.TEACH_A
	phase_time = 0.0
	robots[0].want_each = WANT_EACH
	robots[0].set_mood("happy", 0.8)
	_nap(1)
	_reset_belt()


func _start_rematch() -> void:
	phase = Phase.TO_REMATCH
	phase_time = 0.0
	_clear_belt()
	robots[0].set_mood("dance", 1.2)
	robots[1].set_mood("happy", 1.0)   # wakes up
	_begin_race(REMATCH_COUNT, false)


# ---------------------------------------------------------------- race

func _begin_race(count: int, contrast: bool) -> void:
	stars = [[], []]
	star_total = count
	race_cards = _choose_race(count, contrast)
	race_i = 0
	for robot in robots:
		robot.face_toward(CENTRE)
		robot.look_at_pos = CENTRE


## Picks the race cards. In the first race (contrast) it prefers cards the well-taught robot gets right and the
## other gets wrong, plus one both get right. In the rematch it prefers cards both get right, and new kinds.
func _choose_race(count: int, contrast: bool) -> Array[Dictionary]:
	var cands: Array = []   # [score, tiebreak, item]: one per kind, the best of 3 versions of it
	for kind: String in Items.KINDS:
		var best: Array = []
		for v in 3:
			var item := Items.make(kind)
			var a: bool = learners[0].predict(item)["label"] == item["apple"]
			var b: bool = learners[1].predict(item)["label"] == item["apple"]
			var score := 0.0
			if contrast:
				score = 3.0 if b and not a else (2.0 if a and b else (1.0 if not a and not b else 0.0))
			else:
				score = 3.0 if a and b else (1.0 if a or b else 0.0)
				if not used_kinds.has(kind):
					score += 0.5
			if best.is_empty() or score > best[0]:
				best = [score, randf(), item]
		cands.append(best)
	cands.sort_custom(func(x, y): return x[0] > y[0] or (x[0] == y[0] and x[1] < y[1]))
	var out: Array[Dictionary] = []
	if contrast:
		for c in cands:
			if c[0] == 2.0:
				out.append(c[2])
				cands.erase(c)
				break
	for c in cands:
		if out.size() >= count:
			break
		out.append(c[2])
	out.shuffle()
	for item in out:
		used_kinds[item["kind"]] = true
	return out


func _next_race() -> void:
	if race_i >= race_cards.size():
		_end_race()
		return
	race_card = _new_card(race_cards[race_i], CENTRE)
	race_card.state = "test"
	race_card.scale = Vector2.ONE * 0.2
	race_card.follow = 9.0
	for robot in robots:
		robot.face_toward(CENTRE)
		robot.look_at_pos = CENTRE
	step = "appear"
	step_time = 0.0


func _process_race(delta: float) -> void:
	step_time += delta
	match step:
		"appear":
			if step_time > 0.6:
				for r in 2:
					predictions[r] = learners[r].predict(race_card.item)
					robots[r].highlight = predictions[r]["index"]
					robots[r].set_mood("think", 1.2)
				step = "think"
				step_time = 0.0
		"think":
			if step_time > 1.2:
				for robot in robots:
					robot.highlight = -1
				signs_up = true   # each robot holds up its answer
				step = "sign"
				step_time = 0.0
		"sign":
			if step_time > 1.1:
				# The right answer: the card goes to its basket.
				var to := basket_pos(race_card.item["apple"])
				race_card.target_pos = to
				race_card.target_scale = 0.55
				for robot in robots:
					robot.look_at_pos = to
				step = "truth"
				step_time = 0.0
		"truth":
			if step_time > 0.5:
				basket_glow[0 if race_card.item["apple"] else 1] = 1.0
				race_card.glow = 1.0
				for r in 2:
					var right: bool = predictions[r]["label"] == race_card.item["apple"]
					stars[r].append(right)
					robots[r].set_mood("happy" if right else "oops", 1.0)
				step = "next"
				step_time = 0.0
		"next":
			if step_time > 1.2:
				signs_up = false
				if is_instance_valid(race_card):
					race_card.queue_free()
				race_card = null
				race_i += 1
				_next_race()


func star_count(r: int) -> int:
	return stars[r].count(true)


func _end_race() -> void:
	step = ""
	phase_time = 0.0
	if phase == Phase.RACE:
		phase = Phase.AFTER_RACE
		var a := star_count(0)
		var b := star_count(1)
		robots[1].set_mood("dance" if b > a else "happy", 2.5)
		robots[0].set_mood("oops" if a < b else "happy", 2.5)
	else:
		phase = Phase.DONE
		for robot in robots:
			robot.set_mood("dance", 3.0)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	_draw_table()

	# While the robots think, show which remembered example each one compared.
	if step == "think" and is_instance_valid(race_card):
		for r in 2:
			var i: int = predictions[r]["index"]
			if i >= 0:
				_dashed_line(race_card.position, robots[r].position + robots[r].memory_pos(i), Color("eeb050"), 4.0)

	for r in 2:
		_draw_stars(r)
		if signs_up:
			_draw_sign(r)

	if phase == Phase.DONE:
		var line: String = TEXT[lang]["more"]
		_arc_text(line, 400.0, PI / 2 + phase_time * 0.12, 34, Color("5d4037"))
		_arc_text(line, 400.0, -PI / 2 + phase_time * 0.12, 34, Color("5d4037"))


## The robot's answer on a round sign held out on its outer side.
func _draw_sign(r: int) -> void:
	var robot := robots[r]
	var out := (robot.position - CENTRE).normalized()
	var p := robot.position + out * SIGN_OUT
	var pop := clampf(step_time / 0.2, 0.0, 1.0) if step == "sign" else 1.0
	var s := 0.62 * pop
	var right := true
	if step == "next":
		right = predictions[r]["label"] == race_card.item["apple"] if is_instance_valid(race_card) else true
		if not right:
			p += out.orthogonal() * sin(time * 30.0) * 4.0 * maxf(0.0, 1.0 - step_time)
	draw_line(robot.position + out * (Robot.BODY_R - 4), p, Color("9c7b62"), 6.0)
	draw_circle(p, 38.0 * pop, Color("fffaf2"))
	var rim := Color("c9b8a4")
	if step == "next":
		rim = Color("6fa866") if right else Color("eeb050")
	draw_arc(p, 38.0 * pop, 0, TAU, 40, rim, 5.0)
	_draw_apple_sign(p, s, predictions[r]["label"])


## One star place per race card, on the robot's inner side: gold for a right answer, an outline for a wrong one.
func _draw_stars(r: int) -> void:
	if star_total == 0:
		return
	var robot := robots[r]
	var out := (robot.position - CENTRE).normalized()
	var base := robot.position - out * STAR_IN
	var across := out.orthogonal()   # left to right for the kids standing on this robot's side
	for i in star_total:
		var p := base + across * ((i - (star_total - 1) / 2.0) * 32.0)
		if i < stars[r].size():
			if stars[r][i]:
				_star(p, 15.0, Color("f5c242"), true)
			else:
				_star(p, 13.0, Color("b0a08c"), false)
		else:
			_star(p, 11.0, Color(0.69, 0.63, 0.55, 0.35), false)


func _star(p: Vector2, r: float, col: Color, filled: bool) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var rad := r if k % 2 == 0 else r * 0.45
		pts.append(p + Vector2.from_angle(-PI / 2 + k * PI / 5) * rad)
	if filled:
		draw_colored_polygon(pts, col)
	else:
		pts.append(pts[0])
		draw_polyline(pts, col, 3.0)
