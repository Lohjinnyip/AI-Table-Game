extends "res://scripts/level_teach.gd"
## World 2, level 3: "You pick the rule" (training data: people decide what AI learns).
##
## Choose:  three rule tokens ride the belt: red, round, and has a leaf. A kid drags one into the robot (or tosses
##          it gently at the robot; a hard swipe slides back).
##          The baskets change to that rule: "yes" on the left, the same picture crossed out on the right.
## Teach and try: as in level 1, but the cards are sorted by the chosen rule. The robot also works out from the
##          examples which clue matters (Learner.learn_clues), so the same robot can learn any of the rules.
## Round 2: the robot empties its memory, and kids pick one of the two other rules and play again. The first new
##          card is one whose answer flips between the two rules: a faint copy shows where it went under the first
##          rule, and now it belongs in the other basket. Same picture, different rule: the robot learns what
##          people choose to teach it.

const RULES: Array[String] = ["red", "round", "leaf"]
## Which kinds are a "yes" for each rule.
const YES := {
	"red": ["apple_red", "apple_small", "ball", "tomato", "strawberry", "cherry"],
	"round": ["apple_red", "apple_green", "apple_yellow", "apple_small", "apple_blush", "ball", "tomato", "orange"],
	"leaf": ["apple_red", "apple_yellow", "apple_blush", "tomato", "orange", "pear", "strawberry"],
}
## Kinds that are hard to call for a rule (an orange-red apple for "red", a pair of cherries for "round", cherries
## whose picture has a leaf for "leaf"), so they stay off the table for that rule.
const SKIP := {"red": ["apple_blush"], "round": ["cherry"], "leaf": ["cherry"]}
const RULE_TESTS := 4
const BETWEEN_SECONDS := 2.5
const GHOST_OUT := 150.0   # the faint copy from round 1 sits this far outside its basket
## A rule token tossed gently at the robot counts as choosing; a hard swipe slides back, so a careless swipe across
## the table can't pick the rule by accident.
const TOSS_MIN := 500.0      # px per second: slower than this is a plain drop (it must land on the robot)
const TOSS_MAX := 2000.0     # faster than this is a hard swipe
const TOSS_REACH := 480.0    # the robot must be at most this far along the toss (the belt is 440 away)
const TOSS_AIM := Robot.BODY_R   # and the toss must pass this close to the robot's middle

const TEXT_RULE := {
	"en": {"chose": "AI learns what people choose to teach it."},
	"ms": {"chose": "AI belajar apa yang orang pilih untuk diajar."},
	"zh": {"chose": "AI 学习人们选择教给它的东西。"},
}

var stage := "choose"            # choose, got_rule, play, between
var round_no := 1
var rule := ""                   # "" until a token is dropped into the robot
var used_rules: Array[String] = []
var tokens: Array[RuleToken] = []
var first_rule := ""
var first_tests: Array[String] = []   # kinds the robot sorted in round 1
var showcase_kind := ""          # round 2's first card: its answer flips between the two rules
var toss_vel := Vector2.ZERO     # how fast the token being let go was moving (zero unless it was a flick)


static func is_yes(r: String, kind: String) -> bool:
	return kind in YES[r]


static func kinds_for(r: String, yes: bool) -> Array[String]:
	var out: Array[String] = []
	for k: String in Items.KINDS:
		if k in SKIP[r]:
			continue
		if is_yes(r, k) == yes:
			out.append(k)
	return out


func restart() -> void:
	step = ""
	if is_instance_valid(test_card):
		test_card.queue_free()
	test_card = null
	learner.clear()
	learner.learn_clues = true
	results.clear()
	tests.clear()
	test_i = 0
	phase = Phase.TEACH
	phase_time = 0.0
	try_pending = false
	robot.highlight = -1
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	round_no = 1
	rule = ""
	used_rules.clear()
	first_rule = ""
	first_tests.clear()
	showcase_kind = ""
	_empty_table()
	_deal_tokens()


## Takes every card and token off the table, and empties the hands.
func _empty_table() -> void:
	round_id += 1
	for c in belt:
		c.queue_free()
	belt.clear()
	for t in tokens:
		t.queue_free()
	tokens.clear()
	for t in touches.values():
		t["card"] = null


## Puts the rules not used yet on the belt, spread evenly around the table.
func _deal_tokens() -> void:
	stage = "choose"
	phase_time = 0.0
	var left: Array[String] = []
	for r in RULES:
		if not r in used_rules:
			left.append(r)
	var start := randf() * TAU
	for i in left.size():
		var a := start + i * TAU / left.size()
		var t := RuleToken.new()
		t.rule = left[i]
		t.item = {"kind": "rule"}
		t.belt_angle = a
		t.position = CENTRE + Vector2.from_angle(a) * BELT_R
		t.target_pos = t.position
		t.snap_rotation(facing(t.position))
		t.scale = Vector2.ONE * 0.1
		add_child(t)
		tokens.append(t)


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage == "choose":
		for t in tokens:
			if t.state == "belt" and not t.tweened:
				out.append(t)
		return out
	if stage == "play":
		return super()
	return out


