extends "res://scripts/game_groups.gd"
## World 11, "Flower meadow", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: every world a sandbox with
## a little guide, the robot's tasks a picture in its thought cloud, done tasks make the world grow).
## AI idea: finding groups by itself (clustering). Nobody tells it the names, and there is more than one way to group.
##
## No levels and nothing to finish. The meadow is open from the start:
##   Play:   plants lie about the lawn. Kids drag them about and draw loops round them with a finger. A loop round
##           plants that are alike in some way (same colour, same shape, same size, or all flowers / all leaves) glows
##           and sprouts little flowers along its line; a loop round a mix fades away. Taps on plants sway them.
##   Robot:  at every seat, near the kid, is a row: the robot's "eye" sign (the way it looks at plants now: colour,
##           shape, size, or flower-or-leaf) and three stones with 2, 3 and 4 dots. Tap a stone and the robot groups
##           every plant into that many loops by itself (k-means, GroupLearner), using only the way it looks now.
##           It learns which way to look from the kids: a glowing loop of plants alike in only one way teaches it
##           that way; carrying a plant into another of its loops shows it what goes together (it learns, and loops
##           again); a tap on the eye sign makes it look the next way.
##   Wish:   the robot's thought cloud shows 2 or 3 loops, each with one plant, alike in every way but one: that way
##           is how it wants the plants grouped this time (by colour, by shape, by size, or flowers and leaves), and
##           the number of loops is how many groups. A dot fills for each of its loops that is right. All right: a
##           dance, its lesson line, a star in the team jar, and the meadow grows.
##   Grows:  every wish a new look (morning, noon, spring rain, autumn, evening) and new plants for the next wish (a
##           new way each time, the kinds and colours picked fresh, 3 groups from the third wish on). The first three
##           times something new comes: butterflies (they visit glowing loops; tap one and it flutters off), a
##           watering can (drag it: plants sway, little flowers sprout), a pond with a frog (tap: splash and a hop).
## It can't get stuck: the plants on the lawn are made for the wish (its way has exactly that many groups, and the
## robot's grouping looks only at features, so moving plants never spoils it), the stones and the eye sign are always
## there, and a robot looking the wrong way learns from the kids. The robot starts the first wish looking the right way
## (the guided round shows tapping the stone); after that it still looks the old way until the kids show it.
## The hint hand shows tapping the stone as the meadow opens; then only after HINT_WAIT seconds with no progress.

const TALK_KEY := "play_groups"
const WAYS: Array[String] = ["colour", "shape", "size", "type"]
## The features (Things.features: r, g, b, size, then the plants' clues petals, flower, pointy, long, round) the robot
## looks at for each way.
const WAY_FEATURES := {"colour": [0, 1, 2], "size": [3], "shape": [4, 5, 6, 7, 8], "type": [5]}
const WAY_NAMES := {"colour": "groups_way_colour", "shape": "groups_way_shape", "size": "groups_way_size",
	"type": "groups_way_type"}
const FLOWERS: Array[String] = ["daisy", "tulip", "sunflower", "rose", "bluebell"]
## Leaves (roundleaf and clover have the same clues, so the robot can't tell their shapes apart: never both).
const LEAVES: Array[String] = ["mapleleaf", "roundleaf", "longleaf", "clover", "fern", "oakleaf"]
const FLOWER_PAINT := {"pink": "f2b7c6", "yellow": "f5c242", "blue": "9cc9e8", "purple": "b39ddb", "orange": "f2a649",
	"red": "df5454"}
## Colours easy to tell apart (never yellow with orange, pink with purple, blue with purple).
const FLOWER_PAIRS := [["pink", "yellow"], ["pink", "blue"], ["yellow", "blue"], ["yellow", "purple"], ["blue", "orange"],
	["purple", "orange"], ["red", "yellow"], ["red", "blue"]]
const FLOWER_TRIOS := [["pink", "yellow", "blue"], ["red", "yellow", "blue"], ["purple", "yellow", "red"]]
const LEAF_PAINT := {"green": "8cc084", "yellow": "f5c242", "orange": "f2a649", "red": "df5454"}
const LEAF_PAIRS := [["green", "orange"], ["green", "red"], ["green", "yellow"], ["yellow", "red"]]
const LEAF_TRIOS := [["green", "yellow", "red"]]
const SIZES := {2: [0.72, 1.28], 3: [0.66, 1.0, 1.34]}
const WISH_PLANTS := {2: 8, 3: 9}   # plants on the lawn for a wish of 2 or 3 groups

const FIELD_PLAY_OUT := 372.0       # plants lie between FIELD_IN and this (the kids' rows are further out)
const ROW_R := 436.0                # each kid's row (eye sign and stones), this far from the middle
const ROW_GAP := 62.0
const BADGE_R := 30.0
const GROUP_R := 285.0              # the robot's loops: their middles at most this far out
const CLOUD_R := 188.0
const CLOUD_SCALE := 1.0            # (was 1.45 here; WishCloud itself is drawn that much bigger now)
const CLOUD_CLEAR := 150.0          # plants lie at least this far from the wish cloud's middle
const CHEER_SECONDS := 2.6
const HINT_WAIT := 20.0             # after the guided round, the hand hints only after this long without progress
const REGROUP_SECONDS := 0.7

## The looks, one more each wish: [lawn colour, extra].
const LOOKS := [
	[Color("e9f1dc"), "morning"],
	[Color("eef0d2"), "noon"],
	[Color("e3eee4"), "rain"],
	[Color("f0ead6"), "autumn"],
	[Color("e8e4ec"), "evening"],
]

## The new things, in order, as the meadow grows (butterflies, then the watering can, then the pond).
const TOYS: Array[String] = ["butterflies", "can", "pond"]
const TOY_R := {"can": 434.0, "pond": 414.0}
const POND_R := 58.0
const CAN_GRAB := 46.0
const FLY_COLOURS := ["9cc9e8", "f2b7c6", "f5c242", "b39ddb", "f2a649"]
const FLY_START := 3
const FLY_TAP := 30.0
const SPROUTS_MAX := 28
const SPROUT_COLOURS := [Color("f2b7c6"), Color("fbf6ea"), Color("f7d46b"), Color("b39ddb")]

var wish := {}                      # {way, k, items, reps, id}
var plan: Array[String] = []        # the ways still to come before they are shuffled again
var wish_no := 0                    # wishes made this visit
var dots := 0                       # the robot's right loops for this wish (best so far)
var robot_way := "colour"           # the way the robot looks at plants now
var ways_here: Array[String] = []   # the ways that split this lawn into more than one group
var play := "play"                  # "play", or "cheer" while a wish comes true
var grow := 0
var cloud_pop := -1.0
var badge_pop := -1.0               # seconds since the robot started looking a new way (its signs pop), or -1
var last_kinds: Array = []          # the last wish's kinds (the next one picks others first)
var touched := false
var _had_three := false             # a wish of 3 groups has come this visit
var hint_seat := 0                  # the seat the hand shows things at (the last one touched)
var _regroup_in := -1.0             # the robot loops again in this many seconds (it learned a new way), or -1
var toys := {}                      # toy -> {pos, in}
var butterflies: Array = []         # {pos, rest (Card or null), home, col, t, away}
var can := {}                       # {home, pos, held (touch index or -1), tilt, drip, sprout, plip}
var drops: Array = []               # [pos, age]
var sprouts: Array = []             # [pos, age, i]
var frog := {"pad": 0, "hop": 1.0}
var pond_rings: Array = []          # [pos, age]
var _watered := {}                  # card -> time it last swayed under the can
var over: Node2D                    # draws above the plants: the wish cloud, butterflies, the can in a hand


