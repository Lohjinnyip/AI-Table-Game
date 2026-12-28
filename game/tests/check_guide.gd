extends SceneTree
## Check: the guided round, "How to play" (the user, 28 Dec 2026: "show the whole process but not the entire stage":
## the ghost hand shows each step, a kid does it, and once the robot has acted the kids get about 10 s to work it out
## before the hand hints; their picks: the hand shows and a kid does it, each step guided its own way, a world's
## first level only, the words only at the start). See BeltLevel.GUIDE_QUIET.
## For every game, with 1 and with 4 players, on level 1:
## - the first step shows by itself (nobody faking the wait), with "How to play" at every seat; a kid's touch counts
##   while the words show, and the words go away after a few seconds and don't come back;
## - a kid who does what the hand shows gets every next step shown without waiting for 10 s, until the level has
##   taught everything (_guide_taught());
## - after that the hand waits: nothing for 8 s after a goal;
## and on level 2 neither words nor hand.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_guide.gd
## GUIDE_ONLY="8 " runs one game. Exits with code 1 if a check fails. Seeded.

## Each game: its script (world 2: its first two levels' scripts) and how to go to level 2.
var GAMES := [
	{"name": "1 two cooks", "script": "res://scripts/level_rules.gd", "next": func(l): l._done()},
	{"name": "2 fruit shop", "script": "res://scripts/level_shop.gd", "second": "res://scripts/level_shop_more.gd"},
	{"name": "3 find the clues", "script": "res://scripts/level_clues.gd", "next": func(l): l._done()},
	{"name": "4 robot gardener", "script": "res://scripts/level_garden.gd", "next": func(l): l._done()},
	{"name": "5 dress for the weather", "script": "res://scripts/level_testfix.gd", "next": func(l): l._done()},
	{"name": "6 what comes next", "script": "res://scripts/game_next.gd", "next": _next_level},
	{"name": "7 learn by trying", "script": "res://scripts/game_trying.gd", "next": _next_level},
	{"name": "8 yes or no", "script": "res://scripts/game_questions.gd", "next": _next_level},
	{"name": "9 tiny helpers", "script": "res://scripts/game_helpers.gd", "next": _next_level},
	{"name": "10 pet show", "script": "res://scripts/game_mistakes.gd", "next": _next_level},
	{"name": "11 draw loops", "script": "res://scripts/game_groups.gd", "next": _next_level},
	{"name": "12 draw and guess", "script": "res://scripts/game_draw.gd", "next": _next_level},
	{"name": "13 critter hatchery", "script": "res://scripts/game_make.gd", "next": _next_level},
	{"name": "14 picnic", "script": "res://scripts/game_suggest.gd", "next": _next_level},
	{"name": "15 toy room", "script": "res://scripts/game_free.gd"},   # one level, no level 2
]
const STEP_WAIT := 30.0   # game seconds a next step may take to show (the robot may be busy that long)
const MAX_STEPS := 30

var failed := 0
var level: Node2D
var _words_again := false   # "How to play" came back after it went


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


## Waits (game time) until `cond` is true or `secs` pass. True if it came true.
func wait_for(cond: Callable, secs: float) -> bool:
	var t0: float = level.time
	while not cond.call() and level.time - t0 < secs:
		await process_frame
	return cond.call()


static func _next_level(l: Node2D) -> void:
	l.level_no += 1
	l.stage = ""
	l._start_level(l.level_no)


## Does what the hand shows, with finger 1 (one tap for a tap).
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


func _showing() -> bool:
	return level.hand.showing and not level.hand.move.is_empty()


