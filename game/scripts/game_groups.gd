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
const LAWNS := [Color("e9f1dc"), Color("eef0d2"), Color("e6e6ee"), Color("e3eee4")]   # the last: the top stage, a cool morning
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
var _done_count := 0
var plant_seat := {}               # level 1 with 2 to 4 kids: plant -> the seat whose patch it belongs to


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


## This level's kinds, picked fresh each run: 3 plants, then 4, then 2 plants in 2 colours; the top stage (stage 4,
## again and again): 3 plants in 2 colours, so by shape there are 3 groups and by colour 2.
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
			for k in flowers.slice(0, 3 if top else 2):
				for c in paints:
					out.append(k + ":" + c)
			return out


## Level 1's lines name one of its plants ("Which plants go with the daisy?"); level 3's, its two colours.
func _talk_names() -> Dictionary:
	if top or kinds.is_empty():
		return {}
	if level_no == 1:
		return {"plant": str(kinds[0]).get_slice(":", 0)}
	if level_no == 3:
		var cs := []
		for k in kinds:
			var c := str(k).get_slice(":", 1)
			if str(k).contains(":") and not c in cs:
				cs.append(c)
		if cs.size() >= 2:
			return {"c1": TalkLines.colour_id(Color(cs[0])), "c2": TalkLines.colour_id(Color(cs[1]))}
	return {}


## The robot's thought bubble when a level is won (PlayLevel): one ring per group in that group's colour, with one of
## its plants inside: the kids' loops on level 1, the robot's own after that (it found them by itself).
func _talk_thought() -> Callable:
	var groups := []   # [colour, item]
	if level_no == 1 and not top:
		for lp in loops:
			if lp["fade"] >= 0.0:
				continue   # (a line or a loop that is going away)
			for c in plants:
				if Geometry2D.is_point_in_polygon(c.position, lp["points"]):
					groups.append([lp["colour"], c.item])
					break
	else:
		for lp in robot_loops:
			if not lp["members"].is_empty():
				groups.append([lp["colour"], plants[lp["members"][0]].item])
	if groups.is_empty():
		return Callable()
	return func(ci: CanvasItem, at: Vector2, r: float):
		var n := groups.size()
		for i in n:
			var p := at if n == 1 else at + Vector2.from_angle(-PI / 2.0 + i * TAU / n) * r * 0.52
			ci.draw_arc(p, r * 0.34, 0, TAU, 24, groups[i][0], 3.0)
			Items.stamp(ci, groups[i][1], p, r * 0.2)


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
	_tut_home.clear()
	by = ""
	k_used = 0
	win_in = -1.0
	hint_time = 0.0
	idle_time = 0.0
	robot.highlight = -1
	plant_seat.clear()
	kinds = pick_kinds(n)
	# 1 player: three of each kind, anywhere on the lawn. 2 to 4 players (docs/PLAYERS-PLAN.md): level 1 gives every
	# kid their own patch with their own plants of every kind (fewer each with 3 or 4 kids), and a loop is done when it
	# holds all of one kind from that patch; levels 2 and 3 spread the one shared field over the slices (the robot
	# gathers it all).
	var specs := []
	var spots := []
	if n == 1 and Players.count > 1:
		var copies := 3 if Players.count == 2 else 2
		for seat in Players.count:
			var mine := []
			for k in kinds:
				for i in copies:
					mine.append(k)
			mine.shuffle()
			specs.append_array(mine)
			spots.append_array(scatter(mine.size(), seat))
	else:
		for k in kinds:
			for i in (2 if top else 3):   # the top stage has 6 kinds: two of each keeps the field as full as before
				specs.append(k)
		specs.shuffle()
		var share := Players.share(specs.size())
		for seat in Players.count:
			spots.append_array(scatter(share[seat], seat if Players.count > 1 else -1))
	for i in specs.size():
		var c := _new_card(make_item(specs[i]), spots[i])
		c.state = "plant"
		c.scale = Vector2.ONE * 0.1
		c.target_scale = PLANT_SCALE
		plants.append(c)
		if n == 1 and Players.count > 1:
			plant_seat[c] = Players.seat_of(spots[i])


## `n` places on the lawn, apart from each other (a messy field): anywhere, or (seat >= 0) inside that kid's slice,
## clear of its edges.
func scatter(n: int, seat := -1) -> Array:
	var out := []
	var guard := 0
	while out.size() < n and guard < 8000:
		guard += 1
		if seat >= 0 and guard % 400 == 0:
			out.clear()   # (a kid's slice is small: a scatter that has jammed starts again)
		var a := randf() * TAU
		if seat >= 0:
			a = Players.seats[seat] + randf_range(-PI, PI) / Players.count
		var r := sqrt(randf_range(FIELD_IN * FIELD_IN, FIELD_OUT * FIELD_OUT))
		var q := CENTRE + Vector2.from_angle(a) * r
		if seat >= 0 and not in_slice(q, seat, PLANT_GAP * 0.5):
			continue
		if out.all(func(o): return o.distance_to(q) >= PLANT_GAP):
			out.append(q)
	while out.size() < n:   # (never needed in practice) fill in round the middle of the field
		var at := Players.seats[seat] if seat >= 0 else 0.0
		var spread := 0.9 * TAU / Players.count if seat >= 0 else TAU
		out.append(CENTRE + Vector2.from_angle(at + (out.size() + 0.5 - n / 2.0) * spread / n) * (FIELD_IN + FIELD_OUT) / 2.0)
	return out


