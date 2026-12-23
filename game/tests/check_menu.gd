extends SceneTree
## Check: the start menu, choosing a world, the house buttons, and going back to the menu when idle.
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


func tap(i: int, pos: Vector2) -> void:
	touch(i, pos, true)
	touch(i, pos, false)


func crayon_layers() -> int:
	return game.find_children("*", "CrayonLayer", true, false).size()


func _initialize() -> void:
	game = load("res://game.tscn").instantiate()
	root.add_child(game)
	await frames(5)
	check(game.menu != null and game.world == null and not game.home.visible, "the game starts at the menu")
	var ready := 0
	for i in Menu.WORLDS.size():
		if Menu.is_ready(i):
			ready += 1
	check(Menu.WORLDS.size() == 15 and ready == 1, "the menu shows 15 places: 1 ready, 14 empty")
	var titled := true
	for lang in Menu.TEXT:
		for w in Menu.WORLDS:
			titled = titled and Menu.TEXT[lang].has(w["id"])
		titled = titled and Menu.TEXT[lang].size() == Menu.WORLDS.size()
	check(titled, "every place has a title in EN, MS and ZH (same keys)")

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

	# An empty place only wiggles, on both rings.
	tap(0, game.menu.tile_pos(0))
	tap(0, game.menu.tile_pos(9))
	await wait(0.6)
	check(game.world == null and game.menu != null, "tapping a world that isn't made yet stays on the menu")

	# Choosing the training-data world starts its first level.
	tap(0, game.menu.tile_pos(1))
	await wait(0.8)
	check(game.world != null and game.menu == null, "tapping 'Teach the robot' starts that world")
	check(game.world.level.get_script().resource_path.get_file() == "level_teach.gd", "it starts with level 1")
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

	# Nobody touches during a game for a minute: back to the menu for the next visitors.
	tap(0, game.menu.tile_pos(1))
	await wait(0.8)
	Engine.time_scale = 10.0
	await wait(game.IDLE_TO_MENU + 2.0)
	Engine.time_scale = 1.0
	await frames(3)
	check(game.menu != null and game.world == null, "after %d s with no touches, the game goes back to the menu" % game.IDLE_TO_MENU)

	print("menu checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
