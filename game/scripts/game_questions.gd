extends "res://scripts/play_level.gd"
## Game 8: "Yes or no?" (decision trees: AI can ask questions to decide).
## Theme: a rock pool. Sea animals swim out of a cave at the top, past the robot, along water channels. At each fork
## sits a question stone ("has fins?", "has legs?", "has claws?", "has stripes?", "has points?"): a yes goes along the
## channel marked with a tick, a no along the one marked with a cross. Each little pool at the end wants one animal.
##
## Level 1: one fork (the robot asks). Kids drag a question stone onto it so the fish and the crabs reach their pools.
## Level 2: two forks, three animals (starfish, crab, fish): two questions.
## Level 3: the robot asks its own questions. Kids drag one of each animal into the pool they want it in. The robot
##          finds the questions that fit their examples (it tries every question and keeps the one that splits them
##          best), then the animals swim. If no question fits the kids' choice, some go wrong: try another way.
## Each time every fork has a question, the animals swim. All in the right pools: the level is won.
##
## Every run picks new animals from the whole sea set (the user, 23 Dec 2026: "make each level randomize for their
## challanges and increase their difficulty by level"): 2 animals in level 1, 3 in level 2, 4 in level 3. Only animals
## the questions answer clearly are used, and a pick is kept only if the forks can sort it (random_pools, random_examples).
## The swim order is shuffled. `fixed = true` (set before adding the level) plays the old hand-made pools (LEVELS).

const PieceScript := preload("res://scripts/piece.gd")

const QUESTIONS: Array[String] = ["fins", "legs", "claws", "stripes", "points"]
const CAVE := Vector2(540, 150)
const SWIM_SPEED := 300.0
const RELEASE_GAP := 0.9
const SLOT_R := 70.0           # a stone let go this close to a fork goes on it
const TRAY_R := 412.0
const POOL_R := 62.0
## Each level: forks (id -> [where, yes child, no child]; a child is a fork id or a pool number), pools
## (where, wanted kind; "" in level 3 until the kids choose), and the animals that swim (in order).
const LEVELS := {
	1: {"forks": {"root": [Vector2(540, 540), 0, 1]},
		"pools": [[Vector2(250, 540), "fish"], [Vector2(830, 540), "crab"]],
		"swim": ["fish", "crab", "crab", "fish"]},
	2: {"forks": {"root": [Vector2(540, 540), 0, "b"], "b": [Vector2(790, 540), 1, 2]},
		"pools": [[Vector2(250, 540), "starfish"], [Vector2(905, 385), "crab"], [Vector2(905, 695), "fish"]],
		"swim": ["fish", "starfish", "crab", "fish", "crab", "starfish"]},
	3: {"forks": {"root": [Vector2(540, 540), "a", "b"], "a": [Vector2(290, 540), 0, 1], "b": [Vector2(790, 540), 2, 3]},
		"pools": [[Vector2(175, 385), ""], [Vector2(175, 695), ""], [Vector2(905, 385), ""], [Vector2(905, 695), ""]],
		"swim": ["fish", "crab", "octopus", "starfish", "crab", "fish", "starfish", "octopus"]},
}
const EXAMPLES_3: Array[String] = ["fish", "crab", "octopus", "starfish"]

const TEXT := {
	"en": {"learned": "The robot asks yes-or-no questions to decide."},
	"ms": {"learned": "Robot bertanya soalan ya atau tidak untuk membuat keputusan."},
	"zh": {"learned": "机器人问“是”或“不是”的问题来做决定。"},
}

