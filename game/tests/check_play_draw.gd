extends SceneTree
## Check: world 12 as a play space (scripts/play_draw.gd). Kids draw, the robot guesses, kids tell it what it was and
## it learns; each wish comes true and the art table grows (a new look, the crayon box, the gallery, the robot's
## easel); the first-step hand and later hints; restart; it never gets stuck, alone or with 2 to 4 players.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_draw.gd
## Exits with code 1 if a check fails.

var failed := 0
var level: Node2D
var finger := 10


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


func tap(pos: Vector2) -> void:
	finger += 1
	touch(finger, pos, true)
	touch(finger, pos, false)
	await frames(2)


## Draws `kind` on pad `pad` the way a kid might: a bit smaller or bigger, off centre, turned and wobbly.
func draw_doodle(pad: int, kind: String, messy := 1.0) -> void:
	finger += 1
	var sc := 1.0 - 0.2 * messy * randf()
	var off := Vector2(randf_range(-12, 12), randf_range(-12, 12)) * messy
	var turn := randf_range(-0.12, 0.12) * messy
	for line in level.OUTLINES[kind]:
		var pts := []
		for k in range(line.size() - 1):
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var n := maxi(1, int(a.distance_to(b) / 8.0))
			for j in n:
				pts.append(a.lerp(b, float(j) / n))
		pts.append(line[line.size() - 1])
		var first := true
		var last := Vector2.ZERO
		for q in pts:
			last = level.from_pad(pad, (q * sc).rotated(turn) + off + Vector2(randf_range(-3, 3), randf_range(-3, 3)) * messy)
			if first:
				touch(finger, last, true)
				first = false
			else:
				drag(finger, last)
		touch(finger, last, false)
		await frames(1)


func scribble(pad: int) -> void:
	finger += 1
	touch(finger, level.from_pad(pad, Vector2(-60, -40)), true)
	for k in 30:
		drag(finger, level.from_pad(pad, Vector2(-60 + k * 4, -40 + 50 * sin(k * 0.7))))
	touch(finger, level.from_pad(pad, Vector2(60, 0)), false)
	await frames(2)


## One kid's go at the wish on pad `pad`: named first (tap the picture, then trace it) or free (draw, then answer the
## robot's guess). Returns once the pad is back to a fresh page.
func one_go(pad: int, kind: String, named: bool) -> void:
	await wait_until(func(): return level.pads[pad]["state"] == "draw", 600)
	if not level.pads[pad]["strokes"].is_empty():
		level._fresh(pad)
	if named:
		await tap(level.tray_pos(pad, kind))
	await draw_doodle(pad, kind, 1.0)
	if not named:
		await wait_until(func(): return level.pads[pad]["state"] == "ask", 600)
		if level.pads[pad]["state"] == "ask":
			await tap(level.tray_pos(pad, kind))
	await wait_until(func(): return level.pads[pad]["state"] == "show", 600)
	await wait_until(func(): return level.pads[pad]["state"] == "draw", 600)


