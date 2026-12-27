extends "res://scripts/play_level.gd"
## Game 15: "Free play" as a SANDBOX (the user picked this design, via the outer-ring session, 23 Dec 2026; the
## basket version is backed up in the scratchpad, backup_before_rebuild). No levels, no goal, nothing to finish.
## Theme: the robot's playroom. Things from every game lie round the table (four sets each run, two kinds of each).
##
## Move things: put them anywhere. The robot watches, live: things that lie together AND look alike to it get a soft
##              loop round them (it groups by itself, like game 11, but all the time). Things that only lie together,
##              or only look alike, get no loop.
## Teach a reaction: drag a stone from round the robot (dance, nap, spin, or keep still) onto a thing. That thing
##              does it, and the robot guesses the rest: every other thing copies the reaction of the taught thing it
##              looks most like (nearest neighbour), one by one. Things that look like nothing taught stay as they are.
##              Teach a second thing of the same kind something else and watch the robot change its mind.
## All motion is slow and calm (the user: no jittery motion).

const SETS_PER_RUN := 4
const KINDS_PER_SET := 2
const COPIES := 2
const FIELD_IN := 215.0            # things lie (and are put down) between these distances from the centre
const FIELD_OUT := 420.0
const THING_SCALE := 0.62
const THING_GAP := 92.0
const LINK := 165.0                # two things this close lie "together"
const ALIKE := 0.45                # feature distance under which the robot thinks two things look alike
const SET_APART := 1.0             # added to the distance between things from different sets (games)
const SPREAD_MAX := 1.2            # a thing copies a taught reaction only if it looks at least this much alike
const REGROUP_EVERY := 0.4
const SPREAD_STEP := 0.35          # seconds between the robot's guesses, one thing after another
const STONE_R := 150.0
const STONE_SIZE := 27.0
const REACTIONS := ["dance", "nap", "spin", "still"]
const STONE_ANGLES := [-150.0, -110.0, -70.0, -30.0, 30.0, 70.0, 110.0, 150.0]   # each reaction twice, both sides
const REACTION_COLOURS := {"dance": Color("e27d8c"), "nap": Color("8fa8e0"), "spin": Color("eeb050"), "still": Color("a8a29a")}
const LOOP_COLOURS := [Color("e27d8c"), Color("6f8fc4"), Color("eeb050"), Color("8cc084")]
## The playroom floor: one of these each run.
const FLOORS := [Color("f1e9dc"), Color("e7eee6"), Color("ece6f2")]
const THEME := Color("eeb07a")     # world 15's peach (the start menu's bubble)
const RUG_R := 462.0               # the big round rug the things lie on; pale floorboards show between it and the rim
const BOARDS := Color("ead8bf")
## Toys put away by the wall, on the floorboards outside the rug (still, always in the same places):
## [angle in degrees, what, colour]. They sit beyond FIELD_OUT, where things never lie.
const TOYS := [[-62.0, "blocks", Color("9cc9e8")], [28.0, "ball", Color("e27d8c")], [118.0, "box", Color("8cc084")],
	[208.0, "blocks", Color("f7d46b")], [252.0, "ball", Color("b39ddb")], [-12.0, "box", Color("f2a649")]]

const TEXT := {
	"en": {"learned": "We showed the robot a few things, and it guessed the rest by itself!"},
	"ms": {"learned": "Kita tunjuk robot beberapa benda, dan ia teka yang lain sendiri!"},
	"zh": {"learned": "我们教了机器人几样东西，它自己猜出了其余的！"},
}


