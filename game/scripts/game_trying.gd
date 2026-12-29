extends "res://scripts/play_level.gd"
## Game 7: "Learn by trying" (reinforcement learning: the robot tries, gets a treat when it does well, and tries again).
## Theme: a playroom rug of tiles. A little robot pup tries to reach a treat, over and over. Nobody shows it the way:
## it learns from its own tries (Q-learning), getting quicker each time.
##
## Level 1: the treat is on the far side (kids can drag it to any tile). The pup wanders at first, trying new tiles;
##          after it finds the treat it thinks back over the trip, and its next tries get shorter. Tiles glow where
##          it expects a treat soon, and small arrows show the way it would go.
## Level 2: puddles block the way. Stepping in one is a splash ("not that way"), and the pup learns to go round.
##          Kids can drag the puddles to new tiles.
## Level 3: once the pup knows the way, the treat rolls to a new tile. The pup first runs to the old place (habit),
##          then learns the new way. Learning takes tries.
## A level is won when the pup reaches the treat by a short way (at most 2 steps more than the shortest) twice in a
## row, or after MAX_TRIES tries so nobody waits too long.
##
## Each run is different (the user, 23 Dec 2026: "make each level randomize for their challenges and increase their
## difficulty by level"): the start, the treat and the puddles go on new tiles every time a level starts, always with a
## way through (checked), and each level is harder than the one before:
##   level 1: no puddles, the treat 4 to 6 steps away;
##   level 2: 3 or 4 puddles on or beside the short way, so the pup has to go round (6 to 8 steps, plus the way round);
##   level 3: 4 or 5 puddles, and once the pup knows the way the treat rolls to a far new tile;
##   top stage (stage 4, again and again): level 3 with the treat further off (7 to 9 steps) and 5 or 6 puddles.
## `fixed = true` (set before the level is added) plays the old hand-made layout; check_trying uses it.
##
## 1 to 4 players (docs/PLAYERS-PLAN.md): with 1 player everything is as it always was (the kid drags the treat and,
## in level 2, the puddles, and the pup learns again). With 2 to 4 players the kids build the pup's world together
## (the user, 24 Dec 2026: teamwork, "both": pass to each other, and everyone has a part):
## - Each level starts with the treat and puddles off the rug, dealt to the kids' trays: one tray right at each kid's
##   seat, all the same (two slots, the kid's light between them), on a slightly smaller rug (CELL_TEAM) so every tray
##   fits. Faint outlines on the rug show where each piece goes. A piece starts in the tray of the kid farthest from
##   its outline, so it has to be passed across the table (let go on the rug or the floor it stays there, for anyone to
##   carry on). Level 1 has extra puddles off the pup's way, so every kid has a part.
## - A piece let go on a matching outline clicks in and stays. A kid's light turns on when all their pieces are in.
##   The pup waits on its cushion until every light is on, then tries and learns as before; so the level can only end
##   once every kid's part is done, never from one fast kid alone.
## - Decorations (the toys by the rim) are left out with 3 to 4 players, and kept away from the trays with 2.
##
## Stays put (the user, 24 Dec 2026: small kids can't reach across the table, so they relay things through the middle):
## - 1 player: the treat and the puddles always sit on a tile (the pup's world). Let go on a free tile they go there,
##   on a taken tile (the start, another piece, the robot) they go back as before, and let go off the rug, on the
##   floor, they go to the free tile nearest where they were let go, not back across the table.
## - 2 to 4 players: a piece not yet in let go on a free rug tile lies there, and on the floor it stays where it was
##   let go; let go by its tray slot it goes home; on a taken tile or the wrong kind of outline it goes back to where
##   it was.

const PieceScript := preload("res://scripts/piece.gd")

const GRID := 7
const CELL := 96.0
const ORIGIN := Vector2(540, 540) - Vector2(GRID * CELL / 2.0, GRID * CELL / 2.0)
const CELL_TEAM := 78.0     # 2 to 4 players: a slightly smaller rug, so every kid's tray fits right at their seat
const MIDDLE := Vector2i(3, 3)        # the big robot sits here: no tile
const START := Vector2i(0, 3)
const TREAT_AT := Vector2i(6, 3)
const TREAT_MOVED := Vector2i(3, 6)   # level 3: where the treat rolls to
const PUDDLES_2: Array[Vector2i] = [Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4)]
## Random layouts, per level: [fewest steps from start to treat with no puddles (min, max), puddles (min, max)].
const LAYOUT := {1: [4, 6, 0, 0], 2: [6, 8, 3, 4], 3: [6, 8, 4, 5]}
const LAYOUT_TOP := [7, 9, 5, 6]
const DETOUR_MAX := 4     # puddles may make the way at most this many steps longer
const MOVE_FAR := 4       # level 3: the treat rolls at least this far (tiles across plus down) from where it was
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const STEP_TIME := 0.16
const MAX_STEPS := 70
const REST := 0.9              # seconds between tries
const ALPHA := 0.6
const GAMMA := 0.9
const SLACK := 2
const STEP_COST := -0.03    # each step costs a little, so wandering about (or circling an old spot) loses its shine
const MAX_TRIES := 20

const TEXT := {
	"en": {"learned": "The robot learns by trying, and a treat tells it when it did well."},
	"ms": {"learned": "Robot belajar dengan mencuba, dan ganjaran memberitahu bila ia berjaya."},
	"zh": {"learned": "机器人通过尝试来学习，奖励告诉它什么时候做对了。"},
}

var q := PackedFloat32Array()
var visits := PackedInt32Array()
var treat: PieceScript
var puddles: Array[PieceScript] = []
var _tries_at_move := -1         # level 3: tries made before the treat moved
var fixed := false                # true: the old hand-made layout (for check_trying)
var start_cell := START           # where the pup starts this level
var moved_to := TREAT_MOVED       # level 3: where the treat rolls to
var pup_cell := START
var pup_pos := Vector2.ZERO
var trip: Array = []              # [state, action, reward, next state, done] for this try
var path: Array[Vector2i] = []    # tiles visited this try (footprints)
var steps := 0
var tries := 0
var streak := 0
var resting := 0.0
var step_left := 0.0
var last_result := ""             # treat, splash, tired
var result_at := -9.0
var moved := false                # level 3: the treat has moved
var treat_was := Vector2i(-1, -1)   # level 3: where the treat was before it moved
var first_after_move: Array[Vector2i] = []   # level 3: where the first try after the move went
var _tut_target := {}                 # tutorial: treat tile -> the tile the hand suggests
var cell := CELL                      # this level's tile size (CELL, or CELL_TEAM with 2 to 4 players)
var origin := ORIGIN                  # the rug's top left tile corner
var parts: Array[PieceScript] = []    # 2 to 4 players: the pieces the kids put on the rug (the treat, puddles)
var part_seat := {}                   # part -> the seat whose tray it starts in
var part_home := {}                   # part -> its slot in that tray
var placed := {}                      # part -> true once it sits on a matching outline (then it stays)
var outlines: Array = []              # [cell, kind]: where the parts go (faint outlines on the rug)
var _where := {}                      # part (not yet in) -> ["home"], ["tile", cell] or ["floor", where]


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	q.resize(GRID * GRID * 4)
	q.fill(0.0)
	visits.resize(GRID * GRID)
	visits.fill(0)
	tries = 0
	streak = 0
	moved = false
	_tries_at_move = -1
	first_after_move.clear()
	for p in puddles:
		p.queue_free()
	for p in parts:
		if p != treat and not p in puddles and is_instance_valid(p):
			p.queue_free()
	puddles.clear()
	parts.clear()
	part_seat.clear()
	part_home.clear()
	placed.clear()
	outlines.clear()
	_where.clear()
	cell = CELL_TEAM if team() else CELL
	robot.scale = Vector2.ONE * (cell / CELL)   # the big robot fits its smaller middle tile too
	origin = CENTRE - Vector2(GRID * cell / 2.0, GRID * cell / 2.0)
	var lay := make_layout(n)
	start_cell = lay["start"]
	moved_to = lay["moved"]
	if treat == null:
		treat = _piece("treat", _paint_treat)
	treat.slot = idx(lay["treat"])
	treat.position = cell_pos(lay["treat"])
	for c in lay["puddles"]:
		var p := _piece("puddle", _paint_puddle)
		p.slot = idx(c)
		p.position = cell_pos(c)
		puddles.append(p)
	if not fixed:
		_toys.clear()       # new toys by the rim each run
	_runs += 1              # draw the scenery again (new toys, or the same level started again)
	_tut_target.clear()
	_deal_parts()
	_new_try()


