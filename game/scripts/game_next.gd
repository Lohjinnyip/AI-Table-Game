extends "res://scripts/play_level.gd"
## Game 6: "What comes next?" (prediction: AI guesses what comes next from what it has seen).
## Theme: a toy train going slowly round the table, carrying shapes (the shapes set in `things.gd`). Shape cards
## wait on a ring inside the track.
##
## Level 1, you guess: the wagons show a pattern (star, moon, star, moon, ...). The next empty wagon glows
##          with a "?": kids drop the shape that comes next. Three fills per pattern, three patterns.
## Level 2, the robot guesses: the wagons start empty and kids load them any way they like. Before each wagon, the
##          robot shows its guess in a bubble (it counts what came after what so far, NextLearner). When it guesses
##          right, the wagon gets a star. Repeat a pattern and it gets better; mix things up and it can't.
## Level 3, the robot continues: as kids load the train, the robot's guesses for every empty wagon show faintly.
##          After 3 wagons, tap the engine and the robot finishes the train itself, like autocomplete.
##
## Every run is different (the user, 23 Dec 2026: "make each level randomize ... and increase their difficulty by
## level"): each level picks its shapes from all 12 in Things.SETS["shapes"], and no two shapes in one deal have
## look-alike colours. It gets harder level by level:
##   level 1: patterns of 2 shapes (AB, AAB, ABB), from a deal of 4;
##   level 2: kids make their own pattern from 4 shapes and the robot learns to guess it (with 4 to pick from, it
##            only guesses right when the kids keep a real pattern);
##   level 3: 4 shapes to make longer patterns from (ABCB, AABC, ...), then the robot finishes the train;
##   top stage (stage 4, again and again): 5 shapes, and the robot needs 5 wagons before it can finish, so the kids
##            build a longer pattern for it to learn.
## `fixed = true` plays the hand-made version (PATTERNS, the level 1 deal, KINDS_2, KINDS_3) for the checks.
##
## Stays put: a shape let go on open table (not on the glowing wagon, not back on the ring or a home spot) stays where
## it was let go, still for anyone, so kids can pass shapes through the middle; its home gets a fresh one at once.
##
## 1 to 4 players (docs/PLAYERS-PLAN.md): with 1 player, the shapes wait on the slowly turning ring, as always. With
## 2 to 4, the ring stops and each kid gets their own still set of every shape dealt, in the slice in front of them
## and upright for them (MULTI_ROWS), so nobody reaches across for a shape. The train is shared: it goes round past
## everyone, and whoever it is near fills the glowing wagon.

const NextLearner := preload("res://scripts/next_learner.gd")

const TRACK_R := 405.0
const CHOICE_R := 238.0
const WAGONS := 10
const SPACING := TAU / 12.0
const TRAIN_SPEED := 0.05      # radians per second, the train
const RING_SPEED := -0.035     # the shape ring turns the other way, so every side gets every shape
const DROP_R := 95.0           # a card let go this close to the glowing wagon goes in
const PATTERNS := [["star", "moon"], ["star", "star", "heart"], ["circle", "moon", "heart"]]
const SHOWN := 5               # level 1: wagons already filled
const FILLS := 3               # level 1: wagons kids fill per pattern
const KINDS_2 := ["star", "moon", "heart"]
const KINDS_3 := ["circle", "square", "triangle"]
const AUTOFILL_AFTER := 3
const AUTOFILL_AFTER_TOP := 5
const DEAL_1 := ["star", "moon", "heart", "circle"]   # fixed: the level 1 deal
const RHYTHMS_1 := [[0, 1], [0, 0, 1], [0, 1, 1]]     # level 1 patterns, as places in a pair of shapes
const KINDS_RANDOM := {1: 4, 2: 4, 3: 4}               # how many shapes each level deals
const KINDS_TOP := 5                                   # the top stage deals one more
const LOOK_ALIKE := 0.25                               # colours closer than this never share a deal
const WAGON_COLS := [Color("e27d8c"), Color("9cc9e8"), Color("f7d46b"), Color("9ccb69")]
## Stays put (the user, 24 Dec 2026: small kids can't reach across the table, so they relay things through the
## middle): a shape let go on open table stays there for anyone to carry on; its home gets a fresh one at once.
const RESTING_MAX := 6         # at most this many lie about; the oldest goes home
const REST_IN := 125.0         # resting shapes keep off the robot (it takes pokes)...
const REST_OUT := 310.0        # ...and inside the track, so one is never taken for a drop on a wagon (DROP_R)
const RING_BAND := 55.0        # 1 player: let go this close to the ring, a shape goes back to the ring
const HOME_NEAR := 60.0        # 2 to 4 players: let go this close to a home spot, a shape goes home
## 2 to 4 players: each kid's set of shapes in two rows in their slice, [distance from the centre, gap between cards
## along the row]; the outer row gets the extra card when the count is odd. Cards a little smaller there.
const MULTI_ROWS := [[302.0, 110.0], [196.0, 106.0]]
const MULTI_SCALE := 0.8