var forks := {}            # id -> {pos, yes, no, stone (piece or null), flip}
var pools: Array = []      # [pos, wanted kind]
var stones: Array[PieceScript] = []
var examples: Array[Card] = []   # level 3: one of each animal for kids to put in a pool
var swimmers: Array = []   # {kind, item, path: Array[Vector2], at: int, pos, pool, done}
var swimming := false
var released := 0
var release_at := 0.0
var result := ""           # "", "right", "wrong"
var result_at := 0.0
var settle := 0.0          # seconds the forks have all been full and untouched
var thinking := 0.0        # level 3: the robot is choosing its questions
var need_change := false   # level 3: its questions didn't work; it waits for the kids to move an animal
var fixed := false         # true: the old hand-made pools, swim orders and examples (the tests use this)
var swim_order: Array = [] # the animals that swim this level, in order
var example_kinds: Array = []   # level 3: the animals the kids place


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	var lv: Dictionary = LEVELS[n]
	forks.clear()
	for id in lv["forks"]:
		var f: Array = lv["forks"][id]
		forks[id] = {"pos": f[0], "yes": f[1], "no": f[2], "stone": null, "flip": false}
	pools = []
	for p in lv["pools"]:
		pools.append([p[0], p[1]])
	if fixed:
		swim_order = (lv["swim"] as Array).duplicate()
		example_kinds = EXAMPLES_3.duplicate()
	else:
		var kinds: Array = random_examples() if n == 3 else random_pools(n)
		if n < 3:
			for i in kinds.size():
				pools[i][1] = kinds[i]
		example_kinds = kinds
		swim_order = []
		for k in kinds:
			swim_order.append_array([k, k])
		swim_order.shuffle()
	for s in stones:
		s.queue_free()
	stones.clear()
	for i in QUESTIONS.size():
		var s := PieceScript.new()
		s.kind = QUESTIONS[i]
		s.painter = _paint_stone
		s.slot = -1
		s.home = tray_pos(i)
		s.position = s.home
		add_child(s)
		stones.append(s)
	for c in examples:
		c.queue_free()
	examples.clear()
	if n == 3:
		for i in example_kinds.size():
			var c := _new_card(Items.make(example_kinds[i]), CAVE + Vector2((i - 1.5) * 128.0, 40.0))
			c.target_scale = 0.85
			c.belt_angle = -1.0     # not in a pool yet
			examples.append(c)
	_stop_swim()
	thinking = 0.0
	need_change = false


func tray_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(PI / 2.0 + (i - 2) * 0.27) * TRAY_R


## Where a fork's stone sits: just beside the fork, towards the cave, so the animals' way stays clear.
func stone_pos(id: String) -> Vector2:
	var p: Vector2 = forks[id]["pos"]
	return p + Vector2(92, -138) if id == "root" else p + Vector2(0, -88)


## The clue answer: yes if the animal clearly has it.
static func answer(kind: String, q: String) -> bool:
	var clues: Array = Things.KINDS[kind]["clues"]
	return clues[QUESTIONS.find(q)] >= 0.75


func child_pos(child) -> Vector2:
	return forks[child]["pos"] if child is String else pools[child][0]


## The way an animal swims, and the pool it ends in.
func route(kind: String) -> Array:
	var path: Array[Vector2] = [CAVE]
	var id = "root"
	while id is String:
		var f: Dictionary = forks[id]
		path.append(f["pos"])
		var yes: bool = answer(kind, f["stone"].kind) != f["flip"]
		id = f["yes"] if yes else f["no"]
	path.append(pools[id][0])
	return [path, id]


func all_forks_full() -> bool:
	for id in forks:
		if forks[id]["stone"] == null:
			return false
	return true


func pools_chosen() -> bool:
	for p in pools:
		if p[1] == "":
			return false
	return true


# ---------------------------------------------------------------- random animals each run

## Sea animals the questions answer clearly: every clue is a clear yes (0.75 or more) or a clear no (0.3 or less).
## (Jellyfish "legs" 0.5 is neither, so it never swims here.)
static func clear_kinds() -> Array:
	var out: Array = []
	for k in Things.SETS["sea"]:
		var ok := true
		for v in Things.KINDS[k]["clues"]:
			if v > 0.3 and v < 0.75:
				ok = false
		if ok:
			out.append(k)
	return out


## A question whose tick (yes) side takes every kind in `yes` and whose cross side takes every kind in `no`; "" if none.
## Kids can't flip a stone, so the yes side must be the tick.
static func splitter(yes: Array, no: Array) -> String:
	for q in QUESTIONS:
		var ok := true
		for k in yes:
			ok = ok and answer(k, q)
		for k in no:
			ok = ok and not answer(k, q)
		if ok:
			return q
	return ""


