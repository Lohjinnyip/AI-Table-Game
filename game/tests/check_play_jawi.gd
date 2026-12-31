extends SceneTree
## Check: the Jawi games (play_jawi_*.gd) as play spaces. For each game and 1 to 4 players: it opens with a wish and
## something to do, the hint hand's move works, and played by machine (the hint hand's next_move, as touches) wishes
## keep coming true and the place grows, never stalling. A piece that doesn't fit never ends anything.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_jawi.gd [-- huruf]
## Exits with code 1 if a check fails.

const GAMES := ["huruf", "padan", "susun"]
const WISHES := 5          # wishes to see come true in a row, per game and player count
const MOVES_MAX := 160     # moves allowed for them (a stall fails)

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for f in n:
		await process_frame


## Plays `m` (a next_move) as a real finger would, in the level's own frame.
func perform(level: Node, m: Dictionary) -> void:
	if m.has("at"):
		level._touch_down(7, m["at"])
		await frames(2)
		level._touch_up(7, m["at"], false)
		return
	var from: Vector2 = m["from"]
	var to: Vector2 = m["to"]
	level._touch_down(7, from)
	await frames(2)
	for k in 6:
		level._touch_move(7, from.lerp(to, (k + 1) / 6.0))
		await frames(1)
	await frames(2)
	level._touch_up(7, to, false)


func _initialize() -> void:
	var only := OS.get_cmdline_user_args()
	Engine.time_scale = 3.0
	for id in GAMES:
		if not only.is_empty() and not id in only:
			continue
		var path := "res://scripts/play_jawi_%s.gd" % id
		if not ResourceLoader.exists(path):
			print("(no %s yet)" % path)
			continue
		for n in [1, 2, 3, 4]:
			await _play(id, path, n)
	Engine.time_scale = 1.0
	print("jawi play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)


func _play(id: String, path: String, n: int) -> void:
	if id == "susun" and n == 1:
		var joined := true
		var bad := []
		for g in load(path).WORDS.values():
			for w in g:
				if "".join(w[3]) != w[2]:
					joined = false
					bad.append(w[1])
		check(joined, "susun: every word's parts join into its Jawi spelling%s" % ("" if joined else " (not: %s)" % [bad]))
	Players.setup(n, PI / 2.0)
	BeltLevel.talked.clear()
	var script: Script = load(path)
	if script == null or not script.can_instantiate():
		check(false, "%s loads" % path)
		return
	var level: Node = script.new()
	root.add_child(level)
	await frames(30)
	var first: Dictionary = level.next_move()
	check(level.play == "play" and level.wish_pic != "" and level.wish_total > 0 and not first.is_empty(),
		"%s, %d players: it opens with a wish (%s) and a move to make" % [id, n, level.wish_pic])
	var bad: Dictionary = level.wrong_move()
	if not bad.is_empty():
		var before: int = level.wish_done
		var card: Card = bad["card"]
		await perform(level, bad)
		await frames(40)
		check(level.wish_done == before and is_instance_valid(card) and card.state == "rest" and level.play == "play",
			"%s, %d players: a piece that doesn't fit changes nothing (it wiggles or slides back)" % [id, n])
	var moves := 0
	var stalls := 0
	var looks := {}
	while level.grow < WISHES and moves < MOVES_MAX:
		var m: Dictionary = level.next_move()
		if m.is_empty() or level.play != "play":
			stalls += 1
			await frames(10)
			if stalls > 400:
				break
			continue
		await perform(level, m)
		moves += 1
		looks[level.look] = true
		await frames(12)
	check(level.grow >= WISHES, "%s, %d players: %d wishes came true in a row by playing (%d moves), never stuck" % [id, n,
		level.grow, moves])
	check(looks.size() >= 3, "%s, %d players: the place grew new looks (%d)" % [id, n, looks.size()])
	var faced := true
	for c in level.get_children():
		if c is Card and c.state == "rest":
			faced = faced and absf(angle_difference(c.target_rot, level.facing(c.target_pos))) < 0.05
	check(faced, "%s, %d players: every piece faces the nearest edge" % [id, n])
	level.queue_free()
	await frames(3)
