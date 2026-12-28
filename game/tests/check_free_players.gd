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
				ok = false; why = "a thing off the sand"
			for d in things:
				if d != c and d.target_pos.distance_to(p) < Free.THING_GAP - 1.0:
					ok = false; why = "two things too close"
			if n > 1 and not Free.in_slice(p, Players.seat_of(p), Free.THING_GAP * 0.5 - 1.0):
				ok = false; why = "a thing on the line between two kids"
		check(ok, "%s: %d things on the sand, apart%s%s" % [tag, total, ", each in a kid's slice" if n > 1 else "",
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
		# The sand tray: every kid has the same tray at their seat, clear of the house buttons, with their own car
		# and ball in it, and their own buried things in their slice.
		var same := true
		var clear := true
		var own_slice := true
		for s in n:
			for k in Free.SLOTS.size():
				var q: Vector2 = level.slot_pos(s, k)
				var rel := angle_difference(Players.seats[s], (q - C).angle())
				if absf(rel - angle_difference(Players.seats[0], (level.slot_pos(0, k) - C).angle())) > 0.001 \
						or absf(q.distance_to(C) - level.slot_pos(0, k).distance_to(C)) > 0.01:
					same = false
				for h in HomeButton.SPOT_ANGLES:
					if q.distance_to(C + Vector2.from_angle(h) * HomeButton.SPOT_R) < HomeButton.R + Free.TOOL_SIZE + 4.0:
						clear = false
				if q.distance_to(C) + Free.TOOL_SIZE > BeltLevel.TABLE_R - 4.0 or q.distance_to(C) - Free.TOOL_SIZE < Free.SAND_R:
					clear = false
				if n > 1 and Players.seat_of(q) != s:
					own_slice = false
		check(same and clear and own_slice, "%s: every kid has the same tray (%d slots) at the same place by their seat, on the boards, clear of the house buttons%s" % [tag, Free.SLOTS.size(), " (same %s, clear %s, own slice %s)" % [same, clear, own_slice] if not (same and clear and own_slice) else ""])
		var toys_ok: bool = level.toys.size() == 2 * n
		for t in level.toys:
			toys_ok = toys_ok and not t.out and t.position.distance_to(level.slot_pos(t.seat, Free.SLOTS.find(t.kind))) < 1.0
		check(toys_ok, "%s: a car and a ball in every kid's tray" % tag)
		var hid_ok: bool = level.buried.size() == Free.buried_each() * n
		for s in n:
			var mine: Array = level.buried.filter(func(b): return Players.seat_of(b.target_pos) == s)
			hid_ok = hid_ok and mine.size() == Free.buried_each()
			for b in mine:
				hid_ok = hid_ok and (n == 1 or Free.in_slice(b.target_pos, s, Free.THING_GAP * 0.5 - 1.0))
				for c in level.things:
					hid_ok = hid_ok and c.target_pos.distance_to(b.target_pos) >= Free.THING_GAP - 1.0
		check(hid_ok, "%s: %d buried thing%s in each kid's own slice, apart from the rest" % [tag, Free.buried_each(),
			"" if Free.buried_each() == 1 else "s"])
		# Every kid can draw in the sand in front of them and build a castle with their own bucket.
		var drew := true
		var built := true
		for s in n:
			# In front of them, where the finger lands furthest from any piece (a finger on a piece picks it up).
			var best_off := 0.0
			var best_room := -1.0
			for k in 11:
				var off := (k - 5) * 0.1
				var p := C + Vector2.from_angle(Players.seats[s] + off) * (Free.SAND_R - 20.0)
				var room := INF
				for nd in level.get_children():
					if nd is Card and nd.visible:
						room = minf(room, nd.position.distance_to(p))
				if room > best_room:
					best_room = room
					best_off = off
			var a0: Vector2 = C + Vector2.from_angle(Players.seats[s] + best_off) * (Free.SAND_R - 20.0)
			var a1: Vector2 = C + Vector2.from_angle(Players.seats[s] + best_off + 0.12) * (Free.SAND_R - 20.0)
			touch(2, a0, true)
			await frames(1)
			for k in 8:
				drag(2, a0.lerp(a1, (k + 1) / 8.0))
				await frames(1)
			touch(2, a1, false)
			await frames(2)
			drew = drew and level.height_at(a0.lerp(a1, 0.5)) <= Free.GROOVE_H
			var before: int = level.castles.size()
			var spot: Vector2 = C + Vector2.from_angle(Players.seats[s] - 0.1) * (Free.SAND_R - 28.0)
			await carry(level.slot_pos(s, 0), spot)
			built = built and level.castles.size() == before + 1
		check(drew and built, "%s: every kid can draw in the sand in front of them and build with their own bucket%s" % [tag,
			"" if drew and built else " (drew %s, built %s)" % [drew, built]])
		root.remove_child(level)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 15 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