func _init() -> void:
	TalkLines.add_names({
		"groups_way_colour": {"en": "colour", "ms": "warna", "zh": "颜色"},
		"groups_way_shape": {"en": "shape", "ms": "bentuk", "zh": "形状"},
		"groups_way_size": {"en": "size", "ms": "saiz", "zh": "大小"},
		"groups_way_type": {"en": "flower or leaf", "ms": "bunga atau daun", "zh": "花或叶"},
	})
	TalkLines.add(TALK_KEY, {
		"goal": [
			{"en": "Which plants go together?", "ms": "Pokok mana pergi bersama?", "zh": "哪些植物是一组？"},
			{"en": "By {way}? Which plants go together?", "ms": "Ikut {way}? Pokok mana sekumpulan?", "zh": "按{way}？哪些植物是一组？"},
			{"en": "How many groups? Which way?", "ms": "Berapa kumpulan? Ikut cara mana?", "zh": "分几组？按什么分？"}],
		"lesson": [
			{"en": "Now I know. I found groups myself.", "ms": "Sekarang saya tahu. Saya jumpa kumpulan sendiri.", "zh": "现在我知道了，我自己找到了分组。"},
			{"en": "Now I know. I grouped by {way}.", "ms": "Sekarang saya tahu. Saya kumpul ikut {way}.", "zh": "现在我知道了，我按{way}分了组。"},
			{"en": "Now I know. Many ways to group.", "ms": "Sekarang saya tahu. Banyak cara untuk kumpul.", "zh": "现在我知道了，分组有很多方法。"}]})


func _ready() -> void:
	over = Node2D.new()
	over.z_index = 20   # above the plants (a lifted one is 10), under the hand and the robot's talk
	over.draw.connect(_draw_over)
	super()
	add_child(over)


func restart() -> void:
	grow = 0
	look = 0
	wish_no = 0
	_had_three = false
	plan.clear()
	wish = {}
	last_kinds.clear()
	play = "play"
	cloud_pop = -1.0
	badge_pop = -1.0
	_regroup_in = -1.0
	touched = false
	toys.clear()
	butterflies.clear()
	can = {}
	drops.clear()
	sprouts.clear()
	pond_rings.clear()
	frog = {"pad": 0, "hop": 1.0}
	_watered.clear()
	_new_wish()
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk.thought_at = thought_spot()
	super()   # (PlayLevel: _start_level(1) deals the plants, then the robot's goal line)
	robot_way = wish["way"]   # the first wish: it already looks the right way (the guided round shows the stone)


func talk_key() -> String:
	return TALK_KEY


func _talk_names() -> Dictionary:
	return {"way": WAY_NAMES[wish.get("way", "colour")]}


func _start_level(_n: int) -> void:
	stage = "play"
	phase_time = 0.0
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	plants.clear()
	_deal()
	_place_toys()


# ---------------------------------------------------------------- wishes

## The next wish: a new way (each way once, shuffled, then again), 2 groups at first, 3 from the third wish on
## (flowers-or-leaves always has 2), and plants picked fresh for it.
func _new_wish() -> void:
	if plan.is_empty():
		plan.assign(WAYS)
		plan.shuffle()
		if not wish.is_empty() and plan[0] == wish["way"]:
			plan.push_back(plan.pop_front())
	var way: String = plan.pop_front()
	var k := 2
	if way != "type" and wish_no >= 2 and (not _had_three or randf() < 0.6):
		k = 3
		_had_three = true
	wish = design(way, k, wish_no >= 3)
	wish["id"] = "%d %s %d" % [wish_no, way, k]
	wish_no += 1
	last_kinds.clear()
	for it in wish["items"]:
		if not it["kind"] in last_kinds:
			last_kinds.append(it["kind"])


## A wish's plants: every mix of its way's `k` values with another way's values (so grouping any other way gives
## other groups), then more of them up to WISH_PLANTS. `reps`: one plant per group for the wish picture, alike in every
## way but this one. `more`: a bigger mix (later wishes).
func design(way: String, k: int, more := false) -> Dictionary:
	var combos := []   # [kind, colour hex ("" = its own), size]
	var reps := []
	var leaves := randf() < 0.4
	match way:
		"colour":
			var cols := _paints(leaves, k)
			var kinds := _pick(LEAVES if leaves else FLOWERS, 3 if more and k == 2 else 2)
			for c in cols:
				for kd in kinds:
					combos.append([kd, c, 1.0])
				reps.append([kinds[0], c, 1.0])
		"shape":
			var kinds := _pick(LEAVES if leaves else FLOWERS, k)
			var cols := _paints(leaves, 3 if more and k == 2 else 2)
			for kd in kinds:
				for c in cols:
					combos.append([kd, c, 1.0])
				reps.append([kd, cols[0], 1.0])
		"size":
			var sizes: Array = SIZES[k]
			if randf() < 0.5:
				var pool: Array = []
				pool.append_array(FLOWERS)
				pool.append_array(LEAVES)
				pool.append("cactus")
				var kinds := _pick(pool, 3 if more and k == 2 else 2)
				for s in sizes:
					for kd in kinds:
						combos.append([kd, "", s])
					reps.append([kinds[0], "", s])
			else:
				var kd: String = _pick(FLOWERS, 1)[0]
				var cols := _paints(false, 2)
				for s in sizes:
					for c in cols:
						combos.append([kd, c, s])
					reps.append([kd, cols[0], s])
		"type":
			var fl := _pick(FLOWERS, 2)
			var lv := _pick(LEAVES, 2)
			var cols: Array = [FLOWER_PAINT["yellow"], FLOWER_PAINT["red"]]
			cols.shuffle()
			for kd in fl + lv:
				for c in cols:
					combos.append([kd, c, 1.0])
			reps.append([fl[0], cols[0], 1.0])
			reps.append([lv[0], cols[0], 1.0])
	var total := maxi(WISH_PLANTS[k], combos.size())
	var picks := combos.duplicate()
	var extra := combos.duplicate()
	extra.shuffle()
	while picks.size() < total and not extra.is_empty():
		picks.append(extra.pop_back())
	var items := []
	for p in picks:
		items.append(plant_item(p[0], p[1], p[2]))
	var rep_items := []
	for p in reps:
		rep_items.append(plant_item(p[0], p[1], p[2]))
	return {"way": way, "k": k, "items": items, "reps": rep_items}


## `n` colours (hex) easy to tell apart, for flowers or for leaves.
func _paints(leaves: bool, n: int) -> Array:
	var names: Array = (LEAF_TRIOS if leaves else FLOWER_TRIOS).pick_random() if n >= 3 \
		else (LEAF_PAIRS if leaves else FLOWER_PAIRS).pick_random()
	var out := []
	for nm in names:
		out.append((LEAF_PAINT if leaves else FLOWER_PAINT)[nm])
	out.shuffle()
	return out


## `n` kinds from `pool`, ones the last wish didn't have first; never both look-alike leaves.
func _pick(pool: Array, n: int) -> Array:
	var all := pool.duplicate()
	all.shuffle()
	all.sort_custom(func(a, b): return int(a in last_kinds) < int(b in last_kinds))
	var out := []
	for kd in all:
		if out.size() >= n:
			break
		if (kd == "clover" and "roundleaf" in out) or (kd == "roundleaf" and "clover" in out):
			continue
		out.append(kd)
	return out


static func plant_item(kind: String, hex: String, size: float) -> Dictionary:
	var col: Color = Color(hex) if hex != "" else Things.KINDS[kind]["colour"]
	return {"kind": kind, "apple": false, "colour": col, "size": size,
		"spec": "%s:%s:%.2f" % [kind, col.to_html(false), size]}


## What a plant is, looked at one way.
static func way_key(item: Dictionary, way: String) -> String:
	match way:
		"colour":
			return (item["colour"] as Color).to_html(false)
		"shape":
			return item["kind"]
		"size":
			return "%.2f" % float(item["size"])
		"type":
			return "flower" if item["kind"] in FLOWERS else ("cactus" if item["kind"] == "cactus" else "leaf")
	return item["spec"]


## The groups this lawn makes looked at `way`: key -> how many plants.
func classes(way: String) -> Dictionary:
	var out := {}
	for c in plants:
		var key := way_key(c.item, way)
		out[key] = int(out.get(key, 0)) + 1
	return out


