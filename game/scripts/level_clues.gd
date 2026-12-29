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
##   round 3: 8 bugs of three kinds, and no clue works alone: kids need two clues together;
##   top stage (stage 4, then again and again with new bugs; the user, 24 Dec 2026): as round 3, but only one pair
##            of clues gets every bug right, so the kids have to find that one pair (fair(r, 3)).
## After the top stage the game stays there until the house button or 10 minutes without a touch.
## `fixed = true` (set before the level is added) plays the three hand-made ROUNDS below instead, for the checks.
##
## 1 to 4 players (docs/PLAYERS-PLAN.md): the switches are what kids use, so every kid gets their own switch board,
## all linked (a flip on any board flips that clue for everyone). 1 player: the two boards top and bottom, as always.
## 2 to 4 players ("same corner each", the user, 24 Dec 2026: every kid an identical area at their seat, shared things
## in a neat ring round the robot): every seat gets the same board (TEAM_SWITCH_R, TEAM_STEP), centred on it and
## upright for it, in from the rim so the house buttons stay free. The robot sorts into two rings round itself: the
## bug to find in the inner green ring, the rest in the outer pink ring (TEAM_RINGS), the cards spread evenly through
## the gaps between seats. In front of every kid each ring carries its sign (the bug, and the bug crossed out). The
## explorer's things lie left and right with 2 players and are left out with 3 or 4.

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
const DONE_SECONDS := 4.0          # (was 8: the user asked for half the wait after a win)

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
	# The top stage: a sky-blue desk.
	{"board": Color("cfe1ee"), "plate": Color("f5f9fd"), "desk": Color("a9c6dc"), "paper": Color("f7fafd"),
		"marks": Color("d6e3ee"), "tool": "magnifier", "plant": "longleaf"},
]
const PAPER_R := 458.0          # just past the side bands, so they stay on the paper
const PROP_R := 300.0             # the explorer's things, straight above and below the robot (no cards go there)
## 2 to 4 players (see the header): every seat's board, the gap between its switches (degrees), the bug cards a
## little smaller, the two sorting rings [the bug to find, the rest] and their soft bands [inner, outer] radius,
## the signs on the rings, and with 2 players where the explorer's things lie [tool, plant] (degrees, radius).
const TEAM_SWITCH_R := 400.0
const TEAM_STEP := 13.0
const TEAM_CARD_SCALE := 0.7
const TEAM_RINGS := [210.0, 300.0]
const TEAM_BANDS := [[160.0, 255.0], [255.0, 348.0]]
const TEAM_SIGN := 30.0
const TEAM_PROPS := [180.0, 0.0]
const TEAM_PROP_R := 415.0

## For the voice line later (no words on screen).
const TEXT := {
	"en": {"learned": "The robot found the clue that really matters!"},
	"ms": {"learned": "Robot jumpa petunjuk yang betul-betul penting!"},
	"zh": {"learned": "机器人找到了真正重要的线索！"},
}

enum Phase { SORT, DONE }

var phase := Phase.SORT
var round_i := -1
## The top stage (stage 4): round 3's board with the harder puzzle, played again and again (see the header).
var top := false
var next_top := false
var _top_runs := 0     # how many times the top stage has started in a row (the first gets the newest look)
var next_round := 0   # the round the next restart plays (only a finished round moves it on)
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
## The layout for this many players (set in restart): a switch board's angle for each board (degrees), the gap
## between switches, the angles of the yes and no sides, the sorting rows, and where the explorer's things lie.
var board_angles: Array = BOARD_ANGLES.duplicate()
var switch_step := SWITCH_STEP
var side_angles := [180.0, 0.0]
var rows: Array = ROWS
var prop_angles := [-90.0, 90.0]
var solutions: Array[int] = []    # the switch mixes that get every bug right (for the tutorial hand)
var team := false                 # 2 to 4 players: the team layout (boards at every seat, sorting rings)
var switch_r := SWITCH_R
var card_scale := CARD_SCALE
var prop_r := PROP_R
var ring_slots := {true: [], false: []}   # team layout: the places on each ring, in the order they fill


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
	var two_count := 0        # how many pairs of clues do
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
				two_count += 1
	var start: int = scores[colour_bit]   # only colour on, as every round starts
	if not perfect:
		return false
	match level_i:
		0:
			return one_clue and start <= n - 2
		1:
			return start * 2 <= n
		2:
			return not one_clue and two_clues and start * 2 <= n
		_:
			return not one_clue and two_count == 1 and start * 2 <= n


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
	if level_i >= ROUNDS.size():
		return make_round(ROUNDS.size() - 1)   # no top puzzle found: round 3's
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


