extends SceneTree
## Check: the tutorial hand (the user: on the first level of each world, after 10 seconds without a goal, a hand
## shows what to do; never on later levels; since 28 Dec 2026 the guided round shows each step at once while level 1
## is teaching, see check_guide.gd). For each game: it shows on level 1 after a quiet wait, a touch fades it, it
## waits again after a goal (unless still teaching), and it never shows on level 2. Run from the game folder:
##   godot --headless --path . --script res://tests/check_tutorial.gd
## Exits with code 1 if a check fails. Seeded.

## Each game: its script, how to move it on to its second level (a callable taking the level), and when its first
## level is done ("done"): a player who only ever does what the hand shows must get there. Optional "ready": the
## check waits (up to 40 s of game time) until it is true before looking for the hand.
var GAMES := [
	{"name": "11 draw loops", "script": "res://scripts/game_groups.gd", "second": func(l): _play_level(l, 2),
		"done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
	{"name": "15 sandbox", "script": "res://scripts/game_free.gd", "second": Callable(),
		"done": func(l): return l.things.any(func(c): return c.taught)},
	{"name": "1 two cooks", "script": "res://scripts/level_rules.gd", "second": func(l): l._done(),   # the next round (restart alone starts easy again)
		"done": func(l): return l.phase == l.Phase.DONE},
	{"name": "2 fruit shop", "script": "res://scripts/level_shop.gd", "second": Callable(), "ready": func(l): return l.is_waiting(0) or l.is_waiting(1), "done": func(l): return l.phase != l.Phase.TEACH},   # level 2 is its own script: check_shop_more checks no hand there
	{"name": "4 robot gardener", "script": "res://scripts/level_garden.gd", "second": func(l): l._done(), "ready": func(l): return l._tutorial_on(), "done": func(l): return l.phase == l.Phase.DONE},
	{"name": "5 dress for the weather", "script": "res://scripts/level_testfix.gd", "second": func(l): l._done(), "done": func(l): return l.phase == l.Phase.DONE},
	{"name": "3 find the clues", "script": "res://scripts/level_clues.gd", "second": func(l): l._done(),   # the next round (restart alone starts easy again)
		"done": func(l): return l.phase == l.Phase.DONE},
	{"name": "6 what comes next", "script": "res://scripts/game_next.gd", "second": func(l): _play_level(l, 2),
		"done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
	{"name": "7 learn by trying", "script": "res://scripts/game_trying.gd", "second": func(l): _play_level(l, 2),
		"done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"] or l.kids_part_done()},   # then the pup finishes alone
	{"name": "8 yes or no", "script": "res://scripts/game_questions.gd", "second": func(l): _play_level(l, 2),
		"done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
	{"name": "9 tiny helpers", "script": "res://scripts/game_helpers.gd", "second": func(l): _play_level(l, 2), "done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
	{"name": "10 pet show", "script": "res://scripts/game_mistakes.gd", "second": func(l): _play_level(l, 2), "done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
	{"name": "12 draw and guess", "script": "res://scripts/game_draw.gd", "second": func(l): _play_level(l, 2),
		"done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
	{"name": "13 critter hatchery", "script": "res://scripts/game_make.gd", "second": func(l): _play_level(l, 2),
		"done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
	{"name": "14 picnic", "script": "res://scripts/game_suggest.gd", "second": func(l): _play_level(l, 2),
		"done": func(l): return l.level_no > 1 or l.stage in ["level_done", "done"]},
]

var failed := 0
var level: Node2D
var follow_steps := 40   # hand moves follow() tries before giving up (more kids can need more)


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


func frames(n: int) -> void:
	for f in n:
		await process_frame


func _play_level(l: Node2D, n: int) -> void:
	l.level_no = n
	l.stage = ""
	l._start_level(n)


## Does what the hand shows, with finger 1.
func do_move(m: Dictionary) -> void:
	var pts: Array
	if m.has("path"):
		pts = m["path"]
	elif m.has("from"):
		pts = []
		for i in 9:
			pts.append((m["from"] as Vector2).lerp(m["to"], i / 8.0))
	else:
		pts = [m["at"]]
	touch(1, pts[0], true)
	await frames(2)
	for i in range(1, pts.size()):
		drag(1, pts[i])
		await frames(1)
	await frames(2)
	touch(1, pts[-1], false)
	await frames(2)


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = level.to_global(pos)
	level._input(e)


## Plays level 1 doing only what the hand shows. True if the level gets done.
func follow(g: Dictionary) -> bool:
	var done: Callable = g["done"]
	for step in follow_steps:
		var since: float = level.time
		var got := false
		while level.time - since < 25.0:   # the cooks or the robot may be busy for a while
			if done.call(level):
				return true
			go_quiet()
			await process_frame
			if level.hand.showing and not level.hand.move.is_empty():
				got = true
				break
		if not got:
			if OS.get_environment("TUTORIAL_DEBUG") != "":
				print("   no move: tutorial_on=%s" % level._tutorial_on())
				if level.has_method("tut_debug"):
					print(level.tut_debug())
			return done.call(level)
		if OS.get_environment("TUTORIAL_DEBUG") != "":
			var m: Dictionary = level.hand.move
			print("   move %d: %s" % [step, {"from": m.get("from"), "to": m.get("to"), "at": m.get("at"), "path": (m["path"] as Array).size() if m.has("path") else 0}])
		await do_move(level.hand.move)
		# Let cards glide and settle before asking again.
		var t0: float = level.time
		while level.time - t0 < 0.8:
			await process_frame
		if OS.get_environment("TUTORIAL_DEBUG") != "" and "loops" in level:
			print("     loops: %s" % [level.loops.map(func(lp): return [snappedf(lp["fade"], 0.1), level.inside(lp["points"]).map(func(c): return c.item["spec"])])])
	return done.call(level)


## As if nobody had reached a goal for 11 s, nor touched the table for 3 s.
func go_quiet() -> void:
	level.goal_at = level.time - BeltLevel.TUTORIAL_AFTER - 1.0
	level.last_touch = level.time - BeltLevel.TUTORIAL_QUIET - 1.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(int(OS.get_environment("TUTORIAL_SEED")) if OS.get_environment("TUTORIAL_SEED") != "" else 24)
	var only := OS.get_environment("TUTORIAL_ONLY")
	for g in GAMES:
		if only != "" and not (g["name"] as String).begins_with(only):
			continue
		level = load(g["script"]).new()
		root.add_child(level)
		await frames(10)
		var hand: TutorialHand = level.hand
		check(not hand.showing, "%s: no hand at the start" % g["name"])
		if g.has("ready"):   # optional: wait until the level has something for kids to do (customers walking up...)
			var t0: float = level.time
			while not g["ready"].call(level) and level.time - t0 < 40.0:
				await process_frame
			check(g["ready"].call(level), "%s: the level gets ready for the kids" % g["name"])
		go_quiet()
		await frames(3)
		check(hand.showing and not hand.move.is_empty(), "%s: the hand shows on level 1 after a quiet wait" % g["name"])
		var m: Dictionary = hand.move
		var pts: Array = m.get("path", [m.get("from", m.get("at", Vector2.ZERO))] + ([m["to"]] if m.has("to") else []))
		check(pts.all(func(p): return (p as Vector2).distance_to(BeltLevel.CENTRE) < BeltLevel.TABLE_R - 20.0),
			"%s: the hand stays on the table" % g["name"])
		await frames(40)
		check(hand.alpha > 0.5, "%s: it fades in" % g["name"])
		touch(5, BeltLevel.CENTRE + Vector2(0, 470), true)
		await frames(2)
		check(not hand.showing, "%s: a touch hides it" % g["name"])
		touch(5, BeltLevel.CENTRE + Vector2(0, 470), false)
		await frames(2)
		check(not hand.showing, "%s: it waits again after the touch" % g["name"])
		level.goal_reached()
		level.last_touch = level.time - 5.0
		await frames(3)
		# The guided round (BeltLevel.GUIDE_QUIET): while teaching, the next step shows at once; once taught, it waits.
		check(hand.showing == (not level._guide_taught()), "%s: right after a goal it waits again (unless still teaching)" % g["name"])
		check(await follow(g), "%s: doing only what the hand shows finishes level 1" % g["name"])
		var second: Callable = g["second"]
		if second.is_valid():
			second.call(level)
			await frames(3)
			go_quiet()
			await frames(5)
			check(not hand.showing, "%s: never on the second level" % g["name"])
		level.queue_free()
		await frames(2)
	print("tutorial checks: " + ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