# ---------------------------------------------------------------- 2 to 4 players: build the pup's world together

const TRAY_R := 452.0       # each kid's tray: this far from the middle, right at their seat (the same for everyone)
const TRAY_SLOT := 56.0     # its two slots sit this far either side of the kid's light (in the tray's middle)
const SLOT_R := 34.0
const PART_SCALE := 0.8     # a part waiting in a tray, lying about, or on the floor
const PARTS_EACH := 2       # at most this many parts per kid (any more puddles are on the rug from the start)
const HOME_NEAR := 60.0     # let go this close to its tray slot, a part goes home


func team() -> bool:
	return Players.count >= 2


## Seat `seat`'s tray slot k (0 or 1), either side of the kid's light at TRAY_R.
func tray_slot(seat: int, k: int) -> Vector2:
	var a: float = Players.seats[seat]
	return CENTRE + Vector2.from_angle(a) * TRAY_R + Vector2.from_angle(a + PI / 2.0) * TRAY_SLOT * (1.0 if k == 0 else -1.0)


## How far a point is from the rug (its border included); 0 on the rug.
func rug_gap(p: Vector2) -> float:
	var half := GRID * cell / 2.0 + RUG_PAD
	return Vector2(maxf(absf(p.x - CENTRE.x) - half, 0.0), maxf(absf(p.y - CENTRE.y) - half, 0.0)).length()


## 2 to 4 players: the treat and puddles of this level's layout go to the kids' trays (at most PARTS_EACH each; the
## treat first, then the puddles; any more puddles stay on the rug). Each piece goes to the kid farthest from where it
## belongs, so it has to be passed. Level 1 (no puddles) gets extra puddles off the pup's way, so every kid has a part.
func _deal_parts() -> void:
	if not team():
		return
	var pool: Array[PieceScript] = [treat]
	pool.append_array(puddles)
	if pool.size() < Players.count:
		var none: Array[Vector2i] = []
		var near := {}
		for c in way_between(start_cell, treat_cell(), none):
			for d in [Vector2i.ZERO] + DIRS:
				near[c + d] = true
		var free: Array[Vector2i] = []
		for y in GRID:
			for x in GRID:
				var c := Vector2i(x, y)
				if on_rug(c) and not near.has(c) and not c in puddle_cells():
					free.append(c)
		free.shuffle()
		while pool.size() < Players.count and not free.is_empty():
			var c: Vector2i = free.pop_back()
			var pd := _piece("puddle", _paint_puddle)
			pd.slot = idx(c)
			pd.position = cell_pos(c)
			puddles.append(pd)
			pool.append(pd)
	pool = pool.slice(0, mini(pool.size(), PARTS_EACH * Players.count))
	var left := Players.share(pool.size())
	var used: Array[int] = []
	used.resize(Players.count)
	used.fill(0)
	for p in pool:
		var at := cell_pos(cell_of(p.slot))
		var best := 0
		var best_d := -1.0
		for s in Players.count:
			var d := at.distance_to(CENTRE + Vector2.from_angle(Players.seats[s]) * TABLE_R)
			if left[s] > 0 and d > best_d:
				best_d = d
				best = s
		left[best] -= 1
		outlines.append([cell_of(p.slot), p.kind])
		if p != treat:
			puddles.erase(p)
		part_seat[p] = best
		part_home[p] = tray_slot(best, used[best])
		used[best] += 1
		p.slot = -1
		p.home = part_home[p]
		p.position = p.home
		p.state = "belt"
		p.scale = Vector2.ONE * PART_SCALE
		p.target_scale = PART_SCALE
		p.rotation = Players.facing(best)
		p.target_rot = p.rotation
		_where[p] = ["home"]
		parts.append(p)


## Is seat s's part done (all their pieces in)?
func seat_done(s: int) -> bool:
	for p in parts:
		if part_seat[p] == s and not placed.has(p):
			return false
	return true


## Each kid's light, in seat order.
func lights() -> Array:
	var out := []
	for s in Players.count:
		out.append(seat_done(s))
	return out


## 2 to 4 players and not every piece is in yet: the pup waits on its cushion.
func waiting() -> bool:
	return team() and parts.any(func(p): return not placed.has(p))


## Is something (other than `me`) on tile c: the start, the treat, a puddle, a piece lying there?
func _taken(c: Vector2i, me: PieceScript) -> bool:
	if c == start_cell:
		return true
	for q in [treat] + puddles + parts:
		if q != me and q != null and q.slot >= 0 and cell_of(q.slot) == c:
			return true
	return false


## The outline of `kind` on tile c that is still open (nothing in it), or false.
func _open_outline(c: Vector2i, kind: String) -> bool:
	for o in outlines:
		if o[0] == c and o[1] == kind:
			return true
	return false


func _any_open_outline(c: Vector2i) -> bool:
	return _open_outline(c, "treat") or _open_outline(c, "puddle")


## A piece not yet in is let go at `at`.
func _drop_part(p: PieceScript, at: Vector2) -> void:
	p.state = "belt"
	var c := cell_at(at)
	if c != Vector2i(-1, -1) and rug_gap(at) <= 0.0:
		if _open_outline(c, p.kind) and not _taken(c, p):
			_place(p, c)
		elif not _taken(c, p) and not _any_open_outline(c):
			p.slot = idx(c)            # lies on the rug, for anyone to carry on
			_where[p] = ["tile", c]
			Sfx.play("drop")
		else:
			_back(p)                   # a taken tile, or the wrong kind of outline
		return
	if at.distance_to(part_home[p]) <= HOME_NEAR or at.distance_to(CENTRE) > RIM_IN:
		p.slot = -1                    # back in its tray
		_where[p] = ["home"]
		return
	p.slot = -1                        # on the floor: it stays where it was let go
	p.state = "rest"
	p.target_pos = _floor_spot(at)
	p.target_rot = facing(p.target_pos)
	p.target_scale = PART_SCALE
	_where[p] = ["floor", p.target_pos]
	Sfx.play("drop")


## Back to where it was before it was picked up.
func _back(p: PieceScript) -> void:
	var w: Array = _where.get(p, ["home"])
	match w[0]:
		"tile":
			p.slot = idx(w[1])
		"floor":
			p.slot = -1
			p.state = "rest"
			p.target_pos = w[1]
		_:
			p.slot = -1