func _held_state(c: Card) -> String:
	return "held" if c is RuleToken else super(c)


## Notes how fast a rule token was moving when its finger let go, for _drop.
func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	toss_vel = Vector2.ZERO
	var t: Dictionary = touches.get(index, {})
	if not t.is_empty() and is_instance_valid(t["card"]) and t["card"] is RuleToken \
			and not canceled and not t["ignored"] and time - t["vel_at"] < 0.12:
		toss_vel = t["vel"]
	super(index, p, canceled)
	toss_vel = Vector2.ZERO


## True if a token let go at `p`, moving at `vel`, is a gentle toss aimed at the robot.
func tossed_into_robot(p: Vector2, vel: Vector2) -> bool:
	var speed := vel.length()
	if speed < TOSS_MIN or speed > TOSS_MAX:
		return false
	var dir := vel / speed
	var to := CENTRE - p
	var along := to.dot(dir)
	return along > 0.0 and along <= TOSS_REACH and absf(to.cross(dir)) <= TOSS_AIM


func _drop(c: Card, b: int) -> void:
	if c is RuleToken:
		if stage == "choose" and (c.target_pos.distance_to(CENTRE) <= Robot.BODY_R + 60.0
				or tossed_into_robot(c.target_pos, toss_vel)):
			_choose_rule(c as RuleToken)
		else:
			c.state = "belt"
			c.belt_angle = (c.position - CENTRE).angle()
		return
	super(c, b)


## Rule tokens go into the robot, not the baskets, so the baskets don't say "drop here" while kids choose.
func _update_basket_hints(delta: float) -> void:
	if stage == "play":
		super(delta)
		return
	for i in 2:
		basket_open[i] = move_toward(basket_open[i], 0.0, delta * 4.0)
		basket_hover[i] = move_toward(basket_hover[i], 0.0, delta * 8.0)


func _has_progress() -> bool:
	return round_no > 1 or stage != "choose" or learner.examples.size() > 0


## Belt cards follow the chosen rule: "apple" on a card means "yes" in this level.
func _new_card(item: Dictionary, at: Vector2) -> Card:
	if rule != "" and Items.KINDS.has(item.get("kind", "")):
		item["apple"] = is_yes(rule, item["kind"])
	return super(item, at)


func _pick_kind(want_yes: bool, kinds_on_belt: Array) -> String:
	var pool := kinds_for(rule, want_yes)
	pool.shuffle()
	for k in pool:
		if not k in kinds_on_belt:
			return k
	return pool[0]


func _step(delta: float) -> void:
	match stage:
		"choose":
			for t in tokens:
				if t.state == "belt":
					t.belt_angle += BELT_SPEED * delta
					t.target_pos = CENTRE + Vector2.from_angle(t.belt_angle) * BELT_R
					t.target_rot = t.belt_angle - PI / 2.0
		"got_rule":
			if phase_time > 1.0:
				_start_teaching()
		"between":
			if phase_time > BETWEEN_SECONDS:
				_start_round_two()
		"play":
			super(delta)


# ---------------------------------------------------------------- rounds

func _choose_rule(t: RuleToken) -> void:
	rule = t.rule
	used_rules.append(rule)
	if round_no == 1:
		first_rule = rule
	stage = "got_rule"
	phase_time = 0.0
	tokens.erase(t)
	t.state = "flying"   # into the robot (and no "back to the belt" sound)
	_vanish(t, CENTRE)
	for other in tokens:
		_vanish(other, other.position)
	tokens.clear()
	robot.set_mood("think", 1.0)
	robot.look_at_pos = CENTRE
	basket_glow = [1.0, 1.0]   # the baskets light up with the new rule