## Is p inside kid `seat`'s slice, at least `pad` from its edges? (Always, with 1 player.)
static func in_slice(p: Vector2, seat: int, pad: float) -> bool:
	if Players.count == 1:
		return true
	var off := absf(angle_difference(Players.seats[seat], (p - CENTRE).angle()))
	return off < PI / Players.count and p.distance_to(CENTRE) * sin(PI / Players.count - off) >= pad


## p moved round the centre (same distance) until it lies inside kid `seat`'s slice, `pad` from its edges.
static func into_slice(p: Vector2, seat: int, pad: float) -> Vector2:
	if Players.count == 1:
		return p
	var r := maxf(p.distance_to(CENTRE), 1.0)
	var half := maxf(0.0, PI / Players.count - asin(minf(1.0, pad / r)))
	var off := clampf(angle_difference(Players.seats[seat], (p - CENTRE).angle()), -half, half)
	return CENTRE + Vector2.from_angle(Players.seats[seat] + off) * r


## What a plant belongs with: its kind, and (level 1 with 2 to 4 kids) whose patch it is from.
func group_of(c: Card) -> String:
	return c.item["spec"] + ("|%d" % plant_seat[c] if plant_seat.has(c) else "")


## Level 1 with 2 to 4 kids: one light per kid, lit once every kind in their patch is looped (the robot waits for all).
const PART_LIGHT_R := 160.0          # between the robot and the plants
var _lit := []                       # seat_lights() as last worked out (for drawing; it is slow to work out)
var _lit_for: Variant = null         # the looped kinds _lit was worked out for
func seat_lights() -> Array:
	var out := []
	for seat in Players.count:
		out.append(kinds.all(func(k): return members(k + "|%d" % seat).any(func(c): return c.glow > 0.0)))
	return out


## Every group the kids must loop on level 1: each kind, once per kid's patch with 2 to 4 players.
func all_groups() -> Array:
	if plant_seat.is_empty():
		return kinds.duplicate()
	var out := []
	for seat in Players.count:
		for k in kinds:
			out.append(k + "|%d" % seat)
	return out


func members(g: String) -> Array:
	return plants.filter(func(c): return group_of(c) == g)


## How many sets of stones (level 2) and signs (level 3) round the robot: one each side with 1 player, else one in
## front of every kid.
func stone_sides() -> int:
	return 2 if Players.count == 1 else Players.count


## A stone (k loops) of set `side`. With 2 to 4 kids each set sits in front of its kid, 2 3 4 from their left.
func stone_pos(k: int, side: int) -> Vector2:
	if Players.count == 1:
		return CENTRE + Vector2.from_angle(deg_to_rad(STONE_ANGLES[k] + 180.0 * side)) * STONE_R
	return CENTRE + Vector2.from_angle(Players.seats[side] + deg_to_rad(25.0 * (3 - k))) * STONE_R


## A sign of set `side`: with 2 to 4 kids, colour on the kid's left and shape on their right.
func sign_pos(way: String, side := 0) -> Vector2:
	if Players.count == 1:
		return CENTRE + Vector2.from_angle(deg_to_rad(SIGN_ANGLES[way])) * STONE_R
	return CENTRE + Vector2.from_angle(Players.seats[side] + deg_to_rad(20.0 if way == "colour" else -20.0)) * STONE_R


func stone_at(p: Vector2) -> int:
	if level_no != 2:
		return -1
	for k in STONE_ANGLES:
		for side in stone_sides():
			if p.distance_to(stone_pos(k, side)) <= STONE_SIZE + 12.0:
				return k
	return -1


func sign_at(p: Vector2) -> String:
	if level_no != 3:
		return ""
	for way in SIGN_ANGLES:
		for side in (1 if Players.count == 1 else Players.count):
			if p.distance_to(sign_pos(way, side)) <= SIGN_SIZE + 12.0:
				return way
	return ""


func basket_at(_p: Vector2) -> int:
	return -1   # no baskets in the garden


func _flick_target(_p: Vector2, _vel: Vector2) -> int:
	return -1


## The plants inside a loop drawn by a finger.
func inside(points: PackedVector2Array) -> Array[Card]:
	var out: Array[Card] = []
	for c in plants:
		if Geometry2D.is_point_in_polygon(c.position, points):
			out.append(c)
	return out


## A kids' loop holds all of one kind (from one kid's patch, with 2 to 4 kids) and nothing else.
func complete(lp: Dictionary) -> bool:
	var ins := inside(lp["points"])
	if ins.is_empty():
		return false
	var g := group_of(ins[0])
	return ins.all(func(c): return group_of(c) == g) and ins.size() == members(g).size()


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
	var g: String = group_of(ins[0]) if not ins.is_empty() else ""
	if ins.is_empty() or not ins.all(func(c): return group_of(c) == g):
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
	# Too many loops: the oldest not-done one goes (with 3 or 4 kids more loops are needed, so more may stay).
	var cap := maxi(KID_LOOPS_MAX, all_groups().size() + 3)
	var kept := loops.filter(func(l): return l["fade"] < 0.0)
	while kept.size() > cap:
		var spare: Array = kept.filter(func(l): return not complete(l))
		var gone: Dictionary = spare[0] if not spare.is_empty() else kept[0]
		kept.erase(gone)
		loops.erase(gone)


# ---------------------------------------------------------------- moving plants