## A thing on the playroom floor, which may have a reaction (taught by a kid, or guessed by the robot).
class ThingCard extends Card:
	var reaction := ""
	var taught := false
	var next_reaction := ""        # the robot's guess, shown when `guess_in` runs out
	var guess_in := -1.0
	var phase := 0.0

	func _look() -> Variant:
		return super() + [reaction, taught]

	func _draw() -> void:
		super()
		if reaction == "":
			return
		# its reaction badge: one picture (Stamp), drawn every frame on the table even when the card doesn't redraw
		Stamp.draw(self, "free badge %s %s" % [reaction, taught], Vector2(20, 20), _paint_badge,
			Vector2(SIZE / 2.0 - 10.0, -SIZE / 2.0 + 10.0))

	func _paint_badge(ci: CanvasItem) -> void:
		var col: Color = REACTION_COLOURS[reaction]
		ci.draw_circle(Vector2.ZERO, 19.0, Color.WHITE)
		ci.draw_circle(Vector2.ZERO, 16.0, col if taught else col.lerp(Color.WHITE, 0.45))
		if not taught:   # the robot's guess: a dotted ring
			for k in 10:
				ci.draw_arc(Vector2.ZERO, 18.0, k * TAU / 10.0, k * TAU / 10.0 + TAU / 20.0, 3, col.darkened(0.2), 2.0)
		Icons.draw(ci, reaction, Vector2.ZERO, 10.0, Color.WHITE)


## A reaction stone being carried to a thing.
class StoneCard extends Card:
	var reaction := ""

	func _look() -> Variant:
		return [lift, reaction]

	func _draw() -> void:
		draw_circle(Vector2(0, 4 + 10 * lift), STONE_SIZE, Color(0, 0, 0, 0.1 + 0.08 * lift))
		Stamp.draw(self, "free stone %s" % reaction, Vector2.ONE * STONE_SIZE, Icons.stone.bind(reaction, false),
			Vector2.ZERO)   # one picture (Stamp)


## The little pictures for the reactions.
class Icons:
	## A reaction stone centred on (0, 0): its shadow (if `shadow`), the stone, a shine and its picture.
	static func stone(ci: CanvasItem, what: String, shadow: bool) -> void:
		if shadow:
			ci.draw_circle(Vector2(0, 4), STONE_SIZE, Color(0, 0, 0, 0.08))
		ci.draw_circle(Vector2.ZERO, STONE_SIZE, REACTION_COLOURS[what])
		ci.draw_circle(Vector2(-8, -9), 6.0, Color(1, 1, 1, 0.3))
		draw(ci, what, Vector2.ZERO, 14.0, Color.WHITE)


	## The little picture for each reaction: a music note, a "z", a turning arrow, a resting dot.
	static func draw(ci: CanvasItem, what: String, at: Vector2, r: float, col: Color) -> void:
		var w := maxf(2.0, r * 0.22)
		match what:
			"dance":
				Items._ellipse(ci, at + Vector2(-r * 0.25, r * 0.55), r * 0.38, r * 0.3, col, -0.4)
				ci.draw_line(at + Vector2(r * 0.1, r * 0.5), at + Vector2(r * 0.1, -r * 0.75), col, w)
				ci.draw_line(at + Vector2(r * 0.1, -r * 0.75), at + Vector2(r * 0.6, -r * 0.4), col, w)
			"nap":
				ci.draw_polyline(PackedVector2Array([at + Vector2(-r * 0.55, -r * 0.6), at + Vector2(r * 0.55, -r * 0.6),
					at + Vector2(-r * 0.55, r * 0.6), at + Vector2(r * 0.55, r * 0.6)]), col, w)
			"spin":
				ci.draw_arc(at, r * 0.65, -PI * 0.2, PI * 1.3, 16, col, w)
				var tip := at + Vector2.from_angle(-PI * 0.2) * r * 0.65
				ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-r * 0.1, -r * 0.45), tip + Vector2(r * 0.42, r * 0.12),
					tip + Vector2(-r * 0.4, r * 0.2)]), col)
			_:
				ci.draw_circle(at, r * 0.35, col)
				ci.draw_arc(at, r * 0.75, 0, TAU, 20, col, w * 0.8)


var things: Array[Card] = []
var stones: Array[Card] = []       # stones being carried
var sets: Array = []               # this run's sets
var floor_col: Color = FLOORS[0]
var loops_shown := {}              # the robot's loops: key -> {centre, radius, alpha, alive, colour}
var regroup_in := 0.0
var played := false                # anyone moved or taught anything (for the idle reset)
var stone_wobble: Array[float] = []


