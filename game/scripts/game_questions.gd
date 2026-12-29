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
## challanges and increase their difficulty by level"): 2 animals in level 1, 3 in level 2, 4 in level 3 (and in the
## top stage, stage 4 again and again, 4 the robot can sort only a few ways, HARD_WAYS, each swimming three times). Only animals
## the questions answer clearly are used, and a pick is kept only if the forks can sort it (random_pools, random_examples).
## The swim order is shuffled. `fixed = true` (set before adding the level) plays the old hand-made pools (LEVELS).
##
## 1 to 4 players (docs/PLAYERS-PLAN.md): the rock pool, its forks and the robot stay shared in the middle. With 2 to 4
## players each kid gets their own share of the pieces in the slice in front of them, upright for them: the question
## stones in levels 1 and 2 (5 stones dealt out), the example animals in level 3 (4 dealt out). Their spots keep clear
## of the cave, the pools, the forks and the channels. With 1 player the stones wait in the tray at the bottom, and
## in level 3 the example animals wait near the bottom too (dealt like seat 1's share), in reach of the kid.
##
## Stays put (the user, 24 Dec 2026: kids are small and the table is big, so they relay things through the middle,
## "it will encourage team work"): a stone or an animal let go on open water stays where it was let go, for anyone to
## pick up and carry on (`resting`, the newest RESTING_MAX). It is nudged off the robot, the cave, the pools, the forks
## and the channels, so it never hides a swimming animal or a tap spot. Let go on its own home (HOME_SNAP), it goes home.
##
## Team play, 2 to 4 players (the user, 24 Dec 2026: "both": pass to each other, and everyone has a part; a level ends
## only when every kid's part is done):
## - Levels 1 and 2: every kid also gets their own sea animals, one of each kind that swims this level (`team`), in
##   their own corner. Their part: carry all their animals into the cave (CAVE_DROP). The cave is at the top, so kids
##   far from it pass their animals through the middle (let go on open water, an animal stays for the next kid). Each
##   kid has a light on the rocks in front of them (Players.draw_part_lights), lit once all their animals are in the
##   cave. The animals swim, in the order they went in, only when every fork has a stone and every light is on.
##   The stones are still dealt out (each kid different ones), and the stones that sort the animals go to different
##   kids (`_deal`), so the question one kid needs is often on someone else's side.
## - Level 3: a kid's light is lit once their example animals are in pools; the robot only thinks when all are lit.
##   Its own stones wait inside the robot (not in a tray in someone's corner) and come out onto the forks.
## - With 3 to 4 players the shells, seaweed and bubbles are left out, so each kid's corner reads clearly.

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
const HARD_WAYS := 8   # the top stage: the robot can sort its four animals in at most this many of the 24 ways
## Team play (2 to 4 players): the same tree drawn smaller, nearer the middle, so a ring of open water inside the
## rocks is free all round for every kid's own row of pieces (RIM_ROW). Each fork's stone sits on its outer side.
const CAVE_TEAM := Vector2(540, 270)
const LEVELS_TEAM := {
	1: {"forks": {"root": Vector2(540, 540)}, "pools": [Vector2(300, 540), Vector2(780, 540)]},
	2: {"forks": {"root": Vector2(540, 540), "b": Vector2(720, 540)},
		"pools": [Vector2(300, 540), Vector2(800, 400), Vector2(800, 680)]},
	3: {"forks": {"root": Vector2(540, 540), "a": Vector2(360, 540), "b": Vector2(720, 540)},
		"pools": [Vector2(280, 400), Vector2(280, 680), Vector2(800, 400), Vector2(800, 680)]},
}
const RIM_ROW := 418.0       # team play: the ring each kid's row of pieces sits on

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
var swims := 0             # swims this level (the guided round teaches until the first)
var swum_wrong := ""       # the forks' stones (_forks_key) when the animals last swam wrong: not again until they change
var thinking := 0.0        # level 3: the robot is choosing its questions
var need_change := false   # level 3: its questions didn't work; it waits for the kids to move an animal
var fixed := false         # true: the old hand-made pools, swim orders and examples (the tests use this)
var swim_order: Array = [] # the animals that swim this level, in order
var example_kinds: Array = []   # level 3: the animals the kids place
var example_home: Array[Vector2] = []   # level 3: where each example waits until it is put in a pool
var home_rot := {}         # piece -> its turn while it waits at home (upright for the kid whose slice it is in)
var seat_of_piece := {}    # piece -> the seat (player) whose slice it waits in
var resting: Array[Card] = []   # stones and animals let go on open water, oldest first (RESTING_MAX)
var rest_at := {}          # piece -> where it rests
var cave := CAVE           # where the animals come out (CAVE_TEAM in team play)
var team: Array[Card] = []  # 2 to 4 players, levels 1 and 2: every kid's own sea animals to carry into the cave
var team_seat := {}        # animal card -> its kid's seat
var team_home := {}        # animal card -> where it waits in its kid's corner
var in_cave := {}          # animal card -> true once it is in the cave
var sent: Array = []       # the kinds carried into the cave, in order (they swim in this order)


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	var lv: Dictionary = LEVELS[n]
	forks.clear()
	var team_geo := Players.count > 1
	cave = CAVE_TEAM if team_geo else CAVE
	for id in lv["forks"]:
		var f: Array = lv["forks"][id]
		var at: Vector2 = LEVELS_TEAM[n]["forks"][id] if team_geo else f[0]
		forks[id] = {"pos": at, "yes": f[1], "no": f[2], "stone": null, "flip": false}
	pools = []
	for i in lv["pools"].size():
		var p: Array = lv["pools"][i]
		pools.append([LEVELS_TEAM[n]["pools"][i] if team_geo else p[0], p[1]])
	if fixed:
		swim_order = (lv["swim"] as Array).duplicate()
		example_kinds = EXAMPLES_3.duplicate()
	else:
		var kinds: Array = random_examples(top) if n == 3 else random_pools(n)
		if n < 3:
			for i in kinds.size():
				pools[i][1] = kinds[i]
		example_kinds = kinds
		swim_order = []
		for k in kinds:
			swim_order.append_array([k, k, k] if top else [k, k])   # the top stage: a longer swim
		swim_order.shuffle()
	resting.clear()
	rest_at.clear()
	for s in stones:
		s.queue_free()
	stones.clear()
	home_rot.clear()
	seat_of_piece.clear()
	for i in QUESTIONS.size():
		var s := PieceScript.new()
		s.kind = QUESTIONS[i]
		s.painter = _paint_stone
		s.look = _stone_look
		s.slot = -1
		s.home = tray_pos(i)
		s.position = s.home
		add_child(s)
		stones.append(s)
	for c in examples:
		c.queue_free()
	examples.clear()
	example_home.clear()
	for i in example_kinds.size() if n == 3 else 0:
		example_home.append(cave + Vector2((i - 1.5) * 128.0, 40.0))
	for c in team:
		c.queue_free()
	team.clear()
	team_seat.clear()
	team_home.clear()
	in_cave.clear()
	sent.clear()
	if Players.count > 1:
		_deal_rows(n)   # team play: every kid's own row of pieces at the water's edge (and their animals)
	elif n == 3:
		_deal(n)
	if Players.count > 1 and n == 3:
		for st in stones:   # the robot's own stones wait inside it, not in a tray in someone's corner
			st.home = CENTRE
			st.position = CENTRE
			st.scale = Vector2.ONE * 0.05   # (level 3 with 1 player: the animals wait near the bottom, in the kid's reach)
	if n == 3:
		for i in example_kinds.size():
			var c := _new_card(Items.make(example_kinds[i]), example_home[i])
			c.target_scale = TEAM_SCALE if Players.count > 1 else 0.85
			c.belt_angle = -1.0     # not in a pool yet
			c.rotation = home_rot.get(i, 0.0)
			examples.append(c)
	if team_mode():
		swim_order = []   # filled as the kids carry their animals into the cave
	_stop_swim()
	thinking = 0.0
	need_change = false
	swims = 0
	swum_wrong = ""