## Levels 1 and 2: the animals for the pools, in pool order, picked at random so the kids' stones can sort them.
## Level 1: pool 0 is the tick side of the one fork. Level 2: pool 0 the root's tick, pools 1 and 2 the second fork's.
static func random_pools(n: int) -> Array:
	var pool := clear_kinds()
	for t in 400:
		pool.shuffle()
		var pick: Array = pool.slice(0, n + 1)
		if n == 1 and splitter([pick[0]], [pick[1]]) != "":
			return pick
		if n == 2 and splitter([pick[0]], [pick[1], pick[2]]) != "" and splitter([pick[1]], [pick[2]]) != "":
			return pick
	return ["fish", "crab"] if n == 1 else ["starfish", "crab", "fish"]


## Can the robot sort these four, with pools 0..3 holding kinds[0..3]? (Root: 0 and 1 against 2 and 3; then each pair.)
static func robot_can_sort(kinds: Array) -> bool:
	return best_question(kinds, [true, true, false, false])[2] == 4 \
		and best_question(kinds.slice(0, 2), [true, false])[2] == 2 \
		and best_question(kinds.slice(2, 4), [true, false])[2] == 2


## How many of the ways to put four animals in the four pools the robot can sort.
static func ways_that_work(kinds: Array) -> int:
	var n := 0
	for a in 4:
		for b in 4:
			for c in 4:
				for d in 4:
					if a != b and a != c and a != d and b != c and b != d and c != d:
						if robot_can_sort([kinds[a], kinds[b], kinds[c], kinds[d]]):
							n += 1
	return n


## Level 3: four animals for the kids to place. Some ways of placing them must work and some must not, so trying
## another way is part of the game.
static func random_examples() -> Array:
	var pool := clear_kinds()
	for t in 400:
		pool.shuffle()
		var pick: Array = pool.slice(0, 4)
		var w := ways_that_work(pick)
		if w > 0 and w < 24:
			return pick
	return EXAMPLES_3.duplicate()


# ---------------------------------------------------------------- the robot's own questions (level 3)

## The question that best splits `kinds` into the ones wanted on the yes side and the rest, and whether to flip it
## (tick on the other branch). Returns [question, flip, how many it gets right].
static func best_question(kinds: Array, want_yes: Array) -> Array:
	var best := [QUESTIONS[0], false, -1]
	for q in QUESTIONS:
		for flip in [false, true]:
			var right := 0
			for i in kinds.size():
				if (answer(kinds[i], q) != flip) == want_yes[i]:
					right += 1
			if right > best[2]:
				best = [q, flip, right]
	return best


## Pools 0 and 1 are on the root's yes side, 2 and 3 on its no side; within each side, the first is yes.
func _robot_chooses() -> void:
	var kinds: Array = []
	var pool_of: Array = []
	for i in pools.size():
		kinds.append(pools[i][1])
		pool_of.append(i)
	var plan := {"root": best_question(kinds, pool_of.map(func(p): return p < 2)),
		"a": best_question(kinds.slice(0, 2), [true, false]),
		"b": best_question(kinds.slice(2, 4), [true, false])}
	for id in plan:
		var s := _stone(plan[id][0])
		_put(s, id)
		forks[id]["flip"] = plan[id][1]


func _stone(q: String) -> PieceScript:
	for s in stones:
		if s.kind == q and s.slot == -1:
			return s
	# The same question twice: make another stone for it.
	var s := PieceScript.new()
	s.kind = q
	s.painter = _paint_stone
	s.slot = -1
	s.home = CENTRE
	s.position = CENTRE
	add_child(s)
	stones.append(s)
	return s


# ---------------------------------------------------------------- stones

func _put(s: PieceScript, id: String) -> void:
	var old = forks[id]["stone"]
	if old != null and old != s:
		old.slot = -1
	for k in forks:
		if forks[k]["stone"] == s:
			forks[k]["stone"] = null
	forks[id]["stone"] = s
	forks[id]["flip"] = false
	s.slot = forks.keys().find(id)
	Sfx.play("drop")


func _fork_near(p: Vector2) -> String:
	for id in forks:
		if p.distance_to(stone_pos(id)) <= SLOT_R or p.distance_to(forks[id]["pos"]) <= SLOT_R:
			return id
	return ""