## Level 1's guided round, as described at the top.
func check_level_1(what: String) -> void:
	_words_again = false
	var shown: bool = await wait_for(_showing, 40.0)
	check(shown, "%s: the first step shows by itself" % what)
	if not shown:
		print("   tutorial_on=%s taught=%s move=%s" % [level._tutorial_on(), level._guide_taught(), level._tutorial_move()])
		return
	check(not level._guide_taught(), "%s: it is teaching" % what)
	check(level.demo == "words" and level.banner.on, "%s: \"How to play\" shows" % what)
	var kid := BeltLevel.CENTRE + Vector2(0, 470)
	touch(5, kid, true)
	await frames(2)
	check(level._down.has(5), "%s: a kid's touch counts while the words show" % what)
	touch(5, kid, false)
	await frames(2)
	var steps := 0
	var stuck := false
	while not level._guide_taught() and steps < MAX_STEPS:
		if not await wait_for(func(): return _showing() or level._guide_taught() or not level._tutorial_on() and _level_1_over(), STEP_WAIT):
			stuck = true
			print("   no step: tutorial_on=%s hand_ready=%s move=%s" % [level._tutorial_on(), level._hand_ready(), level._tutorial_move()])
			break
		if level._guide_taught() or not _showing():
			break
		if OS.get_environment("GUIDE_DEBUG") != "":
			var m: Dictionary = level.hand.move
			print("   step %d at t=%.1f: %s" % [steps + 1, level.time, {"from": m.get("from"), "to": m.get("to"), "at": m.get("at"), "path": (m["path"] as Array).size() if m.has("path") else 0}])
		await do_move(level.hand.move)
		steps += 1
		var t0: float = level.time
		while level.time - t0 < 0.8:   # cards glide and settle
			_note_words()
			await process_frame
		_note_words()
	check(not stuck and (level._guide_taught() or _level_1_over()),
		"%s: doing what the hand shows, each step shows without a 10 s wait, until all is taught (%d steps)" % [what, steps])
	await wait_for(func(): return level.demo == "", BeltLevel.GUIDE_WORDS + 1.0)
	check(level.demo == "" and not level.banner.on and not _words_again, "%s: the words went and didn't come back" % what)
	await wait_for(func(): return level._tutorial_on() or _level_1_over(), STEP_WAIT)   # (the robot may be busy)
	if _level_1_over() or not level._tutorial_on():
		return
	# Taught: the hand waits again (nothing for 8 s after a goal, nobody touching).
	level.goal_reached()
	var t1: float = level.time
	var early := false
	while level.time - t1 < 8.0 and level._tutorial_on():
		early = early or (_showing() and level.time - level.goal_at < BeltLevel.TUTORIAL_AFTER)
		await process_frame
	check(not early, "%s: once taught, the hand waits after a goal" % what)


func _note_words() -> void:
	if level.demo == "" and level.banner.on:
		_words_again = true


func _level_1_over() -> bool:
	if "level_no" in level:
		return level.level_no > 1 or level.stage in ["level_done", "done"]
	if "phase" in level and "DONE" in level.Phase:
		return level.phase == level.Phase.DONE
	return false


## A later level: neither words nor hand, even with the table quiet for long.
func check_later(what: String) -> void:
	var t0: float = level.time
	var any := false
	while level.time - t0 < 6.0:
		level.goal_at = level.time - BeltLevel.TUTORIAL_AFTER - 1.0
		level.last_touch = level.time - BeltLevel.TUTORIAL_QUIET - 1.0
		any = any or level.banner.on or level.demo != "" or level.hand.showing
		await process_frame
	check(not any, "%s: no words and no hand" % what)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(28)
	BeltLevel.demos = true
	var only := OS.get_environment("GUIDE_ONLY")
	for players in [1, 4]:
		Players.setup(players, PI / 2.0)
		for g in GAMES:
			if only != "" and not (g["name"] as String).begins_with(only):
				continue
			var who := "%s, %dp" % [g["name"], players]
			level = load(g["script"]).new()
			root.add_child(level)
			await check_level_1("%s, level 1" % who)
			if g.has("next"):
				g["next"].call(level)
				await frames(3)
				await check_later("%s, level 2" % who)
			level.queue_free()
			await frames(2)
			if g.has("second"):
				level = load(g["second"]).new()
				root.add_child(level)
				await check_later("%s, level 2" % who)
				level.queue_free()
				await frames(2)
	print("guide checks: " + ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