func tray_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(PI / 2.0 + (i - 2) * 0.27) * TRAY_R


## Where a fork's stone sits: just beside the fork, towards the cave, so the animals' way stays clear.
func stone_pos(id: String) -> Vector2:
	var p: Vector2 = forks[id]["pos"]
	if id == "root":
		return p + Vector2(92, -138)
	if Players.count > 1:   # team play: on the fork's outer side, between its two channels
		return p + Vector2(88.0 * signf(p.x - CENTRE.x), 0)
	return p + Vector2(0, -88)


## The clue answer: yes if the animal clearly has it.
static func answer(kind: String, q: String) -> bool:
	var clues: Array = Things.KINDS[kind]["clues"]
	return clues[QUESTIONS.find(q)] >= 0.75


func child_pos(child) -> Vector2:
	return forks[child]["pos"] if child is String else pools[child][0]


## The way an animal swims, and the pool it ends in.
func route(kind: String) -> Array:
	var path: Array[Vector2] = [cave]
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


# ---------------------------------------------------------------- 2 to 4 players

const STONE_R := 38.0
const RESTING_MAX := 6        # at most this many pieces lie about; the oldest goes home
const HOME_SNAP := 56.0       # a piece let go this close to its home goes home
const EXAMPLE_R := 62.0       # an example card (0.85 of a card) seen as a circle
const DEAL_RADII := {1: [TRAY_R, 362.0, 318.0], 3: [312.0, 285.0, 350.0, 400.0]}   # rings to look for spots on, best first


## Deals the kids' pieces out to the players: the stones (levels 1 and 2) or the example animals (level 3), each
## player's share on free spots in their own slice, nearest their seat first, upright for them.
func _deal(n: int) -> void:
	var count := QUESTIONS.size() if n < 3 else example_kinds.size()
	var order := range(count)
	if not fixed:
		order.shuffle()   # who gets which stone changes from run to run
	var share := Players.share(count)
	if n < 3 and Players.count > 1:
		order = _spread_needed(order, share)
	var taken: Array[Vector2] = []
	var k := 0
	for seat in Players.count:
		var spots := deal_spots(n, seat, share[seat], taken, TEAM_R if n == 3 else STONE_R, [RIM_ROW]) \
			if Players.count > 1 else deal_spots(n, seat, share[seat], taken)
		for j in share[seat]:
			var i: int = order[k]
			k += 1
			# (No free spot left: still in their own slice, evenly spread. The checks make sure this never happens.)
			var at: Vector2 = spots[j] if j < spots.size() else Players.spots(share[seat], seat, 300.0)[j]
			taken.append(at)
			if n < 3:
				stones[i].home = at
				stones[i].position = at
				stones[i].rotation = Players.facing(seat)
				home_rot[stones[i]] = Players.facing(seat)
				seat_of_piece[stones[i]] = seat
			else:
				example_home[i] = at
				home_rot[i] = Players.facing(seat)
				seat_of_piece[i] = seat


## Team play: the stones that sort this level's animals (one per fork) go to different kids, so no kid holds the
## whole answer. `order` lists stones seat by seat (share[0] for seat 0, then seat 1's ...); returns a new order.
func _spread_needed(order: Array, share: Array[int]) -> Array:
	var need: Array = []
	if forks.size() == 1:
		need = [splitter([pools[0][1]], [pools[1][1]])]
	else:
		need = [splitter([pools[0][1]], [pools[1][1], pools[2][1]]), splitter([pools[1][1]], [pools[2][1]])]
	var need_i: Array = []
	for q in need:
		var i := QUESTIONS.find(q)
		if i >= 0 and not need_i.has(i):
			need_i.append(i)
	var seats := range(Players.count)
	if not fixed:
		seats.shuffle()
	var per_seat := []
	for st in Players.count:
		per_seat.append([])
	for j in need_i.size():
		per_seat[seats[j % seats.size()]].append(need_i[j])
	var rest: Array = order.filter(func(i): return not need_i.has(i))
	for st in Players.count:
		while per_seat[st].size() < share[st] and not rest.is_empty():
			per_seat[st].append(rest.pop_front())
	var out: Array = []
	for st in Players.count:
		out.append_array(per_seat[st])
	return out


## Team play: is this level dealing every kid their own animals to carry into the cave?
func team_mode() -> bool:
	return Players.count > 1 and level_no < 3


const TEAM_SCALE := 0.6       # a kid's animal card (of a card)
const TEAM_R := 44.0          # ... seen as a circle
const CAVE_DROP := 96.0       # an animal let go this close to the cave goes in


const ROW_STEP := 0.23        # radians between neighbours in a kid's row (a 96 px gap on RIM_ROW)


## Team play: every kid's own row of pieces on RIM_ROW, centred on their seat and upright for them, the same
## pattern for every kid. Levels 1 and 2: half their animals, their stones, the other half of their animals (one of
## each animal that swims this level); level 3: their example animals. The stones are dealt out as before (each kid
## different ones; the ones that sort the animals to different kids).
func _deal_rows(n: int) -> void:
	var count := QUESTIONS.size() if n < 3 else example_kinds.size()
	var order := range(count)
	if not fixed:
		order.shuffle()
	var share := Players.share(count)
	if n < 3:
		order = _spread_needed(order, share)
	var kinds: Array = pools.map(func(pl): return pl[1])
	var k := 0
	for seat in Players.count:
		var row := []
		var mine := []
		for j in share[seat]:
			mine.append(order[k])
			k += 1
		if n < 3:
			var half: int = kinds.size() / 2
			for a in kinds.slice(0, half):
				row.append(["animal", a])
			for i in mine:
				row.append(["stone", i])
			for a in kinds.slice(half):
				row.append(["animal", a])
		else:
			for i in mine:
				row.append(["example", i])
		var spots := row_spots(seat, row.size(), n)
		for j in row.size():
			var at: Vector2 = spots[j]
			var what: Array = row[j]
			match what[0]:
				"stone":
					var st: PieceScript = stones[what[1]]
					st.home = at
					st.position = at
					st.rotation = Players.facing(seat)
					home_rot[st] = Players.facing(seat)
					seat_of_piece[st] = seat
				"example":
					example_home[what[1]] = at
					home_rot[what[1]] = Players.facing(seat)
					seat_of_piece[what[1]] = seat
				_:
					var c := _new_card(Items.make(what[1]), at)
					c.target_scale = TEAM_SCALE
					c.scale = Vector2.ONE * TEAM_SCALE
					c.rotation = Players.facing(seat)
					team.append(c)
					team_seat[c] = seat
					team_home[c] = at


