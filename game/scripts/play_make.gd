extends "res://scripts/game_make.gd"
## World 13, "Make a critter", as a play space (docs/PLAY-SPACES.md; the worked example is level_shop_play.gd).
## AI idea: generative AI makes new things, but only out of what it has seen.
##
## No levels and nothing to finish. The hatchery is open from the start and never closes:
##   Play:   critters sit on the shelf round the edge. Put any two on the robot's plates and it thinks, then eggs come
##           in the nests: every new mix of the two (shape, colour, hat), never a copy. Tap an egg three times to crack
##           it (or it opens by itself). Hatched critters hop when tapped and can be fed back in, or left on the table.
##   Wish:   the robot's thought cloud (WishCloud) shows a critter that isn't on the shelf ("can we make this one?") and
##           a dot for each part of it (shape, colour, and later its hat). A dot fills once the robot has SEEN that part
##           (a critter with it was fed in). Feed it the right two and the wish hatches at once. Once every dot is
##           full the robot makes it by itself (from what it has seen, visibly: a dotted path to a nest, a new egg).
##           With only some dots, after a quiet while it tries anyway and gets it wrong (right shape, wrong colour...):
##           "Hmm. I haven't seen that yet." Kids fix it by showing it the missing part, and then it can make it.
##   Grows:  each wish come true: a dance, the robot's lesson, Team.star(), a new look (morning, sky, blossom, meadow,
##           sunset), and the first three times a new toy out of a gift box: paint pots (drop a critter in: it comes
##           out that colour, a new example to show the robot), a hat stand (drop one on a peg: it wears that hat) and
##           a playground (hatched critters dropped there stay, hop about, and hop together when one is poked).
##           Wishes go: mixes of two, then a colour only the paint pots have, then hats, then a random mix of kinds.
## Never stuck: the shelf always holds every shape and colour the wish needs, or the pots and pegs do; a shelf critter
## that is painted or wears a hat is replaced on the shelf at once; and once the robot has seen every part it makes
## the wish by itself. The hint hand shows the first round (two critters to the plates, crack the egg), then hints
## only after PLAY_HINT_AFTER seconds with no progress and a quiet table.
## Pictures: every critter's card for this wish (each shape on the table in each colour on the table or in the pots),
## its wish cloud in each dot state, the eggs, toys and paths are made as the space opens or the next wish is picked
## (when a wish comes true, a stage change). Hats are drawn on the cards live (CritterCard), so a hat makes no picture.


## A shelf critter whose card picture leaves the hat out of its key (CritterCard draws the hat on top, live), so each
## shape and colour is one picture whatever it wears, made early (see _early_for).
class PlayCritter extends "res://scripts/critter_card.gd":
	func _pic() -> Dictionary:
		return {"kind": item["kind"], "colour": item.get("plain_colour", item["colour"]),
			"size": item.get("plain_size", 1.0)}

	func _look() -> Variant:
		var l: Array = super()
		l.append(str(item.get("hat", "none")))
		return l


const TALK_KEY := "play_make"
const LINES := {
	"goal": [
		{"en": "Can we make this new one?", "ms": "Boleh kita buat yang baru ini?", "zh": "我们能做出这只新的吗？"},
		{"en": "Can I make a new critter?", "ms": "Boleh saya buat makhluk baru?", "zh": "我能做一只新的小怪物吗？"},
		{"en": "What can I make from yours?", "ms": "Apa saya boleh buat daripada makhluk kamu?", "zh": "用你的小怪物我能做什么？"}],
	"lesson": [
		{"en": "Now I know. It came from yours.", "ms": "Sekarang saya tahu. Ia datang daripada makhluk kamu.", "zh": "现在我知道了，它来自你的小怪物。"},
		{"en": "I made it from what I saw.", "ms": "Saya buat daripada apa yang saya nampak.", "zh": "我用我见过的做出来了。"},
		{"en": "I only mix what I've seen.", "ms": "Saya cuma campur apa yang saya nampak.", "zh": "我只会把见过的混在一起。"}],
	"miss": [
		{"en": "Hmm. I haven't seen that yet.", "ms": "Hmm. Saya belum nampak itu.", "zh": "嗯，我还没见过那个。"},
		{"en": "I can only use what I've seen.", "ms": "Saya cuma boleh guna apa yang saya nampak.", "zh": "我只能用我见过的。"},
		{"en": "Hmm. Can you show me that one?", "ms": "Hmm. Boleh kamu tunjuk yang itu?", "zh": "嗯，你能给我看看那个吗？"}],
}

const NESTS := 6
const N_SHELF := 6
const SHELF_FIRST := 45.0          # degrees: the shelf places, 60 apart from here (30 clear of the house buttons)
const TOYS: Array[String] = ["pots", "hats", "park"]
const TOY_RING := 338.0            # the toys stand on the floor, in gaps between the nests ...
const TOY_SIZE := 60.0             # ... each within this far of its middle (inside the shelf's inner edge, 400)
## Pots and pegs: three in a little triangle (in the toy's own frame, upright for the nearest edge).
const OPT_AT := [Vector2(-29, 16), Vector2(29, 16), Vector2(0, -28)]
const OPT_HIT := 32.0
const PARK_R := 56.0
const PARK_MAX := 4
const PARK_SCALE := 0.45
const PARK_SLOTS := [Vector2(-22, -20), Vector2(22, -20), Vector2(-22, 22), Vector2(22, 22)]
const GIFT_R := 44.0
const CLOUD_R := 205.0             # 2 to 4 players: each kid's wish cloud, this far from the middle toward them
const FLIP_HALF := Vector2(66, 78) * WishCloud.SCALE
const CLOUD_CLEAR := 88.0          # how far round its middle a wish cloud keeps things off (for laying out the floor)
const CHEER_SECONDS := 2.6
const PLAY_HINT_AFTER := 20.0
const TRY_AFTER := 5.0             # quiet seconds before the robot tries a wish it has only partly seen
const MAKE_AFTER := 1.5            # ... and before it makes one it has fully seen
const LOOSE_MAX := 6               # painted or hatted critters out on the table at most (the oldest goes)
const SHELL_KEY := "play make shell"
const PATH_HALF := Vector2(100, 7)
const PATH_FROM := Robot.BODY_R + 10.0
const POT_HALF := Vector2(33, 33)
const TOY_K := 0.95                # pots and pegs are drawn this much bigger than their shapes below
const PEG_HALF := Vector2(31, 43)
const PARK_HALF := Vector2(72, 72)
const GIFT_HALF := Vector2(44, 44)
## The hatchery's looks, one more each wish: morning hatchery, sky nursery, blossom, meadow, sunset.
const LOOKS := [
	{"floor": Color("f4ecd8"), "wood": Color("ead7b8"), "cushion": Color("e9d6f0"), "bits": "straw"},
	{"floor": Color("e6eef7"), "wood": Color("e3d3bb"), "cushion": Color("d3e4f4"), "bits": "dots"},
	{"floor": Color("f8e6ee"), "wood": Color("efd6c4"), "cushion": Color("f6d0dd"), "bits": "petals"},
	{"floor": Color("eef5e2"), "wood": Color("dfd0b0"), "cushion": Color("d6eac4"), "bits": "grass"},
	{"floor": Color("f8e7d4"), "wood": Color("e8cda8"), "cushion": Color("f7d9bd"), "bits": "stars"},
]

