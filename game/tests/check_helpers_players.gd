extends SceneTree
## Check: game 9, "Tiny helpers", with 1 to 4 players (docs/PLAYERS-PLAN.md; the user, 24 Dec 2026: "same corner
## each"). Run from the game folder:
##   godot --headless --path . --script res://tests/check_helpers_players.gd
## 1 player: no pads, the knobs at the helpers work as before. 2 to 4: every clue belongs to a kid, every kid has some,
## and every kid's pad is the same size, sits at their own seat, upright for them, inside their slice, on the table,
## clear of the shared middle (robot, station, helpers), the house buttons and the other pads; so are their light
## (levels 1–2) and, in level 3, their home gates and the spot where a vehicle to fix parks by them. Seeded. Teamwork
## itself: check_helpers_team.gd. Exits with code 1 if a check fails.

const ROUNDS := 6

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for f in n:
		await process_frame


func start(n: int) -> void:
	level.level_no = n
	level.stage = ""
	level._start_level(n)
	await frames(1)


## A point in pad s's own frame, measured from the pad's middle.
func local(s: int, p: Vector2) -> Vector2:
	return (p - level.pad_pos(s)).rotated(-level.pad_rot(s))


## How far a circle (c, r) is from pad s (negative: they overlap).
func clearance(s: int, c: Vector2, r: float) -> float:
	var q := local(s, c)
	var half: Vector2 = level.pad_half(s)
	var near := Vector2(clampf(q.x, -half.x, half.x), clampf(q.y, -half.y, half.y))
	return q.distance_to(near) - r


func pad_corners(s: int) -> Array:
	var half: Vector2 = level.pad_half(s)
	var out := []
	for q in [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]:
		out.append(level.pad_point(s, q))
	return out


## The shared things in the middle, and the house buttons: [centre, radius].
func shared_things() -> Array:
	var out := [[level.robot_at(), Robot.BODY_R * level.M_ROBOT_SCALE], [level.station_pos(), 58.0]]
	for h in level.homes:
		out.append([level.helper_pos(h), level.M_HELPER_RING])
	for a in HomeButton.SPOT_ANGLES:
		out.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	return out


## What is wrong with the open level's pads for np players (empty: all fine).
func pads_problems(np: int) -> Array:
	var why := []
	var seen := {}
	for i in level.owners.size():
		seen[level.owners[i]] = true
	if level.owners.size() != level.INPUTS.size() or seen.size() != np:
		why.append("clues not dealt to every kid %s" % [level.owners])
	var half0: Vector2 = level.pad_half(0)
	var r0: float = level.pad_pos(0).distance_to(level.CENTRE)
	for s in np:
		if level.pad_half(s) != half0 or absf(level.pad_pos(s).distance_to(level.CENTRE) - r0) > 0.5:
			why.append("pad %d not the same as pad 1" % s)
		if absf(angle_difference((level.pad_pos(s) - level.CENTRE).angle(), Players.seats[s])) > 0.01:
			why.append("pad %d not at its kid's seat" % s)
		if not is_equal_approx(level.pad_rot(s), Players.facing(s)):
			why.append("pad %d not upright for its kid" % s)
		var spots := pad_corners(s)
		for i in level.pad_inputs(s):
			spots.append(level.pad_icon_pos(s, i))
			for h in level.homes:
				spots.append(level.pad_knob_pos(s, h, i))
		if level.level_no < 3:
			spots.append(level.light_pos(s))
		else:
			spots.append(level.park_pos(s))
		for g in level.gate_spots():
			if g[2] == s:
				spots.append(g[1])
		for p in spots:
			if Players.seat_of(p) != s:
				why.append("pad %d reaches out of its slice at %s" % [s, p])
				break
		for p in pad_corners(s):
			if p.distance_to(level.CENTRE) > 505.0:
				why.append("pad %d off the table" % s)
				break
		for t in shared_things():
			if clearance(s, t[0], t[1]) < 0.0:
				why.append("pad %d covers something shared at %s" % [s, t[0]])
				break
		var lit_spot: Vector2 = level.light_pos(s) if level.level_no < 3 else level.park_pos(s)
		var lit_r: float = Players.LIGHT_R if level.level_no < 3 else Card.SIZE * 0.8 * 0.71
		for t in shared_things():
			if lit_spot.distance_to(t[0]) < lit_r + t[1]:
				why.append("kid %d's %s covers something shared" % [s + 1, "light" if level.level_no < 3 else "parking spot"])
				break
		for o in np:
			if clearance(o, lit_spot, lit_r) < 0.0:
				why.append("kid %d's light or parking spot is on pad %d" % [s + 1, o + 1])
			if o != s and pad_corners(o).any(func(p): return clearance(s, p, 0.0) < 0.0):
				why.append("pads %d and %d overlap" % [s, o])
	if level.level_no == 3:
		var hs := {}
		var per := {}
		for g in level.gate_spots():
			hs[g[0]] = true
			per[g[2]] = per.get(g[2], 0) + 1
		if hs.size() != 3 or per.size() != np:
			why.append("gates: every home, every kid one (%s)" % [level.gates])
	return why


func _initialize() -> void:
	seed(909)
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0
	Players.reset()
	level = load("res://scripts/game_helpers.gd").new()
	root.add_child(level)
	await frames(5)
	check(not level.multi() and level.wire_spot("sky", 1) == level.knob_pos("sky", 1) and level.w["sky"] == [0, 0, 0, 0, 0]
		and level.robot.position == level.ROBOT_AT and level.station_pos() == level.STATION,
		"1 player: no pads, the knobs at the helpers, the station and the robot as before")
	level.queue_free()
	await frames(2)

	for np in [2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_helpers.gd").new()
		root.add_child(level)
		await frames(5)
		for n in [1, 2, 3]:
			var problems := []
			var jobs := true
			for r in ROUNDS:
				await start(n)
				problems.append_array(pads_problems(np))
				if n == 1:   # every kid but the wings kid starts with one wire to fix
					var wings: int = level.INPUTS.find("wings")
					for s in np:
						var mine: Array = level.pad_inputs(s)
						var wrong: int = mine.filter(func(i): return level.w["sky"][i] != 0).size()
						jobs = jobs and wrong == (0 if mine.has(wings) else 1)
			check(problems.is_empty(), "%d players, level %d: every kid has the same pad at their seat, in their slice, upright, clear of the middle, the buttons and each other%s" %
				[np, n, "" if problems.is_empty() else " " + str(problems.slice(0, 3))])
			if n == 1:
				check(jobs, "%d players, level 1: every kid but the wings kid starts with one wire to fix" % np)
		check(level.robot.position == level.robot_at() and level.robot_at().distance_to(level.CENTRE) < 200.0,
			"%d players: the robot sits in the middle, by the station" % np)
		level.queue_free()
		await frames(2)

	Players.reset()
	print("game 9 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
