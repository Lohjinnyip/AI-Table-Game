extends SceneTree
## Check: world 11 as a play space (scripts/play_groups.gd). Kids draw loops (alike plants glow and teach the robot a
## way), the robot groups the plants by itself (stones), learns ways (eye sign, loops, a plant carried into its loop),
## each wish comes true and the meadow grows (butterflies, the watering can, the pond); the hint hand; restart; and it
## never gets stuck, alone or with 2 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_groups.gd [-- seed=N]
## Exits with code 1 if a check fails.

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


func frames(n: int) -> void:
	for f in n:
		await process_frame


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)
	await frames(2)


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Drags a plant to `to` and lets go.
func move(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 6.0, 300)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 3.0, 300)


## Draws a loop with a finger round `mid`.
func loop(mid: Vector2, r: float, start := 0.0) -> void:
	touch(2, mid + Vector2.from_angle(start) * r, true)
	for k in range(1, 25):
		drag(2, mid + Vector2.from_angle(start + TAU * k / 24.0) * r)
		await frames(1)
	touch(2, mid + Vector2.from_angle(start) * r, false)
	await frames(3)


func ready_to_play() -> bool:
	return await wait_until(func(): return level.play == "play" and level.grouping.is_empty() and level._regroup_in < 0.0, 2000)


## The robot looks the wish's way, by taps on kid `side`'s eye sign.
func badge_to_way(side: int) -> void:
	var was: int = level.grow
	for guard in 6:
		if level.robot_way == level.wish["way"] or level.grow > was:
			return
		await tap(3, level.badge_pos(side))
		await ready_to_play()


## Teaches the robot the wish's way with a loop: two plants alike in only that way are put together on open lawn and
## looped. Returns whether it glowed and the robot looks that way now.
func teach_by_loop() -> bool:
	var pair := []
	for a in level.plants:
		for b in level.plants:
			if a != b and pair.is_empty() and level.shared_ways([a, b]) == [level.wish["way"]]:
				pair = [a, b]
	if pair.is_empty():
		return false
	var mid := Vector2.INF
	var best := -1.0
	for ri in 5:
		for ai in 48:
			var q: Vector2 = BeltLevel.CENTRE + Vector2.from_angle(ai * TAU / 48.0) * (250.0 + ri * 25.0)
			if q.distance_to(level.cloud_at()) < 190.0:
				continue
			if level.robot_loops.any(func(lp): return q.distance_to(lp["centre"]) < float(lp["radius"]) + 60.0):
				continue
			var room := INF
			for c in level.plants:
				if not c in pair:
					room = minf(room, c.target_pos.distance_to(q))
			if room > best:
				best = room
				mid = q
	var side := (mid - BeltLevel.CENTRE).normalized().orthogonal()
	await move(pair[0], mid + side * 34.0)
	await move(pair[1], mid - side * 34.0)
	for c in level.plants:   # anything still too near goes further off
		if not c in pair and c.position.distance_to(mid) < 140.0:
			await move(c, mid + (c.position - mid).normalized() * 200.0)
	await loop(mid, 96.0, (BeltLevel.CENTRE - mid).angle())
	await frames(5)
	var glowing: bool = level.loops.any(func(l): return l.get("bloom", false))
	if not glowing or level.robot_way != level.wish["way"]:
		for l in level.loops:
			var ins: Array = level.inside(l["points"])
			print("      loop fade %.1f bloom %s holds %s shared %s" % [l["fade"], l.get("bloom", false), ins.map(func(c): return c.item["spec"]), level.shared_ways(ins)])
		print("      pair %s, robot looks %s, robot loops %d, mid %s" % [pair.map(func(c): return c.item["spec"]), level.robot_way, level.robot_loops.size(), mid])
	return glowing and level.robot_way == level.wish["way"]


