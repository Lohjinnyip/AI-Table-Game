extends BeltLevel
## World 2, level 1: "Teach the robot apples" (training data).
##
## Teach: picture cards ride a belt around the edge of the round table. Anyone grabs one and drops it in the
##        apple basket (left of the robot) or the not-apple basket (right). The robot remembers each example.
## Try:   once it has 3 of each, the robot sorts new cards by itself, using only what it was shown.
##        If it gets one wrong, kids can drag the card to the right basket (or it moves there by itself),
##        and the robot learns from the fix.
## Done:  a short celebration, then the next level. No timers, no fail screens.

const TEST_COUNT := 5
const TEST_SPOT_R := 205.0
const TEST_ANGLES := [PI / 2, -PI / 2, PI / 2 + 0.62, -PI / 2 + 0.62, PI / 2 - 0.62]
const FIX_SECONDS := 4.0
const DONE_SECONDS := 10.0

const TEXT := {
	"en": {"learned": "The robot learned from your examples!"},
	"ms": {"learned": "Robot belajar daripada contoh anda!"},
	"zh": {"learned": "机器人从你的例子中学会了！"},
}

enum Phase { TEACH, TO_TRY, TRY, DONE }

var phase := Phase.TEACH
var learner := Learner.new()
var robot: Robot
var try_pending := false

# Try phase
var tests: Array[Dictionary] = []
var test_i := 0
var test_card: Card
var step := ""
var step_time := 0.0
var prediction := {}
var results: Array[String] = []   # "right" or "fixed", one per test card


func _ready() -> void:
	super()
	robot = Robot.new()
	robot.position = CENTRE
	robot.learner = learner
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	restart()


func restart() -> void:
	step = ""
	if is_instance_valid(test_card):
		test_card.queue_free()
	test_card = null
	learner.clear()
	results.clear()
	phase = Phase.TEACH
	phase_time = 0.0
	try_pending = false
	robot.highlight = -1
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	_reset_belt()


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	if phase == Phase.TEACH:
		return belt.duplicate()
	var out: Array[Card] = []
	if phase == Phase.TRY and step == "fix" and is_instance_valid(test_card):
		out.append(test_card)
	return out


func _held_state(_c: Card) -> String:
	return "held" if phase == Phase.TEACH else "fix"


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) > Robot.BODY_R + 10:
		return false
	robot.set_mood("giggle", 0.6)
	if phase == Phase.DONE and phase_time > 2.0:
		_done()
	return true


func _has_progress() -> bool:
	return phase != Phase.TEACH or learner.examples.size() > 0


func _drop(c: Card, b: int) -> void:
	if phase == Phase.TEACH:
		if b < 0:
			c.state = "belt"
			c.belt_angle = (c.position - CENTRE).angle()
			return
		belt.erase(c)
		_fly(c, basket_pos(b == 0), func(): _learn(c, b == 0))
	elif c == test_card:
		var right := 0 if c.item["apple"] else 1
		if b == right:
			_fly(c, basket_pos(b == 0), _fix)
		else:
			c.state = "test"   # back to the basket the robot chose
			c.target_pos = basket_pos(prediction["label"])
			c.target_scale = 0.55


func _step(delta: float) -> void:
	match phase:
		Phase.TEACH:
			_process_teach(delta)
		Phase.TO_TRY:
			if phase_time > 1.3:
				phase = Phase.TRY
				_next_test()
		Phase.TRY:
			_process_try(delta)
		Phase.DONE:
			if phase_time > DONE_SECONDS:
				_done()


# ---------------------------------------------------------------- teach

func _learn(c: Card, apple: bool) -> void:
	learner.add(c.item, apple)
	c.queue_free()
	var b := 0 if apple else 1
	basket_glow[b] = 1.0
	robot.set_mood("happy", 0.6)
	robot.look_at_pos = basket_pos(apple)
	if learner.count(true) >= Robot.SLOTS_EACH and learner.count(false) >= Robot.SLOTS_EACH:
		try_pending = true


func _process_teach(delta: float) -> void:
	_move_belt(delta, not try_pending)
	# Gently point at the side the robot still needs, once the other side is full.
	var a := learner.count(true)
	var n := learner.count(false)
	robot.want_pulse = [a < Robot.SLOTS_EACH and n >= Robot.SLOTS_EACH, n < Robot.SLOTS_EACH and a >= Robot.SLOTS_EACH]
	if try_pending and not _any_held():
		_start_try()