## m places on RIM_ROW, ROW_STEP apart, centred on the seat; if one is blocked (a house button, the cave, a pool),
## the whole row slides along the edge, a half step at a time, staying in the seat's slice.
func row_spots(seat: int, m: int, n: int) -> Array[Vector2]:
	var base: float = Players.seats[seat]
	for t in 17:
		var shift := ROW_STEP * 0.5 * ceili(t / 2.0) * (1.0 if t % 2 == 1 else -1.0)
		var out: Array[Vector2] = []
		var ok := true
		for j in m:
			var p := CENTRE + Vector2.from_angle(base + shift + (j - (m - 1) / 2.0) * ROW_STEP) * RIM_ROW
			ok = ok and spot_clear(p, TEAM_R, n) and (Players.count == 1 or Players.seat_of(p) == seat)
			out.append(p)
		if ok:
			return out
	var out: Array[Vector2] = []
	for j in m:
		out.append(CENTRE + Vector2.from_angle(base + (j - (m - 1) / 2.0) * ROW_STEP) * RIM_ROW)
	return out


## Which kids' parts are in (seat i -> lit): levels 1 and 2, all their animals in the cave; level 3, all their
## example animals in pools.
func part_lit() -> Array:
	var out := []
	for seat in Players.count:
		var on := true
		if level_no < 3:
			for c in team:
				if team_seat[c] == seat and not in_cave.has(c):
					on = false
		else:
			for i in examples.size():
				if seat_of_piece.get(i, 0) == seat and examples[i].belt_angle < 0.0:
					on = false
		out.append(on)
	return out


## Every kid's part is in (always true with one player).
func team_ready() -> bool:
	return Players.count < 2 or part_lit().all(func(x): return x)


## An animal carried into the cave: it waits there, and swims in the order the kids brought them.
func _send(c: Card) -> void:
	in_cave[c] = true
	sent.append(c.item["kind"])
	swim_order = sent.duplicate()
	Sfx.play("drop")
	goal_reached()


## Up to `want` free spots in a seat's slice for level n's pieces, nearest the seat first, clear of `taken`.
## (r and rings: the piece's size and the rings to look on; by default the stones' or the level 3 animals'.)
func deal_spots(n: int, seat: int, want: int, taken: Array[Vector2], r := -1.0, rings: Array = []) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if r < 0.0:
		r = STONE_R if n < 3 else EXAMPLE_R
	if rings.is_empty():
		rings = DEAL_RADII[1 if n < 3 else 3]
	var s := Players.slice(seat)
	if Players.count == 1:
		# One kid: the nearest clear spots to their edge over every ring (the slice is the whole table).
		var edge := CENTRE + Vector2.from_angle(Players.seats[seat]) * TABLE_R
		var all: Array = []
		for ring: float in rings + [260.0]:
			var a := 0.0
			while a < TAU:
				var p: Vector2 = CENTRE + Vector2.from_angle(a) * ring
				if spot_clear(p, r, n):
					all.append([p.distance_to(edge), p])
				a += 0.02
		all.sort_custom(func(x, y): return x[0] < y[0])
		for c in all:
			var p: Vector2 = c[1]
			if out.size() < want and out.all(func(q): return q.distance_to(p) >= 2.0 * r + 8.0) \
					and taken.all(func(q): return q.distance_to(p) >= 2.0 * r + 8.0):
				out.append(p)
		return out
	for ring: float in rings:
		var cands: Array = []
		var margin: float = (r + 6.0) / ring
		var a: float = s.x + margin
		while a <= s.y - margin:
			var p: Vector2 = CENTRE + Vector2.from_angle(a) * ring
			if spot_clear(p, r, n):
				cands.append([absf(angle_difference(a, Players.seats[seat])), p])
			a += 0.02
		cands.sort_custom(func(x, y): return x[0] < y[0])
		for c in cands:
			if out.size() >= want:
				return out
			var p: Vector2 = c[1]
			if out.all(func(q): return q.distance_to(p) >= 2.0 * r + 8.0) and taken.all(func(q): return q.distance_to(p) >= r + STONE_R + 8.0):
				out.append(p)
	return out


## Is a round piece of radius r at p clear of the rock ring, the robot, the cave, the pools, the forks, their stone
## spots and the channels (and, in level 3, the robot's stone tray)?
func spot_clear(p: Vector2, r: float, n: int) -> bool:
	var pad := 6.0
	if p.distance_to(CENTRE) + r > ROCK_RING - 20.0 or p.distance_to(CENTRE) < Robot.BODY_R + 40.0 + r:
		return false
	if p.distance_to(cave) < 66.0 + r + pad:
		return false
	for pl in pools:
		if p.distance_to(pl[0]) < POOL_R + 10.0 + r + pad:
			return false
	var segs := [[cave, forks["root"]["pos"]]]
	for id in forks:
		var f: Dictionary = forks[id]
		if p.distance_to(f["pos"]) < 34.0 + r + pad or p.distance_to(stone_pos(id)) < 42.0 + r + pad:
			return false
		segs.append([f["pos"], child_pos(f["yes"])])
		segs.append([f["pos"], child_pos(f["no"])])
	for sg in segs:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, sg[0], sg[1])) < 23.0 + r + pad:
			return false
	if n == 3 and Players.count == 1:
		for i in QUESTIONS.size():
			if p.distance_to(tray_pos(i)) < 46.0 + r + pad:
				return false
	if Players.count > 1:
		for a in HomeButton.SPOT_ANGLES:   # team rows run near the rim: keep off the house buttons
			if p.distance_to(CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R) < HomeButton.R + r + pad:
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
## `hard` (the top stage, stage 4): four animals the robot can sort in only a few ways (at most HARD_WAYS of the 24),
## so the kids have to think about which pools to choose.
static func random_examples(hard := false) -> Array:
	var pool := clear_kinds()
	for t in 400:
		pool.shuffle()
		var pick: Array = pool.slice(0, 4)
		var w := ways_that_work(pick)
		if w > 0 and w < (HARD_WAYS + 1 if hard else 24):
			return pick
	if hard:
		return random_examples(false)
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


## A card only redraws when what it shows changes, so a new card is redrawn for its first few frames, until its
## picture (a Stamp) is finished; otherwise it would stay drawn shape by shape as on its first frame (about 14 draw
## calls instead of 1; measured 24 Dec 2026, 8 waiting animals with 4 kids: 112 draw calls).
func _new_card(item: Dictionary, at: Vector2) -> Card:
	var c := super(item, at)
	_redraw_soon(c)
	return c


