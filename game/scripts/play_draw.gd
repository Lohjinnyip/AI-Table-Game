extends "res://scripts/game_draw.gd"
## World 12, "Art table", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: every world a sandbox with the
## robot's wishes as a picture, done wishes making the world grow). AI idea: recognising drawings. The robot learns
## what things look like from the kids' drawings, and can only guess what it has seen.
##
## No levels and nothing to finish. The art table is open from the start:
##   Play:   paper pads lie round the robot (one at each kid's seat with 2 to 4 players), each with a row of picture
##           badges at its edge (the tray). Draw anything with a finger, several kids at once. Lift your finger and
##           the robot has a guess: a little thought bubble over the pad with its picture ("?" while it knows nothing).
##           Tap the picture of what you drew: same as its guess, a green tick and it keeps the drawing; another one,
##           it learns the drawing under that name (a "+"). Tapping a badge on an empty pad first lays a dotted outline
##           of it to trace (for little ones), and names the drawing, so the robot's guess is checked by itself.
##   Wish:   the robot's thought cloud shows a doodle it wants to see ("can you show me a kite?"); its dots fill each
##           time it recognises one right. From the fourth wish on it asks for two at once. The doodles vary every
##           wish (a new order each visit), and the tray mixes in look-alikes as the table grows.
##   Grows:  each wish done, a new look (cloth and frame colours) and, the first three times, something new:
##           a crayon box (colours to draw with: tap a crayon), a gallery (finished drawings fly to frames between the
##           pads; tap one and the robot says what it is), and the robot's own easel (tap a picture card beside it:
##           the robot draws it from the drawings it learned, or shows "?" if it has never seen one).
## Never stuck: the tray always has the wished doodle, every named drawing teaches the robot (a wrong guess also
## forgets the one example that misled it), so a robot shown the doodle soon gets it right, and the dots fill.
## The hint hand shows the first round (tap a picture, trace it), then only after HINT_QUIET seconds with no progress.

const KEY := "play_draw"
const KEY_TWO := "play_draw2"
const ASK_SECONDS := 12.0          # a guess nobody answers: the page turns after this long
const RESULT_SECONDS := 1.8
const TRACE_WAIT := 2.5            # a named pad whose outline isn't traced yet waits this long after a lift
const TRACE_ENOUGH := 0.75         # ... unless this much of the outline is drawn over
const MEMORY_EACH := 5             # the robot keeps at most this many drawings of each thing (the oldest goes)
const SCRIBBLE_INK := 4200.0       # more ink than this on one page: a fresh page
const STILL_END := 8.0             # a drawing finger still this long (a cup): its line ends
const CHEER_SECONDS := 2.6
const HINT_QUIET := 20.0
const LEARNED_FLIP := 0.9          # a named drawing the robot got wrong: its wrong guess shows this long first
const TOYS: Array[String] = ["crayons", "gallery", "easel"]
const RINGS := ["ask", "right", "wrong", "learned"]

## The pads sit a little further in than game_draw's (PAD_R 330), so the trays at their edge stay inside the "How to
## play" pill's ring (HowToPlay.R 494 +- 25), which shows while the hand taps the first one.
const PAD_RADIUS := 312.0
const TRAY_Y := PAD_HALF + 28.0
const TRAY_GAP := 54.0
const TRAY_R := 24.0
const TRAY_PIC := 16.0
const TRAY_HALF := Vector2(28, 30)
const CRAYON_X := PAD_HALF + 30.0
const CRAYON_YS := [-48.0, 0.0, 48.0]
## The crayon box: ink, red, blue on the left of a pad; green, orange, purple on the right.
const INKS := [Color("4a3b33"), Color("df5454"), Color("5f86c4"), Color("5fa35a"), Color("e8963a"), Color("9a72c2")]
const BUBBLE_Y := -PAD_HALF - 42.0
const BUBBLE_R := 38.0
const BUBBLE_HALF := Vector2(50, 58)
const SPOT_R := 196.0              # the wish cloud and the robot's thought, in gaps between the pads
const GALLERY_R := 332.0
const FRAME_HALF := 40.0
const FRAME_ART := 58.0
const EASEL_R := 186.0
const EASEL_HALF := 44.0
const EASEL_ART := 66.0
const EASEL_SECONDS := 2.4
const ROBOT_INK := Color("4f78b0")
const FLIGHT_SECONDS := 0.7
const FRAME_SHOW := 2.2

## The looks, one per wish (then round again): the cloth, and the colour of the frames and pad backs. The first two
## have art things lying in the gaps (before the gallery takes them).
const LOOKS := [
	{"cloth": Color("dcecf6"), "trim": Color("8fbfe0"), "desk": ["palette", "splat", "palette", "splat"]},
	{"cloth": Color("fbe3d6"), "trim": Color("eeb07a"), "desk": ["jar", "roll", "jar", "roll"]},
	{"cloth": Color("e6def2"), "trim": Color("b39ddb"), "desk": []},
	{"cloth": Color("e2f1e6"), "trim": Color("8cc084"), "desk": []},
	{"cloth": Color("f8edc8"), "trim": Color("e0bf94"), "desk": []},
]

var grow := 0                      # wishes come true this visit
var wish_kinds: Array = []         # the doodles the robot wishes to see (one, or two from the fourth wish)
var wish_need := 3                 # right guesses it wants of each
var wish_got := {}                 # kind -> right guesses so far
var subjects: Array = []           # the tray's pictures (the same at every pad)
var play := "play"                 # "play", or "cheer" while a wish comes true
var cloud_pop := -1.0
var inks := {}                     # touch index -> {pad, points, col, moved}
var toys := {}                     # toy -> {in: 0..1 popping in}
var gallery: Array = []            # per frame: {pos, rot, lines, cols, strokes, label, show, guess, baked}
var next_frame := 0
var flights: Array = []            # drawings flying to a frame: {lines, cols, side, from, rot, j, t}
var easel := {}                    # {pos, rot, kind, lines, state (idle, drawing, done), t, ask, baked}
var drawings := {}                 # kind -> the robot's kept drawings: [{lines, cols}]
var wish_drawn: Array = []         # this wish's drawings it got right (small), for its lesson thought
var spot := {}                     # "cloud", "thought", "easel" -> place
var tray_pop := {}                 # "pad kind" -> seconds since tapped
var _queue: Array = []
var _queue_at := 0
var _base_made := false
var _outline_pics := {}


