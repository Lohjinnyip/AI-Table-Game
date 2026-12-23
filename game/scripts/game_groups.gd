extends "res://scripts/play_level.gd"
## Game 11: "Find the groups" as DRAW LOOPS (clustering: AI can find groups by itself, with nobody telling it the
## names). Not a sorting game: the user picked this design (via the outer-ring session, 23 Dec 2026). The bed
## version is backed up in the scratchpad (backup_before_rebuild).
## Theme: a garden lawn. Plants (Things set "plants") lie about the lawn; nothing to put them in, only loops to draw.
##
## Level 1, draw loops: kids draw a loop with a finger round things that go together (plants can be dragged about
##          too). A loop round all of one kind, and nothing else, glows and its plants bloom; a loop round a mix
##          fades away. Every kind in its own loop: done.
## Level 2, the robot draws loops: a messy field with one kind more. Tap a stone (its dots say how many loops) and
##          the robot gathers the plants into that many loops by itself (k-means, GroupLearner), step by step. Too
##          few loops mix kinds; the right number gives every kind its own loop: done.
## Level 3, loops by what?: two kinds of plant in two colours. Tap the colour sign or the shape sign and the robot
##          loops them by that. Both ways are right: there is more than one way to group things. Both tried: done.
## Every run picks other plants and colours (the user: replays show different things); each level is harder (more
## kinds, then two ways at once).

const GroupLearner := preload("res://scripts/group_learner.gd")

const FIELD_IN := 210.0            # where plants lie: between these distances from the centre
const FIELD_OUT := 385.0
const PLANT_SCALE := 0.7
const PLANT_GAP := 98.0            # plants never lie closer than this
const GATHER_R := 290.0            # the robot's loops: their middles, this far from the centre
const LOOP_PAD := 52.0             # a robot loop's gap round its plants
const STONE_R := 140.0             # level 2's stones round the robot, and level 3's signs
const STONE_SIZE := 26.0
const STONE_ANGLES := {2: 205.0, 3: 180.0, 4: 155.0}   # and the same again on the other side (+180)
const SIGN_SIZE := 34.0
const SIGN_ANGLES := {"colour": 180.0, "shape": 0.0}
const STEP_SECONDS := 0.9          # each step of the robot's grouping shows this long
const MIN_LOOP := 220.0            # a finger line at least this long, ending near its start, is a loop
const CLOSE_GAP := 120.0
const KID_LOOPS_MAX := 6
const HINT_AFTER := 10.0
const HINT_EVERY := 5.0
const LOOP_COLOURS := [Color("e27d8c"), Color("6f8fc4"), Color("eeb050"), Color("8cc084"), Color("b39ddb")]
## Level 3's colours: one of these pairs each run (pairs easy to tell apart: never yellow with orange, pink with purple).
const PAINTS := ["f2b7c6", "f5c242", "9cc9e8", "b39ddb", "f2a649"]
const PAINT_PAIRS := [[0, 1], [0, 2], [1, 2], [1, 3], [2, 4], [3, 4]]
## Level 3's two ways to group: the features (Things.features) the robot looks at.
const BY := {"colour": [0, 1, 2], "shape": [4, 5, 6, 7, 8]}
## Each level's lawn (one theme, a different look per level): morning, midday and evening.
const LAWNS := [Color("e9f1dc"), Color("eef0d2"), Color("e6e6ee")]
const LEAF := Color("8cc084")

const TEXT := {
	"en": {"learned": "Nobody told the robot the names. It found the groups by itself!"},
	"ms": {"learned": "Tiada siapa beritahu robot nama-namanya. Ia jumpa kumpulan itu sendiri!"},
	"zh": {"learned": "没有人告诉机器人名字。它自己找到了分组！"},
}

var learner := GroupLearner.new()
var plants: Array[Card] = []
var kinds: Array = []              # this level's kinds (specs: "kind" or "kind:colour")
var loops: Array = []              # kids' loops: {points, colour, fade (-1: stays), born}
var strokes := {}                  # touch index -> PackedVector2Array: a loop being drawn
var robot_loops: Array = []        # the robot's loops: {centre, radius, members: Array[int], colour}
var grouping: Array = []           # the robot's steps still to show (from GroupLearner.steps)
var step_time := 0.0
var k_used := 0
var tried := {}                    # level 3: which ways have been tried
var by := ""
var stone_wobble := {2: 0.0, 3: 0.0, 4: 0.0}
var sign_wobble := {"colour": 0.0, "shape": 0.0}
var hint_time := 0.0
var idle_time := 0.0
var win_in := -1.0
var _tufts := []