func _redraw_soon(c: CanvasItem) -> void:
	for i in Stamp.READY_AFTER + 1:
		await get_tree().process_frame
		if not is_instance_valid(c):
			return
		c.queue_redraw()


func _stone(q: String) -> PieceScript:
	for s in stones:
		if s.kind == q and s.slot == -1:
			return s
	# The same question twice: make another stone for it.
	var s := PieceScript.new()
	s.kind = q
	s.painter = _paint_stone
	s.look = _stone_look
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
		for c in team:
			if not in_cave.has(c):
				out.append(c)
	else:
		for c in examples:
			out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	settle = 0.0
	_unrest(c)
	if c is PieceScript:
		var s := c as PieceScript
		var id := _fork_near(c.target_pos)
		if id != "":
			_put(s, id)
			goal_reached()
		else:
			for k in forks:
				if forks[k]["stone"] == s:
					forks[k]["stone"] = null
			s.slot = -1
			_rest_or_home(s, s.home, STONE_R)
		return
	if team.has(c):
		# A kid's animal: into the cave, or left on the water for the next kid to carry on.
		if c.target_pos.distance_to(cave) <= CAVE_DROP:
			_send(c)
		else:
			_rest_or_home(c, team_home[c], TEAM_R)
		return
	# Level 3: an example animal into a pool (one per pool), or left on the water.
	var i := _pool_near(c.target_pos)
	var before := pools.map(func(pl): return pl[1])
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
		goal_reached()
	else:
		c.belt_angle = -1.0
		_rest_or_home(c, example_home[examples.find(c)], EXAMPLE_R)
	if pools.map(func(pl): return pl[1]) == before:
		return   # only carried on, not into or out of a pool: nothing for the robot to redo
	need_change = false
	for s in stones:   # the robot will choose again
		s.slot = -1
	for k in forks:
		forks[k]["stone"] = null


## A piece let go away from any target: on (or near) its home it goes home; anywhere else on the water it stays,
## nudged to the nearest clear spot, for anyone to pick up and carry on. The oldest goes home past RESTING_MAX.
func _rest_or_home(c: Card, home: Vector2, r: float) -> void:
	var p := c.target_pos
	if p.distance_to(home) <= HOME_SNAP or p.distance_to(CENTRE) > TABLE_R - 20.0:
		return
	var q = rest_spot(p, r, c)
	if q == null:
		return
	rest_at[c] = q
	resting.append(c)
	while resting.size() > RESTING_MAX:
		rest_at.erase(resting.pop_front())


func _unrest(c: Card) -> void:
	resting.erase(c)
	rest_at.erase(c)


## The clear spot nearest p for a resting piece of radius r (null if none near): off the robot, the cave, the pools,
## the forks, their stone spots and the channels, and off every other piece's place.
func rest_spot(p: Vector2, r: float, c: Card):
	if rest_clear(p, r, c):
		return p
	for d in range(8, 400, 8):
		for k in 24:
			var q := p + Vector2.from_angle(k * TAU / 24.0) * d
			if rest_clear(q, r, c):
				return q
	return null


func rest_clear(p: Vector2, r: float, c: Card) -> bool:
	if not spot_clear(p, r, level_no):
		return false
	for s in stones:
		if s != c and s.target_pos.distance_to(p) < STONE_R + r + 4.0:
			return false
	for i in examples.size():
		var e := examples[i]
		if e != c and e.belt_angle < 0.0 and e.target_pos.distance_to(p) < EXAMPLE_R + r + 4.0:
			return false
	for t in team:
		if t != c and not in_cave.has(t) and t.target_pos.distance_to(p) < TEAM_R + r + 4.0:
			return false
	return true


func _play_progress() -> bool:
	return result != "" or all_forks_full()


## The guided round (BeltLevel.GUIDE_QUIET) shows putting a stone on the fork (team play: and carrying the animals
## into the cave), and the animals swim; which question sends them all home the kids work out, with a hint after 10 s.
func _guide_taught() -> bool:
	return swims > 0


## The tutorial hand (level 1): the stone that sends each animal to its pool, dragged onto the fork. Nothing while
## the animals swim, the robot thinks, or a stone is held; nothing once the right stone is on. Before the first swim
## (the guided round) it shows another stone instead: how a stone goes on the fork, not which one (the kids find out
## from the swim).
func _tutorial_move() -> Dictionary:
	if stage != "play" or level_no != 1 or swimming or result != "" or thinking > 0.0 or _any_held():
		return {}
	var want := splitter([pools[0][1]], [pools[1][1]])
	var on_root = forks["root"]["stone"]
	if swims == 0 and on_root == null:
		for s in stones:
			if s.kind != want and s.state == "belt" and s.slot == -1:
				return {"from": s.position, "to": stone_pos("root"), "card": s}
	if want == "" or (on_root != null and (on_root.kind == want or swims == 0)):
		# Team play: then every kid's animals into the cave (the one nearest it first).
		var pick: Card = null
		for c in team:
			if not in_cave.has(c) and c.state == "belt" and (pick == null or c.position.distance_to(cave) < pick.position.distance_to(cave)):
				pick = c
		if pick != null:
			return {"from": pick.position, "to": cave, "card": pick}
		return {}
	for s in stones:
		if s.kind == want and s.state == "belt" and s.slot == -1:
			return {"from": s.position, "to": stone_pos("root"), "card": s}
	return {}


func _play_step(delta: float) -> void:
	# Stones and examples sit where they belong unless held.
	var hidden_home := level_no == 3 and Players.count > 1   # the robot's stones wait inside it
	for s in stones:
		if s.state == "belt":
			s.target_pos = rest_at.get(s, s.home)
			s.target_rot = facing(rest_at[s]) if rest_at.has(s) else home_rot.get(s, 0.0)
			s.target_scale = 0.05 if hidden_home else 1.0
			for id in forks:
				if forks[id]["stone"] == s:
					s.target_pos = stone_pos(id)
					s.target_rot = 0.0
					s.target_scale = 1.0
	for c in team:
		if c.state == "belt":
			if in_cave.has(c):
				c.target_pos = cave
				c.target_scale = 0.05
			elif rest_at.has(c):
				c.target_pos = rest_at[c]
				c.target_rot = facing(rest_at[c])
			else:
				c.target_pos = team_home[c]
				c.target_rot = Players.facing(team_seat[c])
		c.visible = not in_cave.has(c) or c.position.distance_to(cave) > 8.0
	for i in examples.size():
		var c := examples[i]
		if c.state == "belt":
			var in_pool := c.belt_angle >= 0.0
			if in_pool:
				c.target_pos = pools[int(c.belt_angle)][0]
				c.target_rot = 0.0
			elif rest_at.has(c):
				c.target_pos = rest_at[c]
				c.target_rot = facing(rest_at[c])
			else:
				c.target_pos = example_home[i]
				c.target_rot = home_rot.get(i, 0.0)
	if level_no == 3 and not swimming and not need_change and pools_chosen() and team_ready() and not all_forks_full() and not _any_held():
		if thinking <= 0.0:
			thinking = 1.2
			robot.set_mood("think", 1.2)
		thinking -= delta
		if thinking <= 0.0:
			thinking = 0.0
			_robot_chooses()
	if not swimming and result == "" and all_forks_full() and team_ready() and not _any_held() \
			and _forks_key() != swum_wrong:   # (the same stones that just sent them wrong: not again until one changes)
		settle += delta
		if settle > 0.8:
			_start_swim()
	if swimming:
		_swim(delta)
	if result != "" and time - result_at > 2.0:
		if result == "right":
			_level_won()
		_stop_swim()


