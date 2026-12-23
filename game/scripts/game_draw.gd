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
## level"): three known ones from the easy-to-trace outlines (TRACE_OK), and two new ones for level 3 that look a bit
## like a known one (the nearest outlines, so the robot's wrong first guess makes sense). Pads take them in a shuffled
## order. `fixed = true` plays the old run (house, tree, kite; umbrella, cup; in that order), for the checks.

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
const NEAR_PICK := 4               # level 3's new doodles come from this many outlines nearest a known one
const MIN_APART := 2.5             # doodles picked together must be at least this far apart to the robot's eyes
const RIGHT_TO_WIN := 3
const PAPERS := [Color("dcecf6"), Color("fbe3d6"), Color("e6def2")]   # the table cloth, by level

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
var live := {}                     # touch index -> {pad, points}
var next_target := 0
var traced := 0                    # level 1: outlines traced
var right := 0                     # level 2: right guesses
var new_right := {}                # level 3: which new doodles the robot has got right
var idle_time := 0.0
var hint_time := 0.0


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
	if n == 1:
		memory.clear()
		pick_doodles()
	elif known.is_empty():
		pick_doodles()
	order = _targets().duplicate()
	if not fixed:
		order.shuffle()
	pads.clear()
	for i in PAD_ANGLES.size():
		pads.append({"strokes": [], "target": "", "wait": -1.0, "result": "", "show": 0.0, "guess": "", "wobble": 0.0})
		_new_target(i)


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
	return CENTRE + Vector2.from_angle(deg_to_rad(PAD_ANGLES[i])) * PAD_R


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
		traced += 1
		_show(i, "right", label)
		robot.set_mood("happy", 0.8)


## Levels 2 and 3: the robot guesses pad `i`'s drawing.
func guess_pad(i: int) -> void:
	var g := memory.guess(pads[i]["strokes"])
	var target: String = pads[i]["target"]
	var ok: bool = g["label"] == target
	if ok:
		right += 1
		if level_no == 3:
			new_right[target] = true
		robot.set_mood("happy", 0.8)
	else:
		robot.set_mood("oops", 0.8)
	memory.add(pads[i]["strokes"], target)   # right or wrong, it keeps the drawing with its real name
	_show(i, "right" if ok else "wrong", g["label"])


func _show(i: int, result: String, guess: String) -> void:
	pads[i]["result"] = result
	pads[i]["guess"] = guess
	pads[i]["show"] = SHOW_SECONDS
	pads[i]["wait"] = -1.0
	Sfx.play("happy" if result == "right" else "oops", 0.8)
	for idx in live.keys():
		if live[idx]["pad"] == i:
			live.erase(idx)


func _won() -> bool:
	match level_no:
		1:
			return known.all(func(k): return memory.knows(k)) and traced >= known.size()
		2:
			return right >= RIGHT_TO_WIN
		_:
			return new_right.size() >= new_kinds.size()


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
const DESK := [["palette", "splat", "palette", "splat"], ["jar", "roll", "jar", "roll"], ["stickers", "jar", "stickers", "splat"]]
const DESK_R := 318.0


func _draw() -> void:
	var cloth: Color = PAPERS[(level_no - 1) % PAPERS.size()]
	draw_table(cloth)
	# A soft dotted grid on the cloth, like a craft mat.
	for k in range(-6, 7):
		var o := k * 80.0
		var half := sqrt(maxf(0.0, 500.0 * 500.0 - o * o))
		draw_line(CENTRE + Vector2(o, -half), CENTRE + Vector2(o, half), Color(cloth.darkened(0.05), 0.6), 2.0)
		draw_line(CENTRE + Vector2(-half, o), CENTRE + Vector2(half, o), Color(cloth.darkened(0.05), 0.6), 2.0)
	var desk: Array = DESK[(level_no - 1) % DESK.size()]
	for k in 4:
		var q := CENTRE + Vector2.from_angle(PI / 4.0 + k * PI / 2.0) * DESK_R
		draw_set_transform(q, facing(q), Vector2.ONE)
		_draw_desk_thing(desk[k], k)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in pads.size():
		_draw_pad(i)
	draw_level_dots()
	draw_ripples()


