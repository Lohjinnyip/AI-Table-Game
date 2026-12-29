extends BeltLevel
## World 4: "Missing examples" (bias), as a robot gardener. Pok Pok-style exploring, not sorting.
##
## The robot looks after a vegetable patch: two beds of six plants, left and right of it. Its job is to water its
## vegetable (the round's `target`, on a little sign by the robot), but it has only ever seen one colour of it
## (white mushrooms only, purple corn only). Its pieces are the veg set, Things.GAME_SET[4].
##
## Water: the robot looks at each plant in turn (a dashed line shows the memory it is reminded of). One it thinks is
##        its vegetable gets watered and perks up; anything else it passes by. A vegetable in a colour it has
##        never seen isn't its vegetable to the robot, so it is left out: it droops, dry. (Nothing bad happens to
##        the other plants; they just aren't the robot's job.)
## Find:  trees, bushes and crates round the edge hide vegetables (everything answers a poke). Tap one to shake it
##        and one pops out. Drag or flick a vegetable onto the robot to show it ("this is one too" or "this
##        isn't"). As soon as the robot has seen what was missing, it waters the dry plants it now knows, and they
##        perk up. Places that hide something useful rustle now and then as a hint, and if nobody finds it for a
##        while, that place shakes it out by itself. No timers, no fail screens.
## Done:  the result dots and the memory parade, then a new round in which the robot saw a different vegetable.

## Each round: its vegetable (`target`), what the robot has already seen ("apples": yes, "nots": no), the
## vegetables growing in its beds ("tests"), and what the garden hides (2 per place). A vegetable is "kind" or "kind:colour".
## Picked with the real learner (a probe over every veg set-up, 200 tries each with the cards' small colour changes):
## with "apples" and "nots" only, colour is what tells them apart, so the robot always gets the first other colour
## wrong, and one example of it always puts it right, the rest of the round too.
## (The same probe holds for watering: watering is the robot saying "yes, that's my vegetable".)
const VARIANTS := [
	{   # Only ever saw white mushrooms: a red toadstool isn't a mushroom to it (one fixes the brown one too).
		"target": "mushroom",
		"apples": ["mushroom:efe6da", "mushroom:efe6da", "mushroom:efe6da"],
		"nots": ["peapod", "pumpkin", "broccoli"],
		"tests": ["mushroom:efe6da", "pumpkin", "mushroom", "broccoli", "mushroom:b98a62", "peapod"],
		"garden": ["mushroom", "mushroom", "mushroom", "mushroom:b98a62", "peapod", "pumpkin", "broccoli", "carrot",
			"corn", "mushroom:efe6da", "carrot", "corn"],
	},
	{   # Only ever saw purple corn: plain yellow corn isn't corn to it (one fixes the red corn too).
		"target": "corn",
		"apples": ["corn:9b6fc4", "corn:9b6fc4", "corn:9b6fc4"],
		"nots": ["carrot", "peapod", "pumpkin"],
		"tests": ["corn:9b6fc4", "carrot", "corn", "peapod", "corn:df5454", "pumpkin"],
		"garden": ["corn", "corn", "corn", "corn:df5454", "corn:efe6da", "carrot", "peapod", "pumpkin", "broccoli",
			"mushroom", "corn:9b6fc4", "carrot"],
	},
	{   # Hard: only ever saw green peppers: red, yellow and orange ones all go dry, and the garden hides look-alikes.
		"target": "pepper",
		"apples": ["pepper:6fa866", "pepper:6fa866", "pepper:6fa866"],
		"nots": ["mushroom", "potato:c8504a", "broccoli:c9d97a"],
		"tests": ["pepper:6fa866", "mushroom", "pepper", "potato:c8504a", "pepper:f2a649", "pepper:f5c242"],
		"garden": ["pepper:6fa866", "pepper:f5c242", "pepper", "pepper:f2a649", "mushroom", "potato:c8504a",
			"broccoli:c9d97a", "carrot", "corn", "mushroom", "potato:c8504a", "corn"],
	},
]

## Real colours each vegetable also comes in, besides its usual one (Things.KINDS): purple carrots, white
## aubergines, red onions... A random round (fixed off) picks the robot's vegetable, the one colour of it the robot
## has seen, and the colour(s) it never saw, from these.
const VEG_COLOURS := {
	"carrot": ["9b6fc4", "f5d36b", "efe6da"],
	"corn": ["9b6fc4", "df5454", "efe6da"],
	"peapod": ["9b6fc4", "e8d36b"],
	"pumpkin": ["efe6da", "8fae6a", "f5d36b"],
	"mushroom": ["efe6da", "b98a62"],
	"broccoli": ["9b6fc4", "c9d97a"],
	"potato": ["8c6bb8", "c8504a", "e8c86b"],
	"eggplant": ["efe6da", "9ccb69"],
	"onion": ["b8404c", "efe6da"],
	"pepper": ["6fa866", "f5c242", "f2a649"],
	"cabbage": ["8c5aa8", "e8e6d0"],
	"radish": ["efe6da", "8c6bb8"],
}
const PROBE_TRIES := 25       # a random round is played through this many times (with the cards' small colour
                              # changes) by the real learner before it is used

## The hiding places round the edge, kept clear of the baskets (left and right) and the house buttons.
const SPOTS := [
	{"angle": -PI / 2.0, "type": "tree"},
	{"angle": -PI / 3.0, "type": "crate"},
	{"angle": -PI * 2.0 / 3.0, "type": "bush"},
	{"angle": PI / 2.0, "type": "tree"},
	{"angle": PI / 3.0, "type": "bush"},
	{"angle": PI * 2.0 / 3.0, "type": "crate"},
]
const GARDEN_R := 438.0       # where the hiding places stand
const SPOT_R := 62.0          # how big each one is (and how near a tap must be)
const REST_R := 318.0         # where a vegetable lands after it pops out
const BED_R := 268.0          # the two vegetable beds, left and right of the robot
const BED_W := 96.0           # the soil's width in a bed (drawing only)
const BED_SPAN := 0.78        # how far round each bed reaches either side of left / right (drawing only)
const PATIO_R := 196.0        # the robot's flagstone patio (drawing only)
const THEME := Color("6fa866")   # world 4's leaf green (the start menu's bubble)
const BED_ANGLES := [PI - 0.5, 0.0, PI, 0.5, PI + 0.5, -0.5]   # left and right take turns, so the robot turns round
## 3 or 4 players (Players): kids sit at the sides too, so the two side beds would be in front of them and a
## vegetable popping out of a hiding place there would land on a plant. Instead the six plants stand in a ring of
## little beds round the patio, and the hiding places stand in the gaps between them, so every kid has one or two
## in front of them. 1 or 2 players (bottom, top): the layout above, three hiding places in front of each.
const RING_PLANTS := [PI / 6.0, PI * 7.0 / 6.0, PI / 2.0, -PI / 2.0, PI * 5.0 / 6.0, -PI / 6.0]   # across, in turn
const RING_SPOTS := [
	{"angle": 0.0, "type": "tree"},
	{"angle": PI / 3.0, "type": "crate"},
	{"angle": PI * 2.0 / 3.0, "type": "bush"},
	{"angle": PI, "type": "tree"},
	{"angle": -PI * 2.0 / 3.0, "type": "crate"},
	{"angle": -PI / 3.0, "type": "bush"},
]
const RING_BED_SPAN := 0.34    # each little bed reaches this far either side of its plant (drawing only)
const PLANT_R := 46.0
const LOOK_SECONDS := 0.9     # the robot looks at a plant (and its memory) before it waters it or moves on
const POUR_SECONDS := 1.0
const WILT_SECONDS := 1.5
const SHOW_R := Robot.BODY_R + 70.0   # a vegetable let go this close to the robot is shown to it
const SHAKE_SECONDS := 0.6
const MEMORY_MAX := 6         # the robot keeps at most this many examples on each side (it forgets the oldest)
const HINT_AFTER := 5.0       # while a card waits: after this long, useful places start to rustle...
const HINT_EVERY := 3.5       # ...this often
const HELP_AFTER := 25.0      # and after this long, a useful place shakes out what it hides by itself...
const HELP_EVERY := 15.0      # ...and again this often
const DONE_SECONDS := 5.0    # (was 10: the user asked for half the wait after a win)

