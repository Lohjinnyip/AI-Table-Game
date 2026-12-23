extends BeltLevel
## World 3: "Find the clues" (patterns and features), as a busy board of bugs.
##
## Each round has a bug to find (a ladybird, a bee, a snail). Eight bugs lie on the table, and the robot sorts them
## all the time: the ones it thinks are that bug on the left (the green side, its picture on the sign), the rest on
## the right (the pink side, the picture crossed out). It only looks at the clues switched on, on the two switch
## boards (top and bottom edge, linked): colour, spots, stripes, wings, legs and shell.
##
## Flip:   tap a switch. The robot thinks, and the bugs slide to their new sides straight away (Pok Pok: every
##         touch does something you can see). Bugs on the wrong side show a "?".
## Solve:  every bug on its right side. In each round colour misleads (the robot has only seen the bug in one
##         colour and the others in another), so it has to be switched off, and a clue that really differs
##         switched on: spots or shell for ladybirds, wings or stripes for bees, shell or wings for snails.
## Help:   after a while without progress, the switch that would help most wiggles. No timers, no fail screens.
## Done:   the robot dances and its memory parades, then the next round.
##
## The bugs are the art session's pieces (scripts/things.gd, set "bugs"); Items forwards them there.
##
## A new puzzle every time (the user, 23 Dec 2026: "make each level randomize for their challenges and increase their
## difficulty by level"): make_round() picks the bugs and their colours at random and keeps a round only if judge()
## says it is fair (some mix of switches gets every bug right, and no mix with colour on does). Harder each round:
##   round 1: 6 bugs, one clue on its own solves it, colour fools the robot on 2 of them;
##   round 2: 8 bugs, colour fools it on half of them;
##   round 3: 8 bugs of three kinds, and no clue works alone: kids need two clues together.
## `fixed = true` (set before the level is added) plays the three hand-made ROUNDS below instead, for the checks.

## Each round: the bug to find, what the robot has seen (that bug, and other bugs), and the eight bugs it sorts.
## "kind:colour" gives a bug its own colour. Checked with the real learner for every mix of switches: with every
## switch on the robot still gets some wrong; every mix that gets all eight right has colour off.
const ROUNDS := [
	{"target": "ladybird", "yes": ["ladybird", "ladybird", "ladybird"], "nots": ["beetle", "beetle", "beetle"],
		"bugs": ["ladybird", "ladybird:6f8fc4", "ladybird:8fbfe0", "ladybird:df5454", "beetle", "beetle:df5454",
			"beetle:e9684b", "beetle:6f8fc4"]},
	{"target": "bee", "yes": ["bee", "bee", "bee"], "nots": ["caterpillar:8fbfe0", "caterpillar:8fbfe0", "caterpillar:8fbfe0"],
		"bugs": ["bee", "bee:8fbfe0", "bee:9cc9e8", "bee:f5c242", "caterpillar:8fbfe0", "caterpillar:f5c242",
			"caterpillar:f7d46b", "caterpillar:9cc9e8"]},
	{"target": "snail", "yes": ["snail:f2a649", "snail:f2a649", "snail:f2a649"], "nots": ["butterfly", "butterfly", "butterfly"],
		"bugs": ["snail:f2a649", "snail:9cc9e8", "snail:8fbfe0", "snail:f08a4b", "butterfly", "butterfly:f2a649",
			"butterfly:f08a4b", "butterfly:9cc9e8"]},
]
const START_ON := ["colour"]      # the robot starts out looking only at colour
const BUGS_IN := [6, 8, 8]        # how many bugs lie on the table in each round of a random game
const MAKE_TRIES := 300           # random rounds tried before falling back to the hand-made one

const SWITCH_R := 465.0           # the two switch boards, along the top and bottom edge
const SWITCH_STEP := 14.0         # degrees between switches
const SWITCH_SIZE := 40.0
const BOARD_ANGLES := [-90.0, 90.0]
const CARD_SCALE := 0.8
## Where sorted bugs lie on each side: an inner row and an outer row, 4 each (all 8 can end up on one side).
const ROWS := [[250.0, [-36.0, -12.0, 12.0, 36.0]], [385.0, [-33.0, -11.0, 11.0, 33.0]]]
const SIGN_R := 470.0
const HINT_AFTER := 12.0
const HINT_EVERY := 5.0
const DONE_SECONDS := 8.0

