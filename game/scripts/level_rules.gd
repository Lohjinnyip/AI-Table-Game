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
## Rounds: easy, medium, hard, then the top stage, again and again with a new pantry each time, until the house
##        button or 10 minutes with no touches (the user, 24 Dec 2026). A table left alone starts easy again. Every
##        round's pantry and deliveries are picked at random (LEVELS, PANTRY_ROLES).
## The job (the top stage; the user, 29 Dec 2026: kids learn what AI is, how to use it and how to teach it; picked
##        "the robot goes to work" in place of each world's top stage, with asking by picture cards): the cafe opens.
##        The rule cook has the day off; the robot cook, with the sandwiches the kids taught it, serves JOB_CUSTOMERS
##        customers. A customer's bubble shows the two fillings they want. Kids ask the robot by putting fillings on
##        its order ticket and ring the bell; it makes what the ticket asks, and guesses (its learned style) a slot
##        left empty. Then the kids check it: hand it to the customer (what they wanted: a happy customer; not: a
##        puzzled one, and it comes back), or give it back to the robot. Once a run the robot mixes up two of a kind
##        (asked cheese, used egg), so checking matters. Nothing is lost: a wrong one comes back to fix, and the ticket
##        and bell always work, so the kids can't get stuck. Each run deals a new pantry, customers and orders.

const LAYERS := 4
const SHOWN_MAX := 3                       # the robot keeps the newest three sandwiches it was shown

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
## Each round's pantry, picked at random: bread in bins 0 and 4 (one on each side of the table), then this many
## fillings of each kind, shuffled into the other bins. A delivery swaps a filling for another of the same kind that
## isn't on the shelf (no lettuce today: cucumber instead), so the robot, which learned kinds, copes.
const PANTRY_ROLES := {"green": 1, "red": 1, "protein": 2, "sweet": 2}
## The rounds, easiest first (the user: easy, then medium, then hard; and from easy again, since a new kid may have
## walked up). given_bread: the card's top and bottom steps come written (bread), so the kids write the middle two.
## need: sandwiches the robot must be shown. swaps: what each delivery changes, one delivery per bell (hard: two
## fillings on the first bell, one more on the next, so the rule cook gets stuck twice; the robot never does).
const LEVELS := [
	{"given_bread": true, "need": 1, "swaps": [1]},
	{"given_bread": false, "need": 2, "swaps": [2]},
	{"given_bread": false, "need": 2, "swaps": [2, 1]},
	{"given_bread": false, "need": 2, "swaps": []},   # the top stage (stage 4): the job, played again and again
]
## The job (see above).
const JOB_CUSTOMERS := 3
const CUSTOMER_COLS := [Color("f6b48f"), Color("b39ddb"), Color("8cc084"), Color("f2a649"), Color("9cc9e8"),
	Color("e58fa6")]
const WALK_SECONDS := 0.7          # a customer gliding in or out
const HAPPY_SECONDS := 1.6         # a served customer beams this long, then goes
const UNSURE_SECONDS := 1.2        # a customer handed something else looks puzzled this long
const ORDER_AT := Vector2(-220, -215)   # the customer's wish bubble (where the recipe card is in rounds 1 to 3)
const TICKET_DX := 36.0            # the order ticket's two slots, either side of the robot's teaching plate place
const SLOT_R := 27.0
const LEVEL_DOTS_R := 132.0                 # which round this is: dots above and below the bell

const RULE_AT := Vector2(-220, 0)           # the rule cook, left of the middle
const ROBOT_AT := Vector2(220, 0)           # the robot cook, right of the middle
const PLATE_Y := 205.0                      # each cook's plate: below the rule cook, above the robot
## The robot's teaching plate is below it and the rule cook's card above, so each half of the table has something to
## do (the user: small kids reach from their edge to about the middle; ingredients are passed on through the middle).
const PLATE_R := 66.0
const SHOW_AT := Vector2(220, 215)          # the robot's teaching plate, below it
const CARD_Y := -215.0                      # the rule cook's recipe card, above it: four steps in a row
const CARD_X := [-325.0, -255.0, -185.0, -115.0]
const STEP_R := 30.0
const BIN_ANGLES := [-114.0, -98.0, -82.0, -66.0, 114.0, 98.0, 82.0, 66.0]   # the pantry, top and bottom edge: the shelves fit between the worktops' corners (about 28 to 48 and 132 to 152 degrees each side, where the house buttons are too)
## 3 or 4 kids, "same corner each" (the user, 24 Dec; docs/PLAYERS-PLAN.md): every kid gets the same short shelf right
## at their seat (same size, the same order from their left, upright for them): 3 bins each with 3 kids (a bread each:
## deal_pantry(3)), 2 each with 4. Everything shared (both cooks, the card, the plates, the bell) sits on one round
## counter in the middle, drawn a little smaller (MANY_SCALE) so no shelf runs into it; the shelves sit a little in
## from the rim, clear of the house buttons (135 and -45). No decorations. In pantry order, so one kid's bins hold
## different things from the next kid's: everyone's ingredients are needed for a sandwich.
const MANY_SCALE := 0.72            # the shared kitchen, 3 or 4 kids
const MANY_BIN_R := 390.0           # their shelves
const MANY_BIN_STEP := 14.0         # degrees between the bins of one kid's shelf
const COUNTER_R := 322.0            # the round counter under the shared kitchen
const MANY_CARD_AT := Vector2(-140, -140)   # the recipe card's middle on it
const MANY_DOTS_R := 84.0           # the round dots, nearer the bell (clear of the card)
## Which bins share a shelf (one shelf per kid with 3 or 4).
const SHELVES := {1: [[0, 1, 2, 3], [4, 5, 6, 7]], 3: [[0, 1, 2], [3, 4, 5], [6, 7, 8]], 4: [[0, 1], [2, 3], [4, 5], [6, 7]]}
const BIN_R := 448.0
const BIN_SIZE := 44.0
const BELL_R := 46.0                        # the bell, in the middle of the table
const MEMORY_ANGLES := [-18.0, 0.0, 18.0]   # the robot's remembered sandwiches, by the right edge
const MEMORY_R := 445.0
## An ingredient let go on the open table stays there (the user: small kids can't reach across the table, so one can
## put it down in the middle and a teammate carries it on). At most this many lie about; the oldest goes back.
const RESTING_MAX := 6
const REST_CLEAR := 140.0                   # resting ingredients keep this far from the middle (the bell takes taps)
const LAYER_SECONDS := 0.8
const HINT_AFTER := 8.0
const HINT_EVERY := 4.0
const DONE_SECONDS := 4.5   # (was 9: the user asked for half the wait after a win)

## One look per round (one theme per world: a cafe kitchen). Floor and tiles, the worktop and its wooden edge under
## each cook (warm, so the blue robot and the rule cook stand out), the rule cook.
const LOOKS := [
	{"floor": Color("f5f2ea"), "tile": Color("dfeaf2"), "counter": Color("f8f0e1"), "wood": Color("d9b48a"),
		"rule": Color("9cc9e8"), "rule_dark": Color("7fb0d6")},
	{"floor": Color("f7f0ee"), "tile": Color("efdfe6"), "counter": Color("f6ecdc"), "wood": Color("c9a27a"),
		"rule": Color("b39ddb"), "rule_dark": Color("9a84c7")},
	# The top stage's own look (the first time; then a random one each time it starts again): a mint kitchen.
	{"floor": Color("f2f5ee"), "tile": Color("dcefe2"), "counter": Color("f8f1e1"), "wood": Color("d2ac80"),
		"rule": Color("8cc084"), "rule_dark": Color("74ad6c")},
]
const THEME := Color("9cc9e8")   # world 1's sky blue (the start menu's bubble)

## For the voice line later (no words on screen).
const TEXT := {
	"en": {"learned": "Rules only know what we wrote. A learning robot learns from examples!"},
	"ms": {"learned": "Peraturan hanya tahu apa yang kita tulis. Robot yang belajar, belajar daripada contoh!"},
	"zh": {"learned": "规则只知道我们写下的。会学习的机器人从例子中学习！"},
}

enum Phase { SETUP, COOK, RESULTS, DONE }


## A picture card of an ingredient (cards draw Things pieces; ingredients are drawn by draw_ingredient below).
class IngredientCard extends Card:
	## The ingredient goes into the card's own stamp (its item names the ingredient, so the stamp key does too):
	## one draw call a frame instead of the card plus 5-15 shapes.
	func _paint_face(ci: CanvasItem, step: int) -> void:
		super(ci, step)
		Ingredients.draw(ci, item["ingredient"], Vector2(0, 4), 38.0)


