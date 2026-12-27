extends SceneTree
## Check: game 7, "Learn by trying", with 1 to 4 players (docs/PLAYERS-PLAN.md). With 1 player there are no trays and
## everything is as before. With 2 to 4 the kids build the pup's world together: the treat and puddles start in the
## kids' trays (one identical tray right at each seat, upright for them, on the floor between the rug and the rim),
## each piece in the tray of the kid farthest from its outline, and every kid has a part. Once every piece is in, the
## pup learns and every level still ends.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_trying_players.gd
## Exits with code 1 if a check fails. Seeded.

const RUNS := 6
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


## Plays the current level to its end without waiting for frames. True if it ended (learned, or out of tries).
func play_out() -> bool:
	var guard := 0
	while level.stage == "play" and guard < 50000:
		level._take_step()
		guard += 1
	return level.stage in ["level_done", "done"]


## Puts every piece not yet in onto an open outline of its kind (as a kid letting go there would).
func place_all() -> void:
	for p in level.parts.duplicate():
		if level.placed.has(p):
			continue
		var to: Vector2i = level.outline_for(p)
		p.target_pos = level.cell_pos(to)
		level._drop(p, -1)


func _initialize() -> void:
	seed(707)
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = load("res://scripts/game_trying.gd").new()
		root.add_child(level)
		await frames(3)
		for lv in [1, 2, 3]:
			var trays_ok := true
			var deal_ok := true
			var wait_ok := true
			var won := 0
			for run in RUNS:
				level.level_no = lv
				level.stage = ""
				level._start_level(lv)
				level._play_step(0.0)
				if n == 1:
					trays_ok = trays_ok and level.parts.is_empty() and level.outlines.is_empty() and level.cell == level.CELL
				else:
					var each := []
					each.resize(n)
					each.fill(0)
					var r0: float = level.tray_slot(0, 0).distance_to(CENTRE)
					for s in n:
						for k in 2:
							var h: Vector2 = level.tray_slot(s, k)
							trays_ok = trays_ok and absf(h.distance_to(CENTRE) - r0) < 0.5               # every tray the same
							trays_ok = trays_ok and Players.seat_of(h) == s                              # at their own seat
							trays_ok = trays_ok and h.distance_to(CENTRE) + level.SLOT_R < BeltLevel.RIM_IN   # inside the rim
							trays_ok = trays_ok and level.rug_gap(h) >= level.SLOT_R + 8.0                # floor between it and the rug
							for a in HomeButton.SPOT_ANGLES:   # clear of the house buttons
								trays_ok = trays_ok and h.distance_to(CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R) >= HomeButton.R + level.SLOT_R
						var light: Vector2 = Players.light_pos(s, level.TRAY_R)
						trays_ok = trays_ok and absf(light.distance_to(level.tray_slot(s, 0)) - light.distance_to(level.tray_slot(s, 1))) < 0.5
					for p in level.parts:
						var s: int = level.part_seat[p]
						each[s] += 1
						deal_ok = deal_ok and p.home == level.part_home[p] and Players.seat_of(p.home) == s \
							and is_equal_approx(p.target_rot, Players.facing(s)) and p.slot == -1
					deal_ok = deal_ok and each.all(func(e): return e >= 1 and e <= level.PARTS_EACH)   # every kid has a part
					deal_ok = deal_ok and level.outlines.size() == level.parts.size() and level.parts.has(level.treat)
					# The treat goes to the kid farthest from its outline (so it has to be passed).
					var tc: Vector2 = level.cell_pos(level.outlines[0][0])
					var far := -1.0
					var far_s := -1
					for s in n:
						var d := tc.distance_to(CENTRE + Vector2.from_angle(Players.seats[s]) * 540.0)
						if d > far:
							far = d
							far_s = s
					deal_ok = deal_ok and level.part_seat[level.treat] == far_s
					wait_ok = wait_ok and level.waiting() and level.lights().all(func(l): return not l)
					place_all()
					wait_ok = wait_ok and not level.waiting() and level.lights().all(func(l): return l) and level.outlines.is_empty()
					wait_ok = wait_ok and level.shortest() > 0   # all in: the pup has a way to the treat
				if play_out():
					won += 1
			if n == 1:
				check(trays_ok, "1 player, level %d: no trays, no outlines, the old rug (as before)" % lv)
			else:
				check(trays_ok, "%d players, level %d: one identical tray at each seat, inside the rim, off the rug and the house buttons, the light in its middle" % [n, lv])
				check(deal_ok, "%d players, level %d: every kid has 1 to %d pieces, upright in their tray; the treat starts with the kid farthest from its outline" % [n, lv, level.PARTS_EACH])
				check(wait_ok, "%d players, level %d: lights off and the pup waiting until every piece is in, then all lit" % [n, lv])
			check(won == RUNS, "%d players, level %d: the level always ends (%d of %d)" % [n, lv, won, RUNS])
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 7 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