var grow := 0                      # wishes come true this visit
var play := "play"                 # "play", or "cheer" while a wish comes true
var want: Array = []               # the wish: [kind, paint, hat]
var wish_type := "mix"
var last_type := ""
var deal := {}                     # this wish: {shelf: [[kind, paint, hat]...], wish, type, pots}
var next_deal := {}
var pot_paints: Array = []
var toys := {}                     # toy -> {"in": 0..1 popping in}
var toy_spots: Array = []          # degrees, one per toy (TOYS order)
var gift_wobble := [0.0, 0.0, 0.0]
var opt_bump := {"pots": [0.0, 0.0, 0.0], "hats": [0.0, 0.0, 0.0]}
var nest_wobble := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var park: Array = []               # critters in the playground
var loose: Array = []              # critters with no home (painted, hatted, or out of a nest that was needed)
var nest_off := 30.0
var seen: Array = []               # per part (kind, paint, hat): value -> the look that showed it to the robot
var seen_v := 0
var tried_v := -1
var dots_was := 0
var calm := 0.0                    # seconds since anything was fed, laid or hatched
var cheer_t := 0.0
var cloud_pop := -1.0
var cloud_bump := 0.0
var cloud_in := 1.0
var robot_think := -1.0
var robot_nest := -1
var robot_look: Array = []
var robot_from: Array = []
var robot_makes := 0
var misses := 0
var wishes_done := 0
var egg_miss: Array[bool] = []
var egg_from: Array = []
var _kept_looks := {}              # "kind paint" -> true: card pictures kept for this or an earlier wish
var _cloud_keys: Array = []


func _ready() -> void:
	TalkLines.add(TALK_KEY, LINES)
	super()
	if Players.count > 1:
		talk.r = 320.0   # out past the kids' wish clouds


func restart() -> void:
	grow = 0
	last_type = ""
	want = []
	toys.clear()
	for c in park + loose:
		if _ok(c):
			_unhand(c)
			c.queue_free()
	park.clear()
	loose.clear()
	look = 0
	wishes_done = 0
	robot_makes = 0
	misses = 0
	super()


static func _ok(c) -> bool:
	return c != null and is_instance_valid(c) and not (c as Node).is_queued_for_deletion()


# ---------------------------------------------------------------- opening, layout

func _start_level(_n: int) -> void:
	stage = "play"
	play = "play"
	phase_time = 0.0
	cheer_t = 0.0
	cloud_pop = -1.0
	cloud_in = 0.0
	for c in shelf + hatched + loose + park + resting:
		if _ok(c):
			_unhand(c)
			c.queue_free()
	shelf.clear()
	loose.clear()
	park.clear()
	resting.clear()
	hatched.clear()
	hatched.resize(NESTS)
	on_plate = [null, null]
	for t in touches.values():
		t["card"] = null
	think_in = -1.0
	robot_think = -1.0
	hatches = 0
	_last_mix = {}
	_reset_eggs()
	_lay_out_play()
	_apply_deal(_deal(grow))
	_early_static()
	_early_for(deal)
	goal_at = time


func _reset_eggs() -> void:
	sealed.resize(NESTS)
	sealed.fill(false)
	egg_taps.resize(NESTS)
	egg_taps.fill(0)
	egg_age.resize(NESTS)
	egg_age.fill(0.0)
	egg_hit.resize(NESTS)
	egg_hit.fill(false)
	egg_squish.resize(NESTS)
	egg_squish.fill(0.0)
	hop_in.resize(NESTS)
	hop_in.fill(1.0)
	egg_miss.resize(NESTS)
	egg_miss.fill(false)
	egg_from.resize(NESTS)
	egg_from.fill([])


## Plates in the gaps between the kids, the critters round the shelf, and on the floor the nests and, in gaps between
## the nests, the toys: the nests turned so that both they and three gaps keep clear of the plates and wish clouds.
func _lay_out_play() -> void:
	match Players.count:
		1, 2: plate_angles = [0.0, 180.0]
		3: plate_angles = [30.0, 150.0]
		_: plate_angles = [45.0, 225.0]
	shelf_spots.clear()
	for k in N_SHELF:
		shelf_spots.append(_ring(SHELF_FIRST + 60.0 * k, SHELF_R))
	var best_s := -INF
	for off in range(0, 60, 3):
		var s := INF   # how clear the nests are
		for j in NESTS:
			var p := _ring(off + 60.0 * j, EGG_R)
			for k in 2:
				s = minf(s, p.distance_to(plate_pos(k)) - 50.0 - PLATE_SIZE - 4.0)
			for i in _cloud_count():
				s = minf(s, p.distance_to(cloud_pos(i)) - 50.0 - CLOUD_CLEAR)
		var gaps := []   # how clear each gap between two nests is
		for j in NESTS:
			var a := float(off) + 30.0 + 60.0 * j
			var p := _ring(a, TOY_RING)
			var g := INF
			for k in 2:
				g = minf(g, p.distance_to(plate_pos(k)) - TOY_SIZE - PLATE_SIZE - 4.0)
			for i in _cloud_count():
				g = minf(g, p.distance_to(cloud_pos(i)) - TOY_SIZE - CLOUD_CLEAR)
			gaps.append([g, fmod(a, 360.0)])
		gaps.sort_custom(func(x, y): return x[0] > y[0])
		var sc := minf(s, gaps[TOYS.size() - 1][0])
		if sc > best_s + 0.01:
			best_s = sc
			nest_off = off
			toy_spots = gaps.slice(0, TOYS.size()).map(func(x): return x[1])
	# The first toy (the pots) the nearest kid 1, then the next.
	var seat: float = Players.seats[0]
	toy_spots.sort_custom(func(x, y): return absf(angle_difference(deg_to_rad(x), seat)) \
		< absf(angle_difference(deg_to_rad(y), seat)))


func _ring(deg: float, r: float) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(deg)) * r


func egg_pos(j: int) -> Vector2:
	return _ring(nest_off + 60.0 * j, EGG_R)


func _cloud_count() -> int:
	return Players.count


## Wish cloud i: with 1 player over the robot (WishCloud.AT); with 2 to 4, one in front of each kid, upright for them.
func cloud_pos(i: int) -> Vector2:
	if Players.count == 1:
		return CENTRE + WishCloud.AT
	return CENTRE + Vector2.from_angle(Players.seats[i]) * CLOUD_R


func _cloud_rot(i: int) -> float:
	return 0.0 if Players.count == 1 else Players.facing(i)


func toy_pos(name: String) -> Vector2:
	return _ring(toy_spots[TOYS.find(name)], TOY_RING)


## Pot or peg o (0..2) of toy `name`, in a little triangle.
func opt_pos(name: String, o: int) -> Vector2:
	var at := toy_pos(name)
	return at + (OPT_AT[o] as Vector2).rotated(facing(at))


func park_slot(i: int) -> Vector2:
	var at := toy_pos("park")
	return at + (PARK_SLOTS[i % PARK_SLOTS.size()] as Vector2).rotated(facing(at))


# ---------------------------------------------------------------- the wishes and their shelves

func _wish_type(g: int) -> String:
	match g:
		0, 1:
			return "mix"
		2:
			return "paint"
		3:
			return "hat"
	var opts := ["mix", "paint", "hat"]
	if g >= 5:
		opts.append("paint_hat")
	opts.erase(last_type)
	return opts[randi() % opts.size()]


static func _it(l: Array) -> Dictionary:
	return {"kind": l[0], "paint": l[1], "hat": l[2]}


