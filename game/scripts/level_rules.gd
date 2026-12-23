extends BeltLevel
## World 1: "Rules or learning?" as TWO COOKS (a kitchen, with Code Factory-style recipe steps). Not a sorting game:
## the user picked this design (via the outer-ring session, 23 Dec 2026). The sorting version is backed up in the
## scratchpad (backup_before_rebuild).
##
## Two cooks make sandwiches side by side.
## Left, the rule cook: it follows its recipe card exactly. Kids build the card by dragging ingredients from the
##        pantry onto its four steps (bottom layer first: one dot, two dots, ...). An ingredient that isn't in the
##        pantry any more stops it with a "?": a rule only knows what was written.
## Right, the robot cook: kids show it sandwiches. Drag ingredients onto its teaching plate; four layers make one
##        sandwich, and it keeps it (its newest three sit beside it). From those it learns the style: what kind of
##        thing goes in each layer (bread outside? something green? something sweet?).
## Cook:  tap the bell in the middle. The first time in a round, the delivery is different: up to two of the fillings
##        the kids used are gone and something new is in their place (no lettuce today, cucumbers instead). Both
##        cooks make a sandwich, layer by layer. The rule cook stops at the missing ingredient; the robot makes one
##        in the kids' style with what there is (cucumber where the lettuce went: it learned "something green").
## Fix:   drag the new ingredient onto the rule cook's card and ring again. When both cooks finish a sandwich, the
##        round is done; the next round has another pantry and another look. No timers, no fail screens.

const LAYERS := 4
const SHOWN_MAX := 3                       # the robot keeps the newest three sandwiches it was shown
const NEED_SHOWN := 2                      # sandwiches it must see before the bell works

## The ingredients: role (what kind of thing it is) and colour. The robot sees these, not the names.
## (No ham: the table is in a Malaysian museum.)
const ROLES := ["bread", "green", "red", "protein", "sweet"]
const INGREDIENTS := {
	"bread": {"role": "bread", "colour": Color("e8c48c")},
	"lettuce": {"role": "green", "colour": Color("8cc084")},
	"cucumber": {"role": "green", "colour": Color("9ccb69")},
	"tomato": {"role": "red", "colour": Color("df5454")},
	"pepper": {"role": "red", "colour": Color("e8703f")},
	"cheese": {"role": "protein", "colour": Color("f5c242")},
	"egg": {"role": "protein", "colour": Color("fbf6ea")},
	"chicken": {"role": "protein", "colour": Color("e0a27a")},
	"fish": {"role": "protein", "colour": Color("f6b48f")},
	"jam": {"role": "sweet", "colour": Color("b0456a")},
	"honey": {"role": "sweet", "colour": Color("f2a649")},
	"banana": {"role": "sweet", "colour": Color("f7d46b")},
	"strawberry": {"role": "sweet", "colour": Color("e85a6a")},
}
## Each round: the pantry (bread on both sides of the table, three fillings each side), and what comes instead of a
## filling when it runs out (the delivery on the first bell).
const ROUNDS := [
	{"pantry": ["bread", "lettuce", "tomato", "cheese", "bread", "chicken", "jam", "banana"],
		"instead": {"lettuce": "cucumber", "tomato": "pepper", "cheese": "egg", "chicken": "fish", "jam": "honey",
			"banana": "strawberry"}},
	{"pantry": ["bread", "cucumber", "pepper", "egg", "bread", "fish", "honey", "strawberry"],
		"instead": {"cucumber": "lettuce", "pepper": "tomato", "egg": "cheese", "fish": "chicken", "honey": "jam",
			"strawberry": "banana"}},
]