## The job's finished sandwich, picked up from the robot's plate and handed to a customer (or back to the robot).
## Its item names its layers, so its picture's key does too.
class SandwichCard extends Card:
	func _paint_face(ci: CanvasItem, step: int) -> void:
		super(ci, step)
		var layers: Array = item["sandwich"]
		for j in layers.size():
			Ingredients.draw(ci, layers[j], Vector2(0, 16 - j * 10.0), 26.0)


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
var next_round := 0               # the round the next restart plays (only a finished round moves it on)
var look_base := 0                # this visit's first look (picked at random)
var _top_runs := 0                # how many times the top stage has started in a row
var pantry: Array = []            # what each bin holds now
var deliveries := 0               # deliveries so far this round (one per bell, up to the round's swaps)
var swapped := {}                 # what each delivery took away -> what came instead (the tutorial hand fixes with it)
var seen: Array = []              # every ingredient that has been on the shelf this round
var card: Array = []              # the rule cook's recipe: LAYERS ingredient names ("" = empty step)
var card_start: Array = []        # the card as the round dealt it (easy: bread already on the top and bottom)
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
var resting: Array[Card] = []     # ingredients let go on the open table: they stay, for anyone to carry on (RESTING_MAX)
var step_wobble := [0.0, 0.0, 0.0, 0.0]
var bin_wobble: Array[float] = []
var bell_wobble := 0.0
var bell_ring := 0.0
var rule_shake := 0.0
var show_wobble := 0.0
var hint_time := 0.0
var idle_time := 0.0
var _flying := 0                  # layers still flying to a plate
var bin_angles: Array = BIN_ANGLES  # this game's pantry places (by the number of kids)
var seat_uses := {}                 # seat -> ingredients used from that kid's shelf this round (the tutorial hand)
var many := false                  # 3 or 4 kids (see MANY_SCALE)
var ks := 1.0                       # the shared kitchen's size: MANY_SCALE with 3 or 4 kids
var bin_r := BIN_R                  # the shelves' distance from the middle
# The job (the top stage, see above).
var job := false
var orders: Array = []              # each customer's two fillings, this run
var cust_cols: Array = []           # each customer's colour
var served := 0                     # customers served this run
var cust_state := ""                # "walk" (in), "wait", "unsure", "happy", "leave"
var cust_t := 0.0
var ticket: Array = ["", ""]        # what the kids asked for
var mix_at := -1                    # the robot mixes up two of a kind on the first clear ask from this customer on
var mixed := false                  # the sandwich on its plate has that mix-up in it
var guessed := false                # ... or was made with a slot left empty (the robot guessed)
var dish_ready := false             # the robot's sandwich is on its plate, to check
var dish_out: Card = null           # that sandwich in a kid's fingers (or on its way somewhere)
var job_made: Array = []            # the sandwiches served this run (the robot's thought bubble at the end)
var ticket_wobble := [0.0, 0.0]
var order_wobble := 0.0


func _ready() -> void:
	super()
	show_baskets = false
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())
	for i in 9:   # (the most bins: 3 kids)
		bin_wobble.append(0.0)
	robot = Robot.new()
	robot.position = CENTRE + ROBOT_AT
	robot.look_at_pos = CENTRE
	add_child(robot)
	look_base = randi() % LOOKS.size()
	restart()


## Starts round `next_round` (easy on a fresh visit). Anything but a finished round (a table left alone) starts easy.
func restart() -> void:
	round_id += 1
	round_i = next_round
	next_round = 0
	if round_i < LEVELS.size() - 1:   # rounds 1 to 3 share the older looks; the newest is the top stage's
		_top_runs = 0
		look = (look_base + round_i) % (LOOKS.size() - 1)
	else:
		_top_runs += 1
		look = Looks.pick(LOOKS.size(), LOOKS.size(), _top_runs > 1, look)
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	loose.clear()
	resting.clear()
	seat_uses.clear()
	job = round_i >= LEVELS.size() - 1
	if not job:
		learner.shown.clear()   # (the job keeps what the kids taught the robot)
	many = Players.count >= 3
	ks = MANY_SCALE if many else 1.0
	bin_r = MANY_BIN_R if many else BIN_R
	robot.position = kit(ROBOT_AT)
	robot.scale = Vector2.ONE * ks
	pantry = deal_pantry(3 if Players.count == 3 else 2)
	seen = pantry.duplicate()
	bin_angles = many_bin_angles() if many else BIN_ANGLES
	deliveries = 0
	swapped.clear()
	card = ["bread", "", "", "bread"] if LEVELS[round_i]["given_bread"] else ["", "", "", ""]
	card_start = card.duplicate()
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
	if job:
		_start_job()
	talk_pictures(_talk_key(), {}, _talk_later(), JOB_PARTS if job else [])
	talk_goal(_talk_key())


# ---------------------------------------------------------------- the job (the top stage)

## The job's lines said during play: a slot left empty (the robot guessed), and the mix-up handed back.
const JOB_PARTS := ["guess", "fix"]


## A new run of the job: new customers and orders from this pantry, and which one the robot mixes up for. Every
## picture the job shows before the bell is made now (customers, wish bubbles, ticket slots).
func _start_job() -> void:
	if learner.shown.is_empty():   # (only when the job starts on its own, as in a check: a plain sandwich)
		learner.shown.append(["bread", _first_of("green"), _first_of("protein"), "bread"])
	mix_at = randi_range(1, JOB_CUSTOMERS - 1)
	orders = _deal_orders(mix_at)
	cust_cols = CUSTOMER_COLS.duplicate()
	cust_cols.shuffle()
	served = 0
	job_made.clear()
	_next_customer()
	var pics := [["rules ticket", Vector2(84, 46), _paint_ticket]]
	for kind in [""] + _fillings():
		pics.append(["rules slot %s" % kind, Vector2(SLOT_R + 4.0, SLOT_R + 4.0), _paint_slot.bind(kind)])
	for i in JOB_CUSTOMERS:
		pics.append(["rules order %s" % [orders[i]], Vector2(88, 62), _paint_order.bind(orders[i].duplicate())])
		for mood in ["wait", "happy", "unsure"]:
			var col: Color = cust_cols[i]
			pics.append(["rules customer %s %s" % [col.to_html(), mood], Vector2(66, 92),
				_paint_customer.bind(col, mood)])
	early_pics(pics)


## This pantry's fillings (no bread), once each, in shelf order.
func _fillings() -> Array:
	var out := []
	for k in pantry:
		if INGREDIENTS[k]["role"] != "bread" and not k in out:
			out.append(k)
	return out


func _first_of(role: String) -> String:
	for k in pantry:
		if INGREDIENTS[k]["role"] == role:
			return k
	return "bread"


## JOB_CUSTOMERS orders, two different fillings each, no two alike, mostly of two different kinds. The customer the
## robot mixes up for wants something it can mix up: a filling with a lookalike on the shelf (two of its kind).
func _deal_orders(mix: int) -> Array:
	var fill := _fillings()
	var out := []
	var tries := 0
	while out.size() < JOB_CUSTOMERS and tries < 200:
		tries += 1
		var pair: Array = [fill.pick_random(), fill.pick_random()]
		if pair[0] == pair[1] or out.any(func(o): return o.has(pair[0]) and o.has(pair[1])):
			continue
		if out.size() == mix and _lookalike(pair[0]) == "" and _lookalike(pair[1]) == "":
			continue
		if INGREDIENTS[pair[0]]["role"] == INGREDIENTS[pair[1]]["role"] and randf() < 0.7:
			continue
		out.append(pair)
	while out.size() < JOB_CUSTOMERS:   # (never needed with this pantry: still, never fewer customers)
		out.append([fill[out.size() % fill.size()], fill[(out.size() + 1) % fill.size()]])
	return out


## Two of `kind`'s kind on the shelf: the other one (what the robot may take it for), or "".
func _lookalike(kind: String) -> String:
	for k in _fillings():
		if k != kind and INGREDIENTS[k]["role"] == INGREDIENTS[kind]["role"]:
			return k
	return ""


func _next_customer() -> void:
	cust_state = "walk"
	cust_t = 0.0
	ticket = ["", ""]
	dish_ready = false
	mixed = false
	guessed = false
	robot_plate.clear()
	phase = Phase.SETUP
	hint_time = 0.0
	idle_time = 0.0


func cust_pos() -> Vector2:
	return kit(RULE_AT)


func order_pos() -> Vector2:
	return kit(ORDER_AT)


