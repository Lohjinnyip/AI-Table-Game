extends SceneTree
## Check: the robot's learner. Run from the game folder:
##   godot --headless --path . --script res://tests/check_learner.gd
## Exits with code 1 if a check fails.

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func _initialize() -> void:
	seed(1234)

	# 1. Taught well (3 apples + 3 not-apples, random kinds), the robot sorts new cards mostly right.
	var right := 0
	var total := 0
	for round in 500:
		var l := Learner.new()
		for want_apple in [true, false]:
			var pool := Items.kinds(want_apple)
			pool.shuffle()
			for i in 3:
				l.add(Items.make(pool[i]), want_apple)
		for i in 5:
			var all := Items.KINDS.keys()
			var item := Items.make(all[randi() % all.size()])
			total += 1
			if l.predict(item)["label"] == item["apple"]:
				right += 1
	var acc := float(right) / total
	check(acc >= 0.8, "taught well: %.0f%% of new cards sorted right (need 80%%)" % (acc * 100))

	# 2. Taught a ball as an apple, it calls a ball an apple: it really learns from the kids' examples.
	var bad := Learner.new()
	bad.add(Items.make("apple_red"), true)
	bad.add(Items.make("ball"), true)
	bad.add(Items.make("banana"), false)
	bad.add(Items.make("grapes"), false)
	check(bad.predict(Items.make("ball"))["label"] == true, "a ball taught as an apple is later called an apple")

	# 3. Fixing it: forget the wrong example, add the right one, and the robot changes its mind.
	var forgotten := bad.forget_wrong("ball", false)
	bad.add(Items.make("ball"), false)
	check(forgotten == 1, "fixing forgets the 1 wrong ball example")
	check(bad.predict(Items.make("ball"))["label"] == false, "after fixing, a ball is not an apple")

	# 4. With no examples it still answers (no crash).
	check(Learner.new().predict(Items.make("pear"))["index"] == -1, "an empty robot still answers")

	print("learner checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