## One still look per round (one theme per world, README section 3): a bug explorer's desk. A round sheet of
## field-notebook paper lies on the desk, with two explorer's things on it, above and below the robot.
## desk/paper/marks: the desk, the paper and its faint printing (0 squares, 1 dots, 2 lines).
## tool/plant: the two things on the paper (a plant is a Things kind from the "plants" set).
const LOOKS := [
	{"board": Color("e7cfa8"), "plate": Color("fbf0dc"), "desk": Color("cfa679"), "paper": Color("fbf4e6"),
		"marks": Color("ede3d4"), "tool": "magnifier", "plant": "roundleaf"},
	{"board": Color("cfe0c6"), "plate": Color("f6faef"), "desk": Color("a9c79c"), "paper": Color("f8faf0"),
		"marks": Color("d6e3cb"), "tool": "pencil", "plant": "longleaf"},
	{"board": Color("ddd2e8"), "plate": Color("faf6fd"), "desk": Color("cdc0e0"), "paper": Color("fcf8fd"),
		"marks": Color("e3daee"), "tool": "jar", "plant": "daisy"},
]
const PAPER_R := 458.0          # just past the side bands, so they stay on the paper
const PROP_R := 300.0             # the explorer's things, straight above and below the robot (no cards go there)

## For the voice line later (no words on screen).
const TEXT := {
	"en": {"learned": "The robot found the clue that really matters!"},
	"ms": {"learned": "Robot jumpa petunjuk yang betul-betul penting!"},
	"zh": {"learned": "机器人找到了真正重要的线索！"},
}

enum Phase { SORT, DONE }

var phase := Phase.SORT
var round_i := -1
var learner := ClueLearner.new()
var robot: Robot
var bugs: Array[Card] = []
var fixed := false                # true: play the hand-made ROUNDS (the checks set it before adding the level)
## This round: {"target", "yes": items the robot has seen as the bug, "nots": the other bugs it has seen,
## "bugs": the items on the table, "sign": the colour the robot saw the bug in (its picture on the signs)}.
var cur := {}
var switch_wobble := {}           # clue -> seconds of wiggle left
var flips := 0
var best := 0                     # the best score so far this round (for the hint timer)
var since_progress := 0.0
var hint_time := 0.0


func _ready() -> void:
	super()
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())
	robot = Robot.new()
	robot.position = CENTRE
	robot.learner = learner
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	restart()


## One bug from "kind" or "kind:colour". Its "apple" says whether it is the round's bug to find (the shared code
## calls the yes side "apple").
static func make_item(spec: String, target: String) -> Dictionary:
	var parts := spec.split(":")
	var it := Items.make(parts[0])
	if parts.size() > 1:
		it["colour"] = Color(parts[1])
	it["apple"] = parts[0] == target
	return it


## One bug of `kind` painted `colour`.
static func bug(kind: String, colour: Color, target: String) -> Dictionary:
	var it := Items.make(kind)
	it["colour"] = colour
	it["apple"] = kind == target
	return it


func target() -> String:
	return cur.get("target", "")


## Hand-made round `i` (ROUNDS), as items.
static func fixed_round(i: int) -> Dictionary:
	var r: Dictionary = ROUNDS[i]
	var t: String = r["target"]
	var out := {"target": t, "yes": [], "nots": [], "bugs": []}
	for key in ["yes", "nots", "bugs"]:
		for sp in r[key]:
			out[key].append(make_item(sp, t))
	var first: String = r["yes"][0]
	out["sign"] = Color(first.split(":")[1]) if first.contains(":") else Things.KINDS[t]["colour"]
	return out