const RULE_AT := Vector2(-220, 0)           # the rule cook, left of the middle
const ROBOT_AT := Vector2(220, 0)           # the robot cook, right of the middle
const PLATE_Y := 205.0                      # each cook's plate, below it
const PLATE_R := 66.0
const SHOW_AT := Vector2(220, -215)         # the robot's teaching plate, above it
const CARD_Y := -215.0                      # the rule cook's recipe card, above it: four steps in a row
const CARD_X := [-325.0, -255.0, -185.0, -115.0]
const STEP_R := 30.0
const BIN_ANGLES := [-130.0, -110.0, -90.0, -70.0, 110.0, 90.0, 70.0, 50.0]   # the pantry, top and bottom edge (clear of the house buttons)
const BIN_R := 448.0
const BIN_SIZE := 44.0
const BELL_R := 46.0                        # the bell, in the middle of the table
const MEMORY_ANGLES := [-18.0, 0.0, 18.0]   # the robot's remembered sandwiches, by the right edge
const MEMORY_R := 445.0
const LAYER_SECONDS := 0.8
const HINT_AFTER := 8.0
const HINT_EVERY := 4.0
const DONE_SECONDS := 9.0

## One look per round (one theme per world: a kitchen). Floor tiles, the counter under each cook, the rule cook.
const LOOKS := [
	{"floor": Color("f1e7d8"), "tile": Color("e6d8c3"), "counter": Color("dfeaf3"), "rule": Color("9cc9e8"),
		"rule_dark": Color("7fb0d6")},
	{"floor": Color("eee6dd"), "tile": Color("e2d6cf"), "counter": Color("f3e1e6"), "rule": Color("b39ddb"),
		"rule_dark": Color("9a84c7")},
]

## For the voice line later (no words on screen).
const TEXT := {
	"en": {"learned": "Rules only know what we wrote. A learning robot learns from examples!"},
	"ms": {"learned": "Peraturan hanya tahu apa yang kita tulis. Robot yang belajar, belajar daripada contoh!"},
	"zh": {"learned": "规则只知道我们写下的。会学习的机器人从例子中学习！"},
}

enum Phase { SETUP, COOK, RESULTS, DONE }


## A picture card of an ingredient (cards draw Things pieces; ingredients are drawn by draw_ingredient below).
class IngredientCard extends Card:
	func _draw() -> void:
		super()
		Ingredients.draw(self, item["ingredient"], Vector2(0, 4), 38.0)


## The robot cook's learning: for each layer, the average of what it was shown there (role and colour). A new
## sandwich takes, for each layer, the pantry ingredient most like that average. So it copies the kids' style, and
## an ingredient it has never seen fits in where things like it went.
class SandwichLearner:
	var shown: Array = []   # sandwiches: each an Array of LAYERS ingredient names, bottom first

	static func features(kind: String) -> PackedFloat32Array:
		var d: Dictionary = INGREDIENTS[kind]
		var out := PackedFloat32Array()
		for r in ROLES:
			out.append(2.0 if d["role"] == r else 0.0)   # what kind of thing it is counts most
		var c: Color = d["colour"]
		out.append_array(PackedFloat32Array([c.r * 0.5, c.g * 0.5, c.b * 0.5]))
		return out

	func layer_style(i: int) -> PackedFloat32Array:
		var sum := PackedFloat32Array()
		sum.resize(ROLES.size() + 3)
		for s in shown:
			var f := features(s[i])
			for j in f.size():
				sum[j] += f[j] / shown.size()
		return sum

	func make(pantry: Array) -> Array:
		var out := []
		for i in LAYERS:
			var want := layer_style(i)
			var best := ""
			var best_d := INF
			for k in pantry:
				var f := features(k)
				var d := 0.0
				for j in f.size():
					d += (f[j] - want[j]) * (f[j] - want[j])
				if d < best_d:
					best_d = d
					best = k
			out.append(best)
		return out


