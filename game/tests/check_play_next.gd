extends SceneTree
## Check: world 6 as a play space (scripts/play_next.gd). Kids load the train, the robot guesses each next wagon, gets
## sure and finishes the train itself; a pattern in the wish cloud finished right fills a dot; wishes come true and the
## world grows (a station, a tunnel, a longer train, new looks); the patterns vary; the toys work; a fix teaches the
## robot; the hint hand shows the first step; restart; and it never gets stuck, alone or with 2 to 4 players.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_next.gd
## Exits with code 1 if a check fails.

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


## A kid at seat `seat` (or anyone, -1) carries a shape of `kind` onto wagon `i` (the level isn't turned, so level and
## screen places are the same). Returns whether a card was found.
func put(kind: String, i: int, seat := -1) -> bool:
	var card = null
	for c in level._grabbable():
		if c.item["kind"] == kind and c.state == "belt" and (seat < 0 or level.homes.is_empty()
				or level.homes[int(c.belt_angle)][2] == seat):
			card = c
			break
	if card == null:
		return false
	var to: Vector2 = level.wagon_pos(i)
	touch(3, card.position, true)
	drag(3, card.position.lerp(to, 0.5))
	drag(3, to)
	touch(3, to, false)
	await frames(2)
	return true


## Plays until the wish comes true and the world has grown: kids do whatever wish_want says (start the pattern, fix
## a wrong wagon), otherwise wait. Seats take turns. Returns whether it grew.
func play_wish(max_steps := 900) -> bool:
	var was: int = level.grow
	var seat := 0
	for guard in max_steps:
		if level.grow > was:
			return true
		var w: Dictionary = level.wish_want()
		if w.is_empty():
			await frames(6)
			continue
		seat = (seat + 1) % Players.count
		if not await put(w["kind"], w["i"], seat):
			await frames(6)
		else:
			await frames(4)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(6)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_next.gd").new()
	root.add_child(level)
	await frames(20)
	check(level.train == "load" and level.next_i == 0 and level.grow == 0 and level.toys.is_empty(),
		"it opens with an empty train going round, nothing grown yet")
	var a0: float = level.train_angle
	await frames(10)
	check(level.train_angle > a0, "the train goes round from the start")
	check(level.wish_pat.size() == 2 and level.wish_pat[0] != level.wish_pat[1], "the first wish is an easy AB pattern: %s" % [level.wish_pat])
	check(level.wish_pat.all(func(k): return k in level.deal) and level.deal.size() >= 3,
		"the wish's shapes are dealt, with others: %s" % [level.deal])
	check(level.cards.size() == level.deal.size() * 2, "two cards of each shape on the ring")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("card") and hand["card"].item["kind"] in level.wish_pat,
		"the hint hand shows a wish shape going onto the train")
	check(level.guess == "", "the robot has seen nothing yet: a \"?\" in its bubble")

	# Free play: any shape, anywhere on the train, fills the first empty wagon; the robot learns and guesses.
	var other := ""
	for k in level.deal:
		if not k in level.wish_pat:
			other = k
	await put(other, 5)
	check(level.next_i == 1 and level.wagons[0]["kind"] == other and level.loads == 1, "a shape dropped anywhere on the train fills the first wagon")
	check(level.seen.size() == 1, "the robot remembers the load")
	await put(other, 1)
	await put(other, 2)
	check(level.guess == other, "after the same shape twice, the robot guesses it again: %s" % level.guess)
	await put(other, 3)
	check(level.stars.size() >= 1, "a right guess gets a star")
	check(await wait_until(func(): return level.train == "robot" or level.train == "full", 300), "two right guesses: the robot is sure and finishes the train")
	check(await wait_until(func(): return level.train == "full", 600), "the robot fills the rest of the train")
	check(level.robot_from >= 0 and level.wagons[level.wagon_n - 1]["by"] == "robot", "the last wagon is the robot's")
	# A fix: a kid swaps a robot wagon; the robot learns.
	var seen_before: int = level.seen.size()
	var fix_i: int = level.wagon_n - 2
	await put(level.wish_pat[0], fix_i)
	check(level.wagons[fix_i]["kind"] == level.wish_pat[0] and level.wagons[fix_i]["by"] == "kid" and level.seen.size() > seen_before,
		"a shape on a robot wagon fixes it, and the robot learns from the fix")
	check(level.wish == 0, "that train wasn't the wish pattern: no dot")
	check(await wait_until(func(): return level.train == "load" and level.next_i == 0, 1200), "the full train unloads and comes round empty")

	# The wishes: five in a row, the world growing each time.
	var pats := [level.wish_rhythm]
	var looks := [level.look_i]
	for w in 5:
		var grew := await play_wish()
		check(grew, "wish %d (%s) came true: the robot finished the pattern %d times" % [w + 1, pats[-1], level.WISH_RIGHT])
		if not grew:
			break
		pats.append(level.wish_rhythm)
		looks.append(level.look_i)
		check(level.wish == 0 and level.play == "play" and level.seen.is_empty(), "a new wish, the robot starts again")
		if w == 0:
			check(level.toys.has("station") and not level.toys.has("tunnel"), "after the first wish: the station")
			# The station: a tap unloads a loaded train there.
			await wait_until(func(): return level.train == "load", 600)
			var k0: String = level.deal[0]
			await put(k0, 0)
			var sp: Vector2 = level.station_pos()
			touch(5, sp, true)
			touch(5, sp, false)
			await frames(2)
			check(level.train == "unload" and level.unload_to == sp, "a tap on the station's bell: the train unloads there")
			await wait_until(func(): return level.train == "load", 600)
		if w == 1:
			check(level.toys.has("tunnel"), "after the second wish: the tunnel")
			var n0: int = level.seen.size()
			var tp: Vector2 = level.tunnel_pos()
			touch(5, tp, true)
			touch(5, tp, false)
			check(level.echo_at == level.time, "a tap on the tunnel: an echo")
		if w == 2:
			check(level.toys.has("long"), "after the third wish: the longer train")
			check(await wait_until(func(): return level.wagon_n == level.WAGONS_LONG and level.wagons.size() == level.WAGONS_LONG, 600),
				"the train has %d wagons now" % level.WAGONS_LONG)
	var varied := true
	for i in range(1, pats.size()):
		if pats[i] == pats[i - 1]:
			varied = false
	var kinds := {}
	for p in pats:
		kinds[str(p)] = true
	check(varied and kinds.size() >= 5, "each wish a different pattern: %s" % [pats])
	check(pats.slice(0, 5).map(func(p): return p.size()) == [2, 3, 3 if pats[2].max() == 2 else 4, 4, pats[4].size()],
		"the patterns grow slowly harder: %s" % [pats.slice(0, 5).map(func(p): return p.size())])
	check(looks[0] != looks[1] and looks[1] != looks[2] and looks[2] != looks[3], "the world changes look as it grows: %s" % [looks])

	# Every wish pattern is one the robot can learn (each two shapes in a row say what comes next).
	var learnable := true
	for tier in level.RHYTHMS:
		for rh in tier:
			var next := {}
			for i in rh.size():
				var ctx := "%d|%d" % [rh[posmod(i - 2, rh.size())], rh[posmod(i - 1, rh.size())]]
				if next.has(ctx) and next[ctx] != rh[i]:
					learnable = false
				next[ctx] = rh[i]
	check(learnable, "every pattern can be learned from what comes before")

	# The tunnel's peekaboo: a loaded wagon inside it gets the robot's guess.
	await wait_until(func(): return level.train == "load", 600)
	level.train_angle = level.TUNNEL_A + level.spacing() * 1.0 - 0.5
	var pk: String = level.deal[0]
	for i in 3:
		await put(pk, level.next_i)
	check(await wait_until(func(): return level.peek_i >= 0, 900), "a loaded wagon in the tunnel: the robot guesses what's in it (%s)" % level.peek_guess)

	# A tap on the engine toots; a tap on a loaded wagon wiggles its shape.
	var ep: Vector2 = level.engine_pos()
	touch(6, ep, true)
	touch(6, ep, false)
	check(level.toot_at == level.time, "a tap on the engine: toot")

	# The hint: none while kids are busy, one after HINT_AFTER quiet seconds.
	level.goal_at = level.time
	check(level._tutorial_move().is_empty(), "no hint right after a step")
	await wait_until(func(): return not level.wish_want().is_empty(), 1500)
	level.goal_at = level.time - level.HINT_AFTER - 1.0
	var hint: Dictionary = level._tutorial_move()
	var want: Dictionary = level.wish_want()
	check(hint.has("card") and hint["card"].item["kind"] == want["kind"] and hint["to"] == level.wagon_pos(want["i"]),
		"after a quiet while, the hand hints the next step (%s on wagon %d)" % [want.get("kind", ""), want.get("i", -1)])

	# An idle table: a fresh space.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.loads == 0 and level.wagon_n == level.WAGONS_START
		and level.seen.is_empty() and level.wish_pat.size() == 2, "restart: a fresh train ride")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: a row of shapes at every seat, the cloud away from the seats, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_next.gd").new()
		root.add_child(level)
		await frames(20)
		var each := true
		for s in players:
			var mine := 0
			for h in level.homes:
				if h[2] == s:
					mine += 1
			each = each and mine == level.deal.size()
		check(each, "%d players: every kid has every shape" % players)
		var clear := true
		for s in Players.seats:
			if absf(angle_difference(level.cloud_a, s)) < 0.6:
				clear = false
		check(clear, "%d players: the wish cloud floats between the seats" % players)
		var ok := true
		for w in 2:
			ok = ok and await play_wish()
		check(ok and level.grow == 2, "%d players: two wishes came true" % players)
		level.queue_free()
		await frames(5)
	print("train ride play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