## A finger on a stone or a sign taps it, even with a plant lying close by (the robot's loops can gather plants
## right up to them, and a plant within GRAB_R would otherwise be picked up instead). A plant is picked up only
## within PLANT_GRAB_R (a little more than it is drawn), so a loop can be started close round gathered plants.
const PLANT_GRAB_R := 62.0
func _card_at(p: Vector2) -> Card:
	if stone_at(p) > 0 or sign_at(p) != "":
		return null
	var c: Card = super(p)
	return c if c != null and c.position.distance_to(p) <= PLANT_GRAB_R else null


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
	if plant_seat.has(c):   # a plant stays in its kid's patch: let go over the line, it slides back to its own side
		c.target_pos = into_slice(c.target_pos, plant_seat[c], PLANT_GAP * 0.4)
	c.target_rot = facing(c.target_pos)
	c.target_scale = PLANT_SCALE
	if plants.any(func(o): return o != c and group_of(o) == group_of(c) and o.position.distance_to(c.target_pos) < PLANT_GAP * 1.3):
		goal_reached()   # put beside one of its own kind: the tutorial hand waits again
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


## Every frame each kids' loop was tested against every plant (inside, complete), ~0.4 ms on the PC with 4 kids and
## their loops (~5 ms on the table). A loop's points never change, so what lies in it changes only when a plant moves:
## the answers are kept in the loop and worked out again only then (when _plants_now() changes).
var _plants_seen: Array = []         # _plants_now() when _plants_ver last went up
var _plants_ver := 0
func _plants_now() -> Array:
	var out := []
	for c in plants:
		out.append([c.get_instance_id(), c.position, c.lifted, group_of(c)])
	return out


## inside(lp["points"]), worked out again only when the plants have moved since.
func _loop_in(lp: Dictionary) -> Array:
	if lp.get("in_ver", -1) != _plants_ver:
		lp["in_ver"] = _plants_ver
		lp["in"] = inside(lp["points"])
		lp.erase("done")
	return lp["in"]


## complete(lp), the same way.
func _loop_done(lp: Dictionary) -> bool:
	var ins := _loop_in(lp)
	if not lp.has("done"):
		var ok := false
		if not ins.is_empty():
			var g := group_of(ins[0])
			ok = ins.all(func(c): return group_of(c) == g) and ins.size() == members(g).size()
		lp["done"] = ok
	return lp["done"]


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
	# What lies in each loop is worked out again only when a plant has moved (see _loop_in).
	var now := _plants_now()
	if now != _plants_seen:
		_plants_seen = now
		_plants_ver += 1
	# Loops that fade (lines, mixes) go; a loop that came to hold a mix (a plant moved in) fades too.
	for lp in loops.duplicate():
		if lp["fade"] >= 0.0:
			lp["fade"] -= delta
			if lp["fade"] <= 0.0:
				loops.erase(lp)
		elif not _loop_in(lp).is_empty():
			# A plant only being carried across a loop doesn't spoil it; one put down inside it does.
			var ins := _loop_in(lp).filter(func(c): return not c.lifted)
			if ins.is_empty():
				continue
			var g: String = group_of(ins[0])
			if not ins.all(func(c): return group_of(c) == g):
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
		if lp["fade"] < 0.0 and _loop_done(lp):
			for c in _loop_in(lp):
				c.glow = 0.7
				done_kinds[group_of(c)] = true
	if done_kinds != _lit_for:   # the kids' lights follow the looped kinds: worked out only when those change
		_lit_for = done_kinds
		_lit = seat_lights()
	if done_kinds.size() > _done_count:
		goal_reached()   # a new kind looped: the tutorial hand waits again
	_done_count = done_kinds.size()
	if level_no == 1 and win_in < 0.0 and done_kinds.size() == all_groups().size():
		win_in = 1.5
		robot.set_mood("happy", 1.2)
	if win_in > 0.0:
		win_in -= delta
		if win_in <= 0.0:
			_level_won()
			return
	_hints(delta)


## The tutorial hand (level 1 only). The plants start scattered, so the hand works on one kind at a time.
## 1 player: it picks a free patch of lawn for that kind (its "home", kept until the kind is looped, so the hand never
## chases about), carries away anything else lying there, brings the kind's plants in as a small triangle, then traces
## a loop round them. 2 to 4 kids: every kind has a fixed spot in each kid's patch (two near the middle of the slice,
## one further out); the hand carries plants to their own kind's spot (anything in the way goes to its own spot too),
## then loops them. If a kind already lies together with nothing else in between, it goes straight to the loop.
const TUT_HOME_R := (FIELD_IN + FIELD_OUT) / 2.0
const TUT_CLEAR := 165.0             # nothing else this near a home
var _tut_home := {}                  # group (see group_of) -> Vector2


## The guided round (BeltLevel.GUIDE_QUIET) shows gathering the first kind and drawing a loop round it; the other
## groups the kids find themselves, with a hint after 10 s.
func _guide_taught() -> bool:
	return _done_count > 0


## The hand's move is asked for every frame while it shows, and working it out with 2 to 4 kids took ~0.5 ms on the PC
## (~6 ms on the table, every frame). So it is worked out again only when something it reads has changed (_tut_state);
## otherwise the last answer is given again, which is what working it out again would give.
var _tut_move := {}                  # the last answer of _tutorial_move_now()
var _tut_move_for: Array = []        # _tut_state() just before it was worked out
func _tutorial_move() -> Dictionary:
	if stage != "play" or win_in > 0.0 or not strokes.is_empty() or _any_held():
		return {}
	var key := _tut_state()
	if key != _tut_move_for:
		_tut_move = _tutorial_move_now()
		_tut_move_for = key   # taken before: if the hand's homes (_tut_home) changed just now, it is worked out again
	return _tut_move