## Drawing the ingredients (soft crayon shapes, no outlines), shared by the cards and the level.
class Ingredients:
	static func draw(ci: CanvasItem, kind: String, at: Vector2, r: float) -> void:
		var col: Color = INGREDIENTS[kind]["colour"] if INGREDIENTS.has(kind) else Color("cccccc")
		match kind:
			"bread":
				var crust := Color("c99a5b")
				Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.8, -0.4) * r, at + Vector2(0.8, -0.4) * r,
					at + Vector2(0.8, 0.75) * r, at + Vector2(-0.8, 0.75) * r]), r * 0.2, crust)
				ci.draw_circle(at + Vector2(-0.42, -0.42) * r, r * 0.42, crust)
				ci.draw_circle(at + Vector2(0.42, -0.42) * r, r * 0.42, crust)
				Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.65, -0.3) * r, at + Vector2(0.65, -0.3) * r,
					at + Vector2(0.65, 0.62) * r, at + Vector2(-0.65, 0.62) * r]), r * 0.15, col)
				ci.draw_circle(at + Vector2(-0.38, -0.38) * r, r * 0.3, col)
				ci.draw_circle(at + Vector2(0.38, -0.38) * r, r * 0.3, col)
			"lettuce":
				for j in 5:
					ci.draw_circle(at + Vector2(-0.6 + j * 0.3, sin(j * 1.7) * 0.12) * r, r * 0.34, col)
				ci.draw_line(at + Vector2(-0.7, 0.05) * r, at + Vector2(0.7, -0.05) * r, col.lightened(0.35), r * 0.08)
			"cucumber", "tomato":
				ci.draw_circle(at, r * 0.78, col)
				ci.draw_circle(at, r * 0.58, col.lightened(0.4))
				for j in 6:
					ci.draw_circle(at + Vector2.from_angle(j * TAU / 6.0) * r * 0.3, r * 0.07, col.darkened(0.15))
			"pepper":
				ci.draw_arc(at, r * 0.6, 0, TAU, 32, col, r * 0.3)
				ci.draw_circle(at + Vector2(0, -0.1) * r, r * 0.1, Color("6fa866"))
			"cheese":
				ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.8, 0.55) * r, at + Vector2(0.8, 0.55) * r,
					at + Vector2(0.55, -0.6) * r]), col)
				for q in [Vector2(-0.3, 0.25), Vector2(0.25, 0.3), Vector2(0.35, -0.2)]:
					ci.draw_circle(at + q * r, r * 0.11, col.darkened(0.15))
			"egg":
				Items._ellipse(ci, at, r * 0.85, r * 0.65, col)
				ci.draw_circle(at + Vector2(0.05, 0.02) * r, r * 0.32, Color("f5c242"))
			"chicken":
				Items._ellipse(ci, at, r * 0.8, r * 0.55, col)
				for j in 3:
					ci.draw_line(at + Vector2(-0.45 + j * 0.3, -0.3) * r, at + Vector2(-0.3 + j * 0.3, 0.3) * r,
						col.darkened(0.12), r * 0.07)
			"fish":
				Items._ellipse(ci, at + Vector2(-0.1, 0) * r, r * 0.6, r * 0.42, col)
				ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.4, 0) * r, at + Vector2(0.85, -0.38) * r,
					at + Vector2(0.85, 0.38) * r]), col)
				ci.draw_circle(at + Vector2(-0.4, -0.08) * r, r * 0.07, Things.INK)
			"jam", "honey":
				Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.55, -0.45) * r, at + Vector2(0.55, -0.45) * r,
					at + Vector2(0.55, 0.75) * r, at + Vector2(-0.55, 0.75) * r]), r * 0.2, Color("f3ece2"))
				Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.48, -0.15) * r, at + Vector2(0.48, -0.15) * r,
					at + Vector2(0.48, 0.68) * r, at + Vector2(-0.48, 0.68) * r]), r * 0.16, col)
				ci.draw_rect(Rect2(at + Vector2(-0.62, -0.75) * r, Vector2(1.24, 0.32) * r),
					Color("e27d8c") if kind == "jam" else Color("c98f58"))
			"banana":
				for q in [Vector2(-0.4, 0.15), Vector2(0.0, -0.2), Vector2(0.4, 0.15)]:
					ci.draw_circle(at + q * r, r * 0.36, col)
					ci.draw_circle(at + q * r, r * 0.08, col.darkened(0.25))
			"strawberry":
				ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.6, -0.35) * r, at + Vector2(0.6, -0.35) * r,
					at + Vector2(0, 0.75) * r]), col)
				ci.draw_circle(at + Vector2(-0.3, -0.35) * r, r * 0.3, col)
				ci.draw_circle(at + Vector2(0.3, -0.35) * r, r * 0.3, col)
				ci.draw_circle(at + Vector2(0, -0.62) * r, r * 0.15, Color("6fa866"))
				for q in [Vector2(-0.2, -0.1), Vector2(0.2, -0.05), Vector2(0, 0.25)]:
					ci.draw_circle(at + q * r, r * 0.05, Color("fbe7a0"))