func _pool_near(p: Vector2) -> int:
	for i in pools.size():
		if p.distance_to(pools[i][0]) <= POOL_R + 30.0:
			return i
	return -1


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage != "play" or swimming or thinking > 0.0:
		return out
	if level_no < 3:
		for s in stones:
			out.append(s)
	else:
		for c in examples:
			out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	settle = 0.0
	if c is PieceScript:
		var s := c as PieceScript
		var id := _fork_near(c.target_pos)
		if id != "":
			_put(s, id)
		else:
			for k in forks:
				if forks[k]["stone"] == s:
					forks[k]["stone"] = null
			s.slot = -1
		return
	# Level 3: an example animal into a pool (one per pool).
	var i := _pool_near(c.target_pos)
	for p in pools:
		if p[1] == c.item["kind"]:
			p[1] = ""
	if i >= 0:
		for other in examples:
			if other != c and other.belt_angle == i:
				other.belt_angle = -1.0
		pools[i][1] = c.item["kind"]
		c.belt_angle = i
		Sfx.play("drop")
	else:
		c.belt_angle = -1.0
	need_change = false
	for s in stones:   # the robot will choose again
		s.slot = -1
	for k in forks:
		forks[k]["stone"] = null


func _play_progress() -> bool:
	return result != "" or all_forks_full()


func _play_step(delta: float) -> void:
	# Stones and examples sit where they belong unless held.
	for s in stones:
		if s.state == "belt":
			s.target_pos = s.home
			for id in forks:
				if forks[id]["stone"] == s:
					s.target_pos = stone_pos(id)
			s.target_rot = 0.0
	for i in examples.size():
		var c := examples[i]
		if c.state == "belt":
			c.target_pos = pools[int(c.belt_angle)][0] if c.belt_angle >= 0.0 else CAVE + Vector2((i - 1.5) * 128.0, 40.0)
			c.target_rot = 0.0
	if level_no == 3 and not swimming and not need_change and pools_chosen() and not all_forks_full() and not _any_held():
		if thinking <= 0.0:
			thinking = 1.2
			robot.set_mood("think", 1.2)
		thinking -= delta
		if thinking <= 0.0:
			thinking = 0.0
			_robot_chooses()
	if not swimming and result == "" and all_forks_full() and not _any_held():
		settle += delta
		if settle > 0.8:
			_start_swim()
	if swimming:
		_swim(delta)
	if result != "" and time - result_at > 2.0:
		if result == "right":
			_level_won()
		_stop_swim()


func _start_swim() -> void:
	swimming = true
	swimmers.clear()
	released = 0
	release_at = time - RELEASE_GAP
	settle = 0.0
	robot.set_mood("think", 0.6)


func _stop_swim() -> void:
	swimming = false
	swimmers.clear()
	result = ""
	settle = 0.0


func _swim(delta: float) -> void:
	var order: Array = swim_order
	if released < order.size() and time - release_at >= RELEASE_GAP:
		release_at = time
		var kind: String = order[released]
		var r := route(kind)
		swimmers.append({"kind": kind, "item": Items.make(kind), "path": r[0], "at": 1, "pos": CAVE, "pool": r[1], "done": false})
		released += 1
	var all_done := released >= order.size()
	for s in swimmers:
		if s["done"]:
			continue
		all_done = false
		var target: Vector2 = s["path"][s["at"]]
		s["pos"] = (s["pos"] as Vector2).move_toward(target, SWIM_SPEED * delta)
		if s["pos"].distance_to(target) < 1.0:
			s["at"] += 1
			if s["at"] >= s["path"].size():
				s["done"] = true
				var ok: bool = pools[s["pool"]][1] == s["kind"]
				if ok:
					Sfx.play("drop")
				else:
					robot.set_mood("oops", 0.6)
	if swimmers.size() > 0:
		robot.look_at_pos = swimmers[-1]["pos"]
	if all_done and result == "":
		var all_right := true
		for s in swimmers:
			if pools[s["pool"]][1] != s["kind"]:
				all_right = false
		result = "right" if all_right else "wrong"
		result_at = time
		robot.set_mood("happy" if all_right else "think", 1.0)
		if not all_right:
			# Take the stones off the forks so kids can try again (level 3: rearrange the animals).
			if level_no == 3:
				need_change = true
				for k in forks:
					forks[k]["stone"] = null
				while stones.size() > QUESTIONS.size():
					stones.pop_back().queue_free()
				for s2 in stones:
					s2.slot = -1