## The robot's score for every mix of switches (mask bit b = ClueLearner.CLUES[b] on), for a round's items.
static func judge(r: Dictionary) -> Array[int]:
	var l := ClueLearner.new()
	for it in r["yes"]:
		l.add(it, true)
	for it in r["nots"]:
		l.add(it, false)
	var out: Array[int] = []
	for mask in 1 << ClueLearner.CLUES.size():
		l.on = {}
		for b in ClueLearner.CLUES.size():
			if mask & (1 << b):
				l.on[ClueLearner.CLUES[b]] = true
		var n := 0
		for it in r["bugs"]:
			if l.predict(it)["label"] == it["apple"]:
				n += 1
		out.append(n)
	return out


## Whether a round is a fair puzzle at difficulty `level_i` (0, 1, 2); see the header.
static func fair(r: Dictionary, level_i: int) -> bool:
	var scores := judge(r)
	var n: int = r["bugs"].size()
	var colour_bit := 1 << ClueLearner.CLUES.find("colour")
	var perfect := false
	var one_clue := false     # a single clue (colour off) gets every bug right
	var two_clues := false    # two clues together (colour off) get every bug right
	for mask in scores.size():
		var clues_on := 0
		for b in ClueLearner.CLUES.size():
			if mask & (1 << b):
				clues_on += 1
		if mask & colour_bit:
			if scores[mask] >= n:
				return false      # colour must never be part of a right answer
		elif scores[mask] == n:
			perfect = true
			if clues_on <= 1:
				one_clue = true
			elif clues_on == 2:
				two_clues = true
	var start: int = scores[colour_bit]   # only colour on, as every round starts
	if not perfect:
		return false
	match level_i:
		0:
			return one_clue and start <= n - 2
		1:
			return start * 2 <= n
		_:
			return not one_clue and two_clues and start * 2 <= n


## A random fair round at difficulty `level_i`, from the whole bug set; the hand-made round if none is found.
static func make_round(level_i: int) -> Dictionary:
	var kinds: Array = Things.SETS["bugs"].duplicate()
	var paints: Array[Color] = []
	for k in kinds:
		paints.append(Things.KINDS[k]["colour"])
	for attempt in MAKE_TRIES:
		kinds.shuffle()
		paints.shuffle()
		var t: String = kinds[0]
		var c_t: Color = paints[0]
		var c_d := _far_paint(paints, c_t)
		var c_t2 := _near_paint(paints, c_t, [c_d])
		var c_d2 := _near_paint(paints, c_d, [c_t, c_t2])
		var r := {"target": t, "sign": c_t, "yes": [], "nots": [], "bugs": []}
		for i in 3:
			r["yes"].append(bug(t, c_t, t))
		var looks: Array = []   # [kind, colour] of the bugs on the table
		match level_i:
			0:
				var d: String = kinds[1]
				for i in 3:
					r["nots"].append(bug(d, c_d, t))
				looks = [[t, c_t], [t, c_t], [t, c_d], [d, c_d], [d, c_d], [d, c_t]]
			1:
				var d: String = kinds[1]
				for i in 3:
					r["nots"].append(bug(d, c_d, t))
				looks = [[t, c_t], [t, c_t2], [t, c_d], [t, c_d2], [d, c_d], [d, c_d2], [d, c_t], [d, c_t2]]
			_:
				var d1: String = kinds[1]
				var d2: String = kinds[2]
				for d in [d1, d1, d2, d2]:
					r["nots"].append(bug(d, c_d, t))
				looks = [[t, c_t], [t, c_t2], [t, c_d], [t, c_d2], [d1, c_d], [d1, c_t], [d2, c_d2], [d2, c_t2]]
		for lk in looks:
			r["bugs"].append(bug(lk[0], lk[1], t))
		if fair(r, level_i):
			r["tries"] = attempt + 1   # for the checks: how hard a fair round was to find
			return r
	return fixed_round(level_i % ROUNDS.size())