## Art things lying on the table between the pads (drawn upright for the nearest side).
func _draw_desk_thing(kind: String, k: int) -> void:
	match kind:
		"palette":
			Items._ellipse(self, Vector2(0, 5), 50.0, 36.0, Color(0, 0, 0, 0.06))
			Items._ellipse(self, Vector2.ZERO, 50.0, 36.0, Color("e8cfa6"))
			draw_circle(Vector2(26, 10), 9.0, PAPERS[(level_no - 1) % PAPERS.size()])   # the thumb hole
			var blobs := [Color("df5454"), Color("f5c242"), Color("6f8fc4"), Color("8cc084"), Color("f2b7c6")]
			for m in blobs.size():
				draw_circle(Vector2.from_angle(PI * 0.75 + m * 0.62) * 26.0 + Vector2(4, -2), 8.0, blobs[m])
		"splat":
			var col: Color = [ACCENT, Color("f2b7c6"), Color("f5c242"), Color("8cc084")][k]
			draw_circle(Vector2.ZERO, 22.0, Color(col, 0.55))
			for m in 6:
				draw_circle(Vector2.from_angle(m * 1.1 + k) * (26.0 + 6.0 * (m % 3)), 5.0 + (m % 2) * 3.0, Color(col, 0.55))
		"jar":
			for m in 4:   # crayons standing in the jar, seen from above as their tips round the rim
				var c := Vector2.from_angle(m * TAU / 4.0 + 0.4) * 14.0
				draw_circle(c, 9.0, CRAYONS[m % CRAYONS.size()] if m < 3 else Color("8cc084"))
				draw_circle(c, 4.0, (CRAYONS[m % CRAYONS.size()] if m < 3 else Color("8cc084")).darkened(0.2))
			draw_circle(Vector2(0, 4), 34.0, Color(0, 0, 0, 0.06))
			draw_arc(Vector2.ZERO, 31.0, 0, TAU, 40, ACCENT, 7.0)
			draw_arc(Vector2.ZERO, 31.0, PI * 1.1, PI * 1.5, 12, Color(1, 1, 1, 0.6), 3.0)
		"roll":
			Things._soft_poly(self, PackedVector2Array([Vector2(-48, -12), Vector2(48, -12), Vector2(48, 12), Vector2(-48, 12)]),
				10.0, Color(0, 0, 0, 0.05))
			Things._soft_poly(self, PackedVector2Array([Vector2(-48, -16), Vector2(48, -16), Vector2(48, 10), Vector2(-48, 10)]),
				10.0, Color("fffaf2"))
			Items._ellipse(self, Vector2(48, -3), 8.0, 13.0, Color("efe4d4"))
			draw_line(Vector2(-30, -16), Vector2(-30, 10), Color(ACCENT, 0.8), 4.0)   # a ribbon round the roll
		"stickers":
			Things._soft_poly(self, PackedVector2Array([Vector2(-40, -34), Vector2(40, -34), Vector2(40, 38), Vector2(-40, 38)]),
				8.0, Color(0, 0, 0, 0.06))
			Things._soft_poly(self, PackedVector2Array([Vector2(-40, -38), Vector2(40, -38), Vector2(40, 34), Vector2(-40, 34)]),
				8.0, Color("fffaf2"))
			var kinds := ["star", "heart", "moon", "star"]
			var cols := [Color("f5c242"), Color("f2a7b5"), ACCENT, Color("8cc084")]
			for m in 4:
				var c := Vector2(-18 + (m % 2) * 36, -14 + (m / 2) * 32)
				Things.draw(self, {"kind": kinds[m], "colour": cols[m], "size": 1.0}, c, 13.0)


## A crayon lying on the table: a rounded body, a paper wrapper and a cone tip, pointing +x.
func _draw_crayon(at: Vector2, col: Color) -> void:
	Things._soft_poly(self, PackedVector2Array([at + Vector2(-22, -2), at + Vector2(16, -2), at + Vector2(16, 10),
		at + Vector2(-22, 10)]), 4.0, Color(0, 0, 0, 0.07))
	Things._soft_poly(self, PackedVector2Array([at + Vector2(-22, -6), at + Vector2(16, -6), at + Vector2(16, 6),
		at + Vector2(-22, 6)]), 4.0, col)
	draw_line(at + Vector2(-10, -6), at + Vector2(-10, 6), Color(1, 1, 1, 0.5), 3.0)   # the paper wrapper's edges
	draw_line(at + Vector2(6, -6), at + Vector2(6, 6), Color(1, 1, 1, 0.5), 3.0)
	draw_line(at + Vector2(-20, -3), at + Vector2(12, -3), Color(1, 1, 1, 0.3), 2.0)
	draw_colored_polygon(PackedVector2Array([at + Vector2(16, -5), at + Vector2(27, 0), at + Vector2(16, 5)]), col.darkened(0.15))