## A finished round: the next one is harder; after round 3 comes the top stage, and after that the top stage again.
func _done() -> void:
	next_top = round_i >= ROUNDS.size() - 1
	next_round = mini(round_i + 1, ROUNDS.size() - 1)
	super()


## Starts round `next_round`. Anything but a finished round (a fresh visit, a table left alone) starts easy.
func restart() -> void:
	round_id += 1
	round_i = next_round
	top = next_top
	next_round = 0
	next_top = false
	_top_runs = _top_runs + 1 if top else 0
	look = Looks.pick(round_i + 1 + int(top), LOOKS.size(), _top_runs > 1, look)
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	cur = fixed_round(round_i) if fixed else make_round(ROUNDS.size() if top else round_i)
	_lay_out()
	solutions.clear()
	var scores := judge(cur)
	for mask in scores.size():
		if scores[mask] == cur["bugs"].size():
			solutions.append(mask)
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
		c.target_scale = card_scale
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
	talk_pictures(_talk_key(), _talk_names())
	talk_goal(_talk_key())


## The names the robot's lines use (TalkLines slots): the bug to find, and in round 2 the colour that tricks the robot.
func _talk_names() -> Dictionary:
	var names := {"bug": target()}
	if _talk_key() == "clues.2":
		names["colour"] = TalkLines.colour_id(cur.get("sign", Things.KINDS[target()]["colour"]))
	return names


## This round's key for the robot's lines (TalkLines): "clues.1" to "clues.3", "clues.top".
func _talk_key() -> String:
	return "clues." + ("top" if top else str(round_i + 1))


## What the robot learned, for its thought bubble when a round is won (docs/ROBOT-TALK.md): the round's bug above the
## clue switches it sorted by, lit (round 1); round 2 also the colour switch, crossed out; round 3 and the top stage a
## "+" between the clues that worked together. Small copies of the game's own switch pictures (made now, at the win,
## if they aren't yet: the bubble draws every frame).
func _talk_thought() -> Callable:
	var plate: Color = LOOKS[look]["plate"]
	var k: String = target()
	var item := {"kind": k, "colour": cur.get("sign", Things.KINDS[k]["colour"]), "size": 1.0}
	var bug := ["clues thought bug %d" % item.hash(), Vector2.ONE * THOUGHT_BUG * 1.8,
		func(): Items.draw(cv, item, Vector2.ZERO, THOUGHT_BUG)]
	var crossed := round_i == 1 and not top
	var plus := round_i >= 2 or top
	var row := []   # the switches under the bug, left to right: [picture, crossed out]
	if crossed:
		row.append([_switch_pic("colour", false, plate), true])
	for clue in ClueLearner.CLUES:
		if learner.on.get(clue, false):
			row.append([_switch_pic(clue, true, plate), false])
	early_pics([bug] + row.map(func(e): return e[0]))
	return func(ci: CanvasItem, at: Vector2, r: float):
		var s := r / 62.4   # (the bubble's picture is about 125 across)
		var n := row.size()
		var size: float = [0.6, 0.6, 0.6, 0.46, 0.36][mini(n, 4)] * s   # (a switch is 80 across)
		var step := (62.0 if plus and n == 2 else 108.0 / maxf(n - 1, 1.0) if n > 2 else 58.0) * s
		Stamp.draw(ci, bug[0], bug[1], _stamp_paint.bind(bug[2]), at + Vector2(0, -26) * s, 0.0, Color.WHITE,
			Vector2.ONE * (22.0 / THOUGHT_BUG) * s)
		for j in n:
			var p := at + Vector2((j - (n - 1) / 2.0) * step, 24.0 * s)
			Stamp.draw(ci, row[j][0][0], row[j][0][1], _stamp_paint.bind(row[j][0][2]), p, 0.0, Color.WHITE, Vector2.ONE * size)
			if row[j][1]:   # crossed out, as on the sign of the bugs it isn't
				var cr := SWITCH_SIZE * size
				ci.draw_arc(p, cr, 0, TAU, 24, Color("d64545"), 3.0 * s)
				ci.draw_line(p + Vector2(-0.7, 0.7) * cr, p + Vector2(0.7, -0.7) * cr, Color("d64545"), 3.0 * s)
			if plus and j > 0:   # these clues together
				var m := p - Vector2(step / 2.0, 0)
				ci.draw_line(m - Vector2(5, 0) * s, m + Vector2(5, 0) * s, Color("6b5a50"), 3.0 * s)
				ci.draw_line(m - Vector2(0, 5) * s, m + Vector2(0, 5) * s, Color("6b5a50"), 3.0 * s)


