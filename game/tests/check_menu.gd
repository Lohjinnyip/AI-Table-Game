extends SceneTree
## Check: the start screen (AI or Jawi), the menus, choosing a world, the house buttons, and going back to the start
## screen when idle.
## Touches go through the viewport (push_input), as real ones do. Run from the game folder:
##   godot --headless --path . --script res://tests/check_menu.gd
## Exits with code 1 if a check fails.

var failed := 0
var game: Node


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(i: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = pos
	e.pressed = pressed
	root.push_input(e, true)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait(seconds: float) -> void:
	var start := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - start) * Engine.time_scale < seconds * 1000.0:
		await process_frame


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = pos
	root.push_input(e, true)


func tap(i: int, pos: Vector2) -> void:
	touch(i, pos, true)
	touch(i, pos, false)


## Chooses world `i` on the menu, then `players` on the player picker, tapping the set of buttons by the edge at
## `edge` (an angle: PI / 2 = the bottom edge).
func choose(i: int, players := 1, edge := PI / 2.0) -> void:
	tap(0, game.menu.tile_pos(i))
	await wait(1.0)   # the tile squishes (0.35 s), then the picker ignores taps while that finger is still lifting
	if game.picker == null:
		print("   (no picker after tapping place %d)" % i)
		return
	var hit := false
	for b in game.picker.buttons():
		if b[2] == players and absf(wrapf((b[0] - Menu.CENTRE).angle() - edge, -PI, PI)) < 0.6:
			tap(0, b[0])
			hit = true
			break
	if not hit:
		print("   (no %d-player button by that edge)" % players)
	elif game.picker != null and game.picker.chosen < 0:
		print("   (the picker didn't take the tap: its time %.2f)" % game.picker.time)
	await wait(0.8)


func crayon_layers() -> int:
	return game.find_children("*", "CrayonLayer", true, false).size()