## Each round has its own look (one theme per world, README section 3): a spring garden, an autumn orchard, then a
## summer meadow with pink blossom.
## Everything here stays still: no twinkling.
const LOOKS := [
	{"grass": Color("e2e8c8"), "tuft": Color("ccd6ad"), "crown": Color("8fc07a"), "crown_dark": Color("7fb36b"),
		"crown_light": Color("a5cf8c"), "petal": Color("fbf0dc"), "heart": Color("f7d46b"), "dots": []},
	{"grass": Color("ebe3c6"), "tuft": Color("d9cda3"), "crown": Color("b5c072"), "crown_dark": Color("9fb064"),
		"crown_light": Color("cfd08a"), "petal": Color("f6b48f"), "heart": Color("e58f6a"),
		"dots": [Vector2(-34, -2), Vector2(22, -30), Vector2(30, 14), Vector2(-6, 6)]},   # a few autumn leaves
	{"grass": Color("e6e9c2"), "tuft": Color("cfd7a2"), "crown": Color("79b86e"), "crown_dark": Color("68a75e"),
		"crown_light": Color("95ca86"), "petal": Color("f9dde4"), "heart": Color("f2a649"), "dots": []},   # summer
	{"grass": Color("dfe9d6"), "tuft": Color("c6d6b8"), "crown": Color("84bb86"), "crown_dark": Color("72aa74"),
		"crown_light": Color("9fcf9c"), "petal": Color("e3e6f7"), "heart": Color("8fbfe0"), "dots": []},   # top: after the rain
]

## For the voice line later (the done screen has no words).
const TEXT := {
	"en": {"learned": "The robot needed more kinds of examples!"},
	"ms": {"learned": "Robot perlukan lebih banyak jenis contoh!"},
	"zh": {"learned": "机器人需要更多种类的例子！"},
}

enum Phase { INTRO, WATER, FIND, DONE }

var phase := Phase.INTRO
var ring := false             # 3 or 4 players: plants in a ring, hiding places between them (RING_PLANTS)
var variant := 0              # this round: 0 easy, 1 medium, 2 hard
## The top stage (stage 4; the user, 24 Dec 2026): after the hard round, a harder one again and again (a new
## vegetable each time) until the house button or 10 minutes with no touches. variant stays 2; make_round(3).
var top := false
var next_top := false
var _top_runs := 0     # how many times the top stage has started in a row (the first gets the newest look)
var next_round := 0           # the round the next restart plays: only a finished round moves it on (after the hard
                              # one, easy again), so a table left alone, or new visitors, start easy
## true: play the hand-picked VARIANTS exactly (the checks use this). false: every round is a new random set-up,
## checked with the real learner (make_round): round 1 has one colour the robot never saw, which one example fixes;
## round 2 is harder: two colours it never saw go dry, the vegetables it knows aren't its job look like them, and the
## garden hides look-alikes in those colours (other vegetables), so kids must find the right vegetable, not just the
## right colour. Round 3 is hard: three colours it never saw go dry, with even more look-alikes hidden.
var fixed := false
var setup := {}               # this round's set-up: {target, apples, nots, tests, garden}, as in VARIANTS
var learner := Learner.new()
var robot: Robot
var spots: Array[Dictionary] = []   # {angle, type, items: Array (vegetables still hidden), shake, rustle, card}
var plants: Array[Dictionary] = []  # {item, angle, state: growing / watered / dry / passed, t}
var plant_i := 0              # the plant the robot is looking at in its first round of watering
var queue: Array[int] = []    # dry plants it now knows, still to water
var step := ""                # look, pour (while watering)
var step_time := 0.0
var current := -1             # the plant being looked at or watered
var prediction := {}
var results: Array[String] = []    # "right" (watered first time) or "fixed" (after the kids helped), per target plant
var find_time := 0.0
var hint_time := 0.0
var help_time := 0.0
var taught := 0
var _plant_draws := {}     # plant * 3 + look -> [its item, its stamps, (made yet)] (_plant_set, _warm_next)
var _warmed_round := -1    # the round whose plants' stamps are all made (_warm_next)
var _spot_draws := {}      # "type look" -> [stamp key, painter] (_draw_spot)
var _lid_paint: Callable   # the crate lid's stamp painter (_draw_spot)


func _ready() -> void:
	super()
	show_baskets = false
	if get_parent() == get_tree().root:   # run on its own; inside the game, game.gd adds the crayon layer
		add_child(CrayonLayer.new())
	learner.learn_clues = true   # the robot works out which clues matter from what it has seen: here, colour
	robot = Robot.new()
	robot.position = CENTRE
	robot.learner = learner
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	restart()


func restart() -> void:
	round_id += 1
	variant = next_round
	top = next_top
	next_round = 0
	next_top = false
	_top_runs = _top_runs + 1 if top else 0
	look = Looks.pick(variant + 1 + int(top), LOOKS.size(), _top_runs > 1, look)
	var last: String = setup.get("target", "")
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	results.clear()
	queue.clear()
	plant_i = 0
	current = -1
	step = ""
	taught = 0
	ring = Players.count >= 3
	var bed_angles: Array = RING_PLANTS if ring else BED_ANGLES
	var spot_layout: Array = RING_SPOTS if ring else SPOTS
	# A random round is re-rolled until the very cards made here (with their small colour changes) play right.
	for attempt in 30:
		setup = VARIANTS[variant] if fixed else make_round(3 if top else variant, last)
		var v: Dictionary = setup
		learner.clear()
		for k in v["apples"]:
			learner.add(make_item(k), true)
		for k in v["nots"]:
			learner.add(make_item(k), false)
		plants.clear()
		for i in v["tests"].size():
			plants.append({"item": make_item(v["tests"][i]), "angle": bed_angles[i % bed_angles.size()],
				"state": "growing", "t": 0.0})
		if fixed or plants_ok():
			break
	var v: Dictionary = setup
	var stock: Array = v["garden"].duplicate()
	stock.shuffle()
	spots.clear()
	for i in spot_layout.size():
		spots.append({"angle": spot_layout[i]["angle"], "type": spot_layout[i]["type"], "items": [stock[2 * i], stock[2 * i + 1]],
			"shake": 0.0, "rustle": 0.0, "card": null})
	phase = Phase.INTRO
	phase_time = 0.0
	robot.highlight = -1
	robot.celebrate = false
	robot.want_pulse = [false, false]
	robot.want_each = Robot.SLOTS_EACH
	robot.set_mood("idle", 0.0)
	talk_pictures(_talk_key(), _talk_names())
	talk_goal(_talk_key())


## The lines name the robot's vegetable and the first colour of it the robot never saw ("I'd never seen purple
## carrots."): the first plant in its beds of its kind, but not the one it was shown.
func _talk_names() -> Dictionary:
	var t: String = setup.get("target", "")
	if t == "":
		return {}
	var seen: String = setup["apples"][0]
	for sp in setup["tests"]:
		if str(sp).get_slice(":", 0) == t and sp != seen:
			var c: Color = Color(str(sp).get_slice(":", 1)) if str(sp).contains(":") else Things.KINDS[t]["colour"]
			return {"veg": t, "colour": TalkLines.colour_id(c)}
	return {"veg": t}


## This round's key for the robot's lines (TalkLines): rounds 1 to 3, then the top stage.
func _talk_key() -> String:
	return "missing.top" if top else "missing.%d" % (variant + 1)