# ---------------------------------------------------------------- drawing
# Theme: a rock pool (as on the start map: teal rim, a white question stone at a fork, a fish one way, a crab the
# other). Teal water inside a ring of rocks on sand, shells and seaweed on the sand, a rocky cave, channels with
# round ends, rock-rimmed pools. Each level is a different time of the tide (LOOKS): morning, sunny midday, evening;
# the teal stays. Only the animals, the waiting glow on an empty fork and the stones move.

const TEAL := Color("6fb7c4")       # game 8's colour on the start map
const LOOKS := [
	{"water": Color("d4ecee"), "deep": Color("c3e3e8"), "sand": Color("f1e3c6"), "rock": Color("b9aa9a")},
	{"water": Color("d0eef0"), "deep": Color("b9e2e8"), "sand": Color("f5e6c2"), "rock": Color("c2ae96")},
	{"water": Color("d6e3ef"), "deep": Color("c5d6e8"), "sand": Color("e8dccb"), "rock": Color("a99f9a")},
]
const ROCK_RING := 482.0
const BUBBLES := [Vector2(330, 300), Vector2(760, 250), Vector2(420, 840), Vector2(680, 880), Vector2(190, 560),
	Vector2(880, 560)]
const SHELLS := [0.35, 1.2, 2.05, 2.75, 3.6, 4.35, 5.25]      # angles round the sand
const WEEDS := [0.8, 1.65, 2.4, 3.25, 4.0, 5.65]


func _look() -> Dictionary:
	return LOOKS[clampi(level_no - 1, 0, LOOKS.size() - 1)]


