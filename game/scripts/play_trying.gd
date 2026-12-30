extends "res://scripts/game_trying.gd"
## World 7, "Robot puppy", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: "make all 14 world like sandbox
## but with tasks that is like up for the user to figureout with a little guide"). AI idea: learning by trying
## (reinforcement): the pup tries, gets a treat when it does well, and gets quicker.
##
## No levels and nothing to finish. The playroom rug is open from the first second and never closes:
##   Play:   the robot pup keeps trying to reach its treat, from its cushion, over and over. Nobody shows it the way: it
##           learns from its own tries (Q-learning, as game_trying.gd): tiles glow where it expects a treat soon, little
##           arrows show the way it would go, and it walks quicker where it is sure (slow and sniffing where it isn't).
##           Kids drag the treat, the puddles (a splash ends a try) and later the toys to any tile, any time; the pup
##           learns again. A pat on the pup is a little reward for the step it just took (hearts; that tile starts to
##           glow). Dropping the treat on the pup feeds it: a big reward right there.
##   Wish:   the robot's thought cloud (WishCloud) shows the little rug with the treat in a tricky spot (behind puddles,
##           far off, past the blocks or through the tunnel), and the same spot has a dashed ring on the rug. Once kids
##           put the treat there, each time the pup gets to it by a short way (at most SLACK steps more than the
##           shortest) fills a dot. Three dots: a little party, the robot's lesson, and the rug grows.
##   Grows:  each wish done, a new rug look (and new toys lying by the rim), and the first three times something new to
##           play with: toy blocks (a wall the pup bonks into and learns to go round), a play tunnel (go in one end, pop
##           out of the other: a shortcut the pup can find), and a ball (tap or flick it; it rolls about, and the pup
##           nudges it when they meet). Then the next wish: a new spot and new obstacles, a little harder each time.
## Kids can ignore the wish: the pup's tries, the toys and its learning go on anyway. It can't get stuck: the treat is
## always there and the wish spot is kept clear and always reachable (nothing may be put where it would block the way
## to the treat or to the spot), and the pup never stops trying new things a little (and more when it keeps missing),
## so it always finds the short way in the end.
## The hint hand shows dragging the treat onto the spot as the space opens, then only after HINT_AFTER seconds with no
## progress (the treat put on a spot, a dot filled, a wish come true) and a quiet table.

const TALK_KEY := "play_trying"
const WISH_DOTS := 3           # short ways to the treat on the spot to make a wish come true
const CHEER_SECONDS := 2.6
const HINT_AFTER := 20.0
## The new things to play with, in the order they come.
const NEW_TOYS: Array[String] = ["blocks", "tunnel", "ball"]
const PLAY_MAX_STEPS := 48     # a try gives up (a yawn) after this many steps
const EPS_START := 0.3         # how often it just tries something new, after the world changed ...
const EPS_MIN := 0.04          # ... and at least this often, however sure it is
const CURIOUS_AFTER := 4       # this many tries without a short way: it gets curious again
const EPS_CURIOUS := 0.1
const CURIOUS_BONUS := 1.0     # ... and then a way it never tried here looks better than anything it knows
const WISH_KEEP := 0.5         # a new wish: it remembers half of what it expected (old habits fade a little)
const PAT := 0.35              # a pat: this much reward for the step it just took
const BONK := -0.25            # bumping into the blocks
const STEP_SLOW := 0.26        # seconds a step where it has no idea ...
const STEP_FAST := 0.11        # ... and where it is sure
const SPOT_OFF: Array[Vector2i] = [Vector2i(3, 0), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(2, 2), Vector2i(3, 2),
	Vector2i(4, 2), Vector2i(2, 3), Vector2i(4, 3), Vector2i(3, 4)]   # under the wish cloud or the big robot: no spot
## Under the wish cloud: a wish puts no puddle, block or tunnel there.
const CLOUD_TILES: Array[Vector2i] = [Vector2i(3, 0), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(3, 2)]
const BALL_R := 22.0
const BALL_FRICTION := 1.1
const CLOUD_FADE := 0.4        # the cloud fades to this while the pup or a held piece is under it
## The wish cloud is painted a bit bigger than the other worlds' (a whole little rug is in it) and a little higher,
## clear of the robot's head.
const CLOUD_SCALE := 1.0   # (WishCloud itself is drawn bigger now)
const WISH_HALF := WishCloud.HALF * CLOUD_SCALE
const CLOUD_AT := WishCloud.AT + Vector2(0, -24)

## Rug looks as the space grows (the amber border stays; the stripe, tiles and floor change).
const PLAY_LOOKS := [
	{"floor": Color("ead6ba"), "plank": Color("dcc4a2"), "stripe": Color("f6b48f"), "tiles": [Color("fcf2e3"), Color("f6e5cd")]},
	{"floor": Color("e6d6c2"), "plank": Color("d7c4a8"), "stripe": Color("9cc9e8"), "tiles": [Color("f3f7f6"), Color("e4eef0")]},
	{"floor": Color("e9d8bf"), "plank": Color("dac6a6"), "stripe": Color("8cc084"), "tiles": [Color("f5f8ec"), Color("e8efd9")]},
	{"floor": Color("e8d5bd"), "plank": Color("dac4a5"), "stripe": Color("b39ddb"), "tiles": [Color("f7f3fb"), Color("ece6f4")]},
	{"floor": Color("e4cfae"), "plank": Color("d5bd98"), "stripe": Color("f7d46b"), "tiles": [Color("fffaf0"), Color("f8eccc")]},
	{"floor": Color("e7d3bf"), "plank": Color("d9c2a8"), "stripe": Color("f3a6b5"), "tiles": [Color("fdf3f4"), Color("f6e2e6")]},
]
const BLOCK_COLS := [Color("e27d8c"), Color("8fbfe0"), Color("f7d46b")]
const TUNNEL_COL := Color("8cc084")