## The robot's thought bubble at the win: its vegetable in every colour it now knows (new ones first).
func _talk_thought() -> Callable:
	var seen := {}
	var veg := []
	for j in range(learner.examples.size() - 1, -1, -1):
		var e: Dictionary = learner.examples[j]
		var spec: String = e["item"].get("spec", "")
		if e["label"] and not seen.has(spec):
			seen[spec] = true
			veg.append(e["item"])
	veg = veg.slice(0, 4)
	return func(ci: CanvasItem, at: Vector2, r: float):
		for i in veg.size():
			var a := TAU * i / veg.size() - PI / 2.0
			var p := at if veg.size() == 1 else at + Vector2.from_angle(a) * r * 0.48
			Things.draw(ci, veg[i], p, r * (0.75 if veg.size() == 1 else 0.48))

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for s in spots:
		var c: Card = s["card"]
		if c != null and is_instance_valid(c) and c.state == "loose":
			out.append(c)
	return out


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		if phase == Phase.DONE and phase_time > 2.0:
			_done()
		return true
	var i := spot_at(p)
	if i >= 0:
		shake(i)
		return true
	return false


## A finished round: the next one is harder; after the hard one comes the top stage, and then the top stage again.
func _done() -> void:
	next_top = variant >= VARIANTS.size() - 1
	next_round = mini(variant + 1, VARIANTS.size() - 1)
	super()


func _has_progress() -> bool:
	return phase == Phase.DONE or plant_i > 0 or taught > 0


## The tutorial hand: round 1 only, while kids search (not while the robot waters).
func _tutorial_on() -> bool:
	return variant == 0 and _hand_ready()


func _hand_ready() -> bool:
	return phase == Phase.FIND and step == "" and queue.is_empty()


## Which round is being played (BeltLevel: the guided round's words), or null on the top stage.
func _demo_level() -> Variant:
	return null if top else variant


## The guided round (BeltLevel.GUIDE_QUIET): the robot waters first, then the hand shows shaking a hiding place and
## showing the robot what popped out; once one vegetable has been shown, the kids work out what else it needs to see,
## with a hint after 10 s.
func _guide_taught() -> bool:
	return taught > 0


## What to do next: show the robot a vegetable that's out and would help (drag it onto the robot), or shake the
## place that hides one. (Before the first is shown, the guided round: any place, and whatever pops out.) A place whose vegetable is out but doesn't help is blocked (it drops one at a time):
## showing that one to the robot frees it.
func _tutorial_move() -> Dictionary:
	if taught == 0:   # the guided round: how to find one and show it, not which (the first place, what pops out)
		for s in spots:
			var c: Card = s["card"]
			if c != null and is_instance_valid(c) and c.state == "loose":
				return {"from": c.position, "to": CENTRE, "card": c}
		for i in spots.size():
			if not (spots[i]["items"] as Array).is_empty() and (spots[i]["card"] == null or not is_instance_valid(spots[i]["card"])):
				return {"at": spot_pos(i)}
	for s in spots:
		var c: Card = s["card"]
		if c != null and is_instance_valid(c) and c.state == "loose" and helps_item(c.item):
			return {"from": c.position, "to": CENTRE, "card": c}
	for i in spots.size():
		if _spot_helps(i) == "":
			continue
		var c: Card = spots[i]["card"]
		if c != null and is_instance_valid(c):
			if c.state == "loose":
				return {"from": c.position, "to": CENTRE, "card": c}
			continue
		return {"at": spot_pos(i)}
	return {}


## There are no baskets: a vegetable let go on (or near) the robot is shown to it. 0 = the robot, -1 = nowhere.
func basket_at(p: Vector2) -> int:
	return 0 if p.distance_to(CENTRE) <= SHOW_R else -1


## A quick flick towards the robot shows it the vegetable too.
func _flick_target(p: Vector2, vel: Vector2) -> int:
	if vel.length() < FLICK_SPEED:
		return -1
	var dir := vel.normalized()
	var to := CENTRE - p
	var along := to.dot(dir)
	return 0 if along > 0.0 and along <= FLICK_REACH and absf(to.cross(dir)) <= SHOW_R else -1


## A vegetable let go: on (or flicked at) the robot, it is shown to it; back on its hiding place, it goes back to
## where it landed; anywhere else on the table it stays where it was let go, for anyone to pick up and carry on
## (kids relay vegetables through the middle). It stays its hiding place's one vegetable out, wherever it lies.
func _drop(c: Card, b: int) -> void:
	var i := _spot_of(c)
	if b < 0:
		c.state = "loose"
		var p := c.target_pos
		if i >= 0 and (spot_at(p) == i or p.distance_to(rest_pos(i)) <= SPOT_R or p.distance_to(CENTRE) > TABLE_R - 30.0):
			p = rest_pos(i)
		else:
			p = RestSpot.clear(p, _rest_blocks())
		c.target_pos = p
		c.target_rot = facing(p)
		return
	if i >= 0:
		spots[i]["card"] = null
	_fly(c, CENTRE, func(): _learn(c))


## The spots a resting vegetable keeps off: the robot, the hiding places, the plants and the house buttons (it would
## take their taps, or hide a plant drooping or perking up).
func _rest_blocks() -> Array:
	var half := Card.SIZE / 2.0
	var out := [[CENTRE, SHOW_R + 10.0]]
	for i in spots.size():
		out.append([spot_pos(i), SPOT_R + half * 0.6])
	for i in plants.size():
		out.append([plant_pos(i), PLANT_R + half * 0.5])
	for a in HomeButton.SPOT_ANGLES:
		out.append([CENTRE + Vector2.from_angle(a - board_turn) * HomeButton.SPOT_R, HomeButton.R + half])
	return out


func _step(delta: float) -> void:
	for s in spots:
		s["shake"] = maxf(0.0, s["shake"] - delta)
		s["rustle"] = maxf(0.0, s["rustle"] - delta)
	for pl in plants:
		pl["t"] += delta
	match phase:
		Phase.INTRO:
			if phase_time > 1.5:
				phase = Phase.WATER
				_look_at_plant(0)
		Phase.WATER, Phase.FIND:
			_process_water(delta)
		Phase.DONE:
			if phase_time > DONE_SECONDS:
				_done()


# ---------------------------------------------------------------- the round's vegetable

func target() -> String:
	return setup.get("target", VARIANTS[0]["target"])


# ---------------------------------------------------------------- random rounds

## How many colours of its vegetable the robot never saw, in round n (easy, medium, hard, top).
const UNSEEN := [1, 2, 3, 3]
## Look-alike vegetables hidden in the garden, by round (the top stage hides the most, so finding the right
## example takes more looking).
const ALIKE := [0, 3, 4, 5]   # (top: 1 seen + 3 unseen + 3 nots + 5 = all 12 hiding spots)

