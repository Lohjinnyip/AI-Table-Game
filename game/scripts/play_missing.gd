extends "res://scripts/level_garden.gd"
## World 4, "Robot gardener", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: "make all 14 world like
## sandbox but with tasks that is like up for the user to figureout with a little guide"; the robot's tasks are a
## picture in its thought bubble, and a done task makes the world grow).
##
## No rounds and nothing to finish. The garden is open from the start and never closes:
##   Play:   tap a tree, bush or crate and a vegetable pops out. Carry vegetables about: plant one in an empty spot of
##           a bed (it grows there), show one to the robot (drop it on it), or leave it anywhere. A watering can stands
##           by every seat: hold it over a plant and it pours. Tap a plant and it sways.
##   AI:     the robot waters its vegetable (the job sign under it) by itself, plant by plant, going by what it has
##           seen (its memory ring). It has only ever seen one look of it, so a look it never saw (another colour,
##           a tiny or a big one, a long or a round one) isn't its vegetable to it: that plant stays dry and droops.
##           Kids fix it by showing it one (a vegetable dropped on it), or by watering that plant themselves while it
##           watches; then it waters all of that look by itself. Wrong the other way (a look-alike it waters), a kid
##           shows it that one, and it learns that too.
##   Wish:   the robot's thought cloud shows the drooping look it doesn't know yet, and dots. Each time the robot itself
##           waters a plant of that look, a dot fills. Full: a dance, its lesson line, a star, and the garden grows.
##   Grows:  a new season look every time; a sprinkler and a new bed, then a flower patch, then a scarecrow and another
##           bed. Each wish a new vegetable, and what's missing changes: a colour, a size, a shape.
## Never stuck: the wish's plants stay in the beds, the trees keep dropping vegetables (one that would help comes after
## a few tries, and a tree shakes one out by itself after a while), watering teaches too, and a robot that forgets
## (it keeps 6 of each side) can be shown again.

const TALK_KEY := "play_missing"
const TYPES: Array[String] = ["colour", "size", "shape"]
const TINY := 0.58
const BIG := 1.32
const PROBE_TRIES_PLAY := 12
const WISH_DOTS := [3, 3, 4]        # dots per wish as the garden grows (then the last)
const CHEER_SECONDS := 2.6
const HINT_AFTER_PLAY := 20.0       # after the first teach, the hand hints only after this long with no progress
const START_AFTER := 1.2            # the robot starts its first round of watering
const REST_SECONDS := 0.35          # between two plants
const THIRST_MIN := 14.0            # a watered plant needs water again after this long ...
const THIRST_MAX := 22.0
const PASS_AGAIN := 45.0            # the robot looks again at a plant it passed by after this long
const GROW_SECONDS := 0.5           # a new plant pops up
const POP_GAP := 0.45               # one vegetable a tap at most this often, per hiding place
const PITY := 3                     # after this many pops that don't help, the next one does
const RUSTLE_AFTER := 6.0           # a plant is dry: after this long, useful things wiggle ...
const RUSTLE_EVERY := 3.5
const HELP_AFTER_BASE := 25.0       # ... and after this long (more as the garden grows), a tree shakes one out
const PLOT_R := 58.0
const PLOT0 := 100                  # basket_at's answer for an empty plot: PLOT0 + its index
const CAN_R := 205.0
const CAN_REACH := 74.0
const CAN_HOLD := 0.45              # seconds over a plant before it counts as watered
const PLACE_R := 418.0              # the new beds and the toys, on the lawn
const SPRINKLE_SECONDS := 3.2
const SPRINKLE_R := 220.0
const BLOOM_SECONDS := 30.0
const BIRD_SECONDS := 4.6
const FLOWER_COLS := [Color("f28b9b"), Color("f7d46b"), Color("b49ae0"), Color("f6a26b"), Color("8fbfe0")]
const TOYS: Array[String] = ["sprinkler", "flowers", "scarecrow"]
## The lawn places: [new bed (wish 1), new bed (wish 3), sprinkler, flowers, scarecrow].
const PLACES_12 := [0.0, PI, PI / 6.0, PI * 5.0 / 6.0, -PI / 6.0]
const PLACES_34 := [PI / 6.0, PI * 7.0 / 6.0, PI / 2.0, -PI / 2.0, PI * 5.0 / 6.0]

var wish := {}                 # {target, type, seen, missing, nots, decoys, total, look_id}
var grow := 0
var dots := 0
var play := "play"             # "play", or "cheer" while a wish comes true
var cloud_pop := -1.0
var plots: Array[Dictionary] = []   # {pos, scale}
var extra_beds: Array[float] = []   # lawn bed angles
var cards: Array[Card] = []         # vegetables out on the table
var cans: Array[Card] = []
var toys := {}                 # name -> {pos, rot, in}
var mem_ver := 0               # goes up whenever the robot's memory changes
var rest_t := 0.0
var look_angle := PI / 2.0
var pity := 0
var help_t := 0.0
var rustle_t := 0.0
var planted := 0
var kid_waters := 0
var first_dry := false
var oops_said := false
var goal_said := false
var types_order: Array[String] = []
var used_targets: Array[String] = []
var gone_plants: Array = []    # [pos, bed key, veg key, rot, scale, t]
var sparkles: Array = []       # [pos, t]
var spr_t := 0.0
var spr_angle := 0.0
var spr_done := {}
var buds: Array = []           # {open, want, col, t, poke}
var bud_col := 0
var bf_t := -1.0
var sc_sway := 0.0
var birds: Array = [-1.0, -1.0]   # flight time of each, or -1 resting
var _pics := {}                # stamp key -> [half, paint(ci)]
var _knows_ver := -1
var _knows := false


# ---------------------------------------------------------------- pieces of its own

## The robot's memory with shape looks: a long radish or a round carrot is "long" / "round" to it.
class GardenLearner extends Learner:
	static func feat(item: Dictionary) -> PackedFloat32Array:
		var f := Items.features(item)
		match item.get("shape", ""):
			"long":
				f[4] = 1.0
				f[6] = 0.1
			"round":
				f[4] = 0.0
				f[6] = 1.0
		return f

	func add(item: Dictionary, label: bool, seat := -1) -> void:
		var e := {"item": item, "label": label, "features": feat(item)}
		if seat >= 0:
			e["seat"] = seat
		examples.append(e)

	func predict(item: Dictionary) -> Dictionary:
		var f := feat(item)
		var w := clue_weights()
		var best := -1
		var best_d := INF
		for i in examples.size():
			var d := distance(f, examples[i]["features"], w)
			if d < best_d:
				best_d = d
				best = i
		if best < 0:
			return {"label": true, "index": -1, "distance": INF}
		return {"label": examples[best]["label"], "index": best, "distance": best_d}