## Everything _tutorial_move_now() reads: the level and seats, each plant (where, its kind and patch, looped or not,
## whether a finger may pick it up), the kids' finished loops, and the hand's homes for the kinds.
func _tut_state() -> Array:
	var ps := []
	for c in plants:
		ps.append([c.get_instance_id(), c.position, c.glow > 0.0, c.state, c.tweened, c.item["spec"], plant_seat.get(c, -1)])
	var ls := []
	for lp in loops:
		if lp["fade"] < 0.0:
			ls.append(lp["points"])
	return [level_no, stage, grouping.is_empty(), Players.count, Players.seats.duplicate(), kinds.duplicate(), ps, ls,
		_tut_home.duplicate()]


func _tutorial_move_now() -> Dictionary:
	var todo := all_groups().filter(func(g): return not members(g).any(func(c): return c.glow > 0.0))
	if todo.is_empty():
		return {}
	for g in todo:
		var lp := _loop_round(g)
		if not lp.is_empty():
			return lp
	if Players.count > 1:
		for g in todo:   # the first group the hand can help along
			var mv := _tut_to_spot(g)
			if not mv.is_empty():
				return mv
		return {}
	var g: String = todo[0]
	var home: Vector2 = _tut_home.get(g, Vector2.INF)
	if home == Vector2.INF or not _home_ok(home):
		home = _pick_home(g)
		if home == Vector2.INF:
			return {}
		_tut_home[g] = home
	# Anything else lying on the home patch moves off it.
	for c in plants:
		if group_of(c) != g and c.glow <= 0.0 and c.position.distance_to(home) < TUT_CLEAR:
			var spot := _free_spot(c, home, TUT_CLEAR + 50.0)
			if spot != Vector2.INF:
				return {"from": c.position, "to": spot, "card": c}
	# The kind's plants come in to the triangle's free corners, the nearest plant first (a short, clear first show).
	var slots := _home_slots(home)
	var group := members(g)
	var placed := []
	for c in group:
		for s in slots:
			if not s in placed and c.position.distance_to(s) < 30.0:
				placed.append(s)
				break
	group.sort_custom(func(a, b): return a.position.distance_to(home) < b.position.distance_to(home))
	for c in group:
		if slots.any(func(s): return c.position.distance_to(s) < 30.0):
			continue
		for s in slots:
			if not s in placed and not plants.any(func(o): return o != c and o.position.distance_to(s) < PLANT_GAP * 0.6):
				return {"from": c.position, "to": s, "card": c}
	return {}


## 2 to 4 kids: kind k's spot in kid `seat`'s patch for the tutorial hand: two near the middle of the slice, one further
## out between them (far enough apart for a loop round each).
## Room a gathered group needs round it for the hand's loop (_loop_round: its tightest loop with a start a finger can
## use is about 56 past the plants, and nothing else within 20 of it). Spots, parking and clearing all keep this.
const TUT_LOOP_CLEAR := 80.0
const TUT_LOOP_CLEAR_TIGHT := 66.0          # the tightest loop (46 past the plants), when a slice is crowded
const PATCH_SPOTS := [[-0.23, 250.0], [0.23, 250.0], [0.0, 360.0]]


func _patch_spot(seat: int, k: int) -> Vector2:
	var s: Array = PATCH_SPOTS[k % PATCH_SPOTS.size()]
	return CENTRE + Vector2.from_angle(Players.seats[seat] + s[0] * TAU / Players.count) * s[1]


## How far group g's plants sit from its spot (a pair, or a triangle of three).
func _slot_r(g: String) -> float:
	return 36.0 if members(g).size() <= 2 else 44.0


## The spot group g gathers on: its own if there is room for its loop there, else the nearest place in its kid's slice
## that has (plants a kid already looped elsewhere can lie on a kind's own spot). Room means: no looped plant inside
## where its loop will go, the spots of kinds still to loop far enough away for two loops, and its plants inside the
## slice and on the lawn. Kept (in _tut_home) while it stays good, so the hand never chases.
func _group_spot(g: String) -> Vector2:
	var seat: int = g.get_slice("|", 1).to_int()
	var sr := _slot_r(g)
	var good := func(q: Vector2, cl := TUT_LOOP_CLEAR_TIGHT) -> bool:
		var r := q.distance_to(CENTRE)
		if r < FIELD_IN - 20.0 + sr or r > FIELD_OUT + 30.0 - sr or not in_slice(q, seat, sr + PLANT_GAP * 0.4):
			return false
		if plants.any(func(c): return c.glow > 0.0 and c.position.distance_to(q) < sr + cl):
			return false
		for h in _tut_home:
			if h != g and not members(h).any(func(c): return c.glow > 0.0) \
					and _tut_home[h].distance_to(q) < sr + _slot_r(h) + cl:
				return false
		return true
	var kept: Vector2 = _tut_home.get(g, Vector2.INF)
	if kept != Vector2.INF and good.call(kept):
		return kept
	var own := _patch_spot(seat, kinds.find(g.get_slice("|", 0)))
	var best := Vector2.INF
	for cl in [TUT_LOOP_CLEAR, TUT_LOOP_CLEAR_TIGHT]:   # room for a roomy loop; in a crowded slice, a tight one
		if good.call(own, cl):
			best = own
			break
		var span := PI / Players.count
		for ri in 8:
			for ai in 25:
				var q := CENTRE + Vector2.from_angle(Players.seats[seat] + span * (ai / 12.0 - 1.0)) * (230.0 + ri * 20.0)
				if good.call(q, cl) and q.distance_to(own) < best.distance_to(own):
					best = q
		if best != Vector2.INF:
			break
	if best != Vector2.INF:
		_tut_home[g] = best
	return best