## The wish for wish number g and its shelf: five critters (four shapes, four colours), the wish (never on the shelf
## or in the playground, never the last one) and the pots' paints. What the wish needs is always on the shelf or in
## the pots and pegs: "mix" is a mix of two shelf critters; "paint" needs a colour only the pots have; "hat" a hat a
## shelf critter wears or the stand has; "paint_hat" both.
func _deal(g: int) -> Dictionary:
	var type := _wish_type(g)
	var park_looks := []
	for c in park:
		if _ok(c):
			park_looks.append(looks(c.item))
	var crit: Array = Things.SETS["critters"]
	for tries in 400:
		var kinds := crit.duplicate()
		kinds.shuffle()
		var paints: Array = PAINTS.keys()
		paints.shuffle()
		var sh := []
		for j in 4:
			sh.append([kinds[j], paints[j], "none"])
		while sh.size() < N_SHELF:   # and two more: a shelf shape in another shelf colour
			var extra := [kinds[randi() % 4], paints[randi() % 4], "none"]
			if not extra in sh:
				sh.append(extra)
		sh.shuffle()
		var spare: Array = paints.slice(4)   # colours not on the shelf
		var hat: String = HATS[randi() % HATS.size()]
		if g >= 2 and type != "hat" and randf() < 0.6:   # (the stand is here: one shelf critter wears a hat)
			sh[randi() % sh.size()][2] = HATS[randi() % HATS.size()]
		var w := []
		var pots := []
		match type:
			"mix":
				var can := []
				for i in sh.size():
					for j in range(i + 1, sh.size()):
						for m in mixes(_it(sh[i]), _it(sh[j])):
							if m[2] == "none" and not m in sh and not m in can:
								can.append(m)
				if can.is_empty():
					continue
				w = can[randi() % can.size()]
			"paint":
				w = [sh[randi() % sh.size()][0], spare[randi() % spare.size()], "none"]
				pots = [w[1]]
			"hat":
				if randf() < 0.5:   # a shelf critter wears it: the robot can mix it onto another
					var i := randi() % sh.size()
					sh[i][2] = hat
					var j := (i + 1 + randi() % (sh.size() - 1)) % sh.size()
					var can := mixes(_it(sh[i]), _it(sh[j])).filter(func(m): return m[2] == hat and not m in sh)
					if can.is_empty():
						continue
					w = can[randi() % can.size()]
				else:   # only the hat stand has it
					w = [sh[randi() % sh.size()][0], sh[randi() % sh.size()][1], hat]
			"paint_hat":
				w = [sh[randi() % sh.size()][0], spare[randi() % spare.size()], hat]
				pots = [w[1]]
		if w.is_empty() or w in sh or w in park_looks or w == want:
			continue
		if g >= 1:   # the pots: three colours, at least one not on the shelf
			if pots.is_empty():
				pots.append(spare[randi() % spare.size()])
			var rest: Array = PAINTS.keys().filter(func(p): return not p in pots)
			rest.shuffle()
			while pots.size() < 3:
				pots.append(rest.pop_back())
			pots.shuffle()
		return {"shelf": sh, "wish": w, "type": type, "pots": pots}
	var keys: Array = PAINTS.keys()
	return {"shelf": [[crit[0], keys[0], "none"], [crit[1], keys[1], "none"], [crit[2], keys[2], "none"],
		[crit[3], keys[3], "none"], [crit[0], keys[3], "none"], [crit[2], keys[0], "none"]], "wish": [crit[1], keys[2], "none"], "type": "mix",
		"pots": keys.slice(3, 6) if g >= 1 else []}


func _apply_deal(d: Dictionary) -> void:
	deal = d
	want = (d["wish"] as Array).duplicate()
	wish_type = d["type"]
	last_type = wish_type
	pot_paints = (d["pots"] as Array).duplicate()
	shelf.clear()
	for j in (d["shelf"] as Array).size():
		shelf.append(_card(_shelf_item(j), shelf_pos(j)))
	seen = [{}, {}, {"none": []}]
	seen_v = 0
	tried_v = -1
	dots_was = 0
	calm = 0.0


func _shelf_item(j: int) -> Dictionary:
	var s: Array = deal["shelf"][j]
	return make_critter(s[0], s[1], s[2])


func wish() -> Array:
	return want


## The parts of the wish that count (shape and colour; its hat too if it has one).
func _parts() -> Array:
	return [0, 1, 2] if want.size() > 2 and want[2] != "none" else [0, 1]


## How many of the wish's parts the robot has seen (its cloud's filled dots).
func dots() -> int:
	var n := 0
	for i in _parts():
		if (seen[i] as Dictionary).has(want[i]):
			n += 1
	return n


func _card(item: Dictionary, at: Vector2) -> Card:
	var c := PlayCritter.new()
	c.item = item
	c.position = at
	c.target_pos = at
	c.snap_rotation(facing(at))
	c.scale = Vector2.ONE * 0.1
	c.target_scale = CARD_SCALE
	add_child(c)
	return c


func _tut_critter(c: Card) -> Node2D:
	var g := PlayCritter.new()
	g.item = c.item
	g.scale = c.scale
	g.rotation = c.rotation
	return g


# ---------------------------------------------------------------- pictures made early

func _early_static() -> void:
	var pics := []
	for k in EGG_TAPS:
		pics.append(["make new egg %d" % k, Vector2(24, 32), _draw_new_egg.bind(k)])
	pics.append(["make egg", Vector2(24, 32), _draw_egg])
	pics.append([SHELL_KEY, Vector2(86, 86), _draw_shell.bind(CENTRE + Vector2(0, 100), Vector2.ZERO)])
	pics.append(["make plate dots", Vector2.ONE * (PLATE_SIZE - 18.0), _paint_plate_dots])
	pics.append(["make think path", Vector2(PLATE_R * 0.225 + 5.0, 5.0), _paint_think_path])
	pics.append(["play make path", PATH_HALF, _paint_robot_path])
	pics.append(["play make gift", GIFT_HALF, _paint_gift])
	for p in PAINTS:
		pics.append(["play make pot " + p, POT_HALF, _paint_paint_pot.bind(p)])
	for h in HATS:
		pics.append(["play make peg " + h, PEG_HALF, _paint_peg.bind(h)])
	pics.append(["play make park", PARK_HALF, _paint_park])
	early_pics(pics)


## The looks wish `d` can bring: every shape on its shelf (and in the playground) in every colour on its shelf, in its
## pots and in the playground. Mixing, painting and the robot's own making never leave this set.
func _closure(d: Dictionary) -> Dictionary:
	var kinds := {}
	var paints := {}
	for s in d["shelf"]:
		kinds[s[0]] = true
		paints[s[1]] = true
	for p in d["pots"]:
		paints[p] = true
	for c in park:
		if _ok(c):
			kinds[c.item["kind"]] = true
			paints[c.item["paint"]] = true
	var out := {}
	for k in kinds:
		for p in paints:
			out[k + " " + p] = [k, p]
	return out


## Every card wish `d` can bring, and its cloud in each dot state, made now (as it opens or the last wish came true).
func _early_for(d: Dictionary) -> void:
	var cards := []
	var all := _closure(d)
	for key in all:
		_kept_looks[key] = true
		var c := PlayCritter.new()
		c.item = make_critter(all[key][0], all[key][1], "none")
		cards.append(c)
	early_cards(cards)
	var w: Array = d["wish"]
	var total := 3 if w[2] != "none" else 2
	var pics := []
	for n in total + 1:
		var key := _cloud_key(w, n)
		if not key in _cloud_keys:
			_cloud_keys.append(key)
		pics.append([key, _cloud_half(), _paint_cloud.bind(w, n, total)])
	early_pics(pics)


## After a wish: card and cloud pictures no longer needed (not this wish's, on no critter on the table) stop being
## kept, so they are freed after a while unused.
func _unkeep_old() -> void:
	var need := _closure(deal)
	for c in shelf + hatched + park + loose + resting:
		if _ok(c):
			need[c.item["kind"] + " " + c.item["paint"]] = true
	for key in _kept_looks.keys():
		if need.has(key):
			continue
		_kept_looks.erase(key)
		var parts: PackedStringArray = key.split(" ")
		var c := PlayCritter.new()
		c.item = make_critter(parts[0], parts[1], "none")
		for k in c._premake_keys():
			Stamp._keep.erase(k)
		c.free()
	var total := _parts().size()
	var now := []
	for n in total + 1:
		now.append(_cloud_key(want, n))
	for key in _cloud_keys:
		if not key in now:
			Stamp._keep.erase(key)
	_cloud_keys = now