## The garden's pictures (all drawn centred on (0, 0) unless given a place).
class VegArt:
	## Kind -> [the shape look it can come in, the angle of its long side as drawn].
	const SHAPES := {"carrot": ["round", 2.33], "corn": ["round", PI / 2.0], "eggplant": ["round", 0.97],
		"pumpkin": ["long", PI / 2.0], "radish": ["long", PI / 2.0], "pepper": ["long", PI / 2.0],
		"potato": ["long", -0.25], "onion": ["long", PI / 2.0], "cabbage": ["long", PI / 2.0]}

	## A vegetable in its look: colour and size as Things draws it, and a long or round one stretched along its
	## long side. (Inside a stamp's painter the transform is the painter's own, so stretching there is safe.)
	static func paint(ci: CanvasItem, item: Dictionary, at: Vector2, r: float, base := Transform2D.IDENTITY) -> void:
		var sh: String = item.get("shape", "")
		if sh == "" or not SHAPES.has(item["kind"]):
			if base == Transform2D.IDENTITY:
				Things.draw(ci, item, at, r)
				return
			Stamp.paint_transform(ci, base)
			Things.draw(ci, item, at, r)
			Stamp.paint_transform(ci, Transform2D.IDENTITY)
			return
		var axis: float = SHAPES[item["kind"]][1]
		var st := Vector2(1.42, 0.72) if sh == "long" else Vector2(0.6, 1.22)
		var xf := base * Transform2D(0.0, at) * Transform2D(axis, Vector2.ZERO) * Transform2D(0.0, st, 0.0, Vector2.ZERO) \
			* Transform2D(-axis, Vector2.ZERO)
		Stamp.paint_transform(ci, xf)   # (inside the wish cloud: on top of its scale)
		Things.draw(ci, item, Vector2.ZERO, r * (0.8 if sh == "long" else 1.0))
		Stamp.paint_transform(ci, Transform2D.IDENTITY)

	## A watering can, spout up (away from the kid holding it).
	static func paint_can(ci: CanvasItem) -> void:
		var body := Color("8fbfe0")
		var dark := Color("6fa3cc")
		Items._ellipse(ci, Vector2(0, 30), 30, 9, Color(0, 0, 0, 0.1))
		ci.draw_line(Vector2(10, -8), Vector2(26, -40), dark, 9.0)            # the spout
		ci.draw_circle(Vector2(27, -42), 8.0, dark)                           # its rose
		for d in [Vector2(-3, -2), Vector2(2, 3), Vector2(3, -3)]:
			ci.draw_circle(Vector2(27, -42) + d, 1.6, Color("d9ecf7"))
		ci.draw_arc(Vector2(-6, -16), 16.0, PI * 1.05, PI * 1.95, 12, dark, 6.0)   # the handle
		Things._soft_poly(ci, PackedVector2Array([Vector2(-24, -10), Vector2(18, -10), Vector2(22, 26), Vector2(-28, 26)]),
			8.0, body)
		ci.draw_line(Vector2(-18, -4), Vector2(-20, 18), Color(1, 1, 1, 0.5), 4.0)
		ci.draw_line(Vector2(-26, 8), Vector2(20, 8), dark, 3.0)

	## An empty spot in a bed: a dug hole kids can plant in.
	static func paint_plot(ci: CanvasItem) -> void:
		Items._ellipse(ci, Vector2(0, 16), 34, 12, Color("a5805e"))
		Items._ellipse(ci, Vector2(0, 14), 22, 7, Color("6e5039"))
		for d in [Vector2(-26, 8), Vector2(24, 10), Vector2(-6, 26)]:
			ci.draw_circle(d, 3.5, Color("b38b64"))

	## "Plant here": a ring of dots round an empty spot while a vegetable is held.
	static func paint_plot_ring(ci: CanvasItem) -> void:
		for i in 12:
			ci.draw_circle(Vector2.from_angle(i * TAU / 12.0) * 44.0, 3.5, Color("6fa866", 0.85))

	## A garden sprinkler seen from the side: a stake in a tuft of grass, a brass body with a green hose (its spinning
	## head is paint_sprinkler_head, on top).
	static func paint_sprinkler(ci: CanvasItem) -> void:
		Items._ellipse(ci, Vector2(0, 38), 30, 8, Color(0, 0, 0, 0.1))
		Things._soft_poly(ci, PackedVector2Array([Vector2(-4, 4), Vector2(4, 4), Vector2(3, 34), Vector2(-3, 34)]), 2.0,
			Color("a9795a"))                                                      # the stake
		ci.draw_polyline(PackedVector2Array([Vector2(16, -4), Vector2(26, 2), Vector2(30, 14), Vector2(36, 30)]),
			Color("6fa866"), 5.0)                                                 # the hose
		Items._ellipse(ci, Vector2(-9, 34), 13, 7, Color("7fb36b"))             # a clump of grass round the stake
		Items._ellipse(ci, Vector2(10, 35), 12, 6, Color("7fb36b"))
		Items._ellipse(ci, Vector2(0, 33), 10, 6, Color("8cc084"))
		for x in [-14.0, -6.0, 5.0, 13.0]:
			ci.draw_line(Vector2(x, 32), Vector2(x * 1.15, 25), Color("8cc084"), 3.0)
		Things._soft_poly(ci, PackedVector2Array([Vector2(-13, -22), Vector2(13, -22), Vector2(16, 6), Vector2(-16, 6)]),
			5.0, Color("e8b05a"))                                                 # the brass body
		ci.draw_line(Vector2(-8, -16), Vector2(-9, 2), Color(1, 1, 1, 0.45), 3.0)
		Items._ellipse(ci, Vector2(0, -22), 14, 5, Color("c98f3e"))             # its top
		ci.draw_circle(Vector2(17, -4), 5.0, Color("6fa3cc"))                    # the hose fitting
		ci.draw_line(Vector2(0, -22), Vector2(0, -34), Color("8a7a6e"), 5.0)     # the spindle

	## The sprinkler's head, seen from above: three arms with nozzles, and a still drop by each (it turns as a whole).
	static func paint_sprinkler_head(ci: CanvasItem) -> void:
		for k in 3:
			var d := Vector2.from_angle(-PI / 2.0 + k * TAU / 3.0)
			var side := d.orthogonal()
			ci.draw_line(Vector2.ZERO, d * 28.0, Color("6fa3cc"), 6.0)
			ci.draw_circle(d * 30.0, 6.5, Color("5b8fbf"))
			ci.draw_line(d * 30.0, d * 30.0 + side * 8.0, Color("5b8fbf"), 4.0)   # the bent nozzle tip
			ci.draw_circle(d * 30.0 + side * 8.0, 2.5, Color("d9ecf7"))
			var drop := d * 38.0 + side * 12.0
			ci.draw_circle(drop + Vector2(0, 1.5), 3.5, Color("9cc9e8"))           # a resting drop
			ci.draw_colored_polygon(PackedVector2Array([drop + Vector2(-3, 0), drop + Vector2(3, 0), drop + Vector2(0, -6)]),
				Color("9cc9e8"))
		ci.draw_circle(Vector2.ZERO, 11.0, Color("8fbfe0"))
		ci.draw_circle(Vector2.ZERO, 5.0, Color("d9ecf7"))

	static func paint_bud(ci: CanvasItem) -> void:
		ci.draw_line(Vector2(0, 16), Vector2(0, 0), Color("6fa866"), 4.0)
		Items._ellipse(ci, Vector2(-8, 12), 7, 3, Color("8cc084"), -0.5)
		Items._ellipse(ci, Vector2(0, -4), 7, 10, Color("8cc084"))
		Items._ellipse(ci, Vector2(0, -8), 4, 6, Color("b6d89a"))

	static func paint_flower(ci: CanvasItem, col: Color) -> void:
		ci.draw_line(Vector2(0, 18), Vector2(0, 2), Color("6fa866"), 4.0)
		for k in 5:
			ci.draw_circle(Vector2.from_angle(k * TAU / 5.0 - PI / 2.0) * 10.0, 9.0, col)
		ci.draw_circle(Vector2.ZERO, 6.0, Color("f7d46b") if col != Color("f7d46b") else Color("f2a649"))

	static func paint_butterfly(ci: CanvasItem) -> void:
		for s in [-1.0, 1.0]:
			Items._ellipse(ci, Vector2(s * 9, -5), 9, 11, Color("f6b48f"), s * 0.4)
			Items._ellipse(ci, Vector2(s * 7, 8), 6, 7, Color("f28b9b"), -s * 0.4)
			ci.draw_circle(Vector2(s * 9, -6), 3.0, Color("fffaf2"))
		Items._ellipse(ci, Vector2.ZERO, 3, 11, Color("6b5a50"))

	static func paint_scarecrow(ci: CanvasItem) -> void:
		Items._ellipse(ci, Vector2(0, 58), 34, 9, Color(0, 0, 0, 0.1))
		ci.draw_line(Vector2(0, 58), Vector2(0, -10), Color("a9795a"), 7.0)      # the pole
		ci.draw_line(Vector2(-46, -12), Vector2(46, -12), Color("a9795a"), 6.0)  # the arms
		Things._soft_poly(ci, PackedVector2Array([Vector2(-22, -20), Vector2(22, -20), Vector2(26, 26), Vector2(-26, 26)]),
			8.0, Color("8fbfe0"))                                                # a shirt
		for p in [Vector2(-10, 0), Vector2(10, 12)]:
			Things._soft_poly(ci, PackedVector2Array([p + Vector2(-5, -5), p + Vector2(5, -5), p + Vector2(5, 5),
				p + Vector2(-5, 5)]), 2.0, Color("f7d46b"))                       # patches
		for s in [-1.0, 1.0]:
			for k in 3:
				ci.draw_line(Vector2(s * 46, -12), Vector2(s * (54 + k * 2), -18 + k * 6), Color("e8c86b"), 3.0)   # straw
		ci.draw_circle(Vector2(0, -36), 17.0, Color("f3dfb4"))                  # the head
		ci.draw_circle(Vector2(-6, -38), 2.5, Color("6b5a50"))
		ci.draw_circle(Vector2(6, -38), 2.5, Color("6b5a50"))
		ci.draw_arc(Vector2(0, -33), 6.0, 0.4, PI - 0.4, 8, Color("6b5a50"), 2.0)
		Items._ellipse(ci, Vector2(0, -50), 30, 7, Color("c9845a"))              # the hat
		Things._soft_poly(ci, PackedVector2Array([Vector2(-15, -50), Vector2(15, -50), Vector2(11, -70), Vector2(-11, -70)]),
			5.0, Color("d9955f"))
		ci.draw_line(Vector2(-14, -54), Vector2(14, -54), Color("f28b9b"), 4.0)

	static func paint_bird(ci: CanvasItem) -> void:
		Items._ellipse(ci, Vector2(0, 2), 11, 8, Color("6b5a50"))
		ci.draw_circle(Vector2(8, -4), 6.0, Color("6b5a50"))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(13, -5), Vector2(19, -3), Vector2(13, -1)]), Color("f2a649"))
		ci.draw_circle(Vector2(9, -6), 1.6, Color("fffaf2"))
		Items._ellipse(ci, Vector2(-3, 0), 7, 4, Color("8a7a6e"), -0.3)


## A vegetable card: its look (shape too), never the robot's "yes" or its spec, so a card's picture is one per look.
class VegCard extends Card:
	func _pic() -> Dictionary:
		var p := Items.look(item).duplicate()
		p.erase("apple")
		p.erase("spec")
		return p

	func _paint_face(ci: CanvasItem, _step: int) -> void:
		var h := SIZE / 2.0
		Card._face_style.draw(ci.get_canvas_item(), Rect2(-h, -h, SIZE, SIZE))
		VegArt.paint(ci, _pic(), Vector2(0, 4), 40.0)