func _ready() -> void:
	super()
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())


func level_count() -> int:
	return 3


static func make_item(spec: String) -> Dictionary:
	var kind := spec.get_slice(":", 0)
	var it := Things.plain(kind, Color(spec.get_slice(":", 1)) if spec.contains(":") else Color(0, 0, 0, 0))
	it["spec"] = spec
	return it


## This level's kinds, picked fresh each run: 3 plants, then 4, then 2 plants in 2 colours.
func pick_kinds(n: int) -> Array:
	var all: Array = Things.SETS["plants"].duplicate()
	all.shuffle()
	match n:
		1:
			return all.slice(0, 3)
		2:
			return all.slice(0, 4)
		_:
			var pair: Array = PAINT_PAIRS.pick_random()
			var paints: Array = [PAINTS[pair[0]], PAINTS[pair[1]]]
			var flowers := all.filter(func(k): return float(Things.KINDS[k]["clues"][1]) >= 1.0)   # leaves aren't pink
			var out := []
			for k in flowers.slice(0, 2):
				for c in paints:
					out.append(k + ":" + c)
			return out


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	plants.clear()
	loops.clear()
	strokes.clear()
	robot_loops.clear()
	grouping.clear()
	tried.clear()
	by = ""
	k_used = 0
	win_in = -1.0
	hint_time = 0.0
	idle_time = 0.0
	robot.highlight = -1
	kinds = pick_kinds(n)
	var specs := []
	for k in kinds:
		for i in 3:
			specs.append(k)
	specs.shuffle()
	var spots := scatter(specs.size())
	for i in specs.size():
		var c := _new_card(make_item(specs[i]), spots[i])
		c.state = "plant"
		c.scale = Vector2.ONE * 0.1
		c.target_scale = PLANT_SCALE
		plants.append(c)


## `n` places on the lawn, apart from each other (a messy field).
func scatter(n: int) -> Array:
	var out := []
	var guard := 0
	while out.size() < n and guard < 5000:
		guard += 1
		var a := randf() * TAU
		var r := sqrt(randf_range(FIELD_IN * FIELD_IN, FIELD_OUT * FIELD_OUT))
		var q := CENTRE + Vector2.from_angle(a) * r
		if out.all(func(o): return o.distance_to(q) >= PLANT_GAP):
			out.append(q)
	while out.size() < n:   # (never needed in practice) fill in round the middle of the field
		out.append(CENTRE + Vector2.from_angle(out.size() * TAU / n) * (FIELD_IN + FIELD_OUT) / 2.0)
	return out


func stone_pos(k: int, side: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(STONE_ANGLES[k] + 180.0 * side)) * STONE_R


func sign_pos(way: String) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(SIGN_ANGLES[way])) * STONE_R


func stone_at(p: Vector2) -> int:
	if level_no != 2:
		return -1
	for k in STONE_ANGLES:
		for side in 2:
			if p.distance_to(stone_pos(k, side)) <= STONE_SIZE + 12.0:
				return k
	return -1


func sign_at(p: Vector2) -> String:
	if level_no != 3:
		return ""
	for way in SIGN_ANGLES:
		if p.distance_to(sign_pos(way)) <= SIGN_SIZE + 12.0:
			return way
	return ""


func basket_at(_p: Vector2) -> int:
	return -1   # no baskets in the garden


func _flick_target(_p: Vector2, _vel: Vector2) -> int:
	return -1


func count_of(spec: String) -> int:
	return plants.filter(func(c): return c.item["spec"] == spec).size()


## The plants inside a loop drawn by a finger.
func inside(points: PackedVector2Array) -> Array[Card]:
	var out: Array[Card] = []
	for c in plants:
		if Geometry2D.is_point_in_polygon(c.position, points):
			out.append(c)
	return out


## A kids' loop holds all of one kind and nothing else.
func complete(lp: Dictionary) -> bool:
	var ins := inside(lp["points"])
	if ins.is_empty():
		return false
	var spec: String = ins[0].item["spec"]
	return ins.all(func(c): return c.item["spec"] == spec) and ins.size() == count_of(spec)


# ---------------------------------------------------------------- touches: drawing loops (level 1)

