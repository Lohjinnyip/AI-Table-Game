extends SceneTree
## Check: game 8, "Yes or no?", with 1 to 4 players (docs/PLAYERS-PLAN.md). The rock pool, its forks and the robot
## stay shared; with 2 to 4 players the question stones (levels 1 and 2) and the example animals (level 3) are dealt
## out, each kid's share in their own slice, upright for them, clear of the cave, pools, forks and channels.
## With 1 player the stones are in the bottom tray as always, and the level 3 animals wait near the bottom, in reach
## of the kid (within 540 px of the bottom edge), upright, clear of the pool's paths. Every level can still be won.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_questions_players.gd
## Exits with code 1 if a check fails. Seeded.

const RUNS := 5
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


## Is a piece of radius r at p clear of the cave, the pools, the forks and the channels, inside the rocks?
func clear(p: Vector2, r: float) -> bool:
	if p.distance_to(CENTRE) + r > level.ROCK_RING - 15.0 or p.distance_to(level.cave) < 62.0 + r:
		return false
	for pl in level.pools:
		if p.distance_to(pl[0]) < level.POOL_R + r:
			return false
	var segs := [[level.cave, level.forks["root"]["pos"]]]
	for id in level.forks:
		var f: Dictionary = level.forks[id]
		if p.distance_to(f["pos"]) < 30.0 + r or p.distance_to(level.stone_pos(id)) < 38.0 + r:
			return false
		segs.append([f["pos"], level.child_pos(f["yes"])])
		segs.append([f["pos"], level.child_pos(f["no"])])
	for sg in segs:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, sg[0], sg[1])) < 23.0 + r:
			return false
	return true


func stone(q: String) -> Node2D:
	for s in level.stones:
		if s.kind == q:
			return s
	return null


## Lets the animals swim until the level is won (or it gives up).
func swim_out() -> bool:
	for k in 4000:
		level.time += 0.05
		level._play_step(0.05)
		if level.stage in ["level_done", "done"]:   # level 3 is the last: "done"
			return true
	return false


func _initialize() -> void:
	seed(808)
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = load("res://scripts/game_questions.gd").new()
		root.add_child(level)
		await frames(3)
		for lv in [1, 2, 3]:
			var layout_ok := true
			var won := 0
			for run in RUNS:
				level.level_no = lv
				level.stage = ""
				level._start_level(lv)
				level._play_step(0.0)
				var homes: Array = []   # [where, seat, radius]
				for c in level.team:   # team play: each kid's own animals in their slice, upright, clear of the paths
					var seat: int = level.team_seat[c]
					layout_ok = layout_ok and Players.seat_of(level.team_home[c]) == seat and is_equal_approx(c.target_rot, Players.facing(seat))
					homes.append([level.team_home[c], seat, level.TEAM_R])
				layout_ok = layout_ok and level.team.size() == (0 if n == 1 or lv == 3 else n * level.pools.size())
				if lv < 3:
					var per_seat := []
					per_seat.resize(n)
					per_seat.fill(0)
					for i in level.QUESTIONS.size():
						var s: Node2D = level.stones[i]
						if n == 1:
							layout_ok = layout_ok and s.home == level.tray_pos(i) and is_zero_approx(s.target_rot)
						else:
							var seat: int = level.seat_of_piece[s]
							per_seat[seat] += 1
							layout_ok = layout_ok and Players.seat_of(s.home) == seat and is_equal_approx(s.target_rot, Players.facing(seat))
							homes.append([s.home, seat, 38.0])
					if n > 1:
						layout_ok = layout_ok and per_seat == Array(Players.share(level.QUESTIONS.size()))
				else:
					for i in level.examples.size():
						var c: Node2D = level.examples[i]
						if n == 1:
							layout_ok = layout_ok and level.example_home[i].distance_to(Vector2(540, 1040)) <= 540.0 \
								and is_zero_approx(c.target_rot)
							homes.append([level.example_home[i], 0, 55.0])
						else:
							var seat: int = level.seat_of_piece[i]
							layout_ok = layout_ok and Players.seat_of(level.example_home[i]) == seat and is_equal_approx(c.target_rot, Players.facing(seat))
							homes.append([level.example_home[i], seat, level.TEAM_R])   # (smaller cards in team play)
					for i in level.QUESTIONS.size() if n == 1 else 0:   # the robot's stones: the bottom tray (1 player), else inside it
							homes.append([level.tray_pos(i), -1, 38.0])
				for a in homes.size():
					if homes[a][1] >= 0:
						layout_ok = layout_ok and clear(homes[a][0], homes[a][2])
					for b in range(a + 1, homes.size()):
						layout_ok = layout_ok and (homes[a][0] as Vector2).distance_to(homes[b][0]) >= homes[a][2] + homes[b][2]
				# Win it: the right stones on the forks (levels 1, 2), or the animals in pools the robot can sort (3).
				var p: Array = level.pools
				if lv == 1:
					level._put(stone(level.splitter([p[0][1]], [p[1][1]])), "root")
				elif lv == 2:
					level._put(stone(level.splitter([p[0][1]], [p[1][1], p[2][1]])), "root")
					level._put(stone(level.splitter([p[1][1]], [p[2][1]])), "b")
				if lv < 3:   # team play: every kid's animals into the cave
					for c in level.team:
						c.target_pos = level.cave
						level._drop(c, -1)
				else:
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
						var card: Node2D = level.examples[order[pool]]
						card.target_pos = p[pool][0]
						level._drop(card, -1)
				if swim_out():
					won += 1
			check(layout_ok, "%d players, level %d: %s" % [n, lv, ("stones in the tray" if lv < 3 else
				"animals near the bottom, in the kid's reach, clear of the paths") if n == 1 else
				"each kid's share is in their own slice, upright for them, clear of the pool's paths"])
			check(won == RUNS, "%d players, level %d: the level can be won (%d of %d)" % [n, lv, won, RUNS])
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 8 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