# ---------------------------------------------------------------- feeding the robot, and what hatches

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in shelf + hatched + park + loose:
		if _ok(c) and not c.tweened and c.visible:
			if think_in > 0.0 and c in on_plate:
				continue
			out.append(c)
	return out


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	idle_time = 0.0
	var was := on_plate.find(c)
	if was >= 0:
		on_plate[was] = null
	resting.erase(c)
	var p := c.target_pos
	var k := plate_at(p)
	if k >= 0 and think_in <= 0.0 and play == "play":
		_to_plate(c, k)
		return
	var st := _station_at(p)
	if not st.is_empty():
		_dress(c, st[0], st[1])
		return
	if toys.has("park") and p.distance_to(toy_pos("park")) <= PARK_R + 12.0:
		_to_park(c)
		return
	_let_go(c)


func _to_plate(c: Card, k: int) -> void:
	var old = on_plate[k]
	if _ok(old) and old != c:
		_go_home(old)
	on_plate[k] = c
	goal_at = time
	c.target_pos = plate_pos(k)
	c.target_rot = facing(c.target_pos)
	c.target_scale = 0.8
	Sfx.play("drop")
	robot.look_at_pos = plate_pos(k)
	if _ok(on_plate[0]) and _ok(on_plate[1]):
		think_in = THINK_SECONDS
		calm = 0.0
		robot.set_mood("think", THINK_SECONDS)


func _let_go(c: Card) -> void:
	var p := c.target_pos
	if c in park:   # taken out of the playground: it stays out on the table
		park.erase(c)
		_reslot_park()
		_add_loose(c)
	if c in loose:
		var rest := clear_spot(p)
		c.set_meta("rest", rest)
		c.target_pos = rest
		c.target_rot = facing(rest)
		c.target_scale = CARD_SCALE
		return
	super(c)


func _go_home(c: Card) -> void:
	resting.erase(c)
	c.target_pos = home_of(c)
	if c in park:
		c.target_rot = facing(toy_pos("park"))
		c.target_scale = PARK_SCALE
	else:
		c.target_rot = facing(c.target_pos)
		c.target_scale = CARD_SCALE


func home_of(c: Card) -> Vector2:
	var j := shelf.find(c)
	if j >= 0:
		return shelf_pos(j)
	j = hatched.find(c)
	if j >= 0:
		return egg_pos(j)
	j = park.find(c)
	if j >= 0:
		return park_slot(j)
	return c.get_meta("rest", c.position)


func _add_loose(c: Card) -> void:
	if c in loose:
		return
	loose.append(c)
	while loose.size() > LOOSE_MAX:   # the oldest wanders off (not one being fed or held)
		var o = _first(loose, func(x): return not x in on_plate and not x.lifted and x != c)
		if o == c or o in on_plate or o.lifted:
			break
		_fade(o)


## Takes critter c off its home: a shelf critter is replaced on the shelf at once (so the shelf never runs short), a
## hatchling leaves its nest.
func _take_off_home(c: Card) -> void:
	var j := shelf.find(c)
	if j >= 0:
		shelf[j] = _card(_shelf_item(j), shelf_pos(j))
	j = hatched.find(c)
	if j >= 0:
		hatched[j] = null
	resting.erase(c)
	loose.erase(c)
	if c in park:
		park.erase(c)
		_reslot_park()


## The hint hand lets go of critter c (it is about to be freed; the hand would still read it).
func _unhand(c) -> void:
	if hand != null and is_same(hand.move.get("card"), c):
		hand.move.erase("card")
		hand.showing = false


## A critter fades away (it wandered off), freed when gone.
func _fade(c) -> void:
	if not _ok(c):
		return
	for t in touches.values():
		if is_same(t["card"], c):
			t["card"] = null
	var k := on_plate.find(c)
	if k >= 0:
		on_plate[k] = null
	resting.erase(c)
	loose.erase(c)
	park.erase(c)
	var j := hatched.find(c)
	if j >= 0:
		hatched[j] = null
	j = shelf.find(c)
	if j >= 0:
		shelf[j] = null
	_unhand(c)
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.35)
	tw.tween_callback(c.queue_free)


## The robot has seen this critter: each of its parts it hadn't seen is remembered (and a wish dot may fill).
func _see(item: Dictionary) -> void:
	var l := looks(item)
	for i in 3:
		var d: Dictionary = seen[i]
		if not d.has(l[i]):
			d[l[i]] = l
			seen_v += 1
	var now := dots()
	if now > dots_was:
		dots_was = now
		cloud_bump = 1.0
		goal_at = time
		Sfx.play("sparkle", 1.1)


## The robot made something of the two critters on the plates: each new mix comes in a new egg (in the emptiest
## nests), the two go home, and every part of them is seen.
func _hatch() -> void:
	var a = on_plate[0]
	var b = on_plate[1]
	on_plate = [null, null]
	if not _ok(a) or not _ok(b):
		for c in [a, b]:
			if _ok(c):
				_go_home(c)
		return
	var made := mixes(a.item, b.item)
	_see(a.item)
	_see(b.item)
	hatches += 1
	calm = 0.0
	var from := [looks(a.item), looks(b.item)]
	var ns := _pick_nests(made.size(), true)
	for k in ns.size():
		_clear_nest(ns[k], [a, b])
		_lay_egg(ns[k], made[k], from, -EGG_STAGGER * k)
	for c in [a, b]:
		if _ok(c):
			_go_home(c)
	if made.is_empty():
		robot.set_mood("oops", 0.8)   # two that look the same: nothing new to make
		return
	Sfx.play("drop", 0.8)
	robot.set_mood("happy", 0.8)


## n nests for new eggs: empty ones first, then ones whose hatchling is home, then ones whose hatchling is out, then
## (if `sealed_too`) ones with an egg still closed.
func _pick_nests(n: int, sealed_too: bool) -> Array:
	var order := []
	for j in NESTS:
		var c = hatched[j]
		var rank := 0
		if not _ok(c):
			rank = 0
		elif sealed[j]:
			rank = 3
		elif c.target_pos.distance_to(egg_pos(j)) <= HOP_R + 2.0 and not c in on_plate:
			rank = 1
		else:
			rank = 2
		if rank == 3 and not sealed_too:
			continue
		order.append([rank, j])
	order.sort_custom(func(x, y): return x[0] < y[0] or (x[0] == y[0] and x[1] < y[1]))
	var out := []
	for o in order.slice(0, n):
		out.append(o[1])
	return out


## Nest j makes room: a closed egg opens first; a hatchling at home wanders off; one that is out (being fed, held,
## or lying about) stays out on the table, with no home.
func _clear_nest(j: int, keep_out: Array) -> void:
	if sealed[j]:
		_open_egg(j)
	var o = hatched[j]
	hatched[j] = null
	sealed[j] = false
	if not _ok(o):
		return
	if o in keep_out or o in on_plate or o.lifted or o in resting or o.target_pos.distance_to(egg_pos(j)) > HOP_R + 2.0:
		resting.erase(o)
		o.set_meta("rest", clear_spot(o.target_pos))
		_add_loose(o)
	else:
		_fade(o)


func _lay_egg(j: int, look: Array, from: Array, age: float) -> void:
	var c := _card(make_critter(look[0], look[1], look[2]), egg_pos(j))
	c.visible = false
	hatched[j] = c
	sealed[j] = true
	egg_taps[j] = 0
	egg_age[j] = age
	egg_squish[j] = EGG_SQUISH
	egg_hit[j] = look == want and play == "play"
	egg_miss[j] = false
	egg_from[j] = from


## A new egg opens: its critter pops out. The wish: the party. A wrong try of the robot's: "oops", and its cloud wobbles.
func _open_egg(j: int) -> void:
	if not sealed[j]:
		return
	sealed[j] = false
	egg_taps[j] = 0
	hop_in[j] = randf_range(HOP_EVERY.x, HOP_EVERY.y)
	calm = 0.0
	var c = hatched[j]
	if _ok(c):
		c.visible = true
		c.scale = Vector2.ONE * 0.3
		c.squish(1.4)
	if egg_hit[j] and play == "play" and _ok(c) and looks(c.item) == want:
		c.glow = 2.5
		_cheer(egg_from[j])
	elif egg_miss[j] and play == "play":
		misses += 1
		robot.set_mood("oops", 1.2)
		wish_wobble = 1.0
		talk_part(TALK_KEY, "miss")
	else:
		Sfx.play("happy", 0.9 + 0.05 * j)
	egg_hit[j] = false
	egg_miss[j] = false


