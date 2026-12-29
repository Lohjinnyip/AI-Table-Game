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
##
## Players (docs/PLAYERS-PLAN.md): with 1 player it is laid out as always. With 2 to 4 players each kid gets their own
## part of the shelf, in front of their seat (the shelf critters are shared out evenly), and their own wish cloud in
## front of them, upright for them; the two feeding plates sit in the gaps between the kids (the robot still needs two
## critters, so kids feed it together). A new mix can grant any kid's wish; then that kid's cloud shows the next wish.
## Level 1's tutorial hand drags a critter to a plate.
## Every kid finishes their part (the user, 24 Dec 2026: a level moved on before every kid was done): with 2 to 4
## players the wishes are dealt out evenly, each kid's own in turn in their own cloud (seat_q), and the level ends
## only when every kid's wishes have hatched; in level 1 (no wishes) only when a critter from every kid's part of
## the shelf has been fed to the robot (fed). Each kid's light (Players.draw_part_lights, at their cloud's place:
## lit once their part is done, when their cloud is gone) shows it. Anyone can still help anyone: plates are shared.
##
## Stays put (the user, 24 Dec 2026: small kids reach from their edge to about the middle, so a critter can be
## relayed across, "it will encourage team work"): a critter let go on open table stays there for anyone to pick up
## and carry on (`resting`, the newest RESTING_MAX of them; nudged off the robot, plates, eggs, wish clouds and
## house buttons). Let go near its own shelf place (or egg), or off the table, it goes home. Plates work as before.
##
## Toy play (the user, 28 Dec 2026: "its like cards game instead of like pok pok where they press press and drag things
## around to have an effect"; the trial world for docs/TOY-PLAY-IDEAS.md):
##   Crack the eggs: the robot's new critters come in new eggs that rock gently in the nests. Press, press, press: each
##          tap squashes the egg and cracks it more; the third pops it open and the critter peeks out. Eggs nobody
##          taps open by themselves after EGG_AUTO seconds, one by one, so nobody gets stuck. A wish comes true (the
##          glow and the dance) when its egg opens, and the level ends once every egg is open.
##   Poke a critter: a quick tap makes it hop (Card.toy_poke, shared by every game; the third tap in a row pops).
##   Hatchlings potter: an opened critter hops slowly about its nest now and then.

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
const RESTING_MAX := 6             # critters lying about on the open table at most (the oldest goes home)
const HOME_SNAP := 70.0            # let go this close to its own shelf place (or egg), a critter goes home
# Toy play (see the top): eggs to crack, hatchlings that potter about.
const EGG_TAPS := 3                # taps that crack a new egg open
const EGG_AUTO := 6.0              # seconds after which a new egg nobody tapped opens by itself ...
const EGG_STAGGER := 0.7           # ... one after another
const EGG_TAP_R := 52.0            # how near a nest a tap counts
const EGG_SQUISH := 0.3            # seconds an egg squashes after a tap
const EGG_SCALE := 1.2             # a new egg is a little bigger than the waiting ones
const HOP_R := 24.0                # an opened hatchling potters about this far from its nest ...
const HOP_EVERY := Vector2(2.5, 5.0)   # ... every few seconds (random between these)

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
const WISH_TOP := 6   # the top stage (stage 4, again and again): level 3 with six wishes
## The hatchery's floor, by level (one theme, a different look per level).
const FLOORS := [Color("f4ecd8"), Color("e8eef6"), Color("f6e6ee"), Color("f0f5e6")]   # the last: the top stage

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
var shelf_spots: Array[Vector2] = []   # this level's shelf places (2 to 4 players: shared out by seat)
var plate_angles: Array = PLATE_ANGLES   # degrees
var active: Array = []             # 2 to 4 players: per seat, the index of the wish in its cloud (or -1)
var next_wish := 0                 # (unused since wishes are dealt per seat; kept for old readers)
var seat_q: Array = []             # 2 to 4 players: per seat, its wishes still to come (indexes into lv.wishes)
var fed: Array = []                # 2 to 4 players, level 1: per seat, whether a critter from its part was fed in
var think_in := -1.0
var resting: Array[Card] = []      # critters let go on the open table: they stay, for anyone to carry on
var hatches := 0
var wish_i := 0
var granted := 0
var wish_wobble := 0.0
var idle_time := 0.0
var hint_time := 0.0
# Per nest (by egg place): the new egg's state. A sealed egg holds hatched[j], hidden until it opens.
var sealed: Array[bool] = []
var egg_taps: Array[int] = []
var egg_age: Array[float] = []     # seconds since the egg came (negative: waiting for its turn to open by itself)
var egg_hit: Array[bool] = []      # its critter makes a wish come true
var egg_squish: Array[float] = []
var hop_in: Array[float] = []      # seconds until the hatchling there hops again
var _last_mix := {}                # the last hatching that made something, for the thought bubble: {a, b, made, hit}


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
	resting.clear()
	for t in touches.values():
		t["card"] = null
	think_in = -1.0
	hatches = 0
	wish_i = 0
	granted = 0
	idle_time = 0.0
	hint_time = 0.0
	var n_eggs := EGG_ANGLES.size()
	sealed.resize(n_eggs)
	sealed.fill(false)
	egg_taps.resize(n_eggs)
	egg_taps.fill(0)
	egg_age.resize(n_eggs)
	egg_age.fill(0.0)
	egg_hit.resize(n_eggs)
	egg_hit.fill(false)
	egg_squish.resize(n_eggs)
	egg_squish.fill(0.0)
	hop_in.resize(n_eggs)
	hop_in.fill(1.0)
	_last_mix = {}
	lv =LEVELS[n - 1].duplicate(true) if fixed else make_level(n, _wish_count(n))
	_lay_out()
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
	if Players.count > 1:   # the first wish still waiting in a cloud
		for k in active:
			if k >= 0:
				return w[k]
		return []
	return w[wish_i] if wish_i < w.size() else []