## A piece clicks into its outline: it stays there, and its kid's light may turn on. All in: the pup starts.
func _place(p: PieceScript, c: Vector2i) -> void:
	p.slot = idx(c)
	placed[p] = true
	_where.erase(p)
	for k in outlines.size():
		if outlines[k][0] == c and outlines[k][1] == p.kind:
			outlines.remove_at(k)
			break
	if p.kind == "puddle":
		puddles.append(p)
	p.target_scale = 1.0
	p.squish(0.6)
	Sfx.play("pop")
	goal_reached()
	if not waiting():
		robot.set_mood("happy", 0.8)
		resting = REST
		_new_try()


## Where a piece let go on the floor lies: off the rug, inside the rim and off the house buttons.
func _floor_spot(at: Vector2) -> Vector2:
	var cap := RIM_IN - SLOT_R - 4.0
	for k in 3:
		var off := at - CENTRE
		if off.length() > cap:
			at = CENTRE + off.normalized() * cap
		if rug_gap(at) < SLOT_R + 4.0:
			# push it out from the rug, straight away from the rug's nearest edge
			var half := GRID * cell / 2.0 + RUG_PAD + SLOT_R + 4.0
			var d := at - CENTRE
			if absf(d.x) - half > absf(d.y) - half:
				at.x = CENTRE.x + signf(d.x) * half
			else:
				at.y = CENTRE.y + signf(d.y) * half
		for a in HomeButton.SPOT_ANGLES:
			var hb: Vector2 = CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R
			var keep := HomeButton.R + SLOT_R + 4.0
			if at.distance_to(hb) < keep:
				var away := at - hb
				at = hb + (away.normalized() if away.length() > 1.0 else (CENTRE - hb).normalized()) * keep
	return at


## The nearest open outline a piece fits (for the tutorial hand); (-1, -1) if none.
func outline_for(p: PieceScript) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d := INF
	for o in outlines:
		if o[1] == p.kind and not _taken(o[0], p):
			var d := cell_pos(o[0]).distance_to(p.position)
			if d < best_d:
				best_d = d
				best = o[0]
	return best


## Where things go for level n: {"start", "treat", "puddles", "moved"} (moved: level 3's new treat tile).
## Random unless `fixed`; every layout has a way through, and the puddles really are in the way.
func make_layout(n: int) -> Dictionary:
	if fixed:
		var pf: Array[Vector2i] = []
		if n == 2:
			pf.assign(PUDDLES_2)
		return {"start": START, "treat": TREAT_AT, "puddles": pf, "moved": TREAT_MOVED}
	var spec: Array = LAYOUT_TOP if top and n == 3 else LAYOUT[clampi(n, 1, 3)]
	var all: Array[Vector2i] = []
	var rim: Array[Vector2i] = []
	for y in GRID:
		for x in GRID:
			var c := Vector2i(x, y)
			if on_rug(c):
				all.append(c)
				if x == 0 or y == 0 or x == GRID - 1 or y == GRID - 1:
					rim.append(c)
	var none: Array[Vector2i] = []
	for attempt in 2000:
		var st: Vector2i = rim[randi() % rim.size()]   # the pup starts by the rug's edge
		var tr: Vector2i = all[randi() % all.size()]
		var d0 := steps_between(st, tr, none)
		if d0 < spec[0] or d0 > spec[1]:
			continue
		var pud: Array[Vector2i] = []
		var want: int = randi_range(spec[2], spec[3])
		if want > 0:
			# Puddles on the short way or right beside it, so they matter.
			var way := way_between(st, tr, none)
			var near: Array[Vector2i] = []
			for c in way:
				for d in [Vector2i.ZERO] + DIRS:
					var w: Vector2i = c + d
					if on_rug(w) and w != st and w != tr and not w in near:
						near.append(w)
			near.shuffle()
			var on_way := way.slice(1, way.size() - 1)
			pud.append(on_way[randi() % on_way.size()])   # one right on the way
			for c in near:
				if pud.size() >= want:
					break
				if not c in pud:
					pud.append(c)
			if pud.size() < want:
				continue
			var d1 := steps_between(st, tr, pud)
			if d1 < 0 or d1 <= d0 or d1 > d0 + DETOUR_MAX:
				continue
		var mv := TREAT_MOVED
		if n == 3:
			var options: Array[Vector2i] = []
			for c in all:
				if c == st or c == tr or c in pud:
					continue
				var far := absi(c.x - tr.x) + absi(c.y - tr.y)
				var dm := steps_between(st, c, pud)
				if far >= MOVE_FAR and dm >= 5 and dm <= 10:
					options.append(c)
			if options.is_empty():
				continue
			mv = options[randi() % options.size()]
		return {"start": st, "treat": tr, "puddles": pud, "moved": mv}
	return make_layout_fixed(n)


func make_layout_fixed(n: int) -> Dictionary:
	var was := fixed
	fixed = true
	var lay := make_layout(n)
	fixed = was
	return lay


func _piece(kind: String, painter: Callable) -> PieceScript:
	var p := PieceScript.new()
	p.kind = kind
	p.painter = painter
	p.look = func(q: PieceScript): return _stamp_ready(_piece_key(q))   # redraws only when its picture changes
	p.target_pos = Vector2.ZERO
	add_child(p)
	return p


# ---------------------------------------------------------------- the rug

func idx(c: Vector2i) -> int:
	return c.y * GRID + c.x


func cell_of(i: int) -> Vector2i:
	return Vector2i(i % GRID, i / GRID)


func cell_pos(c: Vector2i) -> Vector2:
	return origin + (Vector2(c) + Vector2(0.5, 0.5)) * cell


func cell_at(p: Vector2) -> Vector2i:
	var c := Vector2i(floori((p.x - origin.x) / cell), floori((p.y - origin.y) / cell))
	return c if on_rug(c) else Vector2i(-1, -1)


