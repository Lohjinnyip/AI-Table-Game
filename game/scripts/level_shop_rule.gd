extends "res://scripts/level_shop.gd"
## World 2, level 3: "You pick the rule", in the fruit shop (training data: people decide what AI learns).
##
## Choose:  three rule tokens ride the shelf: red, round, and has a leaf. A kid drags one onto the robot (or tosses
##          it gently at the robot; a hard swipe slides back). That's what the shop sells today: customers now
##          ask for "something red" (the rule's picture in their bubble).
## Teach and try: as in level 1, with the kids' rule instead of "apple". Some customers want the rule, others one
##          kind of fruit, and the robot watches every fruit that changes hands. It also works out from the
##          examples which clue matters (Learner.learn_clues), so the same robot can learn any of the rules. Then
##          it serves the rule customers itself (3 right).
## Round 2: the robot empties its memory, and kids pick one of the two other rules and play again. Same shelf,
##          different rule: the robot learns what people choose to teach it.
##
## The rule is always the kids' choice. Every run is different around it (fixed off): when a rule is picked, the
## round gets its own stock (make_stock) of yes and no fruit. Round 2 is harder than round 1: in round 1 the robot
## serves next to the no fruit least like the rule, in round 2 next to the look-alikes (the no fruit nearest a yes).

const RULES: Array[String] = ["red", "round", "leaf"]
## Which kinds are a "yes" for each rule.
## Every kind in Items.KINDS is a "no" unless listed here, so a new fruit must be added by hand (and its picture
## must agree: the leaf list is exactly the fruit drawn with a leaf).
const YES := {
	"red": ["apple_red", "apple_small", "ball", "tomato", "strawberry", "cherry", "rambutan"],
	"round": ["apple_red", "apple_green", "apple_yellow", "apple_small", "apple_blush", "ball", "tomato", "orange",
		"peach", "kiwi", "rambutan"],
	"leaf": ["apple_red", "apple_yellow", "apple_blush", "tomato", "orange", "pear", "strawberry", "mango", "pineapple",
		"peach"],
}
## Kinds that are hard to call for a rule (an orange-red apple or a rosy peach for "red", a pair of cherries or a
## pointed lemon for "round", cherries whose picture has a leaf for "leaf"), so they stay off the table for that rule.
const SKIP := {"red": ["apple_blush", "peach"], "round": ["cherry", "lemon"], "leaf": ["cherry"]}
const ROUND_RIGHT := 3
const BETWEEN_SECONDS := 2.5
## A rule token tossed gently at the robot counts as choosing; a hard swipe slides back, so a careless swipe across
## the table can't pick the rule by accident.
const TOSS_MIN := 500.0      # px per second: slower than this is a plain drop (it must land on the robot)
const TOSS_MAX := 2000.0     # faster than this is a hard swipe
const TOSS_REACH := 480.0    # the robot must be at most this far along the toss (the shelf is 440 away)
const TOSS_AIM := Robot.BODY_R   # and the toss must pass this close to the robot's middle

const TEXT_RULE := {
	"en": {"chose": "AI learns what people choose to teach it."},
	"ms": {"chose": "AI belajar apa yang orang pilih untuk diajar."},
	"zh": {"chose": "AI 学习人们选择教给它的东西。"},
}

var stage := "choose"            # choose, got_rule, play, between, done
var round_no := 1
var rule := ""                   # "" until a token is dropped onto the robot
var used_rules: Array[String] = []
var tokens: Array[RuleToken] = []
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