func restart() -> void:
	grow = 0
	play = "play"
	cloud_pop = -1.0
	inks.clear()
	flights.clear()
	tray_pop.clear()
	drawings.clear()
	wish_drawn.clear()
	memory.clear()
	_seen.clear()
	toys.clear()
	for g in gallery:
		if is_instance_valid(g["baked"]):
			g["baked"].queue_free()
	gallery.clear()
	next_frame = 0
	if not easel.is_empty() and is_instance_valid(easel["baked"]):
		easel["baked"].queue_free()
	easel = {}
	_queue = _make_queue()
	_queue_at = 0
	wish_kinds = []
	super()


# ---------------------------------------------------------------- opening and growing

func _start_level(_n: int) -> void:
	stage = "free"   # (game_draw's own touch code only acts in "play": every touch comes here)
	phase_time = 0.0
	pad_angles = PAD_ANGLES.duplicate()
	if Players.count > 1:
		pad_angles = Players.seats.map(func(a): return rad_to_deg(a))
	pads.clear()
	for i in pad_angles.size():
		pads.append({"colour": INKS[0]})
		_fresh(i)
	_place_spots()
	if talk != null:
		talk.thought_at = spot["thought"]
	_new_wish()
	_make_pictures()
	goal_at = time


## A visit's doodle order: all twelve shuffled, an easy one to trace first.
func _make_queue() -> Array:
	var q: Array = OUTLINES.keys()
	q.shuffle()
	for k in q:
		if k in TRACE_OK:
			q.erase(k)
			q.push_front(k)
			break
	return q


func _next_kind(avoid: Array) -> String:
	for tries in _queue.size() * 2:
		if _queue_at > 0 and _queue_at % _queue.size() == 0:
			var last: String = _queue[-1]
			_queue.shuffle()
			if _queue[0] == last:
				_queue.reverse()
		var k: String = _queue[_queue_at % _queue.size()]
		_queue_at += 1
		if not k in avoid:
			return k
	return OUTLINES.keys()[0]


func _new_wish() -> void:
	var was := wish_kinds.duplicate()
	wish_kinds = []
	var n := 2 if grow >= 3 else 1
	for k in n:
		wish_kinds.append(_next_kind(was + wish_kinds))
	wish_need = 3 if n == 1 else 2
	wish_got = {}
	for k in wish_kinds:
		wish_got[k] = 0
	wish_drawn.clear()
	subjects = _pick_subjects()


func _outline_pic(k: String) -> PackedFloat32Array:
	if not _outline_pics.has(k):
		_outline_pics[k] = DoodleLearner.picture(OUTLINES[k])
	return _outline_pics[k]


## The tray: the wished doodles, then (as the table grows) look-alikes of the first, the rest clearly different.
func _pick_subjects() -> Array:
	var count := 3 if grow < 2 else 4
	var like := 0 if grow < 2 else (1 if grow < 5 else 2)
	var out: Array = wish_kinds.duplicate()
	var rest: Array = OUTLINES.keys().filter(func(k): return not k in out)
	rest.shuffle()
	var first: String = wish_kinds[0]
	rest.sort_custom(func(a, b): return DoodleLearner._dist(_outline_pic(a), _outline_pic(first)) \
		< DoodleLearner._dist(_outline_pic(b), _outline_pic(first)))
	for k in rest.slice(0, like):
		if out.size() < count:
			out.append(k)
	var far: Array = rest.slice(like)
	far.shuffle()
	for k in far:
		if out.size() < count and out.all(func(o): return DoodleLearner._dist(_outline_pic(k), _outline_pic(o)) >= MIN_APART):
			out.append(k)
	for k in far:
		if out.size() < count and not k in out:
			out.append(k)
	out.shuffle()
	return out


## A wish came true: a dance, the robot's lesson, a star for the team; then the table grows (_grow).
func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)   # (with its "tada")
	robot.celebrate = true
	talk_lesson(_wish_key(), _talk_thought())
	goal_reached()   # (Team.star)


func _grow() -> void:
	grow += 1
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	if grow <= TOYS.size():
		_add_toy(TOYS[grow - 1])
	_new_wish()
	_make_pictures()
	for g in gallery:   # the frames take the new look
		g["baked"].rebake()
	if not easel.is_empty():
		easel["baked"].rebake()
	Sfx.play("sparkle")
	for k in [KEY, KEY_TWO]:
		talked.erase(k + " goal")
		talked.erase(k + " lesson")
	_talk_start()
	goal_at = time


