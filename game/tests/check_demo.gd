extends SceneTree
## Check: the demo, "How to play" (the user, 28 Dec 2026: at the start, show "Tutorial" (the words became "How to
## play"), then "show how to play the game first with the ghost hand, then let the player play"; their picks: the hand
## really plays one move, before every new level but not the repeating top stage, and nobody can skip it).
## For every game and every level, with 1 and with 4 players:
## - the demo starts by itself as the level opens, and the banner shows;
## - the hand's move stays on the table, and a drag really picks its thing up (a show-only move doesn't);
## - a kid's touch during the demo is not listened to, and once the demo ends a new touch is;
## - the demo ends, and the top stage (or world 2's stage 6) plays without one. Game 15 has one level and no top
##   stage: starting that level again (after a win) has no demo either.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_demo.gd
## DEMO_ONLY="8 " runs one game. Exits with code 1 if a check fails. Seeded.

## Each game: its script, and how to go to its next level ("next", a callable taking the level). After the levels
## ("levels" of them), one more "next" is the top stage, which must have no demo. World 2's levels are scripts of
## their own ("world").
var GAMES := [
	{"name": "1 two cooks", "script": "res://scripts/level_rules.gd", "levels": 3, "next": func(l): l._done()},
	{"name": "2 fruit shop", "world": ["res://scripts/level_shop.gd", "res://scripts/level_shop_more.gd",
		"res://scripts/level_shop_rule.gd", "res://scripts/level_drive.gd", "res://scripts/level_weather.gd"]},
	{"name": "3 find the clues", "script": "res://scripts/level_clues.gd", "levels": 3, "next": func(l): l._done()},
	{"name": "4 robot gardener", "script": "res://scripts/level_garden.gd", "levels": 3, "next": func(l): l._done()},
	{"name": "5 dress for the weather", "script": "res://scripts/level_testfix.gd", "levels": 3, "next": func(l): l._done()},
	{"name": "6 what comes next", "script": "res://scripts/game_next.gd", "levels": 3, "next": _next_level},
	{"name": "7 learn by trying", "script": "res://scripts/game_trying.gd", "levels": 3, "next": _next_level},
	{"name": "8 yes or no", "script": "res://scripts/game_questions.gd", "levels": 3, "next": _next_level},
	{"name": "9 tiny helpers", "script": "res://scripts/game_helpers.gd", "levels": 3, "next": _next_level},
	{"name": "10 pet show", "script": "res://scripts/game_mistakes.gd", "levels": 3, "next": _next_level},
	{"name": "11 draw loops", "script": "res://scripts/game_groups.gd", "levels": 3, "next": _next_level},
	{"name": "12 draw and guess", "script": "res://scripts/game_draw.gd", "levels": 3, "next": _next_level},
	{"name": "13 critter hatchery", "script": "res://scripts/game_make.gd", "levels": 3, "next": _next_level},
	{"name": "14 picnic", "script": "res://scripts/game_suggest.gd", "levels": 3, "next": _next_level},
	{"name": "15 toy room", "script": "res://scripts/game_free.gd", "levels": 1, "next": _next_level,
		"after": "its level again"},
]

var failed := 0
var level: Node2D
var _pressed := 0
var _picked := false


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


## The next level of a game in the outer ring (after the last: the top stage, as PlayLevel does).
static func _next_level(l: Node2D) -> void:
	if l.level_no < l.level_count():
		l.level_no += 1
		l.stage = ""
		l._start_level(l.level_no)
	else:
		l._after_last()


func _on_pressed(_p: Vector2) -> void:
	_pressed += 1
	var t: Dictionary = level.touches.get(BeltLevel.DEMO_TOUCH, {})
	_picked = not t.is_empty() and t["card"] != null


## Waits (game time) until `cond` is true or `secs` pass. True if it came true.
func wait_for(cond: Callable, secs: float) -> bool:
	var t0: float = level.time
	while not cond.call() and level.time - t0 < secs:
		await process_frame
	return cond.call()


## One level: its demo plays as described at the top.
func check_demo(what: String) -> void:
	_pressed = 0
	_picked = false
	var started: bool = await wait_for(func(): return level.demo == "play", 12.0)
	check(started, "%s: the demo starts" % what)
	if not started:
		print("   demo=%s hand_ready=%s move=%s" % [level.demo, level._hand_ready(), level._demo_move()])
		return
	await frames(20)
	check(level.banner.on and level.banner.a > 0.3, "%s: \"How to play\" shows" % what)
	var m: Dictionary = level.hand.move
	var pts: Array = m.get("path", [m.get("from", m.get("at", Vector2.ZERO))] + ([m["to"]] if m.has("to") else []))
	check(pts.all(func(p): return (p as Vector2).distance_to(BeltLevel.CENTRE) < BeltLevel.TABLE_R - 20.0),
		"%s: the hand stays on the table" % what)
	var kid := BeltLevel.CENTRE + Vector2(0, 470)
	touch(5, kid, true)
	await frames(2)
	check(not level.touches.has(5) and not level._down.has(5), "%s: a kid's touch waits during the demo" % what)
	touch(5, kid, false)
	var ended: bool = await wait_for(func(): return level.demo == "", 15.0)
	check(ended, "%s: the demo ends" % what)
	if m.get("show_only", false):
		check(_pressed == 0, "%s: a show-only move touches nothing" % what)
	else:
		check(_pressed == 1, "%s: the hand really touched the table once" % what)
		if m.has("from") and not m.has("carry"):
			check(_picked, "%s: its drag really picked the thing up" % what)
	check(not level.touches.has(BeltLevel.DEMO_TOUCH), "%s: the demo's touch has lifted" % what)
	touch(6, kid, true)
	await frames(2)
	check(level._down.has(6), "%s: after the demo a kid's touch counts" % what)
	touch(6, kid, false)
	await frames(2)


func check_no_demo(what: String) -> void:
	var t0: float = level.time
	var any := false
	while level.time - t0 < 6.0:
		any = any or level.demo != ""
		await process_frame
	check(not any, "%s: no demo" % what)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(28)
	BeltLevel.demos = true
	var only := OS.get_environment("DEMO_ONLY")
	for players in [1, 4]:
		Players.setup(players, PI / 2.0)
		for g in GAMES:
			if only != "" and not (g["name"] as String).begins_with(only):
				continue
			var who := "%s, %dp" % [g["name"], players]
			if g.has("world"):
				var paths: Array = g["world"]
				for i in paths.size() + 1:
					level = load(paths[mini(i, paths.size() - 1)]).new()
					if i == paths.size():
						level.hard = true
					root.add_child(level)
					level.hand.pressed.connect(_on_pressed)
					if i < paths.size():
						await check_demo("%s, level %d" % [who, i + 1])
					else:
						await check_no_demo("%s, stage 6" % who)
					level.queue_free()
					await frames(2)
				continue
			level = load(g["script"]).new()
			root.add_child(level)
			level.hand.pressed.connect(_on_pressed)
			for n in g["levels"]:
				if n > 0:
					g["next"].call(level)
				await check_demo("%s, level %d" % [who, n + 1])
			g["next"].call(level)
			await check_no_demo("%s, %s" % [who, g.get("after", "top stage")])
			level.queue_free()
			await frames(2)
	print("demo checks: " + ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
