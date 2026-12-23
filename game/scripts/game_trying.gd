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
##   level 3: 4 or 5 puddles, and once the pup knows the way the treat rolls to a far new tile.
## `fixed = true` (set before the level is added) plays the old hand-made layout; check_trying uses it.

const PieceScript := preload("res://scripts/piece.gd")

const GRID := 7
const CELL := 96.0
const ORIGIN := Vector2(540, 540) - Vector2(GRID * CELL / 2.0, GRID * CELL / 2.0)
const MIDDLE := Vector2i(3, 3)        # the big robot sits here: no tile
const START := Vector2i(0, 3)
const TREAT_AT := Vector2i(6, 3)
const TREAT_MOVED := Vector2i(3, 6)   # level 3: where the treat rolls to
const PUDDLES_2: Array[Vector2i] = [Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4)]
## Random layouts, per level: [fewest steps from start to treat with no puddles (min, max), puddles (min, max)].
const LAYOUT := {1: [4, 6, 0, 0], 2: [6, 8, 3, 4], 3: [6, 8, 4, 5]}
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
var first_after_move: Array[Vector2i] = []   # level 3: where the first try after the move went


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
	puddles.clear()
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
		_toys.erase(n)      # new toys by the rim each run
	_backdrop_level = 0     # draw the backdrop again (new toys, or the same level started again)
	_new_try()


## Where things go for level n: {"start", "treat", "puddles", "moved"} (moved: level 3's new treat tile).
## Random unless `fixed`; every layout has a way through, and the puddles really are in the way.
func make_layout(n: int) -> Dictionary:
	if fixed:
		var pf: Array[Vector2i] = []
		if n == 2:
			pf.assign(PUDDLES_2)
		return {"start": START, "treat": TREAT_AT, "puddles": pf, "moved": TREAT_MOVED}
	var spec: Array = LAYOUT[clampi(n, 1, 3)]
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
	p.target_pos = Vector2.ZERO
	add_child(p)
	return p


# ---------------------------------------------------------------- the rug

func idx(c: Vector2i) -> int:
	return c.y * GRID + c.x


func cell_of(i: int) -> Vector2i:
	return Vector2i(i % GRID, i / GRID)


func cell_pos(c: Vector2i) -> Vector2:
	return ORIGIN + (Vector2(c) + Vector2(0.5, 0.5)) * CELL


func cell_at(p: Vector2) -> Vector2i:
	var c := Vector2i(floori((p.x - ORIGIN.x) / CELL), floori((p.y - ORIGIN.y) / CELL))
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
	treat.slot = idx(moved_to)
	treat.squish(1.2)
	Sfx.play("pop")


func _play_step(delta: float) -> void:
	# Pieces sit on their tiles unless a finger holds them.
	for p in [treat] + puddles:
		if p != null and p.state == "belt":
			p.target_pos = cell_pos(cell_of(p.slot))
			p.target_rot = 0.0
	pup_pos = pup_pos.lerp(cell_pos(pup_cell), 1.0 - exp(-14.0 * delta))
	robot.look_at_pos = pup_pos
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
	if treat != null and not (level_no == 3 and moved):
		out.append(treat)
	if level_no == 2:
		for p in puddles:
			out.append(p)
	return out


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	var cell := cell_at(c.target_pos)
	var taken := [start_cell, treat_cell()] + puddle_cells()
	if cell == Vector2i(-1, -1) or cell in taken:
		return   # back to its tile
	(c as PieceScript).slot = idx(cell)
	streak = 0
	Sfx.play("drop")


func _play_tap(p: Vector2) -> bool:
	if p.distance_to(pup_pos) <= 40.0:
		robot.set_mood("giggle", 0.5)
		return true
	return false


func _play_progress() -> bool:
	return tries > 0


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
]
const RUG_PAD := 18.0         # the rug's border round the tiles
const TOY_R := 448.0
const TOY_ANGLES := [-0.3, 0.3, 1.27, 1.87, 2.84, 3.44, 4.41, 5.01]   # beside each side of the rug, clear of its corners
const ARROW := Color("9c7b62")

var _toys := {}    # per level: the toys by the rim, made once so their small random tints stay put
var _backdrop: Node2D          # the floor, toys and rug, drawn once per level (not every frame)
var _backdrop_level := 0


## Draws the parts that never move behind the level, and only again when the level changes.
class Backdrop extends Node2D:
	var game
	func _draw() -> void:
		game._paint_backdrop(self)


func _look() -> Dictionary:
	return LOOKS[clampi(level_no - 1, 0, LOOKS.size() - 1)]


func _toy_items() -> Array:
	if not _toys.has(level_no):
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
		_toys[level_no] = out
	return _toys[level_no]


func _box_poly(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)])


func _tile(ci: CanvasItem, c: Vector2i, inset: float, col: Color) -> void:
	var p := ORIGIN + Vector2(c) * CELL
	Things._soft_poly(ci, _box_poly(p + Vector2(inset, inset), p + Vector2(CELL - inset, CELL - inset)), 10.0, col)


