extends "res://scripts/play_level.gd"
## Game 13: "Make something new" (generative AI: it makes new things, but only out of what it has seen).
## Theme: a critter hatchery. Made-up critters (Things set "critters") sit on a shelf round the edge. Two feeding
## plates sit above and below the robot. Put a critter on each plate and the robot thinks, then new critters hatch
## from eggs: every new mix of the two critters' looks (shape, colour and, in level 3, hat), never a copy.
##
## Level 1, mix two: feed the robot two critters and see what hatches. Two hatchings: done.
## Level 2, make a wish: a wish cloud (beside the robot, on both sides) shows a critter that isn't on the shelf.
##          Feed the robot the two critters it can be made from. Three wishes: done.
## Level 3, hats too: the critters wear hats, and the wishes need the right shape, colour and hat. Four wishes:
##          done. Hatched critters can be fed back in too.
##
## Every run is different (the user, 23 Dec 2026: "make each level randomize for their challanges and increase their
## difficulty by level"): make_level() picks the shelf from all 12 critters, the six paints and (level 3) the hats,
## and makes each wish from two critters on the shelf, so every wish can always be made. Harder each level: 6 critters
## and no wish, then 8 critters and 3 wishes, then 6 critters with hats and 4 wishes that need the hat right too.
## `fixed = true` plays the hand-made LEVELS instead (the checks use it).

const CritterCard := preload("res://scripts/critter_card.gd")

const PLATE_ANGLES := [-90.0, 90.0]
const PLATE_R := 215.0
const PLATE_SIZE := 62.0
const WISH_ANGLES := [0.0, 180.0]
const WISH_R := 210.0
const WISH_SIZE := 55.0
const EGG_R := 330.0
const EGG_ANGLES := [0.0, 60.0, 120.0, 180.0, 240.0, 300.0]
const SHELF_R := 455.0
const SHELF_ANGLES := [22.5, 67.5, 112.5, 157.5, 202.5, 247.5, 292.5, 337.5]
const CARD_SCALE := 0.7
const THINK_SECONDS := 1.4
const HATCHES_TO_WIN := 2          # level 1
const HINT_AFTER := 12.0
const HINT_EVERY := 6.0

const PAINTS := {"pink": "f2b7c6", "yellow": "f5c242", "blue": "8fbfe0", "green": "9ccb69", "purple": "c497d6",
	"orange": "f08a4b"}
## The hand-made levels (played when `fixed`): each level's shelf [kind, paint, hat], and its wishes (none in level 1).
## Every wish can be made by feeding the robot two critters from the shelf, and none is on the shelf already.
const LEVELS := [
	{"shelf": [["blob", "pink", "none"], ["fluff", "yellow", "none"], ["spiky", "blue", "none"],
		["longneck", "green", "none"], ["wiggle", "purple", "none"], ["trio", "orange", "none"]], "wishes": []},
	{"shelf": [["blob", "pink", "none"], ["fluff", "yellow", "none"], ["spiky", "blue", "none"],
		["longneck", "green", "none"], ["wiggle", "purple", "none"], ["trio", "orange", "none"],
		["blob", "blue", "none"], ["fluff", "green", "none"]],
		"wishes": [["spiky", "pink", "none"], ["longneck", "yellow", "none"], ["trio", "blue", "none"]]},
	{"shelf": [["blob", "pink", "party"], ["fluff", "yellow", "bow"], ["spiky", "blue", "flower"],
		["longneck", "green", "none"], ["wiggle", "purple", "party"], ["trio", "orange", "flower"]],
		"wishes": [["fluff", "purple", "party"], ["spiky", "pink", "party"], ["trio", "green", "none"]]},
]
const HATS := ["party", "flower", "bow"]
## Random levels: how many critters on the shelf and how many wishes, by level; level 3 has hats.
const SHELF_SIZE := [6, 8, 6]
const WISH_COUNT := [0, 3, 4]
## The hatchery's floor, by level (one theme, a different look per level).
const FLOORS := [Color("f4ecd8"), Color("e8eef6"), Color("f6e6ee")]

const TEXT := {
	"en": {"learned": "The robot made new critters, but only out of the critters we showed it!"},
	"ms": {"learned": "Robot mencipta makhluk baru, tetapi hanya daripada makhluk yang kita tunjukkan!"},
	"zh": {"learned": "机器人做出了新的小怪物，但只能用我们给它看过的小怪物来做！"},
}