## The ticket's slot `i`, side by side across the robot's teaching-plate place. The ticket and the customer stand
## upright (a tilted ticket and a customer on its side, facing the empty left edge, read badly in the first pictures).
func slot_pos(i: int) -> Vector2:
	return show_pos() + Vector2((i - 0.5) * 2.0 * TICKET_DX * ks, 0)


func slot_at(p: Vector2) -> int:
	for i in 2:
		if p.distance_to(slot_pos(i)) <= (SLOT_R + 12.0) * ks:
			return i
	return -1


## The customer can take a sandwich now (in, and not beaming or leaving).
func cust_here() -> bool:
	return cust_state in ["wait", "unsure"]


## The sandwich on the robot's plate is what the customer wants (its two fillings, either way up).
func dish_right() -> bool:
	if robot_plate.size() < LAYERS or served >= orders.size():
		return false
	var got := [robot_plate[1], robot_plate[2]]
	var want: Array = orders[served].duplicate()
	got.sort()
	want.sort()
	return got == want


## The bell in the job: the robot makes what the ticket asks, guessing (its learned style) any slot left empty. A
## sandwich still waiting on its plate goes back first. On the first clear ask from customer mix_at on, it mixes up
## one filling with a lookalike (once a run).
func _ring_job() -> void:
	if not cust_here():
		bell_ring = 0.3
		Sfx.play("pop", 0.6)
		return
	robot_plate.clear()
	dish_ready = false
	Sfx.play("tada", 1.4)
	goal_reached()
	runs += 1
	var style: Array = learner.make(pantry)
	var plan := [style[0], ticket[0] if ticket[0] != "" else style[1], ticket[1] if ticket[1] != "" else style[2], style[3]]
	guessed = ticket.has("")
	mixed = false
	if not guessed and mix_at >= 0 and served >= mix_at:
		for i in [1, 2]:
			var other := _lookalike(plan[i])
			if other != "":
				plan[i] = other
				mixed = true
				mix_at = -1
				break
	robot_plan = plan
	phase = Phase.COOK
	phase_time = 0.0
	cook_step = 0
	cook_time = 0.0
	rule_stuck = -1
	robot.set_mood("think", 0.8)
	# The plate as it fills, and the finished sandwich as a card: made now, while the robot thinks.
	var pics := []
	for n in range(1, LAYERS + 1):
		var layers := plan.slice(0, n)
		pics.append(["rules plate false %s" % [layers], Vector2(PLATE_R + 2.0, PLATE_R + 7.0),
			_paint_plate.bind(layers, false)])
	early_pics(pics)
	early_cards([_dish_card(plan)])


func _dish_card(layers: Array) -> Card:
	var c := SandwichCard.new()
	c.item = {"kind": "", "ingredient": "", "sandwich": layers.duplicate(), "apple": false, "colour": Color("e8c48c"),
		"size": 1.0}
	return c


## The robot has made the sandwich: the kids check it.
func _end_job_cook() -> void:
	phase = Phase.RESULTS
	phase_time = 0.0
	hint_time = 0.0
	idle_time = 0.0
	dish_ready = true
	robot.set_mood("happy", 1.0)
	if guessed:
		talk_part(_talk_key(), "guess")


## The sandwich let go: on the customer (handed out), on the robot (given back), or anywhere else (back on its plate).
func _drop_dish(c: Card) -> void:
	var p := c.target_pos
	var at_customer := cust_here() and (p.distance_to(cust_pos()) <= 110.0 * ks or p.distance_to(order_pos()) <= 90.0 * ks
		or p.distance_to(plate_pos(true)) <= (PLATE_R + 30.0) * ks)
	if at_customer:
		var right := dish_right()
		_fly(c, cust_pos(), func():
			c.queue_free()
			dish_out = null
			_handed(right))
		return
	if p.distance_to(robot.position) <= Robot.BODY_R * ks + 40.0:
		_fly(c, robot.position, func():
			c.queue_free()
			dish_out = null
			_given_back())
		return
	_fly(c, plate_pos(false), func():
		c.queue_free()
		dish_out = null)


## Handed to the customer: what they wanted (they beam, then go; the next comes in) or not (they look puzzled, and
## the robot takes it back to make again).
func _handed(right: bool) -> void:
	if right:
		cust_state = "happy"
		cust_t = 0.0
		job_made.append(robot_plate.duplicate())
		robot_plate.clear()
		dish_ready = false
		phase = Phase.SETUP
		goal_reached()
		Sfx.play("tada", 1.2)
		robot.set_mood("happy", 1.2)
		return
	cust_state = "unsure"
	cust_t = 0.0
	order_wobble = 1.0
	Sfx.play("back", 0.9)
	_given_back()


## The robot takes its sandwich back (the kids, or a puzzled customer, gave it back). A mix-up: it says so. A guess:
## the empty slots wiggle (ask for it on the ticket).
func _given_back() -> void:
	robot_plate.clear()
	dish_ready = false
	phase = Phase.SETUP
	robot.set_mood("think", 0.8)
	if mixed:
		talk_part(_talk_key(), "fix")
	mixed = false
	for i in 2:
		if ticket[i] == "":
			ticket_wobble[i] = 1.2


func _job_step(delta: float) -> void:
	cust_t += delta
	order_wobble = maxf(0.0, order_wobble - delta)
	for i in 2:
		ticket_wobble[i] = maxf(0.0, ticket_wobble[i] - delta)
	match cust_state:
		"walk":
			if cust_t >= WALK_SECONDS:
				cust_state = "wait"
		"unsure":
			if cust_t >= UNSURE_SECONDS:
				cust_state = "wait"
		"happy":
			if cust_t >= HAPPY_SECONDS:
				cust_state = "leave"
				cust_t = 0.0
		"leave":
			if cust_t >= WALK_SECONDS:
				served += 1
				if served >= JOB_CUSTOMERS:
					_end_job()
				else:
					_next_customer()


## Every customer served: the robot dances and says what it learned; then the job again with new customers.
func _end_job() -> void:
	cust_state = ""
	phase = Phase.DONE
	phase_time = 0.0
	robot.set_mood("dance", 3.0)
	robot.celebrate = true
	talk_lesson(_talk_key(), _talk_thought)


## The job's hints, after a quiet while: the ticket's empty slots, then the bell, then (a sandwich to check) the
## customer's wish.
func _job_hints() -> void:
	if not cust_here():
		return
	if dish_ready:
		order_wobble = 0.8
	elif ticket.has(""):
		for i in 2:
			if ticket[i] == "":
				ticket_wobble[i] = 0.8
	else:
		bell_wobble = 1.0


## The tutorial hand in the job (its first run): put the customer's fillings on the ticket, ring, then hand the
## sandwich over (or, not what they asked, give it back to the robot).
func _job_move() -> Dictionary:
	if not loose.is_empty() or dish_out != null or not cust_here() or served >= orders.size():
		return {}
	if dish_ready:
		var from := plate_pos(false)
		return {"from": from, "to": cust_pos() if dish_right() else robot.position,
			"carry": _tut_dish.bind(robot_plate.duplicate(), facing(from))}
	var want: Array = orders[served]
	for k in want:
		if k in ticket:
			continue
		var s := ticket.find("")
		if s < 0:
			s = 0 if not ticket[0] in want else 1
		return _tut_carry(pantry.find(k), slot_pos(s))
	return {"at": CENTRE}


func _tut_dish(layers: Array, rot: float) -> Card:
	var c := _dish_card(layers)
	c.snap_rotation(rot)
	return c


## The answer names the first filling a delivery brought ("I used cucumber."); it isn't picked until the bell, so
## every filling that could come (one not on this round's shelf) gets its picture now.
func _talk_later() -> Array:
	if job:
		return []   # (the job's lines name nothing)
	var out := []
	for k in INGREDIENTS:
		if INGREDIENTS[k]["role"] != "bread" and not k in pantry:
			out.append({"new": k})
	return out


## This round's key for the robot's lines (TalkLines): "rules.1" to "rules.3", "rules.top".
func _talk_key() -> String:
	return "rules." + ("top" if round_i >= LEVELS.size() - 1 else str(round_i + 1))


## The robot's thought bubble when a round is won: the sandwiches the kids showed it (its memory, already pictures).
## In the job: the sandwiches it served.
func _talk_thought(ci: CanvasItem, c: Vector2, r: float) -> void:
	var list: Array = job_made if job else learner.shown
	var n := list.size()
	for i in n:
		var p := c + Vector2((i - (n - 1) / 2.0) * r * 0.62, 0.0)
		Stamp.draw(ci, "rules memory %s" % [list[i]], Vector2(36, 36),
			_stamp_paint.bind(_paint_small_sandwich.bind(list[i].duplicate())), p, 0.0, Color.WHITE,
			Vector2.ONE * (0.9 if n < 3 else 0.62))


