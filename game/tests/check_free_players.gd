extends SceneTree
## Check: game 15, the sandbox, with 1 to 4 players (docs/PLAYERS-PLAN.md). 1 player: sixteen things round the whole
## floor. 2 to 4: each kid gets their own kinds (both copies of each, so a pair is right in front of them), inside their
## own slice, clear of its edges, apart from each other; the reaction stones stay shared round the robot. Every kid can
## teach a reaction to one of their own things.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_free_players.gd
## Exits with code 1 if a check fails. Seeded.

const Free := preload("res://scripts/game_free.gd")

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


func carry(from: Vector2, to: Vector2) -> void:
	touch(1, from, true)
	await frames(2)
	drag(1, from.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await frames(3)


func _initialize() -> void:
	seed(15)
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0
	var C := BeltLevel.CENTRE
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = Free.new()
		root.add_child(level)
		await frames(20)
		var tag := "%d player%s" % [n, "" if n == 1 else "s"]
		var things: Array = level.things
		var total := Free.SETS_PER_RUN * Free.KINDS_PER_SET * Free.COPIES
		var ok := things.size() == total
		var why := "" if ok else "%d things" % things.size()
		for c in things:
			var p: Vector2 = c.target_pos
			var r := p.distance_to(C)
			if r < Free.FIELD_IN - 1.0 or r > Free.FIELD_OUT + 1.0:
				ok = false; why = "a thing off the rug"
			for d in things:
				if d != c and d.target_pos.distance_to(p) < Free.THING_GAP - 1.0:
					ok = false; why = "two things too close"
			if n > 1 and not Free.in_slice(p, Players.seat_of(p), Free.THING_GAP * 0.5 - 1.0):
				ok = false; why = "a thing on the line between two kids"
		check(ok, "%s: %d things on the rug, apart%s%s" % [tag, total, ", each in a kid's slice" if n > 1 else "",
			(" (" + why + ")") if why != "" else ""])
		if n > 1:
			var share := Players.share(Free.SETS_PER_RUN * Free.KINDS_PER_SET)
			var own := true
			for s in n:
				var mine: Array = things.filter(func(c): return Players.seat_of(c.target_pos) == s)
				var kinds := {}
				for c in mine:
					kinds[c.item["kind"]] = kinds.get(c.item["kind"], 0) + 1
				if mine.size() != share[s] * Free.COPIES or kinds.values().any(func(k): return k != Free.COPIES):
					own = false
					print("   seat %d: %s" % [s + 1, kinds])
			check(own, "%s: every kid has their own kinds, both copies of each, in front of them (%s things each)" % [tag,
				share.map(func(k): return k * Free.COPIES)])
			var twins_apart := true
			for c in things:
				for d in things:
					if c != d and c.item["kind"] == d.item["kind"] and c.target_pos.distance_to(d.target_pos) <= Free.LINK:
						twins_apart = false
			check(twins_apart, "%s: twins start apart (the robot's loop comes when a kid brings them together)" % tag)
		# Every kid teaches one of their own things (a stone from round the robot, carried out to it).
		var taught_all := true
		for s in n:
			var mine: Array = things.filter(func(c): return Players.seat_of(c.target_pos) == s and not c.taught)
			if mine.is_empty():
				taught_all = false
				continue
			var t: Card = mine[0]
			var best := 0
			for i in Free.STONE_ANGLES.size():
				if level.stone_pos(i).distance_to(t.position) < level.stone_pos(best).distance_to(t.position):
					best = i
			await carry(level.stone_pos(best), t.position)
			await frames(5)
			taught_all = taught_all and t.taught
		check(taught_all, "%s: every kid can teach a reaction to one of their own things" % tag)
		root.remove_child(level)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 15 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
