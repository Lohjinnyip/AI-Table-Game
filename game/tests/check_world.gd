extends SceneTree
## Check: the world runs the levels in order, and goes back to level 1 when the table sits idle.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_world.gd
## Exits with code 1 if a check fails.

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for f in n:
		await process_frame


func level_name(world: Node) -> String:
	return world.level.get_script().resource_path.get_file()


func _initialize() -> void:
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await frames(5)
	check(level_name(world) == "level_shop.gd", "the world starts with level 1")

	world.level.finished.emit()
	await frames(5)
	check(level_name(world) == "level_shop_more.gd", "when level 1 finishes, level 2 starts")
	check(world.get_children().filter(func(n): return n is BeltLevel).size() == 1, "only one level is on the table at a time")

	world.level.idle.emit()
	await frames(5)
	check(level_name(world) == "level_shop.gd", "an idle table goes back to level 1")

	world.level.finished.emit()
	await frames(5)
	world.level.finished.emit()
	await frames(5)
	check(level_name(world) == "level_shop_rule.gd", "when level 2 finishes, level 3 starts")
	world.level.finished.emit()
	await frames(5)
	check(level_name(world) == "level_drive.gd", "when level 3 finishes, level 4 starts")
	world.level.finished.emit()
	await frames(5)
	check(level_name(world) == "level_weather.gd", "when level 4 finishes, level 5 starts")
	world.level.finished.emit()
	await frames(5)
	check(level_name(world) == "level_shop.gd", "after the last level, the world goes back to level 1")

	print("world checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
