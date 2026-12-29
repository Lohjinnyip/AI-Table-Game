extends "res://scripts/play_level.gd"
## Game 12: "Draw and guess" (recognising drawings: AI learns what things look like from examples).
## Theme: an art table. Four paper pads lie round the robot, one for each side of the table, with crayons beside
## them. Kids draw with a finger; several can draw at once, one per pad.
##
## Level 1, trace: each pad shows a dotted outline (a house, a tree, a kite). Trace it, and it comes alive in
##          colour; the robot keeps that drawing as an example. Done once it has seen all three.
## Level 2, the robot guesses: each pad shows a little picture to draw. Draw it, lift your finger, and the robot
##          guesses from the drawings it has seen (DoodleLearner, nearest neighbour). Right: a star. Wrong: it keeps
##          the drawing with the right name, so it knows better next time. Three right guesses: done.
## Level 3, something new: draw two things the robot has never seen. Its first guess is wrong (it can only guess
##          things it knows), but it learns from that drawing. Once it gets both right: done.
##
## Each run picks its own doodles (the user, 23 Dec 2026: "make each level randomize ... and increase their difficulty by
## level"): three known ones from the easy-to-trace outlines (TRACE_OK), and two new ones for level 3 (three, new
## each time, in the top stage: pick_new_top) that look a bit
## like a known one (the nearest outlines, so the robot's wrong first guess makes sense). Pads take them in a shuffled
## order. `fixed = true` plays the old run (house, tree, kite; umbrella, cup; in that order), for the checks.
##
## Players (docs/PLAYERS-PLAN.md): with 1 player the four pads lie round the robot as always. With 2 to 4 players each
## kid gets one pad, right in front of their seat and upright for them (pad i is seat i); the art things sit in the
## gaps between the pads. The levels are the same: the pads take the doodles in turn, so any number of pads plays
## through. Level 1's tutorial hand traces the next line of an outline that isn't drawn yet.
## Every kid finishes their part (the user, 24 Dec 2026: a level moved on before every kid was done): with 2 to 4
## players each pad needs its own success too (a trace in level 1, a right guess in levels 2 and 3, `wins`), shown
## by a light just past the pad (Players.draw_part_lights, LIGHT_R); the level ends only when every light is on.
## Anyone can still draw on anyone's pad to help.

const DoodleLearner := preload("res://scripts/doodle_learner.gd")

const PAD_ANGLES := [0.0, 90.0, 180.0, 270.0]
const PAD_R := 330.0
const PAD_HALF := 100.0
const POINT_GAP := 5.0             # a stroke keeps a point every this many pixels
const GUESS_AFTER := 1.2           # seconds after the last stroke on a pad before the robot guesses
const TRACE_AFTER := 0.8           # level 1: seconds after the last stroke before a trace counts (kids lift between parts)
const SHOW_SECONDS := 1.8          # how long a result shows before the pad is wiped
const TRACE_NEAR := 20.0           # a point of the outline is traced when a line passes this close
const TRACE_DONE := 0.75           # this much of the outline traced: done ...
const TRACE_TIDY := 0.7            # ... with this much of the drawing on the outline (a scribble isn't a trace)
const TRACE_INK := 2.2             # ... and no more than this many times the outline's ink
const MESSY := 2.5                 # ink beyond this many times the outline's length wipes a pad (level 1)
const MIN_INK := 90.0              # less ink than this isn't a drawing yet
const HINT_AFTER := 10.0
const HINT_EVERY := 5.0
const FIXED_KNOWN := ["house", "tree", "kite"]   # the old run, for fixed = true
const FIXED_NEW := ["umbrella", "cup"]
## Outlines easy enough to trace with a finger in level 1 (few lines, no fiddly rays or arches).
const TRACE_OK := ["house", "tree", "kite", "cup", "umbrella", "key", "hat", "sock", "book"]
const KNOWN_COUNT := 3
const NEW_COUNT := 2
const NEW_COUNT_TOP := 3          # the top stage (stage 4, again and again): three new doodles, each new to the robot
const NEAR_PICK := 4               # level 3's new doodles come from this many outlines nearest a known one
const MIN_APART := 2.5             # doodles picked together must be at least this far apart to the robot's eyes
const RIGHT_TO_WIN := 3
const LIGHT_R := 500.0             # each seat's light: past its pad and its crayons, at the kid's edge
const PAPERS := [Color("dcecf6"), Color("fbe3d6"), Color("e6def2"), Color("e2f1e6")]   # the table cloth, by level (the last: top stage)