## What is on the forks now (and, team play, which animals went in): to tell whether the kids changed anything.
func _forks_key() -> String:
	var parts := []
	for k in forks:
		var st = forks[k]["stone"]
		parts.append("%s=%s" % [k, st.kind if st != null else ""])
	parts.sort()
	return ",".join(parts) + "|%d" % in_cave.size()


func _start_swim() -> void:
	swims += 1
	swum_wrong = ""
	swimming = true
	swimmers.clear()
	released = 0
	release_at = time - RELEASE_GAP * 2.0
	settle = 0.0
	robot.set_mood("think", 0.6)


func _stop_swim() -> void:
	swimming = false
	swimmers.clear()
	result = ""
	settle = 0.0


func _swim(delta: float) -> void:
	var order: Array = swim_order
	var gap := RELEASE_GAP if order.size() <= 8 else 0.6   # team play: more animals, a little closer together
	if released < order.size() and time - release_at >= gap:
		release_at = time
		var kind: String = order[released]
		var r := route(kind)
		swimmers.append({"kind": kind, "item": Items.make(kind), "path": r[0], "at": 1, "pos": cave, "pool": r[1], "done": false})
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
		if not all_right:
			swum_wrong = _forks_key()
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
	{"water": Color("d3ede6"), "deep": Color("bfe3da"), "sand": Color("f6e0bd"), "rock": Color("c4a98c")},   # top: golden afternoon
]
const ROCK_RING := 482.0
const LIGHT_AT := 482.0      # team play: each kid's light sits on the rocks in front of them
const BUBBLES := [Vector2(330, 300), Vector2(760, 250), Vector2(420, 840), Vector2(680, 880), Vector2(190, 560),
	Vector2(880, 560)]
const SHELLS := [0.35, 1.2, 2.05, 2.75, 3.6, 4.35, 5.25]      # angles round the sand
const WEEDS := [0.8, 1.65, 2.4, 3.25, 4.0, 5.65]


func _look() -> Dictionary:
	return LOOKS[look_index(LOOKS.size())]


## Team play, levels 1 and 2: the kids still have animals to carry into the cave (a steady ring round it says so).
func _cave_waiting() -> bool:
	return team_mode() and stage == "play" and team.any(func(c): return not in_cave.has(c))


## The scenery also follows the dips where pieces wait (laid out when a level starts). The ring round the cave, the
## ticks and crosses and the animal each pool wants change during play, so they are drawn live (_draw_changing).
func _scenery_key() -> Array:
	return super() + [_dips()]


## The still scenery, drawn once per look (BeltLevel.scenery): the sand, the water in its ring of rocks, shells,
## seaweed and bubbles, the cave, the channels with their ticks and crosses, the forks, and the pools' rocky rims.
func _paint_scenery() -> void:
	var lk := _look()
	draw_table(lk["sand"])
	# Sand, then the water inside a ring of rounded rocks.
	cv.draw_circle(CENTRE, ROCK_RING - 4.0, lk["water"])
	cv.draw_circle(CENTRE, 300.0, Color(lk["deep"], 0.55))
	cv.draw_circle(CENTRE, 200.0, Color(lk["deep"], 0.5))
	cv.draw_arc(CENTRE, ROCK_RING + 2.0, 0, TAU, 160, Color(0, 0, 0, 0.05), 30.0)
	cv.draw_arc(CENTRE, ROCK_RING, 0, TAU, 160, lk["rock"], 22.0)
	for k in 84:
		var a := k * TAU / 84.0
		var big := 13.0 + 3.0 * sin(k * 2.3)
		var rp := CENTRE + Vector2.from_angle(a) * (ROCK_RING + 3.0 * sin(k * 1.7))
		cv.draw_circle(rp, big, lk["rock"].lightened(0.05 * sin(k * 3.1)))
		cv.draw_circle(rp + Vector2(-big * 0.3, -big * 0.35), big * 0.25, Color(1, 1, 1, 0.18))
	# Shells and seaweed on the sand, upright for the nearest side (left out with 3 or 4 kids: tidier corners).
	var decor := Players.count < 2   # (team play: the kids' rows run round the water's edge)
	for a in SHELLS if Players.count < 3 else []:
		var sp := CENTRE + Vector2.from_angle(a) * 513.0
		cv.draw_set_transform(sp, facing(sp), Vector2.ONE)
		_shell(Color("f6c9a8") if int(a * 10.0) % 2 == 0 else Color("fbe3d6"))
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for a in WEEDS if decor else []:
		var wp := CENTRE + Vector2.from_angle(a) * 455.0
		cv.draw_set_transform(wp, facing(wp) + PI, Vector2.ONE)
		_weed()
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# A few still bubbles.
	for b in BUBBLES if decor else []:
		cv.draw_arc(b, 9.0, 0, TAU, 20, Color(1, 1, 1, 0.65), 2.5)
		cv.draw_circle(b + Vector2(-3, -3), 2.2, Color(1, 1, 1, 0.7))
	# The cave: a rocky arch with a dark inside.
	cv.draw_circle(cave + Vector2(0, 5), 68.0, Color(0, 0, 0, 0.06))
	for k in 9:
		var cp := cave + Vector2.from_angle(PI + k * PI / 8.0) * 58.0
		cv.draw_circle(cp, 22.0 + 4.0 * sin(k * 2.1), lk["rock"])
	cv.draw_circle(cave, 62.0, lk["rock"])
	cv.draw_circle(cave + Vector2(0, 8), 44.0, Color("5e534c"))
	cv.draw_circle(cave + Vector2(0, 14), 32.0, Color("4f4640"))
	cv.draw_circle(cave + Vector2(-34, -30), 8.0, Color(1, 1, 1, 0.25))
	# (The ring round the cave came here, under the channels; it goes off during play, so it is drawn live, with the
	# bits the channels covered left out: see _cave_ring.)
	# Channels: cave to the robot, then each fork to its children, with a round white plate halfway along each for
	# its tick (yes) or cross (no). (The ticks and crosses themselves are drawn live: level 3's robot may swap them
	# during play.)
	_channel(cave, forks["root"]["pos"])
	for id in forks:
		var f: Dictionary = forks[id]
		_channel(f["pos"], child_pos(f["yes"]))
		_channel(f["pos"], child_pos(f["no"]))
	for id in forks:
		var f: Dictionary = forks[id]
		_plate(f["pos"].lerp(child_pos(f["yes"]), 0.5))
		_plate(f["pos"].lerp(child_pos(f["no"]), 0.5))
		if id != "root":
			cv.draw_circle(f["pos"], 34.0, TEAL.lightened(0.45))
			cv.draw_circle(f["pos"], 26.0, TEAL.lightened(0.62))
	# The pools: rock-rimmed, with a shine.
	# (The forks' waiting glows, drawn live over all this, stay clear of the ticks, crosses and pools.)
	for i in pools.size():
		var p: Vector2 = pools[i][0]
		cv.draw_circle(p + Vector2(0, 4), POOL_R + 12.0, Color(0, 0, 0, 0.06))
		cv.draw_circle(p, POOL_R + 8.0, lk["rock"])
		for k in 16:
			var rp := p + Vector2.from_angle(k * TAU / 16.0) * (POOL_R + 6.0)
			cv.draw_circle(rp, 7.0 + 2.0 * sin(k * 2.7), lk["rock"].lightened(0.04 * sin(k * 1.9)))
		cv.draw_circle(p, POOL_R, TEAL.lightened(0.38))
		cv.draw_circle(p, POOL_R - 12.0, TEAL.lightened(0.5))
		cv.draw_arc(p, POOL_R - 10.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.6), 4.0)
	# (The animal each pool wants is drawn live: level 3's kids choose it during play.)
	# The dips where pieces wait (the swimmers keep to the channels and pools, clear of them). The kids' lights are
	# drawn live first thing in _draw (they go on during play).
	for d in _dips():
		cv.draw_circle(d[0], d[1], d[2])


