extends SceneTree
## Check: world 2, levels 1–3 (the fruit shop) with random stocks (fixed off). Run from the game folder:
##   godot --headless --path . --script res://tests/check_shop_random.gd
## Many stocks per level: every one plays fairly, they differ from run to run, and the difficulty goes up hill
## (level 1's other fruit is the least like apples, level 2's race nearer, its rematch nearer still; in level 3,
## round 2's test fruit is more like the rule than round 1's). Then each level is played once with a random stock.
## Seeded, so it plays the same every time. Exits with code 1 if a check fails.

const STOCKS := 20

var failed := 0
var level: Node2D
var shop: GDScript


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


func move(card, to: Vector2) -> void:
	touch(1, card.position, true)
	drag(1, card.position.lerp(to, 0.5))
	drag(1, to)
	touch(1, to, false)
	await frames(30)


## Serve waiting customers what they want while kids teach, until `until` is true. Notes any fruit on the shelf
## that isn't in this round's stock (fruit left from level 2's race may stay on the shelf while kids catch up).
var strays := []
func serve_until(until: Callable) -> void:
	var guard := 0
	while not until.call() and guard < 80:
		guard += 1
		note_strays()
		var served := false
		for b in 2:
			if level.is_waiting(b) and level.phase == level.Phase.TEACH:
				for c in level.belt:
					if c.state == "belt" and not c.tweened and level.wants(c.item, level.customers[b]["want"]):
						await move(c, level.spot_pos(b))
						served = true
						break
			if served:
				break
		if not served:
			await frames(10)


func note_strays() -> void:
	if level.stock.is_empty():
		return
	var all := {}
	for key in level.stock:
		for k in level.stock[key]:
			all[k] = true
	for c in level.belt:
		if is_instance_valid(c) and c.state == "belt" and c.item["kind"] != "rule" and not all.has(c.item["kind"]):
			strays.append(c.item["kind"])


func mean_gap(kinds: Array, yes: Array = Items.kinds(true), w: Array = Learner.WEIGHTS) -> float:
	var s := 0.0
	for k: String in kinds:
		s += shop.apple_gap(k, yes, w)
	return s / maxi(kinds.size(), 1)