var grow := 0                  # how many wishes came true this visit
var wish := 0                  # dots filled for this wish
var play := "play"             # "play", or "cheer" while a wish comes true
var spot := Vector2i(-1, -1)   # where the wish wants the treat
var last_spot := Vector2i(-1, -1)
var wish_lay := {}             # the wish as its picture shows it: spot, puddles, blocks, tunnel, start, tiles
var wish_id := 0               # names this wish's cloud pictures
var owned: Array[String] = []  # the new toys so far
var blocks: Array[PieceScript] = []
var tunnels: Array[PieceScript] = []   # the two ends of the play tunnel
var ball: PieceScript = null
var ball_vel := Vector2.ZERO
var tries_here := 0            # tries since the world last changed (the treat, an obstacle, a new wish)
var since_short := 0           # tries since the last short way
var tried := PackedInt32Array()   # how often it took each way from each tile since the world last changed
## What each way from each tile did last time (since the world last changed): where it led (-1: not tried), the reward,
## and whether the try ended there. After every try the pup thinks back over all of it (THINK_SWEEPS times), so a
## treat found one way also teaches the tiles it only passed once.
var led := PackedInt32Array()
var got := PackedFloat32Array()
var ended := PackedByteArray()
const THINK_SWEEPS := 3
var on_spot_once := false      # the treat has been put on a wish spot (the guided round's step is done)
var cloud_pop := -1.0          # seconds since the wish cloud popped (a wish came true), or -1
var pat_at := -9.0             # the last pat (or feed): hearts
var pup_pop := 1.0             # 0..1 popping out of the tunnel
var bump_at := -9.0            # bonked into the blocks
var puff := []                 # [where, time]: the tunnel end the pup went into
var _cloud: Node2D             # the wish cloud is drawn over the pieces
var _cloud_a := 1.0
var _flick := [Vector2.ZERO, -9.0]   # the last flick's velocity, and when
var _ball_grab := [Vector2.ZERO, -9.0]   # where and when the ball was picked up (a tap rolls it)
var _wish_keys: Array[String] = []
var _play_early := false


func _ready() -> void:
	TalkLines.add(TALK_KEY, {
		"goal": [
			{"en": "Can the puppy reach that treat?", "ms": "Boleh anak anjing sampai ke ganjaran itu?", "zh": "小狗能拿到那里的奖励吗？"},
			{"en": "Where should the treat go?", "ms": "Ganjaran itu patut pergi ke mana?", "zh": "奖励要放在哪里呢？"},
			{"en": "Can the puppy learn the way there?", "ms": "Boleh anak anjing belajar jalan ke sana?", "zh": "小狗能学会去那里的路吗？"}],
		"lesson": [
			{"en": "Now I know. Treats teach the way.", "ms": "Sekarang saya tahu. Ganjaran ajar jalannya.", "zh": "现在我知道了，奖励教它认路。"},
			{"en": "It tried, got treats, got quicker.", "ms": "Ia cuba, dapat ganjaran, jadi cepat.", "zh": "它试一试，得到奖励，越来越快。"},
			{"en": "Now I know. Each try teaches more.", "ms": "Sekarang saya tahu. Setiap cubaan ajar lagi.", "zh": "现在我知道了，每次尝试都学到更多。"}]})
	super()
	_cloud = Node2D.new()
	_cloud.z_index = 5   # over the resting pieces, under a lifted one (10) and the robot's talk
	_cloud.draw.connect(_draw_wish_cloud)
	add_child(_cloud)


func restart() -> void:
	grow = 0
	wish = 0
	play = "play"
	cloud_pop = -1.0
	last_spot = Vector2i(-1, -1)
	on_spot_once = false
	owned.clear()
	for p in blocks + tunnels:
		p.queue_free()
	blocks.clear()
	tunnels.clear()
	if ball != null:
		ball.queue_free()
		ball = null
	_toys.clear()
	super()


## The play space is one shared rug for 1 to 4 kids: no trays, everything on the rug for anyone.
func team() -> bool:
	return false


func talk_key() -> String:
	return TALK_KEY


func basket_at(_p: Vector2) -> int:
	return -1   # (no baskets on the rug)


## A fresh visit: a new cushion by the rug's edge, the treat close to it (the pup finds it at once), and the first
## wish's spot and puddle.
func _start_level(_n: int) -> void:
	stage = "play"
	phase_time = 0.0
	q.resize(GRID * GRID * 4)
	q.fill(0.0)
	visits.resize(GRID * GRID)
	visits.fill(0)
	tries = 0
	tried.resize(GRID * GRID * 4)
	led.resize(GRID * GRID * 4)
	got.resize(GRID * GRID * 4)
	ended.resize(GRID * GRID * 4)
	_forget_moves()
	tries_here = 0
	since_short = 0
	streak = 0
	moved = false
	for p in puddles:
		p.queue_free()
	puddles.clear()
	parts.clear()
	outlines.clear()
	cell = CELL
	robot.scale = Vector2.ONE
	origin = CENTRE - Vector2(GRID * cell / 2.0, GRID * cell / 2.0)
	var rim: Array[Vector2i] = []
	for c in _rug_tiles():
		var edge := c.x == 0 or c.y == 0 or c.x == GRID - 1 or c.y == GRID - 1
		var corner := (c.x == 0 or c.x == GRID - 1) and (c.y == 0 or c.y == GRID - 1)
		if edge and not corner:
			rim.append(c)
	start_cell = rim[randi() % rim.size()]
	if treat == null:
		treat = _piece("treat", _paint_treat)
	var near: Array[Vector2i] = []
	var none: Array[Vector2i] = []
	for c in _rug_tiles():
		if steps_between(start_cell, c, none) == 2:
			near.append(c)
	var tc: Vector2i = near[randi() % near.size()]
	treat.slot = idx(tc)
	treat.position = cell_pos(tc)
	treat.state = "belt"
	_runs += 1
	_tut_target.clear()
	_apply_wish(_make_wish(0))
	_new_try()
	goal_at = time


# ---------------------------------------------------------------- the rug and its things

func _rug_tiles() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in GRID:
		for x in GRID:
			var c := Vector2i(x, y)
			if on_rug(c):
				out.append(c)
	return out