## This round's stock for the kids' rule: 3 yes and 3 no kinds to teach with; while the robot serves, all the yes
## kinds and the half of the no kinds least like the rule (round 1) or most like it (round 2). Made again until a
## robot taught from it serves well enough (round 2 may fool it a little more). Empty until a rule is picked.
func make_stock() -> Dictionary:
	if rule == "":
		return {}
	var ys := kinds_for(rule, true)
	var ns := kinds_for(rule, false)
	var gap := {}
	for k in ns:
		gap[k] = apple_gap(k, ys, Learner.CLUE_BASE)
	ns.sort_custom(func(a, b): return gap[a] < gap[b])
	var half := (ns.size() + 1) / 2
	var test: Array = ns.slice(ns.size() - half) if round_no == 1 else ns.slice(0, half)
	for attempt in STOCK_TRIES:
		ys.shuffle()
		var others: Array = ns.duplicate()
		others.shuffle()
		var s := {"teach_yes": ys.slice(0, 3), "teach_no": others.slice(0, 3), "try_yes": ys.duplicate(), "try_no": test}
		if _typed(s["teach_no"]).size() < 2:
			continue
		var sc := stock_score(s, TEACH_EACH, TEACH_EACH, "try_no", true)
		if sc.x >= (0.75 if round_no == 1 else 0.6) and sc.y >= (0.75 if round_no == 1 else 0.5):
			return s
	return {}


func _talk_key() -> String:
	return "training.3"


## The answer names the rule the kids chose in round 2 ("Now I know red fruit."), picked in play, so all three are
## made as the level opens.
func _talk_later() -> Array:
	return [{"rule": "rule_red"}, {"rule": "rule_round"}, {"rule": "rule_leaf"}]


func _talk_won_names() -> Dictionary:
	return {"rule": "rule_" + rule} if rule != "" else {}


## The robot's thought bubble when the level is won: the rule the kids chose, and fruit that fit it.
func _talk_thought() -> Callable:
	var chosen := rule
	var fits: Array = learner.examples.filter(func(e): return e["label"]).map(func(e): return e["item"]).slice(0, 3)
	return func(ci: CanvasItem, at: Vector2, r: float):
		RuleToken.draw_icon(ci, chosen, at + Vector2(0, -r * 0.36), 0.42)
		for i in fits.size():
			Items.stamp(ci, fits[i], at + Vector2((i - (fits.size() - 1) / 2.0) * r * 0.5, r * 0.34), r * 0.2)


func restart() -> void:
	rule = ""   # first, so the shop's restart makes no stock for last run's rule
	super()
	learner.learn_clues = true
	round_no = 1
	rule = ""
	stock = {}   # made when the kids pick a rule
	used_rules.clear()
	_empty_table()
	_deal_tokens()


## Takes every fruit and token off the shelf, and empties the hands.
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


## Puts the rules not used yet on the shelf, spread evenly around the table.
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


# ---------------------------------------------------------------- the rule instead of "apple"

## Fruit follows the chosen rule: "apple" on a card means "yes" in this level.
func _new_card(item: Dictionary, at: Vector2) -> Card:
	if rule != "" and Items.KINDS.has(item.get("kind", "")):
		item["apple"] = is_yes(rule, item["kind"])
	return super(item, at)


func _pick_kind(want_yes: bool, kinds_on_belt: Array) -> String:
	if rule == "":
		return super(want_yes, kinds_on_belt)
	var pool := _shelf_kinds(want_yes)
	if pool.is_empty():
		pool = kinds_for(rule, want_yes)
	pool.shuffle()
	if phase == Phase.TRY:   # mostly kinds the kids didn't show the robot
		var taught := {}
		for e in learner.examples:
			taught[e["item"]["kind"]] = true
		pool.sort_custom(func(x, y): return int(taught.has(x) or x in kinds_on_belt) < int(taught.has(y) or y in kinds_on_belt))
		return pool[0]
	for k in pool:
		if not k in kinds_on_belt:
			return k
	return pool[0]


func _yes_kinds() -> Array[String]:
	if rule == "":
		return super()
	var s := _shelf_kinds(true)
	return s if not s.is_empty() else kinds_for(rule, true)


func _other_kinds() -> Array[String]:
	if rule == "":
		return super()
	var s := _shelf_kinds(false)
	return s if not s.is_empty() else kinds_for(rule, false)


func _customers_open() -> bool:
	return stage == "play" and super()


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


func _has_progress() -> bool:
	return round_no > 1 or stage != "choose" or learner.examples.size() > 0