const TEXT := {
	"en": {"learned": "The robot guesses what comes next from what it has seen."},
	"ms": {"learned": "Robot meneka apa yang datang seterusnya daripada apa yang dilihatnya."},
	"zh": {"learned": "机器人根据它看到的东西，猜接下来是什么。"},
}

var memory := NextLearner.new()
var fixed := false              # true: the hand-made patterns and deals (for the checks)
var patterns: Array = []        # level 1: the patterns this run
var deal: Array = []            # the shapes on the ring this level
var cards: Array[Card] = []
var wagons: Array = []          # per wagon: an item Dictionary, or {} when empty
var next_i := 0                 # the wagon to fill next
var pattern_i := 0
var filled := 0                 # level 1: fills this pattern
var guess := ""                 # level 2: the robot's guess for the next wagon
var stars: Array[int] = []      # level 2: wagons the robot guessed right
var autofill := false           # level 3: the robot is finishing the train
var autofill_at := 0.0
var autofill_from := WAGONS     # level 3: the first wagon the robot filled (WAGONS: the kids filled them all)
var train_angle := 0.0
var ring_angle := 0.0
var wiggle := 0.0               # the glowing wagon shakes when the wrong shape is dropped
var pause := 0.0                # level 1: a short toot between patterns
## 2 to 4 players: each card's still home [position, rotation, seat], by its slot (belt_angle); empty with 1 player.
var homes: Array = []
var resting: Array[Card] = []   # shapes let go on open table: they stay, for anyone to carry on (RESTING_MAX)


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	memory.clear()
	stars.clear()
	autofill = false
	autofill_from = WAGONS
	pattern_i = 0
	guess = ""
	_plan(n)
	if n == 1:
		_load_pattern()
	else:
		_empty_train()
	_deal(deal)
	if n == 2:
		guess = memory.predict(history())


## Picks this level's shapes (and in level 1 its patterns): the hand-made ones when `fixed`, otherwise new ones.
func _plan(n: int) -> void:
	if fixed:
		patterns = PATTERNS.duplicate(true)
		deal = (DEAL_1 if n == 1 else KINDS_2 if n == 2 else KINDS_3).duplicate()
		return
	deal = pick_shapes(KINDS_TOP if top else KINDS_RANDOM[clampi(n, 1, 3)])
	patterns.clear()
	if n == 1:
		# three patterns of 2 shapes each, from the 4 dealt; each pattern a different pair and a different rhythm
		var pairs := [[0, 1], [2, 3], [0, 2], [1, 3], [0, 3], [1, 2]]
		pairs.shuffle()
		var rhythms := RHYTHMS_1.duplicate()
		rhythms.shuffle()
		rhythms.sort_custom(func(a, b): return a.size() < b.size())   # the short AB rhythm first: easiest first
		for i in 3:
			var pair: Array = pairs[i]
			var pat := []
			for slot in rhythms[i]:
				pat.append(deal[pair[slot]])
			patterns.append(pat)


## `count` different shapes at random, no two with look-alike colours.
static func pick_shapes(count: int) -> Array:
	for attempt in 50:
		var pool: Array = Things.kinds("shapes")
		pool.shuffle()
		var out := []
		for k in pool:
			if out.all(func(o): return _colour_gap(o, k) >= LOOK_ALIKE):
				out.append(k)
				if out.size() == count:
					return out
	return Things.kinds("shapes").slice(0, count)


static func _colour_gap(a: String, b: String) -> float:
	var ca: Color = Things.KINDS[a]["colour"]
	var cb: Color = Things.KINDS[b]["colour"]
	return Vector3(ca.r - cb.r, ca.g - cb.g, ca.b - cb.b).length()


## Level 3: wagons the kids load before the robot can finish the train.
func autofill_after() -> int:
	return AUTOFILL_AFTER_TOP if top else AUTOFILL_AFTER


func _empty_train() -> void:
	wagons.clear()
	for i in WAGONS:
		wagons.append({})
	next_i = 0


func _load_pattern() -> void:
	_empty_train()
	var pat: Array = patterns[pattern_i]
	for i in SHOWN:
		wagons[i] = Items.make(pat[i % pat.size()])
	next_i = SHOWN
	filled = 0


## Two cards of each kind on the ring (1 player), or a set of every kind for each kid in their own slice (2 to 4).
func _deal(kinds: Array) -> void:
	for c in cards + resting:
		c.queue_free()
	cards.clear()
	resting.clear()
	for t in touches.values():
		t["card"] = null
	homes.clear()
	if Players.count > 1:
		for s in Players.count:
			var spots := seat_spots(kinds.size(), s)
			for k in kinds.size():
				var c := _new_card(Items.make(kinds[k]), spots[k])
				c.belt_angle = homes.size()
				homes.append([spots[k], Players.facing(s), s])
				c.rotation = Players.facing(s)
				c.scale = Vector2.ONE * 0.1
				c.target_scale = MULTI_SCALE
				cards.append(c)
		return
	var slots := kinds.size() * 2
	for j in slots:
		var c := _new_card(Items.make(kinds[j % kinds.size()]), choice_pos(j, slots))
		c.belt_angle = j
		c.scale = Vector2.ONE * 0.1
		c.target_scale = 1.0
		cards.append(c)


