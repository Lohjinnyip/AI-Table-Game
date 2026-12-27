extends SceneTree
## Check: world 2, levels 1–3 (the fruit shop) with 1 to 4 players (docs/PLAYERS-PLAN.md). One customer spot in front
## of each seat (1 player: left and right, as always), drawn upright for that seat; everything clear of everything;
## each kid serves the customer in front of them; level 2's helpers each serve their own spots and the one that saw
## more still wins the race; level 3 still plays both rounds. Run from the game folder:
##   godot --headless --path . --script res://tests/check_shop_players.gd
## Exits with code 1 if a check fails.

const SHOP := "res://scripts/level_shop.gd"
const MORE := "res://scripts/level_shop_more.gd"
const RULE := "res://scripts/level_shop_rule.gd"

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(i: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = pos
	e.pressed = pressed
	level._input(e)


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = pos
	level._input(e)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Kid at seat `b` (finger b + 1) hands `card` to the customer in front of them.
func hand(card, b: int) -> void:
	var to: Vector2 = level.spot_pos(b)
	touch(b + 1, card.position, true)
	drag(b + 1, card.position.lerp(to, 0.5))
	drag(b + 1, to)
	touch(b + 1, to, false)
	await frames(30)


## Each kid serves the customer at their own spot what they want, until `until` is true. Returns served per spot.
func serve_until(until: Callable, teach_only := false) -> Array:
	var served_at := []
	for b in level.spot_n:
		served_at.append(0)
	var guard := 0
	var turn := 0
	while not until.call() and guard < 120:
		guard += 1
		var served := false
		for k in level.spot_n:
			var b: int = (k + turn) % level.spot_n   # the kids take turns round the table
			if not level.is_waiting(b) or (teach_only and level.phase != level.Phase.TEACH):
				continue
			for c in level.belt:
				if c.state == "belt" and not c.tweened and level.wants(c.item, level.customers[b]["want"]):
					await hand(c, b)
					served_at[b] += 1
					served = true
					turn = b + 1
					break
			if served:
				break
		if not served:
			await frames(10)
	return served_at


func make(path: String, n: int) -> Node2D:
	Players.setup(n, PI / 2.0)
	var l: Node2D = load(path).new()
	l.fixed = true
	level = l
	root.add_child(l)
	return l


func drop_level() -> void:
	level.queue_free()
	await frames(3)


## Everything a seat's customer spot takes up, and what must stay clear of it.
func layout_clashes(n: int) -> Array:
	var out := []
	var spots := []   # [centre, radius, name]
	for b in level.spot_n:
		var sp: Vector2 = level.spot_pos(b)
		spots.append([sp, level.CUST_R + 8.0, "customer %d" % b])   # (it stands in the counter's opening)
		spots.append([sp, 80.0, "door %d" % b])   # its doormat
		spots.append([sp + level.bubble_out(b).rotated(level.spot_rot[b]), level.BUBBLE_R, "bubble %d" % b])
	for k in level.robots.size():
		var r: Robot = level.robots[k]
		if r.position.distance_to(level.CENTRE) < 1.0:
			spots.append([r.position, level.COUNTER_R + 14.0, "counter %d" % k])
		else:
			spots.append([r.position, 108.0, "mat %d" % k])
		# Its memory: up to 4 pictures a side (level 2 wants 4 of each), turning with the robot.
		for label in [true, false]:
			for rank in 4:
				spots.append([r.transform * r._slot_pos(label, rank, 4), 26.0, "memory %d" % k])
	for k in level.crate_angles.size():
		spots.append([level.CENTRE + Vector2.from_angle(level.crate_angles[k]) * level.CRATE_R, 46.0, "crate %d" % k])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([HomeButton.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R, "house"])
	for i in spots.size():
		var si: String = spots[i][2]
		var pi: Vector2 = spots[i][0]
		var ri: float = spots[i][1]
		if not si.begins_with("house") and not si.begins_with("crate"):
			if pi.distance_to(level.CENTRE) + ri > level.BELT_R - level.BELT_BAND - 4.0:
				out.append(si + " reaches the shelf")
		for j in range(i + 1, spots.size()):
			var sj: String = spots[j][2]
			# A customer and its own bubble are meant to touch (the tail joins them); a robot's memory sits round it,
			# over its own mat or inside the counter.
			# A doormat is under its customer and bubble, and the counter's opening reaches it.
			if (si.begins_with("door") or sj.begins_with("door")) and (si.begins_with("customer") or sj.begins_with("customer")
					or si.begins_with("bubble") or sj.begins_with("bubble") or si.begins_with("counter") or sj.begins_with("counter")):
				if si.get_slice(" ", 1) == sj.get_slice(" ", 1) or si.begins_with("counter") or sj.begins_with("counter"):
					continue
			if si.get_slice(" ", 1) == sj.get_slice(" ", 1) and ((si.begins_with("customer") and sj.begins_with("bubble"))
					or (si.begins_with("memory") and sj.begins_with("memory"))
					or (si.begins_with("counter") and sj.begins_with("memory"))
					or (si.begins_with("mat") and sj.begins_with("memory"))):
				continue
			if pi.distance_to(spots[j][0]) < ri + spots[j][1]:
				out.append(si + " / " + sj)
	return out


func check_layout(path: String, n: int, what: String) -> void:
	make(path, n)
	await frames(60)   # the robots settle, facing their way
	var want_n := 2 if n == 1 else n
	check(level.spot_n == want_n and level.customers.size() == want_n and level.basket_open.size() == want_n,
		"%s, %d player(s): %d customer spots" % [what, n, want_n])
	if n == 1:
		check(level.spot_pos(0) == level.basket_pos(true) and level.spot_pos(1) == level.basket_pos(false)
			and level.spot_rot == [0.0, 0.0], "%s, 1 player: left and right, as always" % what)
	else:
		var at_seats := true
		for b in n:
			var a: float = (level.spot_pos(b) - level.CENTRE).angle()
			# Right in front of the seat; level 2 with 4 players a little to one side, still well inside the slice.
			var off: float = 0.0 if not (path == MORE and n == 4) else level.SHIFT_4
			at_seats = at_seats and absf(absf(angle_difference(a, Players.seats[b])) - off) < 0.01 \
				and Players.seat_of(level.spot_pos(b)) == b and absf(angle_difference(a, Players.seats[b])) < PI / n * 0.6 \
				and is_equal_approx(level.spot_rot[b], Players.facing(b))
		check(at_seats, "%s, %d players: each customer in front of a seat, upright for that kid" % [what, n])
	var clashes := layout_clashes(n)
	check(clashes.is_empty(), "%s, %d player(s): the layout is clear %s" % [what, n, clashes])
	if path == MORE and n >= 2:
		# Each spot has one helper, both helpers have spots, and the helper is the nearer one (or as near).
		var owners := []
		var near_ok := true
		for b in n:
			var o: int = level.owner_of(b)
			owners.append(o)
			var mine: float = level.spot_pos(b).distance_to(level.robots[o].position)
			var other: float = level.spot_pos(b).distance_to(level.robots[1 - o].position)
			near_ok = near_ok and mine <= other + 1.0
		check(0 in owners and 1 in owners and near_ok, "level 2, %d players: each spot is served by its nearer helper %s" % [n, owners])
		# The two rows of stars stay apart.
		level.star_total = 3
		var rows := []
		for r in 2:
			var inward: Vector2 = (level.CENTRE - level.robots[r].position).normalized()
			var across: Vector2 = inward.orthogonal()
			for i in 3:
				rows.append([r, level.robots[r].position + inward * level.STAR_IN + across * ((i - 1) * 38.0)])
		var apart := true
		for x in rows:
			for y in rows:
				if x[0] != y[0] and (x[1] as Vector2).distance_to(y[1]) < 34.0:
					apart = false
		check(apart, "level 2, %d players: the two rows of stars stay apart" % n)
		level.star_total = 0
	await drop_level()


func play_level1(n: int) -> void:
	make(SHOP, n)
	check(await wait_until(func(): return range(n).all(func(b): return level.is_waiting(b))), "level 1, %d players: a customer waits in front of every kid" % n)
	var fruit_for_all := true
	for b in n:
		var want: String = level.customers[b]["want"]
		var need := 0
		for k in n:
			if level.customers[k]["want"] == want:
				need += 1
		fruit_for_all = fruit_for_all and level.belt.filter(func(c): return level.wants(c.item, want)).size() >= need
	check(fruit_for_all, "level 1, %d players: the shelf has fruit for every waiting customer" % n)
	var m: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and m.has("to") and range(n).any(func(b): return m["to"] == level.spot_pos(b) and level.is_waiting(b)),
		"level 1, %d players: the tutorial hand points to a waiting customer" % n)
	# A flick from a kid's side towards the customer in front of them hands it over.
	var b1 := n - 1
	var from: Vector2 = level.CENTRE + (level.spot_pos(b1) - level.CENTRE) * 1.5
	check(level._flick_target(from, (level.spot_pos(b1) - from).normalized() * 1500.0) == b1,
		"level 1, %d players: a flick towards a customer reaches them" % n)
	var served_at := await serve_until(func(): return level.phase != level.Phase.TEACH)
	check(served_at.all(func(k): return k >= 1), "level 1, %d players: every kid served the customer in front of them %s" % [n, served_at])
	check(await wait_until(func(): return level.phase == level.Phase.DONE, 15000),
		"level 1, %d players: the robot serves 4 right, done (%d \"no thanks\")" % [n, level.wrong])
	await drop_level()