func _cells(list: Array[PieceScript]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for p in list:
		if p.slot >= 0:
			out.append(cell_of(p.slot))
	return out


func block_cells() -> Array[Vector2i]:
	return _cells(blocks)


func tunnel_cells() -> Array[Vector2i]:
	if tunnels.size() == 2:
		return _cells(tunnels)
	var none: Array[Vector2i] = []
	return none


## Every piece that sits on a tile.
func tile_pieces() -> Array[PieceScript]:
	var out: Array[PieceScript] = [treat]
	out.append_array(puddles)
	out.append_array(blocks)
	out.append_array(tunnels)
	return out


## One shortest way from a to b round `walls`, through the tunnel `tun` (stepping onto one end lands on the other),
## both ends included; empty if there is none. Blocks are always walls; the tunnel is the one on the rug.
func way_between(a: Vector2i, b: Vector2i, avoid: Array[Vector2i]) -> Array[Vector2i]:
	var walls: Array[Vector2i] = []
	walls.append_array(avoid)
	walls.append_array(block_cells())
	return bfs(a, b, walls, tunnel_cells())


func bfs(a: Vector2i, b: Vector2i, walls: Array[Vector2i], tun: Array[Vector2i]) -> Array[Vector2i]:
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
			if not on_rug(n) or n in walls:
				continue
			if tun.size() == 2 and n in tun:
				n = tun[1] if n == tun[0] else tun[0]
			if not from.has(n):
				from[n] = c
				todo.append(n)
	return out


func bfs_steps(a: Vector2i, b: Vector2i, walls: Array[Vector2i], tun: Array[Vector2i]) -> int:
	var way := bfs(a, b, walls, tun)
	return way.size() - 1 if not way.is_empty() else -1


## The tile at the tunnel's other end, if c is one end; else c.
func through(c: Vector2i) -> Vector2i:
	var tun := tunnel_cells()
	if tun.size() == 2 and c in tun:
		return tun[1] if c == tun[0] else tun[0]
	return c


# ---------------------------------------------------------------- wishes

## How hard wish d is: [fewest steps to the spot (min, max)], [puddles (min, max)].
func _wish_spec(d: int) -> Array:
	match d:
		0:
			return [[4, 5], [1, 1]]
		1:
			return [[5, 6], [1, 2]]
		2:
			return [[5, 7], [2, 2]]
		3:
			return [[6, 8], [2, 3]]
	return [[6, 9], [3, 4]]


## A new wish (difficulty d): a spot for the treat, and puddles (and the blocks and tunnel once they are here) on or
## beside the short way, so the pup has to learn to go round (or through). Every wish has a way through (checked),
## its spot differs from the last, and the pup can still reach the treat where it lies now.
func _make_wish(d: int) -> Dictionary:
	var spec := _wish_spec(d)
	var tiles := _rug_tiles()
	var tc := treat_cell()
	var none: Array[Vector2i] = []
	var nb := 2 if owned.has("blocks") else 0
	var have_tunnel := owned.has("tunnel")
	for attempt in 4000:
		var sp: Vector2i = tiles[randi() % tiles.size()]
		if sp == start_cell or sp == tc or sp in SPOT_OFF:
			continue
		if last_spot != Vector2i(-1, -1) and absi(sp.x - last_spot.x) + absi(sp.y - last_spot.y) < 3:
			continue
		var way := bfs(start_cell, sp, none, none)
		var d0 := way.size() - 1
		if d0 < spec[0][0] or d0 > spec[0][1]:
			continue
		var keep_out := [start_cell, sp, tc]
		keep_out.append_array(CLOUD_TILES)
		var near: Array[Vector2i] = []
		for c in way:
			for dd in [Vector2i.ZERO] + DIRS:
				var w: Vector2i = c + dd
				if on_rug(w) and not w in keep_out and not w in near:
					near.append(w)
		near.shuffle()
		var on_way: Array[Vector2i] = []
		for c in way.slice(1, way.size() - 1):
			if not c in keep_out:
				on_way.append(c)
		var np: int = randi_range(spec[1][0], spec[1][1])
		var pud: Array[Vector2i] = []
		if np > 0 and not on_way.is_empty():
			pud.append(on_way[randi() % on_way.size()])
		for c in near:
			if pud.size() >= np:
				break
			if not c in pud:
				pud.append(c)
		var blk: Array[Vector2i] = []
		for c in near:
			if blk.size() >= nb:
				break
			if not c in pud:
				blk.append(c)
		if pud.size() < np or blk.size() < nb:
			continue
		var walls: Array[Vector2i] = []
		walls.append_array(pud)
		walls.append_array(blk)
		var d1 := bfs_steps(start_cell, sp, walls, none)
		if d1 < 0 or d1 > d0 + DETOUR_MAX or (d1 <= d0 and attempt < 3000):
			continue   # (no way, too long a way round, or the obstacles don't matter)
		var tun: Array[Vector2i] = []
		if have_tunnel:
			tun = _place_tunnel(d, sp, walls, d1, keep_out)
			if tun.is_empty():
				continue
		if bfs_steps(start_cell, tc, walls, tun) < 0:
			continue
		return {"spot": sp, "puddles": pud, "blocks": blk, "tunnel": tun}
	# (never seen: a plain wish, nothing in the way)
	var sp2 := tc
	for c in tiles:
		if c != start_cell and c != tc and not c in SPOT_OFF and bfs_steps(start_cell, c, none, none) >= 3:
			sp2 = c
			break
	var tun2: Array[Vector2i] = []
	if have_tunnel:
		for c in tiles:
			if c != start_cell and c != tc and c != sp2 and tun2.size() < 2:
				tun2.append(c)
	return {"spot": sp2, "puddles": none, "blocks": none, "tunnel": tun2}


## Where the tunnel goes for a wish: every other wish a shortcut (one end near the cushion, the other near the spot,
## so the short way goes through it), else it stays where it is if that's free (or goes to free tiles).
func _place_tunnel(d: int, sp: Vector2i, walls: Array[Vector2i], d1: int, keep_out: Array) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	var free: Array[Vector2i] = []
	for c in _rug_tiles():
		if not c in keep_out and not c in walls:
			free.append(c)
	if d % 2 == 0:
		var ends_a: Array[Vector2i] = []
		var ends_b: Array[Vector2i] = []
		for c in free:
			var from_start := bfs_steps(start_cell, c, walls, none)
			var to_spot := bfs_steps(c, sp, walls, none)
			if from_start >= 1 and from_start <= 2:
				ends_a.append(c)
			if to_spot >= 1 and to_spot <= 2:
				ends_b.append(c)
		ends_a.shuffle()
		ends_b.shuffle()
		for a in ends_a:
			for b in ends_b:
				if a == b or absi(a.x - b.x) + absi(a.y - b.y) < 4:
					continue
				var tun: Array[Vector2i] = [a, b]
				var d2 := bfs_steps(start_cell, sp, walls, tun)
				if d2 >= 0 and d2 <= d1 - 2:
					return tun
		return []
	var now := tunnel_cells()
	if now.size() == 2 and now[0] in free and now[1] in free and bfs_steps(start_cell, sp, walls, now) >= 0:
		return now
	free.shuffle()
	for a in free:
		for b in free:
			if a != b and absi(a.x - b.x) + absi(a.y - b.y) >= 4:
				var tun: Array[Vector2i] = [a, b]
				if bfs_steps(start_cell, sp, walls, tun) >= 0:
					return tun
	return []


## The wish goes on the rug: the puddles and toys glide to their new tiles (new ones pop in, spare ones go), and the
## cloud's pictures for every dot are made now (a stage change), the last wish's forgotten.
func _apply_wish(lay: Dictionary) -> void:
	spot = lay["spot"]
	last_spot = spot
	_set_pieces(puddles, lay["puddles"], "puddle", _paint_puddle)
	_set_pieces(blocks, lay["blocks"], "block", _paint_block)
	if tunnels.size() == 2 and lay["tunnel"].size() == 2:
		for k in 2:
			tunnels[k].slot = idx(lay["tunnel"][k])
	wish_lay = {"spot": spot, "puddles": Array(lay["puddles"]), "blocks": Array(lay["blocks"]),
		"tunnel": Array(tunnel_cells()), "start": start_cell, "tiles": _look()["tiles"]}
	for key in _wish_keys:
		Stamp.forget(key)
	_wish_keys.clear()
	wish_id += 1
	var pics := []
	for w in WISH_DOTS + 1:
		var key := _wish_key(w)
		_wish_keys.append(key)
		pics.append([key, WISH_HALF, _paint_wish.bind(wish_lay.duplicate(true), w)])
	early_pics(pics)


func _set_pieces(list: Array[PieceScript], at: Array, kind: String, painter: Callable) -> void:
	for i in at.size():
		var c: Vector2i = at[i]
		if i < list.size():
			list[i].slot = idx(c)
			list[i].state = "belt"
		else:
			var p := _piece(kind, painter)
			p.slot = idx(c)
			p.position = cell_pos(c)
			p.scale = Vector2.ONE * 0.2
			list.append(p)
	while list.size() > at.size():
		_vanish(list.pop_back())


func _vanish(p: PieceScript) -> void:
	p.tweened = true
	var tw := create_tween()
	tw.tween_property(p, "scale", Vector2.ZERO, 0.35)
	tw.tween_callback(p.queue_free)


func _wish_key(w: int) -> String:
	return "play trying wish %d %d" % [wish_id, w]


# ---------------------------------------------------------------- trying

func _step_time() -> float:
	var sure := clampf(best_value(idx(pup_cell)) * 1.6, 0.0, 1.0)
	return lerpf(STEP_SLOW, STEP_FAST, sure)


## As the game's, but it never stops trying new things a little, more after the world changed. When it keeps missing
## the short way it gets curious: a way it never took from here (since the world changed) beats all it knows, so it
## tries every way in turn and finds the short one in the end (one random step off its habit just leads back to it).
func _choose(s: int) -> int:
	var eps := maxf(EPS_MIN, EPS_START / (1.0 + tries_here * 0.5))
	var curious := since_short >= CURIOUS_AFTER
	if curious:
		eps = maxf(eps, EPS_CURIOUS)
	if randf() < eps:
		return randi() % 4
	var best := -1
	var best_v := -INF
	var best_visits := 1 << 30
	var order := [0, 1, 2, 3]
	order.shuffle()
	for a in order:
		var n: Vector2i = through(cell_of(s) + DIRS[a])
		var v: float = q[s * 4 + a]
		if curious and tried[s * 4 + a] == 0:
			v += CURIOUS_BONUS
		var seen := visits[idx(n)] if on_rug(n) else 1 << 29
		if v > best_v + 0.0001 or (absf(v - best_v) <= 0.0001 and seen < best_visits):
			best = a
			best_v = v
			best_visits = seen
	return best


func _take_step() -> void:
	step_to(_choose(idx(pup_cell)))


## The pup takes one step `a` (DIRS): a bump at the rug's edge or the big robot, a bonk on the blocks (it stays), the
## tunnel (out of the other end), the treat (a try won), a puddle (a splash ends the try).
func step_to(a: int) -> void:
	var s := idx(pup_cell)
	var n := pup_cell + DIRS[a]
	var r := STEP_COST
	var done := ""
	if not on_rug(n):
		n = pup_cell
	elif n in block_cells():
		n = pup_cell
		r = BONK
		bump_at = time
		pup_pos += Vector2(DIRS[a]) * 22.0   # a little bump that way, then it glides back
		Sfx.play("bonk")
	elif n in tunnel_cells():
		puff = [cell_pos(n), time]
		n = through(n)
		pup_pos = cell_pos(n)
		pup_pop = 0.0
		Sfx.play("plip", 0.8)
	if treat.state == "belt" and n == treat_cell():
		r = 1.0
		done = "treat"
	elif n in puddle_cells():
		r = -1.0
		done = "splash"
		Sfx.play("splash")
	_learn(s, a, r, idx(n), done != "")
	tried[s * 4 + a] += 1
	led[s * 4 + a] = idx(n)
	got[s * 4 + a] = r
	ended[s * 4 + a] = 1 if done != "" else 0
	trip.append([s, a, r, idx(n), done != ""])
	pup_cell = n
	visits[idx(n)] += 1
	path.append(n)
	steps += 1
	if done == "" and steps >= PLAY_MAX_STEPS:
		done = "tired"
	if done != "":
		_end_try(done)


## The try is over: it thinks back over its trip (so a treat teaches every step that led to it). A short way to the
## treat on the wish spot fills a dot.
func _end_try(result: String) -> void:
	for i in range(trip.size() - 1, -1, -1):
		var t: Array = trip[i]
		_learn(t[0], t[1], t[2], t[3], t[4])
	_think_back()
	tries += 1
	tries_here += 1
	last_result = result
	result_at = time
	var short := shortest()
	var good := result == "treat" and short > 0 and steps <= short + SLACK
	since_short = 0 if good else since_short + 1
	match result:
		"treat":
			robot.set_mood("happy", 0.8)
		"tired":
			robot.set_mood("yawn", 0.8)
	if good and treat_cell() == spot and play == "play":
		wish += 1
		goal_at = time
		Sfx.play("sparkle")
		if wish >= WISH_DOTS:
			_cheer()
	_new_try()


## As the game's, but while it is curious a way it never took counts as worth CURIOUS_BONUS, and that hope flows back
## through what it expects (so it heads for the nearest untried way, even one it can't reach in one random step).
func _learn(s: int, a: int, r: float, s2: int, done: bool) -> void:
	var target := r if done else r + GAMMA * _hope(s2)
	q[s * 4 + a] += ALPHA * (target - q[s * 4 + a])


func _hope(s: int) -> float:
	var v := best_value(s)
	if since_short >= CURIOUS_AFTER:
		for a in 4:
			if tried[s * 4 + a] == 0:
				v = maxf(v, q[s * 4 + a] + CURIOUS_BONUS)
	return v


func _forget_moves() -> void:
	tried.fill(0)
	led.fill(-1)
	got.fill(0.0)
	ended.fill(0)


## Thinks back over every way it remembers taking, so what it found spreads to every tile that leads there.
func _think_back() -> void:
	for sweep in THINK_SWEEPS:
		for i in led.size():
			if led[i] >= 0:
				_learn(i / 4, i % 4, got[i], led[i], ended[i] == 1)


## A pat on the pup: hearts, and a little reward for the step it just took (that tile starts to glow).
func pat() -> void:
	pat_at = time
	Sfx.play("happy", 1.3)
	if play == "play" and resting <= 0.0 and not trip.is_empty():
		var t: Array = trip[-1]
		if not t[4]:
			_learn(t[0], t[1], PAT, t[3], false)


## The treat dropped on the pup: it eats it (hearts), a big reward for getting here, and it goes home to try again.
## The treat itself pops back to its tile.
func feed() -> void:
	pat_at = time
	last_result = "treat"
	result_at = time
	Sfx.play("happy")
	robot.set_mood("happy", 0.8)
	if play != "play" or resting > 0.0 or trip.is_empty():
		return
	trip[-1][2] = 1.0
	trip[-1][4] = true
	for i in range(trip.size() - 1, -1, -1):
		var t: Array = trip[i]
		_learn(t[0], t[1], t[2], t[3], t[4])
	tries += 1
	_new_try()


## The world changed (kids moved something): the pup tries new things again.
func _changed() -> void:
	_forget_moves()
	tries_here = 0
	since_short = 0
	streak = 0


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	talk_lesson(TALK_KEY, _talk_thought())


## The wish came true: a new rug look, the next new toy (the first three times), and the next wish.
func _grow() -> void:
	grow += 1
	wish = 0
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	for t in touches.values():   # (anything held goes back down)
		var c: Card = t["card"]
		if c != null and is_instance_valid(c):
			_release(c)
			c.state = "rest" if c == ball else "belt"
		t["card"] = null
	if grow <= NEW_TOYS.size():
		_add_toy(NEW_TOYS[grow - 1])
	for i in q.size():
		q[i] *= WISH_KEEP
	_apply_wish(_make_wish(grow))
	_changed()
	_new_try()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names(), _talk_later())
	talk_goal(TALK_KEY)
	goal_at = time