func _drawable(p: Vector2) -> bool:
	var r := p.distance_to(CENTRE)
	return level_no == 1 and stage == "play" and r > Robot.BODY_R + 30.0 and r < FIELD_OUT + 70.0 and _card_at(p) == null


func _touch_down(index: int, p: Vector2) -> void:
	if _drawable(p):
		strokes[index] = PackedVector2Array([p])
		last_touch = time
		idle_time = 0.0
		robot.face_toward(p)
		return
	super(index, p)


func _touch_move(index: int, p: Vector2) -> void:
	if strokes.has(index):
		last_touch = time
		var s: PackedVector2Array = strokes[index]
		if p.distance_to(s[s.size() - 1]) > 8.0:
			s.append(p)
			strokes[index] = s
			robot.look_at_pos = p
		return
	super(index, p)


func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	if strokes.has(index):
		var s: PackedVector2Array = strokes[index]
		strokes.erase(index)
		if not canceled:
			_finish_loop(s)
		return
	super(index, p, canceled)


func _finish_loop(s: PackedVector2Array) -> void:
	var length := 0.0
	for i in range(1, s.size()):
		length += s[i - 1].distance_to(s[i])
	if s.size() < 6 or length < MIN_LOOP or s[0].distance_to(s[s.size() - 1]) > CLOSE_GAP:
		if s.size() > 1:
			loops.append({"points": s, "colour": Color("c9b8a4"), "fade": 0.6, "born": time})   # a line, not a loop
		else:
			ripples.append([s[0], 0.0])
			Sfx.play("tap")
		return
	var lp := {"points": s, "colour": LOOP_COLOURS[loops.size() % LOOP_COLOURS.size()], "fade": -1.0, "born": time}
	var ins := inside(s)
	var spec: String = ins[0].item["spec"] if not ins.is_empty() else ""
	if ins.is_empty() or not ins.all(func(c): return c.item["spec"] == spec):
		lp["fade"] = 1.2   # round a mix (or nothing): it fades away
		for c in ins:
			c.wobble = 0.5
		Sfx.play("pop", 0.7)
	else:
		Sfx.play("pop", 1.1)
		if complete(lp):
			Sfx.play("happy", 1.1)
			robot.set_mood("happy", 0.8)
	loops.append(lp)
	var kept := loops.filter(func(l): return l["fade"] < 0.0)
	while kept.size() > KID_LOOPS_MAX:
		loops.erase(kept.pop_front())


# ---------------------------------------------------------------- moving plants

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage != "play" or not grouping.is_empty():
		return out
	for c in plants:
		if c.state == "plant" and not c.tweened:
			out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


## A plant let go stays where it is (kept on the lawn). Moving one breaks the robot's loops.
func _drop(c: Card, _b: int) -> void:
	idle_time = 0.0
	c.state = "plant"
	var d := c.target_pos - CENTRE
	var r := clampf(d.length(), FIELD_IN - 20.0, FIELD_OUT + 30.0)
	c.target_pos = CENTRE + d.normalized() * r
	c.target_rot = facing(c.target_pos)
	c.target_scale = PLANT_SCALE
	if not robot_loops.is_empty():
		robot_loops.clear()


# ---------------------------------------------------------------- the robot's loops (levels 2 and 3)

func _play_tap(p: Vector2) -> bool:
	if stage != "play" or not grouping.is_empty():
		return false
	var k := stone_at(p)
	if k > 0:
		stone_wobble[k] = 0.4
		learner.use = []
		_group(k)
		return true
	var way := sign_at(p)
	if way != "":
		group_by(way)
		return true
	return false


func group_by(way: String) -> void:
	by = way
	sign_wobble[way] = 0.4
	learner.use = BY[way]
	_group(2)


## The robot groups the plants into `k` loops, step by step.
func _group(k: int) -> void:
	idle_time = 0.0
	k_used = k
	grouping = learner.steps(plants.map(func(c): return c.item), k)
	step_time = STEP_SECONDS
	robot.set_mood("think", 1.0)
	Sfx.play("pop", 1.0)