static func _paint_gap(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


## A paint clearly different from `c` (the first one far enough, paints are shuffled).
static func _far_paint(paints: Array[Color], c: Color) -> Color:
	for p in paints:
		if _paint_gap(p, c) > 0.35:
			return p
	return paints[1]


## The paint closest to `c` that is not `c` itself or one of `avoid`.
static func _near_paint(paints: Array[Color], c: Color, avoid: Array) -> Color:
	var best := c
	var best_gap := INF
	for p in paints:
		var g := _paint_gap(p, c)
		if g < 0.01 or avoid.any(func(a): return _paint_gap(a, p) < 0.01):
			continue
		if g < best_gap:
			best_gap = g
			best = p
	return best


func restart() -> void:
	round_id += 1
	round_i = (round_i + 1) % ROUNDS.size()
	look = round_i % LOOKS.size()
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	cur = fixed_round(round_i) if fixed else make_round(round_i)
	learner.clear()
	for it in cur["yes"]:
		learner.add(it, true)
	for it in cur["nots"]:
		learner.add(it, false)
	learner.on = {}
	for c in START_ON:
		learner.on[c] = true
	switch_wobble = {}
	bugs.clear()
	var order: Array = cur["bugs"].duplicate()
	order.shuffle()
	for it in order:
		var c := _new_card(it, CENTRE)
		c.state = "test"
		c.scale = Vector2.ONE * 0.2
		c.target_scale = CARD_SCALE
		c.follow = 5.0
		bugs.append(c)
	phase = Phase.SORT
	phase_time = 0.0
	flips = 0
	best = score()
	since_progress = 0.0
	hint_time = 0.0
	robot.highlight = -1
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	_resort()


# ---------------------------------------------------------------- places

func switch_pos(board: int, i: int) -> Vector2:
	var a: float = BOARD_ANGLES[board] + (i - (ClueLearner.CLUES.size() - 1) / 2.0) * SWITCH_STEP
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * SWITCH_R


## Which switch is at `p`: its clue name, or "".
func switch_at(p: Vector2) -> String:
	for b in BOARD_ANGLES.size():
		for i in ClueLearner.CLUES.size():
			if p.distance_to(switch_pos(b, i)) <= SWITCH_SIZE + 10.0:
				return ClueLearner.CLUES[i]
	return ""


## Place `n` on the apple side (left) or the other side (right).
func side_pos(apple: bool, n: int) -> Vector2:
	var row: Array = ROWS[n / 4]
	var a: float = (180.0 if apple else 0.0) + float(row[1][n % 4]) * (-1.0 if apple else 1.0)
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * float(row[0])


func sign_pos(apple: bool) -> Vector2:
	return CENTRE + Vector2(-SIGN_R if apple else SIGN_R, 0)


# ---------------------------------------------------------------- sorting

## How many bugs the robot puts on their right side with the clues switched on now.
func score() -> int:
	var n := 0
	for c in bugs:
		if learner.predict(c.item)["label"] == c.item["apple"]:
			n += 1
	return n


## Every bug slides to the side the robot now thinks it belongs to; wrong ones show a "?".
func _resort() -> void:
	var counts := {true: 0, false: 0}
	for c in bugs:
		var apple: bool = learner.predict(c.item)["label"]
		var to := side_pos(apple, counts[apple])
		counts[apple] += 1
		c.target_pos = to
		c.target_rot = facing(to)
		c.question = apple != c.item["apple"]


func flip(clue: String) -> void:
	learner.on[clue] = not learner.on.get(clue, false)
	flips += 1
	switch_wobble[clue] = 0.0
	Sfx.play("pop", 1.1 if learner.on[clue] else 0.85)
	robot.set_mood("think", 0.5)
	_resort()
	var s := score()
	if s > best:
		best = s
		since_progress = 0.0
	if s == bugs.size() and phase == Phase.SORT:
		phase = Phase.DONE
		phase_time = 0.0
		robot.set_mood("dance", 3.0)
		robot.celebrate = true
		for c in bugs:
			c.glow = 1.5


## The switch that would put the most bugs right if flipped now ("" if none would help).
func best_flip() -> String:
	var now := score()
	var pick := ""
	var pick_score := now
	for clue in ClueLearner.CLUES:
		learner.on[clue] = not learner.on.get(clue, false)
		var s := score()
		learner.on[clue] = not learner.on[clue]
		if s > pick_score:
			pick_score = s
			pick = clue
	return pick


# ---------------------------------------------------------------- hooks

func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		if phase == Phase.DONE and phase_time > 2.0:
			_done()
		return true
	var clue := switch_at(p)
	if clue != "":
		flip(clue)
		return true
	return false


func _has_progress() -> bool:
	return flips > 0


func _step(delta: float) -> void:
	for k in switch_wobble.keys():
		switch_wobble[k] = maxf(0.0, switch_wobble[k] - delta)
	match phase:
		Phase.SORT:
			since_progress += delta
			hint_time += delta
			if since_progress > HINT_AFTER and hint_time > HINT_EVERY:
				hint_time = 0.0
				var clue := best_flip()
				if clue == "":
					# No single flip helps (two are needed): point at colour first, then any clue that's off.
					clue = "colour" if learner.on.get("colour", false) else ""
				if clue != "":
					switch_wobble[clue] = 0.8
		Phase.DONE:
			if phase_time > DONE_SECONDS:
				_done()


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var lk: Dictionary = LOOKS[look]
	# The desk, with soft plank lines, and its wooden rim.
	draw_circle(CENTRE, TABLE_R, lk["desk"])
	var y := -TABLE_R + 70.0
	while y < TABLE_R:
		var w := sqrt(TABLE_R * TABLE_R - y * y)
		draw_line(CENTRE + Vector2(-w, y), CENTRE + Vector2(w, y), Color(lk["desk"]).darkened(0.07), 3.0)
		y += 78.0
	for i in 48:
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	# The field-notebook paper: a soft shadow, the sheet, and its faint printing.
	draw_circle(CENTRE + Vector2(0, 6), PAPER_R, Color(0, 0, 0, 0.07))
	draw_circle(CENTRE, PAPER_R, lk["paper"])
	_draw_marks(lk)
	# The two sides: the bug to find (left, green) and the rest (right, pink), each a soft band with its sign at the edge.
	draw_arc(CENTRE, 318.0, deg_to_rad(126.0), deg_to_rad(234.0), 48, Color("6fa866", 0.13), 270.0)
	draw_arc(CENTRE, 318.0, deg_to_rad(-54.0), deg_to_rad(54.0), 48, Color("e27d8c", 0.13), 270.0)
	for apple in [true, false]:
		var sp := sign_pos(apple)
		draw_circle(sp + Vector2(0, 4), 42.0, Color(0, 0, 0, 0.08))
		draw_circle(sp, 40.0, Color("fbf0dc"))
		draw_arc(sp, 40.0, 0, TAU, 40, Color("6fa866") if apple else Color("e27d8c"), 6.0)
		_draw_target_sign(sp, 0.62, apple)
	# The explorer's things: a tool above the robot and a plant below, each facing the kids nearest to it.
	for b in 2:
		var p := CENTRE + Vector2(0, -PROP_R if b == 0 else PROP_R)
		draw_set_transform(p, facing(p), Vector2.ONE)
		if b == 0:
			_draw_tool(lk["tool"])
		else:
			var plant: String = lk["plant"]
			Things.draw(self, {"kind": plant, "colour": Things.KINDS[plant]["colour"], "size": 1.0}, Vector2.ZERO, 50.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The switch boards: wooden planks with a soft shadow, edges and a screw at each corner.
	for b in BOARD_ANGLES.size():
		var a := deg_to_rad(BOARD_ANGLES[b])
		var half := deg_to_rad(SWITCH_STEP * 3.0 + 1.0)
		var edge: Color = Color(lk["board"]).darkened(0.12)
		draw_arc(CENTRE + Vector2(0, 5), SWITCH_R, a - half, a + half, 32, Color(0, 0, 0, 0.08), 104.0)
		draw_arc(CENTRE, SWITCH_R, a - half, a + half, 32, lk["board"], 104.0)
		draw_arc(CENTRE, SWITCH_R - 49.0, a - half, a + half, 32, edge, 5.0)
		draw_arc(CENTRE, SWITCH_R + 49.0, a - half, a + half, 32, edge, 5.0)
		for s in [-1.0, 1.0]:
			for dr in [-34.0, 34.0]:
				var sc: Vector2 = CENTRE + Vector2.from_angle(a + s * (half - 0.022)) * (SWITCH_R + dr)
				draw_circle(sc, 6.0, edge)
				draw_line(sc + Vector2(-3.5, -3.5), sc + Vector2(3.5, 3.5), edge.darkened(0.25), 2.0)
		for i in ClueLearner.CLUES.size():
			_draw_switch(switch_pos(b, i), ClueLearner.CLUES[i], lk)
	for r in ripples:
		var k: float = r[1] / 0.6
		draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## One switch: a round plate with its clue's picture, and a toggle that is up and green when on, down and grey
## when off. It wiggles as a hint.
func _draw_switch(p: Vector2, clue: String, lk: Dictionary) -> void:
	var on: bool = learner.on.get(clue, false)
	var w: float = switch_wobble.get(clue, 0.0)
	draw_circle(p + Vector2(0, 4), SWITCH_SIZE, Color(0, 0, 0, 0.09))   # a soft shadow
	draw_set_transform(p, facing(p) + sin(w * 24.0) * 0.2 * minf(w, 1.0), Vector2.ONE)
	draw_circle(Vector2.ZERO, SWITCH_SIZE, lk["plate"])
	draw_arc(Vector2.ZERO, SWITCH_SIZE - 3.0, 0, TAU, 40, Color("6fa866") if on else Color("cbb89f"), 6.0)
	# The toggle: a little knob at the bottom (towards the player), up when on.
	var knob := Vector2(0, 22) if not on else Vector2(0, 12)
	draw_line(Vector2(0, 30), knob, Color("a9795a"), 5.0)
	draw_circle(knob, 7.0, Color("6fa866") if on else Color("b8a58c"))
	# The clue's picture, at the top of the plate.
	var c := Vector2(0, -10)
	var ink := Color("6b5a50")
	match clue:
		"colour":
			draw_circle(c + Vector2(-12, 4), 8.0, Color("df5454"))
			draw_circle(c + Vector2(12, 4), 8.0, Color("9cc9e8"))
			draw_circle(c + Vector2(0, -8), 8.0, Color("f7d46b"))
		"spots":
			draw_circle(c, 14.0, Color("e8d8c0"))
			for q in [Vector2(-6, -5), Vector2(6, -4), Vector2(-4, 6), Vector2(7, 6)]:
				draw_circle(c + q, 3.5, ink)
		"stripes":
			draw_circle(c, 14.0, Color("f5c242"))
			for x in [-6.0, 5.0]:   # stripes that stay inside the round
				var h: float = sqrt(14.0 * 14.0 - x * x) - 2.0
				draw_line(c + Vector2(x, -h), c + Vector2(x, h), ink, 5.0)
		"wings":
			Items._ellipse(self, c + Vector2(-8, -2), 9.0, 12.0, Color("9cc9e8"), -0.5)
			Items._ellipse(self, c + Vector2(8, -2), 9.0, 12.0, Color("9cc9e8"), 0.5)
			draw_line(c + Vector2(0, -10), c + Vector2(0, 12), ink, 4.0)
		"legs":
			draw_circle(c, 7.0, ink)
			for s in [-1.0, 1.0]:
				for y in [-6.0, 0.0, 6.0]:
					draw_line(c + Vector2(5 * s, y), c + Vector2(15 * s, y + 4.0), ink, 3.0)
		"shell":
			draw_circle(c, 14.0, Color("e0a27a"))
			var spiral := PackedVector2Array()
			for i in 24:
				var k := i / 23.0
				spiral.append(c + Vector2.from_angle(-PI / 2 + k * TAU * 1.5) * (12.0 - 10.0 * k))
			draw_polyline(spiral, Color("b0764e"), 3.0)
	if not on:
		draw_circle(Vector2.ZERO, SWITCH_SIZE - 6.0, Color(lk["plate"], 0.3))   # an off clue looks a little faded
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The round's bug on a sign: as it is on the yes side, crossed out on the other side.
func _draw_target_sign(p: Vector2, s: float, yes: bool) -> void:
	var k: String = target()
	if k == "":
		return
	Items.draw(self, {"kind": k, "colour": cur.get("sign", Things.KINDS[k]["colour"]), "size": 1.0},
		p + Vector2(0, 2) * s, 40.0 * s)
	if not yes:
		draw_arc(p, 52 * s, 0, TAU, 48, Color("d64545"), 8.0 * s)
		draw_line(p + Vector2(-36, 36) * s, p + Vector2(36, -36) * s, Color("d64545"), 8.0 * s)

## The paper's faint printing, a different one each round: squares, dots or lines.
func _draw_marks(lk: Dictionary) -> void:
	var c: Color = lk["marks"]
	var r := PAPER_R - 26.0
	for k in range(-11, 12):
		var d := k * 40.0
		if absf(d) >= r:
			continue
		var h := sqrt(r * r - d * d)
		match look % 3:
			0:
				draw_line(CENTRE + Vector2(d, -h), CENTRE + Vector2(d, h), c, 2.0)
				draw_line(CENTRE + Vector2(-h, d), CENTRE + Vector2(h, d), c, 2.0)
			1:
				for j in range(-11, 12):
					var q := Vector2(d, j * 40.0)
					if q.length() < r:
						draw_circle(CENTRE + q, 3.0, c)
			2:
				draw_line(CENTRE + Vector2(-h, d), CENTRE + Vector2(h, d), c, 2.0)


## An explorer's tool lying on the paper, drawn round (0, 0) (the caller turns it to face the kids).
func _draw_tool(tool: String) -> void:
	var ink := Color("6b5a50")
	match tool:
		"magnifier":
			draw_line(Vector2(22, 22), Vector2(56, 56), Color("9c7b62"), 13.0)
			draw_circle(Vector2(56, 56), 6.5, Color("9c7b62"))
			draw_circle(Vector2.ZERO, 34.0, Color("dcecf6", 0.85))
			draw_arc(Vector2.ZERO, 34.0, 0, TAU, 40, Color("a8968a"), 8.0)
			draw_arc(Vector2.ZERO, 22.0, PI * 1.05, PI * 1.45, 10, Color(1, 1, 1, 0.8), 5.0)
		"pencil":
			var rot := -0.45
			var body := PackedVector2Array([Vector2(-58, -9), Vector2(34, -9), Vector2(34, 9), Vector2(-58, 9)])
			for i in body.size():
				body[i] = body[i].rotated(rot)
			draw_colored_polygon(body, Color("f5c242"))
			draw_line(Vector2(-58, 0).rotated(rot), Vector2(34, 0).rotated(rot), Color("eeb050"), 3.0)
			draw_colored_polygon(PackedVector2Array([Vector2(34, -9).rotated(rot), Vector2(60, 0).rotated(rot),
				Vector2(34, 9).rotated(rot)]), Color("efd3a8"))
			draw_colored_polygon(PackedVector2Array([Vector2(52, -3).rotated(rot), Vector2(60, 0).rotated(rot),
				Vector2(52, 3).rotated(rot)]), ink)
			draw_colored_polygon(PackedVector2Array([Vector2(-58, -9).rotated(rot), Vector2(-50, -9).rotated(rot),
				Vector2(-50, 9).rotated(rot), Vector2(-58, 9).rotated(rot)]), Color("c9b8a4"))
			draw_circle(Vector2(-62, 0).rotated(rot), 9.0, Color("e8a0b0"))
		"jar":
			Things._soft_poly(self, PackedVector2Array([Vector2(-34, -30), Vector2(34, -30), Vector2(34, 44),
				Vector2(-34, 44)]), 18.0, Color("dcecf6", 0.9))
			Things._soft_poly(self, PackedVector2Array([Vector2(-30, -46), Vector2(30, -46), Vector2(30, -30),
				Vector2(-30, -30)]), 5.0, Color("e0a27a"))   # the lid, sitting on the glass
			draw_rect(Rect2(-28, -32, 56, 14), Color("c9dbe6"))                     # the glass neck under the lid
			for x in [-14.0, 0.0, 14.0]:
				draw_circle(Vector2(x, -39), 2.5, Color("b07d55"))
			Items._ellipse(self, Vector2(-4, 24), 16.0, 7.0, Color("8cc084"), -0.4)   # a leaf inside
			draw_line(Vector2(-22, -14), Vector2(-22, 30), Color(1, 1, 1, 0.75), 5.0)   # the glass shine