func play_level2(n: int) -> void:
	make(MORE, n)
	check(await wait_until(func(): return range(n).any(func(b): return level.is_waiting(b))), "level 2, %d players: customers come" % n)
	await serve_until(func(): return level.stage != "teach_both")
	await serve_until(func(): return level.stage != "teach_b")
	check(await wait_until(func(): return level.stage == "race"), "level 2, %d players: the race starts" % n)
	var own_spots := true
	var guard := 0
	while level.stage == "race" and guard < 12000:
		guard += 1
		for r in 2:
			var sv: Dictionary = level.serves[r]
			if not sv.is_empty() and level.owner_of(sv["spot"]) != r:
				own_spots = false
		await process_frame
	check(level.stage == "after_race", "level 2, %d players: each robot served 3 customers" % n)
	check(own_spots, "level 2, %d players: each helper serves only its own spots" % n)
	var a: int = level.star_count(0)
	var b: int = level.star_count(1)
	check(b >= a, "level 2, %d players: the robot that saw more examples got at least as many stars (A %d, B %d)" % [n, a, b])
	check(await wait_until(func(): return level.stage == "teach_a"), "level 2, %d players: catch up" % n)
	await serve_until(func(): return level.stage != "teach_a")
	check(await wait_until(func(): return level.stage == "done", 15000),
		"level 2, %d players: rematch done (A %d, B %d)" % [n, level.star_count(0), level.star_count(1)])
	await drop_level()