## The doodles' outlines, in a pad's upright frame (y down; the pad is PAD_HALF * 2 wide). Level 1 shows the known
## three as dotted lines to trace; the check also uses them to draw.
const OUTLINES := {
	"house": [[Vector2(-60, -5), Vector2(60, -5), Vector2(60, 75), Vector2(-60, 75), Vector2(-60, -5)],
		[Vector2(-72, -3), Vector2(0, -75), Vector2(72, -3)]],
	"tree": [[Vector2(0, -78), Vector2(35, -68), Vector2(52, -40), Vector2(48, -8), Vector2(24, 14), Vector2(0, 18),
		Vector2(-24, 14), Vector2(-48, -8), Vector2(-52, -40), Vector2(-35, -68), Vector2(0, -78)],
		[Vector2(0, 18), Vector2(0, 82)]],
	"kite": [[Vector2(0, -82), Vector2(52, -18), Vector2(0, 46), Vector2(-52, -18), Vector2(0, -82)],
		[Vector2(0, 46), Vector2(16, 62), Vector2(-12, 74), Vector2(10, 88)]],
	"umbrella": [[Vector2(-75, 0), Vector2(-62, -38), Vector2(-30, -62), Vector2(0, -68), Vector2(30, -62),
		Vector2(62, -38), Vector2(75, 0), Vector2(-75, 0)], [Vector2(0, 0), Vector2(0, 62), Vector2(-8, 74), Vector2(-20, 68)]],
	"cup": [[Vector2(-48, -40), Vector2(-40, 56), Vector2(36, 56), Vector2(44, -40), Vector2(-48, -40)],
		[Vector2(44, -18), Vector2(66, -16), Vector2(72, 6), Vector2(64, 24), Vector2(40, 26)]],
	"key": [[Vector2(0, -76), Vector2(15, -71), Vector2(25, -58), Vector2(25, -42), Vector2(15, -29), Vector2(0, -24), Vector2(-15, -29), Vector2(-25, -42), Vector2(-25, -58), Vector2(-15, -71), Vector2(0, -76)],
		[Vector2(0, -24), Vector2(0, 80), Vector2(24, 80), Vector2(24, 62), Vector2(0, 62)]],
	"sun": [[Vector2(0, -36), Vector2(18, -31), Vector2(31, -18), Vector2(36, 0), Vector2(31, 18), Vector2(18, 31), Vector2(0, 36), Vector2(-18, 31), Vector2(-31, 18), Vector2(-36, 0), Vector2(-31, -18), Vector2(-18, -31), Vector2(0, -36)],
		[Vector2(50, 0), Vector2(78, 0)],
		[Vector2(35, 35), Vector2(55, 55)],
		[Vector2(0, 50), Vector2(0, 78)],
		[Vector2(-35, 35), Vector2(-55, 55)],
		[Vector2(-50, 0), Vector2(-78, 0)],
		[Vector2(-35, -35), Vector2(-55, -55)],
		[Vector2(0, -50), Vector2(0, -78)],
		[Vector2(35, -35), Vector2(55, -55)]],
	"rainbow": [[Vector2(-80, 42), Vector2(-74, 11), Vector2(-57, -15), Vector2(-31, -32), Vector2(0, -38), Vector2(31, -32), Vector2(57, -15), Vector2(74, 11), Vector2(80, 42), Vector2(44, 42), Vector2(38, 20), Vector2(22, 4), Vector2(0, -2), Vector2(-22, 4), Vector2(-38, 20), Vector2(-44, 42), Vector2(-80, 42)],
		[Vector2(-62, 42), Vector2(-56, 15), Vector2(-39, -6), Vector2(-14, -18), Vector2(14, -18), Vector2(39, -6), Vector2(56, 15), Vector2(62, 42)]],
	"hat": [[Vector2(-84, 34), Vector2(84, 34)],
		[Vector2(-46, 34), Vector2(-42, -26), Vector2(-20, -38), Vector2(20, -38), Vector2(42, -26), Vector2(46, 34)],
		[Vector2(-44, 12), Vector2(44, 12)]],
	"sock": [[Vector2(-30, -78), Vector2(22, -78), Vector2(22, 18), Vector2(58, 30), Vector2(74, 52), Vector2(62, 74), Vector2(36, 80), Vector2(-6, 80), Vector2(-30, 62), Vector2(-30, -78)],
		[Vector2(-30, -56), Vector2(22, -56)]],
	"book": [[Vector2(-84, -44), Vector2(-42, -54), Vector2(0, -40), Vector2(42, -54), Vector2(84, -44), Vector2(84, 46), Vector2(42, 36), Vector2(0, 50), Vector2(-42, 36), Vector2(-84, 46), Vector2(-84, -44)],
		[Vector2(0, -40), Vector2(0, 50)]],
	"clock": [[Vector2(0, -66), Vector2(23, -61), Vector2(42, -48), Vector2(55, -29), Vector2(60, -6), Vector2(55, 17), Vector2(42, 36), Vector2(23, 49), Vector2(0, 54), Vector2(-23, 49), Vector2(-42, 36), Vector2(-55, 17), Vector2(-60, -6), Vector2(-55, -29), Vector2(-42, -48), Vector2(-23, -61), Vector2(0, -66)],
		[Vector2(0, -42), Vector2(0, -6), Vector2(28, 10)],
		[Vector2(-34, 44), Vector2(-48, 72)],
		[Vector2(34, 44), Vector2(48, 72)]],
}

const TEXT := {
	"en": {"learned": "The robot learned what things look like from our drawings!"},
	"ms": {"learned": "Robot belajar rupa benda daripada lukisan kita!"},
	"zh": {"learned": "机器人从我们的画里学会了东西的样子！"},
}

var memory := DoodleLearner.new()
var fixed := false                 # true: the old fixed doodles and order (the checks set this)
var known: Array = []              # this run's three known doodles (levels 1 and 2)
var new_kinds: Array = []          # this run's two new doodles (level 3)
var order: Array = []              # this level's doodles, in the order the pads take them
var pads: Array[Dictionary] = []   # per pad: strokes, target, wait, result, show, guess, wobble
var pad_angles: Array = []         # this level's pad places (degrees): PAD_ANGLES, or one per player at their seat
var live := {}                     # touch index -> {pad, points}
var next_target := 0
var traced := 0                    # level 1: outlines traced
var right := 0                     # level 2: right guesses
var new_right := {}                # level 3: which new doodles the robot has got right
var idle_time := 0.0
var hint_time := 0.0
var _sheets: Array[Baked] = []     # per pad: its paper, finished drawing and result, drawn once (see _update_sheets)
var _sheet_was: Array = []         # per pad: what its sheet was last drawn from
var _learned: Array = []           # this level's drawings the robot kept, small (_keep_drawing): {label, lines, guess, ok}
var _seen := {}                    # this run: the latest small drawing of each doodle (label -> lines)


func _ready() -> void:
	super()
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	live.clear()
	next_target = 0
	traced = 0
	right = 0
	new_right = {}
	idle_time = 0.0
	hint_time = 0.0
	_learned.clear()
	if n == 1:
		memory.clear()
		_seen.clear()
		pick_doodles()
	elif known.is_empty():
		pick_doodles()
	if top and n == 3:
		pick_new_top()
	order = _targets().duplicate()
	if not fixed:
		order.shuffle()
	pad_angles = PAD_ANGLES.duplicate()
	if Players.count > 1:   # one pad each, at the kid's own seat
		pad_angles = Players.seats.map(func(a): return rad_to_deg(a))
	pads.clear()
	for i in pad_angles.size():
		pads.append({"strokes": [], "target": "", "wait": -1.0, "result": "", "show": 0.0, "guess": "", "wobble": 0.0,
			"wins": 0})
		_new_target(i)
	if talk != null:   # 1 player: RobotTalk's own spot, above the robot, covers the top pad
		talk.thought_at = THOUGHT_AT_ONE if Players.count == 1 else Vector2.INF