## A new set-up for round `n` (0, 1, 2, or 3 for the top stage), not about `avoid`'s vegetable. Tried until the real learner, played through
## PROBE_TRIES times, does what the round needs; if nothing passes (it shouldn't happen), the hand-picked one.
func make_round(n: int, avoid := "") -> Dictionary:
	var veg: Array = Things.SETS["veg"].duplicate()
	for attempt in 400:
		var t: String = veg[randi() % veg.size()]
		if t == avoid:
			continue
		var specs: Array = [t]
		for c in VEG_COLOURS[t]:
			specs.append(t + ":" + c)
		if specs.size() < UNSEEN[n] + 1:
			continue
		specs.shuffle()
		var seen: String = specs[0]
		var unseen: Array = specs.slice(1, 1 + UNSEEN[n])
		var others: Array = veg.filter(func(k): return k != t)
		others.shuffle()
		# What it knows isn't its job is like its vegetable in shape and in (real) colours near the one(s) it
		# missed, so colour is what the robot goes by and the colour it never saw gets left dry. Round 1: two of
		# them; round 2: all three.
		var near: Array = []
		for k in others:
			near.append(_nearest_spec(k, t, unseen))
		near.sort_custom(func(a, b): return _likeness(a, t, unseen) < _likeness(b, t, unseen))
		var nots: Array = near.slice(0, 2 if n == 0 else 3)
		for k in others:
			if nots.size() < 3 and not nots.any(func(sp): return sp.get_slice(":", 0) == k):
				nots.append(k)
		var tests: Array = [seen] + (nots if n < 2 else nots.slice(0, 2))   # 6 plants
		if n == 0:
			tests += [unseen[0], unseen[0]]
		else:
			tests += unseen
		tests.shuffle()
		var garden: Array = [seen] + unseen + nots
		if n == 0:
			garden.append(unseen[0])
		else:   # look-alikes: other vegetables in (real) colours near the ones it missed
			var alike: Array = []
			for k in others:
				var best := ""
				for sp in [k] + VEG_COLOURS[k].map(func(c): return k + ":" + c):
					if best == "" or _colour_gap(sp, unseen) < _colour_gap(best, unseen):
						best = sp
				alike.append(best)
			alike.sort_custom(func(a, b): return _colour_gap(a, unseen) < _colour_gap(b, unseen))
			garden += alike.slice(0, ALIKE[n])
		while garden.size() < SPOTS.size() * 2:
			garden.append(others[randi() % others.size()])
		var r := {"target": t, "apples": [seen, seen, seen], "nots": nots, "tests": tests, "garden": garden}
		if round_ok(r, n):
			return r
	if n >= VARIANTS.size():
		return make_round(VARIANTS.size() - 1, avoid)   # no top round found: a hard one
	return VARIANTS[n]


## Whether set-up `r` plays as round `n` needs, every one of PROBE_TRIES times with the real learner: no plant
## that isn't its job gets watered, it waters at least one of its own, some of its own go dry (UNSEEN[n] or
## more, in two colours), and examples from the garden water them all (round 1: one example does it).
func round_ok(r: Dictionary, n: int) -> bool:
	for attempt in PROBE_TRIES:
		var l := Learner.new()
		l.learn_clues = true
		for sp in r["apples"]:
			l.add(_probe_item(sp, r), true)
		for sp in r["nots"]:
			l.add(_probe_item(sp, r), false)
		var dry: Array = []
		var right := 0
		for sp in r["tests"]:
			var it := _probe_item(sp, r)
			var yes: bool = l.predict(it)["label"]
			if it["apple"] and yes:
				right += 1
			elif it["apple"]:
				dry.append(it)
			elif yes:
				return false
		if right < 1 or dry.size() < UNSEEN[n]:
			return false
		var pool: Array = []
		for sp in r["garden"]:
			pool.append(_probe_item(sp, r))
		var shown := 0
		while not dry.is_empty():
			var best := -1
			var best_fix := 0
			for i in pool.size():
				var trial := Learner.new()
				trial.learn_clues = true
				trial.examples = l.examples.duplicate()
				trial.add(pool[i], pool[i]["apple"])
				var fix := 0
				for d in dry:
					if trial.predict(d)["label"]:
						fix += 1
				if fix > best_fix:
					best_fix = fix
					best = i
			if best < 0:
				return false
			l.add(pool[best], pool[best]["apple"])
			pool.remove_at(best)
			shown += 1
			dry = dry.filter(func(d): return not l.predict(d)["label"])
		if n == 0 and shown != 1:
			return false
	return true


## Whether this round's real plants (made in restart) play right with the robot's real memory: nothing that isn't
## its job gets watered, it waters at least one of its own, at least UNSEEN[variant] go dry, and the garden
## hides vegetables that water the dry ones step by step (round 1: one does them all). A vegetable counts as a
## helper only if it helps whatever its small colour change (HELPER_TRIES cards), since it is made when shaken.
const HELPER_TRIES := 12
func plants_ok() -> bool:
	var dry: Array = []
	var right := 0
	for pl in plants:
		var yes: bool = learner.predict(pl["item"])["label"]
		if pl["item"]["apple"] and yes:
			right += 1
		elif pl["item"]["apple"]:
			dry.append(pl["item"])
		elif yes:
			return false
	if right < 1 or dry.size() < UNSEEN[variant]:
		return false
	var l := Learner.new()
	l.learn_clues = true
	l.examples = learner.examples.duplicate()
	var pool: Array = setup["garden"].duplicate()
	for step_no in 4:
		var found := -1
		for i in pool.size():
			if _helps_always(l, pool[i], dry, variant == 0):
				found = i
				break
		if found < 0:
			return false
		var it := _probe_item(pool[found], setup)
		l.add(it, it["apple"])
		pool.remove_at(found)
		dry = dry.filter(func(d): return not l.predict(d)["label"])
		if dry.is_empty():
			return true
		if variant == 0:
			return false
	return false


## Whether showing `spec` (any of HELPER_TRIES cards of it) waters a dry plant (`all`: every dry plant).
func _helps_always(l: Learner, spec: String, dry: Array, all: bool) -> bool:
	for k in HELPER_TRIES:
		var trial := Learner.new()
		trial.learn_clues = true
		trial.examples = l.examples.duplicate()
		var it := _probe_item(spec, setup)
		trial.add(it, it["apple"])
		var fix := 0
		for d in dry:
			if trial.predict(d)["label"]:
				fix += 1
		if fix == 0 or (all and fix < dry.size()):
			return false
	return true


func _probe_item(spec: String, r: Dictionary) -> Dictionary:
	var kind := spec.get_slice(":", 0)
	var it := Things.make(kind, Color(spec.get_slice(":", 1)) if spec.contains(":") else Color(0, 0, 0, 0))
	it["spec"] = spec
	it["apple"] = kind == r["target"]
	return it


## The colour of vegetable kind `k` (its usual one or a real other one) nearest the colours `unseen`.
static func _nearest_spec(k: String, t: String, unseen: Array) -> String:
	var best := k
	for c in VEG_COLOURS[k]:
		if _colour_gap(k + ":" + c, unseen) < _colour_gap(best, unseen):
			best = k + ":" + c
	return best


## How unlike vegetable `spec` is the round's vegetable `t` missed in `unseen`: its shape clues against t's,
## plus its colour against the nearest unseen colour. Small = a good stand-in that is not t.
static func _likeness(spec: String, t: String, unseen: Array) -> float:
	var a: Array = Things.KINDS[spec.get_slice(":", 0)]["clues"]
	var b: Array = Things.KINDS[t]["clues"]
	var d := 0.0
	for i in a.size():
		d += absf(float(a[i]) - float(b[i]))
	return d + 2.0 * _colour_gap(spec, unseen)


static func spec_colour(spec: String) -> Color:
	return Color(spec.get_slice(":", 1)) if spec.contains(":") else Things.KINDS[spec]["colour"]


## How far a vegetable's colour is from the nearest of `specs`' colours.
static func _colour_gap(spec: String, specs: Array) -> float:
	var a := spec_colour(spec)
	var best := INF
	for sp in specs:
		var b := spec_colour(sp)
		best = minf(best, Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length())
	return best


## make_item's card as Items.look shows it, with no random numbers used (see early_cards in _draw).
func _plain_item(spec: String) -> Dictionary:
	var kind := spec.get_slice(":", 0)
	var it := Things.plain(kind, Color(spec.get_slice(":", 1)) if spec.contains(":") else Color(0, 0, 0, 0))
	it["spec"] = spec
	it["apple"] = kind == target()
	return it


## A card for a vegetable ("kind" or "kind:colour"), keeping its `spec`.
func make_item(spec: String) -> Dictionary:
	var kind := spec.get_slice(":", 0)
	var it := Things.make(kind, Color(spec.get_slice(":", 1)) if spec.contains(":") else Color(0, 0, 0, 0))
	it["spec"] = spec
	it["apple"] = kind == target()   # the shared code's name for "yes": the robot's vegetable
	return it