func on_rug(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < GRID and c.y < GRID and c != MIDDLE


func treat_cell() -> Vector2i:
	return cell_of(treat.slot)


func puddle_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for p in puddles:
		out.append(cell_of(p.slot))
	return out


## The fewest steps from the start to the treat without stepping in a puddle (-1 if there is no way).
func shortest() -> int:
	return steps_between(start_cell, treat_cell(), puddle_cells())


func steps_between(a: Vector2i, b: Vector2i, avoid: Array[Vector2i]) -> int:
	var way := way_between(a, b, avoid)
	return way.size() - 1 if not way.is_empty() else -1


## One shortest way from a to b (both ends included) round the tiles in `avoid`; empty if there is none.
func way_between(a: Vector2i, b: Vector2i, avoid: Array[Vector2i]) -> Array[Vector2i]:
	var from := {a: a}
	var todo: Array[Vector2i] = [a]
	var out: Array[Vector2i] = []
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		if c == b:
			while c != a:
				out.push_front(c)
				c = from[c]
			out.push_front(a)
			return out
		for d in DIRS:
			var n := c + d
			if on_rug(n) and not from.has(n) and not n in avoid:
				from[n] = c
				todo.append(n)
	return out


func best_value(s: int) -> float:
	return maxf(maxf(q[s * 4], q[s * 4 + 1]), maxf(q[s * 4 + 2], q[s * 4 + 3]))


# ---------------------------------------------------------------- trying

func _new_try() -> void:
	pup_cell = start_cell
	pup_pos = cell_pos(start_cell)
	trip.clear()
	path = [start_cell]
	steps = 0
	step_left = STEP_TIME
	resting = REST


## Which way to go: the way it expects the most from; when it doesn't know (a tie), the way to the tile it has
## visited least (it likes trying new places). Now and then (less as it learns) it just tries something.
func _choose(s: int) -> int:
	var eps := 0.25 / (1.0 + tries * 0.6)
	if randf() < eps:
		return randi() % 4
	var best := -1
	var best_v := -INF
	var best_visits := 1 << 30
	var order := [0, 1, 2, 3]
	order.shuffle()
	for a in order:
		var n: Vector2i = cell_of(s) + DIRS[a]
		var v: float = q[s * 4 + a]
		var seen := visits[idx(n)] if on_rug(n) else 1 << 29
		if v > best_v + 0.0001 or (absf(v - best_v) <= 0.0001 and seen < best_visits):
			best = a
			best_v = v
			best_visits = seen
	return best


func _learn(s: int, a: int, r: float, s2: int, done: bool) -> void:
	var target := r if done else r + GAMMA * best_value(s2)
	q[s * 4 + a] += ALPHA * (target - q[s * 4 + a])


func _take_step() -> void:
	var s := idx(pup_cell)
	var a := _choose(s)
	var n := pup_cell + DIRS[a]
	if not on_rug(n):
		n = pup_cell   # bumped the edge or the big robot
	var r := STEP_COST
	var done := ""
	if n == treat_cell():
		r = 1.0
		done = "treat"
	elif n in puddle_cells():
		r = -1.0
		done = "splash"
	_learn(s, a, r, idx(n), done != "")
	trip.append([s, a, r, idx(n), done != ""])
	pup_cell = n
	visits[idx(n)] += 1
	path.append(n)
	steps += 1
	if moved and tries == _tries_at_move:
		first_after_move.append(n)
	if done == "" and steps >= MAX_STEPS:
		done = "tired"
	if done != "":
		_end_try(done)


## The try is over. The pup thinks back over its trip (from the end), so a treat teaches every step that led to it.
func _end_try(result: String) -> void:
	for i in range(trip.size() - 1, -1, -1):
		var t: Array = trip[i]
		_learn(t[0], t[1], t[2], t[3], t[4])
	tries += 1
	last_result = result
	result_at = time
	var short := shortest()
	if result == "treat" and short > 0 and steps <= short + SLACK:
		streak += 1
	else:
		streak = 0
	match result:
		"treat":
			robot.set_mood("happy", 0.8)
			Sfx.play("happy")
		"splash":
			robot.set_mood("oops", 0.7)
		_:
			robot.set_mood("yawn", 0.8)
	if streak >= 2 or tries >= MAX_TRIES + (_tries_at_move if moved else 0):
		if level_no == 3 and not moved:
			_move_treat()
		else:
			_level_won()
			return
	_new_try()


## Level 3: the treat rolls to a new tile.
func _move_treat() -> void:
	moved = true
	_tries_at_move = tries
	streak = 0
	treat_was = treat_cell()
	treat.slot = idx(moved_to)
	treat.squish(1.2)
	Sfx.play("pop")


func _play_step(delta: float) -> void:
	# Pieces sit on their tiles unless a finger holds them.
	for p in [treat] + puddles + parts:
		if p == null or p.state != "belt":
			continue
		if p.slot >= 0:
			p.target_pos = cell_pos(cell_of(p.slot))
			p.target_rot = 0.0
			if p in parts and not placed.has(p):
				p.target_scale = PART_SCALE
		elif p in parts:
			p.target_pos = part_home[p]
			p.target_rot = Players.facing(part_seat[p])
			p.target_scale = PART_SCALE
	pup_pos = pup_pos.lerp(cell_pos(pup_cell), 1.0 - exp(-14.0 * delta))
	robot.look_at_pos = pup_pos
	if waiting():
		return   # 2 to 4 players: the pup waits on its cushion until every kid's part is in
	if resting > 0.0:
		resting -= delta
		return
	step_left -= delta
	while step_left <= 0.0 and stage == "play" and resting <= 0.0:
		step_left += STEP_TIME
		_take_step()


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage != "play":
		return out
	if team():
		for p in parts:
			if not placed.has(p):
				out.append(p)
		return out
	if treat != null and not (level_no == 3 and moved):
		out.append(treat)
	if level_no == 2:
		for p in puddles:
			out.append(p)
	return out


func _drop(c: Card, _b: int) -> void:
	var p := c as PieceScript
	var at := c.target_pos
	if p in parts:
		_drop_part(p, at)
		return
	var tile := cell_at(at)
	c.state = "belt"
	if rug_gap(at) > 0.0:
		tile = _free_tile_near(at, p)   # let go on the floor: the free tile nearest where it was let go
		if tile == Vector2i(-1, -1) or idx(tile) == p.slot:
			return
	else:
		var taken := [start_cell, treat_cell()] + puddle_cells()
		if tile == Vector2i(-1, -1) or tile in taken:
			return   # back to its tile
		if p.kind == "puddle":
			var pud := puddle_cells()
			pud.erase(cell_of(p.slot))
			pud.append(tile)
			if steps_between(start_cell, treat_cell(), pud) < 0:
				return   # it would block the only way: back to its tile
	p.slot = idx(tile)
	streak = 0
	Sfx.play("drop")
	goal_reached()


## The free tile nearest `at` that piece `me` (the treat or a puddle) may go on: not the start, not another piece, and
## the pup still has a way to the treat. (-1, -1) if none.
func _free_tile_near(at: Vector2, me: PieceScript) -> Vector2i:
	var others: Array[Vector2i] = []
	for q in [treat] + puddles:
		if q != me and q != null:
			others.append(cell_of(q.slot))
	var best := Vector2i(-1, -1)
	var best_d := INF
	for y in GRID:
		for x in GRID:
			var c := Vector2i(x, y)
			if not on_rug(c) or c == start_cell or c in others:
				continue
			var d := cell_pos(c).distance_to(at)
			if d >= best_d:
				continue
			var pud := puddle_cells()
			if me.kind == "puddle":
				pud.erase(cell_of(me.slot))
				pud.append(c)
				if steps_between(start_cell, treat_cell(), pud) < 0:
					continue
			elif steps_between(start_cell, c, pud) < 0:
				continue
			best_d = d
			best = c
	return best


func _play_tap(p: Vector2) -> bool:
	if p.distance_to(pup_pos) <= 40.0:
		robot.set_mood("giggle", 0.5)
		return true
	return false


func _play_progress() -> bool:
	return tries > 0


## Level 1: the kids' part is done once the treat is TUT_NEAR steps or less from the start (what the hand shows). From
## then on the pup finishes the level by itself: by learning the short way, or after MAX_TRIES tries.
func kids_part_done() -> bool:
	if team():
		return level_no == 1 and not parts.is_empty() and not waiting()
	return level_no == 1 and treat != null and steps_between(start_cell, treat_cell(), puddle_cells()) <= TUT_NEAR


## The guided round (BeltLevel.GUIDE_QUIET) shows moving the treat near the pup's start (team play: each piece into
## its outline); then the pup learns by trying on its own.
func _guide_taught() -> bool:
	return kids_part_done()


## The tutorial hand (level 1): drag the treat closer, to a tile TUT_NEAR steps from the pup's start (the one nearest
## where it is now). The pup then learns its way quickly. Nothing once the treat is that close, or while a piece is held.
const TUT_NEAR := 3

func _tutorial_move() -> Dictionary:
	if team():
		# 2 to 4 players: carry a piece into its outline (one at a time); nothing once all are in.
		if stage != "play" or _any_held():
			return {}
		for p in parts:
			if placed.has(p) or not p.state in ["belt", "rest"]:
				continue
			var to := outline_for(p)
			if to != Vector2i(-1, -1):
				return {"from": p.position, "to": cell_pos(to), "card": p}
		return {}
	if stage != "play" or treat == null or treat.state != "belt" or _any_held():
		return {}
	var tc := treat_cell()
	if not _tut_target.has(tc):
		var best := Vector2i(-1, -1)
		if steps_between(start_cell, tc, puddle_cells()) > TUT_NEAR:
			var best_d := INF
			for y in GRID:
				for x in GRID:
					var c := Vector2i(x, y)
					if on_rug(c) and c != start_cell and not c in puddle_cells() \
							and steps_between(start_cell, c, puddle_cells()) == TUT_NEAR:
						var dd := Vector2(c - tc).length()
						if dd < best_d:
							best_d = dd
							best = c
		_tut_target[tc] = best
	var to: Vector2i = _tut_target[tc]
	if to == Vector2i(-1, -1):
		return {}
	return {"from": treat.position, "to": cell_pos(to), "card": treat}


# ---------------------------------------------------------------- drawing
# Theme: a playroom rug of tiles (as on the start map: amber rim, arrows leading to a biscuit, an amber start dot).
# A wooden plank floor, a soft rug with an amber border and a fringe at two ends, toys lying round the rim, and a
# round amber cushion where the pup starts. Each level the rug's tiles and the stripe in its border change (LOOKS);
# the amber stays. Only the pup, its tracks and the glow it learns move.

const AMBER := Color("eeb050")      # game 7's colour on the start map
const LOOKS := [
	{"floor": Color("ead6ba"), "plank": Color("dcc4a2"), "stripe": Color("f6b48f"),
		"tiles": [Color("fcf2e3"), Color("f6e5cd")], "toys": ["teddy", "blocks", "car", "top", "duck", "rocket", "blocks", "teddy"]},
	{"floor": Color("e6d6c2"), "plank": Color("d7c4a8"), "stripe": Color("9cc9e8"),
		"tiles": [Color("f3f7f6"), Color("e4eef0")], "toys": ["duck", "rocket", "kite", "top", "car", "teddy", "duck", "blocks"]},
	{"floor": Color("e9d8bf"), "plank": Color("dac6a6"), "stripe": Color("8cc084"),
		"tiles": [Color("f5f8ec"), Color("e8efd9")], "toys": ["rocket", "teddy", "top", "kite", "blocks", "duck", "car", "rocket"]},
	# The top stage: a lilac rug.
	{"floor": Color("e8d5bd"), "plank": Color("dac4a5"), "stripe": Color("b39ddb"),
		"tiles": [Color("f7f3fb"), Color("ece6f4")], "toys": ["balloon", "drum", "yoyo", "teddy", "jigsaw", "duck", "rockinghorse", "balloon"]},
]
const RUG_PAD := 18.0         # the rug's border round the tiles
const TOY_R := 448.0
const TOY_ANGLES := [-0.3, 0.3, 1.27, 1.87, 2.84, 3.44, 4.41, 5.01]   # beside each side of the rug, clear of its corners
const ARROW := Color("9c7b62")

var _toys := {}    # per level: the toys by the rim, made once so their small random tints stay put
var _runs := 0     # levels started: each start may pick new toys, so the scenery is drawn again (see _scenery_key)


func _look() -> Dictionary:
	return LOOKS[look_index(LOOKS.size())]


func _toy_items() -> Array:
	var key := look_index(LOOKS.size())
	if not _toys.has(key):
		var out := []
		var names: Array = _look()["toys"]
		if not fixed:
			# A new mix of toys from the toys set each run (made once here, never while drawing).
			var pool: Array = Things.SETS["toys"].duplicate()
			pool.shuffle()
			names = []
			for i in TOY_ANGLES.size():
				names.append(pool[i % pool.size()])
		for k in names:
			out.append(Things.make(k))
		_toys[key] = out
	return _toys[key]


func _box_poly(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)])


