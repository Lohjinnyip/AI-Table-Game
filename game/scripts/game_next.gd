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
##   level 2: kids load 3 shapes and the robot learns to guess;
##   level 3: 4 shapes to make longer patterns from (ABCB, AABC, ...), then the robot finishes the train.
## `fixed = true` plays the hand-made version (PATTERNS, the level 1 deal, KINDS_2, KINDS_3) for the checks.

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
const DEAL_1 := ["star", "moon", "heart", "circle"]   # fixed: the level 1 deal
const RHYTHMS_1 := [[0, 1], [0, 0, 1], [0, 1, 1]]     # level 1 patterns, as places in a pair of shapes
const KINDS_RANDOM := {1: 4, 2: 3, 3: 4}               # how many shapes each level deals
const LOOK_ALIKE := 0.25                               # colours closer than this never share a deal
const WAGON_COLS := [Color("e27d8c"), Color("9cc9e8"), Color("f7d46b"), Color("9ccb69")]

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
var train_angle := 0.0
var ring_angle := 0.0
var wiggle := 0.0               # the glowing wagon shakes when the wrong shape is dropped
var pause := 0.0                # level 1: a short toot between patterns


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	memory.clear()
	stars.clear()
	autofill = false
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
	deal = pick_shapes(KINDS_RANDOM[clampi(n, 1, 3)])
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


## Two cards of each kind on the ring.
func _deal(kinds: Array) -> void:
	for c in cards:
		c.queue_free()
	cards.clear()
	for t in touches.values():
		t["card"] = null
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


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage == "play" and not autofill and pause <= 0.0 and next_i < WAGONS:
		for c in cards:
			if c.state == "belt" and not c.tweened:
				out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	if stage != "play" or next_i >= WAGONS or c.target_pos.distance_to(wagon_pos(next_i)) > DROP_R:
		return
	var kind: String = c.item["kind"]
	if level_no == 1:
		var pat: Array = patterns[pattern_i]
		if kind != pat[next_i % pat.size()]:
			wiggle = 0.5
			c.wobble = 0.4
			robot.set_mood("think", 0.6)
			return
	_fill(kind)
	c.position = choice_pos(int(c.belt_angle), cards.size())   # a fresh card pops up where this one came from
	c.scale = Vector2.ONE * 0.1


func _fill(kind: String) -> void:
	wagons[next_i] = Items.make(kind)
	Sfx.play("drop")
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
	if level_no == 3 and stage == "play" and not autofill and next_i >= AUTOFILL_AFTER \
			and p.distance_to(engine_pos()) <= 70.0:
		autofill = true
		autofill_at = time
		robot.set_mood("think", 0.8)
		return true
	return false


func _play_progress() -> bool:
	return level_no > 1 or pattern_i > 0 or filled > 0


func _play_step(delta: float) -> void:
	train_angle += TRAIN_SPEED * delta
	ring_angle += RING_SPEED * delta
	wiggle = maxf(0.0, wiggle - delta)
	for c in cards:
		if c.state == "belt":
			c.target_pos = choice_pos(int(c.belt_angle), cards.size())
			c.target_rot = facing(c.target_pos)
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
	return LOOKS[clampi(level_no - 1, 0, LOOKS.size() - 1)]


func _decor_items() -> Array:
	if not _decor.has(level_no):
		var out := []
		for d in _look()["decor"]:
			var col := Color(d[1]) if d[1] != "" else Color(0, 0, 0, 0)
			out.append(Things.make(d[0], col))
		_decor[level_no] = out
	return _decor[level_no]