func _add_toy(name: String) -> void:
	toys[name] = {"in": 0.0}
	match name:
		"gallery":
			var gaps := _gap_angles()
			for j in gaps.size():
				var at := CENTRE + Vector2.from_angle(gaps[j]) * GALLERY_R
				var g := {"pos": at, "rot": facing(at), "lines": [], "cols": [], "strokes": [], "label": "", "show": 0.0,
					"guess": ""}
				var b := Baked.new(_paint_frame.bind(j), Rect2(at - Vector2(70, 70), Vector2(140, 140)), at)
				b.show_behind_parent = true
				b.scale = Vector2.ONE * 0.01
				add_child(b)
				create_tween().tween_property(b, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				g["baked"] = b
				gallery.append(g)
		"easel":
			var at: Vector2 = spot["easel"]
			easel = {"pos": at, "rot": facing(at), "kind": "", "lines": [], "state": "idle", "t": 0.0, "ask": -1.0}
			var b := Baked.new(_paint_easel, Rect2(at - Vector2(80, 80), Vector2(160, 160)), at)
			b.show_behind_parent = true
			b.scale = Vector2.ONE * 0.01
			add_child(b)
			create_tween().tween_property(b, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			easel["baked"] = b


# ---------------------------------------------------------------- places

## The gaps between the pads (radians): one in each gap, two in each of the two wide gaps with 2 players.
func _gap_angles() -> Array:
	var angs: Array = pad_angles.map(func(a): return fposmod(deg_to_rad(a), TAU))
	angs.sort()
	var out := []
	var n := angs.size()
	for i in n:
		var a: float = angs[i]
		var b: float = angs[(i + 1) % n] + (TAU if i == n - 1 else 0.0)
		var mid := (a + b) / 2.0
		if n == 2:
			out.append(mid - 0.6)
			out.append(mid + 0.6)
		else:
			out.append(mid)
	return out


## The wish cloud in the gap nearest straight up (ties: the right one), the robot's thought in the next, and its
## easel in the one left nearest the first kid.
func _place_spots() -> void:
	var gaps := _gap_angles()
	var order := range(gaps.size())
	var up := func(i): return absf(angle_difference(gaps[i], -PI / 2.0)) - 0.01 * cos(gaps[i])
	order.sort_custom(func(a, b): return up.call(a) < up.call(b))
	spot["cloud"] = CENTRE + Vector2.from_angle(gaps[order[0]]) * SPOT_R
	spot["thought"] = CENTRE + Vector2.from_angle(gaps[order[1]]) * SPOT_R
	var rest: Array = order.slice(2)
	var seat: float = Players.seats[0]
	rest.sort_custom(func(a, b): return absf(angle_difference(gaps[a], seat)) - 0.01 * cos(gaps[a]) \
		< absf(angle_difference(gaps[b], seat)) - 0.01 * cos(gaps[b]))
	spot["easel"] = CENTRE + Vector2.from_angle(gaps[rest[0]]) * EASEL_R


func pad_pos(i: int) -> Vector2:
	var angles: Array = pad_angles if not pad_angles.is_empty() else PAD_ANGLES
	return CENTRE + Vector2.from_angle(deg_to_rad(angles[i])) * PAD_RADIUS


func tray_local(j: int) -> Vector2:
	return Vector2((j - (subjects.size() - 1) / 2.0) * TRAY_GAP, TRAY_Y)


func tray_pos(i: int, kind: String) -> Vector2:
	return from_pad(i, tray_local(maxi(0, subjects.find(kind))))


func crayon_local(c: int) -> Vector2:
	return Vector2(-CRAYON_X if c < 3 else CRAYON_X, CRAYON_YS[c % 3])


func card_pos(j: int) -> Vector2:
	var q := Vector2((j - (subjects.size() - 1) / 2.0) * 40.0, EASEL_HALF + 22.0)
	return easel["pos"] + q.rotated(easel["rot"])


## The pad nearest the first kid (the guided round's).
func guide_pad() -> int:
	var best := 0
	for i in pads.size():
		if absf(angle_difference(deg_to_rad(pad_angles[i]), Players.seats[0])) \
				< absf(angle_difference(deg_to_rad(pad_angles[best]), Players.seats[0])):
			best = i
	return best


func basket_at(_p: Vector2) -> int:
	return -1   # (no baskets: BeltLevel's would sit under the side pads)


# ---------------------------------------------------------------- touches

func _touch_down(index: int, p: Vector2) -> void:
	var hit := _hit(p)
	if not hit.is_empty():
		last_touch = time
		robot.face_toward(p)
		match hit["what"]:
			"tray":
				_tray_tap(hit["pad"], hit["kind"])
			"crayon":
				pads[hit["pad"]]["colour"] = INKS[hit["c"]]
				Sfx.play("pop", 0.9 + 0.08 * hit["c"])
			"frame":
				_frame_tap(hit["j"])
			"card":
				easel_ask(hit["kind"])
			"easel":
				Sfx.play("poke", 0.8)
		return
	var i := pad_at(p)
	if i >= 0 and pads[i]["state"] != "show":
		last_touch = time
		robot.face_toward(p)
		inks[index] = {"pad": i, "points": PackedVector2Array([to_pad(i, p)]), "col": pads[i]["colour"], "moved": time}
		var d: Dictionary = pads[i]
		d["wait"] = -1.0
		if d["state"] == "ask":   # drawing on: the guess goes, and comes again after the next lift
			d["state"] = "draw"
			d["guess"] = ""
		Sfx.play("sand", randf_range(0.9, 1.15))
		return
	super(index, p)


func _touch_move(index: int, p: Vector2) -> void:
	if not inks.has(index):
		super(index, p)
		return
	last_touch = time
	var s: Dictionary = inks[index]
	var i: int = s["pad"]
	var q := to_pad(i, p)
	q = Vector2(clampf(q.x, -PAD_HALF, PAD_HALF), clampf(q.y, -PAD_HALF, PAD_HALF))
	var pts: PackedVector2Array = s["points"]
	if q.distance_to(pts[pts.size() - 1]) >= POINT_GAP:
		pts.append(q)
		s["points"] = pts
		s["moved"] = time
		robot.look_at_pos = p


func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	if not inks.has(index):
		super(index, p, canceled)
		return
	_end_ink(index)


func _end_ink(index: int) -> void:
	var s: Dictionary = inks[index]
	inks.erase(index)
	var d: Dictionary = pads[s["pad"]]
	if d["state"] == "show":
		return
	var pts: PackedVector2Array = s["points"]
	if pts.size() == 1:
		pts.append(pts[0] + Vector2(1, 1))   # a dot
	d["strokes"].append(pts)
	d["cols"].append(s["col"])
	d["wait"] = 0.0
	if DoodleLearner.ink(d["strokes"]) > SCRIBBLE_INK:   # a big scribble: a fresh page
		_fresh(s["pad"])
		Sfx.play("back")


func _hit(p: Vector2) -> Dictionary:
	for i in pads.size():
		var q := to_pad(i, p)
		for j in subjects.size():
			if q.distance_to(tray_local(j)) <= TRAY_GAP / 2.0:
				return {"what": "tray", "pad": i, "kind": subjects[j]}
		if toys.has("crayons"):
			for c in INKS.size():
				if q.distance_to(crayon_local(c)) <= 24.0:
					return {"what": "crayon", "pad": i, "c": c}
	for j in gallery.size():
		if p.distance_to(gallery[j]["pos"]) <= FRAME_HALF + 6.0:
			return {"what": "frame", "j": j}
	if not easel.is_empty():
		for j in subjects.size():
			if p.distance_to(card_pos(j)) <= 20.0:
				return {"what": "card", "kind": subjects[j]}
		if p.distance_to(easel["pos"]) <= EASEL_HALF + 4.0:
			return {"what": "easel"}
	return {}


func _drawing_on(i: int) -> bool:
	for s in inks.values():
		if s["pad"] == i:
			return true
	return false


# ---------------------------------------------------------------- the robot guesses, and learns

func _fresh(i: int) -> void:
	var d: Dictionary = pads[i]
	d["strokes"] = []
	d["cols"] = []
	d["named"] = ""
	d["guess"] = ""
	d["state"] = "draw"
	d["result"] = ""
	d["label"] = ""
	d["wait"] = -1.0
	d["t"] = 0.0
	d["misled"] = -1


## A tray picture tapped: the answer to the robot's guess; or, before that, what the drawing on this pad is (on an
## empty pad, a dotted outline of it to trace; tapped again, it goes).
func _tray_tap(i: int, kind: String) -> void:
	tray_pop["%d %s" % [i, kind]] = 0.0
	var d: Dictionary = pads[i]
	match d["state"]:
		"ask":
			_resolve(i, kind)
		"draw":
			if DoodleLearner.ink(d["strokes"]) >= MIN_INK and not _drawing_on(i):
				d["named"] = kind
				_guess(i)
			else:
				d["named"] = "" if d["named"] == kind else kind
				Sfx.play("pop", 1.1)
		_:
			Sfx.play("poke", 0.8)


## The nearest drawing the robot has seen: {label, i} (label "" when it has seen none).
func nearest(strokes: Array) -> Dictionary:
	var g := DoodleLearner.picture(strokes)
	var best := {"label": "", "i": -1}
	var best_d := INF
	for k in memory.examples.size():
		var e: Dictionary = memory.examples[k]
		var dist := DoodleLearner._dist(g, e["grid"])
		if dist < best_d:
			best_d = dist
			best = {"label": e["label"], "i": k}
	return best


func _guess(i: int) -> void:
	var d: Dictionary = pads[i]
	var g := nearest(d["strokes"])
	d["guess"] = g["label"] if g["label"] != "" else "?"
	d["misled"] = g["i"]
	robot.face_toward(pad_pos(i))
	robot.look_at_pos = pad_pos(i)
	if d["named"] != "":
		_resolve(i, d["named"])
		return
	d["state"] = "ask"
	d["t"] = 0.0
	robot.set_mood("think", 0.8)


## Kids said what pad i's drawing is: right, a tick (it keeps the drawing); wrong, it learns it under that name and
## forgets the one drawing that misled it (if it has others of that thing). Right ones of the wish fill its dots.
func _resolve(i: int, kind: String) -> void:
	var d: Dictionary = pads[i]
	if d["guess"] == "":
		var g := nearest(d["strokes"])
		d["guess"] = g["label"] if g["label"] != "" else "?"
		d["misled"] = g["i"]
	var ok: bool = d["guess"] == kind
	var bad_i: int = d.get("misled", -1)
	if not ok and bad_i >= 0 and bad_i < memory.examples.size():
		var bad: String = memory.examples[bad_i]["label"]
		if memory.examples.filter(func(e): return e["label"] == bad).size() >= 2:
			memory.examples.remove_at(bad_i)
	learn(d["strokes"], d["cols"], kind)
	d["state"] = "show"
	d["result"] = "right" if ok else "learned"
	d["label"] = kind
	d["t"] = 0.0
	for idx in inks.keys():
		if inks[idx]["pad"] == i:
			inks.erase(idx)
	robot.set_mood("happy" if ok else "oops", 0.8)
	goal_at = time
	if ok and play == "play" and wish_got.has(kind) and wish_got[kind] < wish_need:
		wish_got[kind] += 1
		wish_drawn.append(_thumb(d["strokes"]))
		Sfx.play("sparkle", 1.1)
		if wish_dots() >= wish_total():
			_cheer()


func learn(strokes: Array, cols: Array, kind: String) -> void:
	memory.add(strokes, kind)
	while memory.examples.filter(func(e): return e["label"] == kind).size() > MEMORY_EACH:
		for k in memory.examples.size():
			if memory.examples[k]["label"] == kind:
				memory.examples.remove_at(k)
				break
	var lines := _thumb(strokes)
	_seen[kind] = lines
	if not drawings.has(kind):
		drawings[kind] = []
	drawings[kind].append({"lines": lines, "cols": cols.duplicate()})
	while drawings[kind].size() > MEMORY_EACH:
		drawings[kind].pop_front()


func wish_dots() -> int:
	var n := 0
	for k in wish_kinds:
		n += mini(wish_got.get(k, 0), wish_need)
	return n


func wish_total() -> int:
	return wish_kinds.size() * wish_need


## Pad i's named outline: how much of it the drawing passes close to (0 to 1).
func outline_part(i: int) -> float:
	var named: String = pads[i]["named"]
	if named == "":
		return 0.0
	var hit := 0
	var total := 0
	for line in OUTLINES[named]:
		for k in range(line.size() - 1):
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var steps := maxi(1, int(a.distance_to(b) / 10.0))
			for j in steps:
				total += 1
				if _near_ink(i, a.lerp(b, float(j) / steps)):
					hit += 1
	return float(hit) / maxf(total, 1)


# ---------------------------------------------------------------- the gallery and the easel

## A finished drawing flies to the next frame (round the frames, the oldest goes).
func _hang(i: int) -> void:
	var d: Dictionary = pads[i]
	if gallery.is_empty() or d["strokes"].is_empty():
		return
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for s in d["strokes"]:
		for q in s:
			lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
			hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	var j := next_frame
	next_frame = (next_frame + 1) % gallery.size()
	flights.append({"lines": _thumb(d["strokes"]), "cols": d["cols"].duplicate(), "strokes": d["strokes"].duplicate(),
		"label": d["label"], "side": maxf(maxf(hi.x - lo.x, hi.y - lo.y), 1.0),
		"from": from_pad(i, (lo + hi) / 2.0), "rot": facing(pad_pos(i)), "j": j, "t": 0.0})


func _land(f: Dictionary) -> void:
	var g: Dictionary = gallery[f["j"]]
	g["lines"] = f["lines"]
	g["cols"] = f["cols"]
	g["strokes"] = f["strokes"]
	g["label"] = f["label"]
	g["show"] = 0.0
	g["baked"].rebake()
	Sfx.play("drop", 1.1)


## A framed drawing tapped: the robot says what it thinks it is (green when that's its name).
func _frame_tap(j: int) -> void:
	var g: Dictionary = gallery[j]
	if g["strokes"].is_empty():
		Sfx.play("poke", 0.8)
		return
	var n := nearest(g["strokes"])
	g["guess"] = n["label"] if n["label"] != "" else "?"
	g["show"] = FRAME_SHOW
	robot.face_toward(g["pos"])
	robot.look_at_pos = g["pos"]
	robot.set_mood("happy" if g["guess"] == g["label"] else "think", 0.8)


## A picture card at the easel: the robot draws that thing from a drawing it learned, or shows "?" if it never saw one
## (it can only draw what it has seen).
func easel_ask(kind: String) -> void:
	if easel.is_empty() or easel["state"] == "drawing":
		return
	robot.face_toward(easel["pos"])
	if not drawings.has(kind) or drawings[kind].is_empty():
		easel["ask"] = 0.0
		robot.set_mood("oops", 0.8)
		return
	var pick: Dictionary = drawings[kind][randi() % drawings[kind].size()]
	easel["kind"] = kind
	easel["lines"] = pick["lines"]
	easel["state"] = "drawing"
	easel["t"] = 0.0
	easel["ask"] = -1.0
	easel["baked"].rebake()
	robot.set_mood("think", 0.8)


# ---------------------------------------------------------------- the frame

func _step(delta: float) -> void:
	if cloud_pop >= 0.0:
		cloud_pop += delta
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 1.5)
	for k in tray_pop.keys():
		tray_pop[k] += delta
		if tray_pop[k] > 0.4:
			tray_pop.erase(k)
	for idx in inks.keys():   # a finger resting still (a cup on the pad): its line ends, so the pad goes on
		if time - inks[idx]["moved"] > STILL_END:
			_end_ink(idx)
	for i in pads.size():
		_step_pad(i, delta)
	for f in flights:
		f["t"] += delta
	for f in flights.filter(func(f): return f["t"] >= FLIGHT_SECONDS):
		flights.erase(f)
		_land(f)
	for g in gallery:
		g["show"] = maxf(0.0, g["show"] - delta)
	if not easel.is_empty():
		if easel["ask"] >= 0.0:
			easel["ask"] += delta
			if easel["ask"] > 1.6:
				easel["ask"] = -1.0
		if easel["state"] == "drawing":
			easel["t"] += delta
			robot.look_at_pos = easel["pos"]
			if easel["t"] >= EASEL_SECONDS:
				easel["state"] = "done"
				easel["baked"].rebake()
				robot.set_mood("happy", 0.8)
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading():
		_grow()


func _step_pad(i: int, delta: float) -> void:
	var d: Dictionary = pads[i]
	d["t"] += delta
	match d["state"]:
		"draw":
			if d["wait"] < 0.0 or _drawing_on(i):
				return
			d["wait"] += delta
			var after := GUESS_AFTER
			if d["named"] != "" and outline_part(i) < TRACE_ENOUGH:
				after = TRACE_WAIT
			if d["wait"] >= after and DoodleLearner.ink(d["strokes"]) >= MIN_INK:
				d["wait"] = -1.0
				_guess(i)
		"ask":
			if d["t"] >= ASK_SECONDS:   # nobody said: the page turns, nothing learned
				_fresh(i)
				Sfx.play("back")
		"show":
			if d["t"] >= RESULT_SECONDS:
				if toys.has("gallery"):
					_hang(i)
				_fresh(i)


func _has_progress() -> bool:
	return grow > 0 or not memory.examples.is_empty() or pads.any(func(d): return not d["strokes"].is_empty())


func _play_progress() -> bool:
	return _has_progress()


func _hand_ready() -> bool:
	return play == "play"


func _tutorial_on() -> bool:
	return _hand_ready()


func _demo_level() -> Variant:
	return 1


func _guide_taught() -> bool:
	return not memory.examples.is_empty()


## The hand: on a pad waiting for an answer, tap a picture; on a pad with an outline, trace its next line; on an
## empty pad, tap the wished picture. The first kid's pad first. After the first round only after HINT_QUIET seconds
## with no progress (and a quiet table, BeltLevel).
func _tutorial_move() -> Dictionary:
	if play != "play" or not inks.is_empty():
		return {}
	if _guide_taught() and time - goal_at < HINT_QUIET:
		return {}
	var first := guide_pad()
	var which: Array = [first] + range(pads.size()).filter(func(i): return i != first)
	var want := _wanted()
	for i in which:
		var d: Dictionary = pads[i]
		if d["state"] == "ask":
			return {"at": tray_pos(i, d["guess"] if d["guess"] in subjects else want)}
	for i in which:
		var d: Dictionary = pads[i]
		if d["state"] == "draw" and d["named"] != "":
			for line in OUTLINES[d["named"]]:
				if not _line_traced(i, line):
					return {"path": line.map(func(q): return from_pad(i, q))}
	for i in which:
		var d: Dictionary = pads[i]
		if d["state"] == "draw" and d["strokes"].is_empty() and d["named"] == "":
			return {"at": tray_pos(i, want)}
	return {}


## The wished doodle still needing dots (the first if all are done).
func _wanted() -> String:
	for k in wish_kinds:
		if wish_got.get(k, 0) < wish_need:
			return k
	return wish_kinds[0]


# ---------------------------------------------------------------- the robot's lines

func _wish_key() -> String:
	return KEY if wish_kinds.size() == 1 else KEY_TWO


func talk_key() -> String:
	return _wish_key()


func _talk_names() -> Dictionary:
	var out := {}
	for n in wish_kinds.size():
		out["d%d" % (n + 1)] = "pd_a_" + wish_kinds[n]
		out["n%d" % (n + 1)] = wish_kinds[n]
	return out


func _talk_start() -> void:
	_add_lines()
	talk_pictures(_wish_key(), _talk_names())
	talk_goal(_wish_key())


## Its lesson thought: the kids' drawings of the wished doodles it got right, each on a little pad.
func _talk_thought() -> Callable:
	var pics: Array = wish_drawn.slice(-4)
	if pics.is_empty():
		return Callable()
	var grid := _thought_grid(pics.size())
	var spots: Array = grid[0]
	var size: float = grid[1]
	return func(ci: CanvasItem, at: Vector2, r: float):
		for i in pics.size():
			_thought_pad(ci, pics[i], at + spots[i] * r, size * r, true)


static func _add_lines() -> void:
	var names := {}
	for k in OUTLINES:
		var base: Dictionary = TalkLines.NAMES.get(k, {"en": k})
		var a := "an " if k[0] in ["a", "e", "i", "o", "u"] else "a "
		names["pd_a_" + k] = {"en": a + base.get("en", k), "ms": base.get("ms", k), "zh": base.get("zh", k)}
	TalkLines.add_names(names)
	var seen := {"en": "I only know what I've seen.", "ms": "Saya cuma kenal apa yang saya lihat.", "zh": "我只认识我见过的东西。"}
	TalkLines.add(KEY, {
		"goal": [
			{"en": "Can you show me {d1}?", "ms": "Boleh kamu tunjukkan saya {n1}?", "zh": "你能给我看{n1}吗？"},
			{"en": "What does {d1} look like?", "ms": "{n1} rupanya macam mana?", "zh": "{n1}长什么样？"},
			{"en": "Will you draw {d1} for me?", "ms": "Boleh kamu lukis {n1} untuk saya?", "zh": "你能为我画{n1}吗？"}],
		"lesson": [
			{"en": "Now I know {n1+s}.", "ms": "Sekarang saya kenal {n1}.", "zh": "现在我认识{n1}了。"},
			{"en": "Your drawings taught me {n1+s}.", "ms": "Lukisan kamu ajar saya {n1}.", "zh": "你的画教会我认{n1}。"},
			seen]})
	TalkLines.add(KEY_TWO, {
		"goal": [
			{"en": "Can I see {d1} and {d2}?", "ms": "Boleh saya lihat {n1} dan {n2}?", "zh": "能给我看{n1}和{n2}吗？"},
			{"en": "What do {n1+s} and {n2+s} look like?", "ms": "{n1} dan {n2} rupa macam mana?", "zh": "{n1}和{n2}长什么样？"},
			{"en": "Will you draw {d1} and {d2}?", "ms": "Boleh kamu lukis {n1} dan {n2}?", "zh": "你能画{n1}和{n2}吗？"}],
		"lesson": [
			{"en": "Now I know {n1+s} and {n2+s}.", "ms": "Sekarang saya kenal {n1} dan {n2}.", "zh": "现在我认识{n1}和{n2}了。"},
			{"en": "Your drawings taught me both.", "ms": "Lukisan kamu ajar saya kedua-duanya.", "zh": "你的画教会我认这两样。"},
			seen]})


# ---------------------------------------------------------------- pictures (all made as the table opens or grows)

func _make_pictures() -> void:
	var pics := []
	if not _base_made:
		_base_made = true
		for k in OUTLINES:
			pics.append(["pd tray " + k, TRAY_HALF, _paint_tray.bind(k)])
		for k in OUTLINES.keys() + ["?"]:
			for ring in RINGS:
				pics.append([_bubble_key(k, ring), BUBBLE_HALF, _paint_bubble.bind(k, ring)])
		pics.append(["pd tray ring", Vector2(36, 36), _paint_tray_ring])
		pics.append(["pd easel ask", Vector2(28, 28), _paint_easel_ask])
	for w in wish_total() + 1:
		pics.append([_wish_cloud_key(w), WishCloud.HALF, _paint_wish.bind(wish_kinds.duplicate(), w, wish_total())])
	early_pics(pics)


func _bubble_key(k: String, ring: String) -> String:
	return "pd bub %s %s" % [k, ring]


func _wish_cloud_key(w: int) -> String:
	return "pd wish %s %d %d" % ["+".join(wish_kinds), w, wish_total()]


func _paint_tray(kind: String) -> void:
	cv.draw_circle(Vector2(0, 3), TRAY_R, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, TRAY_R, ACCENT)
	cv.draw_circle(Vector2.ZERO, TRAY_R - 4.0, Color("fffaf2"))
	Things.draw(cv, _plain(kind), Vector2.ZERO, TRAY_PIC)


func _paint_tray_ring() -> void:
	cv.draw_circle(Vector2.ZERO, TRAY_R + 9.0, Color("f7d46b", 0.45))
	cv.draw_arc(Vector2.ZERO, TRAY_R + 5.0, 0.0, TAU, 32, Color("f2b632"), 4.0)


## The robot's thought over a pad: its guess (or "?"), ringed sky blue while it asks, green when right (a tick),
## orange when wrong, orange with a green "+" once it has learned the right one.
func _paint_bubble(kind: String, ring: String) -> void:
	var col: Color = {"ask": ACCENT.darkened(0.12), "right": Color("6fa866"), "wrong": Color("eeb050"),
		"learned": Color("eeb050")}[ring]
	for m in 2:   # little puffs back towards the robot
		var c := Vector2(20 + m * 10, -33 - m * 12)
		cv.draw_circle(c, 6.0 + m * 2.0, col)
		cv.draw_circle(c, 4.0 + m * 2.0, Color("fffaf2"))
	cv.draw_circle(Vector2(0, 3), BUBBLE_R, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, BUBBLE_R, col)
	cv.draw_circle(Vector2.ZERO, BUBBLE_R - 5.0, Color("fffaf2"))
	if kind == "?":
		cv.draw_string(ThemeDB.fallback_font, Vector2(-22, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 44, 42, col.darkened(0.1))
	else:
		Things.draw(cv, _plain(kind), Vector2.ZERO, 25.0)
	var b := Vector2(27, 24)
	if ring == "right":
		cv.draw_circle(b, 10.0, Color("6fa866"))
		cv.draw_polyline(PackedVector2Array([b + Vector2(-5, 0), b + Vector2(-1, 4), b + Vector2(5, -4)]), Color.WHITE, 2.5)
	elif ring == "learned":
		cv.draw_circle(b, 10.0, Color("6fa866"))
		cv.draw_line(b - Vector2(5, 0), b + Vector2(5, 0), Color.WHITE, 2.5)
		cv.draw_line(b - Vector2(0, 5), b + Vector2(0, 5), Color.WHITE, 2.5)


func _paint_easel_ask() -> void:
	cv.draw_circle(Vector2(0, 2), 24.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, 24.0, Color("ff9f45"))
	cv.draw_string(ThemeDB.fallback_font, Vector2(-16, 11), "?", HORIZONTAL_ALIGNMENT_CENTER, 32, 30, Color.WHITE)


func _paint_wish(kinds: Array, w: int, total: int) -> void:
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, r: float):
		if kinds.size() == 1:
			Things.draw(ci, _plain(kinds[0]), at, r)
		else:
			Things.draw(ci, _plain(kinds[0]), at + Vector2(-0.68 * r, 0), r * 0.62)
			Things.draw(ci, _plain(kinds[1]), at + Vector2(0.68 * r, 0), r * 0.62), w, total)