func history() -> Array:
	var h := []
	for i in next_i:
		h.append(wagons[i]["kind"])
	return h


# ---------------------------------------------------------------- places

func wagon_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(train_angle - (i + 1) * SPACING) * TRACK_R


func engine_pos() -> Vector2:
	return CENTRE + Vector2.from_angle(train_angle) * TRACK_R


func choice_pos(j: int, slots: int) -> Vector2:
	return CENTRE + Vector2.from_angle(ring_angle + j * TAU / slots) * CHOICE_R


## 2 to 4 players: n places for seat s's shapes, in two rows across the middle of their slice.
func seat_spots(n: int, s: int) -> Array:
	var out := []
	var outer := (n + 1) / 2
	for row in 2:
		var count := outer if row == 0 else n - outer
		var r: float = MULTI_ROWS[row][0]
		var step: float = MULTI_ROWS[row][1] / r
		for k in count:
			out.append(CENTRE + Vector2.from_angle(Players.seats[s] + (k - (count - 1) / 2.0) * step) * r)
	return out


## Where a card waits: its place on the turning ring (1 player) or its still home in its kid's slice.
func home_pos(c: Card) -> Vector2:
	if homes.is_empty():
		return choice_pos(int(c.belt_angle), cards.size())
	return homes[int(c.belt_angle)][0]


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage == "play" and not autofill and pause <= 0.0 and next_i < WAGONS:
		for c in cards:
			if c.state == "belt" and not c.tweened:
				out.append(c)
		for c in resting:
			if not c.tweened:
				out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


## A shape let go: on the glowing wagon it fills it (level 1: only the right one); back on its home (the ring, or a
## home spot) it goes home; anywhere else on the table it stays put for anyone to pick up and carry on.
func _drop(c: Card, _b: int) -> void:
	var from_home := c in cards
	resting.erase(c)
	c.state = "belt" if from_home else "rest"
	var p := c.target_pos
	if stage == "play" and next_i < WAGONS and p.distance_to(wagon_pos(next_i)) <= DROP_R:
		var kind: String = c.item["kind"]
		if level_no == 1 and kind != patterns[pattern_i][next_i % (patterns[pattern_i] as Array).size()]:
			wiggle = 0.5
			c.wobble = 0.4
			robot.set_mood("think", 0.6)
			if not from_home:
				_rest(c)   # a wrong shape from the table goes back to lying about, off the track
			return
		_fill(kind)
		if from_home:
			c.position = home_pos(c)   # a fresh card pops up where this one came from
			c.scale = Vector2.ONE * 0.1
		else:
			_go_home(c)
		return
	if _near_home(p):
		if not from_home:
			_go_home(c)
		return   # a home card just goes back to its place
	if stage != "play":
		if not from_home:
			_rest(c)
		return
	if from_home:
		# It leaves its home for the open table: its home gets a fresh one, so every kid always has every shape.
		var i := cards.find(c)
		var f := _new_card(Items.make(c.item["kind"]), home_pos(c))
		f.belt_angle = c.belt_angle
		f.scale = Vector2.ONE * 0.1
		f.target_scale = 1.0 if homes.is_empty() else MULTI_SCALE
		if not homes.is_empty():
			f.rotation = homes[int(c.belt_angle)][1]
			f.target_rot = f.rotation
		cards[i] = f
	_rest(c)


## Is `p` on a home: the ring (1 player) or any home spot (2 to 4)?
func _near_home(p: Vector2) -> bool:
	if homes.is_empty():
		return absf(p.distance_to(CENTRE) - CHOICE_R) <= RING_BAND
	for h in homes:
		if p.distance_to(h[0]) <= HOME_NEAR:
			return true
	return false


## A shape stays where it was let go (kept off the robot and inside the track), the newest RESTING_MAX of them.
func _rest(c: Card) -> void:
	var off := c.target_pos - CENTRE
	var dir := off.normalized() if off.length() > 1.0 else Vector2.DOWN
	c.target_pos = CENTRE + dir * clampf(off.length(), REST_IN, REST_OUT)
	c.target_rot = facing(c.target_pos)
	c.target_scale = 1.0 if homes.is_empty() else MULTI_SCALE
	c.state = "rest"
	resting.append(c)
	while resting.size() > RESTING_MAX:
		_go_home(resting.pop_front())


## A resting shape goes home: it flies to the nearest home of its kind (which already has one) and fades into it.
func _go_home(c: Card) -> void:
	resting.erase(c)
	var to := c.position
	var best := INF
	for h in cards:
		if h.item["kind"] == c.item["kind"] and h.position.distance_to(c.position) < best:
			best = h.position.distance_to(c.position)
			to = home_pos(h)
	c.tweened = true
	c.state = "flying"
	var tw := create_tween().set_parallel()
	tw.tween_property(c, "position", to, 0.3).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(c, "scale", Vector2.ONE * 0.1, 0.3)
	tw.chain().tween_callback(c.queue_free)


