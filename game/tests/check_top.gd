extends SceneTree
## Check: every game's top stage (stage 4, played again and again after the last level; the user, 24 Dec 2026) is
## really harder than its last level and can always be made: many random top stages per game, none falling back to
## an easier or hand-made one. Playing them through is checked in each game's own checks (check_next, check_missing,
## check_testing, check_rules, check_clues, check_level5, check_world, ...). Run from the game folder:
##   godot --headless --path . --script res://tests/check_top.gd
## Exits with code 1 if a check fails.

const RUNS := 30

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func _initialize() -> void:
	seed(24)
	# The shared part (play_level.gd): halved pauses, a top stage after the last level, one more level dot.
	var Play = load("res://scripts/play_level.gd")
	check(Play.LEVEL_PAUSE == 1.5 and Play.DONE_SECONDS == 5.0, "the waits after a win are halved (1.5 s, 5 s)")

	# Game 1: a fourth round, three deliveries that each take both fillings.
	var Rules = load("res://scripts/level_rules.gd")
	check(Rules.LEVELS.size() == 4 and Rules.LEVELS[3]["swaps"] == [2, 2, 2], "game 1: the top stage has three deliveries")

	# Game 3: only one pair of clues solves it.
	var Clues = load("res://scripts/level_clues.gd")
	var found := 0
	for r in RUNS:
		var rd: Dictionary = Clues.make_round(3)
		if rd.has("tries") and Clues.fair(rd, 3):
			found += 1
	check(found >= RUNS - 2, "game 3: %d of %d top puzzles have exactly one pair of clues that works" % [found, RUNS])

	# Game 6: five shapes, five wagons before the robot can finish.
	var Next = load("res://scripts/game_next.gd")
	var five := true
	for r in RUNS:
		var d: Array = Next.pick_shapes(Next.KINDS_TOP)
		var u := {}
		for k in d:
			u[k] = true
		five = five and d.size() == 5 and u.size() == 5
	check(five and Next.AUTOFILL_AFTER_TOP > Next.AUTOFILL_AFTER, "game 6: the top stage deals 5 different shapes")

	# Game 7: the treat further off and more puddles.
	var trying = load("res://scripts/game_trying.gd").new()
	trying.top = true
	var ok7 := 0
	var none: Array[Vector2i] = []
	for r in RUNS:
		var lay: Dictionary = trying.make_layout(3)
		var d0: int = trying.steps_between(lay["start"], lay["treat"], none)
		var pud: int = lay["puddles"].size()
		if d0 >= 7 and d0 <= 9 and pud >= 5 and pud <= 6 and trying.steps_between(lay["start"], lay["treat"], lay["puddles"]) > 0:
			ok7 += 1
	check(ok7 == RUNS, "game 7: %d of %d top layouts have the treat 7 to 9 steps off, 5 or 6 puddles, and a way through" % [ok7, RUNS])
	trying.free()

	# Game 8: animals the robot can sort only a few ways.
	var Questions = load("res://scripts/game_questions.gd")
	var ok8 := 0
	for r in RUNS:
		var w: int = Questions.ways_that_work(Questions.random_examples(true))
		if w > 0 and w <= Questions.HARD_WAYS:
			ok8 += 1
	check(ok8 == RUNS, "game 8: %d of %d top stages have animals the robot can sort at most %d ways" % [ok8, RUNS, Questions.HARD_WAYS])

	# Game 9: ten vehicles.
	var helpers = load("res://scripts/game_helpers.gd").new()
	helpers.top = true
	var ok9 := true
	for r in RUNS:
		var p: Array = helpers.make_parade(3)
		var u := {}
		for k in p:
			u[k] = true
		ok9 = ok9 and p.size() == helpers.PARADE_TOP and u.size() == p.size()
	check(ok9, "game 9: the top stage parades %d different vehicles" % helpers.PARADE_TOP)
	helpers.free()

	# Game 10: the robot knows only 1 or 2 pets.
	var mistakes = load("res://scripts/game_mistakes.gd").new()
	mistakes.top = true
	var ok10 := true
	for r in RUNS:
		var lv: Dictionary = mistakes.make_level(3)
		ok10 = ok10 and lv.has("pets") and lv["memory"].size() >= 1 and lv["memory"].size() <= 2 and lv["pets"] != mistakes.FIXED_PETS
	check(ok10, "game 10: in the top stage the robot knows only 1 or 2 pets (random, never the hand-made level)")
	mistakes.free()

	# Game 11: 3 flowers in 2 colours.
	var groups = load("res://scripts/game_groups.gd").new()
	groups.top = true
	var ok11 := true
	for r in RUNS:
		var ks: Array = groups.pick_kinds(3)
		var shapes := {}
		var paints := {}
		for k in ks:
			shapes[k.get_slice(":", 0)] = true
			paints[k.get_slice(":", 1)] = true
		ok11 = ok11 and ks.size() == 6 and shapes.size() == 3 and paints.size() == 2
	check(ok11, "game 11: the top stage has 3 plants in 2 colours")
	groups.free()

	# Game 12: three new doodles each time, new to the robot, again and again.
	var draw = load("res://scripts/game_draw.gd").new()
	draw.pick_doodles()
	for k in draw.known:
		draw.memory.add(draw.OUTLINES[k], k)
	draw.top = true
	var ok12 := true
	var all_new := {}
	for cycle in 8:
		draw.pick_new_top()
		ok12 = ok12 and draw.new_kinds.size() == 3 and draw.new_kinds.all(func(k): return not draw.memory.knows(k) and not k in draw.known)
		for k in draw.new_kinds:
			draw.memory.add(draw.OUTLINES[k], k)   # the kids teach it
			all_new[k] = true
	check(ok12 and all_new.size() >= 6, "game 12: every top stage has 3 doodles the robot doesn't know yet (%d different over 8)" % all_new.size())
	draw.free()

	# Game 13: six wishes with hats.
	var Make = load("res://scripts/game_make.gd")
	var ok13 := true
	for r in RUNS:
		var lv: Dictionary = Make.make_level(3, Make.WISH_TOP)
		ok13 = ok13 and lv["wishes"].size() == Make.WISH_TOP
	check(ok13, "game 13: the top stage has %d wishes" % Make.WISH_TOP)

	# Game 14: more yeses, two after a no.
	var suggest = load("res://scripts/game_suggest.gd").new()
	suggest.top = true
	check(suggest.yes_to_win() == 4 and suggest.yes_after_no_needed() == 2, "game 14: the top stage needs 4 yeses, 2 after a no")
	suggest.free()

	# Game 15: a sandbox, no top stage.
	var free_game = load("res://scripts/game_free.gd").new()
	check(not free_game.has_top(), "game 15 (sandbox): no top stage")
	free_game.free()

	print("top stage checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