func _draw() -> void:
	var lk := _look()
	draw_table(lk["sand"])
	# Sand, then the water inside a ring of rounded rocks.
	draw_circle(CENTRE, ROCK_RING - 4.0, lk["water"])
	draw_circle(CENTRE, 300.0, Color(lk["deep"], 0.55))
	draw_circle(CENTRE, 200.0, Color(lk["deep"], 0.5))
	draw_arc(CENTRE, ROCK_RING + 2.0, 0, TAU, 160, Color(0, 0, 0, 0.05), 30.0)
	draw_arc(CENTRE, ROCK_RING, 0, TAU, 160, lk["rock"], 22.0)
	for k in 84:
		var a := k * TAU / 84.0
		var big := 13.0 + 3.0 * sin(k * 2.3)
		var rp := CENTRE + Vector2.from_angle(a) * (ROCK_RING + 3.0 * sin(k * 1.7))
		draw_circle(rp, big, lk["rock"].lightened(0.05 * sin(k * 3.1)))
		draw_circle(rp + Vector2(-big * 0.3, -big * 0.35), big * 0.25, Color(1, 1, 1, 0.18))
	# Shells and seaweed on the sand, upright for the nearest side.
	for a in SHELLS:
		var sp := CENTRE + Vector2.from_angle(a) * 513.0
		draw_set_transform(sp, facing(sp), Vector2.ONE)
		_shell(Color("f6c9a8") if int(a * 10.0) % 2 == 0 else Color("fbe3d6"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for a in WEEDS:
		var wp := CENTRE + Vector2.from_angle(a) * 455.0
		draw_set_transform(wp, facing(wp) + PI, Vector2.ONE)
		_weed()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# A few still bubbles.
	for b in BUBBLES:
		draw_arc(b, 9.0, 0, TAU, 20, Color(1, 1, 1, 0.65), 2.5)
		draw_circle(b + Vector2(-3, -3), 2.2, Color(1, 1, 1, 0.7))
	# The cave: a rocky arch with a dark inside.
	draw_circle(CAVE + Vector2(0, 5), 68.0, Color(0, 0, 0, 0.06))
	for k in 9:
		var cp := CAVE + Vector2.from_angle(PI + k * PI / 8.0) * 58.0
		draw_circle(cp, 22.0 + 4.0 * sin(k * 2.1), lk["rock"])
	draw_circle(CAVE, 62.0, lk["rock"])
	draw_circle(CAVE + Vector2(0, 8), 44.0, Color("5e534c"))
	draw_circle(CAVE + Vector2(0, 14), 32.0, Color("4f4640"))
	draw_circle(CAVE + Vector2(-34, -30), 8.0, Color(1, 1, 1, 0.25))
	# Channels: cave to the robot, then each fork to its children, with a tick (yes) and a cross (no).
	_channel(CAVE, forks["root"]["pos"])
	for id in forks:
		var f: Dictionary = forks[id]
		_channel(f["pos"], child_pos(f["yes"]))
		_channel(f["pos"], child_pos(f["no"]))
	for id in forks:
		var f: Dictionary = forks[id]
		var yes_to := child_pos(f["yes"])
		var no_to := child_pos(f["no"])
		var tick_at: Vector2 = f["pos"].lerp(yes_to if not f["flip"] else no_to, 0.5)
		var cross_at: Vector2 = f["pos"].lerp(no_to if not f["flip"] else yes_to, 0.5)
		_draw_tick(tick_at)
		_draw_cross(cross_at)
		if id != "root":
			draw_circle(f["pos"], 34.0, TEAL.lightened(0.45))
			draw_circle(f["pos"], 26.0, TEAL.lightened(0.62))
		if f["stone"] == null:
			draw_circle(stone_pos(id), 38.0, Color(1, 1, 1, 0.3))
			draw_arc(stone_pos(id), 42.0 + 3.0 * sin(time * 3.0), 0, TAU, 32, Color("eeb050"), 4.0)
	# The pools: rock-rimmed, with a shine; the animal each one wants, faintly.
	for i in pools.size():
		var p: Vector2 = pools[i][0]
		draw_circle(p + Vector2(0, 4), POOL_R + 12.0, Color(0, 0, 0, 0.06))
		draw_circle(p, POOL_R + 8.0, lk["rock"])
		for k in 16:
			var rp := p + Vector2.from_angle(k * TAU / 16.0) * (POOL_R + 6.0)
			draw_circle(rp, 7.0 + 2.0 * sin(k * 2.7), lk["rock"].lightened(0.04 * sin(k * 1.9)))
		draw_circle(p, POOL_R, TEAL.lightened(0.38))
		draw_circle(p, POOL_R - 12.0, TEAL.lightened(0.5))
		draw_arc(p, POOL_R - 10.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.6), 4.0)
		if pools[i][1] != "":
			Items.draw(self, Things.KINDS[pools[i][1]].merged({"kind": pools[i][1], "size": 1.0}), p, 30.0)
			draw_circle(p, POOL_R - 4.0, Color(TEAL.lightened(0.5), 0.45))
		else:
			_dashed_ring(p, POOL_R - 8.0, Color(1, 1, 1, 0.75))
	for s in swimmers:
		Items.draw(self, s["item"], s["pos"], 30.0)
		if s["done"] and pools[s["pool"]][1] != s["kind"]:
			draw_circle(s["pos"] + Vector2(26, -24), 13.0, Color(0, 0, 0, 0.06))
			draw_circle(s["pos"] + Vector2(26, -26), 13.0, Color("eeb050"))
			draw_string(ThemeDB.fallback_font, s["pos"] + Vector2(15, -18), "?", HORIZONTAL_ALIGNMENT_CENTER, 22, 22, Color.WHITE)
	# The question tray: shallow dips in the water where the stones wait.
	for i in QUESTIONS.size():
		draw_circle(tray_pos(i), 46.0, Color(TEAL, 0.14))
		draw_circle(tray_pos(i), 42.0, Color(1, 1, 1, 0.3))
	draw_level_dots(150.0)
	draw_ripples()


func _dashed_ring(c: Vector2, r: float, col: Color) -> void:
	for k in 18:
		var a := k * TAU / 18.0
		draw_arc(c, r, a, a + TAU / 36.0, 4, col, 3.0)


## A little fan shell, drawn round (0, 0) in its own turn.
func _shell(col: Color) -> void:
	var pts := PackedVector2Array([Vector2(0, 8)])
	for j in 9:
		pts.append(Vector2.from_angle(PI + j * PI / 8.0) * 13.0 + Vector2(0, 2))
	draw_colored_polygon(pts, col)
	for j in 4:
		draw_line(Vector2(0, 7), Vector2.from_angle(PI + (j + 0.5) * PI / 4.0) * 11.0 + Vector2(0, 2), col.darkened(0.12), 1.5)
	draw_circle(Vector2(0, 8), 3.0, col.darkened(0.08))


## A soft frond of seaweed, growing up from (0, 0) in its own turn.
func _weed() -> void:
	var col := Color("8cc084")
	for k in 3:
		var pts := PackedVector2Array()
		for j in 6:
			pts.append(Vector2((k - 1) * 9.0 + sin(j * 1.3 + k) * 5.0, -j * 8.0))
		draw_polyline(pts, col.darkened(0.08 * k), 5.0)
		draw_circle(pts[pts.size() - 1], 2.5, col.darkened(0.08 * k))


## A water channel: a soft teal edge, a lighter middle, and round ends so joints look smooth.
func _channel(a: Vector2, b: Vector2) -> void:
	var edge := TEAL.lightened(0.45)
	var mid := TEAL.lightened(0.62)
	draw_line(a, b, edge, 46.0)
	draw_circle(a, 23.0, edge)
	draw_circle(b, 23.0, edge)
	draw_line(a, b, mid, 30.0)
	draw_circle(a, 15.0, mid)
	draw_circle(b, 15.0, mid)


func _draw_tick(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 3), 17.0, Color(0, 0, 0, 0.07))
	draw_circle(p, 17.0, Color("fffaf2"))
	draw_polyline(PackedVector2Array([p + Vector2(-8, 0), p + Vector2(-2, 7), p + Vector2(9, -7)]), Color("6fa866"), 4.0)