## The ways all of `group` are alike in (only ways that split this lawn: alike in size means nothing if every plant
## is the same size).
func shared_ways(group: Array) -> Array[String]:
	var out: Array[String] = []
	if group.is_empty():
		return out
	for way in ways_here:
		var key := way_key(group[0].item, way)
		if group.all(func(c): return way_key(c.item, way) == key):
			out.append(way)
	return out


# ---------------------------------------------------------------- the lawn

## Old plants shrink away; the wish's plants pop up about the lawn, apart from each other and clear of the cloud and toys.
func _deal() -> void:
	for c in plants:
		if is_instance_valid(c):
			c.tweened = true
			var tw := create_tween()
			tw.tween_property(c, "scale", Vector2.ZERO, 0.35)
			tw.tween_callback(c.queue_free)
	plants.clear()
	loops.clear()
	strokes.clear()
	robot_loops.clear()
	grouping.clear()
	k_used = 0
	dots = 0
	_regroup_in = -1.0
	robot.highlight = -1
	var items: Array = wish["items"].duplicate()
	items.shuffle()
	var spots := _spots(items.size())
	for i in items.size():
		var c := _new_card(items[i].duplicate(), spots[i])
		c.state = "plant"
		c.scale = Vector2.ONE * 0.1
		c.target_scale = PLANT_SCALE
		plants.append(c)
	ways_here.clear()
	for way in WAYS:
		var keys := {}
		for it in items:
			keys[way_key(it, way)] = true
		if keys.size() > 1:
			ways_here.append(way)
	_make_pics()


## `n` places for plants: spread over the kids' slices (all round with one kid), apart, clear of the cloud and toys.
func _spots(n: int) -> Array:
	var out := []
	var share := Players.share(n)
	for seat in Players.count:
		var mine := []
		var guard := 0
		while mine.size() < share[seat] and guard < 3000:
			guard += 1
			var a := randf() * TAU if Players.count == 1 else Players.seats[seat] + randf_range(-PI, PI) / Players.count
			var q := CENTRE + Vector2.from_angle(a) * sqrt(randf_range(FIELD_IN * FIELD_IN, FIELD_PLAY_OUT * FIELD_PLAY_OUT))
			if Players.count > 1 and not in_slice(q, seat, PLANT_GAP * 0.4):
				continue
			if _keep_clear(q).distance_to(q) > 1.0:
				continue
			if (out + mine).all(func(o): return o.distance_to(q) >= PLANT_GAP):
				mine.append(q)
		while mine.size() < share[seat]:   # (never needed in practice) round the middle of the field
			var at := Players.seats[seat] + (mine.size() - share[seat] / 2.0) * 0.35
			mine.append(_keep_clear(CENTRE + Vector2.from_angle(at) * 300.0))
		out.append_array(mine)
	return out


## The places plants keep clear of: the wish cloud, and the toys on the lawn. [centre, radius] each.
func _zones() -> Array:
	var out := [[cloud_at(), CLOUD_CLEAR]]
	if toys.has("pond"):
		out.append([toys["pond"]["pos"], POND_R + 44.0])
	if toys.has("can"):
		out.append([can["home"], 80.0])
	return out


## p moved onto the lawn (FIELD_IN to FIELD_PLAY_OUT out) and out of the zones.
func _keep_clear(p: Vector2) -> Vector2:
	var q := p
	for _pass in 3:
		var d := q - CENTRE
		if d.length() < 1.0:
			d = Vector2.DOWN
		q = CENTRE + d.normalized() * clampf(d.length(), FIELD_IN, FIELD_PLAY_OUT)
		for z in _zones():
			var zc: Vector2 = z[0]
			if q.distance_to(zc) < z[1]:
				var away := q - zc
				if away.length() < 1.0:
					away = zc - CENTRE
				q = zc + away.normalized() * float(z[1])
	return q


## Where the wish cloud floats: over the robot, on the side with no kid (the middle of the widest gap between seats,
## the one nearest the top), so neither the kids' rows nor the robot's talk at the seats cover it.
func cloud_angle() -> float:
	if Players.count == 1:
		return Players.seats[0] + PI
	var seats := Players.seats.duplicate()
	seats.sort()
	var best := -PI / 2.0
	var best_score := -INF
	for i in seats.size():
		var a: float = seats[i]
		var b: float = seats[(i + 1) % seats.size()] + (TAU if i == seats.size() - 1 else 0.0)
		var mid := (a + b) / 2.0
		var score := (b - a) * 10.0 - absf(angle_difference(mid, -PI / 2.0))
		if score > best_score:
			best_score = score
			best = mid
	return best


func cloud_at() -> Vector2:
	return CENTRE + Vector2.from_angle(cloud_angle()) * CLOUD_R


## Where the robot's thought bubble (RobotTalk) floats: beside the robot, as far round as it can be from the wish
## cloud and from the seats (the speech bubbles face them), so it covers neither.
func thought_spot() -> Vector2:
	var best := 0.0
	var best_room := -INF
	for i in 24:
		var a := i * TAU / 24.0
		var room := absf(angle_difference(a, cloud_angle()))
		for s in Players.seats:
			room = minf(room, absf(angle_difference(a, s)))
		if room > best_room + 0.001:
			best_room = room
			best = a
	return CENTRE + Vector2.from_angle(best) * 200.0


# ---------------------------------------------------------------- the kids' rows: the eye sign and the stones

func stone_sides() -> int:
	return Players.count


## Kid `side`'s row, from their left: the eye sign, then the stones with 2, 3 and 4 dots.
func stone_pos(k: int, side: int) -> Vector2:
	return _row_at(side, 2.5 - k)


func badge_pos(side: int) -> Vector2:
	return _row_at(side, 1.75)


## A place in kid `side`'s row, `steps` gaps to their left of its middle. A row that would come near a house button
## (3 kids: one seat is close to one) slides along the rim away from it.
func _row_at(side: int, steps: float) -> Vector2:
	return CENTRE + Vector2.from_angle(Players.seats[side] + _row_shift(side) + steps * ROW_GAP / ROW_R) * ROW_R


var _shifts := {}   # [players, seat angle] -> how far that row slides
func _row_shift(side: int) -> float:
	var key := [Players.count, Players.seats[side]]
	if _shifts.has(key):
		return _shifts[key]
	var best := 0.0
	for n in 40:
		var o := (n / 2) * 0.02 * (1.0 if n % 2 == 0 else -1.0)
		var ok := true
		for steps in [1.75, 0.5, -0.5, -1.5]:
			var p := CENTRE + Vector2.from_angle(Players.seats[side] + o + steps * ROW_GAP / ROW_R) * ROW_R
			for h in HomeButton.SPOT_ANGLES:
				if p.distance_to(CENTRE + Vector2.from_angle(h) * HomeButton.SPOT_R) < HomeButton.R + BADGE_R + 10.0:
					ok = false
		if ok:
			best = o
			break
	_shifts[key] = best
	return best


func stone_at(p: Vector2) -> int:
	for k in STONE_ANGLES:
		for side in Players.count:
			if p.distance_to(stone_pos(k, side)) <= STONE_SIZE + 12.0:
				return k
	return -1


func sign_at(_p: Vector2) -> String:
	return ""


func badge_at(p: Vector2) -> int:
	for side in Players.count:
		if p.distance_to(badge_pos(side)) <= BADGE_R + 12.0:
			return side
	return -1


func toy_at(p: Vector2) -> String:
	if toys.has("pond") and p.distance_to(toys["pond"]["pos"]) <= POND_R:
		return "pond"
	if toys.has("can") and p.distance_to(can["pos"]) <= CAN_GRAB:
		return "can"
	return ""


func butterfly_at(p: Vector2) -> int:
	for i in butterflies.size():
		if p.distance_to(butterflies[i]["pos"]) <= FLY_TAP:
			return i
	return -1


func _control_at(p: Vector2) -> bool:
	return stone_at(p) > 0 or badge_at(p) >= 0 or toy_at(p) != "" or butterfly_at(p) >= 0


# ---------------------------------------------------------------- touches

func _card_at(p: Vector2) -> Card:
	if _control_at(p):
		return null
	return super(p)


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if not grouping.is_empty() or _regroup_in >= 0.0:
		return out
	for c in plants:
		if c.state == "plant" and not c.tweened:
			out.append(c)
	return out