## The places for group g's plants round its spot: a pair side by side (across the slice), or a small triangle.
func _patch_slots(g: String) -> Array:
	var centre := _group_spot(g)
	if centre == Vector2.INF:
		return []
	var a := (centre - CENTRE).angle()
	var n := members(g).size()
	var out := []
	for j in n:
		if n == 2:
			out.append(centre + Vector2.from_angle(a + PI / 2.0) * (_slot_r(g) if j == 0 else -_slot_r(g)))
		else:
			out.append(centre + Vector2.from_angle(a + j * TAU / n) * _slot_r(g))
	return out


## A slot of c's own group nobody else lies on (INF if none).
func _own_free_slot(c: Card) -> Vector2:
	for s in _patch_slots(group_of(c)):
		if not plants.any(func(o): return o != c and o.position.distance_to(s) < 30.0):
			return s
	return Vector2.INF


## The next move bringing group g to its spot in its kid's patch (empty if there is none to show now).
func _tut_to_spot(g: String) -> Dictionary:
	var slots := _patch_slots(g)
	if slots.is_empty():
		return {}
	var centre := _group_spot(g)
	var group := members(g)
	group.sort_custom(func(a, b): return a.position.distance_to(centre) < b.position.distance_to(centre))
	for c in group:
		if slots.any(func(s): return c.position.distance_to(s) < 10.0):
			continue
		for s in slots:
			if not plants.any(func(o): return o != c and o.position.distance_to(s) < 30.0):
				return {"from": c.position, "to": s, "card": c}
		for s in slots:   # every free slot is taken by another kind's plant: it goes to its own spot first
			for o in plants:
				if group_of(o) != g and o.glow <= 0.0 and o.position.distance_to(s) < 30.0:
					var to := _own_free_slot(o)
					if to == Vector2.INF:
						to = _park_spot(o, centre, _slot_r(g) + TUT_LOOP_CLEAR + 10.0)
					if to != Vector2.INF:
						return {"from": o.position, "to": to, "card": o}
	# Another kind's plant lying where the loop will go moves to its own spot.
	for o in plants:
		if group_of(o) != g and o.glow <= 0.0 and o.position.distance_to(centre) < _slot_r(g) + TUT_LOOP_CLEAR \
				and not _patch_slots(group_of(o)).any(func(s): return o.position.distance_to(s) < 10.0):
			var to := _own_free_slot(o)
			if to == Vector2.INF:
				to = _park_spot(o, centre, _slot_r(g) + TUT_LOOP_CLEAR + 10.0)
			if to != Vector2.INF:
				return {"from": o.position, "to": to, "card": o}
	return {}


## Somewhere in o's own kid's slice to put it for now: on the lawn, clear of the other plants, of finished loops and
## of every kind's slots, and at least `clear` from `away` (outside the loop the hand is about to show). Nearest to o.
func _park_spot(o: Card, away: Vector2, clear: float) -> Vector2:
	var seat: int = plant_seat.get(o, 0)
	var taken := []
	for h in _tut_home:
		if not members(h).any(func(c): return c.glow > 0.0):
			taken.append_array(_patch_slots(h))
	var best := Vector2.INF
	var span := PI / Players.count
	for ri in 9:
		for ai in 25:
			var q := CENTRE + Vector2.from_angle(Players.seats[seat] + span * (ai / 12.0 - 1.0)) * (FIELD_IN + ri * 21.0)
			if q.distance_to(away) < clear or not in_slice(q, seat, PLANT_GAP * 0.4):
				continue
			if plants.any(func(c): return c != o and c.position.distance_to(q) < 75.0):
				continue
			if taken.any(func(s): return s.distance_to(q) < 40.0):
				continue
			if loops.any(func(lp): return lp["fade"] < 0.0 and Geometry2D.is_point_in_polygon(q, lp["points"])):
				continue
			if q.distance_to(o.position) < best.distance_to(o.position):
				best = q
	return best


## The three corners of a small triangle round `home` (pointing out to the rim), one plant each.
func _home_slots(home: Vector2) -> Array:
	var out_dir := (home - CENTRE).normalized()
	var side := out_dir.orthogonal()
	var h := PLANT_GAP * 0.5
	return [home + out_dir * h * 0.95, home - out_dir * h * 0.5 + side * h, home - out_dir * h * 0.5 - side * h]


## A home stays good while it is out of every finished loop and clear of the plants that bloom in one.
func _home_ok(home: Vector2) -> bool:
	if loops.any(func(lp): return lp["fade"] < 0.0 and Geometry2D.is_point_in_polygon(home, lp["points"])):
		return false
	return not plants.any(func(c): return c.glow > 0.0 and c.position.distance_to(home) < TUT_CLEAR + 30.0)


## The best home for group `g`: a good spot on the middle of the lawn with the fewest other plants to move off it,
## nearest the group's own plants.
func _pick_home(g: String) -> Vector2:
	var best := Vector2.INF
	var best_score := INF
	for i in 36:
		var q: Vector2 = CENTRE + Vector2.from_angle(i * TAU / 36.0) * TUT_HOME_R
		if not _home_ok(q):
			continue
		var in_way := plants.filter(func(c): return group_of(c) != g and c.position.distance_to(q) < TUT_CLEAR).size()
		var walk := 0.0
		for c in members(g):
			walk += c.position.distance_to(q)
		var score: float = in_way * 400.0 + walk
		if score < best_score:
			best_score = score
			best = q
	return best