## A finished round: the next one is harder; after the top stage, the top stage again.
func _done() -> void:
	next_round = mini(round_i + 1, LEVELS.size() - 1)
	super()


## A random pantry: bread in bins 0 and 4, the fillings (PANTRY_ROLES) shuffled into the rest. With 3 kids (breads 3):
## bread in bins 0, 3 and 6, two fillings after each, so every kid's shelf starts with bread.
static func deal_pantry(breads := 2) -> Array:
	var fillings := []
	for role in PANTRY_ROLES:
		var ks: Array = INGREDIENTS.keys().filter(func(k): return INGREDIENTS[k]["role"] == role)
		ks.shuffle()
		fillings.append_array(ks.slice(0, PANTRY_ROLES[role]))
	fillings.shuffle()
	if breads == 3:
		return ["bread"] + fillings.slice(0, 2) + ["bread"] + fillings.slice(2, 4) + ["bread"] + fillings.slice(4)
	return ["bread"] + fillings.slice(0, 3) + ["bread"] + fillings.slice(3)


## Sandwiches the robot must be shown this round before the bell works.
func need_shown() -> int:
	return LEVELS[round_i]["need"]


# ---------------------------------------------------------------- places

## A place in the shared kitchen (given as with 1 or 2 kids), on the table: smaller and nearer the middle with 3 or 4.
func kit(v: Vector2) -> Vector2:
	return CENTRE + v * ks


## 3 or 4 kids: each kid's bins, centred on their seat, MANY_BIN_STEP apart, the first on the kid's left.
func many_bin_angles() -> Array:
	var per := 3 if Players.count == 3 else 2
	var out := []
	for seat in Players.count:
		for j in per:
			out.append(rad_to_deg(Players.seats[seat]) + ((per - 1) / 2.0 - j) * MANY_BIN_STEP)
	return out


func bin_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(bin_angles[i])) * bin_r


func step_pos(i: int) -> Vector2:
	if many:   # (the card comes in a little, onto the counter, across from the robot's plate)
		return CENTRE + MANY_CARD_AT + Vector2((CARD_X[i] - (CARD_X[0] + CARD_X[LAYERS - 1]) / 2.0) * ks, 0)
	return kit(Vector2(CARD_X[i], CARD_Y))


func plate_pos(rule_side: bool) -> Vector2:
	return kit(RULE_AT + Vector2(0, PLATE_Y) if rule_side else ROBOT_AT - Vector2(0, PLATE_Y))


func show_pos() -> Vector2:
	return kit(SHOW_AT)


## The robot's remembered sandwiches: by the right edge, or (3 or 4 kids, when a kid sits there) in a small row on
## the robot's worktop, between it and its teaching plate.
func memory_pos(i: int) -> Vector2:
	if Players.count >= 3:
		return kit(ROBOT_AT + Vector2(-62.0 + 62.0 * i, 114.0))
	return CENTRE + Vector2.from_angle(deg_to_rad(MEMORY_ANGLES[i])) * MEMORY_R


func bin_at(p: Vector2) -> int:
	for i in bin_angles.size():
		if p.distance_to(bin_pos(i)) <= BIN_SIZE + 6.0:
			return i
	return -1


## The step under p: the nearest one within reach (with 3 or 4 kids the card is smaller and the reaches overlap).
func step_at(p: Vector2) -> int:
	var best := -1
	for i in LAYERS:
		var d := p.distance_to(step_pos(i))
		if d <= STEP_R * ks + 14.0 and (best < 0 or d < p.distance_to(step_pos(best))):
			best = i
	return best


## Ready to cook: every step of the card written, and the robot shown enough sandwiches.
func all_set() -> bool:
	return not card.has("") and learner.shown.size() >= need_shown()


## A card's item. Its "kind" stays empty (some ingredient names are also fruit pictures the cards would draw).
static func make_item(kind: String) -> Dictionary:
	return {"kind": "", "ingredient": kind, "apple": false, "colour": INGREDIENTS[kind]["colour"], "size": 1.0}


# ---------------------------------------------------------------- hooks

func basket_at(_p: Vector2) -> int:
	return -1   # no baskets in the kitchen


func _flick_target(_p: Vector2, _vel: Vector2) -> int:
	return -1


func _grabbable() -> Array[Card]:
	return loose + resting


## A finger on a pantry bin takes an ingredient (there is always more); the shared code then holds it.
func _touch_down(index: int, p: Vector2) -> void:
	var b := bin_at(p)
	if b >= 0 and phase != Phase.DONE and p.distance_to(CENTRE) <= TABLE_R:
		var c := IngredientCard.new()
		c.item = make_item(pantry[b])
		c.position = p
		c.target_pos = p
		c.snap_rotation(facing(p))
		c.set_meta("seat", Players.seat_of(p))
		add_child(c)
		loose.append(c)
		bin_wobble[b] = 0.3
	elif job and dish_ready and dish_out == null and p.distance_to(plate_pos(false)) <= (PLATE_R + 10.0) * ks:
		# The job: the robot's sandwich is picked up off its plate, to check and hand out.
		var c := _dish_card(robot_plate)
		c.position = p
		c.target_pos = p
		c.snap_rotation(facing(p))
		add_child(c)
		loose.append(c)
		dish_out = c
	super(index, p)


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)
	idle_time = 0.0


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _tap(p: Vector2) -> bool:
	if p.distance_to(robot.position) <= Robot.BODY_R * ks + 10:
		robot.set_mood("giggle", 0.6)
		if phase == Phase.DONE and phase_time > 2.0:
			_done()
		return true
	if p.distance_to(CENTRE) <= BELL_R + 12.0:
		ring()
		return true
	if job:
		var t := slot_at(p)
		if t >= 0 and ticket[t] != "" and phase != Phase.COOK:
			ticket[t] = ""   # tap an asked filling to take it off the ticket
			Sfx.play("back", 0.9)
			return true
		if p.distance_to(cust_pos()) <= 70.0 * ks or p.distance_to(order_pos()) <= 70.0 * ks:
			order_wobble = 0.5   # the customer shows their wish again
			Sfx.play("poke", 0.6)
			return true
		return false
	var s := step_at(p)
	if s >= 0 and card[s] != "" and phase != Phase.COOK:
		card[s] = ""   # tap a written step to rub it out
		Sfx.play("back", 0.9)
		return true
	if p.distance_to(kit(RULE_AT)) <= 70.0 * ks:
		rule_shake = 0.4
		Sfx.play("poke", 0.6)
		return true
	return false


func _has_progress() -> bool:
	return taught > 0 or runs > 0 or card != card_start


## The tutorial hand helps in the first round only, while the kids can act (not while the cooks cook); and in the
## job's first run, after a quiet while (_guide_taught), since it plays differently.
func _tutorial_on() -> bool:
	return (round_i == 0 or (job and _top_runs <= 1)) and _hand_ready()


func _hand_ready() -> bool:
	return phase in [Phase.SETUP, Phase.RESULTS] and _flying == 0 and (not job or cust_here())


## Which round is being played (BeltLevel: the guided round's words), or null on the repeating last one (the top
## stage).
func _demo_level() -> Variant:
	return null if round_i >= LEVELS.size() - 1 else round_i


## The guided round (BeltLevel.GUIDE_QUIET) teaches writing the steps, showing the robot a sandwich and ringing the
## bell; after the first bell (a filling gone from the delivery) the kids work out the fix, with a hint after 10 s.
func _guide_taught() -> bool:
	return runs > 0 or job


## What to do next: fix the step the rule cook stopped at, write an empty step (bread at the top and bottom), show
## the robot a sandwich, or ring the bell. (The job: _job_move.)
func _tutorial_move() -> Dictionary:
	if job:
		return _job_move()
	if not loose.is_empty():
		return {}
	for i in LAYERS:   # a step naming something the pantry no longer has (after the delivery)
		var gone: String = card[i]
		if gone == "" or gone in pantry:
			continue
		var b := pantry.find(swapped.get(gone, ""))
		if b < 0:
			b = _bin_with_role(INGREDIENTS[gone]["role"])
		return _tut_carry(b, step_pos(i))
	for i in LAYERS:
		if card[i] == "":
			var b := _bin_with_role("bread" if i == 0 or i == LAYERS - 1 else ROLES[1 + i % (ROLES.size() - 1)])
			return _tut_carry(b, step_pos(i))
	if learner.shown.size() < need_shown():
		var role: String = "bread" if show_plate.is_empty() or show_plate.size() == LAYERS - 1 else ROLES[1 + show_plate.size()]
		return _tut_carry(_bin_with_role(role), show_pos())
	if all_set():
		return {"at": CENTRE}
	return {}


