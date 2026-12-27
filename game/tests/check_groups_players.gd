extends SceneTree
## Check: game 11, "Draw loops", with 1 to 4 players (docs/PLAYERS-PLAN.md).
## Level 1: with 2 to 4 kids every kid has their own patch with their own plants of every kind, inside their slice and
## clear of its edges; a loop is done when it holds all of one kind from that patch, a plant let go over the line slides
## back to its own side, and the level is won when every kid has looped every kind.
## Levels 2 and 3: the field is spread over the slices, and each kid has their own stones (or signs) in front of them,
## upright for them; tapping any kid's stone or sign works, and the level can be won.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_groups_players.gd
## Exits with code 1 if a check fails. Seeded (GP_SEED sets another seed; GP_DEBUG prints the hand's moves).

var failed := 0
var level: Node2D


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


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = level.to_global(pos)
	level._input(e)


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)
	await frames(2)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func move(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 6.0, 300)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 3.0, 300)


## Draws a loop round `mid`, starting between the plants gathered there (a finger on a plant would pick it up).
func loop(mid: Vector2, r: float) -> void:
	var a0 := 0.0
	var room := -1.0
	for i in 24:   # start where no plant lies
		var q := mid + Vector2.from_angle(i * TAU / 24.0) * r
		if not level._drawable(q):
			continue
		var near := INF
		for c in level.plants:
			near = minf(near, c.position.distance_to(q))
		if near > room:
			room = near
			a0 = i * TAU / 24.0
	touch(2, mid + Vector2.from_angle(a0) * r, true)
	for k in range(1, 25):
		drag(2, mid + Vector2.from_angle(a0 + TAU * k / 24.0) * r)
		await frames(1)
	touch(2, mid + Vector2.from_angle(a0) * r, false)
	await frames(2)


## Where kid `seat` gathers kind number k (of 3) on level 1: round the lawn with 1 player; with more, two near the
## middle of their slice and one further out between them.
func spot(seat: int, k: int, n: int) -> Vector2:
	if Players.count == 1:
		return BeltLevel.CENTRE + Vector2.from_angle(Players.seats[0] + k * TAU / n) * 300.0
	var w := TAU / Players.count
	var off: float = [-0.22 * w, 0.22 * w, 0.0][k]
	var r: float = [255.0, 255.0, 360.0][k]
	return BeltLevel.CENTRE + Vector2.from_angle(Players.seats[seat] + off) * r


func start(lv: int) -> void:
	if lv > 1:
		level.level_no = lv
		level.stage = ""
		level._start_level(lv)