## The robot's thought cloud with 1 player: in the gap between the top and right pads, beside the robot.
const THOUGHT_AT_ONE := CENTRE + Vector2(138, -138)


func _targets() -> Array:
	return new_kinds if level_no == 3 else known


## Picks this run's doodles: three known ones that are easy to trace and clearly different, and two new ones near
## a known one (but clearly different from each other).
func pick_doodles() -> void:
	if fixed:
		known = FIXED_KNOWN.duplicate()
		new_kinds = FIXED_NEW.duplicate()
		return
	var pics := {}
	for k in OUTLINES:
		pics[k] = DoodleLearner.picture(OUTLINES[k])
	var pool: Array = TRACE_OK.duplicate()
	for tries in 50:
		pool.shuffle()
		known = pool.slice(0, KNOWN_COUNT)
		if _apart(known, pics):
			break
	var rest: Array = OUTLINES.keys().filter(func(k): return not (k in known))
	rest.sort_custom(func(a, b): return _near_known(a, pics) < _near_known(b, pics))
	var close: Array = rest.slice(0, NEAR_PICK)
	for tries in 50:
		close.shuffle()
		new_kinds = close.slice(0, NEW_COUNT)
		if _apart(new_kinds, pics):
			break


## The top stage: three doodles the robot doesn't know yet, from those that look most like a known one (the hardest
## to tell apart). When fewer than three are left, the robot forgets all but the known three and starts again.
func pick_new_top() -> void:
	var pics := {}
	for k in OUTLINES:
		pics[k] = DoodleLearner.picture(OUTLINES[k])
	var unknown: Array = OUTLINES.keys().filter(func(k): return not (k in known) and not memory.knows(k))
	if unknown.size() < NEW_COUNT_TOP:
		memory.clear()
		for k in known:
			memory.add(OUTLINES[k], k)
		unknown = OUTLINES.keys().filter(func(k): return not (k in known))
	unknown.sort_custom(func(a, b): return _near_known(a, pics) < _near_known(b, pics))
	var close: Array = unknown.slice(0, NEW_COUNT_TOP + 2)
	for tries in 50:
		close.shuffle()
		new_kinds = close.slice(0, NEW_COUNT_TOP)
		if _apart(new_kinds, pics):
			break


func _apart(kinds: Array, pics: Dictionary) -> bool:
	for a in kinds.size():
		for b in range(a + 1, kinds.size()):
			if DoodleLearner._dist(pics[kinds[a]], pics[kinds[b]]) < MIN_APART:
				return false
	return true


## How close doodle `k` looks to the nearest known one (smaller = more alike).
func _near_known(k: String, pics: Dictionary) -> float:
	var best := INF
	for kn in known:
		best = minf(best, DoodleLearner._dist(pics[k], pics[kn]))
	return best


## Gives pad `i` its next thing to draw, taking turns through this level's doodles.
func _new_target(i: int) -> void:
	pads[i]["target"] = order[next_target % order.size()]
	next_target += 1
	pads[i]["strokes"] = []
	pads[i]["wait"] = -1.0
	pads[i]["result"] = ""
	pads[i]["guess"] = ""


# ---------------------------------------------------------------- places

func pad_pos(i: int) -> Vector2:
	var angles: Array = pad_angles if not pad_angles.is_empty() else PAD_ANGLES
	return CENTRE + Vector2.from_angle(deg_to_rad(angles[i])) * PAD_R


## Where the art things lie (radians): the four gaps between the four pads, or with 2 to 4 players the gaps between
## the kids' pads (two things in each of the two wide gaps for 2 players, one in each gap for 3 or 4).
func desk_angles() -> Array:
	if pad_angles.size() <= 1 or Players.count == 1:
		return [PI / 4.0, PI * 0.75, PI * 1.25, PI * 1.75]
	var out := []
	var n := pad_angles.size()
	for i in n:
		var a := deg_to_rad(pad_angles[i])
		var mid := a + PI / n   # half way to the next seat (seats go round evenly)
		if n == 2:
			out.append(mid - 0.6)
			out.append(mid + 0.6)
		else:
			out.append(mid)
	return out


## From the table to pad `i`'s own upright frame, and back.
func to_pad(i: int, p: Vector2) -> Vector2:
	return (p - pad_pos(i)).rotated(-facing(pad_pos(i)))


func from_pad(i: int, q: Vector2) -> Vector2:
	return pad_pos(i) + q.rotated(facing(pad_pos(i)))


func pad_at(p: Vector2) -> int:
	for i in pads.size():
		var q := to_pad(i, p)
		if absf(q.x) <= PAD_HALF and absf(q.y) <= PAD_HALF:
			return i
	return -1


# ---------------------------------------------------------------- drawing with a finger

func _touch_down(index: int, p: Vector2) -> void:
	var i := pad_at(p) if stage == "play" else -1
	if i < 0 or pads[i]["result"] != "":
		super(index, p)
		return
	last_touch = time
	idle_time = 0.0
	robot.face_toward(p)
	live[index] = {"pad": i, "points": PackedVector2Array([to_pad(i, p)])}
	pads[i]["wait"] = -1.0


func _touch_move(index: int, p: Vector2) -> void:
	if not live.has(index):
		super(index, p)
		return
	last_touch = time
	var s: Dictionary = live[index]
	var i: int = s["pad"]
	var q := to_pad(i, p)
	q = Vector2(clampf(q.x, -PAD_HALF, PAD_HALF), clampf(q.y, -PAD_HALF, PAD_HALF))
	var pts: PackedVector2Array = s["points"]
	if q.distance_to(pts[pts.size() - 1]) >= POINT_GAP:
		pts.append(q)
		s["points"] = pts
		robot.look_at_pos = p