func _fill(kind: String) -> void:
	wagons[next_i] = Items.make(kind)
	Sfx.play("drop")
	if not autofill:
		goal_reached()   # the tutorial hand waits again
	match level_no:
		1:
			filled += 1
			robot.set_mood("happy", 0.6)
		2:
			if guess == kind:
				stars.append(next_i)
				robot.set_mood("happy", 0.8)
			else:
				robot.set_mood("think", 0.6)
	if level_no >= 2:
		memory.add(history(), kind)
	next_i += 1
	if level_no == 2:
		guess = memory.predict(history())
	if level_no == 1 and filled >= FILLS:
		pause = 1.2
	elif next_i >= WAGONS:
		_level_won()


func _play_tap(p: Vector2) -> bool:
	if level_no == 3 and stage == "play" and not autofill and next_i >= autofill_after() \
			and p.distance_to(engine_pos()) <= 70.0:
		autofill = true
		autofill_at = time
		autofill_from = next_i
		robot.set_mood("think", 0.8)
		return true
	return false


## The guided round (BeltLevel.GUIDE_QUIET) shows filling the first wagon; what comes next after that the kids work
## out, with a hint after 10 s.
func _guide_taught() -> bool:
	return filled > 0 or pattern_i > 0


## The tutorial hand (level 1): drag the shape that comes next, from the nearest card of it, to the glowing wagon.
func _tutorial_move() -> Dictionary:
	if stage != "play" or pause > 0.0 or next_i >= WAGONS or _any_held() or patterns.is_empty():
		return {}
	var pat: Array = patterns[pattern_i]
	var want: String = pat[next_i % pat.size()]
	var to := wagon_pos(next_i)
	var pick: Card = null
	for c in _grabbable():
		if c.item["kind"] == want and (pick == null or c.position.distance_to(to) < pick.position.distance_to(to)):
			pick = c
	if pick == null:
		return {}
	return {"from": pick.position, "to": to, "card": pick, "carry": _tut_copy.bind(pick)}


## The faded copy the hand carries: a new card of the same shape (a duplicate() of a card loses its item).
func _tut_copy(c: Card) -> Card:
	var g := Card.new()
	g.item = c.item
	g.scale = c.scale
	g.rotation = c.rotation
	return g


func _play_progress() -> bool:
	return level_no > 1 or pattern_i > 0 or filled > 0


func _play_step(delta: float) -> void:
	train_angle += TRAIN_SPEED * delta
	ring_angle += RING_SPEED * delta
	wiggle = maxf(0.0, wiggle - delta)
	for c in cards:
		if c.state == "belt":
			c.target_pos = home_pos(c)
			if homes.is_empty():
				c.target_rot = facing(c.target_pos)
			else:
				c.target_rot = homes[int(c.belt_angle)][1]
				c.target_scale = MULTI_SCALE
	if pause > 0.0:
		pause -= delta
		if pause <= 0.0:
			pattern_i += 1
			if pattern_i >= patterns.size():
				_level_won()
			else:
				_load_pattern()
	if autofill and time - autofill_at > 0.45 and next_i < WAGONS:
		autofill_at = time
		var k := memory.predict(history())
		if k == "":
			k = deal[0]
		_fill(k)


# ---------------------------------------------------------------- drawing
# Theme: a little countryside railway. Grass outside the track with things growing by the rim, a gravel bed under
# the sleepers, and a paved platform ring inside where the shapes wait. Each level is a different season
# (LOOKS): spring, autumn, a blue evening. Nothing moves but the train, its smoke and the glow on the next wagon.

const LOOKS := [
	{"grass": Color("e3edd3"), "platform": Color("f4efe2"), "bed": Color("e6d8bf"),
		"decor": [["house", ""], ["tree", ""], ["daisy", ""], ["tulip", ""], ["tree", ""], ["daisy", ""],
			["sunflower", ""], ["tree", ""], ["tulip", ""], ["daisy", ""]]},
	{"grass": Color("f3e4cb"), "platform": Color("fbf3e6"), "bed": Color("e3d0b4"),
		"decor": [["house", ""], ["tree", "e9a04e"], ["mapleleaf", ""], ["pumpkin", ""], ["tree", "df7a55"],
			["mushroom", ""], ["mapleleaf", "eeb050"], ["tree", "e9a04e"], ["pumpkin", ""], ["mapleleaf", ""]]},
	{"grass": Color("e1e4f0"), "platform": Color("f5f3fa"), "bed": Color("d9d3df"),
		"decor": [["house", ""], ["tree", "6f9f8c"], ["mushroom", ""], ["house", "b39ddb"], ["tree", "6f9f8c"],
			["tulip", ""], ["house", "9cc9e8"], ["tree", "6f9f8c"], ["mushroom", ""], ["tree", "6f9f8c"]]},
	# The top stage: a snowy winter (pale pines, bright little houses, a few stars).
	{"grass": Color("eef1f2"), "platform": Color("fafbfc"), "bed": Color("dcdde2"),
		"decor": [["house", "e27d8c"], ["tree", "8fb3a8"], ["star", ""], ["tree", "8fb3a8"], ["house", "9cc9e8"],
			["tree", "8fb3a8"], ["star", ""], ["house", "f2a649"], ["tree", "8fb3a8"], ["tree", "8fb3a8"]]},
]
const DECOR_R := 484.0
const WOOD := Color("b08a66")
const IRON := Color("6b5a50")

