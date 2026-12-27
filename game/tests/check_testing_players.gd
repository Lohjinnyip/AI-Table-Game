extends SceneTree
## Check: world 5, dress for the weather, with 1 to 4 players (docs/PLAYERS-PLAN.md). For each count, and the game
## turned as the picker turns it for a few tap angles: everything fits and stays clear (windows, lamps, levers, the
## shelf, the dolls and their buttons, the part lights, the robot's memory, the house buttons, the table's edge).
## 2 to 4 players ("same corner each", "a doll for each kid"): every kid has the same corner in their own slice,
## upright for them (a lever, three clothes, their own doll with three weather buttons, a part light), with a useful
## piece in it; a piece flicked from a kid's shelf lands on their own doll; a piece passed from another kid's shelf
## counts for the kid whose doll it goes on; after the first test the robot only tests again once every kid's light
## is lit; and a round played by the kids, each dressing their own doll, gets done.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_testing_players.gd
## Exits with code 1 if a check fails. Seeded.

const TestFix := preload("res://scripts/level_testfix.gd")
const TAPS := [PI / 2.0, 0.4, 2.3, -1.9]   # where seat 1's kid tapped the count (the game turns to face them)

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


## Touches are given in the level's own frame and turned to the screen, as a real finger would be.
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


func wait_until(cond: Callable, limit: float) -> bool:
	var start := Time.get_ticks_msec()
	while not cond.call():
		if (Time.get_ticks_msec() - start) * Engine.time_scale > limit * 1000.0:
			return false
		await process_frame
	return true


## Game time passes by at least `t` seconds.
func game_wait(t: float) -> void:
	var t0: float = level.time
	while level.time - t0 < t:
		await process_frame


func carry(i: int, card: Card, to: Vector2) -> void:
	var from := card.position
	touch(i, from, true)
	drag(i, from.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(2)
	touch(i, to, false)


## A quick throw: the finger moves a short way fast toward `to` and lets go (the card is still far from it).
func flick(i: int, card: Card, to: Vector2) -> void:
	var from := card.position
	var dir := (to - from).normalized()
	touch(i, from, true)
	await game_wait(0.12)
	for k in range(1, 5):
		await game_wait(1.0 / 60.0)
		drag(i, from + dir * 30.0 * k)
	touch(i, from + dir * 120.0, false)


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)


func shelf_cards(seat := -1) -> Array:
	var out := []
	for j in level.shelf.size():
		var c = level.shelf[j]
		if c != null and is_instance_valid(c) and c.state == "shelf" and (seat < 0 or level.shelf_seat[j] == seat):
			out.append(c)
	return out


func last_score() -> int:
	var n := 0
	for r in level.runs[-1]:
		if r:
			n += 1
	return n


func make_level(n: int, tap_angle: float, fixed := true) -> void:
	Players.setup(n, tap_angle)
	BeltLevel.shared_turn = Players.turn   # as the wiring does: the game turns so seat 1 is at the bottom
	level = TestFix.new()
	level.fixed = fixed
	root.add_child(level)
	await frames(5)


func end_level() -> void:
	level.queue_free()
	await frames(2)


## Everything that must stay clear of everything else: [centre, radius, name] circles, plus the windows (rectangles,
## checked by window_gap).
func layout_clashes() -> Array:
	var spots := []
	for i in level.lever_spots.size():
		spots.append([level.lever_pos(i), TestFix.LEVER_HIT, "lever %d" % i])
	for i in level.shelf_spots.size():
		spots.append([level.shelf_pos(i), TestFix.SLOT_R, "shelf %d" % i])
	for seat in level.doll_count():
		spots.append([level.doll_pos(seat), level.doll_r() * 1.1, "doll %d" % seat])
		for w in Clothes.WEATHERS:
			spots.append([level.button_pos(w, seat), level.button_r(), "button %s %d" % [w, seat]])
		if level.ring:
			spots.append([level.light_pos(seat), Players.LIGHT_R, "light %d" % seat])
	for w in Clothes.WEATHERS:
		spots.append([level.memory_sign_pos(w), 18.0 if level.ring else 22.0, "memory sign " + w])
	spots.append([TestFix.CENTRE, Robot.BODY_R, "robot"])
	for row in TestFix.LAMP_ROWS:
		for i in TestFix.DAY_COUNT:
			spots.append([level.lamp_pos(row, i), 10.0, "lamp %d/%d" % [row, i]])
	if level.ring or is_equal_approx(level.board_turn, 0.0):   # 1 player turned by hand: the house buttons were never planned round
		for h in level.house_spots():
			spots.append([h, HomeButton.R, "house"])
	var out := []
	for i in spots.size():
		if (spots[i][0] as Vector2).distance_to(TestFix.CENTRE) + spots[i][1] > TestFix.TABLE_R - 2.0:
			out.append(spots[i][2] + " off the table")
		for j in range(i + 1, spots.size()):
			var lamps: bool = (spots[i][2] as String).begins_with("lamp") and (spots[j][2] as String).begins_with("lamp")
			if not lamps and (spots[i][0] as Vector2).distance_to(spots[j][0]) < spots[i][1] + spots[j][1]:
				out.append(spots[i][2] + " / " + spots[j][2])
		if level.ring:   # 1 player: check_testing checks the row of windows
			for d in TestFix.DAY_COUNT:
				if level.window_gap(d, spots[i][0]) < spots[i][1]:
					out.append(spots[i][2] + " / window %d" % d)
	if level.ring:
		for a in TestFix.DAY_COUNT:
			for b in range(a + 1, TestFix.DAY_COUNT):
				if level.day_pos(a).distance_to(level.day_pos(b)) < 2.0 * (TestFix.WINDOW / 2.0 + Vector2(18, 18)).length() * level.day_scale:
					out.append("window %d / window %d" % [a, b])
	return out