## The hand carries an ingredient from bin `b` to `to` (a faded copy of it rides under the fingertip).
func _tut_carry(b: int, to: Vector2) -> Dictionary:
	return {"from": bin_pos(b), "to": to, "carry": _tut_ingredient.bind(pantry[b], facing(bin_pos(b)))}


func _tut_ingredient(kind: String, rot: float) -> Card:
	var c := IngredientCard.new()
	c.item = make_item(kind)
	c.snap_rotation(rot)
	return c


## The bin holding something of `role` (or the first bin): nearest the top of the pantry list, or with 2 to 4 kids the
## one on the shelf used least this round (seat_uses), so the hand shows ingredients coming from more than one kid.
func _bin_with_role(role: String) -> int:
	var best := -1
	for i in pantry.size():
		if INGREDIENTS[pantry[i]]["role"] == role and (best < 0 or _seat_uses(i) < _seat_uses(best)):
			best = i
	return maxi(best, 0)


func _seat_uses(b: int) -> int:
	return seat_uses.get(Players.seat_of(bin_pos(b)), 0)


## An ingredient used (on a step or the teaching plate): count the shelf it came from.
func _note_seat(c: Card) -> void:
	if c.has_meta("seat"):
		seat_uses[c.get_meta("seat")] = seat_uses.get(c.get_meta("seat"), 0) + 1


## An ingredient let go: onto a recipe step (it writes that step), onto the teaching plate (a layer), onto the
## pantry (it goes back), or anywhere else on the table (it stays there for anyone to pick up and carry on).
func _drop(c: Card, _b: int) -> void:
	loose.erase(c)
	resting.erase(c)
	idle_time = 0.0
	var p := c.target_pos
	if c == dish_out:
		_drop_dish(c)
		return
	var kind: String = c.item["ingredient"]
	if job:   # the job: a filling onto the order ticket (bread goes on by itself, so it goes back)
		if p.distance_to(show_pos()) <= (TICKET_DX + SLOT_R + 30.0) * ks and phase != Phase.COOK:
			if INGREDIENTS[kind]["role"] == "bread":
				Sfx.play("back", 0.9)
				_vanish(c)
				return
			var t := slot_at(p)
			if t < 0:
				t = ticket.find("") if ticket.has("") else (0 if p.distance_to(slot_pos(0)) < p.distance_to(slot_pos(1)) else 1)
			ticket[t] = kind
			ticket_wobble[t] = 0.3
			goal_reached()
			Sfx.play("pop", 1.1)
			_vanish(c)
			return
		if bin_at(p) >= 0 or p.distance_to(CENTRE) > TABLE_R - 30.0:
			_vanish(c)
			return
		_rest(c)
		return
	var s := step_at(p)
	if s >= 0 and phase != Phase.COOK:
		card[s] = kind
		_note_seat(c)
		goal_reached()   # a step written: the tutorial hand waits again
		step_wobble[s] = 0.3
		rule_shake = 0.2
		Sfx.play("pop", 1.1)
		_vanish(c)
		return
	if p.distance_to(show_pos()) <= PLATE_R * ks + 30.0 and phase != Phase.COOK and show_plate.size() < LAYERS:
		_note_seat(c)
		_fly(c, show_pos(), func(): _add_shown(c, kind))
		return
	if bin_at(p) >= 0 or p.distance_to(CENTRE) > TABLE_R - 30.0:
		_vanish(c)
		return
	_rest(c)


## An ingredient stays on the table where it was let go (nudged off the bell), the newest RESTING_MAX of them.
func _rest(c: Card) -> void:
	var off := c.target_pos - CENTRE
	if off.length() < REST_CLEAR:
		c.target_pos = CENTRE + (off.normalized() if off.length() > 1.0 else Vector2.DOWN) * REST_CLEAR
	resting.append(c)
	while resting.size() > RESTING_MAX:
		_vanish(resting.pop_front())


func _vanish(c: Card) -> void:
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.2)
	tw.tween_callback(c.queue_free)


## A layer on the teaching plate. Four make a sandwich: the robot keeps it.
func _add_shown(c: Card, kind: String) -> void:
	c.queue_free()
	show_plate.append(kind)
	goal_reached()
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
	if job:
		_job_step(delta)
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
	if job:
		_job_hints()
		return
	for i in LAYERS:
		if card[i] == "" or i == rule_stuck:
			step_wobble[i] = 0.8   # a step to write
	if learner.shown.size() < need_shown():
		show_wobble = 0.8          # show the robot a sandwich
	if all_set():
		bell_wobble = 1.0


# ---------------------------------------------------------------- cooking

## Tap the bell: both cooks make a sandwich. Not ready yet: what's missing wiggles.
func ring() -> void:
	if phase != Phase.SETUP and phase != Phase.RESULTS:
		return
	bell_ring = 0.6
	if job:
		_ring_job()
		return
	if not all_set():
		Sfx.play("pop", 0.6)
		for i in LAYERS:
			if card[i] == "":
				step_wobble[i] = 1.0
		if learner.shown.size() < need_shown():
			show_wobble = 1.0
		return
	Sfx.play("tada", 1.4)
	goal_reached()
	var swaps: Array = LEVELS[round_i]["swaps"]
	if deliveries < swaps.size():
		_deliver(swaps[deliveries])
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


## A delivery: `count` fillings the kids used (the card's first, then the sandwiches shown) are gone, and another of
## the same kind comes instead (one that hasn't been on the shelf this round, when there is one), so the rule cook
## meets an ingredient its card doesn't name.
func _deliver(count: int) -> void:
	deliveries += 1
	var used := []
	for k in card + learner.shown.reduce(func(acc, s): return acc + s, []):
		if k != "" and INGREDIENTS[k]["role"] != "bread" and k in pantry and not k in used:
			used.append(k)
	var n := 0
	for k in used:
		if n >= count:
			break
		var role: String = INGREDIENTS[k]["role"]
		var fresh: Array = INGREDIENTS.keys().filter(func(o): return INGREDIENTS[o]["role"] == role and not o in pantry)
		if fresh.is_empty():
			continue
		var unseen := fresh.filter(func(o): return not o in seen)
		var to: String = (unseen if not unseen.is_empty() else fresh).pick_random()
		for i in pantry.size():
			if pantry[i] == k:
				pantry[i] = to
				bin_wobble[i] = 1.2
		seen.append(to)
		swapped[k] = to
		n += 1

func _cook(delta: float) -> void:
	cook_time += delta
	if cook_time < LAYER_SECONDS or _flying > 0:
		return
	cook_time = 0.0
	if cook_step >= LAYERS:
		_end_cook()
		return
	# The rule cook: the step's ingredient, if the pantry has it. (The job: its day off.)
	if rule_stuck < 0 and not job:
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
	if job:
		_end_job_cook()
		return
	if rule_stuck < 0:
		phase = Phase.DONE
		phase_time = 0.0
		robot.set_mood("dance", 3.0)
		robot.celebrate = true
		talk_lesson(_talk_key(), _talk_thought, {"new": swapped.values()[0]} if not swapped.is_empty() else {})
		return
	phase = Phase.RESULTS
	phase_time = 0.0
	hint_time = 0.0
	idle_time = 0.0
	robot.set_mood("happy", 1.0)


# ---------------------------------------------------------------- drawing