# ---------------------------------------------------------------- the robot, on its own

## The robot uses what it has seen: with every part of the wish seen it makes it; with only some, once things are
## quiet, it tries anyway (once for each new thing seen) and gets it wrong.
func _robot_turn() -> void:
	if robot_think > 0.0 or think_in > 0.0 or sealed.has(true):
		return
	var total := _parts().size()
	var d := dots()
	if d >= total and calm >= MAKE_AFTER:
		_robot_start(want.duplicate())
	elif d >= 1 and d < total and seen_v != tried_v and calm >= TRY_AFTER and not _ok(on_plate[0]) \
			and not _ok(on_plate[1]) and not _any_held():
		tried_v = seen_v
		_robot_start(_guess())


## Its best try from what it has seen: the wish's parts it knows, and for each it doesn't, one it does know.
func _guess() -> Array:
	var g := []
	for i in 3:
		var d: Dictionary = seen[i]
		if d.has(want[i]):
			g.append(want[i])
		else:
			var ks := d.keys()
			ks.sort()
			g.append(ks[0])
	return g


func _robot_start(look: Array) -> void:
	var ns := _pick_nests(1, false)
	if ns.is_empty():
		return
	robot_nest = ns[0]
	robot_look = look
	robot_from = []
	for i in _parts():
		var l = (seen[i] as Dictionary).get(want[i], [])
		if not (l as Array).is_empty() and not l in robot_from:
			robot_from.append(l)
	robot_think = THINK_SECONDS
	calm = 0.0
	robot.set_mood("think", THINK_SECONDS)
	robot.look_at_pos = egg_pos(robot_nest)


func _robot_lay() -> void:
	if play != "play":
		return
	_clear_nest(robot_nest, [])
	_lay_egg(robot_nest, robot_look, robot_from, 0.0)
	egg_miss[robot_nest] = robot_look != want
	robot_makes += 1
	calm = 0.0
	Sfx.play("pop", 1.1)


# ---------------------------------------------------------------- toys

func _station_at(p: Vector2) -> Array:
	for name in ["pots", "hats"]:
		if not toys.has(name):
			continue
		var best := -1
		for o in 3:
			if p.distance_to(opt_pos(name, o)) <= OPT_HIT + 8.0 and (best < 0 or
					p.distance_to(opt_pos(name, o)) < p.distance_to(opt_pos(name, best))):
				best = o
		if best >= 0:
			return [name, best]
	return []


## A critter dropped in a paint pot comes out that colour; on a peg it wears that hat (the same hat again: it's off).
## A new example to show the robot. A shelf critter's place is filled again at once.
func _dress(c: Card, name: String, o: int) -> void:
	var l := looks(c.item)
	if name == "pots":
		l[1] = pot_paints[o]
	else:
		l[2] = HATS[o] if l[2] != HATS[o] else "none"
	opt_bump[name][o] = 1.0
	goal_at = time
	_take_off_home(c)
	c.item = make_critter(l[0], l[1], l[2])
	_add_loose(c)
	var rest := floor_spot(opt_pos(name, o))
	c.set_meta("rest", rest)
	c.target_pos = rest
	c.target_rot = facing(rest)
	c.target_scale = CARD_SCALE
	c.glow = 1.2
	c.squish(1.3)
	Sfx.play("splash" if name == "pots" else "pop")


func _to_park(c: Card) -> void:
	if c in park:   # poked or nudged inside: they all hop together
		_go_home(c)
		_park_hop()
		return
	_take_off_home(c)
	park.append(c)
	while park.size() > PARK_MAX:
		_fade(park[0])
	_reslot_park()
	goal_at = time
	Sfx.play("happy", 1.1)


func _reslot_park() -> void:
	for i in park.size():
		var c = park[i]
		if _ok(c) and not c in on_plate and not c.lifted:
			c.target_pos = park_slot(i)
			c.target_rot = facing(toy_pos("park"))
			c.target_scale = PARK_SCALE


func _park_hop() -> void:
	for i in park.size():
		var c = park[i]
		if _ok(c) and not c.lifted and not c in on_plate:
			c.follow = 4.0
			c.target_pos = park_slot(i) + Vector2.from_angle(randf() * TAU) * 10.0
			c.squish(1.1)
			c.set_meta("hop", randf_range(2.0, 4.0))
	Sfx.play("boop", 1.3)


func _step_park(delta: float) -> void:
	for i in park.size():
		var c = park[i]
		if not _ok(c) or c.lifted or c.tweened or c in on_plate:
			continue
		var slot := park_slot(i)
		if c.target_pos.distance_to(slot) > 16.0:
			continue
		var t: float = c.get_meta("hop", randf_range(1.0, 3.0)) - delta
		if t <= 0.0:
			t = randf_range(2.5, 5.0)
			c.follow = 3.0
			c.target_pos = slot + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 10.0)
			c.squish(0.6)
		c.set_meta("hop", t)


# ---------------------------------------------------------------- a wish comes true, and the hatchery grows

func _cheer(from: Array) -> void:
	play = "cheer"
	cheer_t = 0.0
	cloud_pop = 0.0
	wishes_done += 1
	for k in 2:   # nothing more is fed in during the party
		if _ok(on_plate[k]):
			_go_home(on_plate[k])
		on_plate[k] = null
	think_in = -1.0
	robot_think = -1.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	goal_at = time
	_last_mix = {"from": from, "made": want.duplicate()}
	talk_lesson(TALK_KEY, _talk_thought())
	next_deal = _deal(grow + 1)
	_early_for(next_deal)   # (a stage change: the next wish's pictures are made now, during the party)


func _grow() -> void:
	grow += 1
	if grow <= TOYS.size():
		toys[TOYS[grow - 1]] = {"in": 0.0}
		gift_wobble[grow - 1] = 0.0
		Sfx.play("pop")
	look = grow if grow < LOOKS.size() else 1 + (look + randi() % (LOOKS.size() - 2)) % (LOOKS.size() - 1)
	# Everything but the playground wanders off; a new shelf comes.
	for c in shelf + hatched + loose + resting:
		if _ok(c) and not c in park:
			_fade(c)
	for c in park:
		if _ok(c):
			_go_home(c)
	shelf.clear()
	hatched.clear()
	hatched.resize(NESTS)
	loose.clear()
	resting.clear()
	on_plate = [null, null]
	_reset_eggs()
	var d := next_deal if not next_deal.is_empty() else _deal(grow)
	next_deal = {}
	_apply_deal(d)
	_early_for(deal)   # (anything the playground changed since the party; the rest is made already)
	_unkeep_old()
	play = "play"
	robot.celebrate = false
	cloud_pop = -1.0
	cloud_in = 0.0
	cheer_t = 0.0
	Sfx.play("sparkle")
	for part in ["goal", "lesson", "miss"]:
		talked.erase(TALK_KEY + " " + part)
	_talk_start()
	goal_at = time


# ---------------------------------------------------------------- play, step by step

func _play_step(delta: float) -> void:
	idle_time += delta
	calm += delta
	wish_wobble = maxf(0.0, wish_wobble - delta)
	cloud_bump = maxf(0.0, cloud_bump - delta * 2.0)
	cloud_in = minf(1.0, cloud_in + delta / 0.5)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	for i in 3:
		gift_wobble[i] = maxf(0.0, gift_wobble[i] - delta)
	for j in NESTS:
		nest_wobble[j] = maxf(0.0, nest_wobble[j] - delta)
	for name in opt_bump:
		for o in 3:
			opt_bump[name][o] = maxf(0.0, opt_bump[name][o] - delta * 2.0)
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	if think_in > 0.0:
		think_in -= delta
		if think_in <= 0.0:
			think_in = -1.0
			_hatch()
	if robot_think > 0.0:
		robot_think -= delta
		if robot_think <= 0.0:
			robot_think = -1.0
			_robot_lay()
	_step_eggs(delta)
	_step_hatchlings(delta)
	_step_park(delta)
	match play:
		"play":
			_robot_turn()
		"cheer":
			cheer_t += delta
			if cheer_t > CHEER_SECONDS and not talk.reading():
				_grow()