func _drawable(p: Vector2) -> bool:
	var r := p.distance_to(CENTRE)
	return play == "play" and r > Robot.BODY_R + 30.0 and r < RIM_IN - 20.0 and _card_at(p) == null \
		and not _control_at(p)


func _touch_down(index: int, p: Vector2) -> void:
	touched = true
	hint_seat = Players.seat_of(p) if Players.count > 1 else 0
	if toys.has("can") and int(can["held"]) < 0 and p.distance_to(can["pos"]) <= CAN_GRAB and index != DEMO_TOUCH:
		last_touch = time
		can["held"] = index
		touches[index] = {"pos": p, "anchor": p, "still_since": time, "card": null, "ignored": false,
			"vel": Vector2.ZERO, "vel_pos": p, "vel_at": time, "down_at": time, "toy_from": p, "can": true}
		Sfx.play("pop", 0.8)
		robot.look_at_pos = p
		return
	super(index, p)


func _touch_move(index: int, p: Vector2) -> void:
	if not can.is_empty() and int(can["held"]) == index:
		if touches.has(index):
			var t: Dictionary = touches[index]
			if p.distance_to(t["anchor"]) > STUCK_R:
				t["anchor"] = p
				t["still_since"] = time
			t["pos"] = p
		last_touch = time
		return
	super(index, p)


func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	if not can.is_empty() and int(can["held"]) == index:
		can["held"] = -1
		touches.erase(index)
		Sfx.play("back")
		return
	super(index, p, canceled)


func _play_tap(p: Vector2) -> bool:
	var k := stone_at(p)
	if k > 0:
		stone_wobble[k] = 0.4
		if play == "play" and grouping.is_empty() and _regroup_in < 0.0:
			_group(k)
		else:
			Sfx.play("poke", 0.9)
		return true
	if badge_at(p) >= 0:
		if play == "play" and grouping.is_empty():
			_next_way()
		else:
			Sfx.play("poke", 0.9)
		return true
	var b := butterfly_at(p)
	if b >= 0:
		_shoo(b)
		return true
	if toy_at(p) == "pond":
		_splash(p)
		return true
	return false


## A finished finger line: a loop (it stays; it glows if what is in it is alike, see _step_loops), a line (fades), or
## a tap (a ripple).
func _finish_loop(s: PackedVector2Array) -> void:
	var length := 0.0
	for i in range(1, s.size()):
		length += s[i - 1].distance_to(s[i])
	if s.size() < 6 or length < MIN_LOOP or s[0].distance_to(s[s.size() - 1]) > CLOSE_GAP:
		if s.size() > 1:
			loops.append({"points": s, "colour": Color("c9b8a4"), "fade": 0.6, "born": time})
		else:
			ripples.append([s[0], 0.0])
			Sfx.play("tap")
		return
	var lp := {"points": s, "colour": LOOP_COLOURS[loops.size() % LOOP_COLOURS.size()], "fade": -1.0, "born": time,
		"bloom": false}
	if inside(s).is_empty():
		lp["fade"] = 1.2   # round nothing
	Sfx.play("pop", 1.0)
	loops.append(lp)
	var kept := loops.filter(func(l): return l["fade"] < 0.0)
	while kept.size() > KID_LOOPS_MAX:
		var spare: Array = kept.filter(func(l): return not l.get("bloom", false))
		var gone: Dictionary = spare[0] if not spare.is_empty() else kept[0]
		kept.erase(gone)
		loops.erase(gone)


## A plant let go stays on the lawn. Carried into another of the robot's loops it shows the robot what goes together:
## the robot learns the way it is alike with them and loops again. Let go anywhere else, the robot's loops go (they
## no longer hold); put back in its own loop, they stay.
func _drop(c: Card, _b: int) -> void:
	idle_time = 0.0
	c.state = "plant"
	c.target_pos = _keep_clear(c.target_pos)
	c.target_rot = facing(c.target_pos)
	c.target_scale = PLANT_SCALE
	if robot_loops.is_empty() or not grouping.is_empty() or play != "play":
		return
	var i := plants.find(c)
	var from := -1
	var to := -1
	for g in robot_loops.size():
		var lp: Dictionary = robot_loops[g]
		if i in lp["members"]:
			from = g
		if to < 0 and c.target_pos.distance_to(lp["centre"]) <= float(lp["radius"]):
			to = g
	if to >= 0 and to == from:
		return
	if to >= 0:
		var w := fix_way(c, to)
		robot.look_at_pos = c.target_pos
		if w != "":
			_set_way(w)
			_regroup_in = REGROUP_SECONDS
			goal_at = time
			return
		robot.set_mood("oops", 0.8)   # it can't see how that one goes with them
	robot_loops.clear()


## What the robot learns when a kid carries plant `c` out of its loop into its loop `to`: the way (not the one it
## looks now) by which `c` is most like the plants in `to` and least like those it left; "" if no way says so.
func fix_way(c: Card, to: int) -> String:
	var i := plants.find(c)
	var with: Array = []
	var left: Array = []
	for g in robot_loops.size():
		for m in robot_loops[g]["members"]:
			if m == i:
				continue
			if g == to:
				with.append(plants[m])
			elif i in robot_loops[g]["members"]:
				left.append(plants[m])
	var best := ""
	var best_score := 0
	for w in ways_here:
		if w == robot_way:
			continue
		var key := way_key(c.item, w)
		var score := with.filter(func(o): return way_key(o.item, w) == key).size() \
			- left.filter(func(o): return way_key(o.item, w) == key).size()
		if score > best_score or (score == best_score and best != "" and classes(w).size() < classes(best).size()):
			best_score = score   # (a tie: the way with fewer groups, the simplest that fits)
			best = w
	return best


# ---------------------------------------------------------------- the robot groups, and learns ways

func _group(k: int) -> void:
	learner.use = WAY_FEATURES[robot_way]
	for lp in loops:
		if lp["fade"] < 0.0:
			lp["fade"] = 0.6   # the robot gathers the plants: the kids' loops fade
	goal_at = time
	_regroup_in = -1.0
	super(k)


## One step of the robot's grouping: the plants walk to their group's place (groups round the robot, never under the
## wish cloud), and it draws a loop round each group (groups with nothing in them get no loop).
func _show_step(assign: Array) -> void:
	robot_loops.clear()
	var groups := []
	for g in k_used:
		var members: Array[int] = []
		for i in assign.size():
			if assign[i] == g:
				members.append(i)
		if not members.is_empty():
			groups.append(members)
	var n := groups.size()
	for gi in n:
		var members: Array[int] = groups[gi]
		var a := cloud_angle() + PI / n + gi * TAU / n if n > 1 else cloud_angle() + PI
		var ring := 0.0 if members.size() <= 1 else maxf(50.0, members.size() * PLANT_GAP / TAU)
		var mid := CENTRE + Vector2.from_angle(a) * minf(GROUP_R, FIELD_PLAY_OUT - ring)
		for j in members.size():
			var c: Card = plants[members[j]]
			if c.lifted:
				continue
			var q := mid + Vector2.from_angle(j * TAU / members.size() + gi) * ring
			c.target_pos = q
			c.target_rot = facing(q)
		robot_loops.append({"centre": mid, "radius": ring + LOOP_PAD, "members": members,
			"colour": LOOP_COLOURS[gi % LOOP_COLOURS.size()]})
	Sfx.play("drop", 1.0)


## The robot's last step: each of its loops that holds exactly one of the wish's groups is right (it glows) and fills
## a dot; all right, the wish comes true.
func _judge() -> void:
	var cl := classes(wish["way"])
	var right := 0
	for lp in robot_loops:
		var key := way_key(plants[lp["members"][0]].item, wish["way"])
		var ok: bool = lp["members"].all(func(m): return way_key(plants[m].item, wish["way"]) == key) \
			and lp["members"].size() == int(cl.get(key, -1))
		lp["right"] = ok
		if ok:
			right += 1
	if right > dots:
		dots = right
		goal_at = time
	if right == int(wish["k"]) and robot_loops.size() == int(wish["k"]):
		_cheer()
	elif right > 0:
		robot.set_mood("happy", 0.8)
	else:
		robot.set_mood("oops", 1.0)