var _decor := {}
var _pics := {}       # one picture per kind for the faint guesses and the guess bubble, so they don't change every frame      # per level: the decor items, made once so their small random tints stay put


func _pic(kind: String) -> Dictionary:
	if not _pics.has(kind):
		_pics[kind] = Items.make(kind)
	return _pics[kind]


func _look() -> Dictionary:
	return LOOKS[look_index(LOOKS.size())]


func _decor_items() -> Array:
	var key := look_index(LOOKS.size())
	if not _decor.has(key):
		var out := []
		for d in _look()["decor"]:
			var col := Color(d[1]) if d[1] != "" else Color(0, 0, 0, 0)
			out.append(Things.make(d[0], col))
		_decor[key] = out
	return _decor[key]


## The still scenery, drawn once per look (BeltLevel.scenery): the grass, the things by the rim, the platform ring
## and the track.
func _paint_scenery() -> void:
	var lk := _look()
	draw_table(lk["grass"])
	# Things growing by the rim, upright for the nearest side, in the gaps of a ring of 10.
	var items := _decor_items()
	for k in items.size():
		var p := CENTRE + Vector2.from_angle(k * TAU / items.size() + 0.31) * DECOR_R
		cv.draw_set_transform(p, facing(p), Vector2.ONE)
		Things.draw(cv, items[k], Vector2.ZERO, 33.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The platform ring the shapes wait on: soft paving with a dashed edge each side.
	cv.draw_arc(CENTRE, CHOICE_R, 0, TAU, 128, Color(0, 0, 0, 0.04), 132.0)
	cv.draw_arc(CENTRE, CHOICE_R, 0, TAU, 128, lk["platform"], 124.0)
	for side in [-1.0, 1.0]:
		_dashed_ring(CHOICE_R + side * 56.0, Color(lk["bed"], 0.9), 3.0, 48)
	# The track: a gravel bed, rounded sleepers, two rails with a light top.
	cv.draw_arc(CENTRE, TRACK_R, 0, TAU, 160, lk["bed"], 100.0)
	for i in 60:
		var a := i * TAU / 60.0
		var d := Vector2.from_angle(a)
		cv.draw_line(CENTRE + d * (TRACK_R - 38), CENTRE + d * (TRACK_R + 38), Color("c9a67f"), 12.0)
		cv.draw_circle(CENTRE + d * (TRACK_R - 38), 6.0, Color("c9a67f"))
		cv.draw_circle(CENTRE + d * (TRACK_R + 38), 6.0, Color("c9a67f"))
	for side in [-1.0, 1.0]:
		cv.draw_arc(CENTRE, TRACK_R + side * 28.0, 0, TAU, 160, Color("8f7560"), 7.0)
		cv.draw_arc(CENTRE, TRACK_R + side * 28.0 - 1.5, 0, TAU, 160, Color("c2ad98"), 2.0)


var _faint: Array[String] = []   # level 3's faint guesses, as last worked out
var _faint_for: Variant = null    # the history and memory they were worked out for
var _item_keys := {}              # [item, size] -> its stamp's name (naming one from the item every frame is slow)


## Items.stamp(cv, item, at, r), with the stamp's name worked out once per item.
func _item_stamp(item: Dictionary, at: Vector2, r: float) -> void:
	var id := [item, r]
	var key: String = _item_keys.get(id, "")
	if key == "":
		key = "item %s %.2f" % [item, r]   # the same name Items.stamp gives it, so they share the picture
		_item_keys[id] = key
	Stamp.draw(cv, key, Vector2.ONE * r * float(item.get("size", 1.0)) * 1.8,
		func(c: CanvasItem): Items.draw(c, item, Vector2.ZERO, r), at)


## What moves, every frame, over the scenery: the train, the robot's guess, the level dots and ripples.
func _draw() -> void:
	var faint: Array[String] = []
	if level_no == 3 and stage == "play":
		var key := [history(), memory.counts.hash()]
		if key != _faint_for:   # the robot's guesses only change when the train or its memory does
			_faint_for = key
			_faint = memory.continue_from(key[0], WAGONS - next_i)
		faint = _faint
	_draw_couplings()
	for i in WAGONS:
		_draw_wagon(i, faint)
	_draw_engine()
	if level_no == 2 and stage == "play" and next_i < WAGONS:
		_draw_guess()
	draw_level_dots()
	draw_ripples()


func _dashed_ring(r: float, col: Color, w: float, n: int) -> void:
	for k in n:
		var a := k * TAU / n
		cv.draw_arc(CENTRE, r, a, a + TAU / n * 0.55, 6, col, w)


var _coupling_pts := PackedVector2Array()   # the couplings' little arcs as line pieces, for a train at angle 0


## The little bars that join each wagon to the one in front: all of them in one draw (made once, then turned with
## the train).
func _draw_couplings() -> void:
	if _coupling_pts.is_empty():
		var half := SPACING * 0.5
		for i in WAGONS:
			var a := -(i + 1) * SPACING + half
			for k in 5:   # the same 6 points as a draw_arc of 6 points, as 5 pieces
				_coupling_pts.append(Vector2.from_angle(a - 0.07 + 0.028 * k) * TRACK_R)
				_coupling_pts.append(Vector2.from_angle(a - 0.07 + 0.028 * (k + 1)) * TRACK_R)
	cv.draw_set_transform(CENTRE, train_angle, Vector2.ONE)
	cv.draw_multiline(_coupling_pts, IRON, 6.0)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A rounded box centred on c (in the wagon's own turn).
func _box(c: Vector2, w: float, h: float, col: Color) -> void:
	var pts := PackedVector2Array([c + Vector2(-w, -h), c + Vector2(w, -h), c + Vector2(w, h), c + Vector2(-w, h)])
	Things._soft_poly(cv, pts, minf(10.0, minf(w, h) * 0.5), col)


func _wheel(at: Vector2, r: float) -> void:
	cv.draw_circle(at, r, IRON)
	cv.draw_circle(at, r * 0.4, Color("a8968a"))


func _draw_wagon(i: int, faint: Array[String]) -> void:
	var p := wagon_pos(i)
	if i == next_i and stage == "play":
		p += Vector2(sin(time * 30.0), 0).rotated(train_angle) * 6.0 * minf(wiggle * 2.0, 1.0)
	var rot := (p - CENTRE).angle()
	var c := i % WAGON_COLS.size()
	stamp("next wagon %d" % c, Vector2(52, 46), _paint_wagon.bind(c), p, rot)   # one picture a frame (Stamp)
	if not wagons[i].is_empty():
		_item_stamp(wagons[i], p, 26.0)
		if i in stars:
			stamp("next star", Vector2(18, 18), _draw_star.bind(Vector2.ZERO, 15.0), p + (CENTRE - p).normalized() * 58.0)
	elif i == next_i and stage == "play":
		cv.draw_arc(p, 40.0 + 3.0 * sin(time * 3.0), 0, TAU, 32, Color("eeb050"), 4.0)
		if level_no == 1:
			cv.draw_string(ThemeDB.fallback_font, p + Vector2(-14, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 40, Color("eeb050"))
	var fi := i - next_i
	if fi >= 0 and fi < faint.size() and faint[fi] != "":
		_item_stamp(_pic(faint[fi]), p, 22.0)
		cv.draw_circle(p, 30.0, Color(1, 0.98, 0.95, 0.55))   # faint: only a guess


## A wagon of colour WAGON_COLS[c], centred on (0, 0) in its own turn (drawn once, as a stamp).
func _paint_wagon(c: int) -> void:
	var col: Color = WAGON_COLS[c]
	_box(Vector2.ZERO, 38, 44, Color(0, 0, 0, 0.08))      # its shadow, under the wheels too
	for y in [-28.0, 28.0]:
		_wheel(Vector2(-41, y), 10.0)
		_wheel(Vector2(41, y), 10.0)
	_box(Vector2.ZERO, 36, 42, col)
	_box(Vector2.ZERO, 28, 34, Color("fffaf2"))
	cv.draw_rect(Rect2(-28, 30, 56, 4), Color(col, 0.35))   # a soft inner edge at the back
	cv.draw_line(Vector2(-33, -36), Vector2(-33, 36), Color(1, 1, 1, 0.28), 3.0)   # a shine down one side


## The engine, seen from above, driving towards +y: a lamp at the front, the boiler with its chimney, the cab at
## the back with its roof. Three soft puffs drift back from the chimney, slowly (one every few seconds).
func _draw_engine() -> void:
	var p := engine_pos()
	stamp("next engine", Vector2(57, 61), _paint_engine, p, (p - CENTRE).angle())   # one picture a frame (Stamp)
	cv.draw_set_transform(p, (p - CENTRE).angle(), Vector2.ONE)
	for k in 3:
		var f := fmod(time * 0.22 + k / 3.0, 1.0)
		cv.draw_circle(Vector2(5.0 * sin(f * 3.0), 32.0 - 95.0 * f), 9.0 + 12.0 * f, Color(1, 1, 1, 0.5 * (1.0 - f)))
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if level_no == 3 and stage == "play" and next_i >= autofill_after() and not autofill:
		cv.draw_arc(p, 66.0 + 3.0 * sin(time * 3.0), 0, TAU, 40, Color("eeb050"), 5.0)   # tap me


## The engine's body, centred on (0, 0) in its own turn (drawn once, as a stamp; the puffs are drawn live over it).
func _paint_engine() -> void:
	_box(Vector2.ZERO, 42, 52, Color(0, 0, 0, 0.08))
	for y in [-34.0, 0.0, 34.0]:
		_wheel(Vector2(-45, y), 11.0)
		_wheel(Vector2(45, y), 11.0)
	_box(Vector2.ZERO, 40, 50, Color("df5454"))
	_box(Vector2(0, 14), 24, 30, Color("c94848"))            # the boiler
	for y in [0.0, 24.0]:
		cv.draw_line(Vector2(-22, y), Vector2(22, y), Color("b23f3f"), 3.0)
	_box(Vector2(0, -32), 34, 16, Color("fbe3d6"))           # the cab roof
	cv.draw_line(Vector2(-28, -42), Vector2(28, -42), Color(1, 1, 1, 0.5), 3.0)
	cv.draw_circle(Vector2(0, 32), 13.0, IRON)                  # the chimney
	cv.draw_circle(Vector2(0, 32), 7.0, Color("a8968a"))
	cv.draw_circle(Vector2(0, 52), 8.0, Color("f7d46b"))        # the lamp
	cv.draw_circle(Vector2(-2.5, 49.5), 2.5, Color(1, 1, 1, 0.7))
	cv.draw_line(Vector2(-35, -40), Vector2(-35, 40), Color(1, 1, 1, 0.25), 3.0)


## The robot's guess for the next wagon: a thought bubble between the wagon and the robot.
func _draw_guess() -> void:
	var w := wagon_pos(next_i)
	var b := CENTRE + (w - CENTRE).normalized() * (TRACK_R - 110.0)
	for k in 3:   # each dot and the bubble: one picture a frame (Stamp)
		stamp("next guess dot %d" % k, Vector2.ONE * (6.0 + k * 2.0), _paint_guess_dot.bind(k), CENTRE.lerp(b, 0.45 + k * 0.12))
	stamp("next guess bubble %s" % (guess == ""), Vector2(37, 40), _paint_guess_bubble.bind(guess == ""), b)
	if guess != "":
		_item_stamp(_pic(guess), b, 22.0)


func _paint_guess_dot(k: int) -> void:
	cv.draw_circle(Vector2(0, 2), 4.0 + k * 2.0, Color(0, 0, 0, 0.06))
	cv.draw_circle(Vector2.ZERO, 4.0 + k * 2.0, Color("fffaf2"))


## The guess bubble, centred on (0, 0), with a "?" in it while the robot has no guess yet.
func _paint_guess_bubble(unsure: bool) -> void:
	cv.draw_circle(Vector2(0, 3), 35.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, 34.0, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, 34.0, 0, TAU, 32, Color("d9cbb8"), 3.0)
	cv.draw_arc(Vector2.ZERO, 26.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.9), 4.0)
	if unsure:
		cv.draw_string(ThemeDB.fallback_font, Vector2(-14, 13), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 36, Color("a8968a"))


func _draw_star(p: Vector2, r: float) -> void:
	cv.draw_circle(p + Vector2(0, 2), r * 0.8, Color(0, 0, 0, 0.06))
	var pts := PackedVector2Array()
	for j in 10:
		pts.append(p + Vector2.from_angle(j * PI / 5.0 - PI / 2.0) * (r if j % 2 == 0 else r * 0.5))
	Things._soft_poly(cv, pts, r * 0.12, Robot.SUN)
	cv.draw_circle(p + Vector2(-r * 0.2, -r * 0.2), r * 0.16, Color(1, 1, 1, 0.6))


# ---------------------------------------------------------------- the robot's thought bubble

const THINK_R := 62.0      # the thought picture is drawn for a bubble this size (RobotTalk gives about this)
const THINK_RING := 50.0   # levels 2 and 3: the little train goes round a ring this big, like the real one


## The names the robot's lines use (TalkLines slots): level 1, the first pattern's two shapes.
func _talk_names() -> Dictionary:
	if level_no != 1 or top or patterns.is_empty():
		return {}
	var pat: Array = patterns[0]
	for k in pat:
		if k != pat[0]:
			return {"s1": pat[0], "s2": k}
	return {}


## The robot's thought bubble when a level is won (PlayLevel; docs/ROBOT-TALK.md, "6. Train ride"). Level 1: the
## last pattern on a row of wagons, then a glowing "?" wagon, an arrow and the shape that comes next. Level 2: the train round
## its ring with the stars it earned (each right guess). Level 3: the train, the robot's wagons in its own peach
## after the kids' ones, its face in the middle. The top stage: the long pattern round the ring. All one
## picture (a stamp, made at the win), so the bubble costs one draw a frame.
func _talk_thought() -> Callable:
	var data := {"level": level_no, "top": top}
	if level_no == 1 and not top:
		if patterns.is_empty():
			return Callable()
		var pat: Array = patterns[patterns.size() - 1]
		var row := []
		for i in 5:   # four wagons of it, then the one after them
			row.append(pat[i % pat.size()])
		data["row"] = row
	else:
		var kinds := []
		for w in wagons:
			kinds.append(w.get("kind", ""))
		data["wagons"] = kinds
		data["stars"] = Array(stars) if level_no == 2 else []
		data["robot_from"] = autofill_from if level_no == 3 and not top else WAGONS
	var key := "next thought %d" % data.hash()
	var paint := _paint_thought.bind(data)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, Vector2.ONE * THINK_R, paint, at, 0.0, Color.WHITE, Vector2.ONE * (r / THINK_R))


## The thought picture (see _talk_thought), centred on (0, 0), for a bubble THINK_R across the middle.
func _paint_thought(ci: CanvasItem, d: Dictionary) -> void:
	if d.has("row"):
		var row: Array = d["row"]
		for i in 4:   # the pattern, on a row of wagons going right (the first four is enough to see it)
			_think_wagon(ci, Vector2(-45 + i * 30, -24), PI / 2.0, Vector2(11.5, 13), WAGON_COLS[i % WAGON_COLS.size()],
				row[i], 9.0)
		# The next wagon, glowing amber with a "?" as in the game, an arrow, and the shape that came next.
		var q := Vector2(-34, 26)
		_think_wagon(ci, q, PI / 2.0, Vector2(14, 16), Color("eeb050"), "", 0.0)
		ci.draw_string(ThemeDB.fallback_font, q + Vector2(-16, 10), "?", HORIZONTAL_ALIGNMENT_CENTER, 32, 28,
			Color("eeb050"))
		_think_arrow(ci, Vector2(-12, 26), Vector2(11, 26))
		_think_wagon(ci, Vector2(34, 26), PI / 2.0, Vector2(14, 16), WAGON_COLS[4 % WAGON_COLS.size()], row[4], 11.0)
		return
	var kinds: Array = d["wagons"]
	var r := THINK_RING
	ci.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color("e6d8bf"), 24.0)   # the gravel bed, then the two rails
	for side in [-8.0, 8.0]:
		ci.draw_arc(Vector2.ZERO, r + side, 0, TAU, 48, Color("8f7560"), 2.0)
	var head := -PI / 2.0 + SPACING   # the engine just right of the top; its wagons trail round behind it
	for i in kinds.size():
		var a := head - (i + 1) * SPACING
		var col: Color = Robot.PEACH_DARK if i >= int(d["robot_from"]) else WAGON_COLS[i % WAGON_COLS.size()]
		_think_wagon(ci, Vector2.from_angle(a) * r, a, Vector2(11, 12), col, kinds[i], 8.5)
		if i in d["stars"]:
			_think_star(ci, Vector2.from_angle(a) * (r - 24.0), 7.0)
	# The engine: red, its chimney, and its lamp at the front.
	var e := Vector2.from_angle(head) * r
	_think_box(ci, e, head, Vector2(11, 13.5), Color("df5454"))
	ci.draw_circle(e + Vector2(0, 3).rotated(head), 4.0, IRON)
	ci.draw_circle(e + Vector2(0, 11.5).rotated(head), 3.0, Color("f7d46b"))
	if int(d["robot_from"]) < kinds.size():
		# Level 3: the robot's face in the middle, in the peach of the wagons it filled.
		ci.draw_circle(Vector2.ZERO, 17.0, Robot.PEACH)
		Mascots._rrect(ci, Rect2(Vector2(-11, -8), Vector2(22, 15)), 5.0, Robot.SCREEN)
		for sx in [-5.0, 5.0]:
			ci.draw_circle(Vector2(sx, -1), 2.5, Robot.GLOW)
		ci.draw_line(Vector2(0, -17), Vector2(0, -22), Robot.SCREEN, 2.0)
		ci.draw_circle(Vector2(0, -23), 3.0, Robot.SUN)