# ---------------------------------------------------------------- drawing the table

func _look_i() -> int:
	return grow % LOOKS.size()


func look_index(count: int) -> int:
	return _look_i() % count


func _scenery_key() -> Array:
	return super() + [_look_i(), toys.has("gallery")]


func _paint_scenery() -> void:
	var lk: Dictionary = LOOKS[_look_i()]
	var cloth: Color = lk["cloth"]
	draw_table(cloth)
	for k in range(-6, 7):   # a soft dotted grid on the cloth, like a craft mat
		var o := k * 80.0
		var half := sqrt(maxf(0.0, 500.0 * 500.0 - o * o))
		cv.draw_line(CENTRE + Vector2(o, -half), CENTRE + Vector2(o, half), Color(cloth.darkened(0.05), 0.6), 2.0)
		cv.draw_line(CENTRE + Vector2(-half, o), CENTRE + Vector2(half, o), Color(cloth.darkened(0.05), 0.6), 2.0)
	var desk: Array = lk["desk"]
	if not toys.has("gallery") and not desk.is_empty():
		var gaps := _gap_angles()
		for k in gaps.size():
			var q := CENTRE + Vector2.from_angle(gaps[k]) * DESK_R
			cv.draw_set_transform(q, facing(q), Vector2.ONE)
			_draw_desk_thing(desk[k % desk.size()], k % 4)
			cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in pads.size():
		_draw_pad_base(i)