## Taps: a new egg (press, press, press), an empty nest's egg wobbles, a gift box rattles, a pot or peg bobs, the
## playground's critters hop.
func _play_tap(p: Vector2) -> bool:
	if super(p):
		return true
	for j in NESTS:
		if not _ok(hatched[j]) and p.distance_to(egg_pos(j)) <= EGG_TAP_R:
			nest_wobble[j] = 0.6
			Sfx.play("tink", 1.2)
			return true
	for i in TOYS.size():
		var name: String = TOYS[i]
		var at := toy_pos(name)
		if not toys.has(name):
			if p.distance_to(at) <= GIFT_R:
				gift_wobble[i] = 0.8
				Sfx.play("bonk", 1.3)
				return true
			continue
		if name == "park":
			if p.distance_to(at) <= PARK_R:
				_park_hop()
				return true
			continue
		var near := [0, 1, 2]
		near.sort_custom(func(x, y): return p.distance_to(opt_pos(name, x)) < p.distance_to(opt_pos(name, y)))
		for o in near:
			if p.distance_to(opt_pos(name, o)) <= OPT_HIT:
				opt_bump[name][o] = 1.0
				Sfx.play("plip" if name == "pots" else "boop", 1.0 + 0.1 * o)
				return true
	return false


func _check_won() -> void:
	pass


func _play_progress() -> bool:
	return grow > 0 or hatches > 0 or on_plate.any(func(c): return c != null) or not loose.is_empty()


func keep_off() -> Array:
	var half := Card.SIZE * CARD_SCALE * 0.5
	var out := [[CENTRE, Robot.BODY_R * robot.scale.x + half + 10.0]]
	for k in 2:
		out.append([plate_pos(k), PLATE_SIZE + half + 6.0])
	for j in NESTS:
		out.append([egg_pos(j), 54.0 + half])
	for i in _cloud_count():
		out.append([cloud_pos(i), CLOUD_CLEAR - 10.0 + half])
	for name in TOYS:
		out.append([toy_pos(name), TOY_SIZE + half])
	for q in shelf_spots:
		out.append([q, half * 1.6])
	for a in HomeButton.SPOT_ANGLES:
		out.append([CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R + half + 6.0])
	return out


## Like clear_spot, but on the floor (inside the shelf), for a critter coming out of a toy: the nearest clear spot to p.
func floor_spot(p: Vector2) -> Vector2:
	var spots := keep_off()
	var edge := SHELF_R - 55.0 - Card.SIZE * CARD_SCALE * 0.5
	for ring in range(0, 80):
		var best := Vector2.INF
		for k in (1 if ring == 0 else 32):
			var q := p + Vector2.from_angle(TAU * k / 32.0) * (8.0 * ring)
			if q.distance_to(CENTRE) > edge or spots.any(func(o): return q.distance_to(o[0]) < o[1]):
				continue
			if best == Vector2.INF or q.distance_to(p) < best.distance_to(p):
				best = q
		if best != Vector2.INF:
			return best
	return clear_spot(p)


# ---------------------------------------------------------------- the guide

func _hand_ready() -> bool:
	return play == "play"


func _tutorial_move() -> Dictionary:
	if play != "play" or think_in > 0.0 or robot_think > 0.0 or _any_held():
		return {}
	if _guide_taught() and time - goal_at < PLAY_HINT_AFTER:
		return {}
	var e := sealed.find(true)
	if e >= 0:
		return {"at": egg_pos(e), "taps": EGG_TAPS}
	var step := next_step()
	if step.is_empty():
		return {}
	var c: Card = step[0]
	return {"from": c.position, "to": step[1], "card": c, "carry": _tut_critter.bind(c)}


## The next helpful move toward the wish: [critter, where to]. Two that make it, to the plates; else a colour or hat
## the table lacks, from the pots or pegs; else a critter showing a part the robot hasn't seen, to a plate.
func next_step() -> Array:
	var all := _grabbable()
	for i in all.size():
		for j in range(i + 1, all.size()):
			if want in mixes(all[i].item, all[j].item):
				return _to_plate_step([all[i], all[j]])
	var free := all.filter(func(c): return not c in on_plate)
	if free.is_empty():
		return []
	if not all.any(func(c): return c.item["paint"] == want[1]) and toys.has("pots") and want[1] in pot_paints:
		var c = _first(free, func(x): return x.item["kind"] == want[0])
		return [c, opt_pos("pots", pot_paints.find(want[1]))]
	if want[2] != "none" and not all.any(func(c): return c.item["hat"] == want[2]) and toys.has("hats"):
		var c = _first(free, func(x): return x.item["paint"] == want[1])
		return [c, opt_pos("hats", HATS.find(want[2]))]
	var useful := []
	for i in _parts():
		if (seen[i] as Dictionary).has(want[i]):
			continue
		for c in all:
			if looks(c.item)[i] == want[i] and not c in useful:
				useful.append(c)
				break
	if useful.is_empty():
		return []
	if useful.size() < 2:
		for c in free:
			if not c in useful:
				useful.append(c)
				break
	return _to_plate_step(useful.slice(0, 2))


static func _first(arr: Array, pred: Callable):
	for x in arr:
		if pred.call(x):
			return x
	return arr[0]


## One move putting `pair` on the plates: a plate holding something else is used first (it goes home), then an empty one.
func _to_plate_step(pair: Array) -> Array:
	var target := -1
	for k in 2:
		if _ok(on_plate[k]) and not on_plate[k] in pair:
			target = k
	if target < 0:
		target = on_plate.find(null)
	if target < 0:
		return []
	for c in pair:
		if not c in on_plate:
			return [c, plate_pos(target)]
	return []


# ---------------------------------------------------------------- the robot's lines

func talk_key() -> String:
	return TALK_KEY


func _talk_names() -> Dictionary:
	return {}


func _talk_start() -> void:
	talk_pictures(TALK_KEY, {}, [], ["miss"])
	talk_goal(TALK_KEY)


## The lesson's thought: the critters that showed the robot what it needed, a "+" between them, an arrow, and the new
## one it made from them on a lilac glow.
func _talk_thought() -> Callable:
	if _last_mix.is_empty():
		return Callable()
	var from: Array = (_last_mix["from"] as Array).slice(0, 3)
	var made: Array = _last_mix["made"]
	if from.is_empty():
		return Callable()
	return func(ci: CanvasItem, at: Vector2, r: float):
		var n := from.size()
		var gap := 0.62 if n == 3 else 1.04
		var s := 0.24 if n == 3 else 0.3
		for i in n:
			_thought_critter(ci, from[i], at + Vector2((i - (n - 1) / 2.0) * gap, -0.42) * r, s * r)
			if i > 0:
				var p := at + Vector2((i - 0.5 - (n - 1) / 2.0) * gap, -0.42) * r
				ci.draw_line(p - Vector2(0.07 * r, 0), p + Vector2(0.07 * r, 0), THOUGHT_INK, 3.0)
				ci.draw_line(p - Vector2(0, 0.07 * r), p + Vector2(0, 0.07 * r), THOUGHT_INK, 3.0)
		_thought_arrow(ci, at + Vector2(0.0, -0.22) * r, at + Vector2(0.0, -0.02) * r)
		ci.draw_circle(at + Vector2(0.0, 0.5) * r, 0.4 * r, Color(LILAC, 0.25))
		_thought_critter(ci, made, at + Vector2(0.0, 0.5) * r, 0.34 * r)