func _set_way(w: String) -> void:
	robot_way = w
	badge_pop = 0.0
	Sfx.play("sparkle", 1.1)
	robot.set_mood("think", 0.7, "happy")


## A tap on the eye sign: the robot looks the next way (of the ways that split this lawn); with its loops out, it
## loops again that way.
func _next_way() -> void:
	var i := ways_here.find(robot_way)
	_set_way(ways_here[(i + 1) % ways_here.size()] if not ways_here.is_empty() else robot_way)
	goal_at = time
	if not robot_loops.is_empty():
		_regroup_in = REGROUP_SECONDS * 0.6


## A loop of plants alike in some way teaches the robot that way (it keeps its way if the loop is alike that way too).
func _teach(sh: Array[String], at: Vector2) -> void:
	robot.look_at_pos = at
	goal_at = time
	if robot_way in sh:
		robot.set_mood("happy", 0.6)
		return
	_set_way(sh[0])


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	talk_lesson(TALK_KEY, _talk_thought())
	Team.star()


## The wish came true: a new look, the next new thing (or one more butterfly), the next wish and its plants.
func _grow() -> void:
	grow += 1
	look = grow % LOOKS.size()
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	_new_wish()
	_place_toys()
	_deal()
	if not robot_way in ways_here or robot_way == wish["way"]:
		var wrong := ways_here.filter(func(w): return w != wish["way"])
		robot_way = wrong[0] if not wrong.is_empty() else robot_way   # it still looks the old way
	if grow > TOYS.size() and butterflies.size() < FLY_COLOURS.size():
		_add_butterfly()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names(), _talk_later())
	talk_goal(TALK_KEY)
	goal_at = time


## The robot's thought as a wish comes true: its loops, each with one of its plants.
func _talk_thought() -> Callable:
	var groups := []
	for lp in robot_loops:
		groups.append([lp["colour"], plants[lp["members"][0]].item.duplicate()])
	if groups.is_empty():
		return Callable()
	return func(ci: CanvasItem, at: Vector2, r: float):
		var n := groups.size()
		for i in n:
			var p := at if n == 1 else at + Vector2.from_angle(-PI / 2.0 + i * TAU / n) * r * 0.52
			ci.draw_arc(p, r * 0.34, 0, TAU, 24, groups[i][0], 3.0)
			Items.stamp(ci, groups[i][1], p, r * 0.2)


# ---------------------------------------------------------------- play, every frame

func _play_step(delta: float) -> void:
	idle_time += delta
	for k in stone_wobble:
		stone_wobble[k] = maxf(0.0, stone_wobble[k] - delta)
	if badge_pop >= 0.0:
		badge_pop += delta
		if badge_pop > 0.6:
			badge_pop = -1.0
	if cloud_pop >= 0.0:
		cloud_pop += delta
	var now := _plants_now()
	if now != _plants_seen:
		_plants_seen = now
		_plants_ver += 1
	_step_loops(delta)
	if _regroup_in >= 0.0:
		_regroup_in -= delta
		if _regroup_in < 0.0 and play == "play" and k_used > 0:
			_group(k_used)
	if not grouping.is_empty():
		step_time += delta
		if step_time >= STEP_SECONDS:
			step_time = 0.0
			_show_step(grouping.pop_front())
			if grouping.is_empty():
				_judge()
	# Plants in a glowing loop (the kids' alike loops, the robot's right ones) bloom.
	for c in plants:
		c.glow = 0.0
	for lp in loops:
		if lp["fade"] < 0.0 and lp.get("bloom", false):
			for c in _loop_in(lp):
				c.glow = 0.7
	for lp in robot_loops:
		if lp.get("right", false):
			for m in lp["members"]:
				plants[m].glow = 0.7
	_step_toys(delta)
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading():
		_grow()


## The kids' loops: lines and mixes fade; a loop holding two or more plants put down that are alike glows (the first
## time, the robot learns from it); one that comes to hold a mix fades.
func _step_loops(delta: float) -> void:
	for lp in loops.duplicate():
		if lp["fade"] >= 0.0:
			lp["fade"] -= delta
			if lp["fade"] <= 0.0:
				loops.erase(lp)
			continue
		if lp.get("sh_ver", -1) == _plants_ver:
			continue
		lp["sh_ver"] = _plants_ver
		var ins := _loop_in(lp).filter(func(c): return not c.lifted)
		if ins.size() < 2:
			lp["bloom"] = false
			continue
		var sh := shared_ways(ins)
		if sh.is_empty():
			lp["fade"] = 1.0   # a mix
			lp["bloom"] = false
			for c in ins:
				c.squish(1.0)
			Sfx.play("pop", 0.7)
			continue
		if not lp.get("bloom", false):
			lp["bloom"] = true
			lp["bloom_at"] = time
			Sfx.play("happy", 1.1)
			var mid := Vector2.ZERO
			for c in ins:
				mid += c.position / ins.size()
			_teach(sh, mid)


func _has_progress() -> bool:
	return touched or grow > 0


func _play_progress() -> bool:
	return _has_progress()


# ---------------------------------------------------------------- the guide

func _tutorial_on() -> bool:
	return _hand_ready()


func _hand_ready() -> bool:
	return play == "play" and grouping.is_empty() and _regroup_in < 0.0


func _guide_taught() -> bool:
	return k_used > 0 or grow > 0


## The hand: as the meadow opens, tapping the stone with the wish's number of dots; later (after HINT_WAIT seconds
## with no progress) tapping the eye sign while the robot looks the wrong way, else the right stone.
func _tutorial_move() -> Dictionary:
	if not _hand_ready() or not strokes.is_empty() or _any_held() or (not can.is_empty() and int(can["held"]) >= 0):
		return {}
	if _guide_taught() and time - goal_at < HINT_WAIT:
		return {}
	var side := clampi(hint_seat, 0, Players.count - 1)
	if robot_way != wish["way"] and wish["way"] in ways_here:
		return {"at": badge_pos(side)}
	return {"at": stone_pos(int(wish["k"]), side)}


# ---------------------------------------------------------------- the new things

## The new things this far grown, each where it is furthest from the kids' rows, the house buttons and each other.
func _place_toys() -> void:
	for i in mini(grow, TOYS.size()):
		var name: String = TOYS[i]
		if toys.has(name):
			continue
		if name == "butterflies":
			toys[name] = {"pos": CENTRE, "in": 1.0}
			for b in FLY_START:
				_add_butterfly()
			continue
		var best := 0.0
		var best_room := -INF
		for s in 72:
			var a := s * TAU / 72.0
			var room := INF
			for seat in Players.count:
				room = minf(room, maxf(0.0, absf(angle_difference(a, Players.seats[seat])) - 0.32))
			for h in HomeButton.SPOT_ANGLES:
				room = minf(room, absf(angle_difference(a, h)) - 0.1)
			for t in toys:
				if t != "butterflies":
					room = minf(room, absf(angle_difference(a, (toys[t]["pos"] - CENTRE).angle())) - 0.05)
			room -= absf(angle_difference(a, cloud_angle())) * 0.001   # (a tie goes towards the top)
			if room > best_room:
				best_room = room
				best = a
		var at := CENTRE + Vector2.from_angle(best) * float(TOY_R[name])
		toys[name] = {"pos": at, "in": 0.0}
		if name == "can":
			can = {"home": at, "pos": at, "held": -1, "tilt": 0.0, "drip": 0.0, "sprout": 0.0, "plip": 0.0}
		for c in plants:   # plants make room
			c.target_pos = _keep_clear(c.target_pos)


func _add_butterfly() -> void:
	var i := butterflies.size()
	var home := cloud_angle() + PI * 0.25 + i * TAU / 5.0 + 0.3
	var at := CENTRE + Vector2.from_angle(home) * 466.0
	butterflies.append({"pos": at, "rest": null, "home": home, "col": Color(FLY_COLOURS[i % FLY_COLOURS.size()]),
		"t": randf() * 3.0, "away": 0.0})