func token(r: String):
	for t in level.tokens:
		if t.rule == r:
			return t
	return null


func play_level3(n: int) -> void:
	make(RULE, n)
	for r in ["red", "leaf"]:
		check(await wait_until(func(): return level.stage == "choose" and token(r) != null), "level 3, %d players: rule tokens come round" % n)
		var t = token(r)
		touch(1, t.position, true)
		drag(1, t.position.lerp(level.CENTRE, 0.5))
		drag(1, level.CENTRE)
		touch(1, level.CENTRE, false)
		await frames(30)
		check(level.rule == r, "level 3, %d players: \"%s\" chosen" % [n, r])
		check(await wait_until(func(): return level.stage == "play" and range(n).any(func(b): return level.is_waiting(b))),
			"level 3, %d players: customers come to every side" % n)
		await serve_until(func(): return level.phase != level.Phase.TEACH, true)
		check(await wait_until(func(): return level.stage in ["between", "done"], 15000), "level 3, %d players: the robot serves \"%s\" customers" % [n, r])
	check(level.stage == "done", "level 3, %d players: two rules taught, done" % n)
	await drop_level()


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(2026)
	for n in [1, 2, 3, 4]:
		await check_layout(SHOP, n, "level 1")
		await check_layout(MORE, n, "level 2")
		await check_layout(RULE, n, "level 3")
	for n in [2, 3, 4]:
		await play_level1(n)
		await play_level2(n)
		await play_level3(n)
	Players.reset()
	print("shop players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