# ---------------------------------------------------------------- drawing

func _scenery_key() -> Array:
	return super() + [nest_off, toy_spots.duplicate()]


func _paint_scenery() -> void:
	var lk: Dictionary = LOOKS[look % LOOKS.size()]
	var floor_col: Color = lk["floor"]
	var wood: Color = lk["wood"]
	var cushion: Color = lk["cushion"]
	draw_table(floor_col)
	_draw_bits(lk["bits"], floor_col)
	cv.draw_arc(CENTRE, SHELF_R, 0, TAU, 128, wood, 110.0)
	for e in [-1.0, 1.0]:
		cv.draw_arc(CENTRE, SHELF_R + e * 50.0, 0, TAU, 128, wood.darkened(0.08), 4.0)
	for q in shelf_spots:
		cv.draw_circle(q + Vector2(0, 4), 46.0, Color(0, 0, 0, 0.06))
		cv.draw_circle(q, 46.0, cushion)
		cv.draw_arc(q, 40.0, 0, TAU, 32, Color(LILAC, 0.35), 3.0)
	for a in toy_spots:   # a round rug on the floor for each toy (its gift box sits there until it comes)
		var q := _ring(a, TOY_RING)
		cv.draw_circle(q + Vector2(0, 4), TOY_SIZE - 6.0, Color(0, 0, 0, 0.04))
		cv.draw_circle(q, TOY_SIZE - 6.0, cushion.lightened(0.35))
		for k in 20:
			var b := k * TAU / 20.0
			cv.draw_arc(q, TOY_SIZE - 13.0, b, b + TAU / 40.0, 4, Color(LILAC, 0.4), 3.0)
	for j in NESTS:
		var p := egg_pos(j)
		cv.draw_circle(p + Vector2(0, 5), 50.0, Color(0, 0, 0, 0.06))
		cv.draw_circle(p, 50.0, Color("dcbf86"))
		cv.draw_circle(p, 38.0, Color("e2c99a"))
		for k in 14:
			var b := k * TAU / 14.0
			cv.draw_arc(p, 44.0, b, b + 0.38, 5, Color("d2b07a") if k % 2 == 0 else Color("efd9a8"), 6.0)
	for k in 2:
		_draw_plate(k)


func _draw_bits(kind: String, floor_col: Color) -> void:
	if _bits.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 13
		for k in 40:
			_bits.append([CENTRE + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(150.0, 390.0), rng.randf() * TAU])
	for b in _bits:
		var q: Vector2 = b[0]
		var a: float = b[1]
		match kind:
			"straw":
				cv.draw_line(q, q + Vector2.from_angle(a) * 14.0, Color("e6cf9c"), 3.0)
			"dots":
				cv.draw_circle(q, 3.5, Color(LILAC, 0.25))
			"petals":
				Items._ellipse(cv, q, 5.0, 3.0, Color("f2b7c6", 0.6), a)
			"grass":
				cv.draw_line(q, q + Vector2(-4, -8), Color("a9cf8a"), 2.5)
				cv.draw_line(q, q + Vector2(4, -9), Color("a9cf8a"), 2.5)
			_:
				var pts := PackedVector2Array()
				for m in 8:
					pts.append(q + Vector2.from_angle(a + m * PI / 4.0) * (6.0 if m % 2 == 0 else 2.5))
				cv.draw_colored_polygon(pts, Color(floor_col.darkened(0.12), 0.8))


func _draw() -> void:
	make_early_pics()
	for j in NESTS:
		var p := egg_pos(j)
		var c = hatched[j]
		if _ok(c) and sealed[j]:
			var rock := sin(time * 1.6 + j * 1.3) * 0.07
			var sq := egg_squish[j] / EGG_SQUISH
			var sz := Vector2(1.0 + 0.14 * sq, 1.0 - 0.14 * sq) * EGG_SCALE
			var cracks := mini(egg_taps[j], EGG_TAPS - 1)
			Stamp.draw(cv, "make new egg %d" % cracks, Vector2(24, 32), _stamp_paint.bind(_draw_new_egg.bind(cracks)), p,
				facing(p) + rock, Color.WHITE, sz)
		elif _ok(c):
			stamp(SHELL_KEY, Vector2(86, 86), _draw_shell.bind(CENTRE + Vector2(0, 100), Vector2.ZERO), p, facing(p))
		else:
			var wob := sin(nest_wobble[j] * 22.0) * 0.18 * minf(nest_wobble[j] * 2.0, 1.0)
			stamp("make egg", Vector2(24, 32), _draw_egg, p, facing(p) + wob)
	for k in 2:
		_draw_plate_marks(k)
	if robot_think > 0.0 and robot_nest >= 0:   # the robot making one by itself: a dotted path to its nest
		var dir := (egg_pos(robot_nest) - CENTRE).normalized()
		var mid := CENTRE + dir * (PATH_FROM + PATH_HALF.x)
		stamp("play make path", PATH_HALF, _paint_robot_path, mid, dir.angle(),
			Color(1, 1, 1, 0.6 + 0.4 * (1.0 - robot_think / THINK_SECONDS)))
	_draw_toys()
	_draw_clouds()
	draw_ripples()


func _draw_toys() -> void:
	var held_at := []
	for t in touches.values():
		if t["card"] != null and is_instance_valid(t["card"]):
			held_at.append(t["pos"])
	for i in TOYS.size():
		var name: String = TOYS[i]
		var at := toy_pos(name)
		var rot := facing(at)
		if not toys.has(name):
			var wob := sin(gift_wobble[i] * 20.0) * 0.16 * minf(gift_wobble[i] * 2.0, 1.0)
			stamp("play make gift", GIFT_HALF, _paint_gift, at, rot + wob)
			continue
		var k: float = toys[name]["in"]
		var s := (1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0) * minf(1.0, k * 3.0)
		if s <= 0.01:
			continue
		if name == "park":
			Stamp.draw(cv, "play make park", PARK_HALF, _stamp_paint.bind(_paint_park), at, rot, Color.WHITE, Vector2.ONE * s)
			continue
		for o in 3:
			var q := opt_pos(name, o)
			if held_at.any(func(h): return h.distance_to(q) <= OPT_HIT + 8.0):
				cv.draw_circle(q, OPT_HIT, Color(LILAC, 0.3))
			var bump: float = opt_bump[name][o]
			var sc := s * (1.0 + 0.15 * sin(bump * PI))
			var key := "play make pot " + str(pot_paints[o]) if name == "pots" else "play make peg " + str(HATS[o])
			var paint: Callable = _paint_paint_pot.bind(pot_paints[o]) if name == "pots" else _paint_peg.bind(HATS[o])
			Stamp.draw(cv, key, POT_HALF if name == "pots" else PEG_HALF, _stamp_paint.bind(paint), q, rot, Color.WHITE,
				Vector2.ONE * sc)


func _cloud_key(w: Array, n: int) -> String:
	return "play make wish %s %s %s %d %s" % [w[0], w[1], w[2], n, "up" if Players.count == 1 else "flip"]


func _cloud_half() -> Vector2:
	return WishCloud.HALF if Players.count == 1 else FLIP_HALF


func _draw_clouds() -> void:
	if want.is_empty():
		return
	var total := _parts().size()
	var n := mini(dots(), total)
	var s := (1.0 + 0.12 * sin(cloud_bump * PI)) * (1.0 + 0.2 * sin(cloud_in * PI)) * minf(1.0, cloud_in * 3.0 + 0.05)
	var alpha := 1.0
	if play == "cheer":
		var sw := WishCloud.swell(cloud_pop)
		if sw.is_empty():
			return
		n = total
		s = sw[0]
		alpha = sw[1]
	var wob := sin(wish_wobble * 14.0) * 0.12 * minf(wish_wobble, 1.0)
	for i in _cloud_count():
		var rot := _cloud_rot(i)
		var at := cloud_pos(i) + Vector2(0, WishCloud.bob(time)).rotated(rot)
		Stamp.draw(cv, _cloud_key(want, n), _cloud_half(), _stamp_paint.bind(_paint_cloud.bind(want, n, total)), at,
			rot + wob, Color(1, 1, 1, alpha), Vector2.ONE * s)