## The wish in seat `s`'s cloud (2 to 4 players), or [].
func wish_of(s: int) -> Array:
	var w: Array = lv.get("wishes", [])
	return w[active[s]] if s < active.size() and active[s] >= 0 else []


## How many wishes level n has: 1 player as always; 2 to 4 players the same share for every kid (about as many in
## all as always, at least one each).
func _wish_count(n: int) -> int:
	var c: int = WISH_TOP if top and n == 3 else WISH_COUNT[n - 1]
	return c if c == 0 or Players.count == 1 else Players.count * maxi(1, roundi(float(c) / Players.count))


## Places for this level: 1 player as always; 2 to 4 players: each kid's part of the shelf, the plates in the gaps
## between the kids, and a wish cloud for each kid.
func _lay_out() -> void:
	shelf_spots.clear()
	var n_shelf: int = lv["shelf"].size()
	active.clear()
	seat_q.clear()
	fed.clear()
	next_wish = 0
	if Players.count == 1:
		plate_angles = PLATE_ANGLES
		for j in n_shelf:
			shelf_spots.append(CENTRE + Vector2.from_angle(deg_to_rad(SHELF_ANGLES[j])) * SHELF_R)
		return
	var share := Players.share(n_shelf)
	for s in Players.count:
		shelf_spots.append_array(_seat_spots(share[s], s))
	match Players.count:
		2: plate_angles = [30.0, 210.0]   # between the nests, one on each kid's side
		3: plate_angles = [30.0, 150.0]   # the gaps beside seat 1 (seats at 90, 210, 330)
		_: plate_angles = [45.0, 225.0]
	var w: Array = lv.get("wishes", [])
	for s in Players.count:   # dealt round the kids: seat s gets wishes s, s + count, ...
		var q := []
		for k in range(s, w.size(), Players.count):
			q.append(k)
		active.append(q.pop_front() if not q.is_empty() else -1)
		seat_q.append(q)
		fed.append(false)