func _add_toy(name: String) -> void:
	owned.append(name)
	match name:
		"tunnel":
			for k in 2:
				var p := _piece("tunnel", _paint_tunnel)
				p.scale = Vector2.ONE * 0.2
				tunnels.append(p)
			# Somewhere to start from (the wish puts them where it wants them next).
			var free: Array[Vector2i] = []
			for c in _rug_tiles():
				if c != start_cell and c != treat_cell() and c != spot and not c in puddle_cells() and not c in block_cells():
					free.append(c)
			free.shuffle()
			for k in 2:
				tunnels[k].slot = idx(free[k])
				tunnels[k].position = cell_pos(free[k])
		"ball":
			ball = _piece("ball", _paint_ball)
			ball.position = CENTRE + Vector2.from_angle(Players.seats[0]) * 425.0
			ball.target_pos = ball.position
			ball.scale = Vector2.ONE * 0.2
			ball.state = "rest"
			ball_vel = Vector2.ZERO


# ---------------------------------------------------------------- play

func _step(delta: float) -> void:
	_play_step(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading():
		_grow()


func _play_step(delta: float) -> void:
	for p in tile_pieces():
		if p.state == "belt" and p.slot >= 0 and not p.tweened:
			p.target_pos = cell_pos(cell_of(p.slot))
			p.target_rot = 0.0
	pup_pos = pup_pos.lerp(cell_pos(pup_cell), 1.0 - exp(-14.0 * delta))
	pup_pop = minf(1.0, pup_pop + delta / 0.3)
	robot.look_at_pos = pup_pos
	_step_ball(delta)
	if play != "play":
		return
	if resting > 0.0:
		resting -= delta
		return
	step_left -= delta
	while step_left <= 0.0 and resting <= 0.0 and play == "play":
		step_left += _step_time()
		_take_step()


## The ball rolls, slowing down, bouncing off the rim and off the pup (which nudges it when they meet).
func _step_ball(delta: float) -> void:
	if ball == null or ball.tweened:
		return
	if ball.state == "rest" and ball.position.distance_to(pup_pos) < BALL_R + 26.0 and pup_pos.distance_to(cell_pos(start_cell)) > 4.0:
		ball_vel = (ball.position - pup_pos).normalized() * 260.0
		ball.state = "roll"
		Sfx.play("boop", 1.2)
	if ball.state != "roll":
		return
	var pos := ball.position + ball_vel * delta
	var lim := RIM_IN - BALL_R - 8.0
	var off := pos - CENTRE
	if off.length() > lim:
		var nrm := off.normalized()
		pos = CENTRE + nrm * lim
		if ball_vel.dot(nrm) > 0.0:
			ball_vel = ball_vel.bounce(nrm) * 0.7
			Sfx.play("bonk", 1.2)
	if pos.distance_to(pup_pos) < BALL_R + 26.0 and ball_vel.dot(pup_pos - pos) > 0.0:
		ball_vel = ball_vel.bounce((pos - pup_pos).normalized()) * 0.8
		Sfx.play("boop", 1.2)
	ball_vel *= exp(-BALL_FRICTION * delta)
	ball.target_rot += (pos - ball.position).length() / BALL_R * signf(ball_vel.x + 0.01)
	ball.position = pos
	ball.target_pos = pos
	if ball_vel.length() < 14.0:
		ball_vel = Vector2.ZERO
		ball.state = "rest"


func _process(delta: float) -> void:
	super(delta)
	if _cloud == null:
		return
	var at := CENTRE + CLOUD_AT
	var under := absf(pup_pos.x - at.x) < 110.0 and absf(pup_pos.y - at.y) < 110.0
	for t in touches.values():
		var c: Card = t["card"]
		if c != null and is_instance_valid(c) and absf(c.position.x - at.x) < 120.0 and absf(c.position.y - at.y) < 120.0:
			under = true
	_cloud_a = move_toward(_cloud_a, CLOUD_FADE if under else 1.0, delta * 3.0)
	_cloud.queue_redraw()


# ---------------------------------------------------------------- touches

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if ball != null and not ball.tweened:
		out.append(ball)
	if play != "play":
		return out
	for p in tile_pieces():
		if p != null and not p.tweened:
			out.append(p)
	return out


func _held_state(c: Card) -> String:
	if c == ball:
		_ball_grab = [c.position, time]
	return "held"


func _flick_target(_p: Vector2, vel: Vector2) -> int:
	_flick = [vel, time]
	return -1


func _tap(p: Vector2) -> bool:
	if p.distance_to(pup_pos) <= 44.0:
		pat()
		return true
	return super(p)


func _play_tap(p: Vector2) -> bool:
	if p.distance_to(pup_pos) <= 44.0:
		pat()
		return true
	return false


## Can piece p go on tile c? Not off the rug, the cushion or a taken tile; an obstacle not on the wish spot or under the
## pup; and the pup must still have a way to the treat and to the wish spot.
func can_put(p: PieceScript, c: Vector2i) -> bool:
	if not on_rug(c) or c == start_cell:
		return false
	if p != treat and (c == spot or c == pup_cell):
		return false
	for o in tile_pieces():
		if o != p and o.slot >= 0 and cell_of(o.slot) == c:
			return false
	var was := p.slot
	p.slot = idx(c)
	var ok := steps_between(start_cell, treat_cell(), puddle_cells()) >= 0 \
		and steps_between(start_cell, spot, puddle_cells()) >= 0
	p.slot = was
	return ok


func _free_tile_near(at: Vector2, me: PieceScript) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d := INF
	for c in _rug_tiles():
		var d := cell_pos(c).distance_to(at)
		if d < best_d and can_put(me, c):
			best_d = d
			best = c
	return best


func _drop(c: Card, _b: int) -> void:
	var p := c as PieceScript
	if p == ball:
		_drop_ball(p)
		return
	var at := c.target_pos
	c.state = "belt"
	if p == treat and play == "play" and (at.distance_to(pup_pos) <= 50.0 or cell_at(at) == pup_cell):
		feed()   # (it pops back to its tile)
		return
	var tile := cell_at(at) if rug_gap(at) <= 0.0 else _free_tile_near(at, p)
	if tile == Vector2i(-1, -1) or idx(tile) == p.slot or not can_put(p, tile):
		return   # back to its tile
	p.slot = idx(tile)
	Sfx.play("drop")
	_changed()
	if p == treat and tile == spot:
		on_spot_once = true
		goal_at = time
		treat.squish(1.0)
		Sfx.play("sparkle", 1.2)
		robot.set_mood("happy", 0.6)


## The ball let go: a tap rolls it off gently, a flick throws it, a slow drop leaves it there.
func _drop_ball(p: PieceScript) -> void:
	var at := p.target_pos
	var off := at - CENTRE
	if off.length() > RIM_IN - BALL_R - 8.0:
		at = CENTRE + off.normalized() * (RIM_IN - BALL_R - 8.0)
	p.target_pos = at
	var tapped: bool = time - float(_ball_grab[1]) < TOY_TAP_SECONDS and at.distance_to(_ball_grab[0]) < TOY_TAP_MOVE
	var fv: Vector2 = _flick[0]
	if tapped:
		ball_vel = Vector2.from_angle(randf() * TAU) * 260.0
	elif time - float(_flick[1]) < 0.05 and fv.length() > 200.0:
		ball_vel = fv.limit_length(1100.0) * 0.8
	else:
		ball_vel = Vector2.ZERO
	_flick = [Vector2.ZERO, -9.0]
	p.state = "roll" if ball_vel != Vector2.ZERO else "rest"
	if p.state == "roll":
		Sfx.play("roll")


# ---------------------------------------------------------------- the little guide

func _has_progress() -> bool:
	return grow > 0 or tries > 0


func _hand_ready() -> bool:
	return play == "play"


func _guide_taught() -> bool:
	return on_spot_once or grow > 0


## Drag the treat onto the wish spot (as the space opens; later only after HINT_AFTER seconds with no progress).
func _tutorial_move() -> Dictionary:
	if play != "play" or _any_held() or treat.state != "belt" or treat_cell() == spot:
		return {}
	if _guide_taught() and time - goal_at < HINT_AFTER:
		return {}
	return {"from": treat.position, "to": cell_pos(spot), "card": treat}


# ---------------------------------------------------------------- looks

func _look() -> Dictionary:
	return PLAY_LOOKS[grow % PLAY_LOOKS.size()]


## New toys lying by the rim each time the rug grows (made once per look, never while drawing).
func _toy_items() -> Array:
	if not _toys.has(grow):
		var pool: Array = Things.SETS["toys"].duplicate()
		pool.shuffle()
		var out := []
		for i in TOY_ANGLES.size():
			out.append(Things.make(pool[i % pool.size()]))
		_toys[grow] = out
	return _toys[grow]


func _scenery_key() -> Array:
	return super() + [grow]


func _piece_key(p: PieceScript) -> String:
	match p.kind:
		"block":
			return "play trying block"
		"tunnel":
			return "play trying tunnel"
		"ball":
			return "play trying ball"
	return super(p)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if not _play_early:
		_play_early = true
		early_pics([["trying pup true", Vector2(40, 50), _paint_pup.bind(true)],
			["trying pup false", Vector2(40, 50), _paint_pup.bind(false)], ["trying heart", Vector2(8, 8), _paint_heart],
			["play trying block", Vector2(40, 40), func(): _block_pic(cv)],
			["play trying tunnel", Vector2(42, 42), func(): _tunnel_pic(cv)],
			["play trying ball", Vector2(26, 26), func(): _ball_pic(cv)],
			["play trying spot", Vector2(44, 44), _paint_spot.bind(false)],
			["play trying spot on", Vector2(44, 44), _paint_spot.bind(true)],
			["trying start 1.000", Vector2(44, 48), _paint_start.bind(1.0)]])
	make_early_pics()
	_draw_glow()
	stamp("trying start %.3f" % (cell / CELL), Vector2(44, 48), _paint_start.bind(cell / CELL), cell_pos(start_cell))
	var on := treat.state == "belt" and treat_cell() == spot
	stamp("play trying spot on" if on else "play trying spot", Vector2(44, 44), _paint_spot.bind(on), cell_pos(spot))
	_draw_tracks()
	if not puff.is_empty() and time - float(puff[1]) < 0.5:
		var k := (time - float(puff[1])) / 0.5
		cv.draw_arc(puff[0], 18.0 + 26.0 * k, 0, TAU, 28, Color(TUNNEL_COL, 0.8 * (1.0 - k)), 4.0)
	_draw_pup()
	draw_ripples()


## As the game's glow (one draw call), but the glow falls off steeply away from the treat (the pup thinks back over
## everything it tried, so every tile has some value), and the arrows show only the way it would go now from its
## cushion (the way it learned), not every tile's best way.
func _draw_glow() -> void:
	var key := "glow %.1f" % cell
	if not _shapes.has(key) or not _shapes.has("arrow 0"):
		_glow_was = []
		super()   # (makes the shapes; as the rug opens, with nothing learned yet, so it draws nothing)
		_glow_was = []
	var tc := treat_cell()
	if [q, tc, cell, start_cell] != _glow_was:
		_glow_was = [q.duplicate(), tc, cell, start_cell]
		_glow.clear()
		var tile: PackedVector2Array = _shapes[key]
		for c in _rug_tiles():
			var v := clampf(best_value(idx(c)), 0.0, 1.0)
			if v > 0.05:
				_glow.add(tile, Color(Robot.SUN, 0.6 * v * v * v), origin + Vector2(c) * cell)
		var at := start_cell
		var seen := {}
		for k in GRID * GRID:
			if at == tc or seen.has(at) or best_value(idx(at)) <= 0.02:
				break
			seen[at] = true
			var s := idx(at)
			var a := 0
			for j in range(1, 4):
				if q[s * 4 + j] > q[s * 4 + a]:
					a = j
			_glow.add(_shapes["arrow %d" % a], Color(ARROW, 0.85), cell_pos(at))
			var n: Vector2i = at + DIRS[a]
			if not on_rug(n) or n in block_cells():
				break
			at = through(n)
	_glow.draw(cv)


## The pup: pops out of the tunnel, bounces at a pat, glad (hearts) after a treat or a pat.
func _draw_pup() -> void:
	var p := pup_pos
	var since := time - result_at
	if last_result == "splash" and since < 0.8:
		for k in 2:
			cv.draw_arc(p, 20.0 + since * 60.0 + k * 14.0, 0, TAU, 32, Color(0.61, 0.79, 0.91, 0.8 * (1.0 - since / 0.8)), 4.0)
	var pat_since := time - pat_at
	var glad := (last_result == "treat" and since < 1.0) or pat_since < 1.0
	var s := 1.0
	if pup_pop < 1.0:
		s = lerpf(0.3, 1.0, smoothstep(0.0, 1.0, pup_pop))
	if pat_since < 0.4:
		s *= 1.0 + 0.12 * sin(pat_since / 0.4 * PI)
	Stamp.draw(cv, "trying pup %s" % glad, Vector2(40, 50), _stamp_paint.bind(_paint_pup.bind(glad)), p, 0.0,
		Color.WHITE, Vector2.ONE * s)
	if glad:
		var hs := minf(since if last_result == "treat" else 9.0, pat_since)
		for k in 3:
			stamp("trying heart", Vector2(8, 8), _paint_heart, p + Vector2(-20 + k * 20, -54 - hs * 30.0), 0.0,
				Color(1, 1, 1, clampf(1.0 - hs, 0.0, 1.0)))


## The wish spot on the rug: a dashed amber ring with a faint biscuit in it; with the treat on it, a soft gold glow.
func _paint_spot(on: bool) -> void:
	if on:
		cv.draw_circle(Vector2.ZERO, 42.0, Color(Robot.SUN, 0.35))
		cv.draw_arc(Vector2.ZERO, 40.0, 0, TAU, 40, Color(AMBER, 0.7), 3.0)
		return
	cv.draw_circle(Vector2.ZERO, 38.0, Color(AMBER, 0.13))
	cv.draw_circle(Vector2.ZERO, 22.0, Color(Color("e8b46a"), 0.3))
	for d in [Vector2(-7, -6), Vector2(6, -4), Vector2(-1, 7), Vector2(8, 7)]:
		cv.draw_circle(d, 3.0, Color(Color("8a5a3c"), 0.25))
	for k in 18:
		var t := k * TAU / 18.0
		cv.draw_arc(Vector2.ZERO, 38.0, t, t + TAU / 36.0, 4, Color(AMBER, 0.85), 3.5)


func _paint_block(ci: CanvasItem, _lift: float) -> void:
	var p := ci as PieceScript
	Stamp.draw(ci, _piece_key(p), Vector2(40, 40), _block_pic, Vector2.ZERO, 0.0, Color.WHITE, _squash(p))


## Toy blocks: two wooden cubes side by side and one on top (a little wall).
func _block_pic(ci: CanvasItem) -> void:
	Things._soft_poly(ci, _box_poly(Vector2(-34, 4), Vector2(34, 36)), 8.0, Color(0, 0, 0, 0.08))
	for b in [[Vector2(-33, -2), BLOCK_COLS[0]], [Vector2(1, -2), BLOCK_COLS[1]], [Vector2(-16, -34), BLOCK_COLS[2]]]:
		var o: Vector2 = b[0]
		var col: Color = b[1]
		Things._soft_poly(ci, _box_poly(o, o + Vector2(32, 32)), 6.0, col)
		Things._soft_poly(ci, _box_poly(o + Vector2(7, 7), o + Vector2(25, 25)), 4.0, col.lightened(0.25))
		ci.draw_circle(o + Vector2(16, 16), 4.0, col.darkened(0.12))


func _paint_tunnel(ci: CanvasItem, _lift: float) -> void:
	var p := ci as PieceScript
	Stamp.draw(ci, _piece_key(p), Vector2(42, 42), _tunnel_pic, Vector2.ZERO, 0.0, Color.WHITE, _squash(p))


## A play tunnel's end: a striped fabric ring round a dark hole.
func _tunnel_pic(ci: CanvasItem) -> void:
	ci.draw_circle(Vector2(0, 4), 39.0, Color(0, 0, 0, 0.08))
	ci.draw_circle(Vector2.ZERO, 38.0, TUNNEL_COL)
	for k in 8:
		var t := k * TAU / 8.0
		ci.draw_arc(Vector2.ZERO, 32.0, t, t + TAU / 16.0, 6, TUNNEL_COL.lightened(0.35), 9.0)
	ci.draw_circle(Vector2.ZERO, 24.0, Color("5a4a40"))
	ci.draw_circle(Vector2(0, 3), 19.0, Color("3f332d"))
	ci.draw_arc(Vector2.ZERO, 36.0, PI * 1.1, PI * 1.5, 10, Color(1, 1, 1, 0.4), 3.0)


func _paint_ball(ci: CanvasItem, _lift: float) -> void:
	var p := ci as PieceScript
	Stamp.draw(ci, _piece_key(p), Vector2(26, 26), _ball_pic, Vector2.ZERO, 0.0, Color.WHITE, _squash(p))


## A beach ball: three coloured slices and a shine.
func _ball_pic(ci: CanvasItem) -> void:
	ci.draw_circle(Vector2(0, 3), BALL_R + 1.0, Color(0, 0, 0, 0.08))
	ci.draw_circle(Vector2.ZERO, BALL_R, Color("fffaf2"))
	for k in 3:
		var a0 := k * TAU / 3.0
		var pts := PackedVector2Array([Vector2.ZERO])
		for j in 9:
			pts.append(Vector2.from_angle(a0 + j * (TAU / 6.0) / 8.0) * BALL_R)
		ci.draw_colored_polygon(pts, [Color("e27d8c"), Color("8fbfe0"), Color("f7d46b")][k])
	ci.draw_circle(Vector2.ZERO, 5.0, Color("fffaf2"))
	ci.draw_circle(Vector2(-8, -8), 4.0, Color(1, 1, 1, 0.6))


# ---------------------------------------------------------------- the wish cloud

func _draw_wish_cloud() -> void:
	var at := CENTRE + CLOUD_AT
	var paint := _stamp_paint.bind(_paint_wish.bind(wish_lay, mini(wish, WISH_DOTS)))
	if play == "play" and cloud_pop < 0.0:
		Stamp.draw(_cloud, _wish_key(wish), WISH_HALF, paint, at + Vector2(0, WishCloud.bob(time)), 0.0,
			Color(1, 1, 1, _cloud_a))
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():   # a wish came true: the cloud swells and fades
		Stamp.draw(_cloud, _wish_key(WISH_DOTS), WISH_HALF, paint, at, 0.0, Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])