## The still scenery, drawn once per look (BeltLevel.scenery): the cafe floor, the rim, the worktops (or the shared
## counter), the pantry shelves and the herb pot and tea towel.
func _paint_scenery() -> void:
	var lk: Dictionary = LOOKS[look]
	cv.draw_circle(CENTRE, TABLE_R, lk["floor"])
	# Cafe floor tiles: a soft check coloured in by hand (slightly rounded, a little uneven), still.
	for gx in range(-6, 6):
		for gy in range(-6, 6):
			if (gx + gy) % 2 == 0:
				var q := CENTRE + Vector2(gx * 90.0 + 45.0, gy * 90.0 + 45.0)
				if q.distance_to(CENTRE) < TABLE_R - 70.0:
					var h := 40.0 + 1.5 * sin(gx * 2.3 + gy * 1.7)
					Things._soft_poly(cv, PackedVector2Array([q + Vector2(-h, -h), q + Vector2(h, -h), q + Vector2(h, h),
						q + Vector2(-h, h)]), 9.0, lk["tile"])
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	cv.draw_arc(CENTRE, TABLE_R - 24.0, 0, TAU, 160, Color(THEME, 0.55), 4.0)   # world 1's sky blue, inside the rim
	# A worktop under each cook: a warm wooden edge, a cream top, a soft shadow on the floor. 3 or 4 kids: one round
	# counter under the whole shared kitchen.
	if many:
		_draw_counter(lk)
	else:
		for side in [RULE_AT, ROBOT_AT]:
			_draw_worktop(CENTRE + side, lk)
	# The pantry: a wooden shelf along the top and bottom edge (or one at each kid's edge), with its bins.
	for s in shelf_spans():
		_draw_shelf(deg_to_rad(s[0]), deg_to_rad(s[1] - s[0]))
	if Players.count <= 2:   # (with 3 or 4 kids, their shelves sit where these are)
		_draw_kitchen_bits()
	# The bell's shadow (it never moves) and the round dots (they change only when a round starts or is won).
	# Nothing else is drawn where they are, so they can sit under the live drawing.
	cv.draw_circle(CENTRE + Vector2(0, 5), BELL_R, Color(0, 0, 0, 0.08))
	_draw_level_dots()


## The shared kitchen's layout is set in restart() (from the number of kids and their seats), so the scenery follows
## it rather than Players directly: it changes only when a round starts. The round dots change when a round is won.
func _scenery_key() -> Array:
	return super() + [many, bin_r, bin_angles.duplicate(), round_i, phase == Phase.DONE]


## What moves, every frame, over the scenery: the bins and what is in them, the recipe card, the plates, the rule
## cook, the robot's remembered sandwiches, the bell and the ripples. Each is one picture a frame (Stamp), keyed by
## what it shows.
var _early_pantry: Array = []   # the pantry whose ingredient card pictures were queued (see early_cards)


func _draw() -> void:
	if pantry != _early_pantry:
		# Every ingredient in the pantry, as a card, made as the pantry is filled: one taken from a bin for the first
		# time was made then, during play (a missed frame on the table, 29 Dec 2026).
		_early_pantry = pantry.duplicate()
		var cards := []
		for kind in pantry:
			var c := IngredientCard.new()
			c.item = make_item(kind)
			cards.append(c)
		early_cards(cards)
	make_early_pics()
	for i in bin_angles.size():
		_draw_bin(i)
	if job:
		_draw_ticket()
		_draw_plate(plate_pos(true), [], false)   # the customer's plate
		_draw_plate(plate_pos(false), robot_plate if dish_out == null else [], false)
		_draw_customer()
	else:
		_draw_card()
		_draw_plate(show_pos(), show_plate, true)
		_draw_plate(plate_pos(true), rule_plate, false)
		_draw_plate(plate_pos(false), robot_plate, false)
		_draw_rule_cook(LOOKS[look])
	for i in learner.shown.size():
		_draw_small_sandwich(memory_pos(i), learner.shown[i])
	_draw_bell()
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## The job's order ticket, where the robot's teaching plate is in rounds 1 to 3: a paper slip with two slots, each
## showing the filling asked for (or a dotted ring).
func _draw_ticket() -> void:
	var p := show_pos()
	_kstamp("rules ticket", Vector2(84, 46), _paint_ticket, p, 0.0, ks)
	for i in 2:
		var w := sin(ticket_wobble[i] * 24.0) * 0.25 * minf(ticket_wobble[i], 1.0)
		_kstamp("rules slot %s" % ticket[i], Vector2(SLOT_R + 4.0, SLOT_R + 4.0), _paint_slot.bind(ticket[i]),
			slot_pos(i), w, ks)


func _paint_ticket() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-80, -36), Vector2(80, -36), Vector2(80, 42), Vector2(-80, 42)]),
		10.0, Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-80, -40), Vector2(80, -40), Vector2(80, 38), Vector2(-80, 38)]),
		10.0, Color("fffaf2"))
	# A tiny robot face in the corner: this slip is what you ask the robot for.
	cv.draw_circle(Vector2(-68, -28), 9.0, Color("9cc9e8"))
	for sx in [-3.5, 3.5]:
		cv.draw_circle(Vector2(-68 + sx, -29), 1.8, Color("4d3a2c"))
	cv.draw_line(Vector2(0, -30), Vector2(0, 30), Color("e6d8c3"), 2.0)


func _paint_slot(kind: String) -> void:
	if kind == "":
		for j in 12:
			var a := j * TAU / 12.0
			cv.draw_arc(Vector2.ZERO, SLOT_R - 3.0, a, a + TAU / 24.0, 4, Color("b8a58c"), 3.0)
		return
	cv.draw_circle(Vector2.ZERO, SLOT_R, Color("f3e6d0"))
	Ingredients.draw(cv, kind, Vector2(0, 2), 21.0)


## The customer, gliding in (or out) from the table edge behind them, and their wish bubble above.
func _draw_customer() -> void:
	if cust_state == "" or served >= orders.size():
		return
	var k := 1.0
	if cust_state == "walk":
		k = clampf(cust_t / WALK_SECONDS, 0.0, 1.0)
	elif cust_state == "leave":
		k = 1.0 - clampf(cust_t / WALK_SECONDS, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	var home := cust_pos()
	var out_dir := (home - CENTRE).normalized() if home.distance_to(CENTRE) > 1.0 else Vector2.LEFT
	var at := home + out_dir * 130.0 * ks * (1.0 - k)
	var mood := "happy" if cust_state in ["happy", "leave"] else ("unsure" if cust_state == "unsure" else "wait")
	var shake := sin(cust_t * 14.0) * 0.12 * (1.0 - clampf(cust_t / 0.6, 0.0, 1.0)) if mood == "unsure" else 0.0
	var col: Color = cust_cols[served % cust_cols.size()]
	Stamp.draw(cv, "rules customer %s %s" % [col.to_html(), mood], Vector2(66, 92),
		_stamp_paint.bind(_paint_customer.bind(col, mood)), at, shake, Color(1, 1, 1, k), Vector2.ONE * ks)
	if cust_state in ["wait", "unsure", "walk"]:
		var w := sin(order_wobble * 20.0) * 0.12 * minf(order_wobble, 1.0)
		Stamp.draw(cv, "rules order %s" % [orders[served]], Vector2(88, 62),
			_stamp_paint.bind(_paint_order.bind(orders[served].duplicate())), order_pos(), w, Color(1, 1, 1, k),
			Vector2.ONE * ks)


## A customer: a soft round critter with little feet and a happy face (beaming with rosy cheeks and a heart when
## served; a small "?" and a wavy mouth when handed something else).
func _paint_customer(col: Color, mood: String) -> void:
	var ink := Color("4d3a2c")
	Items._ellipse(cv, Vector2(0, 58), 46.0, 12.0, Color(0, 0, 0, 0.08))
	for sx in [-20.0, 20.0]:
		Items._ellipse(cv, Vector2(sx, 52), 13.0, 8.0, col.darkened(0.15))
	cv.draw_circle(Vector2(0, 8), 50.0, col)
	cv.draw_circle(Vector2(-16, -10), 14.0, Color(1, 1, 1, 0.25))
	for sx in [-17.0, 17.0]:
		cv.draw_circle(Vector2(sx, 2), 6.0, ink)
		cv.draw_circle(Vector2(sx + 2, 0), 2.0, Color.WHITE)
	match mood:
		"happy":
			cv.draw_arc(Vector2(0, 14), 16.0, 0.2, PI - 0.2, 16, ink, 4.0)
			for sx in [-30.0, 30.0]:
				cv.draw_circle(Vector2(sx, 16), 7.0, Color("f29aa6", 0.8))
			for sx in [-7.0, 7.0]:   # a heart above
				cv.draw_circle(Vector2(sx, -66), 9.0, Color("e85a6a"))
			cv.draw_colored_polygon(PackedVector2Array([Vector2(-15, -63), Vector2(15, -63), Vector2(0, -48)]),
				Color("e85a6a"))
		"unsure":
			var pts := PackedVector2Array()
			for j in 9:
				pts.append(Vector2(-12 + j * 3.0, 22 + sin(j * 1.6) * 2.5))
			cv.draw_polyline(pts, ink, 3.0)
			cv.draw_circle(Vector2(0, -62), 15.0, Color("ff9f45"))
			cv.draw_string(ThemeDB.fallback_font, Vector2(-10, -52), "?", HORIZONTAL_ALIGNMENT_CENTER, 20, 26,
				Color.WHITE)
		_:
			cv.draw_arc(Vector2(0, 16), 10.0, 0.3, PI - 0.3, 12, ink, 3.5)


## A customer's wish: a speech cloud with the two fillings they want, its tail pointing down to them.
func _paint_order(want: Array) -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-84, -44), Vector2(84, -44), Vector2(84, 40), Vector2(-84, 40)]),
		22.0, Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-84, -48), Vector2(84, -48), Vector2(84, 36), Vector2(-84, 36)]),
		22.0, Color("fffdf7"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-14, 34), Vector2(14, 34), Vector2(0, 58)]), Color("fffdf7"))
	for i in want.size():
		var x := (i - 0.5) * 2.0 * 40.0
		cv.draw_circle(Vector2(x, -6), 32.0, Color("f3e6d0"))
		Ingredients.draw(cv, want[i], Vector2(x, -4), 24.0)
	cv.draw_string(ThemeDB.fallback_font, Vector2(-8, 4), "+", HORIZONTAL_ALIGNMENT_CENTER, 16, 24, Color("9c8466"))