var fixed := false                 # true: play the hand-made LEVELS (the checks); false: a new level every run
var lv := {}                       # this level's {"shelf": [[kind, paint, hat], ...], "wishes": [...]}
var shelf: Array = []              # shelf cards (CritterCard), by shelf place
var hatched: Array = []            # hatched cards, by egg place (or null)
var on_plate: Array = [null, null]
var think_in := -1.0
var hatches := 0
var wish_i := 0
var granted := 0
var wish_wobble := 0.0
var idle_time := 0.0
var hint_time := 0.0


func _ready() -> void:
	super()
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())


func level_count() -> int:
	return 3


static func make_critter(kind: String, paint: String, hat: String) -> Dictionary:
	var it := Things.make(kind, Color(PAINTS[paint]))
	it["paint"] = paint
	it["hat"] = hat
	return it


static func looks(it: Dictionary) -> Array:
	return [it["kind"], it["paint"], it["hat"]]


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	for c in shelf + hatched:
		if c != null and is_instance_valid(c):
			c.queue_free()
	shelf.clear()
	hatched.clear()
	hatched.resize(EGG_ANGLES.size())
	on_plate = [null, null]
	for t in touches.values():
		t["card"] = null
	think_in = -1.0
	hatches = 0
	wish_i = 0
	granted = 0
	idle_time = 0.0
	hint_time = 0.0
	lv = LEVELS[n - 1].duplicate(true) if fixed else make_level(n)
	for j in lv["shelf"].size():
		var s: Array = lv["shelf"][j]
		var c := _card(make_critter(s[0], s[1], s[2]), shelf_pos(j))
		shelf.append(c)


func _card(item: Dictionary, at: Vector2) -> Card:
	var c := CritterCard.new()
	c.item = item
	c.position = at
	c.target_pos = at
	c.snap_rotation(facing(at))
	c.scale = Vector2.ONE * 0.1
	c.target_scale = CARD_SCALE
	add_child(c)
	return c


func wish() -> Array:
	var w: Array = lv.get("wishes", [])
	return w[wish_i] if wish_i < w.size() else []


## A new level n: a shelf picked from all the critters and paints (hats in level 3), and wishes that are each a mix of
## two shelf critters (mixes(), the same rule the robot hatches by), not on the shelf and all different.
static func make_level(n: int) -> Dictionary:
	var kinds: Array = Things.SETS["critters"].duplicate()
	var paints: Array = PAINTS.keys()
	for tries in 200:
		kinds.shuffle()
		paints.shuffle()
		var shelf_looks := []
		for j in 6:   # six different critters in six different paints
			var hat := "none"
			if n == 3:
				hat = HATS[j % HATS.size()] if j < 4 else "none"   # four hats (each kind at least once), two bare
			shelf_looks.append([kinds[j], paints[j], hat])
		if n == 3:
			var hs := []
			for l in shelf_looks:
				hs.append(l[2])
			hs.shuffle()
			for j in 6:
				shelf_looks[j][2] = hs[j]
		while shelf_looks.size() < SHELF_SIZE[n - 1]:   # level 2: two more, a shelf critter in another paint
			var l: Array = shelf_looks[randi() % 6].duplicate()
			l[1] = paints[randi() % paints.size()]
			if not l in shelf_looks:
				shelf_looks.append(l)
		var wishes := []
		var can := []   # every mix of two shelf critters that isn't on the shelf
		for i in shelf_looks.size():
			for j in range(i + 1, shelf_looks.size()):
				var a: Array = shelf_looks[i]
				var b: Array = shelf_looks[j]
				for m in mixes({"kind": a[0], "paint": a[1], "hat": a[2]}, {"kind": b[0], "paint": b[1], "hat": b[2]}):
					if not m in shelf_looks and not m in can:
						can.append(m)
		can.shuffle()
		if n == 3:   # level 3: wishes with a hat first, so the hat matters
			can.sort_custom(func(x, y): return x[2] != "none" and y[2] == "none")
			var with_hat := can.slice(0, 3)
			var rest := can.slice(3)
			rest.shuffle()
			can = with_hat + rest
		var kinds_used := {}
		for m in can:   # different wishes, and not two with the same critter shape
			if wishes.size() >= WISH_COUNT[n - 1]:
				break
			if not kinds_used.has(m[0]):
				kinds_used[m[0]] = true
				wishes.append(m)
		if wishes.size() == WISH_COUNT[n - 1]:
			if n == 3:
				wishes.shuffle()
			return {"shelf": shelf_looks, "wishes": wishes}
	return LEVELS[n - 1].duplicate(true)   # never reached in practice: the hand-made level