## A tap on a butterfly: it flutters off somewhere else for a while.
func _shoo(i: int) -> void:
	var b: Dictionary = butterflies[i]
	b["rest"] = null
	b["away"] = 2.5
	b["home"] = b["home"] + PI * 0.6
	Sfx.play("boop", 1.6)


func _splash(p: Vector2) -> void:
	pond_rings.append([p, 0.0])
	Sfx.play("splash", 1.1)
	if frog["hop"] >= 1.0:
		frog["pad"] = 1 - int(frog["pad"])
		frog["hop"] = 0.0
		Sfx.play("boop", 1.3)


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	_step_butterflies(delta)
	_step_can(delta)
	frog["hop"] = minf(1.0, frog["hop"] + delta / 0.55)
	for r in pond_rings:
		r[1] += delta
	pond_rings = pond_rings.filter(func(r): return r[1] < 1.2)
	for d in drops:
		d[1] += delta
	drops = drops.filter(func(d): return d[1] < 0.45)
	for s in sprouts:
		s[1] += delta


## Butterflies visit glowing plants (one each), and rest by the hedge when nothing glows. They glide (no darting).
func _step_butterflies(delta: float) -> void:
	var taken := []
	for b in butterflies:
		var r: Variant = b["rest"]
		if r != null and is_instance_valid(r) and r.glow > 0.0 and not r.lifted:
			taken.append(r)
		else:
			b["rest"] = null
	for b in butterflies:
		b["t"] += delta
		b["away"] = maxf(0.0, b["away"] - delta)
		if b["rest"] == null and b["away"] <= 0.0:
			var best: Card = null
			for c in plants:
				if c.glow > 0.0 and not c.lifted and not c in taken and is_instance_valid(c) and not c.tweened \
						and (best == null or c.position.distance_to(b["pos"]) < best.position.distance_to(b["pos"])):
					best = c
			if best != null:
				b["rest"] = best
				taken.append(best)
		var to: Vector2 = CENTRE + Vector2.from_angle(b["home"]) * 466.0
		var rc: Variant = b["rest"]
		if rc != null and is_instance_valid(rc):
			to = rc.position + Vector2(22, -28).rotated(rc.rotation)
		var k := 1.0 - exp(-1.8 * delta)
		b["pos"] = (b["pos"] as Vector2).lerp(to, k)


func _step_can(delta: float) -> void:
	if can.is_empty():
		return
	var held: int = can["held"]
	if held >= 0 and (not touches.has(held) or touches[held]["ignored"]):
		can["held"] = -1
		touches.erase(held)
		held = -1
	var to: Vector2 = can["home"] if held < 0 else touches[held]["pos"]
	can["pos"] = (can["pos"] as Vector2).lerp(to, 1.0 - exp(-(18.0 if held >= 0 else 6.0) * delta))
	can["tilt"] = lerpf(can["tilt"], 0.55 if held >= 0 else 0.0, 1.0 - exp(-8.0 * delta))
	if held < 0:
		return
	var rot := facing(can["pos"]) + float(can["tilt"])
	var spout: Vector2 = can["pos"] + Vector2(40, -10).rotated(rot)
	var spot: Vector2 = spout + Vector2(0, 30).rotated(facing(can["pos"]))
	can["drip"] = float(can["drip"]) + delta
	if can["drip"] >= 0.08:
		can["drip"] = 0.0
		drops.append([spout + Vector2(randf_range(-6, 6), 0), 0.0])
	can["plip"] = maxf(0.0, float(can["plip"]) - delta)
	var on_plant := false
	for c in plants:
		if c.position.distance_to(spot) < 55.0:
			on_plant = true
			if time - float(_watered.get(c, -10.0)) > 1.0:
				_watered[c] = time
				c._sway = Card.SWAY_SECONDS
				c._sway_amount = 0.8
				c.squish(0.4)
				if can["plip"] <= 0.0:
					can["plip"] = 0.25
					Sfx.play("plip", randf_range(0.9, 1.2))
	can["sprout"] = float(can["sprout"]) + delta
	var r := spot.distance_to(CENTRE)
	if not on_plant and can["sprout"] >= 0.35 and r > Robot.BODY_R + 40.0 and r < RIM_IN - 30.0:
		can["sprout"] = 0.0
		var at := spot + Vector2(randf_range(-14, 14), randf_range(-14, 14))
		if sprouts.all(func(s): return (s[0] as Vector2).distance_to(at) > 18.0):
			sprouts.append([at, 0.0, randi() % SPROUT_COLOURS.size()])
			if sprouts.size() > SPROUTS_MAX:
				sprouts.pop_front()
			if can["plip"] <= 0.0:
				can["plip"] = 0.25
				Sfx.play("plip", 1.3)


# ---------------------------------------------------------------- pictures, made as the meadow opens or grows

func _wish_key(w: int) -> String:
	return "groups play wish %s %d" % [wish.get("id", ""), w]


func _make_pics() -> void:
	var cards := []
	var seen := {}
	for it in wish["items"]:
		if seen.has(it["spec"]):
			continue
		seen[it["spec"]] = true
		var c := Card.new()
		c.item = it.duplicate()
		cards.append(c)
	early_cards(cards)
	var pics := []
	var reps: Array = wish["reps"]
	for w in int(wish["k"]) + 1:
		pics.append([_wish_key(w), WishCloud.HALF, _paint_wish.bind(reps, w)])
	for k in STONE_ANGLES:
		for used in [false, true]:
			pics.append(["groups stone %d %s" % [k, used], Vector2(STONE_SIZE, STONE_SIZE + 4.0), _paint_stone.bind(k, used)])
	for way in WAYS:
		pics.append(["groups play badge " + way, Vector2(BADGE_R + 4.0, BADGE_R + 12.0), _paint_badge.bind(way)])
	for col in LOOP_COLOURS:
		pics.append(["groups play bloom " + col.to_html(false), Vector2(10, 10), _paint_bloom.bind(col)])
	for col in FLY_COLOURS:
		pics.append(["groups play fly " + col, Vector2(26, 26), _paint_fly.bind(Color(col))])
	for i in SPROUT_COLOURS.size():
		pics.append(["groups play sprout %d" % i, Vector2(10, 12), _paint_sprout.bind(i)])
	pics.append(["groups play can", Vector2(52, 36), _paint_can])
	pics.append(["groups play pond", Vector2(POND_R + 8.0, POND_R * 0.8 + 8.0), _paint_pond])
	pics.append(["groups play frog", Vector2(18, 16), _paint_frog])
	early_pics(pics)


# ---------------------------------------------------------------- drawing

func _scenery_key() -> Array:
	return super() + [grow]


## The meadow (base lawn: long grass, wildflowers, hedge, the robot's clearing), in this look, with its extras.
func _paint_scenery() -> void:
	var lk: Array = LOOKS[look % LOOKS.size()]
	var lawn: Color = lk[0]
	draw_table(lawn)
	_draw_lawn(lawn)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1100 + look
	match lk[1]:
		"noon":   # dandelion clocks in the long grass
			for i in 14:
				var p := CENTRE + Vector2.from_angle(i * TAU / 14.0 + 0.2) * rng.randf_range(455.0, 470.0)
				cv.draw_line(p, p + (CENTRE - p).normalized() * 12.0, Color("9ab27a"), 2.0)
				cv.draw_circle(p, 7.0, Color(1, 1, 1, 0.75))
				cv.draw_circle(p, 2.0, Color("e8d9a8"))
		"rain":   # puddles and clover in the long grass
			for i in 8:
				var a := i * TAU / 8.0 + 0.4
				Items._ellipse(cv, CENTRE + Vector2.from_angle(a) * 458.0, 20.0, 9.0, Color("c9e0ee", 0.85), a + PI / 2.0)
				Items._ellipse(cv, CENTRE + Vector2.from_angle(a) * 458.0 + Vector2(-5, -2), 7.0, 2.5, Color(1, 1, 1, 0.6), a + PI / 2.0)
		"autumn":   # fallen leaves on the hedge and the grass
			for i in 40:
				var a := rng.randf() * TAU
				var col: Color = [Color("f2a649"), Color("e9c25a"), Color("df7a54")][i % 3]
				Items._ellipse(cv, CENTRE + Vector2.from_angle(a) * rng.randf_range(448.0, 500.0), 7.0, 3.5, col, rng.randf() * TAU)
		"evening":   # a warm glow round the rim and still lanterns of light in the hedge
			cv.draw_arc(CENTRE, 470.0, 0, TAU, 128, Color("f6b48f", 0.18), 26.0)
			for i in 12:
				var p := CENTRE + Vector2.from_angle(i * TAU / 12.0 + 0.1) * 490.0
				cv.draw_circle(p, 9.0, Color("f7d46b", 0.35))
				cv.draw_circle(p, 4.0, Color("fff3c4"))
		_:   # morning: dew on the grass
			for i in 18:
				var p := CENTRE + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(440.0, 470.0)
				cv.draw_circle(p, 3.0, Color(1, 1, 1, 0.7))