## A watering can: picked up like a card, it tips and pours while held over a plant.
class CanCard extends Card:
	var tilt := 0.0
	var over := -1
	var hold_t := 0.0
	var done := false

	func _look() -> Variant:
		return [roundi(tilt * 10.0), roundi(lift * 4.0)]

	func _draw() -> void:
		var stretch := Vector2.ONE
		if _squish > 0.0:
			var k := 1.0 - _squish / SQUISH_SECONDS
			var f := sin(k * TAU) * 0.13 * _squish_amount * (1.0 - k)
			stretch = Vector2(1.0 + f, 1.0 - f)
		Stamp.draw(self, "pm can", Vector2(48, 56), VegArt.paint_can, Vector2(0, -6 * lift), -0.6 * tilt, Color.WHITE,
			stretch)


## The robot, showing long and round looks in its memory too.
class GardenRobot extends Robot:
	func memory_pic(item: Dictionary, label: bool, hl: bool) -> Array:
		var lk := Items.look(item).duplicate()
		lk.erase("apple")
		lk.erase("spec")
		var full := 30.0 if hl else 24.0
		var col := Color("f7d46b") if hl else _side_colour(label)
		return ["pm memory %s %s %s" % [lk, col.to_html(), hl], Vector2.ONE * (full + 3.0),
			_paint_mem.bind(lk, full, col, 5.0 if hl else 3.0)]

	func _paint_mem(ci: CanvasItem, it: Dictionary, r: float, col: Color, w: float) -> void:
		ci.draw_circle(Vector2.ZERO, r, Color("fffaf2"))
		ci.draw_arc(Vector2.ZERO, r, 0, TAU, 32, col, w)
		VegArt.paint(ci, it, Vector2(0, 1), r * 0.62)


func _init() -> void:
	learner = GardenLearner.new()


# ---------------------------------------------------------------- words

func _add_lines() -> void:
	TalkLines.add_names({
		"pm_tiny": {"en": "tiny", "ms": "kecil", "zh": "小小"},
		"pm_big": {"en": "big", "ms": "besar", "zh": "大大"},
		"pm_long": {"en": "long", "ms": "panjang", "zh": "长长"},
		"pm_round": {"en": "round", "ms": "bulat", "zh": "圆圆"},
	})
	TalkLines.add(TALK_KEY, {
		"goal": [
			{"en": "Why is that {veg} so dry?", "ms": "Kenapa {veg} itu kering?", "zh": "那个{veg}为什么干了？"},
			{"en": "Have I seen every {veg}?", "ms": "Sudahkah saya nampak semua {veg}?", "zh": "每种{veg}我都见过吗？"},
			{"en": "Which {veg+s} did I miss?", "ms": "{veg} mana yang saya terlepas?", "zh": "我漏掉了哪些{veg}？"}],
		"lesson": [
			{"en": "Now I know {look} {veg+s} too.", "ms": "Sekarang saya kenal {veg} {look} juga.", "zh": "现在我也认识{look}的{veg}了。"},
			{"en": "I only know what I've seen.", "ms": "Saya cuma tahu apa yang saya nampak.", "zh": "我只认识我见过的东西。"},
			{"en": "{look} ones are {veg+s} too.", "ms": "Yang {look} pun {veg} juga.", "zh": "{look}的也是{veg}。"}]})


func _talk_key() -> String:
	return TALK_KEY


func _talk_names() -> Dictionary:
	if wish.is_empty():
		return {}
	return {"veg": wish["target"], "look": wish["look_id"]}


## The thought at the win: the look it knew and the look it learned, side by side.
func _talk_thought() -> Callable:
	var a := _plain_item(wish["seen"])
	var b := _plain_item(wish["missing"])
	return func(ci: CanvasItem, at: Vector2, r: float):
		VegArt.paint(ci, a, at + Vector2(-r * 0.45, 0), r * 0.42)
		VegArt.paint(ci, b, at + Vector2(r * 0.45, 0), r * 0.42)


# ---------------------------------------------------------------- start and grow

func restart() -> void:
	_add_lines()
	_swap_robot()
	round_id += 1
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	cards.clear()
	cans.clear()
	toys.clear()
	extra_beds.clear()
	gone_plants.clear()
	sparkles.clear()
	buds.clear()
	plants.clear()
	grow = 0
	look = 0
	taught = 0
	planted = 0
	kid_waters = 0
	pity = 0
	used_targets.clear()
	types_order.assign(TYPES)
	types_order.shuffle()
	ring = Players.count >= 3
	phase = Phase.FIND
	phase_time = 0.0
	spots.clear()
	for sp in (RING_SPOTS if ring else SPOTS):
		spots.append({"angle": sp["angle"], "type": sp["type"], "items": [], "shake": 0.0, "rustle": 0.0, "card": null,
			"next": 0.0})
	_base_plots()
	_new_wish()
	_make_cans()
	_early_toys()
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	_warmed_round = round_id
	goal_at = time


## level_garden made a plain Robot; ours draws long and round looks in its memory.
func _swap_robot() -> void:
	if robot is GardenRobot:
		return
	var old := robot
	robot = GardenRobot.new()
	robot.design = "can"   # Drizzle, world 4's robot (Mascots.FOR_SCRIPT goes by level_garden.gd)
	robot.position = CENTRE
	robot.learner = learner
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	if old != null:
		move_child(robot, old.get_index())
		remove_child(old)
		old.queue_free()


func _base_plots() -> void:
	plots.clear()
	if ring:
		for mid in RING_PLANTS:
			for off in [-0.17, 0.17]:
				plots.append({"pos": CENTRE + Vector2.from_angle(mid + off) * BED_R, "scale": 0.8})
	else:
		for mid in [0.0, PI]:
			for off in [-0.57, -0.19, 0.19, 0.57]:
				plots.append({"pos": CENTRE + Vector2.from_angle(mid + off) * BED_R, "scale": 1.0})


func place_angle(role: int) -> float:
	return (PLACES_34 if ring else PLACES_12)[role]


func place_pos(role: int) -> Vector2:
	return CENTRE + Vector2.from_angle(place_angle(role)) * PLACE_R


## A watering can for every seat, on the patio's edge towards that kid, clear of the plants and the signs.
func _make_cans() -> void:
	for s in Players.count:
		var seat: float = Players.seats[s]
		var at := CENTRE + Vector2.from_angle(seat + 0.55) * CAN_R
		for d in [0.55, -0.55, 0.8, -0.8, 0.35, -0.35, 1.05, -1.05, 0.0]:
			var p := CENTRE + Vector2.from_angle(seat + d) * CAN_R
			var ok := p.distance_to(CENTRE + Vector2(0, 134)) > 72.0 and p.distance_to(CENTRE + WishCloud.AT) > 130.0
			for pl in plots:
				ok = ok and p.distance_to(pl["pos"]) > 92.0
			for c in cans:
				ok = ok and p.distance_to(c.position) > 110.0
			if ok:
				at = p
				break
		var c := CanCard.new()
		c.item = {"kind": "can"}
		c.position = at
		c.target_pos = at
		c.snap_rotation(facing(at))
		c.state = "loose"
		add_child(c)
		cans.append(c)


## A new wish: a vegetable (not one of the last few), and what's missing about it (colour, size, shape in turn,
## shuffled each visit), checked with the real learner. The beds are planted for it and the robot's memory set.
func _new_wish() -> void:
	var type: String = types_order[grow % types_order.size()]
	if grow >= types_order.size():
		var pick := TYPES.filter(func(t): return t != wish.get("type", ""))
		type = pick[randi() % pick.size()]
	var avoid := used_targets.slice(maxi(0, used_targets.size() - 4))
	wish = make_wish(type, avoid)
	wish["total"] = WISH_DOTS[mini(grow, WISH_DOTS.size() - 1)]
	used_targets.append(wish["target"])
	dots = 0
	play = "play"
	cloud_pop = -1.0
	first_dry = false
	oops_said = false
	goal_said = false
	help_t = 0.0
	rustle_t = 0.0
	pity = 0
	step = ""
	current = -1
	rest_t = START_AFTER
	robot.highlight = -1
	learner.clear()
	for k in 3:
		learner.add(make_item(wish["seen"]), true)
	for sp in wish["nots"]:
		learner.add(make_item(sp), false)
	mem_ver += 1
	for c in cards:
		if is_instance_valid(c):
			c.item["apple"] = c.item["kind"] == target()
	_plant_wish()
	_early_wish()
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names())


func target() -> String:
	return wish.get("target", "carrot")