var phase := Phase.SETUP
var round_i := -1
var robot: Robot
var learner := SandwichLearner.new()
var pantry: Array = []            # what each bin holds now
var delivered := false            # this round's delivery has come (on the first bell)
var card: Array = []              # the rule cook's recipe: LAYERS ingredient names ("" = empty step)
var show_plate: Array = []        # layers on the teaching plate
var rule_plate: Array = []        # what each cook has made so far this cook
var robot_plate: Array = []
var robot_plan: Array = []
var rule_stuck := -1              # the step the rule cook stopped at (-1: not stuck)
var cook_step := 0
var cook_time := 0.0
var runs := 0
var taught := 0
var loose: Array[Card] = []       # ingredient cards in fingers
var step_wobble := [0.0, 0.0, 0.0, 0.0]
var bin_wobble: Array[float] = []
var bell_wobble := 0.0
var bell_ring := 0.0
var rule_shake := 0.0
var show_wobble := 0.0
var hint_time := 0.0
var idle_time := 0.0
var _flying := 0                  # layers still flying to a plate


func _ready() -> void:
	super()
	show_baskets = false
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())
	for i in BIN_ANGLES.size():
		bin_wobble.append(0.0)
	robot = Robot.new()
	robot.position = CENTRE + ROBOT_AT
	robot.look_at_pos = CENTRE
	add_child(robot)
	restart()


func restart() -> void:
	round_id += 1
	round_i = (round_i + 1) % ROUNDS.size()
	look = round_i % LOOKS.size()
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	loose.clear()
	learner.shown.clear()
	pantry = ROUNDS[round_i]["pantry"].duplicate()
	delivered = false
	card = ["", "", "", ""]
	show_plate.clear()
	rule_plate.clear()
	robot_plate.clear()
	robot_plan.clear()
	rule_stuck = -1
	runs = 0
	taught = 0
	_flying = 0
	phase = Phase.SETUP
	phase_time = 0.0
	hint_time = 0.0
	idle_time = 0.0
	robot.celebrate = false
	robot.set_mood("idle", 0.0)


# ---------------------------------------------------------------- places

func bin_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(BIN_ANGLES[i])) * BIN_R


func step_pos(i: int) -> Vector2:
	return CENTRE + Vector2(CARD_X[i], CARD_Y)


func plate_pos(rule_side: bool) -> Vector2:
	return CENTRE + (RULE_AT if rule_side else ROBOT_AT) + Vector2(0, PLATE_Y)


func show_pos() -> Vector2:
	return CENTRE + SHOW_AT


func memory_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(MEMORY_ANGLES[i])) * MEMORY_R


func bin_at(p: Vector2) -> int:
	for i in BIN_ANGLES.size():
		if p.distance_to(bin_pos(i)) <= BIN_SIZE + 6.0:
			return i
	return -1


func step_at(p: Vector2) -> int:
	for i in LAYERS:
		if p.distance_to(step_pos(i)) <= STEP_R + 14.0:
			return i
	return -1


## Ready to cook: every step of the card written, and the robot shown enough sandwiches.
func all_set() -> bool:
	return not card.has("") and learner.shown.size() >= NEED_SHOWN


## A card's item. Its "kind" stays empty (some ingredient names are also fruit pictures the cards would draw).
static func make_item(kind: String) -> Dictionary:
	return {"kind": "", "ingredient": kind, "apple": false, "colour": INGREDIENTS[kind]["colour"], "size": 1.0}


# ---------------------------------------------------------------- hooks

func basket_at(_p: Vector2) -> int:
	return -1   # no baskets in the kitchen


func _flick_target(_p: Vector2, _vel: Vector2) -> int:
	return -1