# ---------------------------------------------------------------- the garden

func spot_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(spots[i]["angle"]) * GARDEN_R


func rest_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(spots[i]["angle"]) * REST_R


func plant_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(plants[i]["angle"]) * BED_R


## Which hiding place is at `p`, or -1.
func spot_at(p: Vector2) -> int:
	for i in spots.size():
		if p.distance_to(spot_pos(i)) <= SPOT_R + 10.0:
			return i
	return -1


func _spot_of(c: Card) -> int:
	for i in spots.size():
		if spots[i]["card"] == c:
			return i
	return -1


## Shake hiding place `i`: it wiggles, and a vegetable pops out if it still hides one and the last one it dropped
## has been taken. `kind` (a spec) picks which hidden one (the help does this); otherwise it's a random one.
func shake(i: int, kind := "") -> void:
	var s: Dictionary = spots[i]
	s["shake"] = SHAKE_SECONDS
	Sfx.play("poke", 0.8)
	var items: Array = s["items"]
	var waiting: Card = s["card"]
	if items.is_empty() or (waiting != null and is_instance_valid(waiting)):
		return
	var at := items.find(kind) if kind != "" else -1
	if at < 0:
		at = randi() % items.size()
	var item := make_item(items[at])
	items.remove_at(at)
	var c := _new_card(item, spot_pos(i))
	c.state = "loose"
	c.scale = Vector2.ONE * 0.2
	c.target_pos = rest_pos(i)
	c.target_rot = facing(rest_pos(i))
	c.follow = 7.0
	c.squish(1.2)
	s["card"] = c
	Sfx.play("pop")


func dry_plants() -> Array[int]:
	var out: Array[int] = []
	for i in plants.size():
		if plants[i]["state"] == "dry":
			out.append(i)
	return out


## Whether showing the robot one `kind` (a spec) would make it know a dry plant. For a vegetable already out,
## helps_item() asks about that very card (its own small colour change).
func helps(kind: String) -> bool:
	return helps_item(Things.plain(kind.get_slice(":", 0), Color(kind.get_slice(":", 1)) if kind.contains(":") else Color(0, 0, 0, 0)).merged({"spec": kind, "apple": kind.get_slice(":", 0) == target()}, true))


func helps_item(it: Dictionary) -> bool:
	var dry := dry_plants()
	if dry.is_empty():
		return false
	var l := Learner.new()
	l.learn_clues = learner.learn_clues
	l.examples = learner.examples.duplicate()
	l.add(it, it["apple"])
	for i in dry:
		if l.predict(plants[i]["item"])["label"]:
			return true
	return false


func _spot_helps(i: int) -> String:
	for k in spots[i]["items"]:
		if helps(k):
			return k
	return ""


## A vegetable shown to the robot: it remembers it as its vegetable or not (the truth: kids can't get it wrong
## here, they choose what to show).
func _learn(c: Card) -> void:
	var apple: bool = c.item["apple"]
	learner.add(c.item, apple)
	c.queue_free()
	taught += 1
	goal_reached()   # a vegetable shown to the robot: the tutorial hand waits again
	while learner.count(apple) > MEMORY_MAX:   # forget the oldest on that side
		for j in learner.examples.size():
			if learner.examples[j]["label"] == apple:
				learner.examples.remove_at(j)
				break
	robot.set_mood("happy", 0.6)
	robot.look_at_pos = robot.position + robot.memory_pos(learner.examples.size() - 1)
	_recheck()


# ---------------------------------------------------------------- watering

func _look_at_plant(i: int) -> void:
	current = i
	prediction = learner.predict(plants[i]["item"])
	robot.highlight = prediction["index"]
	robot.face_toward(plant_pos(i))
	robot.look_at_pos = plant_pos(i)
	robot.set_mood("think", LOOK_SECONDS)
	step = "look"
	step_time = 0.0


func _process_water(delta: float) -> void:
	if phase == Phase.FIND:
		_process_find(delta)
	if step == "":
		return
	step_time += delta
	match step:
		"look":
			if step_time > LOOK_SECONDS:
				robot.highlight = -1
				if prediction["label"]:
					step = "pour"
					step_time = 0.0
				else:
					var pl: Dictionary = plants[current]
					pl["state"] = "dry" if pl["item"]["apple"] else "passed"
					pl["t"] = 0.0
					_next_plant()
		"pour":
			if step_time > POUR_SECONDS:
				var pl: Dictionary = plants[current]
				var was_dry: bool = pl["state"] == "dry"
				pl["state"] = "watered"
				pl["t"] = 0.0
				if pl["item"]["apple"]:
					results.append("fixed" if was_dry else "right")
					robot.set_mood("happy", 0.7)
				_next_plant()


## The next plant to look at: the first round goes round every plant once; after that, the dry plants the robot
## has learned to know. When none are left to look at: the hunt, or done.
func _next_plant() -> void:
	step = ""
	current = -1
	if phase == Phase.WATER:
		plant_i += 1
		if plant_i < plants.size():
			_look_at_plant(plant_i)
			return
	if not queue.is_empty():
		var i: int = queue.pop_front()
		current = i
		prediction = learner.predict(plants[i]["item"])
		robot.highlight = prediction["index"]
		robot.face_toward(plant_pos(i))
		robot.look_at_pos = plant_pos(i)
		step = "pour" if prediction["label"] else ""
		step_time = 0.0
		if step == "":
			_next_plant()
		return
	if dry_plants().is_empty():
		_finish()
	elif phase != Phase.FIND:
		_start_find()


## Some plants are dry: the hunt for the missing example starts.
func _start_find() -> void:
	phase = Phase.FIND
	robot.set_mood("oops", 1.2)
	robot.want_each = learner.count(true) + 1   # an empty spot in its memory on its vegetable's side
	robot.want_pulse = [true, false]
	find_time = 0.0
	hint_time = 0.0
	help_time = 0.0
	goal_reached()   # kids' turn starts now: the tutorial hand gives them its full wait first
	_stock_garden()


## Make sure the garden still hides something that would help (kids may have used it all up, or taught other
## things that changed what the robot needs).
func _stock_garden() -> void:
	var dry := dry_plants()
	if dry.is_empty():
		return
	for i in spots.size():
		if _spot_helps(i) != "":
			return
		var c: Card = spots[i]["card"]
		if c != null and is_instance_valid(c) and helps_item(c.item):
			return
	spots[randi() % spots.size()]["items"].append(plants[dry[0]]["item"]["spec"])


func _process_find(delta: float) -> void:
	find_time += delta
	hint_time += delta
	help_time += delta
	if find_time > HINT_AFTER and hint_time > HINT_EVERY:
		hint_time = 0.0
		for i in spots.size():
			var c: Card = spots[i]["card"]
			if c != null and is_instance_valid(c) and c.state == "loose" and helps_item(c.item):
				c.wobble = 0.6   # a useful one is already out: it wiggles
			elif _spot_helps(i) != "":
				spots[i]["rustle"] = 0.6
	if find_time > HELP_AFTER and help_time > HELP_EVERY:
		help_time = 0.0
		_stock_garden()
		for i in spots.size():
			var c: Card = spots[i]["card"]
			if c != null and is_instance_valid(c):
				continue
			var k := _spot_helps(i)
			if k != "":
				shake(i, k)
				return


## Something new was shown: the robot waters every dry plant it now knows.
func _recheck() -> void:
	if phase != Phase.FIND:
		return
	for i in dry_plants():
		if learner.predict(plants[i]["item"])["label"] and not i in queue:
			queue.append(i)
	if not queue.is_empty():
		robot.want_pulse = [false, false]
		robot.want_each = Robot.SLOTS_EACH
		if step == "":
			_next_plant()


func _finish() -> void:
	phase = Phase.DONE
	phase_time = 0.0
	step = ""
	robot.highlight = -1
	robot.want_pulse = [false, false]
	robot.want_each = Robot.SLOTS_EACH
	robot.set_mood("dance", 3.0)
	robot.celebrate = true
	talk_lesson(_talk_key(), _talk_thought())