const THOUGHT_BUG := 40.0   # the bug in the thought bubble is made at this size (drawn smaller)


## A switch's picture ([key, half, painter], as _draw_switch draws it), for the robot's thought bubble.
func _switch_pic(clue: String, on: bool, plate: Color) -> Array:
	return ["clues switch %s %s %s" % [clue, on, plate.to_html()], Vector2(SWITCH_SIZE, SWITCH_SIZE),
		_paint_switch.bind(clue, on, plate)]


# ---------------------------------------------------------------- places

## The layout for Players.count (read once a round): 1 player keeps the two boards, top and bottom; 2 to 4 players
## get the team layout (see the header).
func _lay_out() -> void:
	var n := Players.count
	team = n >= 2
	ring_slots = {true: [], false: []}
	if not team:
		board_angles = BOARD_ANGLES.duplicate()
		switch_step = SWITCH_STEP
		switch_r = SWITCH_R
		card_scale = CARD_SCALE
		side_angles = [180.0, 0.0]
		rows = ROWS
		prop_angles = [-90.0, 90.0]
		prop_r = PROP_R
		return
	board_angles = []
	for s in n:
		board_angles.append(rad_to_deg(Players.seats[s]))
	switch_step = TEAM_STEP
	switch_r = TEAM_SWITCH_R
	card_scale = TEAM_CARD_SCALE
	side_angles = [180.0, 0.0]
	rows = ROWS   # (unused: the rings take the bugs)
	prop_angles = TEAM_PROPS.duplicate() if n == 2 else []
	prop_r = TEAM_PROP_R
	# Each ring has a place for every bug (all of them can end up on one ring), spread evenly through the gaps
	# between seats (the signs sit at the seats), the first one in every gap before a second, so a few bugs spread out.
	# The outer ring goes round the gaps the other way, so the two rings don't both crowd the same gap first.
	var total: int = cur["bugs"].size()
	var gap := TAU / n
	var per: Array[int] = Players.share(total)
	var most: int = per.max()
	for apple in [true, false]:
		var r: float = TEAM_RINGS[0 if apple else 1]
		for j in most:
			for k in n:
				var s: int = k if apple else n - 1 - k
				if j < per[s]:
					var a: float = Players.seats[s] + gap * (j + 1) / (per[s] + 1)
					ring_slots[apple].append(CENTRE + Vector2.from_angle(a) * r)


func switch_pos(board: int, i: int) -> Vector2:
	var a: float = board_angles[board] + (i - (ClueLearner.CLUES.size() - 1) / 2.0) * switch_step
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * switch_r


## Which switch is at `p`: its clue name, or "".
func switch_at(p: Vector2) -> String:
	for b in board_angles.size():
		for i in ClueLearner.CLUES.size():
			if p.distance_to(switch_pos(b, i)) <= SWITCH_SIZE + 10.0:
				return ClueLearner.CLUES[i]
	return ""


## Place `n` on the apple side (left) or the other side (right); in the team layout, on the inner or outer ring.
func side_pos(apple: bool, n: int) -> Vector2:
	if team:
		return ring_slots[apple][n]
	var row: Array = rows[n / 4]
	var a: float = float(side_angles[0 if apple else 1]) + float(row[1][n % 4]) * (-1.0 if apple else 1.0)
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * float(row[0])


func sign_pos(apple: bool) -> Vector2:
	if team:
		return sign_spots(apple)[0]
	return CENTRE + Vector2.from_angle(deg_to_rad(side_angles[0 if apple else 1])) * SIGN_R


