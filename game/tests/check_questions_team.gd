extends SceneTree
## Check: game 8, "Yes or no?", team play with 2 to 4 players (the user, 24 Dec 2026: "both": pass to each other, and
## everyone has a part; a level ends only when every kid's part is done).
## Levels 1 and 2: every kid has their own animals (one of each kind that swims), and the stones that sort them are
## with different kids. A kid's light is lit once all their animals are in the cave. With only one kid's part done
## nothing swims and the level can't end; an animal let go on open water stays for the next kid, who carries it on
## into the cave; once every light is on, the animals swim in the order they went in and the level is won.
## Level 3: the robot only chooses its questions once every kid's example animals are in pools.
## With 1 player there is no team part at all.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_questions_team.gd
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


func stone(q: String) -> Node2D:
	for s in level.stones:
		if s.kind == q:
			return s
	return null


func run_for(seconds: float) -> void:
	var t := 0.0
	while t < seconds and not level.stage in ["level_done", "done"]:
		level.time += 0.05
		level._play_step(0.05)
		t += 0.05


func carry(c: Node2D, to: Vector2) -> void:
	c.target_pos = to
	level._drop(c, -1)


## The stones that sort this level's animals, fork by fork.
func needed() -> Dictionary:
	var p: Array = level.pools
	if level.level_no == 1:
		return {"root": level.splitter([p[0][1]], [p[1][1]])}
	return {"root": level.splitter([p[0][1]], [p[1][1], p[2][1]]), "b": level.splitter([p[1][1]], [p[2][1]])}


func _initialize() -> void:
	seed(818)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/game_questions.gd").new()
	root.add_child(level)
	await frames(3)
	check(level.team.is_empty() and level.team_ready(), "1 player: no team part, nothing to wait for")
	level.queue_free()
	await frames(2)

	for n in [2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = load("res://scripts/game_questions.gd").new()
		root.add_child(level)
		await frames(3)
		for lv in [1, 2]:
			for run in 3:
				var tag := "%d players, level %d, run %d" % [n, lv, run + 1]
				level.level_no = lv
				level.stage = "play"
				level._start_level(lv)
				level._play_step(0.0)
				var kinds: Array = level.pools.map(func(pl): return pl[1])
				kinds.sort()
				var same := true
				for seat in n:
					var mine: Array = level.team.filter(func(c): return level.team_seat[c] == seat).map(func(c): return c.item["kind"])
					mine.sort()
					same = same and mine == kinds
				check(same and level.team.size() == n * kinds.size(), "%s: every kid has their own animals, one of each kind" % tag)
				var need := needed()
				var holders := {}
				for id in need:
					holders[level.seat_of_piece[stone(need[id])]] = true
				check(holders.size() == need.size(), "%s: the stones that sort them are with different kids" % tag)
				check(level.part_lit() == Array(range(n).map(func(_i): return false)), "%s: every light starts off" % tag)
				for id in need:
					level._put(stone(need[id]), id)
				# Only kid 1's part: nothing swims, the level can't end.
				for c in level.team.filter(func(c): return level.team_seat[c] == 0):
					carry(c, level.cave)
				var lit: Array = level.part_lit()
				check(lit[0] and not lit.slice(1).any(func(x): return x), "%s: kid 1's animals in the cave light only kid 1's light" % tag)
				await run_for(12.0)
				check(not level.swimming and level.stage == "play" and level.swimmers.is_empty(),
					"%s: with only one kid's part done nothing swims and the level doesn't end" % tag)
				# Passing: kid 2's animal let go on open water stays there; another kid carries it on into the cave.
				var theirs: Array = level.team.filter(func(c): return level.team_seat[c] == 1)
				var a: Node2D = theirs[0]
				carry(a, Vector2(540, 760))
				check(a in level.resting and not level.in_cave.has(a), "%s: an animal let go on open water stays there for the next kid" % tag)
				carry(a, level.cave)
				check(level.in_cave.has(a) and not a in level.resting, "%s: ...who carries it on into the cave" % tag)
				# Everyone's part: the animals swim in the order they went in, and the level is won.
				for c in level.team:
					if not level.in_cave.has(c):
						carry(c, level.cave)
				check(level.part_lit().all(func(x): return x) and level.swim_order == level.sent and level.sent.size() == level.team.size(),
					"%s: every light on; they swim in the order they went in" % tag)
				await run_for(80.0)
				check(level.stage in ["level_done", "done"], "%s: with every kid's part done the level is won" % tag)
		# Level 3: the robot waits for every kid's examples.
		for run in 3:
			var tag := "%d players, level 3, run %d" % [n, run + 1]
			level.level_no = 3
			level.stage = "play"
			level._start_level(3)
			level._play_step(0.0)
			var kinds: Array = level.example_kinds
			var order := []
			for a in 4:
				for b in 4:
					for c in 4:
						for d in 4:
							if order.is_empty() and [a, b, c, d].all(func(x): return [a, b, c, d].count(x) == 1) \
									and level.robot_can_sort([kinds[a], kinds[b], kinds[c], kinds[d]]):
								order = [a, b, c, d]
			for pool in 4:
				if level.seat_of_piece[order[pool]] == 0:
					carry(level.examples[order[pool]], level.pools[pool][0])
			await run_for(8.0)
			check(not level.all_forks_full() and not level.swimming and level.stage == "play",
				"%s: with only kid 1's animals in pools the robot waits" % tag)
			for pool in 4:
				if level.seat_of_piece[order[pool]] != 0:
					carry(level.examples[order[pool]], level.pools[pool][0])
			check(level.part_lit().all(func(x): return x), "%s: every kid's animals in pools light every light" % tag)
			await run_for(80.0)
			check(level.stage in ["level_done", "done"], "%s: then the robot sorts them and the level is won" % tag)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 8 team checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