func _ready() -> void:
	super()
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())


func level_count() -> int:
	return 1


## A sandbox: no levels to climb, so no top stage.
func has_top() -> bool:
	return false


func _start_level(_n: int) -> void:
	stage = "play"
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	things.clear()
	stones.clear()
	loops_shown.clear()
	played = false
	stone_wobble.resize(STONE_ANGLES.size())
	stone_wobble.fill(0.0)
	floor_col = FLOORS.pick_random()
	var all: Array = Things.SETS.keys()
	all.shuffle()
	sets = all.slice(0, SETS_PER_RUN)
	var picked := []
	for s in sets:
		var ks: Array = Things.SETS[s].duplicate()
		ks.shuffle()
		picked.append_array(ks.slice(0, KINDS_PER_SET))
	picked.shuffle()
	# 1 player: everything round the whole floor. 2 to 4: each kid gets their own kinds (both copies of each, so a
	# loop can happen right in front of them), scattered in their own slice (docs/PLAYERS-PLAN.md).
	var kinds := []
	var spots := []
	var share := Players.share(picked.size())
	var at := 0
	for seat in Players.count:
		var mine := []
		for k in picked.slice(at, at + share[seat]):
			for c in COPIES:
				mine.append(k)
		at += share[seat]
		mine.shuffle()
		kinds.append_array(mine)
		spots.append_array(scatter(mine.size(), seat if Players.count > 1 else -1, mine if Players.count > 1 else []))
	for i in kinds.size():
		var c := ThingCard.new()
		c.item = Things.make(kinds[i])   # made once: a little tint of its own, never re-rolled
		c.position = spots[i]
		c.target_pos = spots[i]
		c.snap_rotation(facing(spots[i]))
		c.state = "thing"
		c.scale = Vector2.ONE * 0.1
		c.target_scale = THING_SCALE
		c.phase = randf() * TAU
		add_child(c)
		things.append(c)
	regroup_in = 0.0


## `n` places round the playroom floor, apart from each other: anywhere, or (seat >= 0) inside that kid's slice,
## clear of its edges. Given the kinds that will lie there (in order), twins start apart if there is room, so the
## robot's loop appears when a kid puts them together, not before.
func scatter(n: int, seat := -1, kinds := []) -> Array:
	var out := []
	var guard := 0
	while out.size() < n and guard < 8000:
		guard += 1
		var a := randf() * TAU
		if seat >= 0:
			a = Players.seats[seat] + randf_range(-PI, PI) / Players.count
		var q := CENTRE + Vector2.from_angle(a) * sqrt(randf_range(FIELD_IN * FIELD_IN, FIELD_OUT * FIELD_OUT))
		if seat >= 0 and not in_slice(q, seat, THING_GAP * 0.5):
			continue
		if not kinds.is_empty() and guard < 6000 and range(out.size()).any(
				func(j): return kinds[j] == kinds[out.size()] and out[j].distance_to(q) < LINK + 10.0):
			continue
		if out.all(func(o): return o.distance_to(q) >= THING_GAP):
			out.append(q)
	while out.size() < n:   # (never needed in practice) a row across the middle of the field
		var at := Players.seats[seat] if seat >= 0 else 0.0
		var spread := 0.9 * TAU / maxi(Players.count, 1) if seat >= 0 else TAU
		out.append(CENTRE + Vector2.from_angle(at + (out.size() + 0.5 - n / 2.0) * spread / n) * (FIELD_IN + FIELD_OUT) / 2.0)
	return out


## Is p inside kid `seat`'s slice, at least `pad` from its edges? (Always, with 1 player.)
static func in_slice(p: Vector2, seat: int, pad: float) -> bool:
	if Players.count == 1:
		return true
	var off := absf(angle_difference(Players.seats[seat], (p - CENTRE).angle()))
	return off < PI / Players.count and p.distance_to(CENTRE) * sin(PI / Players.count - off) >= pad


func stone_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(STONE_ANGLES[i])) * STONE_R


func stone_reaction(i: int) -> String:
	return REACTIONS[i % REACTIONS.size()]