## Every sign of one side: one, or in the team layout one on that ring in front of each kid.
func sign_spots(apple: bool) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if not team:
		out.append(sign_pos(apple))
		return out
	for s in Players.count:
		out.append(CENTRE + Vector2.from_angle(Players.seats[s]) * float(TEAM_RINGS[0 if apple else 1]))
	return out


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
		goal_reached()   # the tutorial hand waits again
	if s == bugs.size() and phase == Phase.SORT:
		phase = Phase.DONE
		phase_time = 0.0
		robot.set_mood("dance", 3.0)
		robot.celebrate = true
		for c in bugs:
			c.glow = 1.5
		talk_lesson(_talk_key(), _talk_thought())   # (the next round waits until it is read: BeltLevel._done)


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


## The switch the tutorial hand shows: one flip towards the nearest mix that gets every bug right ("" if solved).
func tutorial_clue() -> String:
	var now := 0
	for b in ClueLearner.CLUES.size():
		if learner.on.get(ClueLearner.CLUES[b], false):
			now |= 1 << b
	var goal := -1
	var fewest := 99
	for mask in solutions:
		var diff := 0
		var x: int = mask ^ now
		while x:
			diff += x & 1
			x >>= 1
		if diff < fewest:
			fewest = diff
			goal = mask
	if goal < 0 or fewest == 0:
		return ""
	var diff_bits: int = goal ^ now
	var colour := ClueLearner.CLUES.find("colour")
	if diff_bits & (1 << colour):
		return "colour"   # colour off first: it is what fools the robot
	for b in ClueLearner.CLUES.size():
		if diff_bits & (1 << b):
			return ClueLearner.CLUES[b]
	return ""


# ---------------------------------------------------------------- hooks

## The tutorial hand: the first round only, while the bugs are being sorted.
func _tutorial_on() -> bool:
	return round_i == 0 and _hand_ready()


func _hand_ready() -> bool:
	return phase == Phase.SORT


## Which round is being played (BeltLevel: the guided round's words), or null on the top stage.
func _demo_level() -> Variant:
	return null if top else round_i


## The guided round (BeltLevel.GUIDE_QUIET) shows the first switch to tap (colour off, usually), and the robot sorts
## the bugs again; which clue sorts them right the kids work out, with a hint after 10 s.
func _guide_taught() -> bool:
	return flips > 0


## Tap the switch that helps, on the board nearest the bottom edge (seat 1's).
func _tutorial_move() -> Dictionary:
	var clue := tutorial_clue()
	if clue == "" or _any_held():
		return {}
	var board := 0
	for b in board_angles.size():
		if absf(angle_difference(deg_to_rad(board_angles[b]), PI / 2.0)) < absf(angle_difference(deg_to_rad(board_angles[board]), PI / 2.0)):
			board = b
	return {"at": switch_pos(board, ClueLearner.CLUES.find(clue))}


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