# ---------------------------------------------------------------- drawing

## The still scenery, drawn once per look (BeltLevel.scenery): the table and rim, the ring of grass with its tufts
## and flowers or leaves, the stepping stones, the patio, the raised beds and the robot's job signs.
func _paint_scenery() -> void:
	cv.draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	# The table's wooden rim, as in the belt levels.
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	# A soft ring of grass where the garden grows.
	var lk: Dictionary = LOOKS[look]
	cv.draw_arc(CENTRE, GARDEN_R, 0, TAU, 128, lk["grass"], 150.0)
	# A soft, bumpy lawn edge on the inside, like grass coloured in by hand.
	for i in 40:
		var a := i * TAU / 40.0
		cv.draw_circle(CENTRE + Vector2.from_angle(a) * (GARDEN_R - 76.0), 22.0 + 4.0 * sin(i * 2.3), lk["grass"])
	# Tufts of grass, scattered (the same places every time), and the season's little things on the grass:
	# small flowers in spring, fallen leaves in autumn. All still.
	for i in 56:
		var a := i * TAU / 56.0 + 0.05 * sin(i * 7.1)
		var r := GARDEN_R + 58.0 * sin(i * 3.7)
		var p := CENTRE + Vector2.from_angle(a) * r
		var up := (CENTRE - p).normalized()
		if i % 4 == 1:
			if lk["dots"].is_empty():
				for k in 5:
					cv.draw_circle(p + Vector2.from_angle(k * TAU / 5.0) * 4.5, 3.5, lk["petal"])
				cv.draw_circle(p, 2.5, lk["heart"])
			else:
				Items._ellipse(cv, p, 8, 4, lk["heart"] if i % 8 == 1 else lk["crown_dark"], a + i)
			continue
		for k in [-1.0, 0.0, 1.0]:
			cv.draw_line(p, p + (up * (14.0 - absf(k) * 3.0)).rotated(k * 0.45), lk["tuft"], 3.0)
	cv.draw_arc(CENTRE, TABLE_R - 24.0, 0, TAU, 160, Color(THEME, 0.55), 4.0)   # world 4's leaf green, inside the rim
	_draw_paths()
	_draw_patio()
	_draw_beds()
	# (The job signs were drawn after the hiding places and plants; they sit well inside the beds, nothing of those
	# reaches them, so they can lie in the scenery.)
	_draw_job_sign()


## The beds and paths follow `ring` (3 or 4 players) and the job signs show the round's vegetable, both set when a
## round starts (restart(), which also counts round_id up), so the scenery is drawn again once a round.
func _scenery_key() -> Array:
	return super() + [round_id]


## What moves, every frame, over the scenery: the hiding places (shaking, rustling), the plants (watered or
## drying), the ripples, the "show it to me" ring, the robot's dashed thought line, the water and the done dots.
var _early_round := -1   # the round whose hidden vegetables' card pictures were queued (see early_cards)


func _draw() -> void:
	if _early_round != round_id:
		# Every vegetable hidden this round, as a card, made as the round starts: each one shaken out was made then,
		# during play (a missed frame on the table, 29 Dec 2026).
		_early_round = round_id
		var cards := []
		var seen := {}
		for sp in spots:
			for spec in sp["items"]:
				if not seen.has(spec):
					seen[spec] = true
					var c := Card.new()
					c.item = _plain_item(spec)
					cards.append(c)
		early_cards(cards)
	make_early_pics()
	for i in spots.size():
		_draw_spot(i)
	for i in plants.size():
		_draw_plant(i)
	if _warmed_round != round_id:
		_warm_next()
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)
	# "Show it to me": a ring of dots turns slowly round the robot while a vegetable is held.
	if _any_held():
		var over := false
		for t in touches.values():
			if t["card"] != null and basket_at(t["pos"]) == 0:
				over = true
		# One picture a frame (Stamp), turned as a whole.
		stamp("garden show %s" % over, Vector2.ONE * (SHOW_R + 6.0), _paint_show_ring.bind(over), CENTRE, time * 0.6)
	# While the robot looks at a plant, show which remembered example it reminds it of.
	if step == "look" and current >= 0 and prediction.get("index", -1) >= 0 and prediction["index"] < learner.examples.size():
		_dashes(plant_pos(current), CENTRE + robot.memory_pos(prediction["index"]), Color("eeb050"), 5.0)
	if step == "pour" and current >= 0:
		_draw_water(plant_pos(current), step_time / POUR_SECONDS)
	# Done, without words (Pok Pok): the results pop in and the robot's memory pictures parade around it.
	if phase == Phase.DONE:
		_draw_result_dots(results, phase_time)


## The "show it to me" ring of dots round the robot, centred on (0, 0) (a stamp).
func _paint_show_ring(over: bool) -> void:
	for i in 18:
		var a := i * TAU / 18.0
		cv.draw_circle(Vector2.from_angle(a) * SHOW_R, 5.0 if over else 4.0, Color("6fa866", 0.8 if over else 0.5))


