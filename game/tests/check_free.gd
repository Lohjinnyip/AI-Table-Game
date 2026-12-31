extends SceneTree
## Check: game 15, the Toy room sand tray (move things, the robot's live loops, teaching reactions; drawing in the
## sand, the tray's tools, buried things, the car and the ball), with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_free.gd
## Exits with code 1 if a check fails. Seeded, so a failure can be run again the same way.

const Free := preload("res://scripts/game_free.gd")

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(i: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = level.to_global(pos)
	e.pressed = pressed
	level._input(e)


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = level.to_global(pos)
	level._input(e)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 2000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Carries from `from` to `to` with finger 1 and lets go.
func carry(from: Vector2, to: Vector2) -> void:
	touch(1, from, true)
	await frames(2)
	drag(1, from.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await frames(3)


func move(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 6.0, 300)
	await carry(c.position, to)
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 3.0, 300)


func in_one_group(a: Card, b: Card) -> bool:
	for g in level.live_groups():
		if a in g and b in g:
			return true
	return false


func set_of(c: Card) -> String:
	return Things.KINDS[c.item["kind"]]["set"]


## A finger (index 2) drawn along `pts`, a few px a frame.
func stroke(pts: Array, idx := 2) -> void:
	touch(idx, pts[0], true)
	await frames(1)
	for k in range(1, pts.size()):
		var a: Vector2 = pts[k - 1]
		var b: Vector2 = pts[k]
		var n := maxi(1, int(a.distance_to(b) / 10.0))
		for s in n:
			drag(idx, a.lerp(b, (s + 1.0) / n))
			await frames(1)
	touch(idx, pts[-1], false)
	await frames(2)


## A straight stretch of open sand `length` px long (flat, nothing on it or near it), as [start, end].
func open_spot(length: float, room := 75.0) -> Array:
	var C: Vector2 = BeltLevel.CENTRE
	for guard in 4000:
		var a := randf() * TAU
		var r := randf_range(Free.CUSHION_R + 50.0, Free.SAND_R - 45.0)
		var p0: Vector2 = C + Vector2.from_angle(a) * r
		var dir := Vector2.from_angle(a).orthogonal()
		var p1 := p0 + dir * length
		var ok := true
		for k in 6:
			var q := p0.lerp(p1, k / 5.0)
			if not Free.on_sand(q, 40.0):
				ok = false
				break
			for n in level.get_children():
				if n is Card and n.visible and n.target_pos.distance_to(q) < room:
					ok = false
			for b in level.buried:
				if b.target_pos.distance_to(q) < room:
					ok = false
			for cs in level.castles:
				if (cs["pos"] as Vector2).distance_to(q) < room:
					ok = false
			for o in [Vector2.ZERO, dir.orthogonal() * 40.0, -dir.orthogonal() * 40.0]:
				if level.height_at(q + o) != Free.BASE:
					ok = false
			if not ok:
				break
		if ok:
			return [p0, p1]
	# none (the sand is too busy): fail and stop, rather than stopping on a script error that never quits
	check(false, "open sand %.0f px long to try things on" % length)
	print("game 15 checks: %d failed" % failed)
	quit(1)
	return [C, C + Vector2(length, 0)]


## Carries a tray tool or toy from `from` to `to` with finger 1, a few px a frame, and lets go.
func carry_slow(from: Vector2, to: Vector2) -> void:
	await stroke([from, to], 1)


## Whether any card that shows lies within `r` of p.
func near_card(p: Vector2, r: float) -> bool:
	for n in level.get_children():
		if n is Card and n.visible and n.target_pos.distance_to(p) < r:
			return true
	return false


## Takes the watering can from kid 0's tray with finger 1 and holds it so its water lands on `to` for `n` frames.
func pour_at(to: Vector2, n: int) -> void:
	var slot: Vector2 = level.slot_pos(0, Free.SLOTS.find("can"))
	touch(1, slot, true)
	await frames(2)
	var can: Card = level.touches[1]["card"]
	# Where the finger goes so the water lands on `to`. A held card turns to face the nearest edge wherever it is, so
	# moving the finger turns the spout too: aiming once (then correcting) could leave it several px off near the
	# middle, on flat sand that soaks the water up instead of a hole beside it (seen when a busy PC moved the spots).
	var f: Vector2 = to
	for k in 8:
		f = to - Free.POUR_AT.rotated(level.facing(f))
	for k in 6:
		drag(1, slot.lerp(f, (k + 1) / 6.0))
		await frames(1)
	await wait_until(func(): return level.pour_spot(can).distance_to(to) < 1.5, 200)   # (moved and turned)
	await frames(n)
	last_pour = level.pour_spot(can)
	touch(1, f, false)
	await frames(3)


var last_pour := Vector2.ZERO


func heard(sound: String) -> bool:
	return Sfx.recent.has(sound)


## Rubs back and forth over p with finger 2.
func rub(p: Vector2) -> void:
	var pts := []
	for k in 8:
		pts.append(p + Vector2(-28 if k % 2 == 0 else 28, -18 + k * 5))
	await stroke(pts)


func _initialize() -> void:
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 15)   # SEED=n tries another run
	Engine.time_scale = 4.0
	level = Free.new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(30)
	var C: Vector2 = BeltLevel.CENTRE

	# The floor: sixteen things from four games, two kinds each, two of each kind, apart and clear of the stones.
	var kinds := {}
	var sets := {}
	for c in level.things:
		kinds[c.item["kind"]] = kinds.get(c.item["kind"], 0) + 1
		sets[set_of(c)] = true
	check(level.things.size() == 16 and sets.size() == 4 and kinds.size() == 8 and kinds.values().all(func(n): return n == 2),
		"sixteen things: four games, two kinds each, two of each")
	var apart := true
	for c in level.things:
		var r: float = c.target_pos.distance_to(C)
		apart = apart and r >= level.FIELD_IN - 1.0 and r <= level.FIELD_OUT + 1.0
		for d in level.things:
			if c != d and c.target_pos.distance_to(d.target_pos) < level.THING_GAP - 1.0:
				apart = false
	var far: float = level.FIELD_OUT + Card.SIZE * level.THING_SCALE / 2.0
	var near: float = level.FIELD_IN - Card.SIZE * level.THING_SCALE / 2.0
	check(apart and far < HomeButton.SPOT_R - HomeButton.R and near > level.STONE_R + level.STONE_SIZE,
		"things lie apart, clear of the house buttons and the stones")

	# Live loops: two of a kind put together get a loop; pulled apart, it goes.
	var a: Card = level.things[0]
	var twin: Card = level.things.filter(func(c): return c != a and c.item["kind"] == a.item["kind"])[0]
	var spot: Vector2 = C + Vector2(0, -320)
	for c in level.things:   # clear the spot first
		if c != a and c != twin and c.target_pos.distance_to(spot) < 260.0:
			await move(c, C + (c.target_pos - C).rotated(PI))
	await move(a, spot + Vector2(-50, 0))
	await move(twin, spot + Vector2(50, 0))
	check(await wait_until(func(): return in_one_group(a, twin), 120), "two alike things put together: the robot loops them")
	check(await wait_until(func(): return level.loops_shown.values().any(func(l): return l["alpha"] > 0.9), 200),
		"the loop shows (eases in)")
	await move(twin, C + Vector2(0, 320))
	check(await wait_until(func(): return not in_one_group(a, twin), 120), "pulled apart: no loop")
	check(await wait_until(func(): return level.loops_shown.values().all(func(l): return not l["alive"]) \
		or not level.live_groups().any(func(g): return a in g), 200), "its loop fades away")
	# Together but not alike (another game's thing): no loop.
	var other: Card = level.things.filter(func(c): return set_of(c) != set_of(a))[0]
	await move(other, spot + Vector2(50, 0))
	await frames(40)
	check(not in_one_group(a, other) and Free.unlike(a.item, other.item) >= level.ALIKE,
		"together but not alike (another game): no loop")

	# Teaching a reaction: drag the dance stone onto a thing.
	var dance_stone: int = level.REACTIONS.find("dance")
	var before_stones: int = level.get_children().filter(func(n): return n is Card).size()
	await carry(level.stone_pos(dance_stone), a.position)
	check(a.reaction == "dance" and a.taught, "the dance stone dropped on a thing: it dances")
	check(level.guess_for(twin) == "dance", "the robot guesses: the thing just like it dances too")
	var unlike_ones: Array = level.things.filter(func(c): return not c.taught and Free.unlike(c.item, a.item) >= level.SPREAD_MAX)
	check(not unlike_ones.is_empty() and unlike_ones.all(func(c): return level.guess_for(c) == ""),
		"things that look like nothing taught get no reaction")
	check(twin.reaction == "" and await wait_until(func(): return twin.reaction == "dance", 200),
		"the guesses come one by one, not all at once")
	check(await wait_until(func(): return level.get_children().filter(func(n): return n is Card).size() == before_stones, 120),
		"the carried stone goes; the stones round the robot stay")
	# Teach the twin something else: the robot changes its mind about the rest.
	await carry(level.stone_pos(level.REACTIONS.find("nap")), twin.position)
	check(twin.reaction == "nap" and twin.taught and a.reaction == "dance", "teach the twin to nap: it naps, the first still dances")
	# A stone dropped on the empty floor does nothing.
	var reactions_before: Array = level.things.map(func(c): return level.guess_for(c))
	var empty: Vector2 = C + Vector2(0, 230)
	for k in 36:   # a spot on the sand with no thing on it
		var q: Vector2 = C + Vector2(0, 240).rotated(k * TAU / 36.0)
		if level.thing_at(q) == null and not near_card(q, 80.0):
			empty = q
			break
	await carry(level.stone_pos(level.REACTIONS.find("spin")), empty)
	await frames(5)
	check(level.things.map(func(c): return level.guess_for(c)) == reactions_before, "a stone dropped on nothing changes nothing")

	# Calm motion: dancing sways a little, slowly; nothing jumps.
	await wait_until(func(): return not a.is_squishing(), 100)
	var lo := INF
	var hi := -INF
	var fastest := 0.0
	var last: float = a.rotation
	var base: float = level.facing(a.target_pos)
	for f in 120:
		await process_frame
		var d := wrapf(a.rotation - base, -PI, PI)
		lo = minf(lo, d)
		hi = maxf(hi, d)
		fastest = maxf(fastest, absf(wrapf(a.rotation - last, -PI, PI)))
		last = a.rotation
	check(hi - lo > 0.1 and hi - lo < 0.45, "dancing sways a little (%.2f rad)" % (hi - lo))
	check(fastest < 0.1, "and slowly (at most %.3f rad a frame at 4x speed)" % fastest)

	# ---- The sand tray (the user, 28 Dec 2026: ideas A to D).
	# C. Things buried when the level opened: each under a small bump.
	var bumps := true
	for b in level.buried:
		bumps = bumps and level.height_at(b.target_pos) > Free.BASE and not b.visible
	check(level.buried.size() == Free.buried_each() and bumps,
		"%d things start buried, each under a small bump" % Free.buried_each())
	var n_things: int = level.things.size()
	var treasure: Card = null
	for b in level.buried:
		if treasure == null and not near_card(b.target_pos, 85.0):
			treasure = b
	check(treasure != null, "a buried thing with room round it")
	await rub(treasure.position + Vector2(5, 0))
	check(await wait_until(func(): return treasure in level.things, 120) and level.things.size() == n_things + 1
		and treasure.visible, "rubbing over a bump digs up a buried thing, which joins the rest")
	# A. A finger on open sand draws a groove with a ridge beside it, and picks nothing up.
	var cards_before: int = level.get_children().filter(func(n): return n is Card).size()
	var sp: Array = open_spot(140.0)
	check(not sp.is_empty(), "there is open sand to draw on")
	var mid: Vector2 = (sp[0] as Vector2).lerp(sp[1], 0.5)
	var across: Vector2 = ((sp[1] as Vector2) - sp[0]).normalized().orthogonal()
	# The sand is shaded live while it changes and shown from a picture once it is still (table speed, 31 Dec 2026).
	await wait_until(func(): return level._sand.material == null, Free.SAND_STILL + 120)
	var still_pic: bool = level._sand.material == null and level._sand.texture == level._sand_vp.get_texture()
	await stroke([sp[0], sp[1]])
	var live_now: bool = level._sand.material != null and level._sand.texture == level._tex
	await frames(Free.SAND_STILL + 5)
	check(still_pic and live_now and level._sand.material == null,
		"the sand shows its picture when still, is shaded live while a finger changes it, then its picture again")
	check(level.height_at(mid) <= Free.GROOVE_H and level.height_at(mid + across * 20.0) > Free.BASE
		and level.height_at(mid - across * 20.0) > Free.BASE,
		"a finger on open sand draws a groove (%d) with a ridge each side (%d, %d)" % [level.height_at(mid),
		level.height_at(mid + across * 20.0), level.height_at(mid - across * 20.0)])
	check(level.things.all(func(c): return not c.lifted), "drawing picks nothing up")
	await frames(2)
	check(not level._sand_dirty and level._img.get_data() == level.hm, "the sand's picture follows the heights (sent once a frame)")
	var groove_h: int = level.height_at(mid)
	# B. The smoother, dragged over it, brings it flat again.
	await stroke([level.slot_pos(0, 3), sp[0], sp[1], sp[0], sp[1]], 1)
	check(absi(level.height_at(mid) - Free.BASE) < absi(groove_h - Free.BASE) / 3
		and absi(level.height_at(mid + across * 23.0) - Free.BASE) < 12,
		"the smoother drags the groove and its ridges flat again (%d)" % level.height_at(mid))
	await frames(10)
	check(level.get_children().filter(func(n): return n is Card).size() == cards_before,
		"a carried tool goes when let go; the one in the tray stays")
	# The rake draws three thin lines.
	touch(1, level.slot_pos(0, 1), true)
	await frames(2)
	check(level.touches[1]["card"] is Free.ToolCard and level.touches[1]["card"].kind == "rake",
		"a finger on the tray's rake takes a rake")
	touch(1, level.slot_pos(0, 1), false)
	await frames(3)
	sp = open_spot(120.0)
	mid = (sp[0] as Vector2).lerp(sp[1], 0.5)
	across = ((sp[1] as Vector2) - sp[0]).normalized().orthogonal()
	await stroke([level.slot_pos(0, 1), sp[0], sp[1]], 1)
	var teeth := 0
	for o in Free.RAKE_TEETH:   # (a tooth is thinner than a cell: the deepest of three probes across it)
		if [-2.5, 0.0, 2.5].map(func(k): return level.height_at(mid + across * (o + k))).min() < Free.BASE - 10:
			teeth += 1
	check(teeth == 3 and level.height_at(mid + across * 6.5) > level.height_at(mid),
		"the rake draws three thin lines (%d: %s)" % [teeth, str(Free.RAKE_TEETH.map(func(o): return level.height_at(mid + across * o)))])
	# The spade: a hole with a heap beside it.
	sp = open_spot(60.0, 95.0)
	var hole: Vector2 = sp[0]
	await stroke([level.slot_pos(0, 2), hole], 1)
	var heap: Vector2 = hole + (hole - C).normalized().orthogonal() * 46.0
	check(level.height_at(hole) < Free.HOLE_H and level.height_at(heap) > Free.BASE + 40,
		"the spade digs a hole (%d) with a heap beside it (%d)" % [level.height_at(hole), level.height_at(heap)])
	# C. A thing dropped in the hole is buried; rubbing the sand there digs it up again.
	var hidden: Card = level.things.filter(func(c): return set_of(c) != set_of(a))[-1]
	var on_top: int = level.things.size()   # (tools carried from the tray may have dug things up on the way)
	await move(hidden, hole)
	await frames(40)
	check(hidden in level.buried and not hidden in level.things and not hidden.visible,
		"a thing dropped into the hole is buried")
	check(level._grabbable().find(hidden) < 0, "a buried thing can't be picked up")
	await rub(hidden.position)
	check(await wait_until(func(): return hidden in level.things, 120) and level.things.size() == on_top
		and hidden.visible, "rubbing the sand over it digs it up")
	# B. The bucket builds a castle, which gets a flag; a finger through it knocks it into a heap.
	sp = open_spot(60.0, 90.0)
	var at: Vector2 = sp[0]
	var castles_before: int = level.castles.size()
	await stroke([level.slot_pos(0, 0), at], 1)
	check(level.castles.size() == castles_before + 1 and (level.castles[-1]["pos"] as Vector2).distance_to(at) < 2.0,
		"the bucket dropped on the sand builds a castle there")
	check(await wait_until(func(): return level.castles[-1]["flag"] >= 0, 120), "the castle soon gets a flag")
	await stroke([at + Vector2(-40, 0), at + Vector2(40, 0)])
	check(level.castles.size() == castles_before and level.height_at(at + Vector2(0, 19)) > Free.BASE + 10,
		"a finger through the castle knocks it into a heap")
	# D. A car put in a groove drives along it, calmly, turning round at the end; on flat sand it rests.
	sp = open_spot(180.0, 65.0)
	await stroke([sp[0], sp[1]])
	var car: Card = level.toys.filter(func(t): return t.kind == "car" and not t.out)[0]
	await stroke([car.position, (sp[0] as Vector2).lerp(sp[1], 0.5)], 1)
	var start: Vector2 = car.target_pos
	var went := 0.0   # (averaged over the frames: one frame's step over the next frame's time would be noisy)
	var took := 0.0
	var was: Vector2 = car.target_pos
	var in_groove := true
	for f in 40:
		await process_frame
		went += car.target_pos.distance_to(was)
		took += root.get_process_delta_time()
		was = car.target_pos
		in_groove = in_groove and level.height_at(car.target_pos) <= Free.GROOVE_H + 6
	check(car.out and car.target_pos.distance_to(start) > 40.0 and in_groove,
		"a car put in a groove drives along it (%.0f px)" % car.target_pos.distance_to(start))
	var car_fast := went / maxf(took, 0.001)
	check(car_fast <= Free.CAR_SPEED * 1.1, "calmly (%.0f px a second)" % car_fast)
	var lo_d := INF
	var stayed := true
	for f in 400:
		await process_frame
		lo_d = minf(lo_d, minf(car.target_pos.distance_to(sp[0]), car.target_pos.distance_to(sp[1])))
		stayed = stayed and level.height_at(car.target_pos) <= Free.GROOVE_H + 6
	check(stayed and lo_d < 40.0,
		"it reaches the groove's end, turns round and stays in the groove (%s, %.0f px from an end)" % [stayed, lo_d])
	sp = open_spot(40.0, 90.0)
	await move(car, sp[0])
	var rest: Vector2 = car.target_pos
	await frames(60)
	check(car.target_pos.distance_to(rest) < 1.0, "a car on flat sand rests")
	# The ball rolls down a heap, slows down and stops, staying on the sand.
	sp = open_spot(60.0, 100.0)
	await stroke([level.slot_pos(0, 2), sp[0]], 1)
	var top: Vector2 = (sp[0] as Vector2) + ((sp[0] as Vector2) - C).normalized().orthogonal() * 46.0
	var ball: Card = level.toys.filter(func(t): return t.kind == "ball" and not t.out)[0]
	await stroke([ball.position, top + Vector2(9, 9)], 1)
	var from_top: float = ball.target_pos.distance_to(top)
	await frames(20)
	check(ball.out and ball.target_pos.distance_to(top) > from_top + 5.0, "a ball put on the side of a heap rolls down it")
	check(await wait_until(func(): return ball.vel == Vector2.ZERO, 900) and Free.on_sand(ball.target_pos, Free.BALL_R),
		"it slows down and stops, on the sand")
	# Let go over the boards, a toy goes back to its tray.
	await move(ball, level.slot_pos(0, Free.SLOTS.find("ball")) + Vector2(0, -4))
	check(not ball.out and await wait_until(func(): return ball.position.distance_to(level.slot_pos(0, Free.SLOTS.find("ball"))) < 3.0, 200),
		"a toy let go over the boards goes back to its tray")

	# E. Water: the tray's watering can wets the sand where it pours; on flat sand it soaks in.
	check(level.tool_at(level.slot_pos(0, Free.SLOTS.find("can"))) == Free.SLOTS.find("can"), "every tray holds a watering can")
	sp = open_spot(10.0, 110.0)
	var wet_spot: Vector2 = sp[0]
	Sfx.recent.clear()
	await pour_at(wet_spot, 40)
	check(level.wet_at(wet_spot) > 150 and level.water_at(wet_spot) == 0
		and level._pool_of[level.cell_at(wet_spot)] == 0,
		"the can pours: flat sand goes wet (%d), the water soaks in" % level.wet_at(wet_spot))
	check(heard("pour"), "pouring sounds like pouring")
	await frames(2)
	check(not level._water_dirty and level._wimg.get_data() == level.ww, "the water's picture follows (sent once a frame)")
	# Poured beside a spade hole, the water runs down into it and fills it slowly.
	sp = open_spot(10.0, 85.0)
	var pit: Vector2 = sp[0]
	await stroke([level.slot_pos(0, 2), pit], 1)
	var side: Vector2 = -(pit - C).normalized().orthogonal()   # (the heap is on the other side)
	for k in 8:   # a side where the sand round the hole is flat (not an earlier groove, which the water would take)
		var dk := Vector2.from_angle(k * TAU / 8.0)
		var flat := true
		for r in [24.0, 30.0, 36.0, 42.0]:
			for o in [-8.0, 0.0, 8.0]:
				if level.height_at(pit + dk * r + dk.orthogonal() * o) != Free.BASE:
					flat = false
		if flat:
			side = dk
			break
	Sfx.recent.clear()
	await pour_at(pit + side * 26.0, 20)
	check(level.pools.size() > 0 and await wait_until(func(): return level.water_at(pit) > 0, 60),
		"water poured beside a hole runs down into it%s" % ("" if level.water_at(pit) > 0 else
		" (pools %d, hole %d deep, poured %.0f px from the target, wet there %d)" % [level.pools.size(),
		level.height_at(pit), last_pour.distance_to(pit + side * 26.0), level.wet_at(pit + side * 26.0)]))
	check(heard("plip"), "a plip as it reaches the water")
	var low: int = level.water_at(pit)
	await pour_at(pit + side * 26.0, 80)
	await frames(10)
	check(level.water_at(pit) > low + 20, "more water: the pool fills up (%d, then %d)%s" % [low, level.water_at(pit),
		"" if level.water_at(pit) > low + 20 else " pools %s, poured %.0f px off, hole %d" % [str(level.pools.map(func(pl):
		return [int((pl["centre"] as Vector2).distance_to(pit)), snappedf(pl["level"], 0.1), int(pl["vol"]), pl["cells"].size(), pl["filled"]])),
		last_pour.distance_to(pit + side * 26.0), level.height_at(pit)]])
	check(level.wet_at(pit + side * 26.0) > 150, "the sand it ran over is wet")
	# A castle from wet sand is a wet one.
	Sfx.recent.clear()
	await stroke([level.slot_pos(0, 0), wet_spot], 1)
	check(not level.castles.is_empty() and level.castles[-1]["wet"], "a castle from wet sand is a wet one (taller, darker)")
	check(heard("pat"), "the bucket goes pat-pat")
	# A ball put in the pool wades in with a splash.
	Sfx.recent.clear()
	await move(ball, pit)
	await wait_until(func(): return ball.wading, 120)   # (let go at the shallow edge, it rolls in)
	check(ball.out and ball.wading and heard("splash"), "a ball put in the water splashes (and slows down in it)%s" % (
		"" if ball.out and ball.wading else " (out %s, wading %s, water %d, %.0f px from the hole)" % [ball.out,
		ball.wading, level.water_at(ball.target_pos), ball.target_pos.distance_to(pit)]))
	await move(ball, level.slot_pos(0, Free.SLOTS.find("ball")) + Vector2(0, -4))
	# The water soaks away (here at once), leaving wet sand.
	for pl in level.pools:
		pl["vol"] = 0.0
		pl["paint_in"] = 0.0
	check(await wait_until(func(): return level.pools.is_empty() and level.water_at(pit) == 0, 300)
		and level.wet_at(pit) > 150, "a pool soaks away, the sand stays wet")
	# Sounds for the sand: every one is made, and a finger on dry sand scratches.
	var names := ["sand", "squish", "rake", "smooth", "dig", "pat", "flag", "crumble", "bury", "pour", "plip", "splash",
		"putt", "honk", "bonk", "roll", "sparkle", "tink"]
	check(names.all(func(n): return Sfx._made.has(n)), "every sand tray sound is made")
	sp = open_spot(50.0, 50.0)
	Sfx.recent.clear()
	await stroke([sp[0], sp[1]])
	check(heard("sand"), "a finger in dry sand scratches")
	Sfx.recent.clear()
	sp = open_spot(10.0, 60.0)
	await stroke([level.slot_pos(0, 2), sp[0]], 1)
	check(heard("dig"), "the spade crunches")

	# A sandbox: nothing to finish.
	await frames(300)
	check(level.stage == "play" and not finished[0], "nothing to finish: it keeps playing")

	# Every run puts other things out.
	var first_sets: Array = level.sets.duplicate()
	var differs := false
	for i in 4:
		level.restart()
		await frames(3)
		if level.sets != first_sets:
			differs = true
	check(differs, "a replay puts out other things")
	check(level.things.all(func(c): return c.reaction == "") and not level.played, "restart: a fresh floor")
	print("game 15 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