## Plants the beds for this wish: two of the look it knows, two or three it never saw, two or three it knows aren't
## its job; the rest stay empty for kids to plant in. The old plants shrink away.
func _plant_wish() -> void:
	for i in plants.size():
		var pl: Dictionary = plants[i]
		if pl["age"] > 0.0:
			gone_plants.append([plant_pos(i), _bed_key(pl["code"]), _veg_key(pl["item"]["spec"], pl["code"]),
				facing(plant_pos(i)), plots[pl["plot"]]["scale"], 0.0])
	plants.clear()
	var specs: Array = [wish["seen"], wish["seen"], wish["missing"], wish["missing"]]
	if ring:
		specs.append(wish["missing"])
	var nots: Array = wish["nots"]
	specs.append_array(nots.slice(0, 3 if ring else 2))
	# The missing look in different beds: one plot from each half first.
	var free: Array = range(plots.size())
	free.shuffle()
	var half := plots.size() / 2 if not ring else 4
	var a: Array = free.filter(func(i): return i < half)
	var b: Array = free.filter(func(i): return i >= half)
	var order: Array = []
	for i in maxi(a.size(), b.size()):
		if i < a.size():
			order.append(a[i])
		if i < b.size():
			order.append(b[i])
	# (missing first into alternating halves, then the rest)
	var sorted_specs: Array = []
	for sp in specs:
		if sp == wish["missing"]:
			sorted_specs.append(sp)
	for sp in specs:
		if sp != wish["missing"]:
			sorted_specs.append(sp)
	for i in sorted_specs.size():
		plants.append(_new_plant(sorted_specs[i], order[i], 0.3 + i * 0.12))


func _new_plant(spec: String, plot: int, delay := 0.0) -> Dictionary:
	return {"item": make_item(spec), "plot": plot, "state": "new", "t": 0.0, "age": -delay, "code": 0, "was": 0,
		"ct": 99.0, "thirst": 0.0, "mem": -1, "poke": 0.0}


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	step = ""
	current = -1
	robot.highlight = -1
	robot.want_pulse = [false, false]
	robot.want_each = Robot.SLOTS_EACH
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	talk_lesson(TALK_KEY, _talk_thought())
	Team.star()


## The wish came true: a new season look, something new (a bed, a toy), and the next wish.
func _grow() -> void:
	grow += 1
	look = grow % LOOKS.size()
	robot.celebrate = false
	round_id += 1   # (the scenery: new look, beds and job sign)
	match grow:
		1:
			_add_bed(0)
			_add_toy("sprinkler", 2)
		2:
			_add_toy("flowers", 3)
		3:
			_add_bed(1)
			_add_toy("scarecrow", 4)
	_new_wish()
	_warmed_round = round_id
	Sfx.play("sparkle")
	goal_at = time


func _add_bed(role: int) -> void:
	var a := place_angle(role)
	extra_beds.append(a)
	for off in [-0.14, 0.14]:
		plots.append({"pos": CENTRE + Vector2.from_angle(a + off) * PLACE_R, "scale": 0.9})


func _add_toy(name: String, role: int) -> void:
	var at := place_pos(role)
	toys[name] = {"pos": at, "rot": facing(at), "in": 0.0}
	if name == "flowers":
		buds.clear()
		for k in 5:
			buds.append({"open": 0.0, "want": false, "col": k, "t": 0.0, "poke": 0.0})


# ---------------------------------------------------------------- the wish: what's missing

func spec_of(kind: String, col: String, size: float, shape: String) -> String:
	return "%s|%s|%.2f|%s" % [kind, col, size, shape]


func _build(spec: String, jitter: bool) -> Dictionary:
	var a := spec.split("|")
	var kind: String = a[0]
	var k: Dictionary = Things.KINDS[kind]
	var base: Color = Color(a[1]) if a[1] != "" else k["colour"]
	var sz: float = float(a[2]) * float(k["size"])
	var col := base
	var s := sz
	if jitter:
		col = base.lightened(randf_range(0.0, 0.08)) if randf() < 0.5 else base.darkened(randf_range(0.0, 0.08))
		s = sz * randf_range(0.94, 1.06)
	return {"kind": kind, "apple": kind == target(), "colour": col, "size": s, "plain_colour": base, "plain_size": sz,
		"shape": a[3], "spec": spec}


func make_item(spec: String) -> Dictionary:
	return _build(spec, true)


func _plain_item(spec: String) -> Dictionary:
	return _build(spec, false)


func _colour_hexes(kind: String) -> Array:
	var out: Array = [""]
	out.append_array(VEG_COLOURS[kind])
	return out


func _hex_colour(kind: String, hex: String) -> Color:
	return Color(hex) if hex != "" else Things.KINDS[kind]["colour"]


## A wish of `type` about a vegetable not in `avoid`: the look the robot saw, the look it never saw, three things it
## knows aren't its job that look like the missing one (so it goes by the wrong clue), and look-alikes the trees
## may drop. Tried until the real learner (with the cards' small changes) leaves the missing look dry and one example
## of it puts that right.
func make_wish(type: String, avoid: Array) -> Dictionary:
	var veg: Array = Things.SETS["veg"].duplicate()
	for attempt in 300:
		var t: String = veg[randi() % veg.size()]
		if t in avoid or (type == "shape" and not VegArt.SHAPES.has(t)):
			continue
		var cols := _colour_hexes(t)
		cols.shuffle()
		var seen := ""
		var missing := ""
		var look_id := ""
		var miss_size := 1.0
		var miss_shape := ""
		match type:
			"colour":
				var m := ""
				for c in cols.slice(1):
					if TalkLines.colour_id(_hex_colour(t, c)) != TalkLines.colour_id(_hex_colour(t, cols[0])):
						m = c
						break
				if m == "" and cols.size() > 1:
					continue
				seen = spec_of(t, cols[0], 1.0, "")
				missing = spec_of(t, m, 1.0, "")
				look_id = TalkLines.colour_id(_hex_colour(t, m))
			"size":
				miss_size = BIG if randf() < 0.4 else TINY
				var c: String = cols[0] if randf() < 0.4 else ""
				seen = spec_of(t, c, 1.0, "")
				missing = spec_of(t, c, miss_size, "")
				look_id = "pm_big" if miss_size > 1.0 else "pm_tiny"
			"shape":
				miss_shape = VegArt.SHAPES[t][0]
				var c: String = cols[0] if randf() < 0.3 else ""
				seen = spec_of(t, c, 1.0, "")
				missing = spec_of(t, c, 1.0, miss_shape)
				look_id = "pm_" + miss_shape
		var mf := GardenLearner.feat(_plain_item(missing))
		var cands: Array = []
		for k in veg:
			if k == t:
				continue
			for c in _colour_hexes(k):
				var shapes: Array = [""]
				if miss_shape != "" and VegArt.SHAPES.has(k) and VegArt.SHAPES[k][0] == miss_shape:
					shapes.append(miss_shape)
				for sh in shapes:
					var sp := spec_of(k, c, miss_size, sh)
					cands.append([Learner.distance(GardenLearner.feat(_plain_item(sp)), mf, Learner.CLUE_BASE) * randf_range(0.85, 1.15), sp])
		cands.sort_custom(func(x, y): return x[0] < y[0])
		var nots: Array = []
		var decoys: Array = []
		var kinds := {}
		for cd in cands:
			var k: String = cd[1].get_slice("|", 0)
			if kinds.has(k):
				continue
			kinds[k] = true
			if nots.size() < 3:
				nots.append(cd[1])
			elif decoys.size() < 4:
				decoys.append(cd[1])
		var w := {"target": t, "type": type, "seen": seen, "missing": missing, "nots": nots, "decoys": decoys,
			"look_id": look_id}
		if wish_ok(w):
			return w
	# (shouldn't happen) a hand-checked one: it saw orange carrots, never purple ones.
	return {"target": "carrot", "type": "colour", "seen": spec_of("carrot", "", 1.0, ""),
		"missing": spec_of("carrot", "9b6fc4", 1.0, ""), "nots": [spec_of("eggplant", "", 1.0, ""),
		spec_of("potato", "8c6bb8", 1.0, ""), spec_of("cabbage", "8c5aa8", 1.0, "")], "decoys": [], "look_id": "purple"}


func wish_ok(w: Dictionary) -> bool:
	for attempt in PROBE_TRIES_PLAY:
		var l := GardenLearner.new()
		l.learn_clues = true
		for k in 3:
			l.add(make_item(w["seen"]), true)
		for sp in w["nots"]:
			l.add(make_item(sp), false)
		if not l.predict(make_item(w["seen"]))["label"] or l.predict(make_item(w["missing"]))["label"]:
			return false
		for sp in w["nots"]:
			if l.predict(make_item(sp))["label"]:
				return false
		l.add(make_item(w["missing"]), true)
		for k in 2:
			if not l.predict(make_item(w["missing"]))["label"]:
				return false
		if not l.predict(make_item(w["seen"]))["label"]:
			return false
		for sp in w["nots"]:
			if l.predict(make_item(sp))["label"]:
				return false
	return true


## What the trees may drop this wish, with how likely: the missing look most, the known look, what it knows isn't
## its job, and look-alikes (more of them as the garden grows).
func pool() -> Array:
	var out := [[wish["missing"], 3.0], [wish["seen"], 2.0]]
	for sp in wish["nots"]:
		out.append([sp, 1.0])
	var dec: Array = wish["decoys"]
	for sp in dec.slice(0, mini(1 + grow, dec.size())):
		out.append([sp, 1.0])
	return out


func _pick_spec() -> String:
	var p := pool()
	var total := 0.0
	for e in p:
		total += e[1]
	var r := randf() * total
	for e in p:
		r -= e[1]
		if r <= 0.0:
			return e[0]
	return p[0][0]


# ---------------------------------------------------------------- the robot

func _target_dry() -> Array[int]:
	var out: Array[int] = []
	for i in plants.size():
		if plants[i]["state"] == "dry" and plants[i]["item"]["apple"]:
			out.append(i)
	return out