## A small wagon of colour `col` and size `half` (across the track, along it) at `p`, turned by `a` as a wagon on the
## track is (0: the track goes down there; a row going right: PI / 2), with `kind` in it, upright, `r` big.
func _think_wagon(ci: CanvasItem, p: Vector2, a: float, half: Vector2, col: Color, kind: String, r: float) -> void:
	_think_box(ci, p, a, half, col)
	_think_box(ci, p, a, half - Vector2(2.5, 2.5), Color("fffaf2"))
	if kind != "":
		Items.draw(ci, Things.plain(kind), p, r)


## A soft box half `half` big round `p`, turned by `a`.
func _think_box(ci: CanvasItem, p: Vector2, a: float, half: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		pts.append(p + (c * half).rotated(a))
	Things._soft_poly(ci, pts, minf(3.0, minf(half.x, half.y) * 0.5), col)


func _think_arrow(ci: CanvasItem, from: Vector2, to: Vector2) -> void:
	var d := (to - from).normalized()
	ci.draw_line(from, to - d * 4.0, Color("a8968a"), 3.5)
	ci.draw_colored_polygon(PackedVector2Array([to, to - d * 9.0 + d.orthogonal() * 7.0,
		to - d * 9.0 - d.orthogonal() * 7.0]), Color("a8968a"))


func _think_star(ci: CanvasItem, p: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for j in 10:
		pts.append(p + Vector2.from_angle(j * PI / 5.0 - PI / 2.0) * (r if j % 2 == 0 else r * 0.5))
	ci.draw_colored_polygon(pts, Robot.SUN)