func stone_at(p: Vector2) -> int:
	for i in STONE_ANGLES.size():
		if p.distance_to(stone_pos(i)) <= STONE_SIZE + 10.0:
			return i
	return -1


func basket_at(_p: Vector2) -> int:
	return -1


func _flick_target(_p: Vector2, _vel: Vector2) -> int:
	return -1


## How unalike two things look to the robot: their features (colour, size, the set's clues), and further apart if
## they come from different games.
static func unlike(a: Dictionary, b: Dictionary) -> float:
	var fa := Things.features(a)
	var fb := Things.features(b)
	var s := 0.0
	for i in mini(fa.size(), fb.size()):
		s += (fa[i] - fb[i]) * (fa[i] - fb[i])
	var d := sqrt(s)
	if Things.KINDS[a["kind"]]["set"] != Things.KINDS[b["kind"]]["set"]:
		d += SET_APART
	return d


func thing_at(p: Vector2, except: Card = null) -> Card:
	var best: Card = null
	var best_d := Card.SIZE * THING_SCALE * 0.75
	for c in things:
		if c != except and c.position.distance_to(p) < best_d:
			best_d = c.position.distance_to(p)
			best = c
	return best


# ---------------------------------------------------------------- touches

func _touch_down(index: int, p: Vector2) -> void:
	var i := stone_at(p)
	if i >= 0 and stage == "play":
		var s := StoneCard.new()   # a stone to carry: the one round the robot stays for the next player
		s.reaction = stone_reaction(i)
		s.item = {"kind": ""}
		s.position = p   # right under the finger, so it is always the one picked up
		s.target_pos = p
		s.snap_rotation(facing(p))
		s.state = "stone"
		s.target_scale = 1.0
		add_child(s)
		stones.append(s)
		stone_wobble[i] = 0.3
	super(index, p)


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in stones:
		if not c.tweened:
			out.append(c)
	for c in things:
		if not c.tweened:
			out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _drop(c: Card, _b: int) -> void:
	played = true
	if c is StoneCard:
		stones.erase(c)
		var t := thing_at(c.target_pos)
		if t != null:
			teach(t, c.reaction)
		else:
			Sfx.play("back", 0.9)
		var tw := create_tween()
		c.tweened = true
		tw.tween_property(c, "scale", Vector2.ONE * 0.05, 0.2)
		tw.tween_callback(c.queue_free)
		return
	c.state = "thing"
	var d := c.target_pos - CENTRE
	c.target_pos = CENTRE + d.normalized() * clampf(d.length(), FIELD_IN - 15.0, FIELD_OUT + 20.0)
	c.target_rot = facing(c.target_pos)
	c.target_scale = THING_SCALE
	regroup_in = minf(regroup_in, 0.15)


# ---------------------------------------------------------------- teaching reactions

## A kid gives `t` a reaction. The robot then guesses for every thing nobody taught: the reaction of the taught
## thing it looks most like, if that one looks alike enough (else no reaction).
func teach(t: ThingCard, what: String) -> void:
	t.reaction = what
	t.taught = true
	goal_reached()
	t.next_reaction = ""
	t.guess_in = -1.0
	t.squish(1.2)
	Sfx.play("happy", 1.0)
	robot.set_mood("think", 0.8)
	robot.look_at_pos = t.position
	var taught: Array = things.filter(func(c): return c.taught)
	var changes := []
	for c in things:
		if c.taught:
			continue
		var best := ""
		var best_d := SPREAD_MAX
		for e in taught:
			var d := unlike(c.item, e.item)
			if d < best_d:
				best_d = d
				best = e.reaction
		if best != c.reaction or c.guess_in >= 0.0:
			changes.append([best_d, c, best])
	changes.sort_custom(func(a, b): return a[0] < b[0])   # the most alike first
	for i in changes.size():
		var c: ThingCard = changes[i][1]
		c.next_reaction = changes[i][2]
		c.guess_in = 0.6 + i * SPREAD_STEP


## The robot's guess for `c` (what teach() worked out), for checks.
func guess_for(c: ThingCard) -> String:
	return c.next_reaction if c.guess_in >= 0.0 else c.reaction