func _tile(c: Vector2i, inset: float, col: Color) -> void:
	var p := origin + Vector2(c) * cell
	Things._soft_poly(cv, _box_poly(p + Vector2(inset, inset), p + Vector2(cell - inset, cell - inset)), 10.0, col)


## The scenery follows the level start too (new toys each run, and the rug's size with 1 or 2 to 4 players).
func _scenery_key() -> Array:
	return super() + [_runs]


## The still scenery, drawn once per look (BeltLevel.scenery): the floor, the toys, the rug and its plain tiles,
## and the wooden rim.
func _paint_scenery() -> void:
	var lk := _look()
	cv.draw_circle(CENTRE, TABLE_R, lk["floor"])
	# Floor planks: long boards across the table, with a joint here and there.
	for k in range(-8, 9):
		var y := 540.0 + k * 64.0
		var half := sqrt(maxf(0.0, 525.0 * 525.0 - (y - 540.0) * (y - 540.0)))
		if half > 20.0:
			cv.draw_line(Vector2(540 - half, y), Vector2(540 + half, y), lk["plank"], 3.0)
			var jx := 540.0 + (190.0 if k % 2 == 0 else -150.0) + (k % 3) * 70.0
			if absf(jx - 540.0) < half - 20.0:
				cv.draw_line(Vector2(jx, y), Vector2(jx, y + 64.0), lk["plank"], 3.0)
	# Toys lying by the rim, upright for the nearest side.
	var toys := _toy_items()
	for k in toys.size():
		if Players.count >= 3:
			break   # decorations are left out with 3 to 4 players
		if team() and range(Players.count).any(func(st): return absf(angle_difference(TOY_ANGLES[k], Players.seats[st])) < 0.5):
			continue   # 2 players: no toys by the trays
		var tp: Vector2 = CENTRE + Vector2.from_angle(TOY_ANGLES[k]) * TOY_R
		cv.draw_set_transform(tp, facing(tp), Vector2.ONE)
		Things.draw(cv, toys[k], Vector2.ZERO, 34.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The rug: a fringe at the top and bottom, a soft shadow, the amber border with a stripe, then the tiles.
	var size := GRID * cell
	var r0 := origin - Vector2(RUG_PAD, RUG_PAD)
	var r1 := origin + Vector2(size, size) + Vector2(RUG_PAD, RUG_PAD)
	for f in range(int(r0.x) + 12, int(r1.x) - 6, 14):
		cv.draw_line(Vector2(f, r0.y + 2), Vector2(f, r0.y - 13), AMBER.lightened(0.25), 3.0)
		cv.draw_line(Vector2(f, r1.y - 2), Vector2(f, r1.y + 13), AMBER.lightened(0.25), 3.0)
	Things._soft_poly(cv, _box_poly(r0 + Vector2(0, 7), r1 + Vector2(0, 7)), 18.0, Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, _box_poly(r0, r1), 18.0, AMBER)
	Things._soft_poly(cv, _box_poly(r0 + Vector2(7, 7), r1 - Vector2(7, 7)), 12.0, lk["stripe"])
	Things._soft_poly(cv, _box_poly(r0 + Vector2(11, 11), r1 - Vector2(11, 11)), 10.0, AMBER.lightened(0.55))
	for y in GRID:
		for x in GRID:
			var c := Vector2i(x, y)
			if c != MIDDLE:
				_tile(c, 4.0, lk["tiles"][(x + y) % 2])
	# The wooden rim, as draw_table draws it.
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	# 2 to 4 players: each kid's tray (out by the rim, clear of the rug, so nothing drawn live lies under it).
	if team():
		for st in Players.count:
			_draw_tray(st)
		# (the kids' lights on their trays are drawn live, first thing in _draw: they go on during play)


## What moves, every frame, over the scenery: the glow where the pup expects a treat, its arrows, the start cushion
## (on top of the glow, so it stays live), the open outlines, tracks and the pup. First, the kids' lights (stamps).
## Speed: the glow and arrows are one draw call, and so are the tracks (see Batch); the rest are stamps.
var _early_queued := false


func _draw() -> void:
	if not _early_queued:
		# The pup's glad face and its hearts, made as the level opens (they were made at its first treat, a missed
		# frame on the table; 29 Dec 2026).
		_early_queued = true
		early_pics([["trying pup true", Vector2(40, 50), _paint_pup.bind(true)],
			["trying pup false", Vector2(40, 50), _paint_pup.bind(false)], ["trying heart", Vector2(8, 8), _paint_heart]])
	make_early_pics()
	if team():
		Players.stamp_part_lights(cv, lights(), TRAY_R)   # first: they were the last thing in the scenery
	_draw_glow()
	# The start: a pale round mat with an amber ring and an amber dot (one picture a frame: Stamp).
	var ks := cell / CELL   # 1 with 1 player; a little smaller on the team rug
	stamp("trying start %.3f" % ks, Vector2(44, 48), _paint_start.bind(ks), cell_pos(start_cell))
	# 2 to 4 players: the outlines still open.
	if team():
		for o in outlines:
			stamp("trying outline %s %.1f" % [o[1], cell], Vector2.ONE * (cell * 0.36 + 3.0), _paint_outline.bind(o[1]),
				cell_pos(o[0]))
	_draw_tracks()
	_draw_pup()
	var n := level_count() + (1 if has_top() else 0)   # the level dots, one picture (they change only between levels)
	stamp("trying dots %d %d %s %s" % [n, stage_no(), stage in ["level_done", "done"], top], Vector2(66, 164),
		draw_level_dots.bind(150.0, Vector2.ZERO), CENTRE)
	draw_ripples()


## Many small shapes drawn with ONE draw call (a list of triangles): the glowing tiles and their arrows, and the
## tracks, which change as the pup learns and moves, so they can't be still pictures. Built again only on a change.
class Batch:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()

	func clear() -> void:
		pts.clear()
		cols.clear()

	## A shape given as triangles (see `tris`), moved by `at`.
	func add(shape: PackedVector2Array, col: Color, at := Vector2.ZERO) -> void:
		pts.append_array(Transform2D(0.0, at) * shape)
		var c := PackedColorArray()
		c.resize(shape.size())
		c.fill(col)
		cols.append_array(c)

	func draw(ci: CanvasItem) -> void:
		if not pts.is_empty():
			RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), PackedInt32Array(), pts, cols)