# ---------------------------------------------------------------- try

func _start_try() -> void:
	try_pending = false
	robot.want_pulse = [false, false]
	phase = Phase.TO_TRY
	phase_time = 0.0
	_clear_belt()
	robot.set_mood("dance", 1.2)
	tests = _choose_tests()
	test_i = 0
	results.clear()


## New cards for the robot to sort: mostly kinds the kids didn't teach, 2–3 apples and the rest not.
func _choose_tests() -> Array[Dictionary]:
	var taught := {}
	for e in learner.examples:
		taught[e["item"]["kind"]] = true
	var apples := 2 + randi() % 2
	var out: Array[Dictionary] = []
	for want_apple in [true, false]:
		var pool := Items.kinds(want_apple)
		pool.shuffle()
		pool.sort_custom(func(x, y): return int(taught.has(x)) < int(taught.has(y)))
		var n := apples if want_apple else TEST_COUNT - apples
		for i in n:
			out.append(Items.make(pool[i % pool.size()]))
	out.shuffle()
	return out


func _next_test() -> void:
	if test_i >= tests.size():
		_finish()
		return
	var a: float = TEST_ANGLES[test_i % TEST_ANGLES.size()]
	var spot := CENTRE + Vector2.from_angle(a) * TEST_SPOT_R
	test_card = _new_card(tests[test_i], CENTRE)
	test_card.state = "test"
	test_card.scale = Vector2.ONE * 0.2
	test_card.target_pos = spot
	test_card.snap_rotation(facing(spot))
	test_card.follow = 9.0
	robot.face_toward(spot)
	robot.look_at_pos = spot
	step = "appear"
	step_time = 0.0


func _process_try(delta: float) -> void:
	step_time += delta
	match step:
		"appear":
			if step_time > 0.6:
				prediction = learner.predict(test_card.item)
				robot.highlight = prediction["index"]
				robot.set_mood("think", 1.2)
				step = "think"
				step_time = 0.0
		"think":
			if step_time > 1.2:
				robot.highlight = -1
				var to := basket_pos(prediction["label"])
				robot.look_at_pos = to
				test_card.target_pos = to
				test_card.target_scale = 0.55
				step = "fly"
				step_time = 0.0
		"fly":
			if step_time > 0.5:
				if prediction["label"] == test_card.item["apple"]:
					results.append("right")
					basket_glow[0 if prediction["label"] else 1] = 1.0
					test_card.glow = 1.0
					robot.set_mood("happy", 0.9)
					step = "next"
				else:
					robot.set_mood("oops", FIX_SECONDS)
					test_card.question = true
					test_card.wobble = FIX_SECONDS
					step = "fix"
				step_time = 0.0
		"fix":
			if step_time > FIX_SECONDS and test_card.state == "test":
				# Nobody fixed it: the card moves itself to the right basket, and the robot still learns.
				_fly(test_card, basket_pos(test_card.item["apple"]), _fix)
		"fixed", "next":
			if step_time > 1.0:
				if is_instance_valid(test_card):
					test_card.queue_free()
				test_card = null
				test_i += 1
				_next_test()


func _fix() -> void:
	if step != "fix" or not is_instance_valid(test_card):
		return
	var item: Dictionary = test_card.item
	learner.forget_wrong(item["kind"], item["apple"])   # drop any wrong example of this kind
	learner.add(item, item["apple"])
	results.append("fixed")
	test_card.question = false
	test_card.wobble = 0.0
	test_card.glow = 1.0
	basket_glow[0 if item["apple"] else 1] = 1.0
	robot.set_mood("happy", 0.9)
	step = "fixed"
	step_time = 0.0


func _finish() -> void:
	phase = Phase.DONE
	phase_time = 0.0
	robot.set_mood("dance", 3.0)
	robot.celebrate = true


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	_draw_table()

	# While the robot thinks, show which remembered example the new card reminds it of.
	if phase == Phase.TRY and step == "think" and is_instance_valid(test_card) and prediction["index"] >= 0:
		var to := CENTRE + robot.memory_pos(prediction["index"])
		_dashed_line(test_card.position, to, Color("eeb050"), 5.0)

	# Done, without words (Pok Pok): the results pop in and the robot's memory pictures parade around it.
	# The "learned" line in TEXT is kept for the voice line later.
	if phase == Phase.DONE:
		_draw_result_dots(results, phase_time)