# ---------------------------------------------------------------- the robot's live loops

## Groups of things that lie together and look alike: connected pieces of "near and alike" (each at least two).
func live_groups() -> Array:
	var free: Array = things.filter(func(c): return not c.lifted and not c.tweened)
	var seen := {}
	var out := []
	for c in free:
		if seen.has(c):
			continue
		var group := [c]
		seen[c] = true
		var k := 0
		while k < group.size():
			var a: Card = group[k]
			k += 1
			for b in free:
				if not seen.has(b) and a.target_pos.distance_to(b.target_pos) <= LINK and unlike(a.item, b.item) < ALIKE:
					seen[b] = true
					group.append(b)
		if group.size() >= 2:
			out.append(group)
	return out


func _regroup() -> void:
	for key in loops_shown:
		loops_shown[key]["alive"] = false
	for g in live_groups():
		var ids := []
		var mid := Vector2.ZERO
		for c in g:
			ids.append(c.get_instance_id())
			mid += c.target_pos / g.size()
		ids.sort()
		var key := str(ids)
		var r := 0.0
		for c in g:
			r = maxf(r, c.target_pos.distance_to(mid))
		r += Card.SIZE * THING_SCALE * 0.5 + 22.0
		var set_name: String = Things.KINDS[g[0].item["kind"]]["set"]
		if not loops_shown.has(key):
			loops_shown[key] = {"centre": mid, "radius": r * 0.85, "alpha": 0.0,
				"colour": LOOP_COLOURS[maxi(0, sets.find(set_name)) % LOOP_COLOURS.size()]}
			if played:
				Sfx.play("pop", 0.7)
				robot.look_at_pos = mid
		loops_shown[key]["alive"] = true
		loops_shown[key]["to_centre"] = mid
		loops_shown[key]["to_radius"] = r


func _play_progress() -> bool:
	return played


## The sandbox has one level, so the tutorial hand helps until the kids have taught a reaction once: it carries the
## nearest stone onto the nearest thing.
func _tutorial_on() -> bool:
	return super() and stage == "play" and not things.any(func(c): return c.taught)


func _tutorial_move() -> Dictionary:
	if not stones.is_empty():
		return {}
	var best := {}
	var best_d := INF
	for i in STONE_ANGLES.size():
		for c in things:
			if c.lifted or c.tweened:
				continue
			var d := stone_pos(i).distance_to(c.position)
			if d < best_d:
				best_d = d
				best = {"from": stone_pos(i), "to": c.position, "carry": _tut_stone.bind(i)}
	return best


## A faded stone for the tutorial hand to carry (the same as the one a finger takes from stone `i`).
func _tut_stone(i: int) -> Card:
	var s := StoneCard.new()
	s.reaction = stone_reaction(i)
	s.item = {"kind": ""}
	s.state = "stone"
	s.snap_rotation(facing(stone_pos(i)))
	return s


func _play_step(delta: float) -> void:
	for i in stone_wobble.size():
		stone_wobble[i] = maxf(0.0, stone_wobble[i] - delta)
	regroup_in -= delta
	if regroup_in <= 0.0:
		regroup_in = REGROUP_EVERY
		_regroup()
	var k := 1.0 - exp(-5.0 * delta)
	for key in loops_shown.keys():
		var lp: Dictionary = loops_shown[key]
		if lp["alive"]:
			lp["centre"] = (lp["centre"] as Vector2).lerp(lp["to_centre"], k)
			lp["radius"] = lerpf(lp["radius"], lp["to_radius"], k)
		lp["alpha"] = move_toward(lp["alpha"], 1.0 if lp["alive"] else 0.0, delta * 2.5)
		if not lp["alive"] and lp["alpha"] <= 0.0:
			loops_shown.erase(key)
	# The robot's guesses appear one by one; and every thing does its reaction, slowly.
	for c in things:
		var t := c as ThingCard
		if t.guess_in >= 0.0:
			t.guess_in -= delta
			if t.guess_in < 0.0:
				t.reaction = t.next_reaction
				t.squish(0.8)
				Sfx.play("pop", 1.2)
				robot.look_at_pos = t.position
		if t.lifted or t.tweened:
			continue
		var base := facing(t.target_pos)
		var s := THING_SCALE
		match t.reaction:
			"dance":
				base += 0.18 * sin(time * TAU * 0.6 + t.phase)
			"spin":
				base += fmod(time * TAU / 5.0 + t.phase, TAU)
			"nap":
				base += 0.15
				s *= 1.0 + 0.03 * sin(time * 1.5 + t.phase)
		t.target_rot = base
		t.target_scale = s