func _draw() -> void:
	make_early_pics()
	if toys.has("pond"):
		_draw_pond()
	for s in sprouts:
		var k := minf(1.0, float(s[1]) / 0.4)
		var sc := (1.0 + 0.25 * sin(k * PI)) * k
		Stamp.draw(cv, "groups play sprout %d" % s[2], Vector2(10, 12), _stamp_paint.bind(_paint_sprout.bind(s[2])), s[0],
			facing(s[0]), Color.WHITE, Vector2.ONE * maxf(sc, 0.01))
	_draw_robot_loops()
	for lp in loops:
		var a := 1.0 if lp["fade"] < 0.0 else clampf(lp["fade"], 0.0, 1.0)
		var pts: PackedVector2Array = lp["points"]
		if pts.size() < 2:
			continue
		if lp["fade"] < 0.0 and not lp.has("closed"):
			var closed := pts.duplicate()
			closed.append(pts[0])
			lp["closed"] = closed
		_crayon_line(lp["closed"] if lp["fade"] < 0.0 else pts, lp["colour"], 0.85 * a)
		if lp.get("bloom", false) and lp["fade"] < 0.0:
			_draw_blooms(lp)
	for s in strokes.values():
		if (s as PackedVector2Array).size() >= 2:
			_crayon_line(s, LOOP_COLOURS[loops.size() % LOOP_COLOURS.size()], 0.7)
	if not can.is_empty() and int(can["held"]) < 0:
		_draw_can(self)
	for side in Players.count:
		_draw_badge(side)
		for k in STONE_ANGLES:
			_draw_stone(k, side)
	draw_ripples()
	if over != null:
		over.queue_redraw()


## Little flowers sprouting along a glowing loop's line (each pops in, then stays still).
func _draw_blooms(lp: Dictionary) -> void:
	if not lp.has("bloom_pts"):
		var pts: PackedVector2Array = lp["closed"]
		var out := []
		var run := 0.0
		for i in range(1, pts.size()):
			run += pts[i - 1].distance_to(pts[i])
			if run >= 70.0:
				run = 0.0
				out.append(pts[i])
		lp["bloom_pts"] = out
	var key := "groups play bloom " + (lp["colour"] as Color).to_html(false)
	var since: float = time - float(lp.get("bloom_at", 0.0))
	var bp: Array = lp["bloom_pts"]
	for i in bp.size():
		var k := clampf((since - i * 0.06) / 0.35, 0.0, 1.0)
		if k <= 0.0:
			continue
		var sc := (1.0 + 0.3 * sin(k * PI)) * k
		Stamp.draw(cv, key, Vector2(10, 10), _stamp_paint.bind(_paint_bloom.bind(lp["colour"])), bp[i], facing(bp[i]),
			Color.WHITE, Vector2.ONE * sc)


func _draw_badge(side: int) -> void:
	var p := badge_pos(side)
	var s := 1.0 + (0.25 * sin(badge_pop / 0.6 * PI) if badge_pop >= 0.0 else 0.0)
	Stamp.draw(cv, "groups play badge " + robot_way, Vector2(BADGE_R + 4.0, BADGE_R + 12.0),
		_stamp_paint.bind(_paint_badge.bind(robot_way)), p, Players.facing(side), Color.WHITE, Vector2.ONE * s)


func _draw_stone(k: int, side: int) -> void:
	var p := stone_pos(k, side)
	var w := sin(stone_wobble[k] / 0.4 * PI) * 0.12
	stamp("groups stone %d %s" % [k, k == k_used], Vector2(STONE_SIZE, STONE_SIZE + 4.0),
		_paint_stone.bind(k, k == k_used), p, Players.facing(side) + w)


func _toy_scale(name: String) -> float:
	var k: float = toys[name]["in"]
	return (1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0) * minf(1.0, k * 3.0)


func _draw_pond() -> void:
	var t: Dictionary = toys["pond"]
	var s := _toy_scale("pond")
	if s <= 0.01:
		return
	var at: Vector2 = t["pos"]
	var rot := facing(at)
	Stamp.draw(cv, "groups play pond", Vector2(POND_R + 8.0, POND_R * 0.8 + 8.0), _stamp_paint.bind(_paint_pond), at, rot,
		Color.WHITE, Vector2.ONE * s)
	for r in pond_rings:
		var k: float = r[1] / 1.2
		cv.draw_arc(r[0], 8.0 + 30.0 * k, 0, TAU, 28, Color(1, 1, 1, 0.7 * (1.0 - k)), 3.0)
	var pads := [at + Vector2(-24, 10).rotated(rot) * s, at + Vector2(26, -8).rotated(rot) * s]
	var from: Vector2 = pads[1 - int(frog["pad"])]
	var to: Vector2 = pads[int(frog["pad"])]
	var hk: float = frog["hop"]
	var e := hk * hk * (3.0 - 2.0 * hk)
	var fp := from.lerp(to, e) + Vector2(0, -22.0 * sin(hk * PI)).rotated(rot)
	Stamp.draw(cv, "groups play frog", Vector2(18, 16), _stamp_paint.bind(_paint_frog), fp, rot, Color.WHITE,
		Vector2.ONE * s * (1.0 + 0.12 * sin(hk * PI)))


func _draw_can(ci: CanvasItem) -> void:
	var s := _toy_scale("can")
	if s <= 0.01:
		return
	var at: Vector2 = can["pos"]
	Stamp.draw(ci, "groups play can", Vector2(52, 36), _stamp_paint.bind(_paint_can), at, facing(at) + float(can["tilt"]),
		Color.WHITE, Vector2.ONE * s)


## Above the plants: the wish cloud, the butterflies, the can in a hand and its water.
func _draw_over() -> void:
	var at := cloud_at()
	if play == "play" and cloud_pop < 0.0:
		var w := mini(dots, int(wish["k"]))
		Stamp.draw(over, _wish_key(w), WishCloud.HALF, _stamp_paint.bind(_paint_wish.bind(wish["reps"], w)),
			at + Vector2(0, WishCloud.bob(time)), 0.0, Color.WHITE, Vector2.ONE * CLOUD_SCALE)
	else:
		var sw := WishCloud.swell(cloud_pop)
		if not sw.is_empty():
			var k: int = wish["k"]
			Stamp.draw(over, _wish_key(k), WishCloud.HALF, _stamp_paint.bind(_paint_wish.bind(wish["reps"], k)), at, 0.0,
				Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0] * CLOUD_SCALE)
	for b in butterflies:
		var p: Vector2 = b["pos"]
		var rc: Variant = b["rest"]
		var flying := true
		if rc != null and is_instance_valid(rc):
			flying = p.distance_to((rc as Card).position) > 50.0
		var wing := 1.0 - (0.15 * (0.5 + 0.5 * sin(float(b["t"]) * TAU * 1.2)) if flying else 0.0)
		var key: String = "groups play fly " + (b["col"] as Color).to_html(false)
		Stamp.draw(over, key, Vector2(26, 26), _stamp_paint.bind(_paint_fly.bind(b["col"])), p, facing(p), Color.WHITE,
			Vector2(wing, 1.0))
	for d in drops:
		var k: float = d[1] / 0.45
		over.draw_circle((d[0] as Vector2) + Vector2(0, 28.0 * k).rotated(facing(d[0])), 3.5, Color("8fc3e6", 1.0 - k))
	if not can.is_empty() and int(can["held"]) >= 0:
		_draw_can(over)