## A convex shape (its corners in order) as triangles, fanned from its first corner.
static func tris(convex: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in range(1, convex.size() - 1):
		out.append(convex[0])
		out.append(convex[k])
		out.append(convex[k + 1])
	return out


var _glow := Batch.new()
var _glow_was := []      # what _glow shows: [q, the treat's tile, arrows shown, tile size]
var _tracks := Batch.new()
var _tracks_was := []    # what _tracks shows: [path, tile size]
var _shapes := {}        # shapes as triangles, made once: a glowing tile, the arrow each way, a track dot


## The glow on each tile where the pup expects a treat, and the arrow that way, as one draw call (each glow one
## rounded shape, as Mascots._rrect draws it; each arrow a short line with a filled head, as on the start map).
func _draw_glow() -> void:
	var show_best := stage != "done"
	var tc := treat_cell()
	if [q, tc, show_best, cell] != _glow_was:
		_glow_was = [q.duplicate(), tc, show_best, cell]
		_glow.clear()
		var key := "glow %.1f" % cell
		if not _shapes.has(key):
			var r := Rect2(Vector2(4, 4), Vector2(cell - 8, cell - 8))
			var corners := [r.position + Vector2(r.size.x - 10.0, 10.0), r.position + r.size - Vector2(10.0, 10.0),
				r.position + Vector2(10.0, r.size.y - 10.0), r.position + Vector2(10.0, 10.0)]
			var pts := PackedVector2Array()
			for c in 4:
				for j in 7:
					pts.append(corners[c] + Vector2.from_angle(c * PI / 2.0 - PI / 2.0 + j * (PI / 2.0) / 6.0) * 10.0)
			_shapes[key] = tris(pts)
		if not _shapes.has("arrow 0"):
			for a in 4:   # round its tile's middle: the line, a round tail and a filled head
				var d := Vector2(DIRS[a])
				var side := d.orthogonal()
				var arrow := tris(PackedVector2Array([-d * 13 + side * 2, d * 3 + side * 2, d * 3 - side * 2, -d * 13 - side * 2]))
				var tail := PackedVector2Array()
				for i in 8:
					tail.append(-d * 13 + Vector2.from_angle(i * TAU / 8.0) * 2.0)
				arrow.append_array(tris(tail))
				arrow.append_array(tris(PackedVector2Array([d * 14, d * 1 + side * 8, d * 1 - side * 8])))
				_shapes["arrow %d" % a] = arrow
		var tile: PackedVector2Array = _shapes[key]
		var arrows := []
		for y in GRID:
			for x in GRID:
				var c := Vector2i(x, y)
				if c == MIDDLE:
					continue
				var v := best_value(idx(c))
				if v > 0.0:
					_glow.add(tile, Color(Robot.SUN, 0.55 * clampf(v, 0.0, 1.0)), origin + Vector2(c) * cell)
				if show_best and v > 0.02 and c != tc:
					arrows.append(idx(c))
		# The arrows after every glow: each sits inside its own tile, so it still lies over its own glow only.
		for s in arrows:
			var a := 0
			for k in range(1, 4):
				if q[s * 4 + k] > q[s * 4 + a]:
					a = k
			_glow.add(_shapes["arrow %d" % a], Color(ARROW, 0.85), cell_pos(cell_of(s)))
	_glow.draw(cv)


## Tracks of this try: little pairs of wheel marks, fading towards the start (one draw call).
func _draw_tracks() -> void:
	if [path, cell] != _tracks_was:
		_tracks_was = [path.duplicate(), cell]
		_tracks.clear()
		if not _shapes.has("dot"):
			var ring := PackedVector2Array()
			for i in 12:
				ring.append(Vector2.from_angle(i * TAU / 12.0) * 3.5)
			_shapes["dot"] = tris(ring)
		var dot: PackedVector2Array = _shapes["dot"]
		for i in path.size():
			var k := float(i) / maxf(path.size(), 1.0)
			var tp2 := cell_pos(path[i]) + Vector2(sin(i * 2.1), cos(i * 1.7)) * 12.0
			for sx in [-5.0, 5.0]:
				_tracks.add(dot, Color(0.42, 0.35, 0.31, 0.1 + 0.22 * k), tp2 + Vector2(sx, 0))
	_tracks.draw(cv)


## The start mat, centred on (0, 0) (drawn once, as a stamp).
func _paint_start(ks: float) -> void:
	cv.draw_circle(Vector2(0, 4), 41.0 * ks, Color(0, 0, 0, 0.06))
	cv.draw_circle(Vector2.ZERO, 40.0 * ks, AMBER.lightened(0.62))
	cv.draw_arc(Vector2.ZERO, 36.0 * ks, 0, TAU, 40, AMBER, 6.0)
	for k in 16:
		var a := k * TAU / 16.0
		cv.draw_arc(Vector2.ZERO, 27.0 * ks, a, a + TAU / 32.0, 4, Color(AMBER, 0.55), 2.5)
	cv.draw_circle(Vector2.ZERO, 9.0, AMBER)
	cv.draw_circle(Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.55))