func sig(s: Dictionary) -> String:
	var parts := []
	for key in ["teach_yes", "teach_no", "try_no"]:
		var a: Array = s[key].duplicate()
		a.sort()
		parts.append(",".join(a))
	return "|".join(parts)


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(2026)
	shop = load("res://scripts/level_shop.gd")
	var more := load("res://scripts/level_shop_more.gd")
	var rule := load("res://scripts/level_shop_rule.gd")

	# ------------------------------------------------ level 1: stocks
	var l1 = shop.new()
	var ok := 0
	var easy := true
	var sigs := {}
	var gaps1 := 0.0
	for i in STOCKS:
		var s: Dictionary = l1.make_stock()
		if s.is_empty():
			continue
		ok += 1
		sigs[sig(s)] = true
		for k in s["teach_no"] + s["try_no"]:
			easy = easy and shop.apple_gap(k) >= l1.EASY_GAP
		gaps1 += mean_gap(s["try_no"])
	gaps1 /= maxi(ok, 1)
	check(ok == STOCKS, "level 1: all %d random stocks play fairly (%d)" % [STOCKS, ok])
	check(easy, "level 1: every other fruit is clearly unlike an apple")
	check(sigs.size() >= STOCKS * 0.7, "level 1: stocks differ from run to run (%d different of %d)" % [sigs.size(), STOCKS])
	l1.free()

	# ------------------------------------------------ level 2: stocks
	var l2 = more.new()
	ok = 0
	sigs = {}
	var gaps2 := 0.0
	var gaps2re := 0.0
	var race_known := true
	for i in STOCKS:
		var s: Dictionary = l2.make_stock()
		if s.is_empty():
			continue
		ok += 1
		sigs[sig(s)] = true
		race_known = race_known and s["teach_no"].all(func(k): return k in s["try_no"])
		gaps2 += mean_gap(s["try_no"])
		gaps2re += mean_gap(s["rematch_no"])
	gaps2 /= maxi(ok, 1)
	gaps2re /= maxi(ok, 1)
	check(ok == STOCKS, "level 2: all %d random stocks play fairly (robot B wins the race, both do well after) (%d)" % [STOCKS, ok])
	check(race_known, "level 2: the race serves the fruit robot B was taught with (and a closer look-alike or two)")
	check(sigs.size() >= STOCKS * 0.7, "level 2: stocks differ from run to run (%d different of %d)" % [sigs.size(), STOCKS])
	l2.free()

	# ------------------------------------------------ level 3: stocks per rule and round
	var l3 = rule.new()
	var all_ok := true
	var harder := true
	var counts := []
	for r in ["red", "round", "leaf"]:
		l3.rule = r
		var ys: Array = rule.kinds_for(r, true)
		var g := [0.0, 0.0]
		for rn in [1, 2]:
			l3.round_no = rn
			var n := 0
			for i in 8:
				var s: Dictionary = l3.make_stock()
				if s.is_empty():
					continue
				n += 1
				var follows := true
				for k in s["teach_yes"] + s["try_yes"]:
					follows = follows and rule.is_yes(r, k)
				for k in s["teach_no"] + s["try_no"]:
					follows = follows and not rule.is_yes(r, k)
				all_ok = all_ok and follows
				g[rn - 1] += mean_gap(s["try_no"], ys, Learner.CLUE_BASE) / 8.0
			all_ok = all_ok and n == 8
			counts.append("%s r%d %d/8" % [r, rn, n])
		harder = harder and g[1] < g[0]
		print("      %s: round 1 test fruit gap %.2f, round 2 %.2f" % [r, g[0], g[1]])
	check(all_ok, "level 3: every stock plays fairly and follows the rule (%s)" % ", ".join(counts))
	check(harder, "level 3: round 2's test fruit is more like the rule than round 1's, for every rule")
	l3.free()

	# ------------------------------------------------ up hill
	print("      other fruit's gap from the nearest apple: level 1 %.2f, level 2 race %.2f, rematch %.2f" % [gaps1, gaps2, gaps2re])
	check(gaps1 > gaps2 + 0.2 and gaps1 > gaps2re + 0.2, "up hill: level 2's race and rematch fruit is clearly more like apples than level 1's")

	# ------------------------------------------------ level 1 played with a random stock
	level = shop.new()
	root.add_child(level)
	await frames(2)   # its _ready (and restart) runs once the tree is going
	check(not level.stock.is_empty(), "level 1 played: a random stock")
	strays.clear()
	await serve_until(func(): return level.phase != level.Phase.TEACH)
	check(await wait_until(func(): return level.phase == level.Phase.TRY), "level 1 played: the robot serves")
	var guard := 0
	while level.phase == level.Phase.TRY and guard < 400:
		guard += 1
		note_strays()
		await frames(30)
	check(level.phase == level.Phase.DONE, "level 1 played: the robot served %d right (%d \"no thanks\")" % [level.right, level.wrong])
	check(strays.is_empty(), "level 1 played: the shelf only had fruit from the stock %s" % [strays])
	level.queue_free()
	await frames(5)

	# ------------------------------------------------ level 2 played with a random stock
	level = more.new()
	root.add_child(level)
	check(not level.stock.is_empty(), "level 2 played: a random stock")
	strays.clear()
	await serve_until(func(): return level.stage != "teach_both")
	await serve_until(func(): return level.stage != "teach_b")
	check(await wait_until(func(): return level.stage == "race"), "level 2 played: the race")
	guard = 0
	while level.stage == "race" and guard < 400:
		guard += 1
		note_strays()
		await frames(30)
	var a: int = level.star_count(0)
	var b: int = level.star_count(1)
	check(b > a, "level 2 played: the robot that saw more examples won the race (A %d, B %d)" % [a, b])
	check(await wait_until(func(): return level.stage == "teach_a"), "level 2 played: catch up")
	await serve_until(func(): return level.stage != "teach_a")
	check(await wait_until(func(): return level.stage == "rematch"), "level 2 played: the rematch")
	check(level.stock["try_no"] == level.stock["rematch_no"], "level 2 played: the rematch serves the fruit both robots were taught with")
	guard = 0
	while level.stage == "rematch" and guard < 400:
		guard += 1
		note_strays()
		await frames(30)
	check(level.stage == "done", "level 2 played: rematch done")
	check(level.star_count(0) >= 1 and level.star_count(1) >= 1, "level 2 played: both robots do well in the rematch (A %d, B %d)" % [level.star_count(0), level.star_count(1)])
	check(strays.is_empty(), "level 2 played: the shelf only had fruit from the stock %s" % [strays])
	level.queue_free()
	await frames(5)

	# ------------------------------------------------ level 3 played with a random stock, both rounds
	level = rule.new()
	root.add_child(level)
	await frames(20)
	check(level.stock.is_empty(), "level 3 played: no stock before a rule is picked")
	strays.clear()
	for r in ["round", "red"]:
		check(await wait_until(func(): return level.stage == "choose" and level.tokens.any(func(t): return t.rule == r)), "level 3 played: rule tokens")
		var tok = null
		for t in level.tokens:
			if t.rule == r:
				tok = t
		await move(tok, level.CENTRE)
		check(level.rule == r and not level.stock.is_empty(), "level 3 played: \"%s\" picked, a stock for it (round %d)" % [r, level.round_no])
		await serve_until(func(): return level.phase != level.Phase.TEACH)
		guard = 0
		while level.stage == "play" and guard < 400:
			guard += 1
			note_strays()
			await frames(30)
		check(level.stage in ["between", "done"], "level 3 played: \"%s\" served 3 right (%d \"no thanks\")" % [r, level.wrong])
	check(level.stage == "done", "level 3 played: two rules: done")
	check(strays.is_empty(), "level 3 played: the shelf only had fruit from the stock %s" % [strays])

	print("shop random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