func _initialize() -> void:
	game = load("res://game.tscn").instantiate()
	root.add_child(game)
	await frames(5)
	check(game.start != null and game.menu == null and game.world == null and not game.home.visible,
		"the game starts at the start screen (AI or Jawi)")
	var sp: StartPick = game.start
	var start_clear := true
	for step in 72:   # the two big bubbles, as they float round: inside the table, clear of the gear buttons
		sp.spin = step * TAU / 72.0
		for i in 2:
			var p := sp.bubble_pos(i)
			start_clear = start_clear and p.distance_to(StartPick.CENTRE) + StartPick.BUBBLE_R < StartPick.TABLE_R - 20.0
			for g in sp.settings.spots():
				start_clear = start_clear and p.distance_to(g) > StartPick.BUBBLE_R + SettingsButton.R
	check(start_clear, "the start screen's bubbles stay on the table, clear of the gear buttons")
	sp.spin = 0.0
	tap(0, sp.bubble_pos(0))
	await wait(0.7)
	check(game.start == null and game.menu != null and Menu.side == "ai" and Menu.worlds().size() == 15,
		"tapping AI opens the menu of the 15 AI worlds")
	# Worlds get made one by one (other sessions add theirs), so this doesn't fix how many are ready: every world
	# with a scene must load, and the empty places are found as they are.
	var ready := 0
	var scenes_load := true
	var empty: Array[int] = []
	for i in Menu.WORLDS.size():
		if Menu.is_ready(i):
			ready += 1
			scenes_load = scenes_load and ResourceLoader.exists(Menu.WORLDS[i]["scene"])
		else:
			empty.append(i)
	check(Menu.WORLDS.size() == 15 and Menu.is_ready(1) and Menu.is_ready(3) and scenes_load,
		"the menu shows 15 places (%d ready); worlds 2 and 4 are ready, and every ready world's scene exists" % ready)
	var titled := true
	for lang in Menu.TEXT:
		for w in Menu.WORLDS:
			titled = titled and Menu.TEXT[lang].has(w["id"])
		titled = titled and Menu.TEXT[lang].size() == Menu.WORLDS.size()
	check(titled, "every place has a title in EN, MS and ZH (same keys)")
	# The crayon look bakes the titles with the bubbles and shows only a band of that picture: the outer titles curve
	# outside the outer bubbles, so the band must reach them (it didn't, 31 Dec 2026: only the 5 inner titles showed).
	if not PixelScreen.on:
		var rings: Baked = game.menu._rings
		check(rings != null and rings.ring.y >= Menu.OUTER_TITLE_R + 8.0
			and rings.ring.x <= Menu.TITLE_R - Menu.TITLE_SIZE - 8.0,
			"the crayon menu shows every title, inner and outer ring")

	# All 15 fit on the round table without scrolling, at any turn of the rings: inside the rim, clear of the robot
	# and of each other, and the title band between the rings stays clear.
	var fits := true
	for step in 36:
		var turn := step * TAU / 36.0
		for i in Menu.WORLDS.size():
			var p := Menu.ring_pos(i, turn)
			var r := Menu.tile_r(i)
			var d := p.distance_to(Menu.CENTRE)
			if d + r > Menu.TABLE_R - 20 or d - r < Robot.BODY_R + 40:
				fits = false
			if d - r < Menu.TITLE_R + 6 and d + r + 4 > Menu.TITLE_R - Menu.TITLE_SIZE:
				fits = false   # a bubble in the titles' band
			for j in range(i + 1, Menu.WORLDS.size()):
				if p.distance_to(Menu.ring_pos(j, turn)) < r + Menu.tile_r(j) + 30:
					fits = false
	check(fits, "all 15 places fit at any turn, clear of the robot, the titles and each other")

	# The rings turn slowly, and stop while a finger is down.
	var menu: Menu = game.menu
	var spin0 := menu.spin
	await wait(1.0)
	check(menu.spin > spin0 and menu.spin - spin0 < 0.1, "the rings turn slowly")
	touch(3, Menu.CENTRE + Vector2(0, 300), true)
	await wait(1.5)
	var spin1 := menu.spin
	await wait(0.5)
	check(is_equal_approx(menu.spin, spin1), "the rings stop while a finger is down")
	touch(3, Menu.CENTRE + Vector2(0, 300), false)
	check(menu.tile_at(menu.tile_pos(12)) == 12 and menu.tile_at(Menu.CENTRE + Vector2(0, 300)) == -1,
		"a touch finds the right place as the rings turn, and a touch between the rings finds none")

	# Press and drag turns the rings with the finger (and doesn't open the world it started on); let go while
	# moving and they glide on gently, then ease back to the slow turn.
	var from := menu.tile_pos(12)
	var a0 := (from - Menu.CENTRE).angle()
	var s0 := menu.spin
	touch(4, from, true)
	for k in range(1, 11):
		drag(4, Menu.CENTRE + Vector2.from_angle(a0 + k * 0.05) * from.distance_to(Menu.CENTRE))
		await frames(1)
	var turned := wrapf(menu.spin - s0, -PI, PI)
	check(absf(turned - 0.5) < 0.02 and menu.tile_at(Menu.CENTRE + Vector2.from_angle(a0 + 0.5) * from.distance_to(Menu.CENTRE)) == 12,
		"dragging a bubble round turns the rings with the finger (%.2f of 0.5 rad), the bubble stays under it" % turned)
	touch(4, Menu.CENTRE + Vector2.from_angle(a0 + 0.5) * from.distance_to(Menu.CENTRE), false)
	await frames(2)
	check(game.world == null and game.menu != null, "letting go after a drag doesn't open a world")
	check(menu.spin_speed > Menu.SPIN_SPEED and menu.spin_speed <= Menu.FLING_MAX, "let go while moving: they glide on, gently")
	await wait(6.0)
	check(is_equal_approx(menu.spin_speed, Menu.SPIN_SPEED), "then they ease back to the slow turn")

	# An empty place only wiggles, on both rings.
	for i in empty.slice(0, 2):   # (when every world is made, there is nothing to wiggle and this just passes)
		tap(0, game.menu.tile_pos(i))
	await wait(0.6)
	check(game.world == null and game.menu != null, "tapping a world that isn't made yet stays on the menu")

	# Choosing a world asks how many players first (the picker over the menu); the house button goes back.
	tap(0, game.menu.tile_pos(1))
	await wait(0.6)
	check(game.picker != null and game.world == null and game.menu != null and game.home.visible,
		"tapping a world asks how many players first, over the menu, with the house button showing")
	touch(2, game.home.spots()[0], true)
	await wait(1.3)
	touch(2, game.home.spots()[0], false)
	await frames(3)
	check(game.picker == null and game.menu != null and game.world == null, "holding a house button on the picker goes back to the menu")
	# Two players, picked from the top edge: the game turns so seat 1 faces them, and the rim can't turn it.
	await choose(1, 2, -PI / 2.0)
	check(game.world != null and Players.count == 2 and not Players.can_turn()
		and absf(wrapf(BeltLevel.shared_turn - PI, -PI, PI)) < 0.5,   # turned to the tapped button, near the top
		"2 players picked at the top edge: the world opens turned to face them (%.2f rad), and the rim can't turn it" % BeltLevel.shared_turn)
	touch(2, game.home.spots()[0], true)
	await wait(1.3)
	touch(2, game.home.spots()[0], false)
	await frames(3)
	check(game.menu != null and Players.count == 1 and is_equal_approx(BeltLevel.shared_turn, 0.0),
		"back at the menu: one player again, and the game unturned")

	# Choosing the training-data world (one player) starts its first level.
	await choose(1)
	check(game.world != null and game.menu == null, "tapping 'Teach the robot' starts that world")
	check(game.world.level.get_script().resource_path.get_file() == "level_shop_play.gd", "it opens as a play space (the Fruit shop)")
	check(game.home.visible, "the house buttons show during a game")
	check(crayon_layers() == 1, "there is one crayon layer, not two")

	# A quick tap on a house button doesn't end the game, and the level never sees that touch.
	var house: Vector2 = game.home.spots()[0]
	touch(1, house, true)
	await wait(0.3)
	check(game.world.level.touches.is_empty(), "a touch on a house button doesn't reach the level")
	touch(1, house, false)
	await wait(0.3)
	check(game.world != null, "a quick tap on a house button keeps playing")

	# Holding a house button goes back to the menu.
	touch(2, game.home.spots()[1], true)
	await wait(1.3)
	touch(2, game.home.spots()[1], false)
	await frames(3)
	check(game.menu != null and game.world == null and not game.home.visible, "holding a house button goes back to the menu")

	# "Missing examples" (world 4) opens its garden.
	await choose(3)
	check(game.world != null and game.world.get_script().resource_path.get_file() == "play_missing.gd",
		"tapping 'Missing examples' opens the garden as a play space")
	touch(2, game.home.spots()[0], true)
	await wait(1.3)
	touch(2, game.home.spots()[0], false)
	await frames(3)

	# Nobody touches during a game for a minute: back to the menu for the next visitors.
	await choose(1)
	Engine.time_scale = 100.0   # 10 minutes in a few seconds
	await wait(game.IDLE_TO_MENU + 2.0)
	Engine.time_scale = 1.0
	await frames(3)
	check(game.start != null and game.menu == null and game.world == null,
		"after %d s with no touches, the game goes back to the start screen" % game.IDLE_TO_MENU)

	# The Jawi side: its own menu, one ring of three bigger bubbles, and a house button back to the start screen.
	sp = game.start
	sp.spin = 0.0
	tap(0, sp.bubble_pos(1))
	await wait(0.7)
	check(game.menu != null and Menu.side == "jawi" and Menu.worlds().size() == 3, "tapping Jawi opens the Jawi menu (3 games)")
	var jawi_titled := true
	for w in Menu.JAWI_WORLDS:
		for l in ["en", "ms", "zh"]:
			jawi_titled = jawi_titled and Menu.title_words(w["id"]).has(l)
	check(jawi_titled, "every Jawi game has a title in English, Malay and Chinese (Jawi: from the Malay)")
	var jawi_clear := true
	for step in 72:
		var turn := step * TAU / 72.0
		for i in 3:
			var p := Menu.ring_pos(i, turn)
			jawi_clear = jawi_clear and p.distance_to(Menu.CENTRE) - Menu.tile_r(i) > Robot.BODY_R + 20.0
			for j in range(i + 1, 3):
				jawi_clear = jawi_clear and p.distance_to(Menu.ring_pos(j, turn)) > Menu.tile_r(i) + Menu.tile_r(j) + 30.0
			for b in game.menu.back_button.spots() + game.menu.settings.spots():
				jawi_clear = jawi_clear and p.distance_to(b) > Menu.tile_r(i) + SettingsButton.R
	check(jawi_clear, "the Jawi bubbles never touch each other, the robot or the rim buttons")
	tap(0, game.menu.back_button.spots()[0])
	await wait(0.3)
	check(game.start != null and game.menu == null, "the menu's house button goes back to the start screen")
	game.start.spin = 0.0
	tap(0, game.start.bubble_pos(0))
	await wait(0.7)
	check(Menu.side == "ai" and game.menu != null, "and AI can be picked again")
	Menu.side = "ai"

	print("menu checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