func _grabbable() -> Array[Card]:
	return loose


## A finger on a pantry bin takes an ingredient (there is always more); the shared code then holds it.
func _touch_down(index: int, p: Vector2) -> void:
	var b := bin_at(p)
	if b >= 0 and phase != Phase.DONE and p.distance_to(CENTRE) <= TABLE_R:
		var c := IngredientCard.new()
		c.item = make_item(pantry[b])
		c.position = p
		c.target_pos = p
		c.snap_rotation(facing(p))
		add_child(c)
		loose.append(c)
		bin_wobble[b] = 0.3
	super(index, p)


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)
	idle_time = 0.0


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _tap(p: Vector2) -> bool:
	if p.distance_to(robot.position) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		if phase == Phase.DONE and phase_time > 2.0:
			_done()
		return true
	if p.distance_to(CENTRE) <= BELL_R + 12.0:
		ring()
		return true
	var s := step_at(p)
	if s >= 0 and card[s] != "" and phase != Phase.COOK:
		card[s] = ""   # tap a written step to rub it out
		Sfx.play("back", 0.9)
		return true
	if p.distance_to(CENTRE + RULE_AT) <= 70.0:
		rule_shake = 0.4
		Sfx.play("poke", 0.6)
		return true
	return false


func _has_progress() -> bool:
	return taught > 0 or runs > 0 or card.any(func(k): return k != "")


## An ingredient let go: onto a recipe step (it writes that step), onto the teaching plate (a layer), or anywhere
## else (it goes back to the pantry).
func _drop(c: Card, _b: int) -> void:
	loose.erase(c)
	idle_time = 0.0
	var p := c.target_pos
	var kind: String = c.item["ingredient"]
	var s := step_at(p)
	if s >= 0 and phase != Phase.COOK:
		card[s] = kind
		step_wobble[s] = 0.3
		rule_shake = 0.2
		Sfx.play("pop", 1.1)
		_vanish(c)
		return
	if p.distance_to(show_pos()) <= PLATE_R + 30.0 and phase != Phase.COOK and show_plate.size() < LAYERS:
		_fly(c, show_pos(), func(): _add_shown(c, kind))
		return
	_vanish(c)


func _vanish(c: Card) -> void:
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.2)
	tw.tween_callback(c.queue_free)


## A layer on the teaching plate. Four make a sandwich: the robot keeps it.
func _add_shown(c: Card, kind: String) -> void:
	c.queue_free()
	show_plate.append(kind)
	show_wobble = 0.3
	robot.look_at_pos = show_pos()
	if show_plate.size() < LAYERS:
		return
	learner.shown.append(show_plate.duplicate())
	while learner.shown.size() > SHOWN_MAX:
		learner.shown.pop_front()
	taught += 1
	robot.set_mood("happy", 0.8)
	Sfx.play("tada", 1.1)
	show_plate.clear()


func _step(delta: float) -> void:
	rule_shake = maxf(0.0, rule_shake - delta)
	bell_wobble = maxf(0.0, bell_wobble - delta)
	bell_ring = maxf(0.0, bell_ring - delta)
	show_wobble = maxf(0.0, show_wobble - delta)
	for i in LAYERS:
		step_wobble[i] = maxf(0.0, step_wobble[i] - delta)
	for i in bin_wobble.size():
		bin_wobble[i] = maxf(0.0, bin_wobble[i] - delta)
	idle_time += delta
	match phase:
		Phase.SETUP, Phase.RESULTS:
			_hints(delta)
		Phase.COOK:
			_cook(delta)
		Phase.DONE:
			if phase_time > DONE_SECONDS:
				_done()


func _hints(delta: float) -> void:
	hint_time += delta
	if idle_time < HINT_AFTER or hint_time < HINT_EVERY:
		return
	hint_time = 0.0
	for i in LAYERS:
		if card[i] == "" or i == rule_stuck:
			step_wobble[i] = 0.8   # a step to write
	if learner.shown.size() < NEED_SHOWN:
		show_wobble = 0.8          # show the robot a sandwich
	if all_set():
		bell_wobble = 1.0