## BeltLevel._dashed_line's dashes (the same places, sliding the same way), as one draw command instead of one per dash.
func _dashes(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	var dist := a.distance_to(b)
	var dir := (b - a) / maxf(dist, 0.001)
	var d := fmod(time * 60.0, 24.0)
	var pts := PackedVector2Array()
	while d < dist:
		pts.append(a + dir * d)
		pts.append(a + dir * minf(d + 12.0, dist))
		d += 24.0
	if not pts.is_empty():
		cv.draw_multiline(pts, col, width)


## The robot's little patio: pale flagstones round it, light enough that Drizzle (leaf green) and its memory
## slots stand out. Fixed shapes, nothing random.
func _draw_patio() -> void:
	Items._ellipse(cv, CENTRE + Vector2(0, 6), PATIO_R + 4.0, PATIO_R + 4.0, Color(0.35, 0.3, 0.2, 0.05))
	cv.draw_circle(CENTRE, PATIO_R, Color("ece3d4"))
	for ring in [[PATIO_R - 26.0, 14, 0.0], [PATIO_R - 72.0, 10, 0.3]]:
		var rr: float = ring[0]
		var n: int = ring[1]
		for i in n:
			var a: float = ring[2] + i * TAU / n
			var span: float = TAU / n * 0.42
			var pts := PackedVector2Array()
			for k in 7:
				var u := -span + 2.0 * span * k / 6.0
				pts.append(CENTRE + Vector2.from_angle(a + u) * (rr + 19.0 + 2.0 * sin(i * 1.7 + k)))
			for k in 7:
				var u := span - 2.0 * span * k / 6.0
				pts.append(CENTRE + Vector2.from_angle(a + u) * (rr - 19.0 + 2.0 * sin(i * 2.3 + k)))
			Things._soft_poly(cv, pts, 7.0, Color("f3ece0") if (i + int(rr)) % 3 else Color("e6dccb"))
	cv.draw_arc(CENTRE, PATIO_R, 0, TAU, 96, Color("dccfba"), 4.0)


## The two raised beds the plants grow in, left and right of the robot: dark soil in a wooden frame with a
## leaf-green top edge, and a soft shadow on the yard.
func _draw_beds() -> void:
	for mid: float in (RING_PLANTS if ring else [0.0, PI]):
		var span: float = RING_BED_SPAN if ring else BED_SPAN
		var a0: float = mid - span
		var a1: float = mid + span
		cv.draw_arc(CENTRE + Vector2(0, 8), BED_R, a0 - 0.03, a1 + 0.03, 48, Color(0.35, 0.3, 0.2, 0.08), BED_W + 30.0)
		cv.draw_arc(CENTRE, BED_R, a0, a1, 48, Color("c9a27a"), BED_W + 26.0)              # the wooden frame
		cv.draw_arc(CENTRE, BED_R, a0 + 0.035, a1 - 0.035, 48, Color("8f6a4c"), BED_W)   # soil
		for i in 9:   # a few lighter crumbs in the soil, always in the same places
			var a := a0 + 0.12 + (a1 - a0 - 0.24) * i / 8.0
			var rr := BED_R + 34.0 * sin(i * 2.9)
			Items._ellipse(cv, CENTRE + Vector2.from_angle(a) * rr, 6.0, 3.0, Color("a5805e"), a + i)
		for rr in [BED_R - BED_W / 2.0 - 7.0, BED_R + BED_W / 2.0 + 7.0]:   # plank lines and the green top edge
			cv.draw_arc(CENTRE, rr, a0, a1, 48, Color("b38b64"), 2.0)
		cv.draw_arc(CENTRE, BED_R + BED_W / 2.0 + 13.0, a0, a1, 48, THEME, 4.0)
		cv.draw_arc(CENTRE, BED_R - BED_W / 2.0 - 13.0, a0, a1, 48, THEME, 4.0)
		for a in [a0, a1]:   # the frame's ends
			cv.draw_line(CENTRE + Vector2.from_angle(a) * (BED_R - BED_W / 2.0 - 13.0),
				CENTRE + Vector2.from_angle(a) * (BED_R + BED_W / 2.0 + 13.0), Color("b38b64"), 3.0)


## Stepping stones from the patio out to the trees at the top and bottom (3 or 4 players: to every hiding place).
func _draw_paths() -> void:
	var outs: Array = []
	if ring:
		for sp in RING_SPOTS:
			outs.append(sp["angle"])
	else:
		outs = [-PI / 2.0, PI / 2.0]
	for out: float in outs:
		var dir := Vector2.from_angle(out)
		for i in 5:
			var side := dir.orthogonal() if ring else Vector2.RIGHT   # 1 or 2 players: the stones as they always were
			var p := CENTRE + dir * (PATIO_R + 30.0 + i * 40.0) + side * 10.0 * sin(i * 1.9)
			var w := 24.0 - i * 1.5
			Items._ellipse(cv, p + Vector2(0, 4), w, w * 0.66, Color(0.35, 0.3, 0.2, 0.08), 0.3 * sin(i * 2.1))
			Items._ellipse(cv, p, w, w * 0.66, Color("e6dccb"), 0.3 * sin(i * 2.1))
			Items._ellipse(cv, p + Vector2(-4, -3), w * 0.5, w * 0.28, Color("f1e9dc"), 0.3 * sin(i * 2.1))


## A plant in its bed: a soil mound, two leaves, and the vegetable. Watered: darker wet soil and a little lift.
## Dry: it droops and fades a little, with pale leaves (gently, over WILT_SECONDS). Upright for the nearest edge.
## Two stamps, its bed and its vegetable. While it wilts or soaks up water (a second or so), its old look stays under
## and the new one fades in over it, the vegetable tilting or growing as before: the same colours on the way as
## drawing it shape by shape (the leaves' small move is a soft fade).
func _draw_plant(i: int) -> void:
	var pl: Dictionary = plants[i]
	var p := plant_pos(i)
	var k := clampf(pl["t"] / WILT_SECONDS, 0.0, 1.0)
	var dry: float = k if pl["state"] == "dry" else 0.0
	var wet: float = clampf(pl["t"] / 0.6, 0.0, 1.0) if pl["state"] == "watered" else 0.0
	var code := 1 if pl["state"] == "dry" else (2 if pl["state"] == "watered" else 0)   # its look: plain, dry, wet
	var into := 1.0 if code == 0 else maxf(dry, wet)   # how far into that look it is
	var grow := 1.0 + 0.08 * wet
	var rot := facing(p) + 0.32 * dry
	var at := p + (Vector2(0, -8 + 10 * dry) * grow).rotated(rot)
	var looks := []   # [stamps, alpha]
	if into < 1.0:
		looks.append([_plant_set(i, pl, 0), 1.0])
	if into > 0.0:
		looks.append([_plant_set(i, pl, code), into])
	for l in looks:
		Stamp.draw(cv, l[0][0], l[0][1], l[0][2], p, facing(p), Color(1, 1, 1, l[1]))
	for l in looks:
		Stamp.draw(cv, l[0][3], l[0][4], l[0][5], at, rot, Color(1, 1, 1, l[1]), Vector2.ONE * grow)
	if wet > 0.0 and pl["t"] < 2.0:   # a few drops shine on a plant just watered
		for d in [Vector2(-22, -30), Vector2(18, -36), Vector2(30, -8)]:
			cv.draw_circle(p + d.rotated(facing(p)), 4.0, Color("9cc9e8", 1.0 - pl["t"] / 2.0))


## A plant may later turn dry or wet: its stamps for those looks are made early, off the table, one plant a frame
## while the round starts, so they are ready when it fades into them (a new stamp's first frames are drawn without
## the fade, and making one is a slow moment better spent while nothing moves). Only the robot's vegetable can go dry.
func _warm_next() -> void:
	for i in plants.size():
		var codes := [1, 2] if plants[i]["item"]["apple"] else [2]
		var c: Array = _plant_draws.get(i * 3 + codes[0], [])
		if c.size() < 3 or not is_same(c[0], plants[i]["item"]):
			for code in codes:
				var st := _plant_set(i, plants[i], code)
				_plant_draws[i * 3 + code].append(true)
				Stamp.draw(cv, st[0], st[1], st[2], Vector2(-4000, -4000))
				Stamp.draw(cv, st[3], st[4], st[5], Vector2(-4000, -4000))
			return
	_warmed_round = round_id


## Plant `i`'s two stamps in look `code` (0 plain, 1 dry, 2 wet), worked out once per plant and look (building them
## every frame cost more script time than showing them): [bed key, half, painter, vegetable key, half, painter]. Wet,
## the vegetable is its plain stamp, shown a touch bigger.
func _plant_set(i: int, pl: Dictionary, code: int) -> Array:
	var c: Array = _plant_draws.get(i * 3 + code, [])
	if not c.is_empty() and is_same(c[0], pl["item"]):   # (a new round has new plant items)
		return c[1]
	var dry := 1.0 if code == 1 else 0.0
	var wet := 1.0 if code == 2 else 0.0
	var it: Dictionary = Items.look(pl["item"]).duplicate()   # plain (see Items.look): one picture per vegetable kind
	it["colour"] = (it["colour"] as Color).lerp(Color("c9bfb4"), 0.35 * dry)
	var r := PLANT_R * 0.92
	var out := ["garden plant %d %d" % [dry, wet], Vector2(60, 50), _stamp_paint.bind(_paint_plant_bed.bind(dry, wet)),
		"garden veg %s %.2f" % [it, r], Vector2.ONE * r * float(it.get("size", 1.0)) * 1.8,
		func(ci: CanvasItem): Things.draw(ci, it, Vector2.ZERO, r)]
	_plant_draws[i * 3 + code] = [pl["item"], out]
	return out


## A settled plant's bed (a stamp, centred on the plant): the soil mound, its puddle shine or cracks, two leaves.
func _paint_plant_bed(dry: float, wet: float) -> void:
	Items._ellipse(cv, Vector2(0, 30), 56, 18, Color("b98a62").lerp(Color("8a6446"), wet).lerp(Color("d6b48e"), dry))
	Items._ellipse(cv, Vector2(0, 26), 46, 12, Color("c99a70").lerp(Color("9c7252"), wet).lerp(Color("e2c49e"), dry))
	if wet > 0.0:
		Items._ellipse(cv, Vector2(14, 30), 16, 5, Color("9cc9e8", 0.7 * wet))
	if dry > 0.0:
		var crack := Color("a98060", dry)
		cv.draw_polyline(PackedVector2Array([Vector2(-30, 28), Vector2(-20, 32), Vector2(-14, 27), Vector2(-4, 34)]), crack, 2.0)
		cv.draw_polyline(PackedVector2Array([Vector2(10, 33), Vector2(18, 28), Vector2(28, 32), Vector2(34, 27)]), crack, 2.0)
	var leaf := Color("8fc07a").lerp(Color("d9cc8a"), dry)
	Items._ellipse(cv, Vector2(-26, 8 + 6 * dry), 20, 9, leaf, -0.5 - 0.5 * dry)
	Items._ellipse(cv, Vector2(26, 8 + 6 * dry), 20, 9, leaf, 0.5 + 0.5 * dry)


## Water from the robot to a plant: a soft arc of drops that slides along once (calm, no flicker).
func _draw_water(to: Vector2, k: float) -> void:
	var from := CENTRE + (to - CENTRE).normalized() * (Robot.BODY_R + 8.0)
	var mid := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * 40.0
	for j in 6:
		var u := clampf(k * 1.4 - j * 0.08, 0.0, 1.0)
		if u <= 0.0 or u >= 1.0:
			continue
		var q := from.lerp(mid, u).lerp(mid.lerp(to, u), u)
		cv.draw_circle(q, 6.0 - j * 0.5, Color("9cc9e8", 0.9))


## The robot's job, on a little sign above and below it: its vegetable in the colour it has seen, and a drop.
func _draw_job_sign() -> void:
	var seen: String = setup.get("apples", VARIANTS[0]["apples"])[0]
	var col: Color = spec_colour(seen)
	for side in [-1.0, 1.0]:
		var p := CENTRE + Vector2(0, side * 134.0)
		cv.draw_circle(p, 28.0, Color("fffaf2"))
		cv.draw_arc(p, 28.0, 0, TAU, 32, Color("9cc9e8"), 4.0)
		Things.draw(cv, Things.plain(target(), col), p + Vector2(-4, 2), 15.0)
		cv.draw_circle(p + Vector2(14, -10), 6.0, Color("9cc9e8"))
		cv.draw_colored_polygon(PackedVector2Array([p + Vector2(9, -12), p + Vector2(19, -12), p + Vector2(14, -22)]), Color("9cc9e8"))


## A tree, bush or crate, upright for the player at the nearest edge. It wiggles when shaken, rustles as a hint,
## and drops a few leaves (or bounces its lid) when shaken.
func _draw_spot(i: int) -> void:
	var s: Dictionary = spots[i]
	var p := spot_pos(i)
	var shake_k: float = s["shake"] / SHAKE_SECONDS
	var rustle: float = s["rustle"]
	var rot := facing(p) + sin(float(s["shake"]) * 40.0) * 0.14 * shake_k + sin(rustle * 28.0) * 0.06 * rustle
	var size := Vector2.ONE * (1.0 + 0.05 * sin(shake_k * PI))
	var lk: Dictionary = LOOKS[look]
	# One picture a frame (Stamp) that wiggles as a whole; a crate's lid is a second one, so it can bounce. (Their keys
	# and painters are kept per type and look, not built every frame.)
	var ck := "%s %d" % [s["type"], look]
	if not _spot_draws.has(ck):
		_spot_draws[ck] = ["garden spot " + ck, _stamp_paint.bind(_paint_spot.bind(s["type"]))]
	Stamp.draw(cv, _spot_draws[ck][0], Vector2(66, 66), _spot_draws[ck][1], p, rot, Color.WHITE, size)
	if s["type"] == "crate":
		if not _lid_paint.is_valid():
			_lid_paint = _stamp_paint.bind(_paint_crate_lid)
		var lid := -sin(shake_k * PI) * 14.0   # the lid bounces up while shaken
		Stamp.draw(cv, "garden crate lid", Vector2(56, 11), _lid_paint, p + (Vector2(0, -35 + lid) * size).rotated(rot), rot,
			Color.WHITE, size)
	if shake_k > 0.0 and s["type"] != "crate":
		# A few leaves fall out towards the player.
		cv.draw_set_transform(p, rot, size)
		for j in 3:
			var k := 1.0 - shake_k
			var leaf := Vector2(-28 + 28 * j + sin(k * 9.0 + j) * 8.0, 10 + k * 60.0)
			Items._ellipse(cv, leaf, 9, 4, Color(lk["crown"], 1.0 - k), k * 4.0 + j)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A tree, bush or crate (without the crate's lid), centred on (0, 0): a stamp.
func _paint_spot(type: String) -> void:
	var lk: Dictionary = LOOKS[look]
	var shadow := Color(0.35, 0.3, 0.2, 0.12)   # a soft shadow on the grass, towards the player, so it stands there
	match type:
		"tree":
			Items._ellipse(cv, Vector2(4, 54), 46, 12, shadow)
			cv.draw_colored_polygon(PackedVector2Array([Vector2(-9, 10), Vector2(9, 10), Vector2(13, 56), Vector2(-13, 56)]),
				Color("a9795a"))
			cv.draw_line(Vector2(4, 16), Vector2(6, 52), Color("946648"), 3.0)   # a darker side to the trunk
			cv.draw_circle(Vector2(-30, 6), 34, lk["crown_dark"])
			cv.draw_circle(Vector2(30, 6), 34, lk["crown_dark"])
			cv.draw_circle(Vector2(0, -10), 48, lk["crown"])
			cv.draw_circle(Vector2(-24, -30), 24, lk["crown"])
			cv.draw_circle(Vector2(24, -28), 22, lk["crown"])
			cv.draw_circle(Vector2(-16, -26), 16, lk["crown_light"])
			cv.draw_circle(Vector2(10, -42), 9, lk["crown_light"])
			for d in lk["dots"]:
				Items._ellipse(cv, d, 8, 4, lk["heart"], d.x * 0.05)
		"bush":
			Items._ellipse(cv, Vector2(0, 40), 58, 11, shadow)
			cv.draw_circle(Vector2(-34, 10), 30, lk["crown_dark"])
			cv.draw_circle(Vector2(34, 10), 30, lk["crown_dark"])
			cv.draw_circle(Vector2(0, 14), 32, lk["crown_dark"])
			cv.draw_circle(Vector2(0, -4), 40, lk["crown"])
			cv.draw_circle(Vector2(-14, -16), 14, lk["crown_light"])
			for f in [Vector2(-30, 2), Vector2(14, -20), Vector2(30, 18), Vector2(-8, 16)]:
				for k in 5:   # a little five-petal flower
					cv.draw_circle(f + Vector2.from_angle(k * TAU / 5.0) * 4.5, 4.0, lk["petal"])
				cv.draw_circle(f, 3.0, lk["heart"])
		"crate":
			Items._ellipse(cv, Vector2(0, 46), 58, 10, shadow)
			cv.draw_rect(Rect2(-48, -30, 96, 72), Color("b98352"))   # dark gaps between the slats
			for y in [-28.0, -4.0, 20.0]:   # three slats across the front
				cv.draw_rect(Rect2(-48, y, 96, 20), Color("d9a066"))
				cv.draw_line(Vector2(-40, y + 4), Vector2(40, y + 4), Color("e4b47e"), 2.0)   # the light top edge
			for x in [-48.0, 38.0]:   # corner posts
				cv.draw_rect(Rect2(x, -30, 10, 72), Color("c98f58"))
			cv.draw_line(Vector2(-9, -19), Vector2(9, -19), Color("8f6440"), 10.0)   # hand hole, with round ends
			cv.draw_circle(Vector2(-9, -19), 5, Color("8f6440"))
			cv.draw_circle(Vector2(9, -19), 5, Color("8f6440"))


## A crate's lid, centred on (0, 0): a stamp.
func _paint_crate_lid() -> void:
	cv.draw_rect(Rect2(-54, -9, 108, 18), Color("c98f58"))
	cv.draw_line(Vector2(-50, -5), Vector2(50, -5), Color("d9a066"), 3.0)