## Whether kids need to teach it something now: one of its own vegetables is dry.
func need_teach() -> bool:
	return not _target_dry().is_empty()


## Whether the robot would now water the wish's missing look (asked again only when its memory changed).
func knows_missing() -> bool:
	if _knows_ver != mem_ver:
		_knows_ver = mem_ver
		_knows = learner.predict(_plain_item(wish["missing"]))["label"]
	return _knows


func helps_item(it: Dictionary) -> bool:
	var dry := _target_dry()
	if dry.is_empty():
		return false
	var l := GardenLearner.new()
	l.learn_clues = learner.learn_clues
	l.examples = learner.examples.duplicate()
	l.add(it, it["apple"])
	for i in dry:
		if l.predict(plants[i]["item"])["label"]:
			return true
	return false


func _help_spec() -> String:
	var dry := _target_dry()
	return plants[dry[0]]["item"]["spec"] if not dry.is_empty() else wish["missing"]


func _helper_card() -> Card:
	if not need_teach():
		return null
	for c in cards:
		if is_instance_valid(c) and c.state == "loose" and not c.tweened and helps_item(c.item):
			return c
	return null


func _set_state(pl: Dictionary, s: String) -> void:
	var old: int = pl["code"]
	pl["state"] = s
	pl["t"] = 0.0
	var code := 1 if s == "dry" else (2 if s == "watered" else 0)
	if code != old:
		pl["was"] = old
		pl["code"] = code
		pl["ct"] = 0.0


func _step_robot(delta: float) -> void:
	if play != "play":
		return
	var dry := need_teach()
	robot.want_pulse = [dry, false]
	robot.want_each = maxi(Robot.SLOTS_EACH, learner.count(true) + 1) if dry else Robot.SLOTS_EACH
	match step:
		"":
			rest_t -= delta
			if rest_t > 0.0:
				return
			var i := _next_check()
			if i >= 0:
				_look_at(i)
		"look":
			step_time += delta
			if step_time > LOOK_SECONDS:
				robot.highlight = -1
				if prediction["label"]:
					step = "pour"
					step_time = 0.0
					Sfx.play("pour", 1.1)
				else:
					var pl: Dictionary = plants[current]
					pl["mem"] = mem_ver
					if pl["item"]["apple"]:
						_set_state(pl, "dry")
						if not oops_said:
							oops_said = true
							robot.set_mood("oops", 1.0)
						if not first_dry:
							first_dry = true
						if not goal_said:
							goal_said = true
							talk_goal(TALK_KEY)
					else:
						_set_state(pl, "passed")
					_end_check()
		"pour":
			step_time += delta
			if step_time > POUR_SECONDS:
				var pl: Dictionary = plants[current]
				_set_state(pl, "watered")
				pl["thirst"] = randf_range(THIRST_MIN, THIRST_MAX)
				pl["mem"] = mem_ver
				Sfx.play("plip")
				if pl["item"]["apple"] and pl["item"]["spec"] == wish["missing"]:
					_dot(current)
				_end_check()


func _end_check() -> void:
	step = ""
	current = -1
	rest_t = REST_SECONDS


## The next plant to look at: a dry one of its own once its memory changed first, then new and thirsty ones, then
## one it passed by long ago; the nearest round from where it looked last.
func _next_check() -> int:
	var best := -1
	var best_score := INF
	for i in plants.size():
		var pl: Dictionary = plants[i]
		if pl["age"] < GROW_SECONDS:
			continue
		var pri := -1
		match pl["state"]:
			"dry":
				if pl["mem"] != mem_ver:
					pri = 0
			"new", "thirsty":
				pri = 1
			"passed":
				if pl["t"] > PASS_AGAIN:
					pri = 2
		if pri < 0:
			continue
		var score := pri * 10.0 + absf(angle_difference((plant_pos(i) - CENTRE).angle(), look_angle))
		if score < best_score:
			best_score = score
			best = i
	return best


func _look_at(i: int) -> void:
	current = i
	prediction = learner.predict(plants[i]["item"])
	robot.highlight = prediction["index"]
	robot.face_toward(plant_pos(i))
	robot.look_at_pos = plant_pos(i)
	robot.set_mood("think", LOOK_SECONDS)
	look_angle = (plant_pos(i) - CENTRE).angle()
	step = "look"
	step_time = 0.0


func _dot(i: int) -> void:
	if play != "play":
		return
	dots += 1
	sparkles.append([plant_pos(i), 0.0])
	Sfx.play("happy", 1.2)
	robot.set_mood("happy", 0.7)
	goal_at = time
	if dots >= wish["total"]:
		_cheer()


## The robot remembers `item` as its vegetable or not (the truth: kids choose what to show, they can't get it wrong).
func _teach(item: Dictionary, label: bool, seat := -1) -> void:
	learner.add(item, label, seat if Players.count > 1 else -1)
	while learner.count(label) > MEMORY_MAX:   # it forgets the oldest on that side
		for j in learner.examples.size():
			if learner.examples[j]["label"] == label:
				learner.examples.remove_at(j)
				break
	mem_ver += 1
	taught += 1
	help_t = 0.0
	goal_at = time
	robot.set_mood("happy", 0.6)
	robot.look_at_pos = robot.position + robot.memory_pos(learner.examples.size() - 1)


## Kids watered plant `i` (the can, the sprinkler): it perks up, and the robot, watching, learns it's one of its own
## if it didn't know.
func _kid_water(i: int, seat := -1) -> void:
	var pl: Dictionary = plants[i]
	_set_state(pl, "watered")
	pl["thirst"] = randf_range(THIRST_MIN, THIRST_MAX)
	kid_waters += 1
	goal_at = time
	Sfx.play("plip", 0.9)
	if play == "play" and pl["item"]["apple"] and not learner.predict(pl["item"])["label"]:
		_teach(pl["item"].duplicate(), true, seat)
		robot.face_toward(plant_pos(i))


# ---------------------------------------------------------------- touches

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in cards:
		if is_instance_valid(c) and c.state == "loose":
			out.append(c)
	for c in cans:
		if is_instance_valid(c) and c.state == "loose":
			out.append(c)
	return out


func _any_held() -> bool:
	for t in touches.values():
		if t["card"] != null and is_instance_valid(t["card"]) and t["card"] is VegCard:
			return true
	return false


func _update_basket_hints(_delta: float) -> void:
	pass


func plant_pos(i: int) -> Vector2:
	return plots[plants[i]["plot"]]["pos"]


func plot_taken(k: int) -> bool:
	for pl in plants:
		if pl["plot"] == k:
			return true
	return false


func free_plot_at(p: Vector2) -> int:
	for k in plots.size():
		if p.distance_to(plots[k]["pos"]) <= PLOT_R and not plot_taken(k):
			return k
	return -1


func basket_at(p: Vector2) -> int:
	if p.distance_to(CENTRE) <= SHOW_R:
		return 0
	var k := free_plot_at(p)
	return PLOT0 + k if k >= 0 else -1


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		return true
	if _tap_toy(p):
		return true
	var i := spot_at(p)
	if i >= 0:
		shake(i)
		return true
	for j in plants.size():
		if plants[j]["age"] > GROW_SECONDS and p.distance_to(plant_pos(j)) <= PLANT_R:
			plants[j]["poke"] = 0.8
			Sfx.play("poke", 1.2)
			return true
	return false


## Shake hiding place `i`: it wiggles, and a vegetable pops out (at most one every POP_GAP). `kind`: "help" makes it
## one that helps the robot now.
func shake(i: int, kind := "") -> void:
	var s: Dictionary = spots[i]
	s["shake"] = SHAKE_SECONDS
	Sfx.play("poke", 0.8)
	if (time < s.get("next", 0.0) and kind == "") or play != "play":
		return
	s["next"] = time + POP_GAP
	var loose := cards.filter(func(c): return is_instance_valid(c) and c.state == "loose" and not c.tweened)
	if cards.size() >= 7 + Players.count and not loose.is_empty():
		_gone(loose[0])   # the oldest goes back into the garden
	var spec := ""
	var need := need_teach() and _helper_card() == null
	if kind == "help" or (need and ((taught == 0 and grow == 0) or pity >= PITY)):
		spec = _help_spec()
	else:
		spec = _pick_spec()
	if need:
		pity = 0 if helps_item(_plain_item(spec)) else pity + 1
	var c := VegCard.new()
	c.item = make_item(spec)
	c.position = spot_pos(i)
	var land := _landing(i)
	c.target_pos = land
	c.snap_rotation(facing(land))
	c.state = "loose"
	c.scale = Vector2.ONE * 0.2
	c.follow = 7.0
	c.squish(1.2)
	add_child(c)
	cards.append(c)
	Sfx.play("pop")


func _landing(i: int) -> Vector2:
	var a: float = spots[i]["angle"] + randf_range(-0.22, 0.22)
	var blocks := _rest_blocks()
	for c in cards:   # (and off the other vegetables lying about)
		if is_instance_valid(c) and c.state == "loose":
			blocks.append([c.target_pos, 84.0])
	return RestSpot.clear(CENTRE + Vector2.from_angle(a) * 332.0, blocks)