# ---------------------------------------------------------------- places

func shelf_pos(j: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(SHELF_ANGLES[j])) * SHELF_R


func egg_pos(j: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(EGG_ANGLES[j])) * EGG_R


func plate_pos(k: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(PLATE_ANGLES[k])) * PLATE_R


func wish_pos(k: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(WISH_ANGLES[k])) * WISH_R


func plate_at(p: Vector2) -> int:
	for k in 2:
		if p.distance_to(plate_pos(k)) <= PLATE_SIZE + 30.0:
			return k
	return -1


## Where a card lives when it isn't on a plate: its shelf place or its egg.
func home_of(c: Card) -> Vector2:
	var j := shelf.find(c)
	if j >= 0:
		return shelf_pos(j)
	return egg_pos(hatched.find(c))


# ---------------------------------------------------------------- making new critters

## Every mix of two critters' looks (shape, colour, hat), without the two themselves or repeats: the new critters.
static func mixes(a: Dictionary, b: Dictionary) -> Array:
	var la := looks(a)
	var lb := looks(b)
	var out := []
	for mask in 8:
		var m := []
		for t in 3:
			m.append(lb[t] if mask & (1 << t) else la[t])
		if m != la and m != lb and not m in out:
			out.append(m)
	return out


func _hatch() -> void:
	var a: Card = on_plate[0]
	var b: Card = on_plate[1]
	var made := mixes(a.item, b.item)
	# The two critters go home; old hatchlings make room for the new ones (unless one was just fed in).
	for k in 2:
		var c: Card = on_plate[k]
		on_plate[k] = null
		if c in hatched:
			hatched[hatched.find(c)] = null
			c.queue_free()
		else:
			c.target_pos = home_of(c)
			c.target_rot = facing(c.target_pos)
			c.target_scale = CARD_SCALE
	for j in hatched.size():
		if hatched[j] != null and is_instance_valid(hatched[j]):
			hatched[j].queue_free()
		hatched[j] = null
	var w := wish()
	var hit: Card = null
	for j in mini(made.size(), EGG_ANGLES.size()):
		var m: Array = made[j]
		var c := _card(make_critter(m[0], m[1], m[2]), egg_pos(j))
		c.squish(1.0)
		hatched[j] = c
		if m == w:
			hit = c
	hatches += 1
	Sfx.play("tada", 1.1)
	if made.is_empty():
		robot.set_mood("oops", 0.8)   # two critters that look the same: nothing new to make
	elif hit != null:
		hit.glow = 2.0
		granted += 1
		wish_i += 1
		wish_wobble = 1.0
		robot.set_mood("dance", 1.2)
	else:
		robot.set_mood("happy", 0.8)
	_check_won()


func _check_won() -> void:
	var w: Array = lv.get("wishes", [])
	if (w.is_empty() and hatches >= HATCHES_TO_WIN) or (not w.is_empty() and granted >= w.size()):
		_level_won()


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage != "play" or think_in > 0.0:
		return out
	for c in shelf + hatched:
		if c != null and is_instance_valid(c) and not c.tweened:
			out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	idle_time = 0.0
	var was := on_plate.find(c)
	if was >= 0:
		on_plate[was] = null
	var k := plate_at(c.target_pos)
	if k < 0 or think_in > 0.0:
		c.target_pos = home_of(c)
		c.target_rot = facing(c.target_pos)
		c.target_scale = CARD_SCALE
		return
	var old: Card = on_plate[k]
	if old != null and old != c:
		old.target_pos = home_of(old)
		old.target_rot = facing(old.target_pos)
		old.target_scale = CARD_SCALE
	on_plate[k] = c
	c.target_pos = plate_pos(k)
	c.target_rot = facing(c.target_pos)
	c.target_scale = 0.8
	Sfx.play("drop")
	robot.look_at_pos = plate_pos(k)
	if on_plate[0] != null and on_plate[1] != null:
		think_in = THINK_SECONDS
		robot.set_mood("think", THINK_SECONDS)


func _play_progress() -> bool:
	return hatches > 0 or on_plate.any(func(c): return c != null)