func _make_backdrop() -> void:
	_backdrop = Backdrop.new()
	_backdrop.game = self
	_backdrop.show_behind_parent = true
	add_child(_backdrop)
	move_child(_backdrop, 0)


## The floor, the toys, the rug and its plain tiles (on the backdrop node).
func _paint_backdrop(ci: CanvasItem) -> void:
	var lk := _look()
	ci.draw_circle(CENTRE, TABLE_R, lk["floor"])
	# Floor planks: long boards across the table, with a joint here and there.
	for k in range(-8, 9):
		var y := 540.0 + k * 64.0
		var half := sqrt(maxf(0.0, 525.0 * 525.0 - (y - 540.0) * (y - 540.0)))
		if half > 20.0:
			ci.draw_line(Vector2(540 - half, y), Vector2(540 + half, y), lk["plank"], 3.0)
			var jx := 540.0 + (190.0 if k % 2 == 0 else -150.0) + (k % 3) * 70.0
			if absf(jx - 540.0) < half - 20.0:
				ci.draw_line(Vector2(jx, y), Vector2(jx, y + 64.0), lk["plank"], 3.0)
	# Toys lying by the rim, upright for the nearest side.
	var toys := _toy_items()
	for k in toys.size():
		var tp: Vector2 = CENTRE + Vector2.from_angle(TOY_ANGLES[k]) * TOY_R
		ci.draw_set_transform(tp, facing(tp), Vector2.ONE)
		Things.draw(ci, toys[k], Vector2.ZERO, 34.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The rug: a fringe at the top and bottom, a soft shadow, the amber border with a stripe, then the tiles.
	var size := GRID * CELL
	var r0 := ORIGIN - Vector2(RUG_PAD, RUG_PAD)
	var r1 := ORIGIN + Vector2(size, size) + Vector2(RUG_PAD, RUG_PAD)
	for f in range(int(r0.x) + 12, int(r1.x) - 6, 14):
		ci.draw_line(Vector2(f, r0.y + 2), Vector2(f, r0.y - 13), AMBER.lightened(0.25), 3.0)
		ci.draw_line(Vector2(f, r1.y - 2), Vector2(f, r1.y + 13), AMBER.lightened(0.25), 3.0)
	Things._soft_poly(ci, _box_poly(r0 + Vector2(0, 7), r1 + Vector2(0, 7)), 18.0, Color(0, 0, 0, 0.07))
	Things._soft_poly(ci, _box_poly(r0, r1), 18.0, AMBER)
	Things._soft_poly(ci, _box_poly(r0 + Vector2(7, 7), r1 - Vector2(7, 7)), 12.0, lk["stripe"])
	Things._soft_poly(ci, _box_poly(r0 + Vector2(11, 11), r1 - Vector2(11, 11)), 10.0, AMBER.lightened(0.55))
	for y in GRID:
		for x in GRID:
			var c := Vector2i(x, y)
			if c != MIDDLE:
				_tile(ci, c, 4.0, lk["tiles"][(x + y) % 2])
	# The wooden rim, as draw_table draws it.
	for i in 48:
		var a0 := i * TAU / 48.0
		ci.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)


func _draw() -> void:
	if _backdrop == null:
		_make_backdrop.call_deferred()
		draw_table(_look()["floor"])   # just for the first frame
	elif _backdrop_level != level_no:
		_backdrop_level = level_no
		_backdrop.queue_redraw()
	# What changes: the glow where the pup expects a treat, its arrows, the start cushion, tracks and the pup.
	var show_best := stage != "done"
	for y in GRID:
		for x in GRID:
			var c := Vector2i(x, y)
			if c == MIDDLE:
				continue
			var v := best_value(idx(c))
			if v > 0.0:
				# One rounded shape (not _tile, whose overlapping parts would show darker edges when see-through).
				Mascots._rrect(self, Rect2(ORIGIN + Vector2(c) * CELL + Vector2(4, 4), Vector2(CELL - 8, CELL - 8)), 10.0,
					Color(Robot.SUN, 0.55 * clampf(v, 0.0, 1.0)))
			if show_best and v > 0.02 and c != treat_cell():
				_draw_arrow(idx(c))
	# The start: a pale round mat with an amber ring and an amber dot (the pup's start dot on the start map).
	var sp := cell_pos(start_cell)
	draw_circle(sp + Vector2(0, 4), 41.0, Color(0, 0, 0, 0.06))
	draw_circle(sp, 40.0, AMBER.lightened(0.62))
	draw_arc(sp, 36.0, 0, TAU, 40, AMBER, 6.0)
	for k in 16:
		var a := k * TAU / 16.0
		draw_arc(sp, 27.0, a, a + TAU / 32.0, 4, Color(AMBER, 0.55), 2.5)
	draw_circle(sp, 9.0, AMBER)
	draw_circle(sp + Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.55))
	# Tracks of this try: little pairs of wheel marks, fading towards the start.
	for i in path.size():
		var k := float(i) / maxf(path.size(), 1.0)
		var tp2 := cell_pos(path[i]) + Vector2(sin(i * 2.1), cos(i * 1.7)) * 12.0
		for sx in [-5.0, 5.0]:
			draw_circle(tp2 + Vector2(sx, 0), 3.5, Color(0.42, 0.35, 0.31, 0.1 + 0.22 * k))
	_draw_pup()
	draw_level_dots(150.0)
	draw_ripples()