func _rest_blocks() -> Array:
	var out := [[CENTRE, SHOW_R + 10.0]]
	for i in spots.size():
		out.append([spot_pos(i), SPOT_R + 36.0])
	for p in plots:
		out.append([p["pos"], PLOT_R])
	for t in toys.values():
		out.append([t["pos"], 72.0])
	for a in HomeButton.SPOT_ANGLES:
		out.append([CENTRE + Vector2.from_angle(a - board_turn) * HomeButton.SPOT_R, HomeButton.R + 60.0])
	return out


func _drop(c: Card, b: int) -> void:
	if c is CanCard:
		c.state = "loose"
		var d := minf(c.target_pos.distance_to(CENTRE), TABLE_R - 60.0)
		c.target_pos = CENTRE + (c.target_pos - CENTRE).normalized() * d if d > 1.0 else c.target_pos
		c.target_rot = facing(c.target_pos)
		return
	var seat := Players.seat_of(c.target_pos)
	if b == 0:
		cards.erase(c)
		_fly(c, CENTRE, func():
			_teach(c.item, c.item["apple"], seat)
			c.queue_free())
		return
	if b >= PLOT0 and not plot_taken(b - PLOT0):
		var k := b - PLOT0
		cards.erase(c)
		var it: Dictionary = c.item
		plants.append({"item": it, "plot": k, "state": "new", "t": 0.0, "age": -0.3, "code": 0, "was": 0, "ct": 99.0,
			"thirst": 0.0, "mem": -1, "poke": 0.0})   # (the spot is taken at once; it grows as the card lands)
		planted += 1
		goal_at = time
		_fly(c, plots[k]["pos"], func():
			Sfx.play("pop", 0.8)
			c.queue_free())
		return
	c.state = "loose"
	c.target_pos = RestSpot.clear(c.target_pos, _rest_blocks())
	c.target_rot = facing(c.target_pos)


func _gone(c: Card) -> void:
	cards.erase(c)
	if not is_instance_valid(c):
		return
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.tween_callback(c.queue_free)


func _has_progress() -> bool:
	return grow > 0 or taught > 0 or planted > 0 or kid_waters > 0


# ---------------------------------------------------------------- the guide

func _tutorial_on() -> bool:
	return _hand_ready()


func _hand_ready() -> bool:
	return play == "play" and (first_dry or grow > 0 or time > 14.0)


func _demo_level() -> Variant:
	return 0


func _guide_taught() -> bool:
	return taught > 0 or grow > 0


func _tutorial_move() -> Dictionary:
	if _guide_taught() and time - goal_at < HINT_AFTER_PLAY:
		return {}
	if need_teach():
		var c := _helper_card()
		if c != null:
			return {"from": c.position, "to": CENTRE, "card": c}
		var dry := _target_dry()
		if _guide_taught() and int((time - goal_at) / 15.0) % 2 == 1 and not cans.is_empty():
			var can: Card = cans[0]
			if can.state == "loose":
				return {"from": can.position, "to": plant_pos(dry[0]), "card": can}
		return {"at": spot_pos(_hint_spot())}
	if play == "play" and knows_missing():
		for c in cards:
			if is_instance_valid(c) and c.state == "loose" and c.item["spec"] == wish["missing"]:
				for k in plots.size():
					if not plot_taken(k):
						return {"from": c.position, "to": plots[k]["pos"], "card": c}
	return {}


## The hiding place the hand points at: the one nearest seat 1.
func _hint_spot() -> int:
	var best := 0
	for i in spots.size():
		if absf(angle_difference(spots[i]["angle"], Players.seats[0])) < absf(angle_difference(spots[best]["angle"], Players.seats[0])):
			best = i
	return best


# ---------------------------------------------------------------- every frame

func _step(delta: float) -> void:
	for s in spots:
		s["shake"] = maxf(0.0, s["shake"] - delta)
		s["rustle"] = maxf(0.0, s["rustle"] - delta)
	for pl in plants:
		pl["t"] += delta
		pl["age"] += delta
		pl["ct"] += delta
		pl["poke"] = maxf(0.0, pl["poke"] - delta)
		if pl["state"] == "watered" and pl["t"] > pl["thirst"]:
			_set_state(pl, "thirsty")
	for g in gone_plants:
		g[5] += delta
	gone_plants = gone_plants.filter(func(g): return g[5] < 0.45)
	for s in sparkles:
		s[1] += delta
	sparkles = sparkles.filter(func(s): return s[1] < 1.0)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	_step_robot(delta)
	_step_cans(delta)
	_step_toys(delta)
	_step_help(delta)
	if not goal_said and play == "play" and phase_time > 10.0:
		goal_said = true
		talk_goal(TALK_KEY)
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading():
		_grow()


func _step_cans(delta: float) -> void:
	for can in cans:
		var c := can as CanCard
		var over := -1
		if c.state == "held":
			var best := CAN_REACH
			for i in plants.size():
				var d := c.position.distance_to(plant_pos(i))
				if plants[i]["age"] > GROW_SECONDS and d < best:
					best = d
					over = i
			if toys.has("flowers") and c.position.distance_to(toys["flowers"]["pos"]) < 70.0:
				over = 1000
		if over != c.over:
			c.over = over
			c.hold_t = 0.0
			c.done = false
			if over >= 0:
				Sfx.play("pour", 0.9)
		c.tilt = move_toward(c.tilt, 1.0 if over >= 0 else 0.0, delta * 4.0)
		if over >= 0:
			c.hold_t += delta
			if c.hold_t > CAN_HOLD and not c.done:
				c.done = true
				if over == 1000:
					for b in buds:
						_bloom(b)
				else:
					_kid_water(over, Players.seat_of(c.position))


## While one of its own is dry: useful things wiggle now and then, and after a while a tree shakes one out.
func _step_help(delta: float) -> void:
	if play != "play" or not need_teach():
		help_t = 0.0
		return
	help_t += delta
	rustle_t += delta
	if help_t > RUSTLE_AFTER and rustle_t > RUSTLE_EVERY:
		rustle_t = 0.0
		var c := _helper_card()
		if c != null:
			c.wobble = 0.6
		else:
			spots[_hint_spot() if randf() < 0.5 else randi() % spots.size()]["rustle"] = 0.6
	var after := HELP_AFTER_BASE + 6.0 * mini(grow, 4)
	if help_t > after:
		help_t = after - 15.0
		if _helper_card() == null:
			shake(randi() % spots.size(), "help")


# ---------------------------------------------------------------- toys

func _tap_toy(p: Vector2) -> bool:
	for name in toys:
		var t: Dictionary = toys[name]
		var at: Vector2 = t["pos"]
		match name:
			"sprinkler":
				if p.distance_to(at) <= 62.0 or p.distance_to(sprinkler_head()) <= 52.0:
					if spr_t <= 0.0:
						spr_t = SPRINKLE_SECONDS
						spr_done.clear()
						Sfx.play("splash")
					else:
						Sfx.play("plip", 1.3)
					return true
			"flowers":
				if p.distance_to(at) <= 66.0:
					var best := -1
					var bd := INF
					for k in buds.size():
						var d := p.distance_to(bud_pos(k))
						var closed_first: float = d + (0.0 if not buds[k]["want"] else 40.0)
						if closed_first < bd:
							bd = closed_first
							best = k
					if best >= 0:
						if buds[best]["want"]:
							buds[best]["poke"] = 0.6
							Sfx.play("poke", 1.3)
						else:
							_bloom(buds[best])
					return true
			"scarecrow":
				if p.distance_to(at + Vector2(0, -6).rotated(t["rot"])) <= 62.0:
					sc_sway = 1.3
					Sfx.play("boop", 0.9)
					for k in birds.size():
						if birds[k] < 0.0:
							birds[k] = 0.0 - k * 0.25
							Sfx.play("happy", 1.4)
					return true
	return false


const SPR_SCALE := 1.2


## Where the sprinkler's spinning head is: on top of its body, upright for the nearest kid.
func sprinkler_head() -> Vector2:
	var t: Dictionary = toys["sprinkler"]
	return t["pos"] + Vector2(0, -34.0 * SPR_SCALE).rotated(t["rot"])


func bud_pos(k: int) -> Vector2:
	var t: Dictionary = toys["flowers"]
	var off := Vector2.ZERO if k == 0 else Vector2.from_angle(-PI / 2.0 + (k - 1) * TAU / 4.0 + PI / 4.0) * 34.0
	return t["pos"] + off.rotated(t["rot"])


func _bloom(b: Dictionary) -> void:
	if b["want"]:
		return
	b["want"] = true
	b["t"] = 0.0
	b["col"] = bud_col % FLOWER_COLS.size()
	bud_col += 1
	Sfx.play("sparkle", 1.1)
	if buds.all(func(x): return x["want"]):
		bf_t = 0.0


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	if spr_t > 0.0:
		spr_t -= delta
		spr_angle += delta * 2.4 * minf(1.0, spr_t / 0.8) * minf(1.0, (SPRINKLE_SECONDS - spr_t) / 0.4)
		var el := SPRINKLE_SECONDS - spr_t
		var at := sprinkler_head()
		for i in plants.size():
			var d := at.distance_to(plant_pos(i))
			if d <= SPRINKLE_R and not spr_done.has(i) and el > 0.4 + d / 500.0 and plants[i]["age"] > GROW_SECONDS:
				spr_done[i] = true
				_kid_water(i, Players.seat_of(at))
		if toys.has("flowers") and at.distance_to(toys["flowers"]["pos"]) <= SPRINKLE_R:
			for b in buds:
				_bloom(b)
	for b in buds:
		b["t"] += delta
		b["poke"] = maxf(0.0, b["poke"] - delta)
		if b["want"] and b["t"] > BLOOM_SECONDS:
			b["want"] = false
		b["open"] = move_toward(b["open"], 1.0 if b["want"] else 0.0, delta / (0.6 if b["want"] else 1.5))
	if bf_t >= 0.0:
		bf_t += delta
		if bf_t > 9.0:
			bf_t = -1.0
	sc_sway = maxf(0.0, sc_sway - delta)
	for k in birds.size():
		if birds[k] > -0.5 and birds[k] != -1.0:
			birds[k] += delta
			if birds[k] > BIRD_SECONDS:
				birds[k] = -1.0