func _play_step(delta: float) -> void:
	idle_time += delta
	wish_wobble = maxf(0.0, wish_wobble - delta)
	if think_in > 0.0:
		think_in -= delta
		if think_in <= 0.0:
			think_in = -1.0
			_hatch()
			return
	hint_time += delta
	if idle_time > HINT_AFTER and hint_time > HINT_EVERY:
		hint_time = 0.0
		for c in _helpful_pair():
			c.wobble = 0.8


## Two critters on the table whose mix makes the wish (level 1: any two).
func _helpful_pair() -> Array:
	var all := []
	for c in shelf + hatched:
		if c != null and is_instance_valid(c):
			all.append(c)
	var w := wish()
	for i in all.size():
		for j in range(i + 1, all.size()):
			if w.is_empty() or w in mixes(all[i].item, all[j].item):
				return [all[i], all[j]]
	return []


# ---------------------------------------------------------------- drawing
# The critter hatchery from the map's bubble: critters, and new mixes hatching from eggs, lilac (the map rim,
# c497d6) as the accent. A wooden shelf with a cushion under each critter runs round the edge; straw nests hold
# speckled eggs until a critter hatches, then its broken shell. Each level has its own floor (FLOORS) and its own
# little scatter on it (SCATTER): straw, egg speckles, then tiny stars.

const LILAC := Color("c497d6")
const SHELL := Color("fbf6ea")
const SCATTER := ["straw", "speckles", "stars"]

var _bits := []       # the floor scatter, placed once: [position, turn]


func _draw() -> void:
	var floor_col: Color = FLOORS[(level_no - 1) % FLOORS.size()]
	draw_table(floor_col)
	_draw_scatter(floor_col)
	# The shelf round the edge: a soft wooden band with plank edges and a lilac cushion under each critter.
	draw_arc(CENTRE, SHELF_R, 0, TAU, 128, Color("ead7b8"), 110.0)
	for e in [-1.0, 1.0]:
		draw_arc(CENTRE, SHELF_R + e * 50.0, 0, TAU, 128, Color("dcc5a0"), 4.0)
	for j in SHELF_ANGLES.size():
		var q := shelf_pos(j)
		draw_circle(q + Vector2(0, 4), 46.0, Color(0, 0, 0, 0.06))
		draw_circle(q, 46.0, LILAC.lightened(0.55))
		draw_arc(q, 40.0, 0, TAU, 32, Color(LILAC, 0.35), 3.0)
	# The nests: woven straw, with a speckled egg waiting, or the broken shell a critter hatched from.
	for j in EGG_ANGLES.size():
		var p := egg_pos(j)
		draw_circle(p + Vector2(0, 5), 50.0, Color(0, 0, 0, 0.06))
		draw_circle(p, 50.0, Color("dcbf86"))
		draw_circle(p, 38.0, Color("e2c99a"))
		for k in 14:
			var a := k * TAU / 14.0
			draw_arc(p, 44.0, a, a + 0.38, 5, Color("d2b07a") if k % 2 == 0 else Color("efd9a8"), 6.0)
		if hatched[j] != null:
			_draw_shell(p)
		else:
			_draw_egg(p)
	for k in 2:
		_draw_plate(k)
	if not wish().is_empty():
		for k in 2:
			_draw_wish(k)
	draw_level_dots()
	draw_ripples()


func _draw_scatter(floor_col: Color) -> void:
	if _bits.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 13
		for k in 40:
			_bits.append([CENTRE + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(150.0, 390.0), rng.randf() * TAU])
	var kind: String = SCATTER[(level_no - 1) % SCATTER.size()]
	for b in _bits:
		var q: Vector2 = b[0]
		var a: float = b[1]
		match kind:
			"straw":
				draw_line(q, q + Vector2.from_angle(a) * 14.0, Color("e6cf9c"), 3.0)
			"speckles":
				draw_circle(q, 3.5, Color(LILAC, 0.25))
			_:
				var pts := PackedVector2Array()
				for m in 8:
					pts.append(q + Vector2.from_angle(a + m * PI / 4.0) * (6.0 if m % 2 == 0 else 2.5))
				draw_colored_polygon(pts, Color(floor_col.darkened(0.12), 0.8))


