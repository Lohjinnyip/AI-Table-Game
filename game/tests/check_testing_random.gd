extends SceneTree
## Check: world 5's random rounds (fixed off). Run from the game folder:
##   godot --headless --path . --script res://tests/check_testing_random.gd
## Part 1: 150 random set-ups per round: each is fair (starts at 2 to 4 of 5, and the right pieces fix it), they
## differ, and round 2 is the subtler one (one wrong piece per wrong doll instead of a whole outfit).
## Part 2: six real rounds played with simulated touches: kids dress the doll with whatever helpful piece the shelf
## offers, until a test run dresses all five dolls right.
## Exits with code 1 if a check fails.

const TestFix := preload("res://scripts/level_testfix.gd")
const SETUPS := 150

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


func wait_until(cond: Callable, limit: float) -> bool:
	var start := Time.get_ticks_msec()
	while not cond.call():
		if (Time.get_ticks_msec() - start) * Engine.time_scale > limit * 1000.0:
			return false
		await process_frame
	return true


func carry(i: int, card: Card, to: Vector2) -> void:
	var from := card.position
	touch(i, from, true)
	drag(i, from.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(2)
	touch(i, to, false)


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)


func shelf_cards() -> Array:
	var out := []
	for c in level.shelf:
		if c != null and is_instance_valid(c) and c.state == "shelf":
			out.append(c)
	return out


func last_score() -> int:
	var n := 0
	for r in level.runs[-1]:
		if r:
			n += 1
	return n


func memory_of(weather: String) -> Array:
	var out := []
	for e in level.memory:
		if e["weather"] == weather:
			out.append(e["item"]["kind"])
	return out


## A shelf piece of `kind` (any colour). If none is there, a piece that wouldn't help is shown on a doll of its own
## right weather (one more right example never hurts) to make room, and the shelf refills. Null if none comes.
func shelf_card_of(kind: String) -> Card:
	for n in 40:
		for c in shelf_cards():
			if c.item["kind"] == kind:
				return c
		var spare: Card = null
		for c in shelf_cards():
			if not level.helps(c.item):
				spare = c
				break
		if spare == null:
			return null
		var keep: String = level.doll_weather
		tap(9, level.button_pos(Clothes.weather_of(spare.item)))
		var sid := spare.get_instance_id()
		await carry(1, spare, TestFix.DOLL)
		await wait_until(func(): return not is_instance_id_valid(sid), 3.0)
		tap(9, level.button_pos(keep))
		await wait_until(func(): return shelf_cards().size() == TestFix.SHELF_ANGLES.size(), 5.0)
	return null


## Runs the test (pull a lever) and waits for it to end.
func run_test() -> void:
	tap(3, level.lever_pos(0))
	await wait_until(func(): return level.phase != TestFix.Phase.RUN, 30.0)



## Like a kid: puts on the first shelf piece that would help (on a doll of its weather), until the robot would
## dress every day right. False if the shelf runs out of helpful pieces.
func teach_until_right() -> bool:
	for n in 12:
		if level.score_now() == TestFix.DAY_COUNT:
			return true
		var c: Card = null
		for s in shelf_cards():
			if level.helps(s.item):
				c = s
				break
		if c == null:
			await wait_until(func(): return shelf_cards().size() == TestFix.SHELF_ANGLES.size(), 5.0)
			for s in shelf_cards():
				if level.helps(s.item):
					c = s
					break
		if c == null:
			return false
		tap(2, level.button_pos(Clothes.weather_of(c.item)))
		var cid := c.get_instance_id()
		await carry(1, c, TestFix.DOLL)
		await wait_until(func(): return not is_instance_id_valid(cid), 3.0)
	return level.score_now() == TestFix.DAY_COUNT


func _initialize() -> void:
	seed(2026)   # the same random set-ups every run of this check
	Engine.time_scale = 8.0
	level = TestFix.new()
	root.add_child(level)
	await frames(5)

	# Part 1: many set-ups per round.
	var bad_per_doll := [0.0, 0.0, 0.0]
	for n in 3:
		var fair := 0
		var fallback := 0
		var starts := {}
		var missing := {}
		var looks := {}
		var wrong_dolls := 0
		var wrong_places := 0
		var all_three := 0
		for i in SETUPS:
			var r: Dictionary = level.make_round(n)
			if not r.has("missing"):
				fallback += 1
				continue
			var mem: Array[Dictionary] = level._start_memory(r)
			var s: int = level.score_now(mem, r["days"])
			starts[s] = true
			missing[r["missing"]] = true
			looks[str(r["missing"]) + str(r["days"])] = true
			var weathers := {}
			for w in r["days"]:
				weathers[w] = true
			if weathers.size() == 3:
				all_three += 1
			for b in level.wrong_slots(mem, r["days"]):
				if not b.is_empty():
					wrong_dolls += 1
					wrong_places += b.size()
			if s >= (1 if n == 2 else 2) and s <= (3 if n == 2 else 4) and level.setup_ok(r, n):
				fair += 1
		bad_per_doll[n] = float(wrong_places) / maxf(1.0, wrong_dolls)
		check(fallback == 0, "round %d: every roll found a fair set-up (%d fell back to the hand-picked one)" % [n + 1, fallback])
		check(fair == SETUPS - fallback, "round %d: all %d set-ups start where they should and the right pieces fix them (%d)" % [n + 1, SETUPS, fair])
		check(looks.size() >= SETUPS * 0.6, "round %d: set-ups differ (%d different of %d)" % [n + 1, looks.size(), SETUPS])
		check(missing.size() >= (3 if n == 0 else 7), "round %d: what the robot was never shown varies: %s" % [n + 1, str(missing.keys())])
		check(starts.size() >= 2, "round %d: the starting score varies: %s" % [n + 1, str(starts.keys())])
		if n > 0:
			check(all_three == SETUPS - fallback, "round %d: every set-up's days use all three weathers" % (n + 1))
	check(bad_per_doll[1] < bad_per_doll[0], "round 2 is subtler: %.1f wrong places per wrong doll, round 1 %.1f" % [bad_per_doll[1], bad_per_doll[0]])

	# Part 2: real rounds, played to the end.
	var played := 0
	var seen_days := {}
	for k in 6:
		level._done()   # a finished round moves on: medium, hard, then the top stage (stage 4) again and again
		await frames(3)
		var lo := 0 if level.top else 1 if level.variant == 2 else 2
		var start: int = level.score_now()
		seen_days[str(level.days)] = true
		await run_test()
		var first := last_score()
		var ok: bool = await teach_until_right()
		await run_test()
		if level.top:
			var miss: PackedStringArray = str(level.setup["missing"]).split(",")
			if miss.size() != 3:
				print("      top stage: missing %s (want three)" % level.setup["missing"])
				start = -1
		if start >= lo and start <= (3 if level.top else 4) and first == start and ok and level.phase == TestFix.Phase.DONE:
			played += 1
		else:
			print("      round %d: start %d, first run %d, taught right %s, runs %s" % [level.variant + 1, start, first, ok, level.runs])
	check(played == 6, "six real rounds (medium, hard, then the top stage 4 times: three pieces it never saw): kids fix them from the shelf, the robot dresses all five (%d)" % played)
	check(seen_days.size() >= 5, "real rounds have different days (%d different of 6)" % seen_days.size())

	print("testing random checks: ", "all passed" if failed == 0 else "%d failed" % failed)
	quit(1 if failed > 0 else 0)