## The robot groups wrong; a kid carries a plant into the loop where it goes (by the wish's way), and the robot learns.
## Returns whether the robot then looks the wish's way.
func teach_by_fix(side: int) -> bool:
	var was: int = level.grow
	for guard in 4:
		if level.robot_way == level.wish["way"] or level.grow > was:
			return true
		await tap(3, level.stone_pos(int(level.wish["k"]), side))
		await ready_to_play()
		if level.play != "play" or level.robot_loops.is_empty() or level.grow > was:
			return level.play != "play" or level.grow > was
		var done := false
		for g in level.robot_loops.size():
			if done:
				break
			var lp: Dictionary = level.robot_loops[g]
			for c in level.plants:
				if level.plants.find(c) in lp["members"]:
					continue
				if level.fix_way(c, g) == level.wish["way"]:
					await move(c, lp["centre"])
					await ready_to_play()
					done = true
					break
		if not done:
			return false
	return level.robot_way == level.wish["way"]


## Plays the current wish until the meadow grows: the robot is shown the way (`how`), then a stone is tapped.
func play_wish(side: int, how := "badge") -> bool:
	var was: int = level.grow
	await ready_to_play()
	print("      wish %s (robot looks: %s)" % [level.wish["id"], level.robot_way])
	match how:
		"loop":
			check(await teach_by_loop(), "a loop of plants alike only by %s glows, and the robot looks that way now" % level.wish["way"])
		"fix":
			check(await teach_by_fix(side), "a plant carried into the robot's loop where it goes: the robot learns %s" % level.wish["way"])
	for guard in 4:
		if level.grow > was:
			return true
		await ready_to_play()
		if level.play == "play":
			await badge_to_way(side)
			if level.grow > was:
				return true
			await ready_to_play()
			if level.grow > was:
				return true
			await tap(3, level.stone_pos(int(level.wish["k"]), side))
		await wait_until(func(): return level.grow > was, 1500)
	return level.grow > was


func kinds_of_wish() -> Array:
	var out := []
	for c in level.plants:
		if not c.item["kind"] in out:
			out.append(c.item["kind"])
	out.sort()
	return out


func make_level(players: int) -> void:
	Players.setup(players, PI / 2.0)
	level = load("res://scripts/play_groups.gd").new()
	root.add_child(level)
	await frames(20)


## The kids' rows, the cloud and the toys: apart, clear of each other and of the house buttons.
func check_layout(players: int) -> void:
	var things := []   # [pos, radius, what]
	for side in players:
		things.append([level.badge_pos(side), level.BADGE_R, "sign %d" % side])
		for k in [2, 3, 4]:
			things.append([level.stone_pos(k, side), level.STONE_SIZE, "stone %d/%d" % [k, side]])
	for a in HomeButton.SPOT_ANGLES:
		things.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R, "house"])
	things.append([level.cloud_at(), 60.0 * level.CLOUD_SCALE, "cloud"])
	var ok := true
	var bad := ""
	for i in things.size():
		for j in range(i + 1, things.size()):
			if things[i][0].distance_to(things[j][0]) < things[i][1] + things[j][1] + 4.0:
				ok = false
				bad += " %s/%s" % [things[i][2], things[j][2]]
	check(ok, "%d players: every kid's eye sign and stones, the cloud and the house buttons all stand apart%s" % [players, bad])