func _draw_pad(i: int) -> void:
	var d: Dictionary = pads[i]
	var p := pad_pos(i)
	draw_set_transform(p, facing(p), Vector2.ONE)
	# Crayons lying beside the pad (towards the edge of the table).
	for k in 3:
		_draw_crayon(Vector2(-50.0 + k * 50.0 - 4.0, PAD_HALF + 30), CRAYONS[k])
	# The sketch pad: a soft shadow, the paper, and a blue spiral binding along its top.
	var corners := PackedVector2Array([Vector2(-PAD_HALF, -PAD_HALF), Vector2(PAD_HALF, -PAD_HALF),
		Vector2(PAD_HALF, PAD_HALF), Vector2(-PAD_HALF, PAD_HALF)])
	var shadow := PackedVector2Array()
	for c in corners:
		shadow.append(c + Vector2(4, 7))
	Things._soft_poly(self, shadow, 8.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(self, PackedVector2Array([Vector2(-PAD_HALF - 4, -PAD_HALF - 4), Vector2(PAD_HALF + 4, -PAD_HALF - 4),
		Vector2(PAD_HALF + 4, PAD_HALF + 4), Vector2(-PAD_HALF - 4, PAD_HALF + 4)]), 10.0, ACCENT.lightened(0.25))   # card back
	var paper := Color("fffaf2")
	if d["result"] == "right":
		paper = Color("eef6e6")
	elif d["result"] == "wrong":
		paper = Color("fbeedd")
	Things._soft_poly(self, corners, 6.0, paper)
	for k in 9:
		var x := -PAD_HALF + 20.0 + k * 20.0
		draw_arc(Vector2(x, -PAD_HALF - 2.0), 6.0, PI * 0.95, PI * 2.05, 8, Color("8a7a6e"), 3.0)
	# Level 1: the dotted outline to trace.
	if level_no == 1 and d["result"] == "":
		for line in OUTLINES[d["target"]]:
			_dotted(line)
	# The drawing so far, and any line still being drawn.
	var ink := Color("4a3b33")
	for st in d["strokes"]:
		_crayon_line(st, ink)
	for st in live.values():
		if st["pad"] == i:
			_crayon_line(st["points"], ink)
	# What to draw (levels 2 and 3): a little picture badge in the corner.
	if level_no >= 2:
		var w: float = d["wobble"]
		var c := Vector2(-PAD_HALF + 26, -PAD_HALF + 30)
		draw_set_transform(p + c.rotated(facing(p)), facing(p) + sin(w * 24.0) * 0.25 * minf(w, 1.0), Vector2.ONE)
		draw_circle(Vector2(0, 3), 24.0, Color(0, 0, 0, 0.07))
		draw_circle(Vector2.ZERO, 24.0, ACCENT)
		draw_circle(Vector2.ZERO, 20.0, Color("f3eadf"))
		Things.draw(self, _plain(d["target"]), Vector2.ZERO, 16.0)
		draw_set_transform(p, facing(p), Vector2.ONE)
	# The result: in level 1 the outline comes alive in colour; later, the robot's guess in a thought bubble.
	if d["result"] != "":
		if level_no == 1:
			Things.draw(self, _plain(d["target"]), Vector2.ZERO, 70.0)
		else:
			var b := Vector2(0, -PAD_HALF - 40.0)
			var ring := Color("6fa866") if d["result"] == "right" else Color("eeb050")
			for k in 2:
				draw_circle(b + Vector2(18 + k * 10, -30 - k * 12), 4.0 + k * 2.0, Color("fffaf2"))
			draw_circle(b + Vector2(0, 3), 35.0, Color(0, 0, 0, 0.07))
			draw_circle(b, 35.0, ring)
			draw_circle(b, 30.0, Color("fffaf2"))
			draw_arc(b, 24.0, PI * 1.1, PI * 1.45, 8, Color(ACCENT, 0.7), 4.0)
			if d["guess"] != "":
				Things.draw(self, _plain(d["guess"]), b, 23.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _plain(kind: String) -> Dictionary:
	return {"kind": kind, "colour": Things.KINDS[kind]["colour"], "size": 1.0}


func _crayon_line(pts: PackedVector2Array, col: Color) -> void:
	if pts.size() >= 2:
		draw_polyline(pts, col, 7.0)
	for k in [0, pts.size() - 1]:
		if pts.size() > 0:
			draw_circle(pts[k], 3.5, col)


func _dotted(line: Array) -> void:
	for k in range(line.size() - 1):
		var a: Vector2 = line[k]
		var b: Vector2 = line[k + 1]
		var n := maxi(1, int(a.distance_to(b) / 14.0))
		for j in n:
			draw_circle(a.lerp(b, float(j) / n), 3.0, ACCENT.darkened(0.12))