## The shallow dips in the water where pieces wait, in drawing order: [where, radius, colour]. The question tray
## (each kid's share in their slice); with 2 to 4 kids, where each kid's own animals wait too.
func _dips() -> Array:
	var out := []
	for i in mini(QUESTIONS.size(), stones.size()) if not (level_no == 3 and Players.count > 1) else 0:
		var at: Vector2 = stones[i].home if level_no < 3 else tray_pos(i)
		out.append([at, 46.0, Color(TEAL, 0.14)])
		out.append([at, 42.0, Color(1, 1, 1, 0.3)])
	if Players.count > 1:
		for i in example_home.size():
			out.append([example_home[i], TEAM_R + 4.0, Color(TEAL, 0.12)])
		for c in team:
			out.append([team_home[c], TEAM_R + 4.0, Color(TEAL, 0.12)])
	return out


## What moves, every frame, over the scenery: the glow on an empty fork, the animals swimming, the level dots and
## ripples. First, what was scenery but changes during play (_draw_changing) and the kids' lights.
var _early_queued := false


func _draw() -> void:
	if not _early_queued:
		# Every stone at every lift step, made as the level opens: a new question's stone rising made six pictures
		# during play, a missed frame on the table (29 Dec 2026).
		_early_queued = true
		var pics := []
		for q in QUESTIONS:
			for step in Card.LIFT_STEPS + 1:
				var l := step / float(Card.LIFT_STEPS)
				pics.append(["questions stone %s %d" % [q, step], Vector2(39, 51), func(): _stone_pic(cv, q, l)])
		early_pics(pics)
	make_early_pics()
	_draw_changing()
	Players.stamp_part_lights(cv, part_lit(), LIGHT_AT)   # they were the last thing in the scenery
	for id in forks:
		if forks[id]["stone"] == null:
			cv.draw_circle(stone_pos(id), 38.0, Color(1, 1, 1, 0.3))
			cv.draw_arc(stone_pos(id), 42.0 + 3.0 * sin(time * 3.0), 0, TAU, 32, Color("eeb050"), 4.0)
	for s in swimmers:
		Items.stamp(cv, s["item"], s["pos"], 30.0)   # one picture a frame (Stamp)
		if s["done"] and pools[s["pool"]][1] != s["kind"]:
			stamp("questions what", Vector2(14, 16), _paint_what, s["pos"] + Vector2(26, -26))
	var n := level_count() + (1 if has_top() else 0)   # the level dots, one picture (they change only between levels)
	stamp("questions dots %d %d %s %s" % [n, stage_no(), stage in ["level_done", "done"], top], Vector2(66, 164),
		draw_level_dots.bind(150.0, Vector2.ZERO), CENTRE)
	draw_ripples()


## Drawn live, under everything else, as they change during play and drawing the whole scenery again for that was a
## stutter on the table: the steady ring round the cave (team play: off once the last animal is in), each fork's tick
## and cross (level 3: the robot may swap them when it chooses its questions) and the animal each pool wants (level
## 3: the kids choose), or a dashed ring while it wants none yet. The pools' animals are one picture each (Stamp);
## the cave's ring, the ticks and the crosses are lists of lines, one draw call per colour, worked out again only
## when they change. Where scenery drawn after them used to cover them (the channels over the ring, a pool's rocks
## over the edge of a tick), those bits are left out, so it looks the same.
func _draw_changing() -> void:
	if _cave_waiting():
		_cave_ring()
	_ticks_and_crosses()
	for i in pools.size():
		stamp("questions wants %s" % pools[i][1], Vector2.ONE * POOL_R, _paint_want.bind(pools[i][1]), pools[i][0])


## What a pool wants, centred on (0, 0): the animal under a pale wash of water, or a dashed ring for none yet.
func _paint_want(kind: String) -> void:
	if kind != "":
		Items.draw(cv, Things.KINDS[kind].merged({"kind": kind, "size": 1.0}), Vector2.ZERO, 30.0)
		cv.draw_circle(Vector2.ZERO, POOL_R - 4.0, Color(TEAL.lightened(0.5), 0.45))
	else:
		_dashed_ring(Vector2.ZERO, POOL_R - 8.0, Color(1, 1, 1, 0.75))


## The steady ring round the cave while animals are still to come in: dashes as one list of short lines (one draw
## call), worked out when the level's layout changes. It was under the channels, so the bits of dash a channel
## covers are left out.
const CAVE_RING_R := 84.0
var _ring_sig: Variant = null
var _ring_lines := PackedVector2Array()


func _cave_ring() -> void:
	var sig := [cave, forks["root"]["pos"], level_no, Players.count]
	if sig != _ring_sig:
		_ring_sig = sig
		_ring_lines.clear()
		var chans: Array = [[cave, forks["root"]["pos"]]]
		for id in forks:
			chans.append([forks[id]["pos"], child_pos(forks[id]["yes"])])
			chans.append([forks[id]["pos"], child_pos(forks[id]["no"])])
		for k in 18:   # as _dashed_ring: 18 dashes, each a 36th of a turn, cut into six short lines
			for j in 6:
				var a0 := k * TAU / 18.0 + j * TAU / 216.0
				var p0 := cave + Vector2.from_angle(a0) * CAVE_RING_R
				var p1 := cave + Vector2.from_angle(a0 + TAU / 216.0) * CAVE_RING_R
				var mid := (p0 + p1) * 0.5
				var covered := false
				for ch in chans:   # a channel's edge is 46 wide, with round ends
					if mid.distance_to(Geometry2D.get_closest_point_to_segment(mid, ch[0], ch[1])) <= 23.0 + 1.5:
						covered = true
				if not covered:
					_ring_lines.append_array([p0, p1])
	if not _ring_lines.is_empty():
		cv.draw_multiline(_ring_lines, Color("eeb050"), 3.0)