## A whole egg waiting in its nest, upright for the nearest side, with lilac speckles (like the robot, Hatch).
func _draw_egg(p: Vector2) -> void:
	draw_set_transform(p, facing(p), Vector2.ONE)
	Items._ellipse(self, Vector2(0, 4), 21.0, 26.0, Color(0, 0, 0, 0.07))
	Items._ellipse(self, Vector2.ZERO, 21.0, 26.0, SHELL)
	for d in [Vector2(-8, -6), Vector2(7, -12), Vector2(9, 6), Vector2(-6, 12), Vector2(1, -1)]:
		draw_circle(d, 2.6, Color(LILAC, 0.6))
	Items._ellipse(self, Vector2(-8, -11), 4.0, 6.0, Color(1, 1, 1, 0.8), 0.3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The two halves of the broken shell, either side of the nest, with zigzag edges and speckles.
func _draw_shell(p: Vector2) -> void:
	var r := (p - CENTRE).normalized()
	var side := r.orthogonal()
	for sd in [-1.0, 1.0]:
		var q: Vector2 = p + side * 52.0 * sd + r * 16.0
		var pts := PackedVector2Array()
		for k in 9:   # a cup of shell (its round side outwards) ...
			var a := PI * k / 8.0
			pts.append(q + side * (20.0 * cos(a)) + r * (17.0 * sin(a)))
		for k in range(1, 5):   # ... and its zigzag broken edge facing in
			pts.append(q + side * (-20.0 + 8.0 * k) + r * (-5.0 if k % 2 == 1 else 1.0))
		draw_circle(q + Vector2(0, 3) + r * 6.0, 17.0, Color(0, 0, 0, 0.06))
		draw_colored_polygon(pts, SHELL)
		draw_circle(q + r * 8.0 + side * 5.0, 3.0, Color(LILAC, 0.6))
		draw_circle(q + r * 10.0 - side * 7.0, 2.4, Color(LILAC, 0.6))


func _draw_plate(k: int) -> void:
	var p := plate_pos(k)
	draw_circle(p + Vector2(0, 5), PLATE_SIZE + 4.0, Color(0, 0, 0, 0.07))
	draw_circle(p, PLATE_SIZE + 4.0, LILAC)
	draw_circle(p, PLATE_SIZE - 2.0, Color("fbf0dc"))
	draw_arc(p, PLATE_SIZE - 10.0, 0, TAU, 40, Color("efdcc0"), 4.0)
	draw_arc(p, PLATE_SIZE - 6.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.7), 4.0)
	if on_plate[k] == null:
		for j in 16:   # dotted: "put one here"
			var a := j * TAU / 16.0
			draw_arc(p, PLATE_SIZE - 22.0, a, a + TAU / 32.0, 4, Color(LILAC, 0.55), 4.0)
	if think_in > 0.0:
		# A dotted path from each plate into the robot while it thinks.
		for j in 4:
			draw_circle(p.lerp(CENTRE, 0.25 + 0.15 * j), 5.0, Color(LILAC, 0.8))


## The wish: a thought cloud with the critter the robot is asked to make.
func _draw_wish(k: int) -> void:
	var p := wish_pos(k)
	var w := wish()
	var wob := sin(wish_wobble * 20.0) * 0.15 * minf(wish_wobble, 1.0)
	draw_set_transform(p, facing(p) + wob, Vector2.ONE)
	var puffs := [Vector3(-24, 6, 26), Vector3(0, -10, 32), Vector3(26, 4, 26), Vector3(0, 14, 28)]
	for pf in puffs:
		draw_circle(Vector2(pf.x, pf.y + 5.0), pf.z, Color(0, 0, 0, 0.05))
	for pf in puffs:
		draw_circle(Vector2(pf.x, pf.y), pf.z + 3.0, Color(LILAC, 0.45))
	for pf in puffs:
		draw_circle(Vector2(pf.x, pf.y), pf.z, Color("fffaf2"))
	draw_arc(Vector2(-6, -16), 20.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.9), 4.0)
	Things.draw(self, {"kind": w[0], "colour": Color(PAINTS[w[1]]), "size": 1.0}, Vector2(0, 6), 26.0)
	CritterCard.draw_hat(self, w[2], Vector2(0, -14), 0.75)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var toward := (CENTRE - p).normalized()
	for j in 2:
		draw_circle(p + toward * (WISH_SIZE + 8.0 + j * 14.0), 6.0 - j * 2.0, Color("fffaf2"))