func _initialize() -> void:
	Engine.time_scale = 8.0
	var sd := 11   # (another: -- seed=5)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seed="):
			sd = a.trim_prefix("seed=").to_int()
	seed(sd)
	await make_level(1)
	check(level.plants.size() == level.wish["items"].size() and level.plants.size() >= 8, "the meadow opens with %d plants" % level.plants.size())
	check(level.grow == 0 and level.toys.is_empty() and level.robot_way == level.wish["way"],
		"no toys yet, and the robot looks the first wish's way (%s, %d groups)" % [level.wish["way"], level.wish["k"]])
	check(level.classes(level.wish["way"]).size() == level.wish["k"], "the lawn has exactly the wish's number of groups that way")
	check(level.plants.all(func(c): return c.position.distance_to(level.cloud_at()) >= level.CLOUD_CLEAR - 1.0), "no plant under the wish cloud")
	check_layout(1)
	var m: Dictionary = level._tutorial_move()
	check(m.has("at") and m["at"].distance_to(level.stone_pos(int(level.wish["k"]), 0)) < 1.0, "the guided round: the hand shows tapping the right stone")
	check(await wait_until(func(): return level.hand.showing, 2500), "the hand shows as the meadow opens")

	# Every touch does something.
	var n0: int = level.ripples.size()
	var empty := Vector2.INF
	for ai in 36:
		var q: Vector2 = BeltLevel.CENTRE + Vector2.from_angle(ai * TAU / 36.0) * 300.0
		if level._drawable(q) and level.plants.all(func(c): return c.position.distance_to(q) > 90.0):
			empty = q
			break
	await tap(4, empty)
	check(level.ripples.size() > n0, "a tap on the lawn: a ripple")
	var pc: Card = level.plants[0]
	await tap(4, pc.position)
	check(pc._sway > 0.0 or pc._spin > 0.0, "a tap on a plant: it sways")
	await loop(empty, 60.0)
	check(level.loops.size() > 0 and level.loops[-1]["fade"] >= 0.0, "a loop round nothing fades away")

	# Wish 1: the robot already looks the right way: a stone.
	var ways := [level.wish["way"]]
	var ks := [level.wish["k"]]
	var kinds := [kinds_of_wish()]
	check(await play_wish(0), "wish 1 (%s) came true with a tap on a stone" % ways[0])
	check(level.toys.has("butterflies") and level.butterflies.size() == level.FLY_START, "after the first wish: butterflies")
	check(level.robot_way != level.wish["way"], "the robot still looks the old way (%s), not %s" % [level.robot_way, level.wish["way"]])
	check(level.look == 1, "a new look")

	# Wish 2: the robot is wrong first; a loop teaches it.
	await ready_to_play()
	var was_dots: int = level.dots
	await tap(3, level.stone_pos(int(level.wish["k"]), 0))
	await ready_to_play()
	check(level.play == "play" and level.dots < level.wish["k"] and was_dots == 0, "looking the wrong way, the robot's loops don't match the wish")
	# A butterfly visits a glowing loop; a tap sends it off.
	ways.append(level.wish["way"])
	ks.append(level.wish["k"])
	kinds.append(kinds_of_wish())
	var taught_ok := await teach_by_loop()
	check(taught_ok, "a loop of plants alike only by %s glows, and the robot looks that way now" % level.wish["way"])
	check(await wait_until(func(): return level.butterflies.any(func(b): return b["rest"] != null and b["pos"].distance_to(b["rest"].position) < 50.0), 1500),
		"a butterfly comes to rest on a glowing loop")
	var bi := -1
	for i in level.butterflies.size():
		if level.butterflies[i]["rest"] != null:
			bi = i
	await tap(4, level.butterflies[bi]["pos"])
	check(level.butterflies[bi]["rest"] == null and level.butterflies[bi]["away"] > 0.0, "a tap on a butterfly: it flutters off")
	check(await play_wish(0), "wish 2 (%s) came true" % ways[1])
	check(level.toys.has("can") and level.can["home"] != Vector2.ZERO, "after the second wish: the watering can")

	# The can: dragged over a plant it sways; over the lawn, little flowers sprout; let go, it goes home.
	await ready_to_play()
	var cp: Vector2 = level.can["pos"]
	var target: Card = level.plants[0]
	touch(6, cp, true)
	await frames(2)
	for k in range(1, 30):
		var spot: Vector2 = target.position - Vector2(40, -20).rotated(level.facing(target.position) + 0.55) + Vector2(0, -30).rotated(level.facing(target.position))
		drag(6, cp.lerp(spot, k / 29.0))
		await frames(2)
	await frames(40)
	check(level._watered.has(target), "the can over a plant: it sways under the water")
	var lawn := Vector2.INF
	for ai in 36:
		var q: Vector2 = BeltLevel.CENTRE + Vector2.from_angle(ai * TAU / 36.0) * 330.0
		if level.plants.all(func(c): return c.position.distance_to(q) > 130.0):
			lawn = q
			break
	for k in 40:
		drag(6, lawn + Vector2(k * 2.0, 0))
		await frames(3)
	check(level.sprouts.size() > 0, "the can over the lawn: little flowers sprout (%d)" % level.sprouts.size())
	touch(6, lawn, false)
	await frames(120)
	check(level.can["held"] < 0 and level.can["pos"].distance_to(level.can["home"]) < 20.0, "let go, the can goes home")

	# Wish 3: a plant carried into the robot's loop teaches it.
	ways.append(level.wish["way"])
	ks.append(level.wish["k"])
	kinds.append(kinds_of_wish())
	check(await play_wish(0, "fix"), "wish 3 (%s) came true" % ways[2])
	check(level.toys.has("pond"), "after the third wish: the pond")
	await ready_to_play()
	await frames(10)
	var pad: int = level.frog["pad"]
	await tap(4, level.toys["pond"]["pos"])
	check(level.frog["pad"] != pad and not level.pond_rings.is_empty(), "a tap on the pond: a splash, and the frog hops")

	# Wishes 4 to 6 (the eye sign), every one different.
	for w in 3:
		ways.append(level.wish["way"])
		ks.append(level.wish["k"])
		kinds.append(kinds_of_wish())
		check(await play_wish(0), "wish %d (%s, %d groups) came true" % [w + 4, ways[-1], ks[-1]])
	var repeats := 0
	for i in range(1, ways.size()):
		if ways[i] == ways[i - 1]:
			repeats += 1
	var distinct := {}
	for w in ways:
		distinct[w] = true
	check(repeats == 0 and distinct.size() == 4, "each wish a new way, all four ways: %s" % [ways])
	check(ks.has(2) and ks.has(3), "2 groups at first, then 3: %s" % [ks])
	var same_kinds := 0
	for i in range(1, kinds.size()):
		if kinds[i] == kinds[i - 1]:
			same_kinds += 1
	check(same_kinds == 0, "new plants for every wish")
	check(level.butterflies.size() > level.FLY_START, "more butterflies as the meadow keeps growing (%d)" % level.butterflies.size())

	# The hint: none for HINT_WAIT seconds after progress, then the hand shows the next step.
	await ready_to_play()
	level.goal_at = level.time
	await frames(30)
	check(not level.hand.showing, "after progress, no hint at first")
	var t0: float = level.time
	check(await wait_until(func(): return level.hand.showing, 6000), "a quiet table: the hint hand shows after %.0f s" % (level.time - t0))
	var hm: Dictionary = level.hand.move
	var hint_ok: bool = hm.has("at") and (hm["at"].distance_to(level.badge_pos(0)) < 1.0 if level.robot_way != level.wish["way"] \
		else hm["at"].distance_to(level.stone_pos(int(level.wish["k"]), 0)) < 1.0)
	check(hint_ok and level.time - t0 >= level.HINT_WAIT - 3.0, "the hint shows the eye sign or the right stone")

	# An idle table: a fresh meadow.
	level.last_touch = level.time - BeltLevel.IDLE_RESET - 1.0
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.butterflies.is_empty() and level.look == 0 and level.robot_way == level.wish["way"],
		"an idle table: a fresh meadow")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: a row at every seat, and the wishes still come true from every seat.
	for players in [2, 3, 4]:
		await make_level(players)
		check_layout(players)
		var ok := true
		for w in 3:
			ok = ok and await play_wish(w % players, "badge" if w != 1 else "loop")
		check(ok, "%d players: three wishes came true, from different seats" % players)
		var clear := true
		for t in level.toys:
			if t == "butterflies":
				continue
			for side in players:
				for k in [2, 3, 4]:
					if level.stone_pos(k, side).distance_to(level.toys[t]["pos"]) < 100.0:
						clear = false
				if level.badge_pos(side).distance_to(level.toys[t]["pos"]) < 100.0:
					clear = false
		check(clear, "%d players: the toys stand clear of the kids' rows" % players)
		level.queue_free()
		await frames(5)
	Players.setup(1, PI / 2.0)
	print("groups play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