## The robot's wish: the little rug with the treat in its spot (and this wish's puddles, blocks and tunnel), a "?",
## and a dot for each short way.
func _paint_wish(lay: Dictionary, w: int) -> void:
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, r: float): _paint_mini_rug(ci, lay, at, r), w, WISH_DOTS)


func _paint_mini_rug(ci: CanvasItem, lay: Dictionary, at: Vector2, r: float) -> void:
	if lay.is_empty():
		return
	var c := r * 0.27
	var o := at - Vector2.ONE * GRID * c / 2.0
	var mid := func(t: Vector2i) -> Vector2: return o + (Vector2(t) + Vector2(0.5, 0.5)) * c
	var tiles: Array = lay["tiles"]
	Things._soft_poly(ci, _box_poly(o - Vector2(3, 3), o + Vector2.ONE * GRID * c + Vector2(3, 3)), 3.0, AMBER)
	ci.draw_rect(Rect2(o, Vector2.ONE * GRID * c), tiles[0])
	for y in GRID:
		for x in GRID:
			if (x + y) % 2 == 1:
				ci.draw_rect(Rect2(o + Vector2(x, y) * c, Vector2(c, c)), tiles[1])
	ci.draw_circle(mid.call(MIDDLE), c * 0.5, Robot.PEACH)
	for p in lay["puddles"]:
		ci.draw_circle(mid.call(p), c * 0.55, Color("7fb0d6"))
	for p in lay["blocks"]:
		var m: Vector2 = mid.call(p)
		ci.draw_rect(Rect2(m - Vector2.ONE * c * 0.42, Vector2.ONE * c * 0.84), BLOCK_COLS[0])
	for p in lay["tunnel"]:
		ci.draw_circle(mid.call(p), c * 0.55, TUNNEL_COL)
		ci.draw_circle(mid.call(p), c * 0.3, Color("3f332d"))
	var st: Vector2 = mid.call(lay["start"])
	ci.draw_circle(st, c * 0.55, AMBER.lightened(0.45))
	ci.draw_arc(st, c * 0.45, 0, TAU, 12, AMBER, 1.5)
	var t: Vector2 = mid.call(lay["spot"])
	ci.draw_circle(t, c * 1.35, Color(Robot.SUN, 0.65))
	ci.draw_circle(t, c * 1.0, Color("e8b46a"))
	ci.draw_circle(t, c * 0.78, Color("efc685"))
	for chip in [Vector2(-1.8, -1.4), Vector2(1.9, -0.6), Vector2(-0.2, 2.0)]:
		ci.draw_circle(t + chip, 1.1, Color("8a5a3c"))