func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	if not live.has(index):
		super(index, p, canceled)
		return
	var s: Dictionary = live[index]
	live.erase(index)
	var i: int = s["pad"]
	if pads[i]["result"] != "":
		return
	var pts: PackedVector2Array = s["points"]
	if pts.size() == 1:
		pts.append(pts[0] + Vector2(1, 1))   # a dot
	pads[i]["strokes"].append(pts)
	pads[i]["wait"] = 0.0
	if level_no == 1 and DoodleLearner.ink(pads[i]["strokes"]) > DoodleLearner.ink(OUTLINES[pads[i]["target"]]) * MESSY:
		pads[i]["strokes"] = []   # a big scribble: a fresh page
		pads[i]["wait"] = -1.0
		Sfx.play("back")


## Level 1: how much of pad `i`'s outline the drawing passes close to (0 to 1).
func traced_part(i: int) -> float:
	var outline: Array = OUTLINES[pads[i]["target"]]
	var hit := 0
	var total := 0
	for line in outline:
		for k in range(line.size() - 1):
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var steps := maxi(1, int(a.distance_to(b) / 10.0))
			for j in steps:
				var q := a.lerp(b, float(j) / steps)
				total += 1
				if _near_ink(i, q):
					hit += 1
	return float(hit) / maxf(total, 1)


## Level 1: how much of pad `i`'s drawing lies on its outline (0 to 1).
func tidy_part(i: int) -> float:
	var outline: Array = OUTLINES[pads[i]["target"]]
	var on := 0
	var total := 0
	for s in pads[i]["strokes"]:
		for q in s:
			total += 1
			for line in outline:
				var near := false
				for k in range(line.size() - 1):
					if Geometry2D.get_closest_point_to_segment(q, line[k], line[k + 1]).distance_to(q) <= TRACE_NEAR:
						near = true
						break
				if near:
					on += 1
					break
	return float(on) / maxf(total, 1)


func _near_ink(i: int, q: Vector2) -> bool:
	for s in pads[i]["strokes"]:
		for k in s.size():
			var a: Vector2 = s[k]
			var b: Vector2 = s[k + 1] if k + 1 < s.size() else a
			if Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q) <= TRACE_NEAR:
				return true
	return false


func _check_trace(i: int) -> void:
	var outline_len := DoodleLearner.ink(OUTLINES[pads[i]["target"]])
	var drawn := DoodleLearner.ink(pads[i]["strokes"])
	if traced_part(i) >= TRACE_DONE and tidy_part(i) >= TRACE_TIDY and drawn <= outline_len * TRACE_INK:
		var label: String = pads[i]["target"]
		memory.add(pads[i]["strokes"], label)
		_keep_drawing(label, pads[i]["strokes"], label, true)
		traced += 1
		pads[i]["wins"] += 1
		_show(i, "right", label)
		robot.set_mood("happy", 0.8)


## Levels 2 and 3: the robot guesses pad `i`'s drawing.
func guess_pad(i: int) -> void:
	var g := memory.guess(pads[i]["strokes"])
	var target: String = pads[i]["target"]
	var ok: bool = g["label"] == target
	if ok:
		right += 1
		pads[i]["wins"] += 1
		if level_no == 3:
			new_right[target] = true
		robot.set_mood("happy", 0.8)
	else:
		robot.set_mood("oops", 0.8)
	memory.add(pads[i]["strokes"], target)   # right or wrong, it keeps the drawing with its real name
	_keep_drawing(target, pads[i]["strokes"], g["label"], ok)
	_show(i, "right" if ok else "wrong", g["label"])


func _show(i: int, result: String, guess: String) -> void:
	pads[i]["result"] = result
	pads[i]["guess"] = guess
	pads[i]["show"] = SHOW_SECONDS
	goal_reached()   # a pad done: the tutorial hand waits again
	pads[i]["wait"] = -1.0
	Sfx.play("happy" if result == "right" else "oops", 0.8)
	for idx in live.keys():
		if live[idx]["pad"] == i:
			live.erase(idx)


func _won() -> bool:
	if Players.count > 1 and not range(pads.size()).all(part_done):
		return false   # every kid's own pad too
	match level_no:
		1:
			return known.all(func(k): return memory.knows(k)) and traced >= known.size()
		2:
			return right >= RIGHT_TO_WIN
		_:
			return new_right.size() >= new_kinds.size()


## 2 to 4 players: pad i's part is done (a trace in level 1, a right guess in levels 2 and 3, on that pad).
func part_done(i: int) -> bool:
	return pads[i]["wins"] >= 1


func part_lights() -> Array:
	return range(pads.size()).map(part_done)


# ---------------------------------------------------------------- the robot's thought bubble

const THOUGHT_INK := Color("4a3b33")
const THOUGHT_MAX := 9             # drawings in the top stage's bubble at most

## Keeps a small copy of a drawing the robot just learned from, for its thought bubble (_talk_thought): the pads are
## wiped before a level is won, so it is kept now, while the drawing is there.
func _keep_drawing(label: String, strokes: Array, guess: String, ok: bool) -> void:
	var lines := _thumb(strokes)
	_learned.append({"label": label, "lines": lines, "guess": guess, "ok": ok})
	_seen[label] = lines


## A drawing's lines fitted into a box one unit across round (0, 0), with a point every 1/30 of it at most (it is
## drawn tiny, so fewer points look the same).
static func _thumb(strokes: Array) -> Array:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for s in strokes:
		for p in s:
			lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
			hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))
	var out := []
	if lo.x == INF:
		return out
	var side := maxf(maxf(hi.x - lo.x, hi.y - lo.y), 1.0)
	var mid := (lo + hi) / 2.0
	for s in strokes:
		if s.is_empty():
			continue
		var line := PackedVector2Array()
		for p in s:
			var q: Vector2 = ((p as Vector2) - mid) / side
			if line.is_empty() or q.distance_to(line[line.size() - 1]) >= 1.0 / 30.0:
				line.append(q)
		var end: Vector2 = ((s[s.size() - 1] as Vector2) - mid) / side
		if line[line.size() - 1] != end:
			line.append(end)
		if line.size() < 2:
			line.append(end + Vector2(0.01, 0.01))   # a dot
		out.append(line)
	return out


