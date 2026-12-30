extends SceneTree
## Check: world 3 as a play space (scripts/play_clues.gd). Bugs crawl, every flip re-sorts at once, a fooling clue
## changes every wish (and the bug), each wish comes true and the garden grows (a switch, a look and a toy: the glass,
## the pond, the bug hotel), fixing a bug teaches the robot, the hint hand, restart; it never gets stuck, alone or with
## 2 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_clues.gd
## Exits with code 1 if a check fails.

const Play := preload("res://scripts/play_clues.gd")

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


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func carry(i: int, card, to: Vector2) -> void:
	touch(i, card.position, true)
	await frames(2)
	drag(i, card.position.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(5)


func flip(clue: String, board := 0) -> void:
	tap(0, level.switch_pos(board, level.CLUE_ORDER.find(clue)))


func sorted_now() -> bool:
	for c in level.bugs:
		if level.bug_info[c]["side"] != level.learner.predict(c.item)["label"]:
			return false
	return true


## Plays until the wish comes true and the garden has grown: kids flip one switch at a time towards clues that work.
func play_wish(board := 0) -> bool:
	var was: int = level.grow
	for guard in 900:
		if level.grow > was:
			return true
		if level.play == "play":
			var c: String = level.fix_clue()
			if c != "":
				flip(c, board)
		await frames(8)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(11)

	# The wishes themselves: fair, varied, and the fooling clue never part of an answer.
	var clues7: Array = Play.CLUE_ORDER.duplicate()
	var traps_ok := true
	var fallbacks := 0
	for trap in clues7:
		for k in 3:
			var w: Dictionary = Play.make_wish(3, clues7, [trap])
			if w["tries"] < 0:
				fallbacks += 1
				continue
			var tb: int = 1 << clues7.find(w["trap"])
			var gs: PackedInt32Array = Play.mask_scores(w, w["garden"], clues7)
			var ps: PackedInt32Array = Play.mask_scores(w, w["pool"], clues7)
			if w["trap"] != trap or gs[tb] > w["garden"].size() - 2 or w["answers"].is_empty():
				traps_ok = false
			for m in w["answers"]:
				if m & tb or ps[m] != w["pool"].size():
					traps_ok = false
	check(traps_ok and fallbacks == 0, "every clue can fool the robot in a fair wish (%d hand-made fallbacks)" % fallbacks)

	Players.setup(1, PI / 2.0)
	level = Play.new()
	root.add_child(level)
	await frames(5)
	check(level.bugs.size() == 6 and level.clues_out.size() == 4 and level.toys.is_empty(),
		"it opens with 6 bugs, 4 clue switches, no toys yet")
	check(level.learner.on.keys() == [level.cur["trap"]], "the robot starts looking only at the fooling clue (%s)" % level.cur["trap"])
	check(level.score() <= level.bugs.size() - 2, "that clue fools it: %d of %d right" % [level.score(), level.bugs.size()])
	check(await wait_until(func(): return level.bugs.all(func(c): return not level.bug_info[c]["new"]), 1500),
		"the bugs crawl in to where the robot puts them")
	var hand: Dictionary = level._tutorial_move()
	var trap_at: Vector2 = level.switch_pos(0, level.CLUE_ORDER.find(level.cur["trap"]))
	check(level._tutorial_on() and hand.has("at") and hand["at"].distance_to(trap_at) < 1.0,
		"the hint hand shows switching off the fooling clue first")

	# Bugs crawl about by themselves.
	var c0 = null
	for c in level.bugs:
		if level.bug_info[c]["mode"] == "garden":
			c0 = c
	var p0: Vector2 = c0.position if c0 != null else Vector2.ZERO
	await frames(240)
	check(c0 == null or c0.position.distance_to(p0) > 3.0, "a garden bug potters about")

	# A poke: it hops.
	var bp = level.bugs[0]
	touch(2, bp.position, true)
	touch(2, bp.position, false)
	check(bp.is_squishing(), "a poke on a bug: it hops")
	await frames(10)

	# Every flip re-sorts at once.
	var other: String = ""
	for clue in level.clues_out:
		if clue != level.cur["trap"]:
			other = clue
	flip(other)
	check(level.learner.on.get(other, false) and sorted_now(), "a flip (%s on): the robot sorts again at once" % other)
	flip(other)
	await frames(5)
	level.goal_at = level.time   # (as a flip that helped sets it)
	check(level._guide_taught() and level._tutorial_move().is_empty(), "once kids have flipped, the hand waits after progress")
	level.goal_at = level.time - 25.0
	check(not level._tutorial_move().is_empty(), "... and hints again after a long quiet")

	# Fixing a bug teaches the robot: carry a "?" bug to where it belongs, and a switch flips by itself.
	var wrong = null
	for c in level.bugs:
		if c.question and level.bug_info[c]["mode"] in ["garden", "ring"]:
			wrong = c
			break
	if wrong != null:
		var mask_before: int = level.mask_now()
		var to: Vector2 = level.CENTRE + Vector2(-212, 0) if wrong.item["apple"] else level.CENTRE + Vector2(0, 300)
		await carry(3, wrong, to)
		check(level.fixes == 1 and level.sparks.size() == 1, "a \"?\" bug carried where it belongs: the robot thinks")
		await wait_until(func(): return level.sparks.is_empty(), 300)
		check(level.mask_now() != mask_before, "... and flips a switch by itself (%s)" % [level.cur["clues"]])
	else:
		check(false, "found a bug the robot has wrong")

	# Five wishes in a row, the garden growing each time.
	var traps := [level.cur["trap"]]
	var targets := [level.cur["target"]]
	var looks := [level.look]
	for w in 5:
		var grew := await play_wish()
		check(grew, "wish %d (%s, fooled by %s) came true" % [w + 1, targets[-1], traps[-1]])
		if not grew:
			break
		traps.append(level.cur["trap"])
		targets.append(level.cur["target"])
		looks.append(level.look)
		check(level.wish == 0 and level.play == "play" and level.learner.on.keys() == [level.cur["trap"]],
			"the next wish starts: %s, fooled by %s" % [level.cur["target"], level.cur["trap"]])
		if w == 0:
			check(level.glass != null and level.clues_out.size() == 5, "after the first wish: the glass and a stripes switch")
		if w == 1:
			check(level.toys.has("pond") and level.clues_out.size() == 6, "after the second: the pond and a shell switch")
		if w == 2:
			check(level.toys.has("house") and level.clues_out.size() == 7, "after the third: the bug hotel and a size switch")
	var repeat := false
	for i in range(1, traps.size()):
		if traps[i] == traps[i - 1] or targets[i] == targets[i - 1]:
			repeat = true
	var kinds := {}
	for t in traps:
		kinds[t] = true
	check(not repeat and kinds.size() >= 4, "a new fooling clue and a new bug every wish: %s / %s" % [traps, targets])
	check(traps.count("colour") <= 2, "colour isn't always the trick")
	check(looks[0] != looks[1] and looks[1] != looks[2], "the garden changes look: %s" % [looks])

	# The toys.
	var g = level.glass
	await wait_until(func(): return level.bugs.all(func(c): return not level.bug_info[c]["new"]), 1500)
	var target_bug = level.bugs[0]
	touch(4, g.position, true)
	await frames(2)
	drag(4, g.position.lerp(target_bug.position, 0.5))
	drag(4, target_bug.position)
	await frames(4)
	drag(4, target_bug.position)
	await frames(2)
	check(level.glass_bug == target_bug, "the glass over a bug shows it big, with its clues round it")
	touch(4, target_bug.position, false)
	await frames(5)
	check(await wait_until(func(): return level.glass.position.distance_to(level.glass_home) < 5.0, 900),
		"put down, the glass glides home")

	var pp: Vector2 = level.toys["pond"]["pos"]
	var pb = null
	for c in level.bugs:
		if level.bug_info[c]["mode"] in ["garden", "ring"]:
			pb = c
	await carry(5, pb, pp)
	check(pb in level.pond_bugs and level.bug_info[pb]["mode"] == "pond", "a bug dropped in the pond floats on a lily pad")
	var rip: int = level.pond_ripples.size()
	tap(6, pp + Vector2(20, 0))
	check(level.pond_ripples.size() > rip, "a tap on the pond: ripples")

	var n: int = level.bugs.size()
	level.house_next = 0.0
	tap(7, level.toys["house"]["pos"])
	await frames(2)
	var newest = level.bugs[-1]
	check(level.bugs.size() == mini(n + 1, level.BUG_MAX) or n >= level.BUG_MAX,
		"a tap on the bug hotel: a new bug crawls out (%d -> %d)" % [n, level.bugs.size()])
	check(level.bug_info[newest]["side"] == level.learner.predict(newest.item)["label"], "... and the robot sorts it by itself")
	check(await play_wish(), "a wish still comes true after playing with the toys")

	# An idle table: a fresh garden.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.glass == null and level.clues_out.size() == 4 \
		and level.wish == 0, "restart: a fresh garden")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: a switch board at every seat, toys clear of them, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = Play.new()
		root.add_child(level)
		await frames(5)
		var ok := true
		for w in 2:
			ok = ok and await play_wish(w % players)
		check(ok and level.board_angles.size() == players, "%d players: two wishes came true (switches flipped at seats 1 and 2)" % players)
		var clear := true
		for t in level.toys.values():
			for b in level.board_angles.size():
				for clue in level.clues_out:
					if level.switch_pos(b, level.CLUE_ORDER.find(clue)).distance_to(t["pos"]) < 110.0:
						clear = false
		check(clear, "%d players: the toys stand clear of the switches" % players)
		level.queue_free()
		await frames(5)
	print("play clues checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