# ---------------------------------------------------------------- the robot's thought bubble (at a wish's lesson)

## As the game's, with the blocks and the tunnel too.
func _talk_thought() -> Callable:
	var way := learned_way()
	if way.size() < 2:
		return Callable()
	var data := {"way": Array(way), "start": start_cell, "treat": treat_cell(), "puddles": Array(puddle_cells()),
		"blocks": Array(block_cells()), "tunnel": Array(tunnel_cells()), "was": Vector2i(-1, -1), "tiles": _look()["tiles"]}
	var key := "trying thought %d" % data.hash()
	var paint := _paint_thought.bind(data)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, Vector2.ONE * THINK_R, paint, at, 0.0, Color.WHITE, Vector2.ONE * (r / THINK_R))


## The way it learned: from the cushion, always the way it expects the most from (through the tunnel too), to the
## treat; else its last try if that found the treat, else the shortest way.
func learned_way() -> Array[Vector2i]:
	var tc := treat_cell()
	var wet := puddle_cells()
	var walls := block_cells()
	var way: Array[Vector2i] = [start_cell]
	while way[-1] != tc and way.size() <= GRID * GRID:
		var s := idx(way[-1])
		var a := 0
		for k in range(1, 4):
			if q[s * 4 + k] > q[s * 4 + a]:
				a = k
		var n: Vector2i = way[-1] + DIRS[a]
		if not on_rug(n) or n in walls:
			break
		n = through(n)
		if n in way or n in wet:
			break
		way.append(n)
	if way[-1] == tc:
		return way
	if last_result == "treat" and not path.is_empty() and path[-1] == tc:
		return path.duplicate()
	return way_between(start_cell, tc, wet)