## The names the robot's lines use (TalkLines slots): level 3 and the top stage, the first two new doodles.
func _talk_names() -> Dictionary:
	if level_no != 3 or new_kinds.size() < 2:
		return {}
	return {"d1": new_kinds[0], "d2": new_kinds[1]}


## The robot's thought bubble when a level is won (PlayLevel): the kids' own drawings, small, each on a little sketch
## pad. Level 1: the pictures they traced. Level 2: a drawing, an arrow, and the robot's right guess in its bubble.
## Level 3: the new doodles it learned, each with a "+". The top stage: every doodle it knows now (the kids' latest
## drawing of each; one it was only given at the top stage's start, as its outline).
func _talk_thought() -> Callable:
	var pics := []      # [lines, new]
	var guess := ""
	var labels := []
	if top:
		for e in memory.examples:
			if not e["label"] in labels:
				labels.append(e["label"])
	elif level_no == 2:
		for e in _learned:
			if e["ok"]:
				pics = [[e["lines"], false]]
				guess = e["guess"]
	else:
		for e in _learned:
			if not e["label"] in labels and (level_no == 1 or e["label"] in new_kinds):
				labels.append(e["label"])
	for k in labels.slice(0, THOUGHT_MAX):
		pics.append([_seen[k] if _seen.has(k) else _thumb(OUTLINES[k]), level_no == 3 and not top])
	if pics.is_empty():
		return Callable()
	if guess != "":
		var item := _plain(guess)
		var lines: Array = pics[0][0]
		return func(ci: CanvasItem, at: Vector2, r: float):
			_thought_pad(ci, lines, at + Vector2(-0.46, 0.0) * r, 0.8 * r, false)
			_thought_arrow(ci, at, at + Vector2(0.2, 0.0) * r)
			var b := at + Vector2(0.58, 0.0) * r
			ci.draw_circle(b, 0.38 * r, Color("6fa866"))
			ci.draw_circle(b, 0.32 * r, Color("fffaf2"))
			Items.stamp(ci, item, b, 0.24 * r)
	var grid := _thought_grid(pics.size())
	var spots: Array = grid[0]
	var size: float = grid[1]
	return func(ci: CanvasItem, at: Vector2, r: float):
		for i in pics.size():
			_thought_pad(ci, pics[i][0], at + spots[i] * r, size * r, pics[i][1])


## Where n little pads go in the thought bubble, in rows (fuller rows in the middle): [centres, size], both in
## bubble radii.
static func _thought_grid(n: int) -> Array:
	var rows := 1 if n <= 3 else (2 if n <= 6 else 3)
	var counts := []
	for row in rows:
		counts.append(n / rows)
	for k in n % rows:
		counts[[1, 0, 2][k] if rows == 3 else k] += 1
	var size := minf(0.8, (1.9 if rows == 1 else 1.6) / maxf(counts.max(), rows) / 1.2)
	var gap := size * 1.2
	var out := []
	for row in rows:
		for c in counts[row]:
			out.append(Vector2((c - (counts[row] - 1) / 2.0) * gap, (row - (rows - 1) / 2.0) * gap))
	return [out, size]


## A little sketch pad `s` across at c with a drawing's lines on it (and a green "+" in its corner when `new`).
static func _thought_pad(ci: CanvasItem, lines: Array, c: Vector2, s: float, new: bool) -> void:
	var h := s / 2.0
	ci.draw_rect(Rect2(c.x - h - 2.0, c.y - h - 2.0, s + 4.0, s + 4.0), ACCENT.lightened(0.25))
	ci.draw_rect(Rect2(c.x - h, c.y - h, s, s), Color("fffaf2"))
	var k := s * 0.76
	ci.draw_set_transform(c, 0.0, Vector2(k, k))
	for line in lines:
		ci.draw_polyline(line, THOUGHT_INK, 2.6 / k)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if new:
		var b := c + Vector2(h, -h) * 0.9
		ci.draw_circle(b, 7.5, Color("6fa866"))
		ci.draw_line(b - Vector2(4, 0), b + Vector2(4, 0), Color.WHITE, 2.5)
		ci.draw_line(b - Vector2(0, 4), b + Vector2(0, 4), Color.WHITE, 2.5)


static func _thought_arrow(ci: CanvasItem, a: Vector2, b: Vector2) -> void:
	var col := Color("8a7a6e")
	var d := (b - a).normalized()
	ci.draw_line(a, b, col, 3.0)
	ci.draw_line(b, b - d.rotated(0.6) * 7.0, col, 3.0)
	ci.draw_line(b, b - d.rotated(-0.6) * 7.0, col, 3.0)


# ---------------------------------------------------------------- the frame

func _play_progress() -> bool:
	return traced > 0 or right > 0 or pads.any(func(d): return not d["strokes"].is_empty())


func _play_step(delta: float) -> void:
	idle_time += delta
	for i in pads.size():
		var d: Dictionary = pads[i]
		d["wobble"] = maxf(0.0, d["wobble"] - delta)
		if d["result"] != "":
			d["show"] -= delta
			if d["show"] <= 0.0:
				_new_target(i)
				if _won():
					_level_won()
					return
			continue
		if level_no == 1 and d["wait"] >= 0.0 and not _drawing_on(i):
			d["wait"] += delta
			if d["wait"] >= TRACE_AFTER:
				d["wait"] = -1.0
				_check_trace(i)
		elif level_no >= 2 and d["wait"] >= 0.0 and not _drawing_on(i):
			d["wait"] += delta
			if d["wait"] >= GUESS_AFTER and DoodleLearner.ink(d["strokes"]) >= MIN_INK:
				guess_pad(i)
	hint_time += delta
	if idle_time > HINT_AFTER and hint_time > HINT_EVERY:
		hint_time = 0.0
		for d in pads:
			if d["strokes"].is_empty() and d["result"] == "":
				d["wobble"] = 0.8   # the picture to draw wiggles