## Under pad i: its soft shadow and card back (in this look's trim colour).
func _draw_pad_base(i: int) -> void:
	var p := pad_pos(i)
	var trim: Color = LOOKS[_look_i()]["trim"]
	cv.draw_set_transform(p, facing(p), Vector2.ONE)
	var shadow := PackedVector2Array()
	for c in [Vector2(-PAD_HALF, -PAD_HALF), Vector2(PAD_HALF, -PAD_HALF), Vector2(PAD_HALF, PAD_HALF), Vector2(-PAD_HALF, PAD_HALF)]:
		shadow.append(c + Vector2(4, 7))
	Things._soft_poly(cv, shadow, 8.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-PAD_HALF - 4, -PAD_HALF - 4), Vector2(PAD_HALF + 4, -PAD_HALF - 4),
		Vector2(PAD_HALF + 4, PAD_HALF + 4), Vector2(-PAD_HALF - 4, PAD_HALF + 4)]), 10.0, trim.lightened(0.25))
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Each pad's sheet (game_draw's Baked per pad) is drawn again only when what it shows changes.
func _update_sheets() -> void:
	while _sheets.size() < pads.size():
		var k := _sheets.size()
		var b := Baked.new(_paint_sheet.bind(k), _sheet_area(k))
		b.show_behind_parent = true
		add_child(b)
		_sheets.append(b)
		_sheet_was.append(null)
	for k in _sheets.size():
		_sheets[k].visible = k < pads.size()
		if k >= pads.size():
			continue
		var d: Dictionary = pads[k]
		var st: Array = d["strokes"]
		var key := [_sheet_area(k), d["state"], d["result"], d["named"], st.size(),
			st[-1][0] if not st.is_empty() else Vector2.INF, d["colour"], toys.has("crayons"), _look_i()]
		if key != _sheet_was[k]:
			_sheet_was[k] = key
			_sheets[k].area = key[0]
			_sheets[k].rebake()