func _paint_thought(ci: CanvasItem, d: Dictionary) -> void:
	var c := THINK_CELL
	var o := -Vector2.ONE * GRID * c / 2.0
	var at := func(t: Vector2i) -> Vector2: return o + (Vector2(t) + Vector2(0.5, 0.5)) * c
	Things._soft_poly(ci, _box_poly(o - Vector2(4, 4), -o + Vector2(4, 4)), 4.0, AMBER)
	ci.draw_rect(Rect2(o, Vector2.ONE * GRID * c), d["tiles"][0])
	for y in GRID:
		for x in GRID:
			if (x + y) % 2 == 1:
				ci.draw_rect(Rect2(o + Vector2(x, y) * c, Vector2(c, c)), d["tiles"][1])
	ci.draw_circle(at.call(MIDDLE), c * 0.45, Robot.PEACH)
	for p in d["puddles"]:
		ci.draw_circle(at.call(p), c * 0.46, Color("9cc9e8"))
		ci.draw_circle(at.call(p) + Vector2(-2, -2), c * 0.15, Color(1, 1, 1, 0.55))
	for p in d["blocks"]:
		var m: Vector2 = at.call(p)
		ci.draw_rect(Rect2(m - Vector2.ONE * c * 0.4, Vector2.ONE * c * 0.8), BLOCK_COLS[1])
	for p in d["tunnel"]:
		ci.draw_circle(at.call(p), c * 0.5, TUNNEL_COL)
		ci.draw_circle(at.call(p), c * 0.28, Color("3f332d"))
	ci.draw_circle(at.call(d["start"]), c * 0.5, AMBER.lightened(0.55))
	ci.draw_arc(at.call(d["start"]), c * 0.42, 0, TAU, 16, AMBER, 2.5)
	ci.draw_circle(at.call(d["start"]), 2.5, AMBER)
	var way: Array = d["way"]
	for i in way.size() - 1:
		var w0: Vector2i = way[i]
		var w1: Vector2i = way[i + 1]
		if absi(w0.x - w1.x) + absi(w0.y - w1.y) != 1:
			continue   # (through the tunnel: no arrow across the rug)
		var a: Vector2 = at.call(w0)
		var b: Vector2 = at.call(w1)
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