func _initialize() -> void:
	seed(int(OS.get_environment("GP_SEED")) if OS.has_environment("GP_SEED") else 111)
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0
	var C := BeltLevel.CENTRE
	for np in [1, 2, 3, 4]:
		Players.setup(np, PI / 2.0)
		for lv in [1, 2, 3]:
			level = load("res://scripts/game_groups.gd").new()
			root.add_child(level)
			await frames(5)
			start(lv)
			await frames(5)
			var tag := "%d player%s, level %d" % [np, "" if np == 1 else "s", lv]
			var plants: Array = level.plants
			# Spread: each kid's share (or own patch) inside their slice, clear of its edges; apart; on the lawn.
			var ok := true
			var why := ""
			for c in plants:
				var p: Vector2 = c.target_pos
				var r := p.distance_to(C)
				if r < level.FIELD_IN - 1.0 or r > level.FIELD_OUT + 1.0:
					ok = false; why = "a plant off the lawn"
				for d in plants:
					if d != c and d.target_pos.distance_to(p) < level.PLANT_GAP - 1.0:
						ok = false; why = "two plants too close"
				if np > 1 and not level.in_slice(p, Players.seat_of(p), level.PLANT_GAP * 0.5 - 1.0):
					ok = false; why = "a plant on the line between two kids"
			var per := []
			per.resize(np)
			per.fill(0)
			for c in plants:
				per[Players.seat_of(c.target_pos)] += 1
			if np > 1 and per.min() < 2:
				ok = false; why = "a kid with almost nothing: %s" % [per]
			check(ok, "%s: the plants are spread over the kids' slices, apart, clear of the lines%s" % [tag, (" (" + why + ")") if why != "" else ""])

			if lv == 1:
				var n: int = level.kinds.size()
				if np == 1:
					check(plants.size() == 9 and level.plant_seat.is_empty(), "%s: three of each kind, everyone's" % tag)
				else:
					var copies := 3 if np == 2 else 2
					var own := true
					for s in np:
						for k in level.kinds:
							var mine: Array = plants.filter(func(c): return c.item["spec"] == k and level.plant_seat[c] == s)
							if mine.size() != copies or not mine.all(func(c): return Players.seat_of(c.target_pos) == s):
								own = false
					check(own and plants.size() == n * copies * np,
						"%s: every kid has %d of every kind in their own patch" % [tag, copies])
					# Let go in the next kid's slice: it slides back to its own side.
					var c0: Card = plants.filter(func(c): return level.plant_seat[c] == 0)[0]
					await move(c0, C + Vector2.from_angle(Players.seats[1]) * 300.0)
					check(Players.seat_of(c0.target_pos) == 0 and level.in_slice(c0.target_pos, 0, level.PLANT_GAP * 0.4 - 1.0),
						"%s: a plant let go over the line slides back to its own kid's side" % tag)
				# Every kid gathers their kinds and loops each one.
				for s in np:
					for k in n:
						var g: String = level.kinds[k] if np == 1 else level.kinds[k] + "|%d" % s
						var mine: Array = level.members(g)
						for j in mine.size():
							await move(mine[j], spot(s, k, n) + Vector2.from_angle(j * TAU / mine.size()) * 40.0)
				var first_done := false
				for s in np:
					for k in n:
						await loop(spot(s, k, n), [130.0, 120.0, 100.0, 95.0][np - 1])
						if OS.has_environment("GP_DEBUG"):
							var gg: String = level.kinds[k] if np == 1 else level.kinds[k] + "|%d" % s
							print("  loop s%d k%d at %s: loops %d kept %d; members %s" % [s, k, spot(s, k, n) - C, level.loops.size(),
								level.loops.filter(func(l): return l["fade"] < 0.0).size(),
								level.members(gg).map(func(c): return (c.position - spot(s, k, n)).round())])
						if s == 0 and k == 0:
							var g0: Array = level.loops.filter(func(l): return l["fade"] < 0.0 and level.complete(l))
							first_done = g0.size() == 1
					if np > 1 and s == 0:
						await frames(3)
						var lit: Array = level.seat_lights()
						check(lit[0] and not lit.slice(1).has(true) and level.stage == "play",
							"%s: the first kid done lights only their own light, and the level waits for the others" % tag)
				check(first_done, "%s: a loop round all of one kind from a kid's patch is done" % tag)
				await wait_until(func(): return level.stage in ["level_done", "done"], 1500)
				if not level.stage in ["level_done", "done"]:
					for gx in level.all_groups():
						var mm: Array = level.members(gx)
						print("   %s: glow %s, at %s" % [gx, mm.map(func(c): return c.glow), mm.map(func(c): return (c.position - C).round())])
					print("   loops kept: %s" % [level.loops.filter(func(l): return l["fade"] < 0.0).map(func(l): return level.inside(l["points"]).map(func(c): return level.group_of(c)))])
				check(level.stage in ["level_done", "done"], "%s: every kid loops every kind: the level is won" % tag)
			elif lv == 2:
				var sides: int = level.stone_sides()
				var placed := true
				for side in sides:
					for k in [2, 3, 4]:
						var p: Vector2 = level.stone_pos(k, side)
						if np > 1 and (Players.seat_of(p) != side or p.distance_to(C) < Robot.BODY_R + level.STONE_SIZE + 6.0):
							placed = false
						for side2 in sides:
							for k2 in [2, 3, 4]:
								if (side2 != side or k2 != k) and p.distance_to(level.stone_pos(k2, side2)) < level.STONE_SIZE * 2.0 + 4.0:
									placed = false
				check(placed, "%s: a set of stones in front of every kid (%d sets), none overlapping, clear of the robot" % [tag, sides])
				await tap(3, level.stone_pos(level.kinds.size(), sides - 1))
				await wait_until(func(): return level.stage in ["level_done", "done"], 2500)
				check(level.stage in ["level_done", "done"], "%s: the last kid's stone with the right number wins" % tag)
			else:
				var signs: int = 1 if np == 1 else np
				var placed := true
				for side in signs:
					for way in ["colour", "shape"]:
						var p: Vector2 = level.sign_pos(way, side)
						if np > 1 and Players.seat_of(p) != side:
							placed = false
						for side2 in signs:
							for way2 in ["colour", "shape"]:
								if (side2 != side or way2 != way) and p.distance_to(level.sign_pos(way2, side2)) < level.SIGN_SIZE * 2.0 + 4.0:
									placed = false
				check(placed, "%s: both signs in front of every kid, none overlapping" % tag)
				await tap(3, level.sign_pos("colour", signs - 1))
				await wait_until(func(): return level.grouping.is_empty() and level.tried.size() == 1, 2500)
				if level.tried.size() != 1:
					print("   colour grouping not pure: kinds %s, by %s, loops %s" % [level.kinds, level.by,
						level.robot_loops.map(func(l): return l["members"].map(func(i): return level.plants[i].item["spec"]))])
				await tap(3, level.sign_pos("shape", 0))
				await wait_until(func(): return level.stage in ["level_done", "done"], 2500)
				if not level.stage in ["level_done", "done"]:
					print("   after shape: tried %s, by %s, loops %s" % [level.tried, level.by,
						level.robot_loops.map(func(l): return l["members"].map(func(i): return level.plants[i].item["spec"]))])
				check(level.stage in ["level_done", "done"], "%s: one kid's colour sign and another's shape sign: won" % tag)
			root.remove_child(level)
			level.queue_free()
			await frames(2)
		if np > 1:   # the tutorial hand works in every kid's patch: following only it wins level 1
			level = load("res://scripts/game_groups.gd").new()
			root.add_child(level)
			await frames(5)
			var steps := 0
			while level.stage == "play" and steps < 80:
				var mv: Dictionary = level._tutorial_move()
				if mv.is_empty():
					if OS.has_environment("GP_DEBUG") and steps == 70:
						for gx in level.all_groups():
							if not level.members(gx).any(func(c): return c.glow > 0.0):
								print("   stuck %s: at %s, home %s, pick %s" % [gx, level.members(gx).map(func(c): return (c.position - C).round()),
									level._tut_home.get(gx, Vector2.INF) - C, level._pick_home(gx) - C])
						print("   others: %s" % [level.plants.map(func(c): return "%s%s%s" % [level.group_of(c), "*" if c.glow > 0 else "", (c.position - C).round()])])
					await frames(10)
					steps += 1
					continue
				steps += 1
				if OS.has_environment("GP_DEBUG") and steps < 30:
					var desc: String = "loop at %s" % [((mv["path"][0] + mv["path"][15]) / 2.0 - C).round()] if mv.has("path") else "%s %s -> %s" % [level.group_of(mv["card"]), (mv["from"] - C).round(), (mv["to"] - C).round()]
					print("   hand %d: %s; homes %s" % [steps, desc, level._tut_home])
				if mv.has("path"):
					var pts: Array = mv["path"]
					touch(2, pts[0], true)
					for q in pts.slice(1):
						drag(2, q)
						await frames(1)
					touch(2, pts[pts.size() - 1], false)
					await frames(3)
				else:
					var c: Card = mv["card"]
					await move(c, mv["to"])
			await wait_until(func(): return level.stage in ["level_done", "done"], 1500)
			check(level.stage in ["level_done", "done"], "%d players: following only the tutorial hand wins level 1 (%d moves)" % [np, steps])
			root.remove_child(level)
			level.queue_free()
			await frames(2)
	Players.reset()
	print("game 11 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