func _paint_cloud(w: Array, n: int, total: int) -> void:
	if Players.count == 1:
		WishCloud.paint(cv, _wish_pic.bind(w), n, total)
	else:
		_paint_flipped_cloud(cv, _wish_pic.bind(w), n, total)


## WishCloud's cloud, for a kid's own cloud between the robot and them: the same, but its little puffs lead up, back
## to the robot behind it.
static func _paint_flipped_cloud(ci: CanvasItem, picture: Callable, done: int, total: int) -> void:
	var old := Stamp.push_paint_transform(ci, Transform2D.IDENTITY.scaled(Vector2.ONE * WishCloud.SCALE))
	_paint_flipped(ci, picture, done, total)
	Stamp.pop_paint_transform(ci, old)


static func _paint_flipped(ci: CanvasItem, picture: Callable, done: int, total: int) -> void:
	var puffs := [[Vector2(-30, 2), 26.0], [Vector2(30, 2), 26.0], [Vector2(0, -12), 34.0], [Vector2(-14, 14), 26.0],
		[Vector2(14, 14), 26.0]]
	for p in puffs:
		ci.draw_circle(p[0] + Vector2(0, 4), p[1], Color(0, 0, 0, 0.07))
	for p in [[Vector2(-6, -56), 8.0], [Vector2(-1, -69), 5.0]]:
		ci.draw_circle(p[0] + Vector2(0, 2), p[1], Color(0, 0, 0, 0.07))
		ci.draw_circle(p[0], p[1], Color("fffaf2"))
	for p in puffs:
		ci.draw_circle(p[0], p[1], Color("fffaf2"))
	picture.call(ci, Vector2(0, -10), WishCloud.PICTURE_R)
	var q := Vector2(34, -26)
	ci.draw_circle(q, 13.0, Color("ff9f45"))
	ci.draw_string(ThemeDB.fallback_font, q + Vector2(-13, 8), "?", HORIZONTAL_ALIGNMENT_CENTER, 26, 22, Color.WHITE)
	for i in total:
		var d := Vector2((i - (total - 1) / 2.0) * 20.0, 28)
		if i < done:
			ci.draw_circle(d, 7.0, Color("8cc084"))
		else:
			ci.draw_arc(d, 6.0, 0, TAU, 16, Color(0.42, 0.35, 0.31, 0.4), 2.5)


## The wished-for critter (with its hat), about r big, round `at`.
static func _wish_pic(ci: CanvasItem, at: Vector2, r: float, w: Array) -> void:
	var y := r * 0.18 if w[2] != "none" else 0.0
	Things.draw(ci, {"kind": w[0], "colour": Color(PAINTS[w[1]]), "size": 1.0}, at + Vector2(0, y), r)
	CritterCard.draw_hat(ci, w[2], at + Vector2(0, y - 0.72 * r), 0.026 * r)


## Five dots from the robot toward a nest, along +x, centred on (0, 0).
func _paint_robot_path() -> void:
	for j in 5:
		var x := -PATH_HALF.x + 12.0 + j * (PATH_HALF.x * 2.0 - 24.0) / 4.0
		cv.draw_circle(Vector2(x, 0), 4.0 + j * 0.5, Color(LILAC, 0.85))


func _paint_gift() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-30, -14), Vector2(30, -14), Vector2(30, 34), Vector2(-30, 34)]), 7.0,
		Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-30, -18), Vector2(30, -18), Vector2(30, 30), Vector2(-30, 30)]), 7.0,
		LILAC.lightened(0.15))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-34, -26), Vector2(34, -26), Vector2(34, -12), Vector2(-34, -12)]), 5.0,
		LILAC)
	cv.draw_line(Vector2(0, -26), Vector2(0, 30), Color("f7d46b"), 9.0)
	for sx in [-1.0, 1.0]:   # the bow
		cv.draw_colored_polygon(PackedVector2Array([Vector2(0, -27), Vector2(16 * sx, -40), Vector2(18 * sx, -24)]),
			Color("f2b632"))
	cv.draw_circle(Vector2(0, -27), 5.0, Color("f7d46b"))
	cv.draw_line(Vector2(-22, -4), Vector2(-22, 20), Color(1, 1, 1, 0.35), 4.0)


## A paint tin with its paint showing on top and a drip down the side, centred on (0, 0) (TOY_K times these sizes).
func _paint_paint_pot(paint: String) -> void:
	var col := Color(PAINTS[paint])
	var k := TOY_K
	Items._ellipse(cv, Vector2(0, 26) * k, 26.0 * k, 7.0 * k, Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, _scaled([Vector2(-25, -10), Vector2(25, -10), Vector2(22, 24), Vector2(-22, 24)], k), 6.0 * k,
		Color("ece5da"))
	cv.draw_line(Vector2(-24, 6) * k, Vector2(24, 6) * k, col.lightened(0.25), 6.0 * k)
	Items._ellipse(cv, Vector2(0, -10) * k, 25.0 * k, 8.0 * k, Color("d8cfc2"))
	Items._ellipse(cv, Vector2(0, -10) * k, 21.0 * k, 6.0 * k, col)
	cv.draw_colored_polygon(_scaled([Vector2(10, -8), Vector2(18, -8), Vector2(16, 8), Vector2(12, 8)], k), col)
	cv.draw_circle(Vector2(14, 9) * k, 4.0 * k, col)
	cv.draw_line(Vector2(-17, -2) * k, Vector2(-15, 18) * k, Color(1, 1, 1, 0.45), 3.0 * k)


## A little wooden peg with a hat on it, centred on (0, 0) (TOY_K times these sizes).
func _paint_peg(hat: String) -> void:
	var k := TOY_K
	Items._ellipse(cv, Vector2(0, 32) * k, 20.0 * k, 6.0 * k, Color(0, 0, 0, 0.08))
	Items._ellipse(cv, Vector2(0, 28) * k, 20.0 * k, 7.0 * k, Color("c9a477"))
	cv.draw_line(Vector2(0, 28) * k, Vector2(0, -6) * k, Color("b58c5e"), 8.0 * k)
	cv.draw_circle(Vector2(0, -8) * k, 8.0 * k, Color("c9a477"))
	CritterCard.draw_hat(cv, hat, Vector2(0, -12) * k, 1.05 * k)


static func _scaled(pts: Array, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in pts:
		out.append(q * k)
	return out


## The playground: a round patch of grass with a little fence, two flowers and a stepping stone, centred on (0, 0).
func _paint_park() -> void:
	cv.draw_circle(Vector2(0, 4), PARK_R + 4.0, Color(0, 0, 0, 0.06))
	cv.draw_circle(Vector2.ZERO, PARK_R, Color("b9dc98"))
	cv.draw_circle(Vector2(-10, -8), PARK_R * 0.55, Color("c6e3a8"))
	for k in 20:
		var a := k * TAU / 20.0
		var p := Vector2.from_angle(a) * (PARK_R - 2.0)
		cv.draw_line(p, p + Vector2(0, -12), Color("fffaf2"), 5.0)
		cv.draw_circle(p + Vector2(0, -12), 2.5, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, PARK_R - 2.0, 0, TAU, 40, Color("f0e6d4"), 3.0)
	for f in [[Vector2(-40, 30), Color("f2b7c6")], [Vector2(42, 26), Color("f7d46b")], [Vector2(0, 44), Color("8fbfe0")]]:
		for m in 5:
			cv.draw_circle(f[0] + Vector2.from_angle(m * TAU / 5.0) * 4.0, 3.2, f[1])
		cv.draw_circle(f[0], 2.4, Color("fffaf2"))