func _step(delta: float) -> void:
	match stage:
		"choose":
			_step_customers(delta)
			for t in tokens:
				if t.state == "belt":
					t.belt_angle += BELT_SPEED * delta
					t.target_pos = CENTRE + Vector2.from_angle(t.belt_angle) * BELT_R
					t.target_rot = t.belt_angle - PI / 2.0
		"got_rule":
			if phase_time > 1.0:
				_start_teaching()
		"between":
			_step_customers(delta)
			if phase_time > BETWEEN_SECONDS:
				_start_round_two()
		"done":
			super(delta)
		"play":
			super(delta)
			if phase == Phase.TRY and right >= ROUND_RIGHT and serves[0].is_empty() and stage == "play":
				_finish()


# ---------------------------------------------------------------- rounds

func _choose_rule(t: RuleToken) -> void:
	rule = t.rule
	used_rules.append(rule)
	stock = {} if fixed else make_stock()
	stage = "got_rule"
	phase_time = 0.0
	tokens.erase(t)
	t.state = "flying"   # onto the robot (and no "back to the shelf" sound)
	_vanish(t, CENTRE)
	for other in tokens:
		_vanish(other, other.position)
	tokens.clear()
	robot.set_mood("think", 1.0)
	robot.look_at_pos = CENTRE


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
	wish_i = 0
	right = 0
	wrong = 0
	_reset_empty_for()
	robot.set_mood("happy", 0.8)
	_reset_belt()


## After round 1: a little dance, the customers go home, then the robot empties its memory and the other rules
## come round. After round 2: done.
func _finish() -> void:
	if round_no == 1:
		stage = "between"
		phase = Phase.TO_TRY
		phase_time = 0.0
		robot.set_mood("dance", 1.5)
		_clear_belt()
		for b in spot_n:
			if customers[b] != null and customers[b]["state"] != "happy":
				customers[b]["state"] = "leave"
				customers[b]["t"] = 0.0
	else:
		stage = "done"
		super()


func _start_round_two() -> void:
	round_no = 2
	learner.clear()
	results.clear()
	rule = ""
	stock = {}
	phase = Phase.TEACH
	try_pending = false
	reset_parts()
	robot.set_mood("giggle", 0.6)
	_deal_tokens()


# ---------------------------------------------------------------- drawing

## A customer who wants "yes" shows the rule's picture.
func _draw_wish(want: String, at: Vector2) -> void:
	if want == "apple" and rule != "":
		RuleToken.draw_icon(cv, rule, at, 0.55)
	else:
		super(want, at)


## The fruit pictures made as the round starts (LevelShop._early_fruit_cards) follow the rule, and are made again once
## it is chosen.
func _early_label(k: String) -> bool:
	return is_yes(rule, k) if rule != "" else super(k)


func _early_extra() -> String:
	return rule


## The wish bubble's picture depends on the rule too (its stamp, see _draw_customer).
func _wish_key(want: String) -> String:
	return "%s %s" % [want, rule] if want == "apple" else want


func _draw() -> void:
	super()
	# While choosing, a slowly turning ring of dots round the robot says "drop a rule here" (one turning picture,
	# Stamp; it grows while a rule is held).
	if stage == "choose":
		var held := false
		for t in touches.values():
			if t["card"] is RuleToken:
				held = true
		stamp("shop rule dots %s" % held, Vector2.ONE * (Robot.BODY_R + 38.0), _paint_rule_dots.bind(1.0 if held else 0.0),
			CENTRE, time * 0.6)
	# Today's rule on a little sign by the robot, both sides of the table (one picture each, Stamp).
	if rule != "" and stage in ["got_rule", "play"]:
		for side in [-1.0, 1.0]:
			stamp("shop rule sign %s" % rule, Vector2(32, 32), _paint_rule_sign.bind(rule), CENTRE + Vector2(0, side * 134.0))


func _paint_rule_dots(held: float) -> void:
	for i in 16:
		cv.draw_circle(Vector2.from_angle(i * TAU / 16.0) * (Robot.BODY_R + 30.0), 4.0 + 2.0 * held,
			Color(0.55, 0.45, 0.35, 0.3 + 0.45 * held))


func _paint_rule_sign(r: String) -> void:
	cv.draw_circle(Vector2.ZERO, 26.0, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, 26.0, 0, TAU, 32, RuleToken.colour(r), 4.0)
	RuleToken.draw_icon(cv, r, Vector2.ZERO, 0.45)