func _draw() -> void:
	var lk := _look()
	draw_table(lk["grass"])
	# Things growing by the rim, upright for the nearest side, in the gaps of a ring of 10.
	var items := _decor_items()
	for k in items.size():
		var p := CENTRE + Vector2.from_angle(k * TAU / items.size() + 0.31) * DECOR_R
		draw_set_transform(p, facing(p), Vector2.ONE)
		Things.draw(self, items[k], Vector2.ZERO, 33.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The platform ring the shapes wait on: soft paving with a dashed edge each side.
	draw_arc(CENTRE, CHOICE_R, 0, TAU, 128, Color(0, 0, 0, 0.04), 132.0)
	draw_arc(CENTRE, CHOICE_R, 0, TAU, 128, lk["platform"], 124.0)
	for side in [-1.0, 1.0]:
		_dashed_ring(CHOICE_R + side * 56.0, Color(lk["bed"], 0.9), 3.0, 48)
	# The track: a gravel bed, rounded sleepers, two rails with a light top.
	draw_arc(CENTRE, TRACK_R, 0, TAU, 160, lk["bed"], 100.0)
	for i in 60:
		var a := i * TAU / 60.0
		var d := Vector2.from_angle(a)
		draw_line(CENTRE + d * (TRACK_R - 38), CENTRE + d * (TRACK_R + 38), Color("c9a67f"), 12.0)
		draw_circle(CENTRE + d * (TRACK_R - 38), 6.0, Color("c9a67f"))
		draw_circle(CENTRE + d * (TRACK_R + 38), 6.0, Color("c9a67f"))
	for side in [-1.0, 1.0]:
		draw_arc(CENTRE, TRACK_R + side * 28.0, 0, TAU, 160, Color("8f7560"), 7.0)
		draw_arc(CENTRE, TRACK_R + side * 28.0 - 1.5, 0, TAU, 160, Color("c2ad98"), 2.0)
	var faint: Array[String] = []
	if level_no == 3 and stage == "play":
		faint = memory.continue_from(history(), WAGONS - next_i)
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
		draw_arc(CENTRE, r, a, a + TAU / n * 0.55, 6, col, w)


## The little bars that join each wagon to the one in front.
func _draw_couplings() -> void:
	var half := SPACING * 0.5
	for i in WAGONS:
		var a := train_angle - (i + 1) * SPACING
		draw_arc(CENTRE, TRACK_R, a + half - 0.07, a + half + 0.07, 6, IRON, 6.0)


## A rounded box centred on c (in the wagon's own turn).
func _box(c: Vector2, w: float, h: float, col: Color) -> void:
	var pts := PackedVector2Array([c + Vector2(-w, -h), c + Vector2(w, -h), c + Vector2(w, h), c + Vector2(-w, h)])
	Things._soft_poly(self, pts, minf(10.0, minf(w, h) * 0.5), col)


func _wheel(at: Vector2, r: float) -> void:
	draw_circle(at, r, IRON)
	draw_circle(at, r * 0.4, Color("a8968a"))


func _draw_wagon(i: int, faint: Array[String]) -> void:
	var p := wagon_pos(i)
	if i == next_i and stage == "play":
		p += Vector2(sin(time * 30.0), 0).rotated(train_angle) * 6.0 * minf(wiggle * 2.0, 1.0)
	var rot := (p - CENTRE).angle()
	var col: Color = WAGON_COLS[i % WAGON_COLS.size()]
	draw_set_transform(p, rot, Vector2.ONE)
	_box(Vector2.ZERO, 38, 44, Color(0, 0, 0, 0.08))      # its shadow, under the wheels too
	for y in [-28.0, 28.0]:
		_wheel(Vector2(-41, y), 10.0)
		_wheel(Vector2(41, y), 10.0)
	_box(Vector2.ZERO, 36, 42, col)
	_box(Vector2.ZERO, 28, 34, Color("fffaf2"))
	draw_rect(Rect2(-28, 30, 56, 4), Color(col, 0.35))   # a soft inner edge at the back
	draw_line(Vector2(-33, -36), Vector2(-33, 36), Color(1, 1, 1, 0.28), 3.0)   # a shine down one side
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not wagons[i].is_empty():
		Items.draw(self, wagons[i], p, 26.0)
		if i in stars:
			_draw_star(p + (CENTRE - p).normalized() * 58.0, 15.0)
	elif i == next_i and stage == "play":
		draw_arc(p, 40.0 + 3.0 * sin(time * 3.0), 0, TAU, 32, Color("eeb050"), 4.0)
		if level_no == 1:
			draw_string(ThemeDB.fallback_font, p + Vector2(-14, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 40, Color("eeb050"))
	var fi := i - next_i
	if fi >= 0 and fi < faint.size() and faint[fi] != "":
		Items.draw(self, _pic(faint[fi]), p, 22.0)
		draw_circle(p, 30.0, Color(1, 0.98, 0.95, 0.55))   # faint: only a guess


## The engine, seen from above, driving towards +y: a lamp at the front, the boiler with its chimney, the cab at
## the back with its roof. Three soft puffs drift back from the chimney, slowly (one every few seconds).
func _draw_engine() -> void:
	var p := engine_pos()
	draw_set_transform(p, (p - CENTRE).angle(), Vector2.ONE)
	_box(Vector2.ZERO, 42, 52, Color(0, 0, 0, 0.08))
	for y in [-34.0, 0.0, 34.0]:
		_wheel(Vector2(-45, y), 11.0)
		_wheel(Vector2(45, y), 11.0)
	_box(Vector2.ZERO, 40, 50, Color("df5454"))
	_box(Vector2(0, 14), 24, 30, Color("c94848"))            # the boiler
	for y in [0.0, 24.0]:
		draw_line(Vector2(-22, y), Vector2(22, y), Color("b23f3f"), 3.0)
	_box(Vector2(0, -32), 34, 16, Color("fbe3d6"))           # the cab roof
	draw_line(Vector2(-28, -42), Vector2(28, -42), Color(1, 1, 1, 0.5), 3.0)
	draw_circle(Vector2(0, 32), 13.0, IRON)                  # the chimney
	draw_circle(Vector2(0, 32), 7.0, Color("a8968a"))
	draw_circle(Vector2(0, 52), 8.0, Color("f7d46b"))        # the lamp
	draw_circle(Vector2(-2.5, 49.5), 2.5, Color(1, 1, 1, 0.7))
	draw_line(Vector2(-35, -40), Vector2(-35, 40), Color(1, 1, 1, 0.25), 3.0)
	for k in 3:
		var f := fmod(time * 0.22 + k / 3.0, 1.0)
		draw_circle(Vector2(5.0 * sin(f * 3.0), 32.0 - 95.0 * f), 9.0 + 12.0 * f, Color(1, 1, 1, 0.5 * (1.0 - f)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if level_no == 3 and stage == "play" and next_i >= AUTOFILL_AFTER and not autofill:
		draw_arc(p, 66.0 + 3.0 * sin(time * 3.0), 0, TAU, 40, Color("eeb050"), 5.0)   # tap me


## The robot's guess for the next wagon: a thought bubble between the wagon and the robot.
func _draw_guess() -> void:
	var w := wagon_pos(next_i)
	var b := CENTRE + (w - CENTRE).normalized() * (TRACK_R - 110.0)
	for k in 3:
		var q := CENTRE.lerp(b, 0.45 + k * 0.12)
		draw_circle(q + Vector2(0, 2), 4.0 + k * 2.0, Color(0, 0, 0, 0.06))
		draw_circle(q, 4.0 + k * 2.0, Color("fffaf2"))
	draw_circle(b + Vector2(0, 3), 35.0, Color(0, 0, 0, 0.07))
	draw_circle(b, 34.0, Color("fffaf2"))
	draw_arc(b, 34.0, 0, TAU, 32, Color("d9cbb8"), 3.0)
	draw_arc(b, 26.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.9), 4.0)
	if guess == "":
		draw_string(ThemeDB.fallback_font, b + Vector2(-14, 13), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 36, Color("a8968a"))
	else:
		Items.draw(self, _pic(guess), b, 22.0)


func _draw_star(p: Vector2, r: float) -> void:
	draw_circle(p + Vector2(0, 2), r * 0.8, Color(0, 0, 0, 0.06))
	var pts := PackedVector2Array()
	for j in 10:
		pts.append(p + Vector2.from_angle(j * PI / 5.0 - PI / 2.0) * (r if j % 2 == 0 else r * 0.5))
	Things._soft_poly(self, pts, r * 0.12, Robot.SUN)
	draw_circle(p + Vector2(-r * 0.2, -r * 0.2), r * 0.16, Color(1, 1, 1, 0.6))
