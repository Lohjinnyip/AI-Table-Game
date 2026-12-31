extends SceneTree
## Check: the language picker on the menu (scripts/settings_button.gd): the gear buttons, the panel, switching
## language, and that the menu ignores touches while the panel is open. Run from the game folder:
##   godot --headless --path . --script res://tests/check_language.gd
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


func tap(i: int, pos: Vector2) -> void:
	touch(i, pos, true)
	touch(i, pos, false)


func wait(seconds: float) -> void:
	var start := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - start) * Engine.time_scale < seconds * 1000.0:
		await process_frame


func _initialize() -> void:
	game = load("res://game.tscn").instantiate()
	root.add_child(game)
	await wait(0.2)
	game.start.chosen.emit("ai")   # (the start screen: AI)
	await wait(0.2)
	var menu: Menu = game.menu
	var s: SettingsButton = menu.settings
	check(Menu.lang == "ms" and s != null and not s.is_open(), "the menu starts in Malay with the panel shut")

	# The gear buttons: inside the table, clear of the turning bubbles at every turn and of the robot.
	var clear := true
	for p in s.spots():
		var d := p.distance_to(Menu.CENTRE)
		clear = clear and d + SettingsButton.R <= Menu.TABLE_R
		for step in 72:
			for i in Menu.WORLDS.size():
				if p.distance_to(Menu.ring_pos(i, step * TAU / 72.0)) < Menu.tile_r(i) + SettingsButton.R:
					clear = false
	check(clear and s.spots().size() == 2, "two gear buttons, inside the rim and never under a turning bubble")

	# The panel fits on the table, whichever button opens it.
	var fits := true
	for spot in 2:
		s.open_spot = spot
		var h := SettingsButton.PANEL / 2.0
		for c in [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(-h.x, h.y), Vector2(h.x, h.y)]:
			fits = fits and (s.panel_pos() + c.rotated(s.panel_rot())).distance_to(Menu.CENTRE) < Menu.TABLE_R - 20
	s.close()
	check(fits, "the panel fits on the round table from either button")

	# A tap on a gear opens the panel; the rings don't pick a world.
	tap(0, s.spots()[1])
	await wait(0.1)
	check(s.is_open() and s.open_spot == 1 and menu._picked < 0, "tapping a gear opens the panel (and opens no game)")

	# While open, the menu ignores touches: a tap on a bubble outside the panel only closes the panel.
	var far := -1
	for i in Menu.WORLDS.size():
		if Menu.is_ready(i) and s.to_panel(menu.tile_pos(i)).length() > SettingsButton.PANEL.length() / 2.0 + 90.0:
			far = i
			break
	tap(0, menu.tile_pos(far))
	await wait(0.6)
	check(not s.is_open() and menu._picked < 0 and game.picker == null,
		"with the panel open, a tap outside it closes it and opens no game")

	# Pick English, then Malay, from the other gear.
	tap(0, s.spots()[0])
	await wait(0.1)
	tap(0, s.row_pos(0))
	await wait(0.6)
	check(Menu.lang == "en" and not s.is_open(), "tapping English switches the menu to English and closes the panel")
	tap(0, s.spots()[0])
	await wait(0.1)
	tap(0, s.row_pos(1))
	await wait(0.6)
	check(Menu.lang == "ms" and not s.is_open(), "tapping Bahasa Melayu switches the menu to Malay and closes the panel")

	# The x closes it without changing anything.
	tap(0, s.spots()[0])
	await wait(0.1)
	tap(0, s.close_pos())
	await wait(0.1)
	check(Menu.lang == "ms" and not s.is_open(), "the x closes the panel and keeps the language")

	# Chinese; the font can draw it.
	tap(0, s.spots()[1])
	await wait(0.1)
	tap(0, s.row_pos(2))
	await wait(0.6)
	check(Menu.lang == "zh", "tapping 中文 switches to Chinese")
	var font := ThemeDB.fallback_font
	var cjk := false
	for f in font.fallbacks:
		cjk = cjk or f is SystemFont
	check(cjk, "the system's Chinese font is a fallback of the game's font")
	var w := font.get_string_size("中文", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	print("   (\"中文\" measures %.1f px at 24; English \"English\" %.1f)" % [w,
		font.get_string_size("English", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x])

	# Jawi: the fourth row; its font draws every Jawi letter; every Malay line and name has its Jawi.
	tap(0, s.spots()[1])
	await wait(0.1)
	tap(0, s.row_pos(3))
	await wait(0.6)
	check(Menu.lang == "jawi", "tapping جاوي switches to Jawi")
	var jawi_font: Font = load(Lang.JAWI_FONT)
	var letters := true
	for c in "چڠڤݢۏڽکء؟،":
		letters = letters and jawi_font.has_char(c.unicode_at(0))
	check(font.fallbacks.has(jawi_font) and letters, "the Jawi font is a fallback of the game's font and has every Jawi letter")
	var re := RegEx.create_from_string("\"ms\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"")
	var without := []
	var lines := 0
	Lang.missing.clear()
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"):
			for m in re.search_all(FileAccess.get_file_as_string("res://scripts/" + f)):
				var rumi := m.get_string(1).replace("\\\"", "\"").replace("\\\\", "\\")
				lines += 1
				Lang.jawi(rumi)
				if Lang.missing.has(rumi):   # (a row may keep its Rumi on purpose, e.g. "AI")
					without.append(rumi)
	for l in Menu.TEXT["ms"].values() + Menu.JAWI_TEXT["ms"].values():
		lines += 1
		Lang.jawi(l)
		if Lang.missing.has(l):
			without.append(l)
	check(lines > 600 and without.is_empty(), "every Malay line and name (%d) has its Jawi in %s%s" % [lines,
		Lang.JAWI_FILE, "" if without.is_empty() else ": missing %s" % [without.slice(0, 5)]])
	var said := TalkLines.text(BeltLevel.INTRO, "say", "jawi")
	check(said != "" and said.unicode_at(0) >= 0x0600, "a robot line comes out in Jawi: %s" % said)
	tap(0, s.spots()[1])
	await wait(0.1)
	tap(0, s.row_pos(2))
	await wait(0.6)

	# The language stays when the menu is made again (after a game), and a level gets it.
	game.show_menu()
	await wait(0.2)
	check(Menu.lang == "zh" and game.menu != menu, "the language stays after the menu is made again")
	var level := BeltLevel.new()
	check(level.lang == "zh", "a level starts in the language picked on the menu")
	level.free()

	# After closing, the menu works again: a tap on a ready bubble opens the player picker.
	menu = game.menu
	await wait(0.5)
	var ready := 1
	tap(0, menu.tile_pos(ready))
	await wait(0.8)
	check(game.picker != null, "with the panel shut, tapping a game opens it as before")

	Menu.lang = "ms"
	print("\nlanguage picker checks: %s" % ("ALL OK" if failed == 0 else "%d FAILED" % failed))
	quit(1 if failed > 0 else 0)