## The still part of pad i (its sheet): the paper (tinted by a result), the spiral, the dotted outline it was named,
## the finished lines in their colours, and its crayons (one dark crayon until the crayon box comes).
func _draw_pad(i: int, sheet: bool) -> void:
	if not sheet:
		return
	var d: Dictionary = pads[i]
	var p := pad_pos(i)
	cv.draw_set_transform(p, facing(p), Vector2.ONE)
	var paper := Color("fffaf2")
	if d["result"] == "right":
		paper = Color("eef6e6")
	elif d["result"] == "learned":
		paper = Color("fbeedd")
	Things._soft_poly(cv, PackedVector2Array([Vector2(-PAD_HALF, -PAD_HALF), Vector2(PAD_HALF, -PAD_HALF),
		Vector2(PAD_HALF, PAD_HALF), Vector2(-PAD_HALF, PAD_HALF)]), 6.0, paper)
	for k in 9:
		cv.draw_arc(Vector2(-PAD_HALF + 20.0 + k * 20.0, -PAD_HALF - 2.0), 6.0, PI * 0.95, PI * 2.05, 8, Color("8a7a6e"), 3.0)
	if d["named"] != "" and d["state"] != "show":
		for line in OUTLINES[d["named"]]:
			_dotted(line)
	for s in d["strokes"].size():
		_crayon_line(d["strokes"][s], d["cols"][s])
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var cols: Array = INKS if toys.has("crayons") else [INKS[0]]
	for c in cols.size():
		var at := from_pad(i, crayon_local(c if cols.size() > 1 else 1))
		var rot := facing(p) + (PI if c >= 3 else 0.0)
		var picked: bool = cols.size() > 1 and d["colour"] == INKS[c]
		cv.draw_set_transform(at, rot, Vector2.ONE)
		if picked:
			cv.draw_circle(Vector2(2, 0), 22.0, Color(1, 1, 1, 0.75))
		_draw_crayon(Vector2(-4, 0), cols[c])
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A gallery frame (its own Baked): the frame in this look's trim, the paper, and the drawing hung there.
func _paint_frame(ci: CanvasItem, j: int) -> void:
	if j >= gallery.size():
		return
	var g: Dictionary = gallery[j]
	var trim: Color = LOOKS[_look_i()]["trim"]
	var h := FRAME_HALF
	ci.draw_set_transform(g["pos"], g["rot"], Vector2.ONE)
	Things._soft_poly(ci, PackedVector2Array([Vector2(-h, -h) + Vector2(3, 6), Vector2(h, -h) + Vector2(3, 6),
		Vector2(h, h) + Vector2(3, 6), Vector2(-h, h) + Vector2(3, 6)]), 6.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(ci, PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]), 6.0, trim)
	var p := h - 7.0
	ci.draw_rect(Rect2(-p, -p, p * 2.0, p * 2.0), Color("fffaf2"))
	ci.draw_circle(Vector2(0, -h + 2.0), 4.0, trim.darkened(0.3))   # the nail it hangs on
	var lines: Array = g["lines"]
	if not lines.is_empty():
		ci.draw_set_transform(g["pos"], g["rot"], Vector2(FRAME_ART, FRAME_ART))
		for s in lines.size():
			var col: Color = g["cols"][s] if s < g["cols"].size() else INKS[0]
			ci.draw_polyline(lines[s], col, 4.0 / FRAME_ART)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The robot's easel (its own Baked): a little board on a stand, and the robot's finished drawing.