# ---------------------------------------------------------------- drawing

## The still scenery, drawn once per look (BeltLevel.scenery): the table, the floorboards and toys, the rug and the
## robot's cushion.
func _paint_scenery() -> void:
	draw_table(floor_col)
	_draw_rug()


## The scenery also follows the run's floor colour (picked again each time the sandbox starts over).
func _scenery_key() -> Array:
	return super() + [floor_col]


## What moves, every frame, over the scenery: the robot's loops, the reaction stones (they wobble) and ripples.
func _draw() -> void:
	for key in loops_shown:
		var lp: Dictionary = loops_shown[key]
		if lp["alpha"] > 0.0:
			_draw_soft_loop(lp["centre"], lp["radius"], Color(lp["colour"], 0.8 * float(lp["alpha"])), key.hash())
	for i in STONE_ANGLES.size():   # each stone one picture a frame (Stamp), wobbling as a whole
		var p := stone_pos(i)
		var what := stone_reaction(i)
		var w := sin(stone_wobble[i] * 24.0) * 0.2 * minf(stone_wobble[i], 1.0)
		Stamp.draw(cv, "free stone shadow %s" % what, Vector2(STONE_SIZE, STONE_SIZE + 4.0),
			Icons.stone.bind(what, true), p, facing(p) + w)
	draw_ripples()


## The playroom (crayon pass, 24 Dec 2026): pale floorboards round the edge with a few toys put away, a big round rug
## in the run's floor colour with soft stitched bands, and a cool pale cushion under the robot so orange Telly stands
## out. All still and fixed, so it is part of the baked scenery; the field stays plain enough that things read clearly.
func _draw_rug() -> void:
	# Floorboards between the rug and the rim: plank seams that point at the centre, and the odd short joint.
	cv.draw_arc(CENTRE, (RUG_R + TABLE_R - 20.0) / 2.0, 0, TAU, 160, BOARDS, TABLE_R - 20.0 - RUG_R + 2.0)
	for k in 40:
		var a := k * TAU / 40.0
		cv.draw_line(CENTRE + Vector2.from_angle(a) * (RUG_R + 2.0), CENTRE + Vector2.from_angle(a) * (TABLE_R - 20.0), BOARDS.darkened(0.07), 2.0)
		var rj := RUG_R + 18.0 + 22.0 * absf(sin(k * 2.7))
		cv.draw_arc(CENTRE, rj, a, a + TAU / 40.0, 4, BOARDS.darkened(0.06), 2.0)
	for t in TOYS:
		_draw_toy(CENTRE + Vector2.from_angle(deg_to_rad(t[0])) * 493.0, deg_to_rad(t[0]), t[1], t[2])
	cv.draw_arc(CENTRE, TABLE_R - 24.0, 0, TAU, 160, Color(THEME, 0.55), 4.0)   # world 15's peach, inside the rim
	# The rug: a soft shadow, a darker border band with peach stitching on both sides, then faint inner bands.
	cv.draw_circle(CENTRE + Vector2(0, 5), RUG_R, Color(0.35, 0.3, 0.2, 0.06))
	cv.draw_circle(CENTRE, RUG_R, floor_col)
	cv.draw_arc(CENTRE, RUG_R - 16.0, 0, TAU, 160, floor_col.darkened(0.06), 26.0)
	_stitches(RUG_R - 4.0, 72, Color(THEME, 0.5))
	_stitches(RUG_R - 28.0, 68, Color(THEME, 0.5))
	cv.draw_arc(CENTRE, 318.0, 0, TAU, 160, floor_col.darkened(0.035), 16.0)
	# The robot's cushion: cool and pale, with a stitched edge.
	cv.draw_circle(CENTRE + Vector2(0, 5), STONE_R + 48.0, Color(0.35, 0.3, 0.2, 0.06))
	cv.draw_circle(CENTRE, STONE_R + 48.0, Color("e2eaee"))
	cv.draw_arc(CENTRE, STONE_R + 48.0, 0, TAU, 96, Color("c9d6dd"), 5.0)
	_stitches(STONE_R + 36.0, 40, Color("aebfc9"))