# ---------------------------------------------------------------- cooking

## Tap the bell: both cooks make a sandwich. Not ready yet: what's missing wiggles.
func ring() -> void:
	if phase != Phase.SETUP and phase != Phase.RESULTS:
		return
	bell_ring = 0.6
	if not all_set():
		Sfx.play("pop", 0.6)
		for i in LAYERS:
			if card[i] == "":
				step_wobble[i] = 1.0
		if learner.shown.size() < NEED_SHOWN:
			show_wobble = 1.0
		return
	Sfx.play("tada", 1.4)
	if not delivered:
		_deliver()
	runs += 1
	phase = Phase.COOK
	phase_time = 0.0
	cook_step = 0
	cook_time = 0.0
	rule_plate.clear()
	robot_plate.clear()
	rule_stuck = -1
	robot_plan = learner.make(pantry)
	robot.set_mood("think", 0.8)


## The day's delivery: up to two fillings the kids used (the card's first) are gone, and something new comes
## instead, so the rule cook meets an ingredient its card doesn't name.
func _deliver() -> void:
	delivered = true
	var instead: Dictionary = ROUNDS[round_i]["instead"]
	var used := []
	for k in card:
		if instead.has(k) and k in pantry and not k in used:
			used.append(k)
	for s in learner.shown:
		for k in s:
			if instead.has(k) and k in pantry and not k in used:
				used.append(k)
	for k in used.slice(0, 2):
		for i in pantry.size():
			if pantry[i] == k:
				pantry[i] = instead[k]
				bin_wobble[i] = 1.2


func _cook(delta: float) -> void:
	cook_time += delta
	if cook_time < LAYER_SECONDS or _flying > 0:
		return
	cook_time = 0.0
	if cook_step >= LAYERS:
		_end_cook()
		return
	# The rule cook: the step's ingredient, if the pantry has it.
	if rule_stuck < 0:
		var k: String = card[cook_step]
		var b := pantry.find(k)
		if b < 0:
			rule_stuck = cook_step
			rule_shake = 0.8
			step_wobble[cook_step] = 1.5
			Sfx.play("oops", 0.9)
		else:
			_send(k, b, true)
	# The robot cook: what its learned style picks.
	var rk: String = robot_plan[cook_step]
	robot.look_at_pos = bin_pos(pantry.find(rk))
	_send(rk, pantry.find(rk), false)
	cook_step += 1


## An ingredient flies from its bin to a cook's plate.
func _send(kind: String, b: int, rule_side: bool) -> void:
	var c := IngredientCard.new()
	c.item = make_item(kind)
	c.position = bin_pos(b)
	c.target_pos = bin_pos(b)
	c.snap_rotation(facing(bin_pos(b)))
	add_child(c)
	bin_wobble[b] = 0.3
	_flying += 1
	var rid := round_id
	_fly(c, plate_pos(rule_side), func():
		c.queue_free()
		if rid != round_id:
			return
		_flying -= 1
		(rule_plate if rule_side else robot_plate).append(kind))


