extends SceneTree
## Check: 1 to 4 players (docs/PLAYERS-PLAN.md). The seats (Players) and the "how many players?" pop-up (PlayerPicker).
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_players.gd
## Exits with code 1 if a check fails.

const CENTRE := Vector2(540, 540)

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


func touch(idx: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = p
	e.pressed = down
	root.push_input(e, true)


func _initialize() -> void:
	# ---- seats
	Players.reset()
	check(Players.count == 1 and is_equal_approx(Players.seats[0], PI / 2.0), "with nobody picked: one player at the bottom")
	for n in [1, 2, 3, 4]:
		for tap in [PI / 2.0, 0.3, -2.0, 3.0]:
			Players.setup(n, tap)
			var ok: bool = Players.count == n and Players.seats.size() == n
			ok = ok and absf(angle_difference(Players.seats[0], PI / 2.0)) < 0.001   # in the level: always the bottom
			ok = ok and absf(angle_difference(Players.table_seat(0), tap)) <= PI / 4.0 + 0.001   # on the table: the side nearest the tap
			ok = ok and absf(angle_difference(Players.turn, snappedf(Players.turn, PI / 2.0))) < 0.001   # square: whole quarter turns
			ok = ok and absf(angle_difference(PI / 2.0 + Players.turn, Players.table_seat(0))) < 0.001   # the turn takes one to the other
			for i in n:   # evenly spread, each slice centred on its seat and the slices covering the table once
				ok = ok and absf(angle_difference(Players.seats[i], PI / 2.0 + i * TAU / n)) < 0.001
				ok = ok and absf(angle_difference(Players.table_seat(i), Players.table_seat(0) + i * TAU / n)) < 0.001
				var s := Players.slice(i)
				ok = ok and is_equal_approx(s.y - s.x, TAU / n)
				ok = ok and Players.seat_of(CENTRE + Vector2.from_angle(Players.seats[i]) * 400.0) == i
				ok = ok and Players.seat_of(CENTRE + Vector2.from_angle(Players.seats[i] + 0.9 * PI / n) * 300.0) == i
				var up := Vector2.DOWN.rotated(Players.facing(i))   # a thing's "down" points at its player's edge
				ok = ok and up.dot(Vector2.from_angle(Players.seats[i])) > 0.999
			check(ok, "%d players, tapped at %.1f: seat 1 at the bottom of the turned game, seats evenly spread, slices and facing right" % [n, tap])
	Players.setup(1, 0.4)
	var turn_one := Players.can_turn()
	Players.setup(3, 0.4)
	check(turn_one and not Players.can_turn(), "the game can be turned by hand with 1 player, not with more")
	Players.setup(5, 0.0)
	check(Players.count == 4, "never more than 4 players")
	Players.setup(0, 0.0)
	check(Players.count == 1, "never fewer than 1 player")
	for n in [2, 3, 4]:
		Players.setup(n, 1.1)
		var ok := true
		for i in n:
			var ps := Players.spots(5, i, 400.0)
			ok = ok and ps.size() == 5
			for p in ps:
				ok = ok and Players.seat_of(p) == i and absf(p.distance_to(CENTRE) - 400.0) < 0.01
		check(ok, "%d players: spots() keeps each player's pile inside their own slice" % n)
	Players.setup(1, 0.0)
	var one := Players.spots(6, 0, 300.0)
	check(one.size() == 6 and one[0].distance_to(CENTRE + Vector2(0, 300)) < 0.01 and absf(Players.turn + PI / 2.0) < 0.001,
		"1 player: the game turns to face them, and spots() go all round the table from their seat")
	for n in [1, 2, 3, 4]:
		Players.setup(n, 0.0)
		for things in [0, 5, 6, 7, 12]:
			var sh := Players.share(things)
			var total := 0
			for x in sh:
				total += x
			if total != things or sh.max() - sh.min() > 1:
				check(false, "share(%d) for %d players: %s" % [things, n, sh])
	check(true, "share() deals things out evenly, nothing lost")

	# ---- the pop-up
	var picker := PlayerPicker.new()
	root.add_child(picker)
	var got := []
	picker.picked.connect(func(n, a): got.append([n, a]))
	await frames(2)
	var bs := picker.buttons()
	check(bs.size() == 16, "four sets of 1-2-3-4 buttons, one near each edge")
	var ok_layout := true
	for i in bs.size():
		var p: Vector2 = bs[i][0]
		ok_layout = ok_layout and p.distance_to(CENTRE) + PlayerPicker.BUTTON_R < 520.0
		for j in bs.size():
			if j != i:
				ok_layout = ok_layout and p.distance_to(bs[j][0]) > PlayerPicker.BUTTON_R * 2.0
		var down := Vector2.DOWN.rotated(bs[i][1])
		ok_layout = ok_layout and down.dot((p - CENTRE).normalized()) > 0.95   # upright for its own edge
	check(ok_layout, "buttons are on the table, don't overlap, and each faces its own edge")
	touch(0, bs[2][0], true)   # too soon: the finger that chose the game is still lifting
	touch(0, bs[2][0], false)
	await frames(2)
	check(picker.chosen == -1, "a tap in the first moment (the menu tap lifting) is ignored")
	await create_timer(PlayerPicker.FADE_IN).timeout
	touch(1, bs[6][0] + Vector2(40, 0), true)   # down on one button, up somewhere else: nothing
	touch(1, CENTRE, false)
	await frames(2)
	check(picker.chosen == -1, "sliding off a button picks nothing")
	var three: int = bs.map(func(b): return b[2]).find(3, 4)   # the "3" button in the right-hand set
	var at: Vector2 = bs[three][0]
	touch(2, at, true)
	touch(2, at, false)
	await frames(2)
	check(picker.chosen == 3, "tapping the 3 button picks 3 players")
	await create_timer(PlayerPicker.PICK_DELAY + 0.1).timeout
	check(got.size() == 1 and got[0][0] == 3 and absf(angle_difference(got[0][1], (at - CENTRE).angle())) < 0.001,
		"it tells the game 3 players, with seat 1 where the tap was")
	touch(3, bs[0][0], true)
	touch(3, bs[0][0], false)
	await create_timer(PlayerPicker.PICK_DELAY + 0.1).timeout
	check(got.size() == 1, "only the first pick counts")
	print("players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