# ---------------------------------------------------------------- painting (each made once, as a stamp)

## The wish: one loop per group, each with one plant; the plants are alike in every way but the wished one.
func _paint_wish(reps: Array, w: int) -> void:
	var n := reps.size()
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, _r: float):
		var places := [[Vector2(-21, 6), 17.0, 11.0], [Vector2(19, 6), 17.0, 11.0]] if n == 2 \
			else [[Vector2(-26, 10), 13.0, 8.5], [Vector2(0, -10), 13.0, 8.5], [Vector2(26, 10), 13.0, 8.5]]
		for i in mini(n, places.size()):
			var p: Vector2 = at + places[i][0]
			var col: Color = LOOP_COLOURS[i % LOOP_COLOURS.size()]
			ci.draw_circle(p, places[i][1], Color(col, 0.16))
			ci.draw_arc(p, places[i][1], 0, TAU, 28, col, 3.0)
			Items.draw(ci, reps[i], p, places[i][2]), w, n)


## The robot's eye sign: a little eye on top, and the way it looks at plants now.
func _paint_badge(way: String) -> void:
	cv.draw_circle(Vector2(0, 4), BADGE_R, Color(0, 0, 0, 0.08))
	cv.draw_circle(Vector2.ZERO, BADGE_R, Color("fbf3e6"))
	cv.draw_arc(Vector2.ZERO, BADGE_R - 2.5, 0, TAU, 32, Color("6fa866"), 4.0)
	var eye := Vector2(0, -BADGE_R - 2.0)
	Items._ellipse(cv, eye, 12.0, 8.0, Color("6fa866"))
	Items._ellipse(cv, eye, 9.0, 5.5, Color("fffaf2"))
	cv.draw_circle(eye, 3.5, Color("4a3b33"))
	var grey := Color("9a8a7a")
	match way:
		"colour":
			for j in 3:
				cv.draw_circle(Vector2.from_angle(j * TAU / 3.0 - PI / 2.0) * 10.0 + Vector2(0, 3), 7.5,
					[Color("e27d8c"), Color("f5c242"), Color("6f8fc4")][j])
		"shape":
			cv.draw_arc(Vector2(-12, 8), 7.0, 0, TAU, 16, grey, 3.0)
			cv.draw_polyline(PackedVector2Array([Vector2(5, 15), Vector2(19, 15), Vector2(12, 2), Vector2(5, 15)]), grey, 3.0)
			var star := PackedVector2Array()
			for j in 11:
				star.append(Vector2(0, -6) + Vector2.from_angle(-PI / 2.0 + j * PI / 5.0) * (9.0 if j % 2 == 0 else 4.0))
			cv.draw_polyline(star, grey, 2.5)
		"size":
			cv.draw_line(Vector2(-21, 15), Vector2(21, 15), Color(grey, 0.5), 2.0)
			cv.draw_circle(Vector2(-12, 10), 5.0, Color("c79a6b"))   # a small one and a big one
			cv.draw_circle(Vector2(9, 4), 11.0, Color("c79a6b"))
		"type":
			for j in 5:
				cv.draw_circle(Vector2(-9, 3) + Vector2.from_angle(j * TAU / 5.0) * 6.0, 4.5, Color("f2b7c6"))
			cv.draw_circle(Vector2(-9, 3), 3.5, Color("f5c242"))
			Items._ellipse(cv, Vector2(11, 3), 6.0, 12.0, Color("8cc084"), 0.4)
			cv.draw_line(Vector2(8, 13), Vector2(14, -7), Color("6fa866"), 2.0)


func _paint_bloom(col: Color) -> void:
	for j in 5:
		cv.draw_circle(Vector2.from_angle(j * TAU / 5.0 - PI / 2.0) * 4.5, 4.0, col.lightened(0.25))
	cv.draw_circle(Vector2.ZERO, 3.0, Color("f7d46b"))


func _paint_fly(col: Color) -> void:
	Things.draw(cv, Things.plain("butterfly", col), Vector2.ZERO, 20.0)


func _paint_sprout(i: int) -> void:
	cv.draw_line(Vector2(0, 10), Vector2(0, 0), Color("6fa866"), 2.5)
	Items._ellipse(cv, Vector2(4, 6), 4.0, 2.0, Color("8cc084"), -0.5)
	var col: Color = SPROUT_COLOURS[i]
	for j in 5:
		cv.draw_circle(Vector2.from_angle(j * TAU / 5.0) * 3.5 + Vector2(0, -3), 3.0, col)
	cv.draw_circle(Vector2(0, -3), 2.0, Color("eeb050"))


func _paint_can() -> void:
	var body := Color("8fbfe0")
	Items._ellipse(cv, Vector2(-4, 26), 34.0, 8.0, Color(0, 0, 0, 0.07))
	cv.draw_line(Vector2(14, 4), Vector2(42, -14), body.darkened(0.1), 7.0)   # the spout
	Items._ellipse(cv, Vector2(44, -15), 7.0, 4.0, body.darkened(0.2), -0.6)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-26, -14), Vector2(18, -14), Vector2(20, 22), Vector2(-28, 22)]), 8.0, body)
	cv.draw_arc(Vector2(-6, -16), 15.0, PI, TAU, 14, body.darkened(0.15), 5.0)   # the handle
	cv.draw_line(Vector2(-18, -4), Vector2(-18, 14), Color(1, 1, 1, 0.5), 4.0)
	cv.draw_circle(Vector2(-2, 6), 5.0, Color("f2b7c6"))
	cv.draw_circle(Vector2(-2, 6), 2.0, Color("f7d46b"))


func _paint_pond() -> void:
	var w := POND_R
	var h := POND_R * 0.72
	Items._ellipse(cv, Vector2(0, 4), w + 6.0, h + 6.0, Color("cfc4a8"))   # stones round it
	Items._ellipse(cv, Vector2.ZERO, w, h, Color("9cc9e8"))
	Items._ellipse(cv, Vector2(-6, -4), w * 0.7, h * 0.55, Color("b5d9ef"))
	cv.draw_arc(Vector2(10, -8), 18.0, PI * 1.1, PI * 1.5, 8, Color(1, 1, 1, 0.6), 3.0)
	for pad in [Vector2(-24, 10), Vector2(26, -8)]:
		Items._ellipse(cv, pad, 15.0, 10.0, Color("7fae76"))
		cv.draw_line(pad, pad + Vector2(10, -5), Color("9ab27a"), 2.0)
	for j in 3:   # reeds
		var b := Vector2(-w + 6.0 + j * 7.0, -h * 0.4)
		cv.draw_line(b, b + Vector2(-2, -20 + j * 3), Color("6fa866"), 3.0)
		Items._ellipse(cv, b + Vector2(-2, -18 + j * 3), 2.5, 5.0, Color("b07d55"))


func _paint_frog() -> void:
	Items._ellipse(cv, Vector2(0, 3), 13.0, 10.0, Color("8cc084"))
	cv.draw_circle(Vector2(-6, -6), 5.0, Color("8cc084"))
	cv.draw_circle(Vector2(6, -6), 5.0, Color("8cc084"))
	cv.draw_circle(Vector2(-6, -7), 2.0, Color("4a3b33"))
	cv.draw_circle(Vector2(6, -7), 2.0, Color("4a3b33"))
	cv.draw_arc(Vector2(0, 2), 5.0, 0.3, PI - 0.3, 8, Color("5e9a6a"), 2.0)
	Items._ellipse(cv, Vector2(-8, 11), 5.0, 3.0, Color("6fa866"))
	Items._ellipse(cv, Vector2(8, 11), 5.0, 3.0, Color("6fa866"))