func _end_cook() -> void:
	if rule_stuck < 0:
		phase = Phase.DONE
		phase_time = 0.0
		robot.set_mood("dance", 3.0)
		robot.celebrate = true
		return
	phase = Phase.RESULTS
	phase_time = 0.0
	hint_time = 0.0
	idle_time = 0.0
	robot.set_mood("happy", 1.0)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var lk: Dictionary = LOOKS[look]
	draw_circle(CENTRE, TABLE_R, lk["floor"])
	# Kitchen floor tiles: a soft check, still.
	for gx in range(-6, 6):
		for gy in range(-6, 6):
			if (gx + gy) % 2 == 0:
				var q := CENTRE + Vector2(gx * 90.0 + 45.0, gy * 90.0 + 45.0)
				if q.distance_to(CENTRE) < TABLE_R - 80.0:
					draw_rect(Rect2(q - Vector2(45, 45), Vector2(90, 90)), Color(lk["tile"], 0.5))
	for i in 48:
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	# A counter under each cook.
	for side in [RULE_AT, ROBOT_AT]:
		Things._soft_poly(self, PackedVector2Array([CENTRE + side + Vector2(-125, -290), CENTRE + side + Vector2(125, -290),
			CENTRE + side + Vector2(125, 290), CENTRE + side + Vector2(-125, 290)]), 30.0, Color(lk["counter"], 0.7))
	# The pantry: a shelf band along the top and bottom edge, with its bins.
	for top in [true, false]:
		var a0 := deg_to_rad(-142.0 if top else 38.0)
		draw_arc(CENTRE, BIN_R, a0, a0 + deg_to_rad(84.0), 32, Color("e8d3b2"), BIN_SIZE * 2.4)
	for i in BIN_ANGLES.size():
		_draw_bin(i)
	_draw_card()
	_draw_plate(show_pos(), show_plate, true)
	_draw_plate(plate_pos(true), rule_plate, false)
	_draw_plate(plate_pos(false), robot_plate, false)
	_draw_rule_cook(lk)
	for i in learner.shown.size():
		_draw_small_sandwich(memory_pos(i), learner.shown[i])
	_draw_bell()
	for r in ripples:
		var k: float = r[1] / 0.6
		draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