# ---------------------------------------------------------------- pictures

func _pic_def(key: String, half: Vector2, paint: Callable) -> void:
	if _pics.has(key):
		return
	_pics[key] = [half, paint]
	early_pics([[key, half, func(): paint.call(cv)]])


func _st(key: String, at: Vector2, rot := 0.0, mod := Color.WHITE, size := Vector2.ONE) -> void:
	var d: Array = _pics[key]
	Stamp.draw(cv, key, d[0], d[1], at, rot, mod, size)


func _bed_key(code: int) -> String:
	return "garden plant %d %d" % [1 if code == 1 else 0, 1 if code == 2 else 0]


func _veg_key(spec: String, code: int) -> String:
	return "pm veg %s %d" % [spec, 1 if code == 1 else 0]


func _wish_key(w: int) -> String:
	return "pm wish %s %d %d" % [wish["missing"], w, wish["total"]]


## Everything this wish may show, made as it starts (a stage change): each look's card, memory pictures and plant
## pictures (fresh and dry), the plant beds, the wish cloud at every dot count.
func _early_wish() -> void:
	var specs := {}
	for e in pool():
		specs[e[0]] = true
	for pl in plants:
		specs[pl["item"]["spec"]] = true
	for c in cards:
		if is_instance_valid(c):
			specs[c.item["spec"]] = true
	var early := []
	for spec in specs:
		var it := _plain_item(spec)
		var vc := VegCard.new()
		vc.item = it
		early.append(vc)
		for hl in [false, true]:
			var pic: Array = robot.memory_pic(it, it["apple"], hl)
			_pic_def(pic[0], pic[1], pic[2])
		for code in [0, 1]:
			var v := it.duplicate()
			v["colour"] = (v["colour"] as Color).lerp(Color("c9bfb4"), 0.35 * code)
			var r := PLANT_R * 0.92
			_pic_def(_veg_key(spec, code), Vector2.ONE * r * float(it["size"]) * 1.55,
				func(ci: CanvasItem): VegArt.paint(ci, Items.look(v), Vector2.ZERO, r))
	early_cards(early)
	for w in wish["total"] + 1:
		var miss := _plain_item(wish["missing"])
		_pic_def(_wish_key(w), WishCloud.HALF, _paint_wish.bind(miss, w, wish["total"]))


## The pictures that stay all visit: plant beds, empty spots, the can, the toys, the "show me" ring, memory slots.
func _early_toys() -> void:
	for code in [0, 1, 2]:
		var dry := 1.0 if code == 1 else 0.0
		var wet := 1.0 if code == 2 else 0.0
		_pic_def(_bed_key(code), Vector2(60, 50), func(ci: CanvasItem): _stamp_paint(ci, _paint_plant_bed.bind(dry, wet)))
	_pic_def("pm plot", Vector2(40, 32), VegArt.paint_plot)
	_pic_def("pm plot ring", Vector2(50, 50), VegArt.paint_plot_ring)
	_pic_def("pm can", Vector2(48, 56), VegArt.paint_can)
	_pic_def("pm sprinkler", Vector2(42, 44), VegArt.paint_sprinkler)
	_pic_def("pm sprinkler head", Vector2(48, 48), VegArt.paint_sprinkler_head)
	_pic_def("pm bud", Vector2(16, 22), VegArt.paint_bud)
	for k in FLOWER_COLS.size():
		_pic_def("pm flower %d" % k, Vector2(22, 24), VegArt.paint_flower.bind(FLOWER_COLS[k]))
	_pic_def("pm butterfly", Vector2(20, 18), VegArt.paint_butterfly)
	_pic_def("pm scarecrow", Vector2(62, 76), VegArt.paint_scarecrow)
	_pic_def("pm bird", Vector2(22, 14), VegArt.paint_bird)
	for over in [false, true]:
		_pic_def("garden show %s" % over, Vector2.ONE * (SHOW_R + 6.0),
			func(ci: CanvasItem): _stamp_paint(ci, _paint_show_ring.bind(over)))
	var rb := robot
	for side in [true, false]:   # (empty memory slots, shown while it wants an example)
		var col: Color = robot._side_colour(side)
		_pic_def("robot slot %s" % col.to_html(), Vector2.ONE * 26.0, func(ci: CanvasItem): rb._paint_slot(ci, col))
	for s in Players.count:
		if Players.count > 1:
			_pic_def(Robot.seat_dot_key(s), Vector2.ONE * (Robot.SEAT_DOT_R + 3.0), Robot.paint_seat_dot.bind(s))


## The robot's wish (WishCloud): the look it never saw, drooping in a little mound, and the dots.
func _paint_wish(ci: CanvasItem, miss: Dictionary, w: int, total: int) -> void:
	WishCloud.paint(ci, _wish_picture.bind(miss), w, total)


## The wish's picture, filling the cloud's picture circle (centre `at`, radius `r`): the missing look, drooping in a
## mound, a water drop beside it. A tiny or big one stands beside a faint one of the usual size, so its size reads.
func _wish_picture(c: CanvasItem, at: Vector2, r: float, miss: Dictionary) -> void:
	var cream := Color("fffaf2")
	var dry := (miss["colour"] as Color).lerp(Color("c9bfb4"), 0.2)
	var m := miss.duplicate()
	m["colour"] = dry
	m["size"] = 1.0
	var ratio := float(miss["plain_size"]) / float(Things.KINDS[miss["kind"]]["size"])
	Items._ellipse(c, at + Vector2(0, r * 0.82), r * 1.25, r * 0.3, Color("c99a70"))   # the mound
	Items._ellipse(c, at + Vector2(0, r * 0.76), r * 0.9, r * 0.14, Color("b5865e"))
	if absf(ratio - 1.0) < 0.05:
		# A colour or shape: the vegetable as big as the circle allows, drooping.
		var droop := Transform2D(0.0, at + Vector2(r * 0.12, r * 0.78)) * Transform2D(0.3, Vector2.ZERO)
		VegArt.paint(c, m, Vector2(0, -r * 0.85), r * 0.98, droop)
		_wish_drop(c, at + Vector2(-r * 1.15, -r * 0.35), r)
		return
	# A size: the usual one faint at the back, the tiny (or big) one in front, drooping.
	var small := ratio < 1.0
	var usual_r := r * (0.92 if small else 0.62)
	var miss_r := r * (0.5 if small else 1.08)
	var back := at + Vector2(-r * 0.5, r * 0.78)
	var usual := m.duplicate()
	usual["colour"] = miss["colour"]
	VegArt.paint(c, usual, back + Vector2(0, -usual_r * 0.9), usual_r)
	c.draw_circle(back + Vector2(0, -usual_r * 0.9), usual_r * 1.05, Color(cream, 0.62))   # (faint: it's the one it knows)
	var front := at + Vector2(r * 0.55, r * 0.8)
	var droop := Transform2D(0.0, front) * Transform2D(0.3, Vector2.ZERO)
	VegArt.paint(c, m, Vector2(0, -miss_r * 0.9), miss_r, droop)
	_wish_drop(c, at + (Vector2(r * 0.55, -r * 0.55) if small else Vector2(-r * 1.2, -r * 0.6)), r)


func _wish_drop(c: CanvasItem, p: Vector2, r: float) -> void:
	c.draw_circle(p + Vector2(0, r * 0.08), r * 0.17, Color("9cc9e8"))
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.15, 0), p + Vector2(r * 0.15, 0), p + Vector2(0, -r * 0.3)]),
		Color("9cc9e8"))


# ---------------------------------------------------------------- drawing

## The beds: the world's own, and the lawn beds the garden grew.
func _draw_beds() -> void:
	super()
	for mid in extra_beds:
		var a0 := mid - 0.3
		var a1 := mid + 0.3
		var r := PLACE_R
		cv.draw_arc(CENTRE + Vector2(0, 8), r, a0 - 0.03, a1 + 0.03, 32, Color(0.35, 0.3, 0.2, 0.08), BED_W + 30.0)
		cv.draw_arc(CENTRE, r, a0, a1, 32, Color("c9a27a"), BED_W + 26.0)
		cv.draw_arc(CENTRE, r, a0 + 0.035, a1 - 0.035, 32, Color("8f6a4c"), BED_W)
		cv.draw_arc(CENTRE, r + BED_W / 2.0 + 13.0, a0, a1, 32, THEME, 4.0)
		cv.draw_arc(CENTRE, r - BED_W / 2.0 - 13.0, a0, a1, 32, THEME, 4.0)