## m shelf places on seat s's part of the shelf, spread evenly and kept clear of the house buttons.
func _seat_spots(m: int, s: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if m <= 0:
		return out
	var sl := Players.slice(s)
	var free := []
	for k in 121:   # candidate angles across the slice, away from its edges and the house buttons
		var a: float = sl.x + (sl.y - sl.x) * (0.1 + 0.8 * k / 120.0)
		var ok := true
		for h in HomeButton.SPOT_ANGLES:
			if absf(angle_difference(a, h)) < 0.26:
				ok = false
		if ok:
			free.append(a)
	for j in m:
		var a: float = free[int((j + 0.5) * free.size() / m)]
		out.append(CENTRE + Vector2.from_angle(a) * SHELF_R)
	return out


## A new level n: a shelf picked from all the critters and paints (hats in level 3), and wishes that are each a mix of
## two shelf critters (mixes(), the same rule the robot hatches by), not on the shelf and all different.
static func make_level(n: int, wish_count := -1) -> Dictionary:
	var want: int = WISH_COUNT[n - 1] if wish_count < 0 else wish_count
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
			if wishes.size() >= want:
				break
			if not kinds_used.has(m[0]):
				kinds_used[m[0]] = true
				wishes.append(m)
		if wishes.size() == want:
			if n == 3:
				wishes.shuffle()
			return {"shelf": shelf_looks, "wishes": wishes}
	return LEVELS[n - 1].duplicate(true)   # never reached in practice: the hand-made level


# ---------------------------------------------------------------- places

func shelf_pos(j: int) -> Vector2:
	if j < shelf_spots.size():
		return shelf_spots[j]
	return CENTRE + Vector2.from_angle(deg_to_rad(SHELF_ANGLES[j])) * SHELF_R


func egg_pos(j: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(EGG_ANGLES[j])) * EGG_R


func plate_pos(k: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(plate_angles[k])) * PLATE_R


## Wish cloud k: with 1 player one of the two beside the robot; with 2 to 4 players seat k's, in front of them.
func wish_pos(k: int) -> Vector2:
	if Players.count > 1 and k < Players.count:
		return CENTRE + Vector2.from_angle(Players.seats[k]) * WISH_R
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
	for c in [a, b]:   # 2 to 4 players: whose part of the shelf (or which side's nest) each critter came from
		var s := Players.seat_of(home_of(c))
		if s < fed.size():
			fed[s] = true
	# The two critters go home; old hatchlings make room for the new ones (unless one was just fed in).
	for k in 2:
		var c: Card = on_plate[k]
		on_plate[k] = null
		if c in hatched:
			hatched[hatched.find(c)] = null
			resting.erase(c)
			c.queue_free()
		else:
			c.target_pos = home_of(c)
			c.target_rot = facing(c.target_pos)
			c.target_scale = CARD_SCALE
	for j in hatched.size():
		if hatched[j] != null and is_instance_valid(hatched[j]):
			resting.erase(hatched[j])
			hatched[j].queue_free()
		hatched[j] = null
	# Each new critter comes in a new egg (hidden in it until the egg is cracked open, or opens by itself). What the
	# robot made, and which wishes it makes come true, is settled now; the glow, the dance and the end of the level
	# wait for the eggs to open.
	var w := wish()
	var hit_seats := []   # 2 to 4 players: the seats whose wish hatched
	var any_hit := false
	var hit_look := []    # the new critter that makes a wish come true, if any
	sealed.fill(false)
	egg_hit.fill(false)
	for j in mini(made.size(), EGG_ANGLES.size()):
		var m: Array = made[j]
		var c := _card(make_critter(m[0], m[1], m[2]), egg_pos(j))
		c.visible = false
		hatched[j] = c
		sealed[j] = true
		egg_taps[j] = 0
		egg_age[j] = -EGG_STAGGER * j
		egg_squish[j] = EGG_SQUISH   # it lands in the nest with a little squash
		if Players.count > 1:
			for s in active.size():
				if not wish_of(s).is_empty() and m == wish_of(s) and not s in hit_seats:
					hit_seats.append(s)
					egg_hit[j] = true
		elif m == w:
			egg_hit[j] = true
		any_hit = any_hit or egg_hit[j]
		if egg_hit[j] and hit_look.is_empty():
			hit_look = m.duplicate()
	if not made.is_empty():   # kept for the thought bubble (the plates are empty again by the time a level is won)
		_last_mix = {"a": looks(a.item), "b": looks(b.item), "made": made.duplicate(true), "hit": hit_look}
	hatches += 1
	goal_reached()   # a hatching: the tutorial hand waits again
	if Players.count > 1:
		for s in hit_seats:   # those kids' clouds show their next wish
			granted += 1
			var q: Array = seat_q[s]
			active[s] = q.pop_front() if not q.is_empty() else -1
		wish_i = granted
	elif any_hit:
		granted += 1
		wish_i += 1
	if made.is_empty():
		Sfx.play("oops")
		robot.set_mood("oops", 0.8)   # two critters that look the same: nothing new to make
		_check_won()
		return
	Sfx.play("drop", 0.8)
	robot.set_mood("happy", 0.8)


## Opens the new egg in nest j: its critter pops out (and a wish it makes comes true). Once every new egg is open, the
## level may be won.
func _open_egg(j: int) -> void:
	if not sealed[j]:
		return
	sealed[j] = false
	egg_taps[j] = 0
	hop_in[j] = randf_range(HOP_EVERY.x, HOP_EVERY.y)
	var c: Card = hatched[j]
	if c != null and is_instance_valid(c):
		c.visible = true
		c.scale = Vector2.ONE * 0.3   # it pops out, growing to its size
		c.squish(1.4)
		if egg_hit[j]:
			c.glow = 2.0
	if egg_hit[j]:
		wish_wobble = 1.0
		robot.set_mood("dance", 1.2)
		Sfx.play("tada", 1.1)
	else:
		Sfx.play("happy", 0.9 + 0.05 * j)
	if not sealed.has(true):
		_check_won()


func _check_won() -> void:
	var w: Array = lv.get("wishes", [])
	if Players.count > 1:
		if (w.is_empty() and hatches >= HATCHES_TO_WIN or not w.is_empty()) and range(Players.count).all(part_done):
			_level_won()
		return
	if (w.is_empty() and hatches >= HATCHES_TO_WIN) or (not w.is_empty() and granted >= w.size()):
		_level_won()


## 2 to 4 players: seat s's part is done (level 1: one of its critters fed in; levels 2 and 3: all its wishes hatched).
func part_done(s: int) -> bool:
	if lv.get("wishes", []).is_empty():
		return s < fed.size() and fed[s]
	return s < active.size() and active[s] < 0 and (seat_q[s] as Array).is_empty()


func part_lights() -> Array:
	return range(Players.count).map(part_done)


# ---------------------------------------------------------------- the robot's thought bubble

const THOUGHT_INK := Color("8a7a6e")
const THOUGHT_PUFFS := [Vector3(-24, 6, 26), Vector3(0, -10, 32), Vector3(26, 4, 26), Vector3(0, 14, 28)]   # _paint_wish's cloud

## The names the robot's lines use (TalkLines slots): level 2, the first wish's paint; level 3, its hat (if any).
func _talk_names() -> Dictionary:
	if top or level_no < 2:
		return {}
	var w := wish()
	if w.is_empty() and not lv.get("wishes", []).is_empty():
		w = lv["wishes"][0]
	if w.size() < 3:
		return {}
	if level_no == 2:
		return {"paint": w[1]}
	return {"hat": "hat_" + w[2]} if w[2] in HATS else {}   # ("none": a bare critter)


## The robot's thought bubble when a level is won (PlayLevel), the critters small, as the game draws them. Level 1:
## the last two critters fed in, a "+", and below them a new one that hatched (on a soft lilac glow: new). Level 2:
## the last wish in a little wish cloud, an arrow, and the critter that hatched for it. Level 3: like level 1, the
## new one the wish with its hat. The top stage: every critter it made for the wishes, round one of its new eggs.
func _talk_thought() -> Callable:
	if top:
		var wishes: Array = lv.get("wishes", []).duplicate(true)
		if wishes.is_empty():
			return Callable()
		return func(ci: CanvasItem, at: Vector2, r: float):
			Stamp.draw(ci, "make new egg 0", Vector2(24, 32), _stamp_paint.bind(_draw_new_egg.bind(0)), at, 0.0,
				Color.WHITE, Vector2.ONE * 0.75)
			var n := wishes.size()
			for i in n:
				_thought_critter(ci, wishes[i], at + Vector2.from_angle(-PI / 2.0 + i * TAU / n) * r * 0.62, 0.27 * r)
	if _last_mix.is_empty():
		return Callable()
	var a: Array = _last_mix["a"]
	var b: Array = _last_mix["b"]
	var made: Array = _last_mix["made"]
	var new: Array = _last_mix["hit"] if not _last_mix["hit"].is_empty() else made[0]
	if _last_mix["hit"].is_empty() and level_no == 3:
		for m in made:   # (a mix with a hat, if there is one)
			if m[2] != "none":
				new = m
				break
	if level_no == 2:
		return func(ci: CanvasItem, at: Vector2, r: float):
			var w := at + Vector2(-0.5, 0.0) * r
			var k := 0.0092 * r   # the game's wish cloud, small
			for pf in THOUGHT_PUFFS:
				ci.draw_circle(w + Vector2(pf.x, pf.y) * k, (pf.z + 3.0) * k, Color(LILAC, 0.45))
			for pf in THOUGHT_PUFFS:
				ci.draw_circle(w + Vector2(pf.x, pf.y) * k, pf.z * k, Color("fffaf2"))
			_thought_critter(ci, new, w + Vector2(0.0, 0.04) * r, 0.27 * r)
			_thought_arrow(ci, at + Vector2(0.02, 0.0) * r, at + Vector2(0.2, 0.0) * r)
			ci.draw_circle(at + Vector2(0.58, 0.0) * r, 0.4 * r, Color(LILAC, 0.25))
			_thought_critter(ci, new, at + Vector2(0.58, 0.0) * r, 0.34 * r)
	return func(ci: CanvasItem, at: Vector2, r: float):
		_thought_critter(ci, a, at + Vector2(-0.52, -0.42) * r, 0.3 * r)
		var p := at + Vector2(0.0, -0.42) * r   # a "+"
		ci.draw_line(p - Vector2(0.09 * r, 0), p + Vector2(0.09 * r, 0), THOUGHT_INK, 3.0)
		ci.draw_line(p - Vector2(0, 0.09 * r), p + Vector2(0, 0.09 * r), THOUGHT_INK, 3.0)
		_thought_critter(ci, b, at + Vector2(0.52, -0.42) * r, 0.3 * r)
		_thought_arrow(ci, at + Vector2(0.0, -0.24) * r, at + Vector2(0.0, -0.02) * r)
		ci.draw_circle(at + Vector2(0.0, 0.5) * r, 0.4 * r, Color(LILAC, 0.25))
		_thought_critter(ci, new, at + Vector2(0.0, 0.5) * r, 0.34 * r)


## Critter `look` ([kind, paint, hat]) at `at`, `s` its size, as one picture (Stamp; made the first time it shows,
## as the level is won).
func _thought_critter(ci: CanvasItem, look: Array, at: Vector2, s: float) -> void:
	Stamp.draw(ci, "make thought %s %s %s %.1f" % [look[0], look[1], look[2], s], Vector2(1.4, 1.5) * s,
		_paint_thought_critter.bind(look, s), at)


## The critter as the shelf's cards show it (Things.draw and its hat on top), centred on (0, 0).
func _paint_thought_critter(ci: CanvasItem, look: Array, s: float) -> void:
	var y := 0.2 * s if look[2] != "none" else 0.0
	Things.draw(ci, {"kind": look[0], "colour": Color(PAINTS[look[1]]), "size": 1.0}, Vector2(0, y), s)
	CritterCard.draw_hat(ci, look[2], Vector2(0, y - 0.72 * s), 0.024 * s)


static func _thought_arrow(ci: CanvasItem, a: Vector2, b: Vector2) -> void:
	var d := (b - a).normalized()
	ci.draw_line(a, b, THOUGHT_INK, 3.0)
	ci.draw_line(b, b - d.rotated(0.6) * 7.0, THOUGHT_INK, 3.0)
	ci.draw_line(b, b - d.rotated(-0.6) * 7.0, THOUGHT_INK, 3.0)


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage != "play" or think_in > 0.0:
		return out
	for c in shelf + hatched:
		if c != null and is_instance_valid(c) and not c.tweened and c.visible:   # (one still in its egg is hidden)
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
	resting.erase(c)
	var k := plate_at(c.target_pos)
	if k < 0 or think_in > 0.0:
		_let_go(c)
		return
	var old: Card = on_plate[k]
	if old != null and old != c:
		_go_home(old)
	on_plate[k] = c
	goal_reached()   # a critter on a plate: the tutorial hand waits again
	c.target_pos = plate_pos(k)
	c.target_rot = facing(c.target_pos)
	c.target_scale = 0.8
	Sfx.play("drop")
	robot.look_at_pos = plate_pos(k)
	if on_plate[0] != null and on_plate[1] != null:
		think_in = THINK_SECONDS
		robot.set_mood("think", THINK_SECONDS)


## A critter let go off the plates: near its home (or off the table) it goes home; anywhere else it stays put.
func _let_go(c: Card) -> void:
	var p := c.target_pos
	if p.distance_to(home_of(c)) <= HOME_SNAP or p.distance_to(CENTRE) > TABLE_R - 30.0:
		_go_home(c)
		return
	c.target_pos = clear_spot(p)
	c.target_rot = facing(c.target_pos)
	c.target_scale = CARD_SCALE
	resting.append(c)
	while resting.size() > RESTING_MAX:
		var o: Card = resting.pop_front()
		if is_instance_valid(o):
			_go_home(o)


func _go_home(c: Card) -> void:
	resting.erase(c)
	c.target_pos = home_of(c)
	c.target_rot = facing(c.target_pos)
	c.target_scale = CARD_SCALE


## The spots a resting critter keeps off: [centre, how far], the robot, plates, eggs, wish clouds and house buttons.
func keep_off() -> Array:
	var half := Card.SIZE * CARD_SCALE * 0.5
	var out := [[CENTRE, Robot.BODY_R * robot.scale.x + half + 10.0]]
	for k in 2:
		out.append([plate_pos(k), PLATE_SIZE + half + 6.0])
	for j in EGG_ANGLES.size():
		out.append([egg_pos(j), 40.0 + half])
	for k in (Players.count if Players.count > 1 else WISH_ANGLES.size()):
		out.append([wish_pos(k), WISH_SIZE + half])
	for a in HomeButton.SPOT_ANGLES:
		out.append([CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R + half + 6.0])
	return out


## The nearest spot to p that is on the table and clear of keep_off(): p itself if it is clear, else the first clear
## spot on rings round it, 8 px further out each ring.
func clear_spot(p: Vector2) -> Vector2:
	var spots := keep_off()
	var edge := TABLE_R - Card.SIZE * CARD_SCALE * 0.75
	var ok := func(q: Vector2) -> bool:
		if q.distance_to(CENTRE) > edge:
			return false
		for o in spots:
			if q.distance_to(o[0]) < o[1]:
				return false
		return true
	if ok.call(p):
		return p
	for ring in range(1, 80):
		var best := Vector2.INF
		for k in 32:
			var q := p + Vector2.from_angle(TAU * k / 32.0) * (8.0 * ring)
			if ok.call(q) and (best == Vector2.INF or q.distance_to(CENTRE) < best.distance_to(CENTRE)):
				best = q   # of the clear spots this far away, the one nearest the middle (easiest to reach)
		if best != Vector2.INF:
			return best
	return p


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
	_step_eggs(delta)
	if stage != "play":   # the last egg opened and the level was won
		return
	_step_hatchlings(delta)
	hint_time += delta
	if idle_time > HINT_AFTER and hint_time > HINT_EVERY:
		hint_time = 0.0
		for c in _helpful_pair():
			c.wobble = 0.8


## New eggs: their squash after a tap wears off, and one nobody opened opens by itself after EGG_AUTO seconds.
func _step_eggs(delta: float) -> void:
	for j in sealed.size():
		egg_squish[j] = maxf(0.0, egg_squish[j] - delta)
		if sealed[j]:
			egg_age[j] += delta
			if egg_age[j] >= EGG_AUTO:
				_open_egg(j)
				if stage != "play":
					return


## Opened hatchlings in their nests hop slowly to another spot near it now and then (not while held, fed or resting
## somewhere else).
func _step_hatchlings(delta: float) -> void:
	for j in hatched.size():
		var c: Card = hatched[j]
		if c == null or sealed[j] or not is_instance_valid(c) or c.lifted or c.tweened or c in on_plate or c in resting:
			continue
		if c.target_pos.distance_to(egg_pos(j)) > HOP_R + 1.0:   # on its way home from somewhere else
			continue
		hop_in[j] -= delta
		if hop_in[j] <= 0.0:
			hop_in[j] = randf_range(HOP_EVERY.x, HOP_EVERY.y)
			c.follow = 3.0   # a slow, soft hop (picking it up sets its own speed again)
			c.target_pos = egg_pos(j) + Vector2.from_angle(randf() * TAU) * randf_range(8.0, HOP_R)
			c.squish(0.6)


## A tap on a new egg: it squashes and cracks a little more; the EGG_TAPS-th tap opens it.
func _play_tap(p: Vector2) -> bool:
	for j in sealed.size():
		if sealed[j] and p.distance_to(egg_pos(j)) <= EGG_TAP_R:
			egg_taps[j] += 1
			egg_squish[j] = EGG_SQUISH
			idle_time = 0.0
			if egg_taps[j] >= EGG_TAPS:
				_open_egg(j)
			else:
				Sfx.play("poke", 0.85 + 0.15 * egg_taps[j])
			return true
	return false


## The guided round (BeltLevel.GUIDE_QUIET) shows putting two critters on the plates and, once the robot has hatched
## them, cracking the eggs; the next pair the kids pick themselves, with a hint after 10 s.
func _guide_taught() -> bool:
	return hatches > 0 and not sealed.has(true)


## The tutorial hand (level 1): drag a critter that isn't on a plate to an empty plate. Nothing while the robot thinks
## or a critter is held.
func _tutorial_move() -> Dictionary:
	if stage != "play" or think_in > 0.0 or _any_held():
		return {}
	var e := sealed.find(true)   # a new egg first: tap it (press, press, press)
	if e >= 0:
		return {"at": egg_pos(e), "taps": EGG_TAPS}
	var k := on_plate.find(null)
	if k < 0:
		return {}
	var free := _grabbable().filter(func(c): return not c in on_plate)
	if free.is_empty():
		return {}
	var c: Card = free[0]
	for p in _helpful_pair():   # one of a pair that makes something new
		if p in free:
			c = p
			break
	return {"from": c.position, "to": plate_pos(k), "card": c, "carry": _tut_critter.bind(c)}


## A faded copy of critter `c` for the tutorial hand to carry (a plain duplicate() would lose its looks).
func _tut_critter(c: Card) -> Node2D:
	var g := CritterCard.new()
	g.item = c.item
	g.scale = c.scale
	g.rotation = c.rotation
	return g


## Two critters on the table whose mix makes the wish (level 1: any two).
func _helpful_pair() -> Array:
	var all := []
	for c in shelf + hatched:
		if c != null and is_instance_valid(c):
			all.append(c)
	var w := wish()
	if w.is_empty() and Players.count > 1:   # level 1: critters from kids not yet fed in come first
		var fresh := all.filter(func(c): return not part_done(Players.seat_of(home_of(c))))
		all = fresh + all.filter(func(c): return not c in fresh)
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


## The still scenery, drawn once per look (BeltLevel.scenery): the floor and its scatter, the shelf and its
## cushions, the empty straw nests and the two plates.
func _paint_scenery() -> void:
	var floor_col: Color = FLOORS[look_index(FLOORS.size())]
	draw_table(floor_col)
	_draw_scatter(floor_col)
	# The shelf round the edge: a soft wooden band with plank edges and a lilac cushion under each critter.
	cv.draw_arc(CENTRE, SHELF_R, 0, TAU, 128, Color("ead7b8"), 110.0)
	for e in [-1.0, 1.0]:
		cv.draw_arc(CENTRE, SHELF_R + e * 50.0, 0, TAU, 128, Color("dcc5a0"), 4.0)
	var cushions: Array = shelf_spots if Players.count > 1 else range(SHELF_ANGLES.size()).map(
		func(j): return CENTRE + Vector2.from_angle(deg_to_rad(SHELF_ANGLES[j])) * SHELF_R)
	for q in cushions:
		cv.draw_circle(q + Vector2(0, 4), 46.0, Color(0, 0, 0, 0.06))
		cv.draw_circle(q, 46.0, LILAC.lightened(0.55))
		cv.draw_arc(q, 40.0, 0, TAU, 32, Color(LILAC, 0.35), 3.0)
	# The nests: woven straw (the egg or broken shell in each is drawn live, in _draw: it changes when one hatches).
	for j in EGG_ANGLES.size():
		var p := egg_pos(j)
		cv.draw_circle(p + Vector2(0, 5), 50.0, Color(0, 0, 0, 0.06))
		cv.draw_circle(p, 50.0, Color("dcbf86"))
		cv.draw_circle(p, 38.0, Color("e2c99a"))
		for k in 14:
			var a := k * TAU / 14.0
			cv.draw_arc(p, 44.0, a, a + 0.38, 5, Color("d2b07a") if k % 2 == 0 else Color("efd9a8"), 6.0)
	for k in 2:
		_draw_plate(k)


## The scenery also follows the shelf places: with 2 to 4 players each kid's cushions sit on their part of the shelf,
## laid out when a level starts (a copy, so a change shows as a new key). (The kids' part lights go on during play,
## so they are drawn live: see _draw.)
func _scenery_key() -> Array:
	return super() + [shelf_spots.duplicate(), plate_angles.duplicate()]


## What moves, every frame, over the scenery: the eggs and shells, the plates' marks, the wish clouds, the level
## dots and ripples. Eggs, shells, plate dots and wish clouds are each one picture a frame (Stamp).
func _draw() -> void:
	# Each kid's light at their cloud's place, first (it was the last thing in the scenery): hidden under the cloud
	# while a wish waits, lit once their part is done. Live stamps, not scenery, as it changes during play.
	Players.stamp_part_lights(cv, part_lights(), WISH_R)
	# Nothing still is drawn over these, and they don't reach the next nest or a plate, so they can sit on top.
	_make_new_eggs()
	for j in EGG_ANGLES.size():
		var p := egg_pos(j)
		if hatched[j] != null and sealed[j]:
			# A new egg: it rocks slowly (something is inside), squashes when tapped, and cracks more with each tap.
			var rock := sin(time * 1.6 + j * 1.3) * 0.07
			var sq := egg_squish[j] / EGG_SQUISH
			var sz := Vector2(1.0 + 0.14 * sq, 1.0 - 0.14 * sq) * EGG_SCALE
			Stamp.draw(cv, "make new egg %d" % mini(egg_taps[j], EGG_TAPS - 1), Vector2(24, 32),
				_stamp_paint.bind(_draw_new_egg.bind(egg_taps[j])), p, facing(p) + rock, Color.WHITE, sz)
		elif hatched[j] != null:
			stamp("make shell %d" % j, Vector2(86, 86), _draw_shell.bind(p, Vector2.ZERO), p)
		else:
			stamp("make egg", Vector2(24, 32), _draw_egg, p, facing(p))
	for k in 2:
		_draw_plate_marks(k)
	if Players.count > 1:
		for s in active.size():
			if not wish_of(s).is_empty():
				_draw_wish(s, wish_of(s))
	elif not wish().is_empty():
		for k in 2:
			_draw_wish(k, wish())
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
				cv.draw_line(q, q + Vector2.from_angle(a) * 14.0, Color("e6cf9c"), 3.0)
			"speckles":
				cv.draw_circle(q, 3.5, Color(LILAC, 0.25))
			_:
				var pts := PackedVector2Array()
				for m in 8:
					pts.append(q + Vector2.from_angle(a + m * PI / 4.0) * (6.0 if m % 2 == 0 else 2.5))
				cv.draw_colored_polygon(pts, Color(floor_col.darkened(0.12), 0.8))


## A whole egg waiting in its nest, centred on (0, 0) upright, with lilac speckles (like the robot, Hatch).
func _draw_egg() -> void:
	Items._ellipse(cv, Vector2(0, 4), 21.0, 26.0, Color(0, 0, 0, 0.07))
	Items._ellipse(cv, Vector2.ZERO, 21.0, 26.0, SHELL)
	for d in [Vector2(-8, -6), Vector2(7, -12), Vector2(9, 6), Vector2(-6, 12), Vector2(1, -1)]:
		cv.draw_circle(d, 2.6, Color(LILAC, 0.6))
	Items._ellipse(cv, Vector2(-8, -11), 4.0, 6.0, Color(1, 1, 1, 0.8), 0.3)


## The new eggs' pictures (one for each crack stage) are made when the level first draws, and kept: making one the
## moment an egg is tapped would be a hitch on the table. Drawn see-through while being made (nothing shows).
func _make_new_eggs() -> void:
	for k in EGG_TAPS:
		var key := "make new egg %d" % k
		if not Stamp.has(key):
			Stamp.keep(key)
			Stamp.draw(cv, key, Vector2(24, 32), _stamp_paint.bind(_draw_new_egg.bind(k)), Vector2.ZERO, 0.0,
				Color(1, 1, 1, 0))


const NEW_SHELL := Color("eedcf5")   # the robot's new eggs: a little lilac, so they read as new
const CRACK := Color("a8875f")

## A new egg from the robot, centred on (0, 0) upright, with `cracks` cracks (0 to EGG_TAPS - 1).
func _draw_new_egg(cracks: int) -> void:
	Items._ellipse(cv, Vector2(0, 4), 21.0, 26.0, Color(0, 0, 0, 0.08))
	Items._ellipse(cv, Vector2.ZERO, 21.0, 26.0, NEW_SHELL)
	for d in [Vector2(-9, -8), Vector2(8, -13), Vector2(10, 8), Vector2(-7, 13), Vector2(2, 2)]:
		cv.draw_circle(d, 2.8, Color(LILAC, 0.75))
	Items._ellipse(cv, Vector2(-8, -11), 4.0, 6.0, Color(1, 1, 1, 0.85), 0.3)
	if cracks >= 1:
		cv.draw_polyline(PackedVector2Array([Vector2(-17, -3), Vector2(-9, -8), Vector2(-2, -2), Vector2(5, -9),
			Vector2(12, -4), Vector2(18, -7)]), CRACK, 2.5)
	if cracks >= 2:
		cv.draw_polyline(PackedVector2Array([Vector2(-18, 7), Vector2(-10, 3), Vector2(-3, 9), Vector2(4, 3),
			Vector2(11, 9), Vector2(19, 5)]), CRACK, 2.5)
		cv.draw_line(Vector2(-2, -2), Vector2(-3, 9), CRACK, 2.0)


## The two halves of the broken shell, either side of the nest at p, with zigzag edges and speckles, drawn round
## `at` (the nest's place, or (0, 0) in a stamp).
func _draw_shell(p: Vector2, at: Vector2) -> void:
	var r := (p - CENTRE).normalized()
	var side := r.orthogonal()
	for sd in [-1.0, 1.0]:
		var q: Vector2 = at + side * 52.0 * sd + r * 16.0
		var pts := PackedVector2Array()
		for k in 9:   # a cup of shell (its round side outwards) ...
			var a := PI * k / 8.0
			pts.append(q + side * (20.0 * cos(a)) + r * (17.0 * sin(a)))
		for k in range(1, 5):   # ... and its zigzag broken edge facing in
			pts.append(q + side * (-20.0 + 8.0 * k) + r * (-5.0 if k % 2 == 1 else 1.0))
		cv.draw_circle(q + Vector2(0, 3) + r * 6.0, 17.0, Color(0, 0, 0, 0.06))
		cv.draw_colored_polygon(pts, SHELL)
		cv.draw_circle(q + r * 8.0 + side * 5.0, 3.0, Color(LILAC, 0.6))
		cv.draw_circle(q + r * 10.0 - side * 7.0, 2.4, Color(LILAC, 0.6))


## Plate k itself, part of the still scenery (its marks are drawn live, by _draw_plate_marks).
func _draw_plate(k: int) -> void:
	var p := plate_pos(k)
	cv.draw_circle(p + Vector2(0, 5), PLATE_SIZE + 4.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(p, PLATE_SIZE + 4.0, LILAC)
	cv.draw_circle(p, PLATE_SIZE - 2.0, Color("fbf0dc"))
	cv.draw_arc(p, PLATE_SIZE - 10.0, 0, TAU, 40, Color("efdcc0"), 4.0)
	cv.draw_arc(p, PLATE_SIZE - 6.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.7), 4.0)


## What changes on plate k during play: its dotted ring while it's empty, and the path into the robot while it thinks.
func _draw_plate_marks(k: int) -> void:
	var p := plate_pos(k)
	if on_plate[k] == null:   # dotted: "put one here" (one picture a frame, Stamp)
		stamp("make plate dots", Vector2.ONE * (PLATE_SIZE - 18.0), _paint_plate_dots, p)
	if think_in > 0.0:
		# A dotted path from each plate into the robot while it thinks (one picture, laid along the path).
		stamp("make think path", Vector2(PLATE_R * 0.225 + 5.0, 5.0), _paint_think_path, p.lerp(CENTRE, 0.475),
			(CENTRE - p).angle())


func _paint_plate_dots() -> void:
	for j in 16:
		var a := j * TAU / 16.0
		cv.draw_arc(Vector2.ZERO, PLATE_SIZE - 22.0, a, a + TAU / 32.0, 4, Color(LILAC, 0.55), 4.0)


## The four dots of the path from a plate into the robot, along +x, centred on the path's middle.
func _paint_think_path() -> void:
	for j in 4:
		cv.draw_circle(Vector2(PLATE_R * (0.25 + 0.15 * j - 0.475), 0), 5.0, Color(LILAC, 0.8))


## The wish: a thought cloud with the critter the robot is asked to make.
func _draw_wish(k: int, w: Array) -> void:
	var p := wish_pos(k)
	var wob := sin(wish_wobble * 20.0) * 0.15 * minf(wish_wobble, 1.0)
	stamp("make wish %s %s %s" % w, Vector2(60, 54), _paint_wish.bind(w), p, facing(p) + wob)   # one picture (Stamp)
	var toward := (CENTRE - p).normalized()
	if Players.count > 1:
		toward = toward.rotated(0.5)   # beside the level dots, which sit above and below the robot
	for j in 2:
		cv.draw_circle(p + toward * (WISH_SIZE + 8.0 + j * 14.0), 6.0 - j * 2.0, Color("fffaf2"))


## The wish cloud w, centred on (0, 0) upright.
func _paint_wish(w: Array) -> void:
	var puffs := [Vector3(-24, 6, 26), Vector3(0, -10, 32), Vector3(26, 4, 26), Vector3(0, 14, 28)]
	for pf in puffs:
		cv.draw_circle(Vector2(pf.x, pf.y + 5.0), pf.z, Color(0, 0, 0, 0.05))
	for pf in puffs:
		cv.draw_circle(Vector2(pf.x, pf.y), pf.z + 3.0, Color(LILAC, 0.45))
	for pf in puffs:
		cv.draw_circle(Vector2(pf.x, pf.y), pf.z, Color("fffaf2"))
	cv.draw_arc(Vector2(-6, -16), 20.0, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.9), 4.0)
	Things.draw(cv, {"kind": w[0], "colour": Color(PAINTS[w[1]]), "size": 1.0}, Vector2(0, 6), 26.0)
	CritterCard.draw_hat(cv, w[2], Vector2(0, -14), 0.75)