func _draw_bin(i: int) -> void:
	var p := bin_pos(i)
	var w := sin(bin_wobble[i] * 24.0) * 0.2 * minf(bin_wobble[i], 1.0)
	draw_set_transform(p, facing(p) + w, Vector2.ONE)
	draw_circle(Vector2(0, 4), BIN_SIZE, Color(0, 0, 0, 0.07))
	draw_circle(Vector2.ZERO, BIN_SIZE, Color("fbf3e6"))
	draw_arc(Vector2.ZERO, BIN_SIZE - 3.0, 0, TAU, 32, Color("c9a27a"), 5.0)
	Ingredients.draw(self, pantry[i], Vector2(0, 2), 26.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The rule cook's recipe card: a paper strip with four steps, each with its number of dots (bottom layer first).
func _draw_card() -> void:
	var mid := (step_pos(0) + step_pos(LAYERS - 1)) / 2.0
	var rot := 0.0   # the row of steps runs straight across, like a card laid on the counter
	draw_set_transform(mid, rot, Vector2.ONE)
	Things._soft_poly(self, PackedVector2Array([Vector2(-150, -44), Vector2(150, -44), Vector2(150, 64), Vector2(-150, 64)]),
		10.0, Color(0, 0, 0, 0.06))
	Things._soft_poly(self, PackedVector2Array([Vector2(-150, -48), Vector2(150, -48), Vector2(150, 58), Vector2(-150, 58)]),
		10.0, Color("fffaf2"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in LAYERS:
		var p := step_pos(i)
		var w := sin(step_wobble[i] * 24.0) * 0.25 * minf(step_wobble[i], 1.0)
		draw_set_transform(p, rot + w, Vector2.ONE)
		if card[i] == "":
			for j in 12:
				var a := j * TAU / 12.0
				draw_arc(Vector2.ZERO, STEP_R - 3.0, a, a + TAU / 24.0, 4, Color("b8a58c"), 3.0)
		else:
			draw_circle(Vector2.ZERO, STEP_R, Color("f3e6d0") if i != rule_stuck else Color("ffd9b0"))
			Ingredients.draw(self, card[i], Vector2(0, 2), 22.0)
		for j in i + 1:   # the step's number, as dots under it
			draw_circle(Vector2((j - i / 2.0) * 9.0, STEP_R + 12.0), 3.2, Color("9c8466"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A plate with its sandwich layers, bottom first, each a little higher (towards the plate's own top).
func _draw_plate(p: Vector2, layers: Array, teaching: bool) -> void:
	var w := sin(show_wobble * 24.0) * 0.15 * minf(show_wobble, 1.0) if teaching else 0.0
	draw_set_transform(p, facing(p) + w, Vector2.ONE)
	draw_circle(Vector2(0, 5), PLATE_R, Color(0, 0, 0, 0.07))
	draw_circle(Vector2.ZERO, PLATE_R, Color("fffaf2"))
	draw_arc(Vector2.ZERO, PLATE_R - 8.0, 0, TAU, 40, Color("9cc9e8") if teaching else Color("e6d8c3"), 4.0)
	if teaching and layers.is_empty():
		for j in LAYERS:   # four dotted spots: four layers make a sandwich
			draw_arc(Vector2(0, 16 - j * 10.0), 12.0, 0, TAU, 12, Color("c9b8a4"), 2.0)
	for j in layers.size():
		Ingredients.draw(self, layers[j], Vector2(0, 21 - j * 14.0), 27.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_small_sandwich(p: Vector2, layers: Array) -> void:
	draw_set_transform(p, facing(p), Vector2.ONE)
	draw_circle(Vector2.ZERO, 34.0, Color("fffaf2"))
	draw_arc(Vector2.ZERO, 34.0, 0, TAU, 32, Color("8cc084"), 3.0)
	for j in layers.size():
		Ingredients.draw(self, layers[j], Vector2(0, 9 - j * 6.0), 16.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The rule cook: a little kitchen machine with a chef's hat and a screen. It shakes and shows "?" when stuck.
func _draw_rule_cook(lk: Dictionary) -> void:
	var p := CENTRE + RULE_AT
	var shake := sin(rule_shake * 50.0) * 6.0 * minf(rule_shake, 1.0)
	draw_set_transform(p + Vector2(shake, 0), facing(p), Vector2.ONE)
	Things._soft_poly(self, PackedVector2Array([Vector2(-60, -48), Vector2(60, -48), Vector2(60, 62), Vector2(-60, 62)]),
		14.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(self, PackedVector2Array([Vector2(-60, -54), Vector2(60, -54), Vector2(60, 56), Vector2(-60, 56)]),
		14.0, lk["rule"])
	Things._soft_poly(self, PackedVector2Array([Vector2(-60, 30), Vector2(60, 30), Vector2(60, 56), Vector2(-60, 56)]),
		10.0, lk["rule_dark"])
	Things._soft_poly(self, PackedVector2Array([Vector2(-40, -36), Vector2(40, -36), Vector2(40, 18), Vector2(-40, 18)]),
		8.0, Color("4a3b33"))
	# Its chef's hat.
	draw_rect(Rect2(-30, -72, 60, 18), Color("fffaf2"))
	for x in [-20.0, 0.0, 20.0]:
		draw_circle(Vector2(x, -80), 17.0, Color("fffaf2"))
	# Its screen: the steps done (dots), or "?" when stuck.
	if rule_stuck >= 0:
		draw_string(ThemeDB.fallback_font, Vector2(-20, 6), "?", HORIZONTAL_ALIGNMENT_CENTER, 40, 40, Color("ff9f45"))
	elif phase == Phase.COOK:
		for j in mini(cook_step, LAYERS):
			draw_circle(Vector2(-24 + j * 16.0, -8), 5.0, Color("8cc084"))
	else:
		draw_line(Vector2(-26, -8), Vector2(26, -8), Color(1, 1, 1, 0.3), 4.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The bell in the middle: tap it to cook. Yellow-topped when everything is ready.
func _draw_bell() -> void:
	var w := sin(bell_wobble * 20.0) * 0.2 * minf(bell_wobble, 1.0) + sin(bell_ring * 30.0) * 0.12 * minf(bell_ring, 1.0)
	draw_circle(CENTRE + Vector2(0, 5), BELL_R, Color(0, 0, 0, 0.08))
	draw_set_transform(CENTRE, w, Vector2.ONE)
	draw_circle(Vector2.ZERO, BELL_R, Color("e0bf94"))
	var ready := all_set() and (phase == Phase.SETUP or phase == Phase.RESULTS)
	draw_circle(Vector2.ZERO, BELL_R - 10.0, Color("f5c242") if ready else Color("d9c8b0"))
	draw_circle(Vector2.ZERO, 10.0, Color("c98f58"))
	draw_circle(Vector2(-12, -12), 6.0, Color(1, 1, 1, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
