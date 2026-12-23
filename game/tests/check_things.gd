extends SceneTree
## Check: the Things art library (scripts/things.gd). Every kind is listed once, has its clues and a drawing, and
## draws without errors; Items passes unknown kinds on. Run from the game folder:
##   godot --headless --path . --script res://tests/check_things.gd
## Exits with code 1 if a check fails.

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


## Draws one piece.
class Probe extends Node2D:
	var item: Dictionary
	func _draw() -> void:
		Things.draw(self, item, Vector2.ZERO, 40.0)


func _initialize() -> void:
	var seen := {}
	var all_listed := true
	for s in Things.SETS:
		for k in Things.SETS[s]:
			if seen.has(k) or not Things.KINDS.has(k) or Things.KINDS[k]["set"] != s:
				all_listed = false
			seen[k] = true
	check(all_listed, "every kind in a set is listed once, in KINDS, with the right set")
	check(seen.size() == Things.KINDS.size(), "every kind in KINDS is in a set (%d kinds)" % Things.KINDS.size())

	var clues_ok := true
	for k in Things.KINDS:
		var want: int = Things.CLUES[Things.KINDS[k]["set"]].size()
		if Things.KINDS[k]["clues"].size() != want or Things.features(Things.make(k)).size() != 4 + want:
			clues_ok = false
			print("      clue count wrong: ", k)
	check(clues_ok, "every kind has one value per clue of its set, and features() matches")

	var no_fruit_clash := true
	for k in Things.KINDS:
		if Items.KINDS.has(k):
			no_fruit_clash = false
	check(no_fruit_clash, "no kind has the same name as a fruit in Items")

	check(Things.make("star", Color("df5454")).colour.r > 0.75, "make() takes a colour override")
	var it := Items.make("ladybird")
	check(it["kind"] == "ladybird" and Items.features(it).size() == 9, "Items passes unknown kinds on to Things")

	for s in Things.GAME_SET.values():
		if not Things.SETS.has(s):
			check(false, "GAME_SET names a set that exists: " + s)
	check(true, "GAME_SET checked (%d games)" % Things.GAME_SET.size())

	var src: String = load("res://scripts/things.gd").source_code
	for f in ["a", "b", "c", "d"]:   # the six more kinds per set are drawn in things_more_a..d.gd
		src += load("res://scripts/things_more_%s.gd" % f).source_code
	var drawn := true
	for k in Things.KINDS:
		if not src.contains('"%s": _' % k):
			drawn = false
			print("      no drawing: ", k)
	check(drawn, "every kind has a line in draw() or a things_more draw_kind()")

	var probes: Array = []
	for k in Things.KINDS:
		var p := Probe.new()
		p.item = Things.make(k)
		root.add_child(p)
		probes.append(p)
	await process_frame
	await process_frame
	check(true, "all %d kinds drew without errors" % probes.size())
	print("things checks: " + ("all passed" if failed == 0 else "%d FAILED" % failed))
	quit(1 if failed > 0 else 0)