func _draw_cross(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 3), 17.0, Color(0, 0, 0, 0.07))
	draw_circle(p, 17.0, Color("fffaf2"))
	draw_line(p + Vector2(-7, -7), p + Vector2(7, 7), Color("e27d8c"), 4.0)
	draw_line(p + Vector2(-7, 7), p + Vector2(7, -7), Color("e27d8c"), 4.0)


## A question stone: a round white pebble with a soft rim, a shine, and a picture of the clue (as on the start map).
func _paint_stone(ci: CanvasItem, lift: float) -> void:
	var piece := ci as PieceScript
	ci.draw_circle(Vector2(0, 4 + 8 * lift), 38.0, Color(0, 0, 0, 0.08))
	ci.draw_circle(Vector2.ZERO, 38.0, Color("fffaf2"))
	ci.draw_arc(Vector2.ZERO, 35.0, 0, TAU, 32, Color("c9b8a4"), 3.5)
	ci.draw_arc(Vector2.ZERO, 28.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.9), 4.0)
	var ink := Color("6b5a50")
	match piece.kind:
		"fins":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-16, 12), Vector2(6, -18), Vector2(16, 12)]), Color("6f8fc4"))
		"legs":
			for k in 4:
				var x := -15.0 + k * 10.0
				ci.draw_polyline(PackedVector2Array([Vector2(x, -14), Vector2(x + 4, -4), Vector2(x - 2, 6), Vector2(x + 3, 16)]), Color("c497d6"), 4.0)
		"claws":
			ci.draw_arc(Vector2(0, 2), 15.0, -2.6, 0.5, 16, Color("e9684b"), 7.0)
			ci.draw_arc(Vector2(0, 2), 15.0, 1.2, 2.2, 8, Color("e9684b"), 7.0)
		"stripes":
			ci.draw_circle(Vector2.ZERO, 18.0, Color("f08a4b"))
			for x in [-8.0, 0.0, 8.0]:
				ci.draw_line(Vector2(x, -15), Vector2(x, 15), ink, 3.0)
		_:
			var pts := PackedVector2Array()
			for j in 10:
				pts.append(Vector2.from_angle(j * PI / 5.0 - PI / 2.0) * (20.0 if j % 2 == 0 else 8.0))
			ci.draw_colored_polygon(pts, Color("f5c242"))