## The robot's job, on a sign under it: its vegetable in the look it has seen, and a drop.
func _draw_job_sign() -> void:
	if wish.is_empty():
		return
	var p := CENTRE + Vector2(0, 134.0)
	cv.draw_circle(p, 30.0, Color("fffaf2"))
	cv.draw_arc(p, 30.0, 0, TAU, 32, Color("9cc9e8"), 4.0)
	var it := _plain_item(wish["seen"])
	it["size"] = minf(float(it["size"]), 1.0)
	VegArt.paint(cv, it, p + Vector2(-4, 2), 16.0)
	cv.draw_circle(p + Vector2(15, -10), 6.0, Color("9cc9e8"))
	cv.draw_colored_polygon(PackedVector2Array([p + Vector2(10, -12), p + Vector2(20, -12), p + Vector2(15, -22)]),
		Color("9cc9e8"))


var _blanks_made := false


func _draw() -> void:
	_warmed_round = round_id
	if not _blanks_made:   # a picked-up card's lift steps, made as the garden opens, not on the first pick-up
		_blanks_made = true
		Card._make_styles()
		Card._make_blanks(self)
	super()
	var holding := _any_held()
	for k in plots.size():
		if not plot_taken(k):
			_st("pm plot", plots[k]["pos"], facing(plots[k]["pos"]))
			if holding:
				_st("pm plot ring", plots[k]["pos"], time * 0.5, Color(1, 1, 1, 0.9))
	for g in gone_plants:
		var s: float = g[4] * (1.0 - g[5] / 0.45)
		if s > 0.01:
			_st(g[1], g[0], g[3], Color.WHITE, Vector2.ONE * s)
			_st(g[2], g[0] + Vector2(0, -8 * s).rotated(g[3]), g[3], Color.WHITE, Vector2.ONE * s)
	for name in toys:
		_draw_toy(name)
	for can in cans:
		var c := can as CanCard
		if c.over >= 0 and c.over != 1000 and c.over < plants.size() and c.tilt > 0.4:
			var spout := c.position + Vector2(24, -46).rotated(c.rotation - 0.6 * c.tilt)
			var to := plant_pos(c.over)
			for j in 5:
				var u := fmod(time * 1.6 + j / 5.0, 1.0)
				var q := spout.lerp(to, u) + Vector2(0, -30.0 * sin(u * PI)).rotated(facing(to))
				cv.draw_circle(q, 5.0 - u * 1.5, Color("9cc9e8", 0.9))
	for s in sparkles:
		var k: float = s[1]
		for j in 5:
			var q: Vector2 = s[0] + Vector2.from_angle(j * TAU / 5.0 + 0.4) * (20.0 + 40.0 * k)
			cv.draw_circle(q, 6.0 * (1.0 - k), Color("f7d46b", 1.0 - k))
	_draw_wish_cloud()


## A plant: its bed and its vegetable (stamps), popping up when new, drooping when dry (over WILT_SECONDS), darker
## soil and a little lift when watered, swaying when tapped. Old look under, new look fading in over it.
func _draw_plant(i: int) -> void:
	var pl: Dictionary = plants[i]
	var age: float = pl["age"]
	if age <= 0.0:
		return
	var p := plant_pos(i)
	var g := 1.0
	if age < GROW_SECONDS:
		var k0 := age / GROW_SECONDS
		g = (1.0 + 0.25 * sin(k0 * PI)) * minf(1.0, k0 * 3.0)
	var s: float = plots[pl["plot"]]["scale"] * g
	var code: int = pl["code"]
	var was: int = pl["was"]
	var dur := WILT_SECONDS if code == 1 or was == 1 else 0.6
	var k := clampf(pl["ct"] / dur, 0.0, 1.0)
	var dry := k if code == 1 else (1.0 - k if was == 1 else 0.0)
	var wet := k if code == 2 else (1.0 - k if was == 2 else 0.0)
	var sway: float = sin(pl["poke"] * 14.0) * 0.12 * pl["poke"]
	var rot: float = facing(p) + 0.32 * dry + sway
	var lift := 1.0 + 0.08 * wet
	var at := p + (Vector2(0, -8 + 10 * dry) * s * lift).rotated(rot)
	var spec: String = pl["item"]["spec"]
	if k < 1.0:
		_st(_bed_key(was), p, facing(p), Color.WHITE, Vector2.ONE * s)
		_st(_bed_key(code), p, facing(p), Color(1, 1, 1, k), Vector2.ONE * s)
		_st(_veg_key(spec, was), at, rot, Color.WHITE, Vector2.ONE * s * lift)
		_st(_veg_key(spec, code), at, rot, Color(1, 1, 1, k), Vector2.ONE * s * lift)
	else:
		_st(_bed_key(code), p, facing(p), Color.WHITE, Vector2.ONE * s)
		_st(_veg_key(spec, code), at, rot, Color.WHITE, Vector2.ONE * s * lift)
	if code == 2 and pl["t"] < 2.0:
		for d in [Vector2(-22, -30), Vector2(18, -36), Vector2(30, -8)]:
			cv.draw_circle(p + d.rotated(facing(p)) * s, 4.0, Color("9cc9e8", 1.0 - pl["t"] / 2.0))


func _draw_toy(name: String) -> void:
	var t: Dictionary = toys[name]
	var k: float = t["in"]
	var s := (1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0) * minf(1.0, k * 3.0)
	if s <= 0.01:
		return
	var at: Vector2 = t["pos"]
	var rot: float = t["rot"]
	match name:
		"sprinkler":
			var sz := Vector2.ONE * s * SPR_SCALE
			_st("pm sprinkler", at, rot, Color.WHITE, sz)
			var head := sprinkler_head()
			_st("pm sprinkler head", head, spr_angle, Color.WHITE, sz)
			if spr_t > 0.0:
				var fade := minf(1.0, spr_t / 0.6) * minf(1.0, (SPRINKLE_SECONDS - spr_t) / 0.3)
				for arm in 3:
					for j in 6:
						var u := fmod(time * 1.3 + j / 6.0, 1.0)
						var a: float = spr_angle - PI / 2.0 + arm * TAU / 3.0 - u * 0.9
						cv.draw_circle(head + Vector2.from_angle(a) * (40.0 + u * (SPRINKLE_R - 60.0)), 5.0 - 2.0 * u,
							Color("9cc9e8", 0.85 * fade * (1.0 - u * 0.6)))
		"flowers":
			for b in buds.size():
				var bd: Dictionary = buds[b]
				var p := bud_pos(b)
				var o: float = bd["open"]
				var wig: float = sin(bd["poke"] * 16.0) * 0.15 * bd["poke"]
				if o < 1.0:
					_st("pm bud", p, rot + wig, Color(1, 1, 1, 1.0 - o * 0.5), Vector2.ONE * s)
				if o > 0.0:
					_st("pm flower %d" % bd["col"], p, rot + wig, Color(1, 1, 1, o), Vector2.ONE * s * lerpf(0.4, 1.0, o))
			if bf_t >= 0.0:
				var fade := minf(1.0, bf_t / 0.8) * minf(1.0, (9.0 - bf_t) / 0.8)
				var a := bf_t * 1.1
				var p := at + Vector2(cos(a) * 70.0, sin(a * 2.0) * 34.0).rotated(rot) + Vector2(0, -30).rotated(rot)
				_st("pm butterfly", p, rot + cos(a) * 0.3, Color(1, 1, 1, fade))
		"scarecrow":
			var sw := sin(sc_sway * 9.0) * 0.12 * sc_sway
			_st("pm scarecrow", at, rot + sw, Color.WHITE, Vector2.ONE * s * 0.9)
			for k2 in birds.size():
				var arm := at + (Vector2(-36 if k2 == 0 else 36, -22) * 0.9).rotated(rot + sw)
				var bt: float = birds[k2]
				if bt <= 0.0:
					_st("pm bird", arm, rot + sw, Color.WHITE, Vector2(-1 if k2 == 0 else 1, 1) * s)
					continue
				var u := bt / BIRD_SECONDS
				var dir := 1.0 if k2 == 0 else -1.0
				var a := rot - PI / 2.0 + dir * u * TAU
				var loop := at + Vector2.from_angle(a) * 120.0
				var m := smoothstep(0.0, 0.2, u) * (1.0 - smoothstep(0.8, 1.0, u))
				var p := arm.lerp(loop, m)
				_st("pm bird", p, a + dir * PI / 2.0 + PI * (1.0 if dir < 0 else 0.0), Color.WHITE, Vector2.ONE * s)


var _cloud_fade := 1.0


func _draw_wish_cloud() -> void:
	var at := CENTRE + WishCloud.AT
	# While the robot's thought bubble shows (its intro, its lesson), the wish cloud steps aside: they'd share a place.
	var thinking: bool = talk != null and talk.busy() and (talk._cur.get("thought", Callable()) as Callable).is_valid()
	_cloud_fade = move_toward(_cloud_fade, 0.0 if thinking else 1.0, get_process_delta_time() * 3.0)
	if play == "play" and cloud_pop < 0.0:
		if _cloud_fade > 0.01:
			_st(_wish_key(mini(dots, wish["total"])), at + Vector2(0, WishCloud.bob(time)), 0.0, Color(1, 1, 1, _cloud_fade))
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():
		_st(_wish_key(wish["total"]), at, 0.0, Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])