func _paint_easel(ci: CanvasItem) -> void:
	if easel.is_empty():
		return
	var trim: Color = LOOKS[_look_i()]["trim"]
	var h := EASEL_HALF
	ci.draw_set_transform(easel["pos"], easel["rot"], Vector2.ONE)
	for sx in [-1.0, 1.0]:   # the stand's legs
		ci.draw_line(Vector2(sx * h * 0.6, h - 4.0), Vector2(sx * h * 0.9, h + 12.0), Color("c9a27a"), 6.0)
	Things._soft_poly(ci, PackedVector2Array([Vector2(-h - 5, -h - 5) + Vector2(3, 6), Vector2(h + 5, -h - 5) + Vector2(3, 6),
		Vector2(h + 5, h + 5) + Vector2(3, 6), Vector2(-h - 5, h + 5) + Vector2(3, 6)]), 8.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(ci, PackedVector2Array([Vector2(-h - 5, -h - 5), Vector2(h + 5, -h - 5), Vector2(h + 5, h + 5),
		Vector2(-h - 5, h + 5)]), 8.0, Color("d9b48a"))
	ci.draw_rect(Rect2(-h, -h, h * 2.0, h * 2.0), Color("fffaf2"))
	Things._soft_poly(ci, PackedVector2Array([Vector2(-14, -h - 9), Vector2(14, -h - 9), Vector2(14, -h + 3),
		Vector2(-14, -h + 3)]), 4.0, trim.darkened(0.15))   # the clip
	if easel["state"] == "done":
		ci.draw_set_transform(easel["pos"], easel["rot"], Vector2(EASEL_ART, EASEL_ART))
		for line in easel["lines"]:
			ci.draw_polyline(line, ROBOT_INK, 4.5 / EASEL_ART)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## What moves, every frame: the lines being drawn, the trays, the robot's bubbles, flying drawings, the easel's
## cards and the robot drawing, the wish cloud.
func _draw() -> void:
	make_early_pics()
	for s in inks.values():
		var p := pad_pos(s["pad"])
		cv.draw_set_transform(p, facing(p), Vector2.ONE)
		_crayon_line(s["points"], s["col"])
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var breathe := 1.0 + 0.05 * sin(time * 2.6)
	for i in pads.size():
		var d: Dictionary = pads[i]
		var rot := facing(pad_pos(i))
		for j in subjects.size():
			var k: String = subjects[j]
			var at := from_pad(i, tray_local(j))
			var s := 1.0
			var tp = tray_pop.get("%d %s" % [i, k])
			if tp != null:
				s = 1.0 + 0.22 * sin(minf(tp / 0.4, 1.0) * PI)
			elif d["state"] == "ask":
				s = breathe
			if (d["named"] == k and d["state"] == "draw") or (d["state"] == "ask" and d["guess"] == k):
				Stamp.draw(cv, "pd tray ring", Vector2(36, 36), _stamp_paint.bind(_paint_tray_ring), at, rot)
			Stamp.draw(cv, "pd tray " + k, TRAY_HALF, _stamp_paint.bind(_paint_tray.bind(k)), at, rot, Color.WHITE,
				Vector2.ONE * s)
		var key := ""
		if d["state"] == "ask":
			key = _bubble_key(d["guess"], "ask")
		elif d["state"] == "show":
			if d["result"] == "right":
				key = _bubble_key(d["label"], "right")
			elif d["named"] != "" and d["t"] < LEARNED_FLIP:
				key = _bubble_key(d["guess"], "wrong")
			else:
				key = _bubble_key(d["label"], "learned")
		if key != "":
			var pop := clampf(d["t"] / 0.25, 0.0, 1.0)
			var bs := lerpf(0.4, 1.0, pop * pop * (3.0 - 2.0 * pop))
			_bubble(key, from_pad(i, Vector2(0, BUBBLE_Y)), rot, bs)
	if toys.has("crayons") and toys["crayons"]["in"] < 1.0:   # the crayon box just came: a soft glow round the crayons
		var a: float = sin(toys["crayons"]["in"] * PI) * 0.5
		for i in pads.size():
			for side in [-1.0, 1.0]:
				cv.draw_circle(from_pad(i, Vector2(side * CRAYON_X, 0)), 58.0, Color(1, 0.95, 0.7, a))
	for f in flights:
		var k := smoothstep(0.0, 1.0, f["t"] / FLIGHT_SECONDS)
		var g: Dictionary = gallery[f["j"]]
		var at: Vector2 = (f["from"] as Vector2).lerp(g["pos"], k)
		var rot := lerp_angle(f["rot"], g["rot"], k)
		var sc := lerpf(f["side"], FRAME_ART, k)
		cv.draw_set_transform(at, rot, Vector2(sc, sc))
		for s in f["lines"].size():
			cv.draw_polyline(f["lines"][s], f["cols"][s] if s < f["cols"].size() else INKS[0], 6.0 / sc)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for g in gallery:
		if g["show"] > 0.0 and g["guess"] != "":
			var t: float = FRAME_SHOW - g["show"]
			var pop := clampf(t / 0.25, 0.0, 1.0)
			var ring := "right" if g["guess"] == g["label"] else "wrong"
			_bubble(_bubble_key(g["guess"], ring), g["pos"] + Vector2(0, FRAME_HALF + 30.0).rotated(g["rot"]), g["rot"] + PI,
				lerpf(0.4, 1.0, pop) * 0.85)
	if not easel.is_empty():
		_draw_easel_live()
	_draw_wish_cloud()
	draw_ripples()


func _bubble(key: String, at: Vector2, rot: float, s: float) -> void:
	var parts: PackedStringArray = key.split(" ")
	Stamp.draw(cv, key, BUBBLE_HALF, _stamp_paint.bind(_paint_bubble.bind(parts[2], parts[3])), at, rot, Color.WHITE,
		Vector2.ONE * s)


func _draw_easel_live() -> void:
	var rot: float = easel["rot"]
	var k: float = easel["baked"].scale.x
	for j in subjects.size():
		var kind: String = subjects[j]
		Stamp.draw(cv, "pd tray " + kind, TRAY_HALF, _stamp_paint.bind(_paint_tray.bind(kind)), card_pos(j), rot,
			Color.WHITE, Vector2.ONE * 0.8 * k)
	if easel["state"] == "drawing":   # the robot's pen gliding along a drawing it learned
		var lines: Array = easel["lines"]
		var total := 0.0
		for line in lines:
			total += _len(line)
		var left: float = total * clampf(easel["t"] / (EASEL_SECONDS * 0.9), 0.0, 1.0)
		cv.draw_set_transform(easel["pos"], rot, Vector2(EASEL_ART, EASEL_ART))
		for line in lines:
			if left <= 0.0:
				break
			var part := PackedVector2Array([line[0]])
			for m in range(1, line.size()):
				var seg: float = (line[m] as Vector2).distance_to(line[m - 1])
				if seg <= left:
					part.append(line[m])
					left -= seg
				else:
					part.append((line[m - 1] as Vector2).lerp(line[m], left / seg))
					left = 0.0
					break
			if part.size() >= 2:
				cv.draw_polyline(part, ROBOT_INK, 4.5 / EASEL_ART)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if easel["ask"] >= 0.0:
		var t: float = easel["ask"]
		var pop := clampf(t / 0.25, 0.0, 1.0) * clampf((1.6 - t) / 0.3, 0.0, 1.0)
		Stamp.draw(cv, "pd easel ask", Vector2(28, 28), _stamp_paint.bind(_paint_easel_ask), easel["pos"], rot,
			Color(1, 1, 1, pop), Vector2.ONE * lerpf(0.5, 1.0, pop))


static func _len(line: PackedVector2Array) -> float:
	var n := 0.0
	for m in range(1, line.size()):
		n += line[m].distance_to(line[m - 1])
	return n


## The wish cloud, in its gap, its little puffs pointing at the robot; it swells and fades when the wish comes true.
func _draw_wish_cloud() -> void:
	var at: Vector2 = spot["cloud"]
	var rot := (CENTRE - at).angle() - PI / 2.0
	if play == "play":
		Stamp.draw(cv, _wish_cloud_key(wish_dots()), WishCloud.HALF, _stamp_paint.bind(_paint_wish.bind(wish_kinds.duplicate(),
			wish_dots(), wish_total())), at + Vector2(0, WishCloud.bob(time)), rot)
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():
		Stamp.draw(cv, _wish_cloud_key(wish_total()), WishCloud.HALF, _stamp_paint.bind(_paint_wish.bind(wish_kinds.duplicate(),
			wish_total(), wish_total())), at, rot, Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])