## The guided round (BeltLevel.GUIDE_QUIET) shows tracing the first drawing for the robot; the rest the kids trace
## themselves, with a hint after 10 s.
func _guide_taught() -> bool:
	return traced > 0


## The tutorial hand (level 1): trace the first line of an outline that isn't drawn yet, on the first pad with one.
## Nothing while a finger is drawing.
func _tutorial_move() -> Dictionary:
	if level_no != 1 or stage != "play" or not live.is_empty():
		return {}
	var which: Array = range(pads.size())
	if Players.count > 1:   # kids whose own pad isn't done yet come first (every pad needs its own trace)
		which = which.filter(func(i): return not part_done(i)) + which.filter(func(i): return part_done(i))
	for i in which:
		var d: Dictionary = pads[i]
		if d["result"] != "" or d["target"] == "":
			continue
		for line in OUTLINES[d["target"]]:
			if not _line_traced(i, line):
				var path := []
				for q in line:
					path.append(from_pad(i, q))
				return {"path": path}
	return {}


## Has most of one line of pad `i`'s outline been drawn over?
func _line_traced(i: int, line: Array) -> bool:
	var hit := 0
	var total := 0
	for k in range(line.size() - 1):
		var a: Vector2 = line[k]
		var b: Vector2 = line[k + 1]
		var steps := maxi(1, int(a.distance_to(b) / 10.0))
		for j in steps:
			total += 1
			if _near_ink(i, a.lerp(b, float(j) / steps)):
				hit += 1
	return hit >= total * 0.8


func _drawing_on(i: int) -> bool:
	for s in live.values():
		if s["pad"] == i:
			return true
	return false


# ---------------------------------------------------------------- drawing the table
# The art table from the map's bubble: paper pads with crayons beside them, sky blue (the map rim, 8fbfe0) as the
# accent. Each pad is a spiral-bound sketch pad. Each level has its own table cloth (PAPERS) and its own art things
# in the four gaps between the pads (DESK): a paint palette and splats, jars of crayons, then sticker sheets.

const ACCENT := Color("8fbfe0")
const CRAYONS := [Color("df5454"), Color("6f8fc4"), Color("f5c242")]
const DESK := [["palette", "splat", "palette", "splat"], ["jar", "roll", "jar", "roll"], ["stickers", "jar", "stickers", "splat"],
	["roll", "palette", "stickers", "jar"]]
const DESK_R := 318.0


## The scenery also follows where the pads lie (set each level: four places, or one at each kid's seat).
func _scenery_key() -> Array:
	return super() + [pad_angles.duplicate()]


## The still scenery, drawn once per look (BeltLevel.scenery): the cloth and its dotted grid, the art things between
## the pads, and under each pad its crayons, shadow and card back.
func _paint_scenery() -> void:
	var cloth: Color = PAPERS[look_index(PAPERS.size())]
	draw_table(cloth)
	# A soft dotted grid on the cloth, like a craft mat.
	for k in range(-6, 7):
		var o := k * 80.0
		var half := sqrt(maxf(0.0, 500.0 * 500.0 - o * o))
		cv.draw_line(CENTRE + Vector2(o, -half), CENTRE + Vector2(o, half), Color(cloth.darkened(0.05), 0.6), 2.0)
		cv.draw_line(CENTRE + Vector2(-half, o), CENTRE + Vector2(half, o), Color(cloth.darkened(0.05), 0.6), 2.0)
	var desk: Array = DESK[look_index(DESK.size())]
	var spots := desk_angles()
	for k in spots.size():
		var q := CENTRE + Vector2.from_angle(spots[k]) * DESK_R
		cv.draw_set_transform(q, facing(q), Vector2.ONE)
		_draw_desk_thing(desk[k], k)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in pads.size():
		_draw_pad_base(i)


func _process(delta: float) -> void:
	super(delta)
	_update_sheets()


## Each pad's paper, spiral, outline to trace, finished strokes and result only change on events (a stroke ends, a
## result shows, a new thing to draw), so each pad has its own baked sheet (a Baked over the scenery, under the live
## drawing) that is drawn again only when one of those changes: one draw call a frame instead of hundreds.
func _update_sheets() -> void:
	while _sheets.size() < pads.size():
		var k := _sheets.size()
		var b := Baked.new(_paint_sheet.bind(k), _sheet_area(k))
		b.show_behind_parent = true   # over the scenery (added after it), under the level's own drawing
		add_child(b)
		_sheets.append(b)
		_sheet_was.append(null)
	for k in _sheets.size():
		_sheets[k].visible = k < pads.size()
		if k >= pads.size():
			continue
		var d: Dictionary = pads[k]
		var st: Array = d["strokes"]
		var key := [_sheet_area(k), d["result"], d["guess"], d["target"], level_no, st.size(),
			st[-1][0] if not st.is_empty() else Vector2.INF]
		if key != _sheet_was[k]:
			_sheet_was[k] = key
			_sheets[k].area = key[0]
			_sheets[k].rebake()


## The part of the table pad k's sheet keeps: the pad and the guess bubble above it, however it is turned. Its corner
## sits on a whole screen pixel (the scale as Baked works it out), so the sheet's pixels line up with the screen's
## and its straight edges stay as crisp as when drawn live.
func _sheet_area(k: int) -> Rect2:
	var px := maxf(0.25, minf(get_window().size.x / get_viewport_rect().size.x,
		get_window().size.y / get_viewport_rect().size.y))
	var at := ((pad_pos(k) - Vector2(200, 200)) * px).round() / px
	return Rect2(at, Vector2(400, 400))