func _vanish(t: Card, to: Vector2) -> void:
	t.tweened = true
	var tw := create_tween().set_parallel()
	tw.tween_property(t, "position", to, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(t, "scale", Vector2.ZERO, 0.35)
	tw.chain().tween_callback(t.queue_free)


func _start_teaching() -> void:
	stage = "play"
	phase = Phase.TEACH
	phase_time = 0.0
	robot.set_mood("happy", 0.8)
	_reset_belt()


## After round 1: a little dance, then the robot empties its memory and the other rules come round.
func _finish() -> void:
	if round_no == 1:
		stage = "between"
		phase_time = 0.0
		robot.set_mood("dance", 1.5)
	else:
		super()


func _start_round_two() -> void:
	round_no = 2
	learner.clear()
	results.clear()
	tests.clear()
	test_i = 0
	step = ""
	rule = ""
	phase = Phase.TEACH
	try_pending = false
	robot.set_mood("giggle", 0.6)
	_deal_tokens()


## New cards for the robot: 2 yes and 2 no, mostly kinds it wasn't taught. In round 2 the first one is a card
## whose answer flips between the two rules, preferably one the robot already sorted in round 1.
func _choose_tests() -> Array[Dictionary]:
	var taught := {}
	for e in learner.examples:
		taught[e["item"]["kind"]] = true
	var out: Array[Dictionary] = []
	showcase_kind = ""
	if round_no == 2:
		var flips: Array[String] = []
		for k: String in Items.KINDS:
			if not k in SKIP[first_rule] and not k in SKIP[rule] and is_yes(first_rule, k) != is_yes(rule, k):
				flips.append(k)
		flips.shuffle()
		flips.sort_custom(func(x, y): return int(x in first_tests) > int(y in first_tests))
		if not flips.is_empty():
			showcase_kind = flips[0]
			out.append(_rule_item(showcase_kind))
	var rest: Array[Dictionary] = []
	for want in [true, false]:
		var pool := kinds_for(rule, want)
		pool.erase(showcase_kind)
		pool.shuffle()
		pool.sort_custom(func(x, y): return int(taught.has(x)) < int(taught.has(y)))
		var n := RULE_TESTS / 2
		if showcase_kind != "" and is_yes(rule, showcase_kind) == want:
			n -= 1
		for i in n:
			rest.append(_rule_item(pool[i % pool.size()]))
	rest.shuffle()
	out.append_array(rest)
	if round_no == 1:
		first_tests.clear()
		for item in out:
			first_tests.append(item["kind"])
	return out


func _rule_item(kind: String) -> Dictionary:
	var item := Items.make(kind)
	item["apple"] = is_yes(rule, kind)
	return item


# ---------------------------------------------------------------- drawing

## The baskets show the chosen rule: its picture, crossed out on the "no" side. A "?" until a rule is chosen.
func _draw_apple_sign(p: Vector2, s: float, yes: bool) -> void:
	if rule == "":
		draw_string(ThemeDB.fallback_font, p + Vector2(-40, 26) * s, "?", HORIZONTAL_ALIGNMENT_CENTER, 80 * s,
			int(72 * s), Color(0.55, 0.47, 0.4, 0.5))
		return
	RuleToken.draw_icon(self, rule, p + Vector2(0, 2) * s, 1.05 * s)
	if not yes:
		draw_arc(p, 52 * s, 0, TAU, 48, Color("d64545"), 8.0 * s)   # the same soft red cross as level 1's basket
		draw_line(p + Vector2(-36, 36) * s, p + Vector2(36, -36) * s, Color("d64545"), 8.0 * s)


func _draw() -> void:
	_draw_table()

	# While choosing, a slowly turning ring of dots round the robot says "drop a rule here".
	if stage == "choose":
		var held := 0.0
		for t in touches.values():
			if t["card"] is RuleToken:
				held = 1.0
		for i in 16:
			var a := i * TAU / 16.0 + time * 0.6
			draw_circle(CENTRE + Vector2.from_angle(a) * (Robot.BODY_R + 30.0), 4.0 + 2.0 * held,
				Color(0.55, 0.45, 0.35, 0.3 + 0.45 * held))

	if stage == "play" and phase == Phase.TRY and step == "think" and is_instance_valid(test_card) \
			and prediction["index"] >= 0:
		_dashed_line(test_card.position, CENTRE + robot.memory_pos(prediction["index"]), Color("eeb050"), 5.0)

	_draw_showcase_ghost()

	# Done, without words, as in level 1: the results pop in and the robot's memory pictures parade.
	# The "chose" line in TEXT_RULE is kept for the voice line later.
	if phase == Phase.DONE:
		_draw_result_dots(results, phase_time)


## Round 2, first card: a faint copy of it sits outside the basket it went to under the first rule, with that
## rule's picture, joined to the basket by a dashed line. Now the same picture belongs in the other basket.
func _draw_showcase_ghost() -> void:
	if round_no != 2 or stage != "play" or phase != Phase.TRY or test_i != 0 or showcase_kind == "" \
			or tests.is_empty():
		return
	var then_yes := is_yes(first_rule, showcase_kind)
	var bp := basket_pos(then_yes)
	var p := bp + Vector2(-GHOST_OUT if then_yes else GHOST_OUT, 0)
	_dashed_line(bp + (p - bp).normalized() * BASKET_R, p, Color(0.55, 0.45, 0.35, 0.6), 3.0)
	var h := 46.0
	for side in 4:
		var a := p + Vector2(-h, -h).rotated(side * PI / 2.0)
		var b := p + Vector2(h, -h).rotated(side * PI / 2.0)
		_dashed_line(a, b, Color(0.55, 0.45, 0.35, 0.7), 3.0)
	var faint: Dictionary = tests[0].duplicate()
	var col: Color = faint["colour"]
	faint["colour"] = Color(col, 0.4)
	Items.draw(self, faint, p + Vector2(0, 3), 30.0)
	var badge := p + Vector2(0, -h - 26)
	draw_circle(badge, 22.0, Color("fffaf2"))
	draw_arc(badge, 22.0, 0, TAU, 32, RuleToken.colour(first_rule), 3.0)
	RuleToken.draw_icon(self, first_rule, badge, 0.42)