## A kid's tray (2 to 4 players): a cream mat with an amber rim at their seat, upright for them, with two slots.
func _draw_tray(seat: int) -> void:
	var a: float = Players.seats[seat]
	var c := CENTRE + Vector2.from_angle(a) * TRAY_R
	var w := 2.0 * (TRAY_SLOT + SLOT_R) + 14.0
	var h := 2.0 * SLOT_R + 12.0
	cv.draw_set_transform(c, Players.facing(seat), Vector2.ONE)
	Mascots._rrect(cv, Rect2(Vector2(-w / 2.0, -h / 2.0 + 5.0), Vector2(w, h)), 24.0, Color(0, 0, 0, 0.06))
	Mascots._rrect(cv, Rect2(Vector2(-w / 2.0, -h / 2.0), Vector2(w, h)), 24.0, AMBER)
	Mascots._rrect(cv, Rect2(Vector2(-w / 2.0 + 5.0, -h / 2.0 + 5.0), Vector2(w - 10.0, h - 10.0)), 20.0, Color("fffaf2"))
	for sx in [-TRAY_SLOT, TRAY_SLOT]:
		for k in 14:
			var t := k * TAU / 14.0
			cv.draw_arc(Vector2(sx, 0), SLOT_R - 4.0, t, t + TAU / 28.0, 4, Color(AMBER, 0.6), 2.5)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Where a piece goes (2 to 4 players): a faint dashed outline on its tile, amber for the treat, blue for a puddle.
## Centred on (0, 0) (drawn once, as a stamp).
func _paint_outline(kind: String) -> void:
	var p := Vector2.ZERO
	var col := AMBER if kind == "treat" else Color("7fb0d6")
	cv.draw_circle(p, cell * 0.36, Color(col, 0.16))
	for k in 16:
		var t := k * TAU / 16.0
		cv.draw_arc(p, cell * 0.36, t, t + TAU / 32.0, 4, Color(col, 0.75), 3.0)


## The robot pup: a small peach robot (not a pet: the README says the AI is not alive), with a screen face, two
## little bolt ears, wheels, and an antenna. Happy eyes and hearts after a treat; rings spread after a splash.
func _draw_pup() -> void:
	var p := pup_pos
	var since := time - result_at
	if last_result == "splash" and since < 0.8:
		for k in 2:
			cv.draw_arc(p, 20.0 + since * 60.0 + k * 14.0, 0, TAU, 32, Color(0.61, 0.79, 0.91, 0.8 * (1.0 - since / 0.8)), 4.0)
	var glad := last_result == "treat" and since < 1.0
	stamp("trying pup %s" % glad, Vector2(40, 50), _paint_pup.bind(glad), p)   # one picture a frame (Stamp)
	if glad:
		for k in 3:   # hearts floating up, fading (one picture each)
			stamp("trying heart", Vector2(8, 8), _paint_heart, p + Vector2(-20 + k * 20, -54 - since * 30.0), 0.0,
				Color(1, 1, 1, 1.0 - since))


## The pup's body, centred on (0, 0) (drawn once for each face, as a stamp).
func _paint_pup(glad: bool) -> void:
	cv.draw_circle(Vector2(0, 6), 31.0, Color(0, 0, 0, 0.08))
	for sx in [-1.0, 1.0]:
		cv.draw_circle(Vector2(sx * 17, 26), 8.0, Color("6b5a50"))          # wheels
		cv.draw_circle(Vector2(sx * 17, 26), 3.0, Color("a8968a"))
		Items._ellipse(cv, Vector2(sx * 27, -20), 7.0, 10.0, Robot.PEACH_DARK, sx * 0.5)   # bolt ears
	cv.draw_line(Vector2(0, -28), Vector2(0, -42), Robot.SCREEN, 3.0)
	cv.draw_circle(Vector2(0, -44), 5.0, Robot.SUN)
	cv.draw_circle(Vector2.ZERO, 30.0, Robot.PEACH)
	Mascots._rrect(cv, Rect2(Vector2(-19, -14), Vector2(38, 25)), 9.0, Robot.SCREEN)
	for sx in [-8.0, 8.0]:
		if glad:
			cv.draw_arc(Vector2(sx, 0), 4.0, PI * 1.1, PI * 1.9, 8, Robot.GLOW, 2.5)
		else:
			cv.draw_circle(Vector2(sx, -2), 4.0, Robot.GLOW)
	cv.draw_circle(Vector2(-17, -18), 4.0, Color(1, 1, 1, 0.35))   # a shine
	for sx in [-1.0, 1.0]:
		cv.draw_circle(Vector2(sx * 22, 12), 4.0, Color(Robot.CHEEK, 0.8))


## A little heart, centred on (0, 0) (a stamp, faded by its tint).
func _paint_heart() -> void:
	cv.draw_circle(Vector2(-3, 0), 4.0, Robot.CHEEK)
	cv.draw_circle(Vector2(3, 0), 4.0, Robot.CHEEK)
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-7, 1), Vector2(7, 1), Vector2(0, 8)]), Robot.CHEEK)


## The stamp a piece shows (its picture for each lift step).
func _piece_key(p: PieceScript) -> String:
	return "trying treat %d" % roundi(p.lift * Card.LIFT_STEPS) if p.kind == "treat" else "trying puddle"


## True once stamp `key` is a finished picture. A piece only redraws when its look changes, so until then it keeps
## redrawing (otherwise it would stay drawn shape by shape, as on its first frame).
func _stamp_ready(key: String) -> bool:
	var e = Stamp._cache.get(key)
	return e != null and Engine.get_frames_drawn() - e.made_at >= Stamp.READY_AFTER


## How much a piece is squashed right now (as piece.gd squashes it; a stamp sets its own size).
func _squash(p: PieceScript) -> Vector2:
	return Vector2.ONE * (1.0 + 0.08 * sin(p._t * 30.0) if p.is_squishing() else 1.0)


## The treat: a round biscuit with chocolate chips, as on the start map (one picture: Stamp).
func _paint_treat(ci: CanvasItem, _lift: float) -> void:
	var p := ci as PieceScript
	var lift := roundi(p.lift * Card.LIFT_STEPS) / float(Card.LIFT_STEPS)
	# Every lift step's picture is made when the first treat shows, and kept: made on a pick-up (and again after a
	# pause, once unused ones were freed) they were a small stutter on the table. See-through while being made.
	for step in Card.LIFT_STEPS + 1:
		var key := "trying treat %d" % step
		if not Stamp.has(key):
			Stamp.keep(key)
			Stamp.draw(ci, key, Vector2(31, 44), _treat_pic.bind(step / float(Card.LIFT_STEPS)), Vector2.ZERO, 0.0,
				Color(1, 1, 1, 0))
	Stamp.draw(ci, _piece_key(p), Vector2(31, 44), _treat_pic.bind(lift), Vector2.ZERO, 0.0, Color.WHITE, _squash(p))