func _paint_sheet(ci: CanvasItem, k: int) -> void:
	if k >= pads.size():
		return
	cv = ci
	_draw_pad(k, true)
	cv = self
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## What moves, every frame, over the scenery and the pads' sheets: the lines being drawn, the badges, the kids'
## lights, the level dots and ripples.
func _draw() -> void:
	for i in pads.size():
		_draw_pad(i, false)
	if Players.count > 1:
		var lit := part_lights()
		for k in Players.count:   # the kids' lights, as Players.draw_part_lights draws them: one picture a frame each
			var on: bool = k < lit.size() and lit[k]
			stamp("draw light %s" % on, Vector2(30, 30), _paint_light.bind(on), Players.light_pos(k, LIGHT_R))
	var key := "draw dots %d %d %s %s %s" % [level_count() + (1 if has_top() else 0), stage_no(),
		stage in ["level_done", "done"], has_top(), top]
	stamp(key, Vector2(48, 148), draw_level_dots.bind(132.0, Vector2.ZERO), CENTRE)   # one picture a frame (Stamp)
	draw_ripples()


## Art things lying on the table between the pads (drawn upright for the nearest side).
func _draw_desk_thing(kind: String, k: int) -> void:
	match kind:
		"palette":
			Items._ellipse(cv, Vector2(0, 5), 50.0, 36.0, Color(0, 0, 0, 0.06))
			Items._ellipse(cv, Vector2.ZERO, 50.0, 36.0, Color("e8cfa6"))
			cv.draw_circle(Vector2(26, 10), 9.0, PAPERS[look_index(PAPERS.size())])   # the thumb hole
			var blobs := [Color("df5454"), Color("f5c242"), Color("6f8fc4"), Color("8cc084"), Color("f2b7c6")]
			for m in blobs.size():
				cv.draw_circle(Vector2.from_angle(PI * 0.75 + m * 0.62) * 26.0 + Vector2(4, -2), 8.0, blobs[m])
		"splat":
			var col: Color = [ACCENT, Color("f2b7c6"), Color("f5c242"), Color("8cc084")][k]
			cv.draw_circle(Vector2.ZERO, 22.0, Color(col, 0.55))
			for m in 6:
				cv.draw_circle(Vector2.from_angle(m * 1.1 + k) * (26.0 + 6.0 * (m % 3)), 5.0 + (m % 2) * 3.0, Color(col, 0.55))
		"jar":
			for m in 4:   # crayons standing in the jar, seen from above as their tips round the rim
				var c := Vector2.from_angle(m * TAU / 4.0 + 0.4) * 14.0
				cv.draw_circle(c, 9.0, CRAYONS[m % CRAYONS.size()] if m < 3 else Color("8cc084"))
				cv.draw_circle(c, 4.0, (CRAYONS[m % CRAYONS.size()] if m < 3 else Color("8cc084")).darkened(0.2))
			cv.draw_circle(Vector2(0, 4), 34.0, Color(0, 0, 0, 0.06))
			cv.draw_arc(Vector2.ZERO, 31.0, 0, TAU, 40, ACCENT, 7.0)
			cv.draw_arc(Vector2.ZERO, 31.0, PI * 1.1, PI * 1.5, 12, Color(1, 1, 1, 0.6), 3.0)
		"roll":
			Things._soft_poly(cv, PackedVector2Array([Vector2(-48, -12), Vector2(48, -12), Vector2(48, 12), Vector2(-48, 12)]),
				10.0, Color(0, 0, 0, 0.05))
			Things._soft_poly(cv, PackedVector2Array([Vector2(-48, -16), Vector2(48, -16), Vector2(48, 10), Vector2(-48, 10)]),
				10.0, Color("fffaf2"))
			Items._ellipse(cv, Vector2(48, -3), 8.0, 13.0, Color("efe4d4"))
			cv.draw_line(Vector2(-30, -16), Vector2(-30, 10), Color(ACCENT, 0.8), 4.0)   # a ribbon round the roll
		"stickers":
			Things._soft_poly(cv, PackedVector2Array([Vector2(-40, -34), Vector2(40, -34), Vector2(40, 38), Vector2(-40, 38)]),
				8.0, Color(0, 0, 0, 0.06))
			Things._soft_poly(cv, PackedVector2Array([Vector2(-40, -38), Vector2(40, -38), Vector2(40, 34), Vector2(-40, 34)]),
				8.0, Color("fffaf2"))
			var kinds := ["star", "heart", "moon", "star"]
			var cols := [Color("f5c242"), Color("f2a7b5"), ACCENT, Color("8cc084")]
			for m in 4:
				var c := Vector2(-18 + (m % 2) * 36, -14 + (m / 2) * 32)
				Things.draw(cv, {"kind": kinds[m], "colour": cols[m], "size": 1.0}, c, 13.0)


## A crayon lying on the table: a rounded body, a paper wrapper and a cone tip, pointing +x.
func _draw_crayon(at: Vector2, col: Color) -> void:
	Things._soft_poly(cv, PackedVector2Array([at + Vector2(-22, -2), at + Vector2(16, -2), at + Vector2(16, 10),
		at + Vector2(-22, 10)]), 4.0, Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, PackedVector2Array([at + Vector2(-22, -6), at + Vector2(16, -6), at + Vector2(16, 6),
		at + Vector2(-22, 6)]), 4.0, col)
	cv.draw_line(at + Vector2(-10, -6), at + Vector2(-10, 6), Color(1, 1, 1, 0.5), 3.0)   # the paper wrapper's edges
	cv.draw_line(at + Vector2(6, -6), at + Vector2(6, 6), Color(1, 1, 1, 0.5), 3.0)
	cv.draw_line(at + Vector2(-20, -3), at + Vector2(12, -3), Color(1, 1, 1, 0.3), 2.0)
	cv.draw_colored_polygon(PackedVector2Array([at + Vector2(16, -5), at + Vector2(27, 0), at + Vector2(16, 5)]), col.darkened(0.15))