## A free spot on the lawn (in its own kid's patch, with 2 to 4 kids) for `moving`, away from `away` by at least
## `clear`, out of every finished loop and away from every home: beside its own group if it can be, else the free spot
## furthest from `away`.
func _free_spot(moving: Card, away: Vector2, clear: float) -> Vector2:
	var best := Vector2.INF
	var best_score := -INF
	var own := members(group_of(moving)).filter(func(c): return c != moving)
	var seat: int = plant_seat.get(moving, -1)
	var n := 36 if seat < 0 else 72
	for ring in [FIELD_IN + 20.0, TUT_HOME_R, FIELD_OUT - 15.0]:
		for i in n:
			var q: Vector2 = CENTRE + Vector2.from_angle(i * TAU / n) * ring
			if q.distance_to(away) < clear:
				continue
			if seat >= 0 and not in_slice(q, seat, PLANT_GAP * 0.5):
				continue
			if plants.any(func(c): return c != moving and c.position.distance_to(q) < PLANT_GAP * 0.85):
				continue
			if loops.any(func(lp): return lp["fade"] < 0.0 and Geometry2D.is_point_in_polygon(q, lp["points"])):
				continue
			if _tut_home.values().any(func(h): return h.distance_to(q) < TUT_CLEAR):
				continue
			var near_own := own.any(func(c): return c.position.distance_to(q) < PLANT_GAP * 1.3)
			var score: float = (1000.0 if near_own else 0.0) + q.distance_to(away)
			if score > best_score:
				best_score = score
				best = q
	return best

## For the checks (TUTORIAL_DEBUG): the groups still to loop, where their plants are, and what else lies near them.
func tut_debug() -> String:
	var out := ""
	for g in all_groups():
		var ms := members(g)
		if ms.any(func(c): return c.glow > 0.0):
			continue
		var mid := Vector2.ZERO
		for c in ms:
			mid += c.position / ms.size()
		out += "\n     todo %s: %s mid %s spot %s home %s" % [g, ms.map(func(c): return (c.position - CENTRE).round()), (mid - CENTRE).round(),
			_tut_to_spot(g), _tut_home.get(g, "-")]
		for c in plants:
			if group_of(c) != g and c.position.distance_to(mid) < 260.0:
				out += "\n       near: %s %s glow %.1f" % [group_of(c), (c.position - CENTRE).round(), c.glow]
	return out

## A loop the hand can trace round every plant of group `g`: only if it holds nothing else, fits on the lawn, and can
## start on open lawn (a finger starting on a plant would pick it up). With 2 to 4 kids it tries tighter loops too.
func _loop_round(g: String) -> Dictionary:
	var group := members(g)
	if group.is_empty():
		return {}
	var mid := Vector2.ZERO
	for c in group:
		mid += c.position / group.size()
	var spread := 0.0
	for c in group:
		spread = maxf(spread, mid.distance_to(c.position))
	var pads := [LOOP_PAD + 12.0] if Players.count == 1 else [LOOP_PAD + 12.0, 56.0, 46.0]
	for pad in pads:
		var r: float = spread + pad
		if r > 190.0 or mid.distance_to(CENTRE) + r > TABLE_R - 40.0:
			continue
		if plants.any(func(c): return group_of(c) != g and c.position.distance_to(mid) < r + (30.0 if Players.count == 1 else 20.0)):
			continue
		var start := -PI / 2.0
		var found := false
		for i in 48:   # start where a finger can draw (on the lawn, not on the robot or a plant)
			if _drawable(mid + Vector2.from_angle(start) * r):
				found = true
				break
			start += TAU / 48.0
		if not found and Players.count > 1:
			continue
		var pts: Array = []
		for i in 33:   # once round and a little past the start, so it reads as closed
			pts.append(mid + Vector2.from_angle(start + i * TAU / 30.0) * r)
		return {"path": pts}
	return {}

func _hints(delta: float) -> void:
	hint_time += delta
	if idle_time < HINT_AFTER or hint_time < HINT_EVERY or not grouping.is_empty() or win_in > 0.0:
		return
	hint_time = 0.0
	match level_no:
		1:
			for c in plants:   # the plants of one kind that has no loop yet
				if c.glow <= 0.0:
					for d in members(group_of(c)):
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

## The still scenery, drawn once per look (BeltLevel.scenery): the table, the lawn with its long grass and flowers,
## the hedge round the rim and the robot's clearing.
func _paint_scenery() -> void:
	var lawn: Color = LAWNS[look_index(LAWNS.size())]
	draw_table(lawn)
	_draw_lawn(lawn)


## What moves, every frame, over the scenery: the robot's loops, the kids' loops and lines being drawn, the kids'
## lights, the stones and signs (they wobble), the level dots and ripples.
func _draw() -> void:
	_draw_robot_loops()
	# The kids' loops, and lines being drawn: a soft crayon line with a lighter streak down its middle.
	for lp in loops:
		var a := 1.0 if lp["fade"] < 0.0 else clampf(lp["fade"], 0.0, 1.0)
		var pts: PackedVector2Array = lp["points"]
		if pts.size() < 2:
			continue
		if lp["fade"] < 0.0 and not lp.has("closed"):   # the loop closed up, made once (its points never change)
			var closed := pts.duplicate()
			closed.append(pts[0])
			lp["closed"] = closed
		_crayon_line(lp["closed"] if lp["fade"] < 0.0 else pts, lp["colour"], 0.85 * a)
	for s in strokes.values():
		if (s as PackedVector2Array).size() >= 2:
			_crayon_line(s, LOOP_COLOURS[loops.size() % LOOP_COLOURS.size()], 0.7)
	if level_no == 1 and not plant_seat.is_empty():
		# each kid's patch: lit once all its kinds are looped (each light one picture, Stamp)
		var lit := _lit if _lit.size() == Players.count else seat_lights()
		for i in Players.count:
			var on: bool = i < lit.size() and lit[i]
			stamp("groups light %s" % on, Vector2.ONE * Players.LIGHT_R * 1.9, _paint_light.bind(on),
				Players.light_pos(i, PART_LIGHT_R))
	if level_no == 2:
		for k in STONE_ANGLES:
			for side in stone_sides():
				_draw_stone(k, side)
	if level_no == 3:
		for way in SIGN_ANGLES:
			for side in (1 if Players.count == 1 else Players.count):
				_draw_sign(way, side)
	draw_level_dots(132.0 if Players.count == 1 else 452.0)   # (2 to 4 kids: by the rim, clear of their stones and signs)
	draw_ripples()


