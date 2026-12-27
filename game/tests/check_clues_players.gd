extends SceneTree
## Check: game 3, "Find the clues", with 1 to 4 players (docs/PLAYERS-PLAN.md). 1 player keeps the old layout exactly.
## 2 to 4 players get the team layout ("same corner each"): an identical board at every seat, upright for it, all
## linked; the bugs on two rings round the robot (inner: the bug to find, outer: the rest), spread evenly through the
## gaps between seats; a pair of signs in front of every kid; nothing overlaps (boards, bugs, signs, the explorer's
## things, the robot's memory, the house buttons); and any kid's board can solve the round.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_clues_players.gd
## Exits with code 1 if a check fails. Seeded.

const PROP_HALF := 62.0   # the explorer's things are about this big round their middle

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(33)
	var C := BeltLevel.CENTRE
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		var level = load("res://scripts/level_clues.gd").new()
		root.add_child(level)
		await frames(3)
		for r in 3:
			if r > 0:
				level._done()   # the next round
				await frames(2)
			var tag := "%d players, round %d" % [n, r + 1]
			var nb: int = level.board_angles.size()
			var card_half: float = Card.SIZE / 2.0 * level.card_scale
			check(nb == maxi(2, n), "%s: %d switch boards" % [tag, maxi(2, n)])
			if n == 1:
				check(not level.team and level.board_angles == level.BOARD_ANGLES and level.switch_step == level.SWITCH_STEP
					and level.switch_r == level.SWITCH_R and level.card_scale == level.CARD_SCALE and level.rows == level.ROWS
					and level.side_angles == [180.0, 0.0] and level.prop_angles == [-90.0, 90.0] and level.prop_r == level.PROP_R,
					"%s: the same layout as always" % tag)
			else:
				# Same corner each: board s sits on seat s, and turning board s by the seats' gap gives board t exactly.
				var same: bool = level.team
				for s in n:
					same = same and is_equal_approx(deg_to_rad(level.board_angles[s]), Players.seats[s])
					for i in ClueLearner.CLUES.size():
						var p0: Vector2 = level.switch_pos(0, i) - C
						var ps: Vector2 = level.switch_pos(s, i) - C
						same = same and ps.distance_to(p0.rotated(Players.seats[s] - Players.seats[0])) < 0.5
				check(same, "%s: every kid has the same board, centred on their seat, switches in the same order" % tag)
				var signs_ok := true
				for apple in [true, false]:
					var ss: Array[Vector2] = level.sign_spots(apple)
					signs_ok = signs_ok and ss.size() == n
					for s in ss.size():
						signs_ok = signs_ok and Players.seat_of(ss[s]) == s
				check(signs_ok, "%s: a pair of signs in front of every kid" % tag)
				# The ring places spread evenly: every gap between two seats has as many as the others, give or take one.
				var even := true
				for apple in [true, false]:
					var slots: Array = level.ring_slots[apple]
					even = even and slots.size() == level.bugs.size()
					var per := {}
					for p in slots:
						var g := int(floor(wrapf((p - C).angle() - Players.seats[0], 0.0, TAU) / (TAU / n)))
						per[g] = per.get(g, 0) + 1
					var counts: Array = per.values()
					even = even and per.size() == n and counts.max() - counts.min() <= 1
				check(even, "%s: each ring has a place for every bug, spread evenly round the gaps" % tag)
				check(level.prop_angles.size() == (2 if n == 2 else 0), "%s: explorer's things only with 2 players" % tag)
			# Each seat has a whole board in its own slice, upright for it.
			var seats_ok := true
			for s in n:
				var has := false
				for b in nb:
					var all_in := true
					for i in ClueLearner.CLUES.size():
						var p: Vector2 = level.switch_pos(b, i)
						all_in = all_in and Players.seat_of(p) == s
						all_in = all_in and absf(angle_difference(level.facing(p), Players.facing(s))) < deg_to_rad(40.0)
					has = has or all_in
				seats_ok = seats_ok and has
			check(seats_ok, "%s: every kid has their own board in their slice, facing them" % tag)
			# Nothing overlaps: the places bugs can sort to, the signs, the switches, the explorer's things, the robot's
			# memory and the house buttons.
			var spots: Array[Vector2] = []
			for apple in [true, false]:
				for k in level.bugs.size():
					spots.append(level.side_pos(apple, k))
			var switches: Array[Vector2] = []
			for b in nb:
				for i in ClueLearner.CLUES.size():
					switches.append(level.switch_pos(b, i))
			var sign_r: float = level.TEAM_SIGN if level.team else 40.0
			var signs: Array[Vector2] = level.sign_spots(true) + level.sign_spots(false)
			var props: Array[Vector2] = []
			for a in level.prop_angles:
				props.append(C + Vector2.from_angle(deg_to_rad(a)) * level.prop_r)
			var memory: Array[Vector2] = []   # the robot's memory slots beside it (as many as it wants or has)
			for label in [true, false]:
				var total: int = maxi(level.robot.want_each, level.learner.count(label))
				for k in total:
					memory.append(C + level.robot._slot_pos(label, k, total))
			var homes: Array[Vector2] = []
			for a in HomeButton.SPOT_ANGLES:
				homes.append(C + Vector2.from_angle(a) * HomeButton.SPOT_R)
			var clear := true
			var worst := ""
			for i in spots.size():
				var p := spots[i]
				if p.distance_to(C) + card_half > level.PAPER_R:
					clear = false; worst = "bug spot off the paper"
				for j in range(i + 1, spots.size()):
					if p.distance_to(spots[j]) < card_half * 2.0 - 6.0:
						clear = false; worst = "two bug spots overlap"
				for q in switches:
					if p.distance_to(q) < card_half + level.SWITCH_SIZE:
						clear = false; worst = "a bug spot on a switch"
				for q in signs:
					if p.distance_to(q) < card_half + sign_r:
						clear = false; worst = "a bug spot on a sign"
				for q in props:
					if p.distance_to(q) < card_half + PROP_HALF:
						clear = false; worst = "a bug spot on an explorer's thing"
				for q in memory:
					if p.distance_to(q) < card_half + 24.0:
						clear = false; worst = "a bug spot on the robot's memory"
				for q in homes:
					if p.distance_to(q) < card_half + HomeButton.R:
						clear = false; worst = "a bug spot on a house button"
				# not under a board's plank either (planks reach switch_r +- 52)
				for b in nb:
					var half := deg_to_rad(level.switch_step * 3.0 + 1.0)
					var off := absf(angle_difference((p - C).angle(), deg_to_rad(level.board_angles[b])))
					if off < half + card_half / p.distance_to(C) and p.distance_to(C) + card_half > level.switch_r - 52.0:
						clear = false; worst = "a bug spot under a board"
			for q in signs:
				for b in nb:
					var half := deg_to_rad(level.switch_step * 3.0 + 1.0)
					var off := absf(angle_difference((q - C).angle(), deg_to_rad(level.board_angles[b])))
					if off < half + sign_r / q.distance_to(C) and q.distance_to(C) + sign_r > level.switch_r - 52.0:
						clear = false; worst = "a sign on a board"
				for q2 in props:
					if q.distance_to(q2) < sign_r + PROP_HALF:
						clear = false; worst = "a sign on an explorer's thing"
				for q2 in memory:
					if q.distance_to(q2) < sign_r + 24.0:
						clear = false; worst = "a sign on the robot's memory"
			for q in props:
				for s2 in switches:
					if q.distance_to(s2) < PROP_HALF + level.SWITCH_SIZE:
						clear = false; worst = "an explorer's thing on a switch"
			# The house buttons sit clear of every board plank and switch.
			for q in homes:
				for s2 in switches:
					if q.distance_to(s2) < HomeButton.R + level.SWITCH_SIZE + 8.0:
						clear = false; worst = "a switch on a house button"
				for b in nb:   # (team layout: the 1-player boards' plank ends have always just touched the buttons' rims)
					var half := deg_to_rad(level.switch_step * 3.0 + 1.0)
					var off := absf(angle_difference((q - C).angle(), deg_to_rad(level.board_angles[b])))
					if level.team and off < half + HomeButton.R / q.distance_to(C) and absf(q.distance_to(C) - level.switch_r) < 52.0 + HomeButton.R:
						clear = false; worst = "a board under a house button"
			check(clear, "%s: bugs, signs, boards, the explorer's things, the memory and the house buttons all keep clear%s" % [tag, (" (" + worst + ")") if worst != "" else ""])
			# Any kid's board solves it: each needed flip is tapped on the next kid's board in turn.
			var goal: int = level.solutions[0] if not level.solutions.is_empty() else -1
			check(goal >= 0, "%s: the round can be solved" % tag)
			var k := 0
			for b in ClueLearner.CLUES.size():
				var want := (goal & (1 << b)) != 0
				if level.learner.on.get(ClueLearner.CLUES[b], false) != want:
					var board := k % nb
					k += 1
					level._tap(level.switch_pos(board, b))
			check(level.phase == level.Phase.DONE, "%s: flipping on everyone's boards solves it (%d flips)" % [tag, k])
		root.remove_child(level)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 3 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