## The still part of pad `i` (scenery): the crayons lying beside it and the sketch pad's soft shadow and card back.
func _draw_pad_base(i: int) -> void:
	var p := pad_pos(i)
	cv.draw_set_transform(p, facing(p), Vector2.ONE)
	# Crayons lying beside the pad (towards the edge of the table).
	for k in 3:
		_draw_crayon(Vector2(-50.0 + k * 50.0 - 4.0, PAD_HALF + 30), CRAYONS[k])
	var shadow := PackedVector2Array()
	for c in [Vector2(-PAD_HALF, -PAD_HALF), Vector2(PAD_HALF, -PAD_HALF), Vector2(PAD_HALF, PAD_HALF), Vector2(-PAD_HALF, PAD_HALF)]:
		shadow.append(c + Vector2(4, 7))
	Things._soft_poly(cv, shadow, 8.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-PAD_HALF - 4, -PAD_HALF - 4), Vector2(PAD_HALF + 4, -PAD_HALF - 4),
		Vector2(PAD_HALF + 4, PAD_HALF + 4), Vector2(-PAD_HALF - 4, PAD_HALF + 4)]), 10.0, ACCENT.lightened(0.25))   # card back
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Pad `i` over its base, in this order: the paper (coloured by the result), the spiral binding along its top (it
## overlaps the paper's edge), the outline to trace, the drawing, any line being drawn, the badge and the result.
## `sheet` true: the parts that change only on events (its baked sheet: all but the lines being drawn and the badge);
## false: only those two, every frame. The badge sits in a corner and the result's picture and bubble keep clear of
## it, and a pad shows no line being drawn while it has a result, so the order on screen stays the same.
func _draw_pad(i: int, sheet: bool) -> void:
	var d: Dictionary = pads[i]
	var p := pad_pos(i)
	if not sheet:
		for st in live.values():
			if st["pad"] == i:
				cv.draw_set_transform(p, facing(p), Vector2.ONE)
				_crayon_line(st["points"], Color("4a3b33"))
				cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# What to draw (levels 2 and 3): a little picture badge in the corner (it wobbles: one picture a frame).
		if level_no >= 2:
			var w: float = d["wobble"]
			var c := Vector2(-PAD_HALF + 26, -PAD_HALF + 30)
			stamp("draw badge %s" % d["target"], Vector2(32, 32), _paint_badge.bind(d["target"]), p + c.rotated(facing(p)),
				facing(p) + sin(w * 24.0) * 0.25 * minf(w, 1.0))
		return
	cv.draw_set_transform(p, facing(p), Vector2.ONE)
	var corners := PackedVector2Array([Vector2(-PAD_HALF, -PAD_HALF), Vector2(PAD_HALF, -PAD_HALF),
		Vector2(PAD_HALF, PAD_HALF), Vector2(-PAD_HALF, PAD_HALF)])
	var paper := Color("fffaf2")
	if d["result"] == "right":
		paper = Color("eef6e6")
	elif d["result"] == "wrong":
		paper = Color("fbeedd")
	Things._soft_poly(cv, corners, 6.0, paper)
	for k in 9:
		var x := -PAD_HALF + 20.0 + k * 20.0
		cv.draw_arc(Vector2(x, -PAD_HALF - 2.0), 6.0, PI * 0.95, PI * 2.05, 8, Color("8a7a6e"), 3.0)
	# Level 1: the dotted outline to trace.
	if level_no == 1 and d["result"] == "":
		for line in OUTLINES[d["target"]]:
			_dotted(line)
	# The drawing so far, and any line still being drawn.
	var ink := Color("4a3b33")
	for st in d["strokes"]:
		_crayon_line(st, ink)
	# The result: in level 1 the outline comes alive in colour; later, the robot's guess in a thought bubble.
	if d["result"] != "":
		if level_no == 1:
			Things.draw(cv, _plain(d["target"]), Vector2.ZERO, 70.0)
		else:
			var b := Vector2(0, -PAD_HALF - 40.0)
			var ring := Color("6fa866") if d["result"] == "right" else Color("eeb050")
			for k in 2:
				cv.draw_circle(b + Vector2(18 + k * 10, -30 - k * 12), 4.0 + k * 2.0, Color("fffaf2"))
			cv.draw_circle(b + Vector2(0, 3), 35.0, Color(0, 0, 0, 0.07))
			cv.draw_circle(b, 35.0, ring)
			cv.draw_circle(b, 30.0, Color("fffaf2"))
			cv.draw_arc(b, 24.0, PI * 1.1, PI * 1.45, 8, Color(ACCENT, 0.7), 4.0)
			if d["guess"] != "":
				Things.draw(cv, _plain(d["guess"]), b, 23.0)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _paint_light(on: bool) -> void:
	if on:
		cv.draw_circle(Vector2.ZERO, Players.LIGHT_R * 1.9, Color(Players.LIGHT_ON, 0.25))
	cv.draw_circle(Vector2.ZERO, Players.LIGHT_R, Players.LIGHT_ON if on else Players.LIGHT_OFF)
	cv.draw_arc(Vector2.ZERO, Players.LIGHT_R, 0.0, TAU, 32, Players.LIGHT_RIM, 3.0, true)


## The badge showing what to draw (a stamp; its shadow turns with it, as it always did).
func _paint_badge(kind: String) -> void:
	cv.draw_circle(Vector2(0, 3), 24.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, 24.0, ACCENT)
	cv.draw_circle(Vector2.ZERO, 20.0, Color("f3eadf"))
	Things.draw(cv, _plain(kind), Vector2.ZERO, 16.0)


static func _plain(kind: String) -> Dictionary:
	return {"kind": kind, "colour": Things.KINDS[kind]["colour"], "size": 1.0}


func _crayon_line(pts: PackedVector2Array, col: Color) -> void:
	if pts.size() >= 2:
		cv.draw_polyline(pts, col, 7.0)
	for k in [0, pts.size() - 1]:
		if pts.size() > 0:
			cv.draw_circle(pts[k], 3.5, col)


func _dotted(line: Array) -> void:
	for k in range(line.size() - 1):
		var a: Vector2 = line[k]
		var b: Vector2 = line[k + 1]
		var n := maxi(1, int(a.distance_to(b) / 14.0))
		for j in n:
			cv.draw_circle(a.lerp(b, float(j) / n), 3.0, ACCENT.darkened(0.12))
