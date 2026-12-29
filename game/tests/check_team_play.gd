extends SceneTree
## Check: team play between tables (scripts/team.gd). Two tables in one run talk over this computer's own network
## (127.0.0.1, ports 47241 and 47242), so nothing goes out on the real network. Run from the game folder:
##   godot --headless --path . --script res://tests/check_team_play.gd
## Exits with code 1 if a check fails.

const GAME := "res://world_make.tscn"

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func wait(seconds: float) -> void:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame


## Waits until `cond` is true (at most `seconds`); says whether it came true.
func wait_for(cond: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if cond.call():
			return true
		await process_frame
	return cond.call()


func table(port: int) -> Team:
	var t := Team.new()
	root.add_child(t)
	t.use_ports(port, [47241, 47242, 47243] as Array[int])
	return t


## One star from `t`, without the wait between stars (a check doesn't play for real).
func star(t: Team) -> void:
	t._star_at = -10.0
	t._star()


func _initialize() -> void:
	OS.set_environment("TEAM_TEST", "1")
	var sfx := Sfx.new()
	root.add_child(sfx)
	var a := table(47241)
	var b := table(47242)
	await wait(0.3)
	check(a.table_id != b.table_id and a.table_id > 0, "each table has its own id")

	a._set_game(GAME)
	await wait(1.5)
	check(not a.visible and Team.size() <= 1 and a._team.size() == 1, "alone in a game: no jar")
	star(a)
	check(a.mine == 0, "alone, a goal puts no star in")

	b._set_game("res://world_draw.tscn")
	await wait(1.5)
	check(a._team.size() == 1 and not a.visible and not b.visible, "another table in a different game: still no jar")

	b._set_game(GAME)
	var met := await wait_for(func(): return a._team.size() == 2 and b._team.size() == 2, 3.0)
	check(met, "two tables in the same game find each other")
	await wait(0.1)
	check(a.visible and b.visible, "both show the jar")
	check(a.colour_of(a.table_id) == b.colour_of(a.table_id) and a.colour_of(a.table_id) != a.colour_of(b.table_id),
		"each table's stars have the same colour on both tables, and the two colours differ")

	star(a)
	star(a)
	star(b)
	var seen := await wait_for(func(): return a.total() == 3 and b.total() == 3, 3.0)
	check(seen, "stars from both tables land in both jars (3 = 2 + 1): a %d, b %d" % [a.total(), b.total()])
	check(a._order.size() == 3 and b._order.size() == 3, "both jars hold 3 stars")
	check(a._order.count(a.table_id) == 2 and b._order.count(a.table_id) == 2, "2 of them in the first table's colour")

	a._star_at = a._clock
	a._star()
	check(a.mine == 2, "two goals at once make one star (no flood of stars)")

	var tadas := Sfx.recent.count("tada")
	var guard := 0
	while a.total() < Team.JAR_FULL - 1 and guard < 40:   # one star at a time, once both tables agree (no overshoot)
		star(a if guard % 2 == 0 else b)
		guard += 1
		await wait_for(func(): return a.total() == b.total(), 3.0)
	await wait_for(func(): return a.total() == Team.JAR_FULL - 1 and b.total() == Team.JAR_FULL - 1, 3.0)
	check(a._full_t < 0.0 and b._full_t < 0.0, "19 stars: not full yet")
	star(b)
	var full := await wait_for(func(): return a._full_t >= 0.0 and b._full_t >= 0.0, 3.0)
	check(full, "the 20th star fills the jar on both tables")
	check(a.jar == 1 and b.jar == 1, "both start jar 2 (a %d, b %d)" % [a.jar, b.jar])
	check(Sfx.recent.count("tada") >= tadas + 2, "both play the 'tada'")
	star(a)
	check(a.mine == 0, "no stars while the full jar glows")
	var emptied := await wait_for(func(): return a._full_t < 0.0 and a._order.is_empty() and b._order.is_empty(),
		Team.FULL_SECONDS + 2.0)
	check(emptied, "then the jar empties for the next one")
	star(a)
	await wait_for(func(): return b.total() == 1, 3.0)
	check(a.total() == 1 and b.total() == 1 and a.jar == 1 and b.jar == 1, "the next jar fills from 1")

	var tadas2 := Sfx.recent.count("tada")
	var c := table(47243)
	c._set_game(GAME)
	var caught := await wait_for(func(): return c.jar == 1 and c._team.size() == 3, 3.0)
	check(caught, "a table that joins later catches up with the team's jar")
	await wait_for(func(): return c.total() == 1, 2.0)
	check(c.total() == 1 and c._full_t < 0.0 and Sfx.recent.count("tada") == tadas2,
		"it shows the team's stars, without a celebration")
	check(a._team.size() == 3 and b._team.size() == 3, "three tables make one team")

	c._udp.put_packet("hello|1|2".to_utf8_buffer())   # junk on the port is ignored
	c._udp.set_dest_address("127.0.0.1", 47241)
	c._udp.put_packet("aitt1|x|y|z".to_utf8_buffer())
	await wait(0.5)
	check(a._team.size() == 3, "junk packets are ignored")

	b._set_game("")
	c._set_game("")
	var gone := await wait_for(func(): return a._team.size() == 1 and not a.visible, Team.GONE_AFTER + 2.0)
	check(gone, "the others go back to the menu: the jar hides")
	await wait(0.3)
	check(not a.visible and a._drawn == null, "hidden: nothing drawn")

	print("team play checks: all passed" if failed == 0 else "team play checks: %d failed" % failed)
	quit(1 if failed > 0 else 0)