## One step: the plants walk to their group's place and the robot draws a loop round each group.
func _show_step(assign: Array) -> void:
	robot_loops.clear()
	for g in k_used:
		var members: Array[int] = []
		for i in assign.size():
			if assign[i] == g:
				members.append(i)
		var mid := CENTRE + Vector2.from_angle(PI / 4.0 + g * TAU / k_used) * GATHER_R
		var ring := 0.0 if members.size() <= 1 else maxf(52.0, members.size() * PLANT_GAP / TAU)
		for j in members.size():
			var c: Card = plants[members[j]]
			var q := mid + Vector2.from_angle(j * TAU / members.size() + g) * ring
			c.target_pos = q
			c.target_rot = facing(q)
		robot_loops.append({"centre": mid, "radius": ring + LOOP_PAD, "members": members,
			"colour": LOOP_COLOURS[g % LOOP_COLOURS.size()]})
	Sfx.play("drop", 1.0)


## The robot's last step: is every loop one kind (level 2: with every kind in its own loop)?
func _judge() -> void:
	var feature := ""
	if level_no == 3:
		feature = by
	var pure := true
	for lp in robot_loops:
		var vals := {}
		for i in lp["members"]:
			vals[_key(plants[i].item["spec"], feature)] = true
		pure = pure and vals.size() == 1
	if level_no == 2:
		if pure and k_used == kinds.size():
			robot.set_mood("happy", 1.2)
			win_in = 1.8
		else:
			robot.set_mood("oops", 1.0)   # too few loops mix kinds (or a kind split up): try another stone
		return
	if pure:
		tried[by] = true
		robot.set_mood("happy", 1.0)
		if tried.size() == 2:
			win_in = 1.8


## What a plant is, looked at one way: its kind and colour, just its colour, or just its kind.
static func _key(spec: String, way: String) -> String:
	match way:
		"colour":
			return spec.get_slice(":", 1)
		"shape":
			return spec.get_slice(":", 0)
	return spec


func _play_progress() -> bool:
	return level_no > 1 or not loops.is_empty() or k_used > 0


func _play_step(delta: float) -> void:
	idle_time += delta
	for k in stone_wobble:
		stone_wobble[k] = maxf(0.0, stone_wobble[k] - delta)
	for w in sign_wobble:
		sign_wobble[w] = maxf(0.0, sign_wobble[w] - delta)
	# Loops that fade (lines, mixes) go; a loop that came to hold a mix (a plant moved in) fades too.
	for lp in loops.duplicate():
		if lp["fade"] >= 0.0:
			lp["fade"] -= delta
			if lp["fade"] <= 0.0:
				loops.erase(lp)
		elif not inside(lp["points"]).is_empty():
			var ins := inside(lp["points"])
			var spec: String = ins[0].item["spec"]
			if not ins.all(func(c): return c.item["spec"] == spec):
				lp["fade"] = 1.0
	if not grouping.is_empty():
		step_time += delta
		if step_time >= STEP_SECONDS:
			step_time = 0.0
			_show_step(grouping.pop_front())
			if grouping.is_empty():
				_judge()
	# Plants in a complete loop bloom.
	var done_kinds := {}
	for c in plants:
		c.glow = 0.0
	for lp in loops:
		if lp["fade"] < 0.0 and complete(lp):
			for c in inside(lp["points"]):
				c.glow = 0.7
				done_kinds[c.item["spec"]] = true
	if level_no == 1 and win_in < 0.0 and done_kinds.size() == kinds.size():
		win_in = 1.5
		robot.set_mood("happy", 1.2)
	if win_in > 0.0:
		win_in -= delta
		if win_in <= 0.0:
			_level_won()
			return
	_hints(delta)


func _hints(delta: float) -> void:
	hint_time += delta
	if idle_time < HINT_AFTER or hint_time < HINT_EVERY or not grouping.is_empty() or win_in > 0.0:
		return
	hint_time = 0.0
	match level_no:
		1:
			for c in plants:   # the plants of one kind that has no loop yet
				if c.glow <= 0.0:
					var spec: String = c.item["spec"]
					for d in plants:
						if d.item["spec"] == spec:
							d.wobble = 0.6
					return
		2:
			stone_wobble[clampi(k_used + 1, 2, 4)] = 0.8   # one loop more than last time
		3:
			for way in SIGN_ANGLES:
				if not tried.has(way):
					sign_wobble[way] = 1.0
					return


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var lawn: Color = LAWNS[(level_no - 1) % LAWNS.size()]
	draw_table(lawn)
	_draw_lawn(lawn)
	# The robot's loops: soft crayon rings, a little uneven (fixed, so they never flicker).
	for g in robot_loops.size():
		var lp: Dictionary = robot_loops[g]
		_draw_soft_loop(lp["centre"], lp["radius"], lp["colour"], g)
	# The kids' loops, and lines being drawn.
	for lp in loops:
		var a := 1.0 if lp["fade"] < 0.0 else clampf(lp["fade"], 0.0, 1.0)
		var pts: PackedVector2Array = lp["points"]
		var closed := pts.duplicate()
		if lp["fade"] < 0.0 or pts.size() > 2:
			closed.append(pts[0])
		if pts.size() >= 2:
			draw_polyline(closed if lp["fade"] < 0.0 else pts, Color(lp["colour"], 0.85 * a), 7.0, true)
	for s in strokes.values():
		if (s as PackedVector2Array).size() >= 2:
			draw_polyline(s, Color(LOOP_COLOURS[loops.size() % LOOP_COLOURS.size()], 0.7), 7.0, true)
	if level_no == 2:
		for k in STONE_ANGLES:
			for side in 2:
				_draw_stone(k, side)
	if level_no == 3:
		for way in SIGN_ANGLES:
			_draw_sign(way)
	draw_level_dots()
	draw_ripples()