## A kid's light (as Players.draw_part_lights draws it), centred on (0, 0).
func _paint_light(on: bool) -> void:
	if on:
		cv.draw_circle(Vector2.ZERO, Players.LIGHT_R * 1.9, Color(Players.LIGHT_ON, 0.25))
	cv.draw_circle(Vector2.ZERO, Players.LIGHT_R, Players.LIGHT_ON if on else Players.LIGHT_OFF)
	cv.draw_arc(Vector2.ZERO, Players.LIGHT_R, 0.0, TAU, 32, Players.LIGHT_RIM, 3.0, true)


## A loop line drawn like crayon: a soft wide stroke, then a lighter, thinner streak inside it.
func _crayon_line(pts: PackedVector2Array, col: Color, a: float) -> void:
	cv.draw_polyline(pts, Color(col, a), 9.0, true)
	cv.draw_polyline(pts, Color(col.lightened(0.35), a * 0.55), 3.0, true)


## The meadow (crayon pass, world 11's leaf green): a pale lawn where the plants lie, longer grass with still
## wildflowers out by the edge, a soft bumpy hedge round the rim, and a pale clearing for the robot. Every shape is
## fixed (made once from a set seed), so nothing moves or flickers.
func _draw_lawn(lawn: Color) -> void:
	if _tufts.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		while _tufts.size() < 34:   # sparse, so finger loops stay easy to see
			_tufts.append([CENTRE + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(125.0, 400.0), rng.randf_range(-0.3, 0.3)])
	# Longer grass out by the hedge (outside where plants lie), with a bumpy inner edge like grass coloured in by hand.
	var long := lawn.lerp(LEAF, 0.22)
	cv.draw_arc(CENTRE, 478.0, 0, TAU, 128, long, 60.0)
	for i in 44:
		var a := i * TAU / 44.0
		cv.draw_circle(CENTRE + Vector2.from_angle(a) * 452.0, 16.0 + 4.0 * sin(i * 2.3), long)
	# Pale grass tufts in the field.
	var blade := lawn.darkened(0.08).lerp(LEAF, 0.3)
	for t in _tufts:
		var q: Vector2 = t[0]
		for k in 3:
			var d := Vector2.from_angle(-PI / 2.0 + float(t[1]) + (k - 1) * 0.45)
			cv.draw_line(q, q + d * (9.0 if k == 1 else 7.0), blade, 2.5)
	# Darker tufts in the long grass.
	var blade_long := long.darkened(0.14)
	for i in 30:
		var a := i * TAU / 30.0 + 0.07 * sin(i * 5.3)
		var q := CENTRE + Vector2.from_angle(a) * (446.0 + 14.0 * sin(i * 3.1))
		var up := (CENTRE - q).normalized()
		for k in [-1.0, 0.0, 1.0]:
			cv.draw_line(q, q + (up * (13.0 - absf(k) * 3.0)).rotated(k * 0.45), blade_long, 2.5)
	# Still wildflowers in little clusters, only out in the long grass.
	const PETALS := [Color("f2b7c6"), Color("fbf6ea"), Color("f7d46b"), Color("b39ddb")]
	for c in 12:
		var a := c * TAU / 12.0 + 0.13
		var base := CENTRE + Vector2.from_angle(a) * 456.0
		var col: Color = PETALS[c % PETALS.size()]
		for f in 3:
			var p := base + Vector2.from_angle(a + PI / 2.0) * (f - 1) * 15.0 + Vector2.from_angle(a) * (6.0 if f == 1 else -3.0)
			for k in 5:
				cv.draw_circle(p + Vector2.from_angle(k * TAU / 5.0 + c) * 4.0, 3.4, col)
			cv.draw_circle(p, 2.4, Color("eeb050") if col != Color("f7d46b") else Color("e8703f"))
	# The hedge: a soft green band with bumps on both edges, a darker shadow edge, and a few light leaf patches.
	var hedge := LEAF
	cv.draw_arc(CENTRE + Vector2(0, 4), 500.0, 0, TAU, 160, Color(0.3, 0.35, 0.2, 0.10), 30.0)
	cv.draw_arc(CENTRE, 500.0, 0, TAU, 160, hedge.darkened(0.12), 28.0)
	for i in 90:
		var a := i * TAU / 90.0
		cv.draw_circle(CENTRE + Vector2.from_angle(a) * 488.0, 13.0 + 2.5 * sin(i * 1.9), hedge.darkened(0.12))
	for i in 90:
		var a := (i + 0.5) * TAU / 90.0
		cv.draw_circle(CENTRE + Vector2.from_angle(a) * 492.0, 12.0 + 2.0 * sin(i * 2.7), hedge if i % 3 else hedge.lightened(0.08))
	for i in 30:
		var a := i * TAU / 30.0 + 0.04
		Items._ellipse(cv, CENTRE + Vector2.from_angle(a) * 490.0, 6.0, 3.0, hedge.lightened(0.22), a + i)
	cv.draw_arc(CENTRE, TABLE_R - 24.0, 0, TAU, 160, Color(Color("8cc084").darkened(0.15), 0.55), 4.0)   # world 11's leaf green, inside the rim
	# The robot's clearing: pale, with a few flat stepping stones, so the green-and-terracotta robot stands out.
	Items._ellipse(cv, CENTRE + Vector2(0, 5), 106.0, 106.0, Color(0.35, 0.3, 0.2, 0.06))
	cv.draw_circle(CENTRE, 104.0, Color("f3ede0"))
	for i in 9:
		var a := i * TAU / 9.0 + 0.2
		var p := CENTRE + Vector2.from_angle(a) * 86.0
		Items._ellipse(cv, p, 15.0, 9.0, Color("e6dccb"), a + PI / 2.0 + 0.3 * sin(i * 2.1))
	cv.draw_arc(CENTRE, 104.0, 0, TAU, 96, Color("dccfba"), 3.0)