## Each fork's tick (green) and cross (red), on their plates (in the scenery). With 2 to 4 kids the tree is smaller,
## and a pool's rocks covered the edge of a plate next to it: those bits of line are left out.
var _marks_sig: Variant = null
var _tick_lines := PackedVector2Array()
var _cross_lines := PackedVector2Array()


func _ticks_and_crosses() -> void:
	var sig := [level_no, Players.count]
	for id in forks:
		sig.append(forks[id]["flip"])
	if sig != _marks_sig:
		_marks_sig = sig
		_tick_lines.clear()
		_cross_lines.clear()
		for id in forks:
			var f: Dictionary = forks[id]
			var yes_to := child_pos(f["yes"])
			var no_to := child_pos(f["no"])
			var tick_at: Vector2 = f["pos"].lerp(yes_to if not f["flip"] else no_to, 0.5)
			var cross_at: Vector2 = f["pos"].lerp(no_to if not f["flip"] else yes_to, 0.5)
			for seg in [[Vector2(-8, 0), Vector2(-2, 7)], [Vector2(-2, 7), Vector2(9, -7)]]:
				_add_uncovered(_tick_lines, tick_at + seg[0], tick_at + seg[1])
			for seg in [[Vector2(-7, -7), Vector2(7, 7)], [Vector2(-7, 7), Vector2(7, -7)]]:
				_add_uncovered(_cross_lines, cross_at + seg[0], cross_at + seg[1])
	if not _tick_lines.is_empty():
		cv.draw_multiline(_tick_lines, Color("6fa866"), 4.0)
	if not _cross_lines.is_empty():
		cv.draw_multiline(_cross_lines, Color("e27d8c"), 4.0)


## Adds the line a-b to `lines` in short pieces, leaving out the pieces a pool's rocky rim lies over.
func _add_uncovered(lines: PackedVector2Array, a: Vector2, b: Vector2) -> void:
	for j in 8:
		var p0 := a.lerp(b, j / 8.0)
		var p1 := a.lerp(b, (j + 1) / 8.0)
		if not _under_pool_rim((p0 + p1) * 0.5):
			lines.append_array([p0, p1])


## True where a pool's rim (its rock ring and the rocks round it, as _paint_scenery draws them) covers q.
func _under_pool_rim(q: Vector2) -> bool:
	for pl in pools:
		var p: Vector2 = pl[0]
		if q.distance_to(p) <= POOL_R + 8.0:
			return true
		for k in 16:
			if q.distance_to(p + Vector2.from_angle(k * TAU / 16.0) * (POOL_R + 6.0)) <= 7.0 + 2.0 * sin(k * 2.7):
				return true
	return false


## A "?" in an amber circle, by an animal in the wrong pool; centred on (0, 0) (drawn once, as a stamp).
func _paint_what() -> void:
	cv.draw_circle(Vector2(0, 2), 13.0, Color(0, 0, 0, 0.06))
	cv.draw_circle(Vector2.ZERO, 13.0, Color("eeb050"))
	cv.draw_string(ThemeDB.fallback_font, Vector2(-11, 8), "?", HORIZONTAL_ALIGNMENT_CENTER, 22, 22, Color.WHITE)


func _dashed_ring(c: Vector2, r: float, col: Color) -> void:
	for k in 18:
		var a := k * TAU / 18.0
		cv.draw_arc(c, r, a, a + TAU / 36.0, 4, col, 3.0)


## A little fan shell, drawn round (0, 0) in its own turn.
func _shell(col: Color) -> void:
	var pts := PackedVector2Array([Vector2(0, 8)])
	for j in 9:
		pts.append(Vector2.from_angle(PI + j * PI / 8.0) * 13.0 + Vector2(0, 2))
	cv.draw_colored_polygon(pts, col)
	for j in 4:
		cv.draw_line(Vector2(0, 7), Vector2.from_angle(PI + (j + 0.5) * PI / 4.0) * 11.0 + Vector2(0, 2), col.darkened(0.12), 1.5)
	cv.draw_circle(Vector2(0, 8), 3.0, col.darkened(0.08))


## A soft frond of seaweed, growing up from (0, 0) in its own turn.
func _weed() -> void:
	var col := Color("8cc084")
	for k in 3:
		var pts := PackedVector2Array()
		for j in 6:
			pts.append(Vector2((k - 1) * 9.0 + sin(j * 1.3 + k) * 5.0, -j * 8.0))
		cv.draw_polyline(pts, col.darkened(0.08 * k), 5.0)
		cv.draw_circle(pts[pts.size() - 1], 2.5, col.darkened(0.08 * k))


## A water channel: a soft teal edge, a lighter middle, and round ends so joints look smooth.
func _channel(a: Vector2, b: Vector2) -> void:
	var edge := TEAL.lightened(0.45)
	var mid := TEAL.lightened(0.62)
	cv.draw_line(a, b, edge, 46.0)
	cv.draw_circle(a, 23.0, edge)
	cv.draw_circle(b, 23.0, edge)
	cv.draw_line(a, b, mid, 30.0)
	cv.draw_circle(a, 15.0, mid)
	cv.draw_circle(b, 15.0, mid)