## Whether a round thing at `p` of radius `r` lies wholly in seat `seat`'s slice.
func in_slice(p: Vector2, r: float, seat: int) -> bool:
	var side := (p - TestFix.CENTRE).normalized().orthogonal() * r
	return Players.seat_of(p) == seat and Players.seat_of(p + side) == seat and Players.seat_of(p - side) == seat


## The kids play: test, then (2 to 4 players) every kid dresses their own doll: for a weather the robot gets wrong,
## with a useful piece (from their own shelf, else passed from anyone's), else any piece of theirs; then a kid pulls
## their lever. 1 player: as ever, one useful piece at a time. True when it is done.
func play_round(n: int) -> Dictionary:
	var used := {}
	var kid := 0
	for turn in 16:
		tap(3, level.lever_pos(kid))   # each kid pulls their own lever in turn
		await wait_until(func(): return level.phase != TestFix.Phase.RUN, 40.0)
		if level.phase == TestFix.Phase.DONE:
			return {"done": true, "used": used}
		if level.wrong_weathers().is_empty():
			continue
		for seat in (range(n) if n > 1 else [0]):
			var useful: Array = shelf_cards(seat).filter(func(c): return level.helps(c.item))
			if useful.is_empty():
				useful = level._grabbable().filter(func(c): return level.helps(c.item))
			var c: Card = null
			if not useful.is_empty():
				c = useful[0]
				var w := Clothes.weather_of(c.item)
				if level.doll_weathers[seat] != w:
					tap(2, level.button_pos(w, seat))
			elif n > 1 and not shelf_cards(seat).is_empty():
				c = shelf_cards(seat)[0]   # nothing useful left: any piece still counts as their part
			if c == null:
				continue
			var cid := c.get_instance_id()
			await carry(1, c, level.doll_pos(seat))   # (a piece from across the table: handed on through the middle)
			await wait_until(func(): return not is_instance_id_valid(cid), 3.0)
			used[seat] = true
			await game_wait(0.2)
		kid = (kid + 1) % n
		await game_wait(TestFix.REFILL_SECONDS + 0.2)
	return {"done": level.phase == TestFix.Phase.DONE, "used": used}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(2026)
	Engine.time_scale = 8.0
	for n in range(1, 5):
		for tap_angle in TAPS:
			await make_level(n, tap_angle)
			var name := "%d player%s, tapped at %.1f" % [n, "" if n == 1 else "s", tap_angle]
			var clashes := layout_clashes()
			check(clashes.is_empty(), name + ": the layout is clear " + str(clashes))
			if n == 1:
				check(not level.ring and level.shelf_spots.size() == TestFix.SHELF_ANGLES.size() and level.lever_spots.size() == 2
					and Array(level.day_angles) == TestFix.DAY_ANGLES and level.day_r == TestFix.DAY_R,
					name + ": the 1-player layout, as ever")
			else:
				var seats_ok := true
				var shelves := []
				for seat in n:
					var mine := range(level.shelf_spots.size()).filter(func(j): return level.shelf_seat[j] == seat)
					shelves.append(mine.size())
					seats_ok = seats_ok and mine.size() == 3 and in_slice(level.lever_pos(seat), TestFix.LEVER_HIT, seat)
					seats_ok = seats_ok and in_slice(level.doll_pos(seat), level.doll_r() * 1.4, seat) and in_slice(level.light_pos(seat), Players.LIGHT_R, seat)
					for w in Clothes.WEATHERS:
						seats_ok = seats_ok and in_slice(level.button_pos(w, seat), level.button_r(), seat)
					for j in mine:
						seats_ok = seats_ok and in_slice(level.shelf_pos(j), TestFix.SLOT_R, seat)
				check(level.lever_spots.size() == n and level.doll_count() == n and seats_ok,
					name + ": every kid has a lever, three clothes, a doll with its buttons and a light in their own slice " + str(shelves))
				# The same corner each: every corner is the bottom kid's corner turned (at most a little round its seat).
				var same := true
				for seat in n:
					var t: float = level.corner_turn[seat]
					same = same and absf(angle_difference(t, Players.facing(seat))) <= deg_to_rad(TestFix.CORNER_NUDGE) + 0.001
					same = same and level.doll_pos(seat).is_equal_approx(TestFix.CENTRE + TestFix.CORNER_DOLL.rotated(t))
					same = same and level.lever_pos(seat).is_equal_approx(TestFix.CENTRE + TestFix.CORNER_LEVER.rotated(t))
					for k in 3:
						same = same and level.button_pos(Clothes.WEATHERS[k], seat).is_equal_approx(TestFix.CENTRE + TestFix.CORNER_BUTTONS[k].rotated(t))
				check(same, name + ": every kid has the same corner")
				var upright := true
				var useful := true
				for j in level.shelf.size():
					var c = level.shelf[j]
					upright = upright and c != null and is_equal_approx(c.target_rot, level.corner_turn[level.shelf_seat[j]])
				for seat in n:
					useful = useful and shelf_cards(seat).any(func(c): return level.helps(c.item))
				check(upright, name + ": every shelf piece lies upright for its kid")
				check(useful, name + ": every kid has a useful piece in front of them")
			await end_level()

	# 3 players: a flick from a kid's shelf lands on their own doll; a piece passed from another kid's shelf counts for
	# the kid whose doll it goes on; after the first test, the robot waits until every kid's light is lit.
	Engine.time_scale = 1.0
	await make_level(3, PI / 2.0)
	tap(2, level.lever_pos(0))   # the first test: any lever
	await wait_until(func(): return level.phase == TestFix.Phase.READY and not level.runs.is_empty(), 40.0)
	var c0: Card = shelf_cards(0)[0]
	var c0id := c0.get_instance_id()
	var slot0 := Clothes.slot_of(c0.item)
	await flick(1, c0, level.doll_pos(0))
	await wait_until(func(): return not is_instance_id_valid(c0id), 3.0)
	check(not is_instance_id_valid(c0id) and level.worns[0].has(slot0) and level.part_in == [true, false, false],
		"3 players: a piece flicked from kid 1's shelf lands on their own doll, and lights their light")
	tap(2, level.lever_pos(1))
	await game_wait(0.5)
	check(level.phase == TestFix.Phase.READY and level.lights_hint > 0.0,
		"3 players: a lever pulled before every light is lit: the robot waits, the unlit lights glow")
	var c1: Card = shelf_cards(0)[0] if not shelf_cards(0).is_empty() else shelf_cards(2)[0]
	var c1id := c1.get_instance_id()
	await carry(1, c1, level.doll_pos(1))   # passed across to kid 2's doll
	await wait_until(func(): return not is_instance_id_valid(c1id), 3.0)
	check(level.part_in == [true, true, false], "3 players: a piece passed to kid 2's doll counts for kid 2")
	var c2: Card = shelf_cards(2)[0]
	var c2id := c2.get_instance_id()
	await carry(1, c2, level.doll_pos(2))
	await wait_until(func(): return not is_instance_id_valid(c2id), 3.0)
	tap(2, level.lever_pos(2))
	await game_wait(0.3)
	check(level.phase == TestFix.Phase.RUN and level.part_in == [false, false, false],
		"3 players: every light lit: the lever starts the test, and the lights go out for the next one")
	await end_level()
	Engine.time_scale = 8.0

	# A whole round with each count, the kids taking turns from their own shelves (hand-picked and random rounds).
	for n in range(1, 5):
		for fixed in [true, false]:
			await make_level(n, TAPS[n - 1], fixed)
			var r: Dictionary = await play_round(n)
			check(r["done"], "%d player%s (%s round): every kid dressing their own doll, the kids get it done (dolls used: %s)"
				% [n, "" if n == 1 else "s", "hand-picked" if fixed else "random", str(r["used"].keys())])
			await end_level()

	Players.reset()
	BeltLevel.shared_turn = 0.0
	print("testing players checks: " + ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