## A cook's worktop: the same place and size as before (250 x 580), a wooden edge round a cream top, and a few
## soft grain lines on the wood. Still.
func _draw_worktop(at: Vector2, lk: Dictionary) -> void:
	var box := func(hx: float, hy: float, off := Vector2.ZERO) -> PackedVector2Array:
		return PackedVector2Array([at + off + Vector2(-hx, -hy), at + off + Vector2(hx, -hy), at + off + Vector2(hx, hy),
			at + off + Vector2(-hx, hy)])
	Things._soft_poly(cv, box.call(125.0, 290.0, Vector2(0, 8)), 30.0, Color(0.35, 0.3, 0.2, 0.08))
	Things._soft_poly(cv, box.call(125.0, 290.0), 30.0, lk["wood"])
	Things._soft_poly(cv, box.call(111.0, 276.0), 22.0, lk["counter"])
	for k in 3:   # grain on the wooden edge, left and right
		for sx in [-1.0, 1.0]:
			var x: float = sx * (118.0 - k * 2.0)
			var y0 := -250.0 + k * 170.0
			cv.draw_line(at + Vector2(x, y0), at + Vector2(x, y0 + 110.0), lk["wood"].darkened(0.12), 2.0)


## 3 or 4 kids: one round counter, the same wood and cream as the worktops, a soft shadow on the floor. Still.
func _draw_counter(lk: Dictionary) -> void:
	cv.draw_circle(CENTRE + Vector2(0, 8), COUNTER_R, Color(0.35, 0.3, 0.2, 0.08))
	cv.draw_circle(CENTRE, COUNTER_R, lk["wood"])
	cv.draw_circle(CENTRE, COUNTER_R - 14.0, lk["counter"])
	for k in 6:   # a little grain on the wooden edge
		var a := k * TAU / 6.0 + 0.3
		cv.draw_arc(CENTRE, COUNTER_R - 7.0, a, a + 0.35, 10, lk["wood"].darkened(0.12), 2.0)


## The wooden shelves, as [from, to] in degrees: one per SHELVES group, 12 degrees past its end bins, split where two
## of its bins are more than SHELF_GAP apart (a kid by a worktop corner gets a piece each side of it).
const SHELF_GAP := 30.0
func shelf_spans() -> Array:
	var out := []
	for shelf in SHELVES[Players.count if SHELVES.has(Players.count) else 1]:
		var angles: Array = shelf.map(func(i): return bin_angles[i])
		angles.sort()
		var a0: float = angles[0]
		for k in range(1, angles.size() + 1):
			if k == angles.size() or angles[k] - angles[k - 1] > SHELF_GAP:
				out.append([a0 - 12.0, angles[k - 1] + 12.0])
				if k < angles.size():
					a0 = angles[k]
	return out


## A wooden pantry shelf along the edge (from a0, span radians), under the bins: planks, a sky-blue lip on the
## inside, a soft shadow and the bracket ends. Still.
func _draw_shelf(a0: float, span: float) -> void:
	var w := BIN_SIZE * 2.4
	cv.draw_arc(CENTRE + Vector2(0, 7), bin_r, a0 - 0.02, a0 + span + 0.02, 40, Color(0.35, 0.3, 0.2, 0.08), w + 10.0)
	cv.draw_arc(CENTRE, bin_r, a0, a0 + span, 40, Color("d4ad80"), w + 6.0)
	cv.draw_arc(CENTRE, bin_r, a0 + 0.02, a0 + span - 0.02, 40, Color("e6caa2"), w - 10.0)
	for rr in [bin_r - w / 6.0, bin_r + w / 6.0]:   # plank lines
		cv.draw_arc(CENTRE, rr, a0 + 0.02, a0 + span - 0.02, 40, Color("d2ab7e"), 2.0)
	cv.draw_arc(CENTRE, bin_r - w / 2.0 - 4.0, a0, a0 + span, 40, THEME, 4.0)   # the lip, towards the middle
	for a in [a0, a0 + span]:   # the shelf's ends
		cv.draw_line(CENTRE + Vector2.from_angle(a) * (bin_r - w / 2.0 - 2.0), CENTRE + Vector2.from_angle(a) * (bin_r + w / 2.0 + 2.0),
			Color("b38b64"), 3.0)


## Two still things by the left edge, where nobody needs to touch: a pot of herbs and a striped tea towel.
func _draw_kitchen_bits() -> void:
	# The herb pot.
	var hp := CENTRE + Vector2.from_angle(deg_to_rad(168.0)) * 425.0
	Items._ellipse(cv, hp + Vector2(0, 26), 26.0, 8.0, Color(0.35, 0.3, 0.2, 0.08))
	for k in 5:   # leaves, a fan of soft ovals
		var a := -PI / 2.0 + (k - 2) * 0.42
		Items._ellipse(cv, hp + Vector2(0, -8) + Vector2.from_angle(a) * 20.0, 11.0, 6.0, Color("8cc084") if k % 2 else Color("6fa866"), a)
	Things._soft_poly(cv, PackedVector2Array([hp + Vector2(-22, -6), hp + Vector2(22, -6), hp + Vector2(16, 26),
		hp + Vector2(-16, 26)]), 5.0, Color("e58f6a"))
	cv.draw_line(hp + Vector2(-22, 2), hp + Vector2(22, 2), Color("cf7a58"), 3.0)
	# The tea towel: white with two sky-blue stripes, folded on the floor.
	var tp := CENTRE + Vector2.from_angle(deg_to_rad(194.0)) * 420.0
	cv.draw_set_transform(tp, 0.12, Vector2.ONE)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-26, -34), Vector2(26, -34), Vector2(26, 34), Vector2(-26, 34)]),
		6.0, Color(0.35, 0.3, 0.2, 0.08))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-26, -38), Vector2(26, -38), Vector2(26, 30), Vector2(-26, 30)]),
		6.0, Color("fffaf2"))
	for y in [-26.0, -18.0, 12.0, 20.0]:
		cv.draw_line(Vector2(-24, y), Vector2(24, y), THEME, 4.0)
	for k in 7:   # a little fringe at both ends
		var x := -21.0 + k * 7.0
		cv.draw_line(Vector2(x, -38), Vector2(x, -45), Color("e6dccb"), 2.5)
		cv.draw_line(Vector2(x, 30), Vector2(x, 37), Color("e6dccb"), 2.5)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A stamp shown at `s` times its size (the shared kitchen is smaller with 3 or 4 kids).
func _kstamp(key: String, half: Vector2, fn: Callable, at: Vector2, rot: float, s: float) -> void:
	Stamp.draw(cv, key, half, _stamp_paint.bind(fn), at, rot, Color.WHITE, Vector2.ONE * s)


## A pantry bin and what is in it: one picture a frame (Stamp), turned to face its kid and wiggling as one piece.
func _draw_bin(i: int) -> void:
	var p := bin_pos(i)
	var w := sin(bin_wobble[i] * 24.0) * 0.2 * minf(bin_wobble[i], 1.0)
	stamp("rules bin %s" % pantry[i], Vector2(BIN_SIZE + 2.0, BIN_SIZE + 6.0), _paint_bin.bind(pantry[i]), p, facing(p) + w)


func _paint_bin(kind: String) -> void:
	cv.draw_circle(Vector2(0, 4), BIN_SIZE, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, BIN_SIZE, Color("fbf3e6"))
	cv.draw_arc(Vector2.ZERO, BIN_SIZE - 3.0, 0, TAU, 32, Color("c9a27a"), 5.0)
	Ingredients.draw(cv, kind, Vector2(0, 2), 26.0)