## Short dashes round the centre, like stitching on a rug.
func _stitches(r: float, n: int, col: Color) -> void:
	for k in n:
		var a := k * TAU / n
		cv.draw_arc(CENTRE, r, a, a + TAU / n * 0.5, 4, col, 2.5)


## A toy put away by the wall, upright for whoever sits nearest: stacked blocks, a ball or a lidded toy box.
## Pale (mixed with the boards) so it never looks like a thing to play with.
func _draw_toy(p: Vector2, a: float, what: String, col: Color) -> void:
	var c := col.lerp(BOARDS, 0.35)
	var line := c.darkened(0.18)
	cv.draw_set_transform(p, a + PI / 2.0, Vector2.ONE * 1.35)
	match what:
		"blocks":
			for b in [[Vector2(-11, 4), 0.0, c], [Vector2(11, 4), 0.1, c.lerp(Color("f7d46b").lerp(BOARDS, 0.35), 0.6)],
					[Vector2(0, -14), -0.12, c.lerp(Color("e27d8c").lerp(BOARDS, 0.35), 0.6)]]:
				var at: Vector2 = b[0]
				var pts := PackedVector2Array()
				for q in [Vector2(-9, -9), Vector2(9, -9), Vector2(9, 9), Vector2(-9, 9)]:
					pts.append(at + q.rotated(b[1]))
				Things._soft_poly(cv, pts, 3.0, b[2])
				cv.draw_circle(at, 3.0, Color(1, 1, 1, 0.35))
		"ball":
			cv.draw_circle(Vector2(0, 3), 14.0, Color(0.35, 0.3, 0.2, 0.08))
			cv.draw_circle(Vector2.ZERO, 14.0, c)
			cv.draw_arc(Vector2.ZERO, 14.0, 0.4, 2.7, 12, Color(1, 1, 1, 0.45), 4.0)
			cv.draw_arc(Vector2.ZERO, 14.0, -2.4, -0.7, 12, line, 3.0)
		"box":
			Things._soft_poly(cv, PackedVector2Array([Vector2(-22, -10), Vector2(22, -10), Vector2(20, 13), Vector2(-20, 13)]), 4.0, c)
			Things._soft_poly(cv, PackedVector2Array([Vector2(-24, -16), Vector2(24, -16), Vector2(24, -8), Vector2(-24, -8)]), 3.0, c.darkened(0.08))
			cv.draw_line(Vector2(-14, 1), Vector2(14, 1), line, 2.0)   # a plank line on the box
			cv.draw_circle(Vector2(0, -12), 3.0, Color(1, 1, 1, 0.55))   # the lid's knob
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


var _loop_shapes := {}   # seed_no % 7 -> the loop's wobbly ring at radius 1 round (0, 0), made once


func _draw_soft_loop(c: Vector2, r: float, col: Color, seed_no: int) -> void:
	var sn := seed_no % 7
	if not _loop_shapes.has(sn):
		var unit := PackedVector2Array()
		for i in 49:
			var a := i * TAU / 48.0
			unit.append(Vector2.from_angle(a) * (1.0 + 0.035 * sin(a * 3.0 + sn * 1.3)))
		_loop_shapes[sn] = unit
	# moved and sized in one go (the line's width stays 7)
	cv.draw_polyline(Transform2D(0.0, Vector2(r, r), 0.0, c) * (_loop_shapes[sn] as PackedVector2Array), col, 7.0, true)
