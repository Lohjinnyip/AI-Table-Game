extends SceneTree
## Check: game 8, "Yes or no?", stays put (the user, 24 Dec 2026: kids are small and the table is big, so a thing let
## go on open table stays there for anyone to pick up and carry on). A stone or an animal let go on open water stays
## where it was let go, nudged off the paths; let go on its home it goes home; on a fork or a pool it works as before.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_questions_stay.gd
## Exits with code 1 if a check fails. Seeded.

const CENTRE := Vector2(540, 540)

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


func stone(q: String) -> Node2D:
	for s in level.stones:
		if s.kind == q:
			return s
	return null


## A kid carries piece c to p and lets go.
func carry(c: Node2D, p: Vector2) -> void:
	c.state = "held"
	c.target_pos = p
	level._drop(c, -1)
	level._play_step(0.0)


func new_level(n: int, lv: int) -> void:
	if level != null:
		level.queue_free()
		await frames(2)
	Players.setup(n, PI / 2.0)
	level = load("res://scripts/game_questions.gd").new()
	root.add_child(level)
	await frames(3)
	level.level_no = lv
	level.stage = ""
	level._start_level(lv)
	level._play_step(0.0)


func _initialize() -> void:
	seed(824)

	# Level 1, 1 player: a stone let go on open water stays there.
	await new_level(1, 1)
	var want: String = level.splitter([level.pools[0][1]], [level.pools[1][1]])
	var s: Node2D = stone(want)
	var open := Vector2(720, 300)
	carry(s, open)
	check(s.target_pos == open and s.slot == -1 and s in level.resting, "a stone let go on open water stays where it was let go")
	check(s in level._grabbable(), "...and anyone can pick it up again")
	check(not level.all_forks_full() and not level.swimming, "...it isn't on the fork, so nothing swims")
	level.swims = 1   # (after the first swim: before it, the guided round shows how with another stone, not which)
	var hand: Dictionary = level._tutorial_move()
	check(not hand.is_empty() and (hand["from"] as Vector2).distance_to(s.position) < 1.0 and hand["card"] == s,
		"the tutorial hand fetches the right stone from where it rests")

	# Relay: carried on from there to the fork, it goes on.
	carry(s, level.stone_pos("root"))
	check(level.forks["root"]["stone"] == s and s not in level.resting, "carried on to the fork, it goes on as before")

	# Let go on a channel: it rests nearby, off the path.
	var s2: Node2D = level.stones[0] if level.stones[0] != s else level.stones[1]
	carry(s2, Vector2(540, 330))   # the cave's channel
	check(s2 in level.resting and s2.target_pos.distance_to(Vector2(540, 330)) > 40.0 and level.spot_clear(s2.target_pos, level.STONE_R, 1),
		"let go on a channel, it is nudged off the path (an animal swimming there is never hidden)")

	# Let go near its home: it goes home.
	carry(s2, s2.home + Vector2(20, -15))
	check(s2 not in level.resting and s2.target_pos == s2.home, "let go on its own tray spot, it goes home")

	# Many let go on one spot: none lie on top of each other.
	for st in level.stones:
		if level.forks["root"]["stone"] != st:
			carry(st, Vector2(300, 760))
	var apart := true
	for a in level.resting:
		for b in level.resting:
			if a != b and a.target_pos.distance_to(b.target_pos) < 2.0 * level.STONE_R:
				apart = false
	check(level.resting.size() == 4 and apart, "four stones let go on the same spot rest side by side, not on each other")

	# Off the table: home.
	var s3: Node2D = level.resting[0]
	carry(s3, Vector2(540, -40))
	check(s3 not in level.resting and s3.target_pos == s3.home, "let go off the table, it goes home")

	# A new level starts with nothing lying about.
	level._start_level(2)
	level._play_step(0.0)
	check(level.resting.is_empty() and level.rest_at.is_empty(), "a new level starts with nothing lying about")

	# Level 3, 1 player: the animals wait near the bottom, in reach; one let go on open water stays.
	await new_level(1, 3)
	var near := true
	for h in level.example_home:
		near = near and (h as Vector2).distance_to(Vector2(540, 1040)) <= 540.0 and h.y > CENTRE.y
	check(near, "level 3, 1 player: the animals wait in the bottom half, in reach of the kid")
	var e: Node2D = level.examples[0]
	carry(e, Vector2(700, 250))
	check(e in level.resting and e.belt_angle < 0.0 and e.target_pos.distance_to(Vector2(700, 250)) < 120.0,
		"an animal let go on open water stays (nudged clear of the paths)")
	check(level.pools.all(func(p): return p[1] == ""), "...and it isn't in a pool")
	carry(e, level.pools[2][0])
	check(e not in level.resting and level.pools[2][1] == e.item["kind"], "carried on into a pool, it goes in as before")
	carry(e, level.example_home[0] + Vector2(10, 10))
	check(level.pools[2][1] == "" and e.target_pos == level.example_home[0], "taken out and let go on its home, it goes home")

	# 2 players: a stone carried into the other kid's half stays there for them.
	await new_level(2, 1)
	var mine: Node2D = null
	for st in level.stones:
		if level.seat_of_piece[st] == 0:
			mine = st
	carry(mine, Vector2(380, 330))
	check(mine in level.resting and mine.target_pos.distance_to(Vector2(380, 330)) < 120.0 and Players.seat_of(mine.target_pos) == 1,   # (nudged off the kids' animals)
		"2 players: a stone carried across stays in the other kid's half for them to pick up")
	level.queue_free()
	await frames(2)
	Players.reset()

	print("game 8 stays-put checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