func _draw_lawn(lawn: Color) -> void:
	if _tufts.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		while _tufts.size() < 60:
			_tufts.append([CENTRE + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(110.0, 470.0), rng.randf_range(-0.3, 0.3)])
	var blade := lawn.darkened(0.12).lerp(LEAF, 0.35)
	for t in _tufts:
		var q: Vector2 = t[0]
		for k in 3:
			var d := Vector2.from_angle(-PI / 2.0 + float(t[1]) + (k - 1) * 0.45)
			draw_line(q, q + d * (9.0 if k == 1 else 7.0), blade, 2.5)
	# A low hedge round the edge of the lawn.
	for k in 120:
		var q := CENTRE + Vector2.from_angle(k * TAU / 120.0) * 482.0
		draw_circle(q, 11.0, LEAF if k % 2 == 0 else LEAF.lightened(0.06))


func _draw_soft_loop(c: Vector2, r: float, col: Color, seed_no: int) -> void:
	var pts := PackedVector2Array()
	for i in 49:
		var a := i * TAU / 48.0
		pts.append(c + Vector2.from_angle(a) * r * (1.0 + 0.035 * sin(a * 3.0 + seed_no * 1.7)))
	draw_polyline(pts, Color(col, 0.85), 7.0, true)


## A round stone with `k` dots: tap it and the robot makes that many loops.
func _draw_stone(k: int, side: int) -> void:
	var p := stone_pos(k, side)
	var w := sin(stone_wobble[k] * 24.0) * 0.25 * minf(stone_wobble[k], 1.0)
	draw_set_transform(p, facing(p) + w, Vector2.ONE)
	draw_circle(Vector2(0, 4), STONE_SIZE, Color(0, 0, 0, 0.08))
	draw_circle(Vector2.ZERO, STONE_SIZE, Color("d9cdbd") if k != k_used else Color("efe2cc"))
	draw_circle(Vector2(-8, -8), 5.0, Color(1, 1, 1, 0.3))
	for j in k:
		draw_arc(Vector2.from_angle(j * TAU / k - PI / 2.0) * (0.0 if k == 1 else 10.0), 5.0, 0, TAU, 12,
			Color("6b5a4e"), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Level 3's signs: colour (three paint dots) and shape (the outline of a plant).
func _draw_sign(way: String) -> void:
	var p := sign_pos(way)
	var w := sin(sign_wobble[way] * 24.0) * 0.25 * minf(sign_wobble[way], 1.0)
	draw_set_transform(p, facing(p) + w, Vector2.ONE)
	draw_circle(Vector2(0, 4), SIGN_SIZE, Color(0, 0, 0, 0.08))
	draw_circle(Vector2.ZERO, SIGN_SIZE, Color("fbf3e6") if by != way else Color("fff6d6"))
	draw_arc(Vector2.ZERO, SIGN_SIZE - 3.0, 0, TAU, 32, Color("6fa866") if tried.has(way) else Color("c9a27a"), 4.0)
	if way == "colour":
		for j in 3:
			draw_circle(Vector2.from_angle(j * TAU / 3.0 - PI / 2.0) * 11.0, 8.0, Color(PAINTS[j]))
	else:
		var k: String = kinds[0].get_slice(":", 0) if not kinds.is_empty() else "daisy"
		Things.draw(self, Things.plain(k, Color("b8a58c")), Vector2(0, 2), 20.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