## The rule cook's recipe card: a paper strip with four steps, each with its number of dots (bottom layer first).
## The paper and each step are one picture a frame (Stamp); a step's picture is keyed by what is written on it.
func _draw_card() -> void:
	var mid := (step_pos(0) + step_pos(LAYERS - 1)) / 2.0
	var rot := 0.0   # the row of steps runs straight across, like a card laid on the counter
	_kstamp("rules card paper", Vector2(150, 64), _paint_card_paper, mid, rot, ks)
	for i in LAYERS:
		var w := sin(step_wobble[i] * 24.0) * 0.25 * minf(step_wobble[i], 1.0)
		_kstamp("rules step %d %s %s" % [i, card[i], i == rule_stuck], Vector2(STEP_R + 4.0, STEP_R + 16.0),
			_paint_step.bind(i, card[i], i == rule_stuck), step_pos(i), rot + w, ks)


func _paint_card_paper() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-150, -44), Vector2(150, -44), Vector2(150, 64), Vector2(-150, 64)]),
		10.0, Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-150, -48), Vector2(150, -48), Vector2(150, 58), Vector2(-150, 58)]),
		10.0, Color("fffaf2"))


func _paint_step(i: int, kind: String, stuck: bool) -> void:
	if kind == "":
		for j in 12:
			var a := j * TAU / 12.0
			cv.draw_arc(Vector2.ZERO, STEP_R - 3.0, a, a + TAU / 24.0, 4, Color("b8a58c"), 3.0)
	else:
		cv.draw_circle(Vector2.ZERO, STEP_R, Color("f3e6d0") if not stuck else Color("ffd9b0"))
		Ingredients.draw(cv, kind, Vector2(0, 2), 22.0)
	for j in i + 1:   # the step's number, as dots under it
		cv.draw_circle(Vector2((j - i / 2.0) * 9.0, STEP_R + 12.0), 3.2, Color("9c8466"))


## A plate with its sandwich layers, bottom first, each a little higher (towards the plate's own top). One picture a
## frame (Stamp), keyed by its layers.
func _draw_plate(p: Vector2, layers: Array, teaching: bool) -> void:
	var w := sin(show_wobble * 24.0) * 0.15 * minf(show_wobble, 1.0) if teaching else 0.0
	_kstamp("rules plate %s %s" % [teaching, layers], Vector2(PLATE_R + 2.0, PLATE_R + 7.0),
		_paint_plate.bind(layers.duplicate(), teaching), p, facing(p) + w, ks)


func _paint_plate(layers: Array, teaching: bool) -> void:
	cv.draw_circle(Vector2(0, 5), PLATE_R, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, PLATE_R, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, PLATE_R - 8.0, 0, TAU, 40, Color("9cc9e8") if teaching else Color("e6d8c3"), 4.0)
	if teaching and layers.is_empty():
		for j in LAYERS:   # four dotted spots: four layers make a sandwich
			cv.draw_arc(Vector2(0, 16 - j * 10.0), 12.0, 0, TAU, 12, Color("c9b8a4"), 2.0)
	for j in layers.size():
		Ingredients.draw(cv, layers[j], Vector2(0, 21 - j * 14.0), 27.0)


## One of the robot's remembered sandwiches: one picture a frame (Stamp), keyed by its layers.
func _draw_small_sandwich(p: Vector2, layers: Array) -> void:
	_kstamp("rules memory %s" % [layers], Vector2(36, 36), _paint_small_sandwich.bind(layers.duplicate()), p,
		facing(p) if Players.count < 3 else 0.0, 1.0 if Players.count < 3 else 0.58)


func _paint_small_sandwich(layers: Array) -> void:
	cv.draw_circle(Vector2.ZERO, 34.0, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, 34.0, 0, TAU, 32, Color("8cc084"), 3.0)
	for j in layers.size():
		Ingredients.draw(cv, layers[j], Vector2(0, 9 - j * 6.0), 16.0)


## The rule cook: a little kitchen machine with a chef's hat and a screen. It shakes and shows "?" when stuck.
## One picture a frame (Stamp), keyed by its colours and what its screen shows.
func _draw_rule_cook(lk: Dictionary) -> void:
	var p := kit(RULE_AT)
	var shake := sin(rule_shake * 50.0) * 6.0 * minf(rule_shake, 1.0)
	# Its screen: "?" when stuck, the steps done (dots) while cooking, or a line.
	var screen := -2 if rule_stuck >= 0 else (mini(cook_step, LAYERS) if phase == Phase.COOK else -1)
	var body: Color = lk["rule"]
	var dark: Color = lk["rule_dark"]
	_kstamp("rules cook %s %s %d" % [body.to_html(), dark.to_html(), screen], Vector2(62, 99),
		_paint_rule_cook.bind(body, dark, screen), p + Vector2(shake, 0), facing(p), ks)


func _paint_rule_cook(body: Color, dark: Color, screen: int) -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-60, -48), Vector2(60, -48), Vector2(60, 62), Vector2(-60, 62)]),
		14.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-60, -54), Vector2(60, -54), Vector2(60, 56), Vector2(-60, 56)]),
		14.0, body)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-60, 30), Vector2(60, 30), Vector2(60, 56), Vector2(-60, 56)]),
		10.0, dark)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-40, -36), Vector2(40, -36), Vector2(40, 18), Vector2(-40, 18)]),
		8.0, Color("4a3b33"))
	# Its chef's hat.
	cv.draw_rect(Rect2(-30, -72, 60, 18), Color("fffaf2"))
	for x in [-20.0, 0.0, 20.0]:
		cv.draw_circle(Vector2(x, -80), 17.0, Color("fffaf2"))
	if screen == -2:
		cv.draw_string(ThemeDB.fallback_font, Vector2(-20, 6), "?", HORIZONTAL_ALIGNMENT_CENTER, 40, 40, Color("ff9f45"))
	elif screen >= 0:
		for j in screen:
			cv.draw_circle(Vector2(-24 + j * 16.0, -8), 5.0, Color("8cc084"))
	else:
		cv.draw_line(Vector2(-26, -8), Vector2(26, -8), Color(1, 1, 1, 0.3), 4.0)


## Which round this is (easy, medium, hard): dots above and below the bell, between the worktops, so both sides of
## the table see them (filled = played), as in the other games (PlayLevel.draw_level_dots).
func _draw_level_dots() -> void:
	for side in [-1.0, 1.0]:
		for i in LEVELS.size():
			var r := MANY_DOTS_R if many else LEVEL_DOTS_R
			var a: float = (PI / 2.0 if side > 0 else -PI / 2.0) + (i - (LEVELS.size() - 1) / 2.0) * (21.0 / r) * side
			var p: Vector2 = CENTRE + Vector2.from_angle(a) * r
			var played := i < round_i or (i == round_i and phase == Phase.DONE)
			var is_top := i == LEVELS.size() - 1   # the top stage: a little bigger, star-gold (as PlayLevel)
			var dr := 9.0 if is_top else 7.0
			var on := Color("f2b632") if is_top else Color("6fa866")
			cv.draw_circle(p, dr, on if played or (is_top and round_i == i) else Color(0.42, 0.35, 0.31, 0.22))
			if i == round_i and not played:
				cv.draw_arc(p, dr + 3.0, 0, TAU, 20, Color(0.42, 0.35, 0.31, 0.5), 2.5)


## The bell in the middle: tap it to cook. Yellow-topped when everything is ready. One picture a frame (Stamp), keyed
## by whether it is ready; its shadow is in the scenery.
func _draw_bell() -> void:
	var w := sin(bell_wobble * 20.0) * 0.2 * minf(bell_wobble, 1.0) + sin(bell_ring * 30.0) * 0.12 * minf(bell_ring, 1.0)
	var ready := (cust_here() if job else all_set()) and (phase == Phase.SETUP or phase == Phase.RESULTS)
	stamp("rules bell %s" % ready, Vector2(BELL_R, BELL_R), _paint_bell.bind(ready), CENTRE, w)


func _paint_bell(ready: bool) -> void:
	cv.draw_circle(Vector2.ZERO, BELL_R, Color("e0bf94"))
	cv.draw_circle(Vector2.ZERO, BELL_R - 10.0, Color("f5c242") if ready else Color("d9c8b0"))
	cv.draw_circle(Vector2.ZERO, 10.0, Color("c98f58"))
	cv.draw_circle(Vector2(-12, -12), 6.0, Color(1, 1, 1, 0.35))
