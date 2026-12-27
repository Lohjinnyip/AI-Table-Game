extends SceneTree
## Check: game 6, "What comes next?", with 1 to 4 players (docs/PLAYERS-PLAN.md). With 1 player the shapes wait on
## the turning ring as always. With 2 to 4, each kid has their own still set of every shape dealt, inside their own
## slice, upright for them, clear of the track, the robot and each other; every level can be won with shapes from
## every kid's set in turn.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_next_players.gd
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


func _initialize() -> void:
	_run.call_deferred()


func start(n: int) -> void:
	if n > 1:
		level.level_no = n
		level.stage = ""
		level._start_level(n)


## A card of `kind` from seat s's set (any card with 1 player).
func card_of(kind: String, s: int) -> Card:
	for c in level.cards:
		if c.item["kind"] == kind and c.state == "belt" and (level.homes.is_empty() or level.homes[int(c.belt_angle)][2] == s):
			return c
	return null


## Drops card c on the glowing wagon, as a kid letting go there.
func put(c: Card) -> void:
	c.target_pos = level.wagon_pos(level.next_i)
	level._drop(c, -1)


func _run() -> void:
	seed(66)
	var C := BeltLevel.CENTRE
	var half: float = 120.0 * level_scale() / 2.0
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		for lv in [1, 2, 3]:
			level = load("res://scripts/game_next.gd").new()
			root.add_child(level)
			await frames(3)
			start(lv)
			await frames(2)
			var tag := "%d players, level %d" % [n, lv]
			var kinds: Array = level.deal
			if n == 1:
				check(level.homes.is_empty() and level.cards.size() == kinds.size() * 2,
					"%s: the shapes wait on the turning ring, two of each, as always" % tag)
			else:
				check(level.cards.size() == kinds.size() * n, "%s: a set of every shape for each kid" % tag)
				var ok := true
				var why := ""
				for s in n:
					var mine: Array = level.cards.filter(func(c): return level.homes[int(c.belt_angle)][2] == s)
					var got: Array = mine.map(func(c): return c.item["kind"])
					got.sort()
					var want: Array = kinds.duplicate()
					want.sort()
					if got != want:
						ok = false; why = "seat %d has %s" % [s + 1, got]
				for c in level.cards:
					var h: Array = level.homes[int(c.belt_angle)]
					var p: Vector2 = h[0]
					var s: int = h[2]
					if Players.seat_of(p) != s:
						ok = false; why = "a shape outside its kid's slice"
					if absf(angle_difference(h[1], Players.facing(s))) > 0.01 or absf(angle_difference(c.target_rot, Players.facing(s))) > 0.01:
						ok = false; why = "a shape not upright for its kid"
					if p.distance_to(C) + half > level.TRACK_R - 50.0:
						ok = false; why = "a shape on the track"
					if p.distance_to(C) - half < 140.0:
						ok = false; why = "a shape on the robot or the level dots"
					if c.target_pos.distance_to(p) > 0.5:
						ok = false; why = "a shape not going home"
					for d in level.cards:
						if d != c and (level.homes[int(d.belt_angle)][0] as Vector2).distance_to(p) < half * 2.0 - 4.0:
							ok = false; why = "two shapes overlap"
				check(ok, "%s: every kid's shapes in their own slice, upright for them, clear of everything%s" % [tag, (" (" + why + ")") if why != "" else ""])
			# Win it, every kid in turn putting a shape on the glowing wagon.
			var turn := 0
			var guard := 0
			while level.stage == "play" and guard < 400:
				guard += 1
				if level.pause > 0.0:
					level._play_step(0.25)
					continue
				if lv == 3 and level.next_i >= level.AUTOFILL_AFTER:
					level._play_tap(level.engine_pos())
					await create_timer(5.0).timeout
					break
				var want: String
				if lv == 1:
					var pat: Array = level.patterns[level.pattern_i]
					want = pat[level.next_i % pat.size()]
				else:
					want = kinds[(level.next_i / 2) % kinds.size()]   # a pattern: AABB...
				var c := card_of(want, turn % n)
				turn += 1
				if c == null:
					break
				put(c)
			check(level.stage in ["level_done", "done"], "%s: the kids fill the train, each from their own set, and win" % tag)
			root.remove_child(level)
			level.queue_free()
			await frames(2)
	Players.reset()
	print("game 6 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)


func level_scale() -> float:
	return 0.8   # game_next.gd MULTI_SCALE
