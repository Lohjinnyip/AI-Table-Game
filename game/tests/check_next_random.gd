extends SceneTree
## Check: game 6, "What comes next?", in its random mode (the default): 50 runs per level. Each run must deal
## different shapes with no look-alike colours, level 1's patterns must each have one right next shape and wrong
## ones in the deal, and every level must be finishable: level 1 by filling the patterns, level 2 by loading a
## repeated pattern (the robot learns it), level 3 by loading two rounds of a 4-long pattern and letting the robot
## finish the train, continuing it. Run from the game folder:
##   godot --headless --path . --script res://tests/check_next_random.gd

const RUNS := 50

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func _initialize() -> void:
	level = load("res://scripts/game_next.gd").new()
	root.add_child(level)
	await process_frame
	await process_frame
	var shapes := {}
	var all_ok := {"deal": true, "colours": true, "patterns": true, "wrong": true, "l1": true, "l2": true, "l3": true}
	var firsts := {}
	for run in RUNS:
		for n in [1, 2, 3]:
			level.level_no = n
			level._start_level(n)
			var deal: Array = level.deal
			var want: int = level.KINDS_RANDOM[n]
			if deal.size() != want or _unique(deal).size() != want:
				all_ok["deal"] = false
			for a in deal:
				shapes[a] = true
				if not Things.SETS["shapes"].has(a):
					all_ok["deal"] = false
				for b in deal:
					if a != b and level._colour_gap(a, b) < level.LOOK_ALIKE:
						all_ok["colours"] = false
			if n == 1:
				firsts[str(level.patterns)] = true
				all_ok["l1"] = all_ok["l1"] and _play_level_1()
			elif n == 2:
				all_ok["l2"] = all_ok["l2"] and _play_level_2()
			else:
				all_ok["l3"] = all_ok["l3"] and _play_level_3()
		# level 1's patterns: 3 of them, 2 shapes each from the deal, the short AB one first, and a wrong shape to try
		level.level_no = 1
		level._start_level(1)
		var pats: Array = level.patterns
		if pats.size() != 3 or pats[0].size() != 2:
			all_ok["patterns"] = false
		for pat in pats:
			if _unique(pat).size() != 2 or not pat.all(func(k): return level.deal.has(k)):
				all_ok["patterns"] = false
			if level.deal.filter(func(k): return not pat.has(k)).is_empty():
				all_ok["wrong"] = false
	check(all_ok["deal"], "every level deals the right number of different shapes from the shapes set")
	check(all_ok["colours"], "no two shapes in a deal have look-alike colours")
	check(all_ok["patterns"], "level 1: 3 patterns of 2 shapes from the deal, the short one first")
	check(all_ok["wrong"], "level 1: every pattern leaves wrong shapes in the deal to try")
	check(all_ok["l1"], "level 1 is finishable every run")
	check(all_ok["l2"], "level 2: the robot learns a repeated pattern every run")
	check(all_ok["l3"], "level 3: the robot finishes the train, continuing the pattern, every run")
	check(shapes.size() >= 10, "runs use many of the 12 shapes (%d)" % shapes.size())
	check(firsts.size() >= RUNS / 2, "level 1 patterns differ from run to run (%d different in %d)" % [firsts.size(), RUNS])
	level.fixed = true
	level.level_no = 1
	level._start_level(1)
	check(str(level.patterns) == str(level.PATTERNS) and level.deal == level.DEAL_1, "fixed = true: the hand-made level 1")
	print("game 6 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)


func _unique(a: Array) -> Array:
	var out := []
	for x in a:
		if not out.has(x):
			out.append(x)
	return out


## Fills each pattern through the level's own drop rule: a wrong shape is refused, the right one goes in.
func _play_level_1() -> bool:
	for p in level.patterns.size():
		level.pattern_i = p
		level._load_pattern()
		var pat: Array = level.patterns[p]
		for f in level.FILLS:
			var right: String = pat[level.next_i % pat.size()]
			if not level.deal.has(right):
				return false
			level._fill(right)
		if level.filled != level.FILLS:
			return false
	return true


func _play_level_2() -> bool:
	var d: Array = level.deal
	for i in level.WAGONS:
		level._fill(d[i % d.size()])
	# after one time round the pattern (and one more to be sure), every guess is right
	return range(d.size() + 1, level.WAGONS).all(func(i): return i in level.stars)


func _play_level_3() -> bool:
	var d: Array = level.deal
	var pat := [d[0], d[1], d[2], d[1]]   # ABCB: needs the last two to know what's next
	for i in 8:
		level._fill(pat[i % 4])
	var rest: Array = level.memory.continue_from(level.history(), level.WAGONS - level.next_i)
	for i in rest.size():
		if rest[i] != pat[(8 + i) % 4]:
			return false
	return true
