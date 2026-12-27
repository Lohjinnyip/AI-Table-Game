extends SceneTree
## Check: game 6, "What comes next?", stays put (the user, 24 Dec 2026: small kids relay shapes through the middle).
## For 1 to 4 players: a shape let go on open table stays where it was let go (still, even with the ring turning), its
## home gets a fresh one at once (every kid keeps every shape), anyone can pick it up again and put it on the glowing
## wagon; let go on the robot or past the track it is nudged off them (never taken for a drop on a wagon); let go back
## on a home it goes home; at most RESTING_MAX lie about; a new level clears them.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_next_stay.gd
## Exits with code 1 if a check fails. Seeded.

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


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


## A finger picks up whatever is at `from`, carries it to `to` and lets go there.
func carry(from: Vector2, to: Vector2) -> void:
	touch(1, from, true)
	await frames(1)
	drag(1, from.lerp(to, 0.5))
	await frames(1)
	drag(1, to)
	await frames(1)
	touch(1, to, false)
	await frames(2)


## Every seat still has one card of every dealt shape at home.
func full_sets() -> bool:
	var seats: int = maxi(1, Players.count)
	for s in seats:
		for k in level.deal:
			var n: int = level.cards.filter(func(c): return c.item["kind"] == k and is_instance_valid(c) \
				and (level.homes.is_empty() or level.homes[int(c.belt_angle)][2] == s)).size()
			if n < 1:
				return false
	return true


## A spot on open table in seat 0's reach: not on a home, not on the robot, inside the track.
func open_spot() -> Vector2:
	var C := BeltLevel.CENTRE
	if Players.count == 1:
		return C + Vector2(0, 150)
	return C + Vector2.from_angle(Players.seats[0] + PI / Players.count) * 250.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(61)
	var C := BeltLevel.CENTRE
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = load("res://scripts/game_next.gd").new()
		root.add_child(level)
		await frames(3)
		var tag := "%d player%s" % [n, "" if n == 1 else "s"]
		var cards_before: int = level.cards.size()
		var spot := open_spot()
		check(not level._near_home(spot), "%s: the test spot is open table" % tag)

		# Let go on open table: it stays, and its home gets a fresh one.
		var want: String = level.patterns[level.pattern_i][level.next_i % (level.patterns[level.pattern_i] as Array).size()]
		var c: Card = null
		for k in level.cards:
			if k.item["kind"] == want and (level.homes.is_empty() or level.homes[int(k.belt_angle)][2] == 0):
				c = k
				break
		await carry(c.position, spot)
		await frames(30)
		check(c in level.resting and not c in level.cards and c.target_pos.distance_to(spot) < 1.0,
			"%s: a shape let go on open table stays where it was let go" % tag)
		check(level.cards.size() == cards_before and full_sets(), "%s: its home gets a fresh one (every kid keeps every shape)" % tag)
		check(c in level._grabbable(), "%s: anyone can pick it up again" % tag)
		await frames(150)
		check(c.position.distance_to(spot) < 3.0 and c.target_pos.distance_to(spot) < 1.0,
			"%s: it stays still (the ring turns, it doesn't)" % tag)

		# Anyone picks it up again and puts it on the glowing wagon.
		var at_wagon: int = level.next_i
		await carry(c.position, level.wagon_pos(level.next_i))
		check(level.next_i == at_wagon + 1 and not c in level.resting, "%s: picked up again, it fills the glowing wagon" % tag)
		check(full_sets() and level.cards.size() == cards_before, "%s: ...and nothing is missing at home" % tag)

		# Let go on the robot: nudged off it. Past the track: nudged inside it, never a drop on a wagon.
		var a: Card = level.cards[0]
		await carry(a.position, C + Vector2(3, 2))
		check(a in level.resting and a.target_pos.distance_to(C) >= level.REST_IN - 0.5, "%s: let go on the robot, it is nudged off" % tag)
		var b: Card = level.cards[1]
		var filled: int = level.next_i
		await carry(b.position, C + Vector2.from_angle(PI * 0.62) * 470.0)
		check(b in level.resting and b.target_pos.distance_to(C) <= level.REST_OUT + 0.5 \
			and b.target_pos.distance_to(level.wagon_pos(level.next_i)) > level.DROP_R and level.next_i == filled,
			"%s: let go past the track, it rests inside it (not on a wagon)" % tag)

		# Let go back on a home: it goes home.
		var h: Card = level.cards[2]
		var home: Vector2 = level.home_pos(h)
		await carry(h.position, home + Vector2(20, 10))
		await frames(20)
		check(h in level.cards and not h in level.resting, "%s: let go back on its home, it goes home" % tag)
		var r: Card = level.resting[0]
		await carry(r.position, level.home_pos(level.cards[3]) + Vector2(10, 0))
		await frames(20)
		check(not r in level.resting and (not is_instance_valid(r) or r.tweened), "%s: a resting shape let go on a home goes home" % tag)

		# At most RESTING_MAX lie about; the oldest goes home.
		for i in 9:
			var k: Card = level.cards[i % level.cards.size()]
			level.pause = 0.0
			await carry(k.position, C + Vector2.from_angle(0.7 * i) * 150.0)
		check(level.resting.size() == level.RESTING_MAX, "%s: at most %d lie about (%d)" % [tag, level.RESTING_MAX, level.resting.size()])
		check(full_sets(), "%s: and every kid still has every shape" % tag)

		# A new level clears them.
		level.level_no = 2
		level._start_level(2)
		await frames(2)
		check(level.resting.is_empty(), "%s: a new level clears the resting shapes" % tag)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 6 stays-put checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