## The still scenery, drawn once per look (BeltLevel.scenery): the desk and its rim, the notebook paper, the two
## sorting bands or rings with their signs, the explorer's things and the switch boards' wooden planks.
func _paint_scenery() -> void:
	var lk: Dictionary = LOOKS[look]
	# The desk, with soft plank lines, and its wooden rim.
	cv.draw_circle(CENTRE, TABLE_R, lk["desk"])
	var y := -TABLE_R + 70.0
	while y < TABLE_R:
		var w := sqrt(TABLE_R * TABLE_R - y * y)
		cv.draw_line(CENTRE + Vector2(-w, y), CENTRE + Vector2(w, y), Color(lk["desk"]).darkened(0.07), 3.0)
		y += 78.0
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	# The field-notebook paper: a soft shadow, the sheet, and its faint printing.
	cv.draw_circle(CENTRE + Vector2(0, 6), PAPER_R, Color(0, 0, 0, 0.07))
	cv.draw_circle(CENTRE, PAPER_R, lk["paper"])
	_draw_marks(lk)
	if team:
		# The two rings round the robot: the bug to find (inner, green) and the rest (outer, pink), each a soft band
		# with its sign in front of every kid, turned to face them.
		for k in 2:
			var band: Array = TEAM_BANDS[k]
			cv.draw_arc(CENTRE, (band[0] + band[1]) / 2.0, 0.0, TAU, 96, Color("6fa866" if k == 0 else "e27d8c", 0.13),
				band[1] - band[0])
		cv.draw_arc(CENTRE, TEAM_BANDS[0][1], 0.0, TAU, 96, Color(lk["paper"]).darkened(0.06), 2.0)
		for apple in [true, false]:
			for sp in sign_spots(apple):
				cv.draw_circle(sp + Vector2(0, 3), TEAM_SIGN + 2.0, Color(0, 0, 0, 0.08))
				cv.draw_set_transform(sp, facing(sp), Vector2.ONE)
				cv.draw_circle(Vector2.ZERO, TEAM_SIGN, Color("fbf0dc"))
				cv.draw_arc(Vector2.ZERO, TEAM_SIGN, 0, TAU, 40, Color("6fa866") if apple else Color("e27d8c"), 5.0)
				_draw_target_sign(Vector2.ZERO, TEAM_SIGN / 40.0 * 0.62, apple)
				cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		# The two sides: the bug to find (left, green) and the rest (right, pink), each a soft band with its sign at the edge.
		var band_r := 318.0
		var band_w := 270.0
		var band_half := 54.0
		for s in 2:
			var mid: float = side_angles[s]
			cv.draw_arc(CENTRE, band_r, deg_to_rad(mid - band_half), deg_to_rad(mid + band_half), 48,
				Color("6fa866" if s == 0 else "e27d8c", 0.13), band_w)
		for apple in [true, false]:
			var sp := sign_pos(apple)
			cv.draw_circle(sp + Vector2(0, 4), 42.0, Color(0, 0, 0, 0.08))
			cv.draw_circle(sp, 40.0, Color("fbf0dc"))
			cv.draw_arc(sp, 40.0, 0, TAU, 40, Color("6fa866") if apple else Color("e27d8c"), 6.0)
			_draw_target_sign(sp, 0.62, apple)
	# The explorer's things: a tool above the robot and a plant below (1 player) or left and right (2 players), each
	# facing the kids nearest to it; none with 3 or 4 players.
	for b in prop_angles.size():
		var p := CENTRE + Vector2.from_angle(deg_to_rad(prop_angles[b])) * prop_r
		cv.draw_set_transform(p, facing(p), Vector2.ONE)
		if b == 0:
			_draw_tool(lk["tool"])
		else:
			var plant: String = lk["plant"]
			Things.draw(cv, {"kind": plant, "colour": Things.KINDS[plant]["colour"], "size": 1.0}, Vector2.ZERO, 50.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The switch boards: wooden planks with a soft shadow, edges and a screw at each corner.
	for b in board_angles.size():
		var a := deg_to_rad(board_angles[b])
		var half := deg_to_rad(switch_step * 3.0 + 1.0)
		var edge: Color = Color(lk["board"]).darkened(0.12)
		cv.draw_arc(CENTRE + Vector2(0, 5), switch_r, a - half, a + half, 32, Color(0, 0, 0, 0.08), 104.0)
		cv.draw_arc(CENTRE, switch_r, a - half, a + half, 32, lk["board"], 104.0)
		cv.draw_arc(CENTRE, switch_r - 49.0, a - half, a + half, 32, edge, 5.0)
		cv.draw_arc(CENTRE, switch_r + 49.0, a - half, a + half, 32, edge, 5.0)
		for s in [-1.0, 1.0]:
			for dr in [-34.0, 34.0]:
				var sc: Vector2 = CENTRE + Vector2.from_angle(a + s * (half - 0.022 * SWITCH_R / switch_r)) * (switch_r + dr)
				cv.draw_circle(sc, 6.0, edge)
				cv.draw_line(sc + Vector2(-3.5, -3.5), sc + Vector2(3.5, 3.5), edge.darkened(0.25), 2.0)
	# The switches' soft shadows: the switches never move (they only wiggle, and the shadow didn't), so the shadows
	# can sit in the scenery under them.
	for b in board_angles.size():
		for i in ClueLearner.CLUES.size():
			cv.draw_circle(switch_pos(b, i) + Vector2(0, 4), SWITCH_SIZE, Color(0, 0, 0, 0.09))


## The signs show the round's bug and the layout follows the number of kids, both set when a round starts
## (restart(), which also counts round_id up), so the scenery is drawn again once a round.
func _scenery_key() -> Array:
	return super() + [round_id]


## What moves, every frame, over the scenery: the switches (on or off, wiggling as a hint) and the ripples.
func _draw() -> void:
	make_early_pics()   # (the robot's lines and thought pictures, made as a round opens or is won)
	var plate: Color = LOOKS[look]["plate"]
	for b in board_angles.size():
		for i in ClueLearner.CLUES.size():
			_draw_switch(switch_pos(b, i), ClueLearner.CLUES[i], plate)
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## One switch: a round plate with its clue's picture, and a toggle that is up and green when on, down and grey
## when off. It wiggles as a hint. One picture a frame (Stamp), keyed by its clue, on or off and the plate colour;
## its shadow is in the scenery.
func _draw_switch(p: Vector2, clue: String, plate: Color) -> void:
	var on: bool = learner.on.get(clue, false)
	var w: float = switch_wobble.get(clue, 0.0)
	stamp("clues switch %s %s %s" % [clue, on, plate.to_html()], Vector2(SWITCH_SIZE, SWITCH_SIZE),
		_paint_switch.bind(clue, on, plate), p, facing(p) + sin(w * 24.0) * 0.2 * minf(w, 1.0))


func _paint_switch(clue: String, on: bool, plate: Color) -> void:
	cv.draw_circle(Vector2.ZERO, SWITCH_SIZE, plate)
	cv.draw_arc(Vector2.ZERO, SWITCH_SIZE - 3.0, 0, TAU, 40, Color("6fa866") if on else Color("cbb89f"), 6.0)
	# The toggle: a little knob at the bottom (towards the player), up when on.
	var knob := Vector2(0, 22) if not on else Vector2(0, 12)
	cv.draw_line(Vector2(0, 30), knob, Color("a9795a"), 5.0)
	cv.draw_circle(knob, 7.0, Color("6fa866") if on else Color("b8a58c"))
	# The clue's picture, at the top of the plate.
	var c := Vector2(0, -10)
	var ink := Color("6b5a50")
	match clue:
		"colour":
			cv.draw_circle(c + Vector2(-12, 4), 8.0, Color("df5454"))
			cv.draw_circle(c + Vector2(12, 4), 8.0, Color("9cc9e8"))
			cv.draw_circle(c + Vector2(0, -8), 8.0, Color("f7d46b"))
		"spots":
			cv.draw_circle(c, 14.0, Color("e8d8c0"))
			for q in [Vector2(-6, -5), Vector2(6, -4), Vector2(-4, 6), Vector2(7, 6)]:
				cv.draw_circle(c + q, 3.5, ink)
		"stripes":
			cv.draw_circle(c, 14.0, Color("f5c242"))
			for x in [-6.0, 5.0]:   # stripes that stay inside the round
				var h: float = sqrt(14.0 * 14.0 - x * x) - 2.0
				cv.draw_line(c + Vector2(x, -h), c + Vector2(x, h), ink, 5.0)
		"wings":
			Items._ellipse(cv, c + Vector2(-8, -2), 9.0, 12.0, Color("9cc9e8"), -0.5)
			Items._ellipse(cv, c + Vector2(8, -2), 9.0, 12.0, Color("9cc9e8"), 0.5)
			cv.draw_line(c + Vector2(0, -10), c + Vector2(0, 12), ink, 4.0)
		"legs":
			cv.draw_circle(c, 7.0, ink)
			for s in [-1.0, 1.0]:
				for y in [-6.0, 0.0, 6.0]:
					cv.draw_line(c + Vector2(5 * s, y), c + Vector2(15 * s, y + 4.0), ink, 3.0)
		"shell":
			cv.draw_circle(c, 14.0, Color("e0a27a"))
			var spiral := PackedVector2Array()
			for i in 24:
				var k := i / 23.0
				spiral.append(c + Vector2.from_angle(-PI / 2 + k * TAU * 1.5) * (12.0 - 10.0 * k))
			cv.draw_polyline(spiral, Color("b0764e"), 3.0)
	if not on:
		cv.draw_circle(Vector2.ZERO, SWITCH_SIZE - 6.0, Color(plate, 0.3))   # an off clue looks a little faded


## The round's bug on a sign: as it is on the yes side, crossed out on the other side.
func _draw_target_sign(p: Vector2, s: float, yes: bool) -> void:
	var k: String = target()
	if k == "":
		return
	Items.draw(cv, {"kind": k, "colour": cur.get("sign", Things.KINDS[k]["colour"]), "size": 1.0},
		p + Vector2(0, 2) * s, 40.0 * s)
	if not yes:
		cv.draw_arc(p, 52 * s, 0, TAU, 48, Color("d64545"), 8.0 * s)
		cv.draw_line(p + Vector2(-36, 36) * s, p + Vector2(36, -36) * s, Color("d64545"), 8.0 * s)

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
				cv.draw_line(CENTRE + Vector2(d, -h), CENTRE + Vector2(d, h), c, 2.0)
				cv.draw_line(CENTRE + Vector2(-h, d), CENTRE + Vector2(h, d), c, 2.0)
			1:
				for j in range(-11, 12):
					var q := Vector2(d, j * 40.0)
					if q.length() < r:
						cv.draw_circle(CENTRE + q, 3.0, c)
			2:
				cv.draw_line(CENTRE + Vector2(-h, d), CENTRE + Vector2(h, d), c, 2.0)


## An explorer's tool lying on the paper, drawn round (0, 0) (the caller turns it to face the kids).
func _draw_tool(tool: String) -> void:
	var ink := Color("6b5a50")
	match tool:
		"magnifier":
			cv.draw_line(Vector2(22, 22), Vector2(56, 56), Color("9c7b62"), 13.0)
			cv.draw_circle(Vector2(56, 56), 6.5, Color("9c7b62"))
			cv.draw_circle(Vector2.ZERO, 34.0, Color("dcecf6", 0.85))
			cv.draw_arc(Vector2.ZERO, 34.0, 0, TAU, 40, Color("a8968a"), 8.0)
			cv.draw_arc(Vector2.ZERO, 22.0, PI * 1.05, PI * 1.45, 10, Color(1, 1, 1, 0.8), 5.0)
		"pencil":
			var rot := -0.45
			var body := PackedVector2Array([Vector2(-58, -9), Vector2(34, -9), Vector2(34, 9), Vector2(-58, 9)])
			for i in body.size():
				body[i] = body[i].rotated(rot)
			cv.draw_colored_polygon(body, Color("f5c242"))
			cv.draw_line(Vector2(-58, 0).rotated(rot), Vector2(34, 0).rotated(rot), Color("eeb050"), 3.0)
			cv.draw_colored_polygon(PackedVector2Array([Vector2(34, -9).rotated(rot), Vector2(60, 0).rotated(rot),
				Vector2(34, 9).rotated(rot)]), Color("efd3a8"))
			cv.draw_colored_polygon(PackedVector2Array([Vector2(52, -3).rotated(rot), Vector2(60, 0).rotated(rot),
				Vector2(52, 3).rotated(rot)]), ink)
			cv.draw_colored_polygon(PackedVector2Array([Vector2(-58, -9).rotated(rot), Vector2(-50, -9).rotated(rot),
				Vector2(-50, 9).rotated(rot), Vector2(-58, 9).rotated(rot)]), Color("c9b8a4"))
			cv.draw_circle(Vector2(-62, 0).rotated(rot), 9.0, Color("e8a0b0"))
		"jar":
			Things._soft_poly(cv, PackedVector2Array([Vector2(-34, -30), Vector2(34, -30), Vector2(34, 44),
				Vector2(-34, 44)]), 18.0, Color("dcecf6", 0.9))
			Things._soft_poly(cv, PackedVector2Array([Vector2(-30, -46), Vector2(30, -46), Vector2(30, -30),
				Vector2(-30, -30)]), 5.0, Color("e0a27a"))   # the lid, sitting on the glass
			cv.draw_rect(Rect2(-28, -32, 56, 14), Color("c9dbe6"))                     # the glass neck under the lid
			for x in [-14.0, 0.0, 14.0]:
				cv.draw_circle(Vector2(x, -39), 2.5, Color("b07d55"))
			Items._ellipse(cv, Vector2(-4, 24), 16.0, 7.0, Color("8cc084"), -0.4)   # a leaf inside
			cv.draw_line(Vector2(-22, -14), Vector2(-22, 30), Color(1, 1, 1, 0.75), 5.0)   # the glass shine