func _treat_pic(ci: CanvasItem, lift: float) -> void:
	ci.draw_circle(Vector2(0, 5 + 8 * lift), 30.0, Color(0, 0, 0, 0.08))
	ci.draw_circle(Vector2.ZERO, 30.0, Color("e8b46a"))
	ci.draw_circle(Vector2.ZERO, 24.0, Color("efc685"))
	for d in [Vector2(-9, -8), Vector2(8, -5), Vector2(-2, 9), Vector2(11, 9), Vector2(-13, 6)]:
		ci.draw_circle(d, 3.5, Color("8a5a3c"))
	ci.draw_circle(Vector2(-12, -14), 4.0, Color(1, 1, 1, 0.45))


## A puddle: soft blobs with a darker edge, a lighter middle and a shine (one picture: Stamp).
func _paint_puddle(ci: CanvasItem, _lift: float) -> void:
	var p := ci as PieceScript
	Stamp.draw(ci, _piece_key(p), Vector2(40, 38), _puddle_pic, Vector2.ZERO, 0.0, Color.WHITE, _squash(p))


func _puddle_pic(ci: CanvasItem) -> void:
	var col := Color("9cc9e8")
	var blobs := [[Vector2(-10, 2), 26.0], [Vector2(12, -6), 22.0], [Vector2(8, 14), 18.0]]
	for b in blobs:
		ci.draw_circle(b[0] + Vector2(0, 2), b[1] + 2.0, col.darkened(0.1))
	for b in blobs:
		ci.draw_circle(b[0], b[1], col)
	ci.draw_circle(Vector2(-4, 2), 14.0, col.lightened(0.12))
	Items._ellipse(ci, Vector2(-12, -9), 9.0, 4.0, Color(1, 1, 1, 0.55), -0.4)
	ci.draw_circle(Vector2(14, -10), 3.0, Color(1, 1, 1, 0.5))


# ---------------------------------------------------------------- the robot's thought bubble

const THINK_R := 62.0      # the thought picture is drawn for a bubble this size (RobotTalk gives about this)
const THINK_CELL := 14.0   # a tile of the little rug in it


## The robot's thought bubble when a level is won (PlayLevel; docs/ROBOT-TALK.md, "7. Robot puppy"): the rug, small,
## with the way the pup learned as arrows from its start to the treat. Level 2: the puddles it learned to go round.
## Level 3 and the top stage: the treat where it moved to, and a faint one where it was. All one picture (a stamp,
## made at the win), so the bubble costs one draw a frame.
func _talk_thought() -> Callable:
	var way := learned_way()
	if way.size() < 2:
		return Callable()
	var data := {"way": Array(way), "start": start_cell, "treat": treat_cell(), "puddles": Array(puddle_cells()),
		"was": treat_was if moved else Vector2i(-1, -1), "tiles": _look()["tiles"]}
	var key := "trying thought %d" % data.hash()
	var paint := _paint_thought.bind(data)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, Vector2.ONE * THINK_R, paint, at, 0.0, Color.WHITE, Vector2.ONE * (r / THINK_R))


## The way the pup has learned: from its start, always the way it expects the most from (as its arrows show), to the
## treat. If that doesn't get there (it may not, when it was won after MAX_TRIES), its last try if that found the
## treat, or else the shortest way round the puddles.
func learned_way() -> Array[Vector2i]:
	var tc := treat_cell()
	var wet := puddle_cells()
	var way: Array[Vector2i] = [start_cell]
	while way[-1] != tc and way.size() <= GRID * GRID:
		var s := idx(way[-1])
		var a := 0
		for k in range(1, 4):
			if q[s * 4 + k] > q[s * 4 + a]:
				a = k
		var n: Vector2i = way[-1] + DIRS[a]
		if not on_rug(n) or n in way or n in wet:
			break   # (a bump, going round in a loop, or a splash: it hasn't learned the whole way)
		way.append(n)
	if way[-1] == tc:
		return way
	if last_result == "treat" and not path.is_empty() and path[-1] == tc:
		return path.duplicate()
	return way_between(start_cell, tc, wet)


## The thought picture (see _talk_thought), centred on (0, 0), for a bubble THINK_R across the middle.
func _paint_thought(ci: CanvasItem, d: Dictionary) -> void:
	var c := THINK_CELL
	var o := -Vector2.ONE * GRID * c / 2.0   # the little rug's top left tile corner
	var at := func(t: Vector2i) -> Vector2: return o + (Vector2(t) + Vector2(0.5, 0.5)) * c
	Things._soft_poly(ci, _box_poly(o - Vector2(4, 4), -o + Vector2(4, 4)), 4.0, AMBER)   # the rug's border
	ci.draw_rect(Rect2(o, Vector2.ONE * GRID * c), d["tiles"][0])
	for y in GRID:
		for x in GRID:
			if (x + y) % 2 == 1:
				ci.draw_rect(Rect2(o + Vector2(x, y) * c, Vector2(c, c)), d["tiles"][1])
	ci.draw_circle(at.call(MIDDLE), c * 0.45, Robot.PEACH)   # the big robot, in the middle
	for p in d["puddles"]:
		ci.draw_circle(at.call(p), c * 0.46, Color("9cc9e8"))
		ci.draw_circle(at.call(p) + Vector2(-2, -2), c * 0.15, Color(1, 1, 1, 0.55))
	if d["was"] != Vector2i(-1, -1):   # where the treat was: a faint biscuit
		ci.draw_circle(at.call(d["was"]), c * 0.42, Color(Color("e8b46a"), 0.4))
	# The start mat, then the way as arrows (one each step, as the pup's arrows on the rug), then the treat.
	ci.draw_circle(at.call(d["start"]), c * 0.5, AMBER.lightened(0.55))
	ci.draw_arc(at.call(d["start"]), c * 0.42, 0, TAU, 16, AMBER, 2.5)
	ci.draw_circle(at.call(d["start"]), 2.5, AMBER)
	var way: Array = d["way"]
	for i in way.size() - 1:
		var a: Vector2 = at.call(way[i])
		var b: Vector2 = at.call(way[i + 1])
		var dir := (b - a).normalized()
		var tip := (a + b) / 2.0 + dir * 4.5 if i < way.size() - 2 else b - dir * c * 0.5
		ci.draw_line(tip - dir * c * 0.8, tip - dir * 4.0, ARROW, 3.0)
		ci.draw_colored_polygon(PackedVector2Array([tip, tip - dir * 6.5 + dir.orthogonal() * 5.0,
			tip - dir * 6.5 - dir.orthogonal() * 5.0]), ARROW)
	var t: Vector2 = at.call(d["treat"])
	ci.draw_circle(t, c * 0.55, Color("e8b46a"))
	ci.draw_circle(t, c * 0.42, Color("efc685"))
	for chip in [Vector2(-2.5, -2), Vector2(2.5, -1), Vector2(-0.5, 2.5)]:
		ci.draw_circle(t + chip, 1.4, Color("8a5a3c"))
