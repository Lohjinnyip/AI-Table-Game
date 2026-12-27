extends "res://tests/check_tutorial.gd"
## Check: the tutorial hand shows the right thing on every random layout (the user: "show the answer on each random
## generation so that kids will not get lost"). For each game, level 1 is dealt again and again (different seeds, 1 to
## 4 players), and a player who only ever does what the hand shows must finish it every time. Run from the game folder:
##   godot --headless --path . --script res://tests/check_tutorial_layouts.gd
## Env: TUTORIAL_ONLY (a game name prefix, as check_tutorial), LAYOUT_SEEDS (how many seeds, default 6),
## LAYOUT_SEED_FROM (the first seed, default 0), LAYOUT_PLAYERS (e.g. "1,3", default "1,2,3,4"), TUTORIAL_DEBUG. Exits with code 1 if a layout is not finished.


func _run() -> void:
	Engine.time_scale = 4.0
	follow_steps = 100
	var only := OS.get_environment("TUTORIAL_ONLY")
	var seeds := int(OS.get_environment("LAYOUT_SEEDS")) if OS.get_environment("LAYOUT_SEEDS") != "" else 6
	var from := int(OS.get_environment("LAYOUT_SEED_FROM")) if OS.get_environment("LAYOUT_SEED_FROM") != "" else 0
	var counts := [1, 2, 3, 4]
	if OS.get_environment("LAYOUT_PLAYERS") != "":
		counts = Array(OS.get_environment("LAYOUT_PLAYERS").split(",")).map(func(s): return int(s))
	for g in GAMES:
		if only != "" and not (g["name"] as String).begins_with(only):
			continue
		var fails := []
		var runs := 0
		for n in counts:
			for s in range(from, from + seeds):
				Players.setup(n, PI / 2.0)
				BeltLevel.shared_turn = Players.turn
				seed(1000 * n + 17 * s + 5)
				level = load(g["script"]).new()
				root.add_child(level)
				await frames(10)
				if g.has("ready"):
					var t0: float = level.time
					while not g["ready"].call(level) and level.time - t0 < 40.0:
						await process_frame
				runs += 1
				if not await follow(g):
					fails.append("%dp seed %d" % [n, s])
				level.queue_free()
				await frames(2)
		check(fails.is_empty(), "%s: following only the hand finishes level 1 on %d of %d layouts%s" % [g["name"],
			runs - fails.size(), runs, "" if fails.is_empty() else " (not: %s)" % ", ".join(fails)])
	Players.setup(1, PI / 2.0)
	print("tutorial layout checks: " + ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