## Plays until the wish comes true and the table has grown, using the pads in turn. Returns whether it grew.
func play_wish(max_goes := 40) -> bool:
	var was: int = level.grow
	var go := 0
	while go < max_goes:
		if level.grow > was:
			return true
		if level.play != "play":
			await frames(10)
			continue
		var pad: int = go % level.pads.size()
		await one_go(pad, level._wanted(), go % 3 != 2)
		go += 1
	await wait_until(func(): return level.grow > was, 600)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(12)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_draw.gd").new()
	root.add_child(level)
	await frames(10)

	# It opens with everything out.
	check(level.pads.size() == 4 and level.subjects.size() == 3 and level.wish_kinds.size() == 1, "4 pads, a tray of 3 pictures, one wish")
	check(level.wish_kinds[0] in level.subjects and level.wish_kinds[0] in level.TRACE_OK, "the wish (%s) is in the tray and easy to trace" % level.wish_kinds[0])
	check(level.memory.examples.is_empty() and level.toys.is_empty() and level.grow == 0, "the robot knows nothing yet; no toys")
	var inside := true
	for i in level.pads.size():
		for k in level.subjects:
			inside = inside and level.tray_pos(i, k).distance_to(level.CENTRE) + level.TRAY_R <= HowToPlay.R - HowToPlay.HEIGHT
	check(inside, "every tray sits inside the \"How to play\" pill's ring (it shows while the hand taps one)")
	var g0: int = level.guide_pad()
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("at") and hand["at"].distance_to(level.tray_pos(g0, level.wish_kinds[0])) < 1.0,
		"the first step: the hand taps the wished picture on the kid's own pad")
	check(await wait_until(func(): return level.hand.showing, 300), "the hand shows as the table opens")
	await tap(hand["at"])
	check(level.pads[g0]["named"] == level.wish_kinds[0], "the kid taps it: a dotted outline to trace")
	hand = level._tutorial_move()
	check(hand.has("path"), "then the hand traces the outline's first line")

	# A free scribble: the robot has no idea, kids tell it.
	var other: int = (g0 + 2) % 4
	await scribble(other)
	check(await wait_until(func(): return level.pads[other]["state"] == "ask", 300) and level.pads[other]["guess"] == "?",
		"a scribble, a lift: the robot asks with a \"?\" (it has seen nothing yet)")
	var k1: String = level.subjects[0]
	await tap(level.tray_pos(other, k1))
	check(level.pads[other]["state"] == "show" and level.pads[other]["result"] == "learned" and level.memory.knows(k1),
		"tapping a picture tells it: it learns the drawing as %s" % k1)
	await wait_until(func(): return level.pads[other]["state"] == "draw", 300)
	check(level.pads[other]["strokes"].is_empty(), "then a fresh page")

	# The guided pad: trace the wished doodle.
	await draw_doodle(g0, level.wish_kinds[0], 0.5)
	check(await wait_until(func(): return level.pads[g0]["state"] == "show", 300), "traced and lifted: the robot guesses, and the named drawing teaches it")
	check(level._guide_taught(), "the guided round is taught")
	await frames(3)
	check(level._tutorial_move().is_empty(), "after progress, no hint for a while")
	level.goal_at = level.time - level.HINT_QUIET - 1.0
	await wait_until(func(): return level.pads.all(func(d): return d["state"] == "draw"), 300)
	level.goal_at = level.time - level.HINT_QUIET - 1.0
	check(not level._tutorial_move().is_empty(), "after %d s with no progress, the hand hints again" % int(level.HINT_QUIET))

	# A guess nobody answers: the page turns. A finger left resting: its line ends.
	await scribble(other)
	await wait_until(func(): return level.pads[other]["state"] == "ask", 300)
	check(await wait_until(func(): return level.pads[other]["state"] == "draw" and level.pads[other]["strokes"].is_empty(), 1500),
		"a guess nobody answers: after a while a fresh page (nothing learned)")
	finger += 1
	touch(finger, level.from_pad(other, Vector2(10, 10)), true)
	check(await wait_until(func(): return level.inks.is_empty(), 1500) and level.pads[other]["strokes"].size() == 1,
		"a finger resting still on a pad (a cup): its line ends, the pad goes on")
	touch(finger, level.from_pad(other, Vector2(10, 10)), false)
	level._fresh(other)

	# Five wishes in a row, the table growing each time.
	var kinds := [level.wish_kinds.duplicate()]
	var looks := [level._look_i()]
	for w in 5:
		var grew := await play_wish()
		check(grew, "wish %d (%s) came true: the robot recognised them" % [w + 1, "+".join(kinds[-1])])
		if not grew:
			break
		kinds.append(level.wish_kinds.duplicate())
		looks.append(level._look_i())
		check(level.wish_dots() == 0 and level.wish_kinds.all(func(k): return k in level.subjects), "the next wish (%s) is in the tray" % "+".join(level.wish_kinds))
		if w == 0:
			check(level.toys.has("crayons") and not level.toys.has("gallery"), "after the first wish: the crayon box")
			var p := 0
			await tap(level.from_pad(p, level.crayon_local(1)))
			check(level.pads[p]["colour"] == level.INKS[1], "tapping a crayon picks its colour")
			finger += 1
			touch(finger, level.from_pad(p, Vector2(-50, 0)), true)
			drag(finger, level.from_pad(p, Vector2(0, 0)))
			drag(finger, level.from_pad(p, Vector2(50, 0)))
			touch(finger, level.from_pad(p, Vector2(50, 0)), false)
			await frames(2)
			check(level.pads[p]["cols"].size() == 1 and level.pads[p]["cols"][0] == level.INKS[1], "and the line is drawn in it")
			level._fresh(p)
		if w == 1:
			check(level.toys.has("gallery") and level.gallery.size() == 4, "after the second wish: a gallery of 4 frames")
			check(level.subjects.size() == 4, "the tray now has 4 pictures, with a look-alike")
			await one_go(1, level._wanted(), true)
			await frames(30)
			var hung: Array = level.gallery.filter(func(g): return not g["lines"].is_empty())
			check(hung.size() == 1, "a finished drawing flies to a frame")
			if not hung.is_empty():
				var j: int = level.gallery.find(hung[0])
				await tap(hung[0]["pos"])
				check(level.gallery[j]["show"] > 0.0 and level.gallery[j]["guess"] != "",
					"tapping a framed drawing: the robot says what it is (%s, hung as %s)" % [level.gallery[j]["guess"], level.gallery[j]["label"]])
		if w == 2:
			check(level.toys.has("easel"), "after the third wish: the robot's easel")
			var known := ""
			for k in level.subjects:
				if level.drawings.has(k):
					known = k
					break
			if known == "":
				await one_go(0, level.subjects[0], true)
				known = level.subjects[0]
			await tap(level.card_pos(level.subjects.find(known)))
			check(level.easel["state"] == "drawing", "tapping a picture card: the robot draws a %s it learned" % known)
			check(await wait_until(func(): return level.easel["state"] == "done", 600) and not level.easel["lines"].is_empty(),
				"and its drawing stays on the easel")
			var unknown := ""
			for k in level.OUTLINES:
				if not level.drawings.has(k):
					unknown = k
					break
			level.easel_ask(unknown)
			check(level.easel["ask"] >= 0.0 and level.easel["state"] == "done", "a thing it never saw (%s): \"?\", it can only draw what it has seen" % unknown)
		if w == 3:
			check(level.wish_kinds.size() == 2 and level.wish_total() == 4, "from the fourth wish: two doodles at once (4 dots)")
	var firsts := kinds.map(func(k): return k[0])
	var all_new := true
	for a in range(1, firsts.size()):
		all_new = all_new and not firsts[a] in kinds[a - 1]
	check(all_new, "each wish asks for something new: %s" % [kinds])
	check(looks.size() >= 4 and looks[0] != looks[1] and looks[1] != looks[2] and looks[2] != looks[3], "the table changes look as it grows: %s" % [looks])
	check(level.memory.examples.size() > 0 and level.memory.examples.size() <= 12 * level.MEMORY_EACH, "the robot's memory stays small (%d drawings)" % level.memory.examples.size())

	# An idle table: a fresh start.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.gallery.is_empty() and level.easel.is_empty()
		and level.memory.examples.is_empty() and level.wish_kinds.size() == 1, "restart: a fresh art table, the robot has forgotten")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: a pad at each seat, upright for its kid, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_draw.gd").new()
		root.add_child(level)
		await frames(10)
		var seats_ok := true
		for i in level.pads.size():
			seats_ok = seats_ok and absf(angle_difference((level.pad_pos(i) - level.CENTRE).angle(), Players.seats[i])) < 0.01
		check(level.pads.size() == players and seats_ok, "%d players: one pad at each seat" % players)
		var ok := true
		for w in 3:
			ok = ok and await play_wish()
		check(ok, "%d players: three wishes came true" % players)
		var clear := true
		var things := [level.spot["cloud"], level.spot["thought"], level.spot["easel"]]
		for g in level.gallery:
			things.append(g["pos"])
		for t in things:
			for i in level.pads.size():
				if level.pad_at(t) >= 0 or t.distance_to(level.from_pad(i, Vector2(0, level.BUBBLE_Y))) < 90.0:
					clear = false
		check(clear and level.gallery.size() >= 3, "%d players: the cloud, easel and frames sit clear of the pads and bubbles" % players)
		level.queue_free()
		await frames(5)
	print("draw play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