## The robot's loops: soft crayon rings, a little uneven, with a pale fill. Drawn live, first, so they lie under
## everything else as when they were scenery: the robot draws new ones step by step during play, and drawing the whole
## scenery again for each step was a stutter on the table. Their points are worked out only when the loops change.
var _robot_rings: Array = []         # per robot loop: [ring points (closed), fill points, colour]
var _robot_rings_for: Variant = null # robot_loops.hash() the rings were made for
func _draw_robot_loops() -> void:
	var h := robot_loops.hash()
	if h != _robot_rings_for:
		_robot_rings_for = h
		_robot_rings.clear()
		for g in robot_loops.size():
			var lp: Dictionary = robot_loops[g]
			var pts := _soft_ring(lp["centre"], lp["radius"], g)
			_robot_rings.append([pts, pts.slice(0, pts.size() - 1), lp["colour"]])
	for ring in _robot_rings:
		var col: Color = ring[2]
		cv.draw_colored_polygon(ring[1], Color(col, 0.13))
		_crayon_line(ring[0], col, 0.85)


## A robot loop's ring, a little uneven, closed (its last point is its first).
func _soft_ring(c: Vector2, r: float, seed_no: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 49:
		var a := i * TAU / 48.0
		pts.append(c + Vector2.from_angle(a) * r * (1.0 + 0.035 * sin(a * 3.0 + seed_no * 1.7)))
	return pts


## A round stone with `k` dots: tap it and the robot makes that many loops.
func _draw_stone(k: int, side: int) -> void:
	var p := stone_pos(k, side)
	var w := sin(stone_wobble[k] * 24.0) * 0.25 * minf(stone_wobble[k], 1.0)
	stamp("groups stone %d %s" % [k, k == k_used], Vector2(STONE_SIZE, STONE_SIZE + 4.0),
		_paint_stone.bind(k, k == k_used), p, (facing(p) if Players.count == 1 else Players.facing(side)) + w)   # one picture (Stamp)


func _paint_stone(k: int, used: bool) -> void:
	cv.draw_circle(Vector2(0, 4), STONE_SIZE, Color(0, 0, 0, 0.08))
	cv.draw_circle(Vector2.ZERO, STONE_SIZE, Color("d9cdbd") if not used else Color("efe2cc"))
	cv.draw_circle(Vector2(-8, -8), 5.0, Color(1, 1, 1, 0.3))
	for j in k:
		cv.draw_arc(Vector2.from_angle(j * TAU / k - PI / 2.0) * (0.0 if k == 1 else 10.0), 5.0, 0, TAU, 12,
			Color("6b5a4e"), 3.0)


## Level 3's signs: colour (three paint dots) and shape (the outline of a plant).
func _draw_sign(way: String, side := 0) -> void:
	var p := sign_pos(way, side)
	var w := sin(sign_wobble[way] * 24.0) * 0.25 * minf(sign_wobble[way], 1.0)
	var k: String = "" if way == "colour" else (kinds[0].get_slice(":", 0) if not kinds.is_empty() else "daisy")
	stamp("groups sign %s %s %s %s" % [way, by == way, tried.has(way), k], Vector2(SIGN_SIZE, SIGN_SIZE + 4.0),
		_paint_sign.bind(way, by == way, tried.has(way), k), p,
		(facing(p) if Players.count == 1 else Players.facing(side)) + w)   # one picture (Stamp)


## A sign centred on (0, 0): `picked` when the robot sorts this way now, `done` once it has, `k` the plant it shows.
func _paint_sign(way: String, picked: bool, done: bool, k: String) -> void:
	cv.draw_circle(Vector2(0, 4), SIGN_SIZE, Color(0, 0, 0, 0.08))
	cv.draw_circle(Vector2.ZERO, SIGN_SIZE, Color("fbf3e6") if not picked else Color("fff6d6"))
	cv.draw_arc(Vector2.ZERO, SIGN_SIZE - 3.0, 0, TAU, 32, Color("6fa866") if done else Color("c9a27a"), 4.0)
	if way == "colour":
		for j in 3:
			cv.draw_circle(Vector2.from_angle(j * TAU / 3.0 - PI / 2.0) * 11.0, 8.0, Color(PAINTS[j]))
	else:
		Things.draw(cv, Things.plain(k, Color("b8a58c")), Vector2(0, 2), 20.0)