## The round plate under a tick or a cross (the tick or cross is drawn live: _ticks_and_crosses).
func _plate(p: Vector2) -> void:
	cv.draw_circle(p + Vector2(0, 3), 17.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(p, 17.0, Color("fffaf2"))


## A question stone: a round white pebble with a soft rim, a shine, and a picture of the clue (as on the start map).
## One picture for each clue and lift step (Stamp).
func _paint_stone(ci: CanvasItem, _lift: float) -> void:
	var piece := ci as PieceScript
	var step := roundi(piece.lift * Card.LIFT_STEPS)
	var squash := 1.0 + 0.08 * sin(piece._t * 30.0) if piece.is_squishing() else 1.0   # as piece.gd squashes it
	Stamp.draw(ci, _stone_key(piece), Vector2(39, 51), _stone_pic.bind(piece.kind, step / float(Card.LIFT_STEPS)),
		Vector2.ZERO, 0.0, Color.WHITE, Vector2.ONE * squash)


func _stone_key(piece: PieceScript) -> String:
	return "questions stone %s %d" % [piece.kind, roundi(piece.lift * Card.LIFT_STEPS)]


## What a stone's drawing depends on: it redraws only when this changes. Until its picture is finished it keeps
## redrawing, so it doesn't stay drawn shape by shape as on its first frame.
func _stone_look(piece: PieceScript) -> Variant:
	var e = Stamp._cache.get(_stone_key(piece))
	return [piece.kind, e != null and Engine.get_frames_drawn() - e.made_at >= Stamp.READY_AFTER]


func _stone_pic(ci: CanvasItem, kind: String, lift: float) -> void:
	ci.draw_circle(Vector2(0, 4 + 8 * lift), 38.0, Color(0, 0, 0, 0.08))
	_stone_face(ci, kind, Vector2.ZERO, 1.0)


## A stone without its shadow: the pebble and its clue, round `at`, `k` times the size of a real one (the robot's
## thought bubble draws them small).
func _stone_face(ci: CanvasItem, kind: String, at: Vector2, k: float) -> void:
	ci.draw_circle(at, 38.0 * k, Color("fffaf2"))
	ci.draw_arc(at, 35.0 * k, 0, TAU, 32, Color("c9b8a4"), 3.5 * k)
	if k >= 1.0:
		ci.draw_arc(at, 28.0 * k, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.9), 4.0 * k)
	var ink := Color("6b5a50")
	match kind:
		"fins":
			ci.draw_colored_polygon(_at(PackedVector2Array([Vector2(-16, 12), Vector2(6, -18), Vector2(16, 12)]), at, k),
				Color("6f8fc4"))
		"legs":
			for j in 4:
				var x := -15.0 + j * 10.0
				ci.draw_polyline(_at(PackedVector2Array([Vector2(x, -14), Vector2(x + 4, -4), Vector2(x - 2, 6),
					Vector2(x + 3, 16)]), at, k), Color("c497d6"), 4.0 * k)
		"claws":
			ci.draw_arc(at + Vector2(0, 2) * k, 15.0 * k, -2.6, 0.5, 16, Color("e9684b"), 7.0 * k)
			ci.draw_arc(at + Vector2(0, 2) * k, 15.0 * k, 1.2, 2.2, 8, Color("e9684b"), 7.0 * k)
		"stripes":
			ci.draw_circle(at, 18.0 * k, Color("f08a4b"))
			for x in [-8.0, 0.0, 8.0]:
				ci.draw_line(at + Vector2(x, -15) * k, at + Vector2(x, 15) * k, ink, 3.0 * k)
		_:
			var pts := PackedVector2Array()
			for j in 10:
				pts.append(Vector2.from_angle(j * PI / 5.0 - PI / 2.0) * (20.0 if j % 2 == 0 else 8.0))
			ci.draw_colored_polygon(_at(pts, at, k), Color("f5c242"))


## `pts` made `k` times bigger round (0, 0), then moved to `at`.
static func _at(pts: PackedVector2Array, at: Vector2, k: float) -> PackedVector2Array:
	return Transform2D(0.0, Vector2(k, k), 0.0, at) * pts


# ---------------------------------------------------------------- the robot's thought bubble

const THINK_R := 62.0   # the thought picture is drawn for a bubble this size (RobotTalk gives about this)
## Where each fork and pool goes in the thought picture, by level (the top stage has level 3's forks).
const THINK_AT := {
	1: {"root": Vector2(0, -28), 0: Vector2(-38, 30), 1: Vector2(38, 30)},
	2: {"root": Vector2(-10, -40), "b": Vector2(24, -4), 0: Vector2(-40, 16), 1: Vector2(4, 36), 2: Vector2(44, 36)},
	3: {"root": Vector2(0, -40), "a": Vector2(-30, -6), "b": Vector2(30, -6), 0: Vector2(-48, 32), 1: Vector2(-16, 32),
		2: Vector2(16, 32), 3: Vector2(48, 32)},
}


## The names the robot's lines use (TalkLines slots): levels 1 and 2, the animals the pools want.
func _talk_names() -> Dictionary:
	if top or level_no > 2:
		return {}
	var names := {}
	var slots := ["a", "b", "c"]
	for i in mini(pools.size(), slots.size()):
		names[slots[i]] = pools[i][1]
	return names


## The robot's thought bubble when a level is won (PlayLevel; docs/ROBOT-TALK.md, "8. Rock pool"): the forks as a
## little tree of channels, each with its question stone, a tick on the way a yes goes and a cross on the way a no
## goes, and the animal in each pool at the ends. Level 1: one fork and an animal each way; level 2: the two forks and
## their questions; level 3 and the top stage: the robot's own question path. All one picture (a stamp, made at the
## win), so the bubble costs one draw a frame.
func _talk_thought() -> Callable:
	var lv := clampi(level_no, 1, 3)
	var fs := {}
	for id in forks:
		var f: Dictionary = forks[id]
		if f["stone"] == null or not THINK_AT[lv].has(id):
			return Callable()
		fs[id] = {"q": f["stone"].kind, "yes": f["no"] if f["flip"] else f["yes"],
			"no": f["yes"] if f["flip"] else f["no"]}
	var kinds := pools.map(func(p): return p[1])
	if fs.is_empty() or kinds.has(""):
		return Callable()
	var data := {"level": lv, "forks": fs, "pools": kinds, "rock": _look()["rock"]}
	var key := "questions thought %d" % data.hash()
	var paint := _paint_thought.bind(data)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, Vector2.ONE * THINK_R, paint, at, 0.0, Color.WHITE, Vector2.ONE * (r / THINK_R))


## The thought picture (see _talk_thought), centred on (0, 0), for a bubble THINK_R across the middle.
func _paint_thought(ci: CanvasItem, d: Dictionary) -> void:
	var where: Dictionary = THINK_AT[d["level"]]
	var fs: Dictionary = d["forks"]
	var small: bool = d["level"] == 3
	for w in [13.0, 8.0]:   # the channels: a soft teal edge, then a lighter middle (round ends, so joints are smooth)
		var col := TEAL.lightened(0.45 if w > 10.0 else 0.62)
		for id in fs:
			for side in ["yes", "no"]:
				ci.draw_line(where[id], where[fs[id][side]], col, w)
		for p in where.values():
			ci.draw_circle(p, w / 2.0, col)
	for id in fs:   # a tick plate on the way a yes goes, a cross plate on the way a no goes
		for side in ["yes", "no"]:
			var m: Vector2 = (where[id] as Vector2).lerp(where[fs[id][side]], 0.52)
			ci.draw_circle(m, 6.5, Color("fffaf2"))
			if side == "yes":
				ci.draw_polyline(PackedVector2Array([m + Vector2(-3.5, 0), m + Vector2(-1, 3), m + Vector2(4, -3)]),
					Color("6fa866"), 2.0)
			else:
				ci.draw_line(m + Vector2(-3, -3), m + Vector2(3, 3), Color("e27d8c"), 2.0)
				ci.draw_line(m + Vector2(-3, 3), m + Vector2(3, -3), Color("e27d8c"), 2.0)
	for id in fs:   # each fork's question stone
		_stone_face(ci, fs[id]["q"], where[id], (0.48 if id == "root" else 0.4) * (0.9 if small else 1.0))
	var pools_now: Array = d["pools"]
	var pr: float = [15.0, 13.5, 12.0][d["level"] - 1]
	for i in pools_now.size():   # the pools at the ends, rock-rimmed, each with its animal
		var p: Vector2 = where[i]
		ci.draw_circle(p, pr + 2.5, d["rock"])
		ci.draw_circle(p, pr, TEAL.lightened(0.45))
		Items.draw(ci, Things.plain(pools_now[i]), p, pr * 0.82)