## The way the pup would go from this tile: a short line with a filled head, as on the start map.
func _draw_arrow(s: int) -> void:
	var a := 0
	for k in range(1, 4):
		if q[s * 4 + k] > q[s * 4 + a]:
			a = k
	var c := cell_pos(cell_of(s))
	var d := Vector2(DIRS[a])
	var side := d.orthogonal()
	draw_line(c - d * 13, c + d * 3, Color(ARROW, 0.85), 4.0)
	draw_circle(c - d * 13, 2.0, Color(ARROW, 0.85))
	draw_colored_polygon(PackedVector2Array([c + d * 14, c + d * 1 + side * 8, c + d * 1 - side * 8]), Color(ARROW, 0.85))


## The robot pup: a small peach robot (not a pet: the README says the AI is not alive), with a screen face, two
## little bolt ears, wheels, and an antenna. Happy eyes and hearts after a treat; rings spread after a splash.
func _draw_pup() -> void:
	var p := pup_pos
	var since := time - result_at
	if last_result == "splash" and since < 0.8:
		for k in 2:
			draw_arc(p, 20.0 + since * 60.0 + k * 14.0, 0, TAU, 32, Color(0.61, 0.79, 0.91, 0.8 * (1.0 - since / 0.8)), 4.0)
	draw_circle(p + Vector2(0, 6), 31.0, Color(0, 0, 0, 0.08))
	for sx in [-1.0, 1.0]:
		draw_circle(p + Vector2(sx * 17, 26), 8.0, Color("6b5a50"))          # wheels
		draw_circle(p + Vector2(sx * 17, 26), 3.0, Color("a8968a"))
		Items._ellipse(self, p + Vector2(sx * 27, -20), 7.0, 10.0, Robot.PEACH_DARK, sx * 0.5)   # bolt ears
	draw_line(p + Vector2(0, -28), p + Vector2(0, -42), Robot.SCREEN, 3.0)
	draw_circle(p + Vector2(0, -44), 5.0, Robot.SUN)
	draw_circle(p, 30.0, Robot.PEACH)
	Mascots._rrect(self, Rect2(p + Vector2(-19, -14), Vector2(38, 25)), 9.0, Robot.SCREEN)
	var glad := last_result == "treat" and since < 1.0
	for sx in [-8.0, 8.0]:
		if glad:
			draw_arc(p + Vector2(sx, 0), 4.0, PI * 1.1, PI * 1.9, 8, Robot.GLOW, 2.5)
		else:
			draw_circle(p + Vector2(sx, -2), 4.0, Robot.GLOW)
	draw_circle(p + Vector2(-17, -18), 4.0, Color(1, 1, 1, 0.35))   # a shine
	for sx in [-1.0, 1.0]:
		draw_circle(p + Vector2(sx * 22, 12), 4.0, Color(Robot.CHEEK, 0.8))
	if glad:
		for k in 3:
			var h := p + Vector2(-20 + k * 20, -54 - since * 30.0)
			var col := Color(Robot.CHEEK, 1.0 - since)
			draw_circle(h + Vector2(-3, 0), 4.0, col)
			draw_circle(h + Vector2(3, 0), 4.0, col)
			draw_colored_polygon(PackedVector2Array([h + Vector2(-7, 1), h + Vector2(7, 1), h + Vector2(0, 8)]), col)


## The treat: a round biscuit with chocolate chips, as on the start map.
func _paint_treat(ci: CanvasItem, lift: float) -> void:
	ci.draw_circle(Vector2(0, 5 + 8 * lift), 30.0, Color(0, 0, 0, 0.08))
	ci.draw_circle(Vector2.ZERO, 30.0, Color("e8b46a"))
	ci.draw_circle(Vector2.ZERO, 24.0, Color("efc685"))
	for d in [Vector2(-9, -8), Vector2(8, -5), Vector2(-2, 9), Vector2(11, 9), Vector2(-13, 6)]:
		ci.draw_circle(d, 3.5, Color("8a5a3c"))
	ci.draw_circle(Vector2(-12, -14), 4.0, Color(1, 1, 1, 0.45))


## A puddle: soft blobs with a darker edge, a lighter middle and a shine.
func _paint_puddle(ci: CanvasItem, _lift: float) -> void:
	var col := Color("9cc9e8")
	var blobs := [[Vector2(-10, 2), 26.0], [Vector2(12, -6), 22.0], [Vector2(8, 14), 18.0]]
	for b in blobs:
		ci.draw_circle(b[0] + Vector2(0, 2), b[1] + 2.0, col.darkened(0.1))
	for b in blobs:
		ci.draw_circle(b[0], b[1], col)
	ci.draw_circle(Vector2(-4, 2), 14.0, col.lightened(0.12))
	Items._ellipse(ci, Vector2(-12, -9), 9.0, 4.0, Color(1, 1, 1, 0.55), -0.4)
	ci.draw_circle(Vector2(14, -10), 3.0, Color(1, 1, 1, 0.5))
