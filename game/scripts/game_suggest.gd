extends "res://scripts/play_level.gd"
## Game 14: "You might like" (recommendations: AI suggests things from what you, and people like you, liked).
## Theme: a picnic. Picnic food (Things set "food") waits round the edge; each side of the table has a picnic mat.
## Put food you like on your mat and the robot suggests one more, as a card beside your mat: drag it onto the mat
## for "yes, please" (a heart), or anywhere else for "no, thanks".
##
## Level 1, more like this: the robot suggests the food most like what is on your mat (its clues: bowl, bread,
##          drink, cold, fruit). Three yeses: done.
## Level 2, friends like you: four pet friends have their picnics out too. The robot finds the friend whose picnic
##          is most like yours (a dotted line) and suggests something that friend has and you don't. Three yeses.
## Level 3, no helps too: the robot also learns from "no, thanks": after a no, it stops suggesting that food and
##          things like it. Three yeses, one of them after a no: done.
##
## A different picnic every run (the user, 23 Dec 2026: "make each level randomize for their challanges and increase
## their difficulty by level"): the cloth's foods are picked at random from the 12 picnic foods, and the robot only
## suggests foods that are on the cloth (a kid can't take what isn't there). Harder each level: 6 different foods
## (two twice) in level 1, 7 in level 2, 8 in level 3, and level 3's cloth always has two look-alike foods (NEAR), so
## saying no to one really pushes the other away. Level 2's four friends are random pets with random favourites
## from the cloth, and every food on the cloth is someone's favourite. `fixed = true` plays the old picnic (FOODS,
## FRIENDS) so the checks can expect exact suggestions.

const MAT_ANGLES := [0.0, 90.0, 180.0, 270.0]
const MAT_R := 335.0
const MAT_SIZE := 80.0
const TIP_R := 195.0               # the robot's suggestion, between the robot and the mat
const FRIEND_ANGLES := [45.0, 135.0, 225.0, 315.0]
const FRIEND_R := 335.0
const FRIEND_SIZE := 58.0
const FOOD_R := 455.0
const FOOD_ANGLES := [22.5, 67.5, 112.5, 157.5, 202.5, 247.5, 292.5, 337.5]
const CARD_SCALE := 0.7
const TIP_SCALE := 0.6
const ON_MAT_SCALE := 0.45
const MAT_HOLDS := 4
const SUGGEST_AFTER := 0.9
const YES_TO_WIN := 3
const HINT_AFTER := 10.0
const HINT_EVERY := 5.0
const FOODS := ["noodles", "sandwich", "juice", "riceball", "watermelon", "popsicle", "sandwich", "juice"]
## Level 2's friends and their picnics.
const FRIENDS := [
	{"pet": "dog", "likes": ["sandwich", "riceball", "noodles"]},
	{"pet": "cat", "likes": ["noodles", "juice", "riceball"]},
	{"pet": "bunny", "likes": ["watermelon", "juice", "sandwich"]},
	{"pet": "bird", "likes": ["popsicle", "watermelon", "juice"]},
]
const UNIQUE := [6, 7, 8]          # different foods on the cloth, by level (the rest of the 8 places repeat some)
const NEAR := 0.35                 # level 3: two foods closer than this (clue distance) count as look-alikes
const NOT_FRIENDS := ["goldfish"]  # pets that don't sit on a picnic blanket
const NO_WEIGHT := 0.8             # level 3: how much a "no" pushes away foods like it
const GRASS := [Color("e4efd2"), Color("eef0d0"), Color("f0e6d6")]   # the lawn by level: morning, noon, sunset

const TEXT := {
	"en": {"learned": "The robot suggests things from what we like, and what friends like us like!"},
	"ms": {"learned": "Robot mencadangkan benda daripada apa yang kita suka, dan apa yang kawan seperti kita suka!"},
	"zh": {"learned": "机器人根据我们喜欢的东西，还有和我们一样的朋友喜欢的东西来推荐！"},
}

var fixed := false                 # true: the old hand-made picnic (FOODS, FRIENDS), for the checks
var edge: Array = []               # the food kind at each place round the edge (8, some repeat)
var friends: Array = []            # level 2's friends: {"pet", "likes"}, picked each level
var foods: Array = []              # the food cards round the edge, by place
var mats: Array[Dictionary] = []   # per mat: cards (on the mat), tip (the suggested card or null), no, wait, friend, hearts
var yes := 0
var yes_after_no := 0
var idle_time := 0.0
var hint_time := 0.0


func _ready() -> void:
	super()
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	if fixed:
		edge = FOODS.duplicate()
		friends = FRIENDS.duplicate(true)
	else:
		edge = make_edge(n)
		friends = make_friends(edge_kinds())
	phase_time = 0.0
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	foods.clear()
	for j in FOOD_ANGLES.size():
		foods.append(_food_card(edge[j], food_pos(j)))
	mats.clear()
	for i in MAT_ANGLES.size():
		mats.append({"cards": [], "tip": null, "no": [], "wait": -1.0, "friend": -1, "hearts": 0, "said_no": false})
	yes = 0
	yes_after_no = 0
	idle_time = 0.0
	hint_time = 0.0


func _food_card(kind: String, at: Vector2) -> Card:
	var c := _new_card(Things.make(kind), at)
	c.scale = Vector2.ONE * 0.1
	c.target_scale = CARD_SCALE
	return c


# ---------------------------------------------------------------- a new picnic each level

## The different foods on the cloth, in the order they first appear.
func edge_kinds() -> Array:
	var out := []
	for k in edge:
		if not k in out:
			out.append(k)
	return out


## The cloth for level `n`: UNIQUE[n-1] different foods from the set, the rest of the 8 places repeating some of them,
## never the same food side by side. Level 3 always has a look-alike pair (closer than NEAR).
static func make_edge(n: int) -> Array:
	var want: int = UNIQUE[clampi(n - 1, 0, UNIQUE.size() - 1)]
	var all: Array = Things.SETS["food"].duplicate()
	var kinds := []
	if n >= 3:
		var pairs := []
		for a in all.size():
			for b in range(a + 1, all.size()):
				if -alike(all[a], all[b]) < NEAR:
					pairs.append([all[a], all[b]])
		kinds = pairs.pick_random().duplicate()
	all.shuffle()
	for k in all:
		if kinds.size() >= want:
			break
		if not k in kinds:
			kinds.append(k)
	var places := kinds.duplicate()
	var extra := kinds.duplicate()
	extra.shuffle()
	while places.size() < FOOD_ANGLES.size():
		places.append(extra[places.size() % extra.size()])
	for _try in 60:   # no food next to itself (the cloth goes round, so the last place is next to the first)
		places.shuffle()
		var ok := true
		for j in places.size():
			if places[j] == places[(j + 1) % places.size()]:
				ok = false
		if ok:
			break
	return places


## Four friends for level 2: different pets, three favourites each from the cloth's foods, every food someone's
## favourite, and no two friends with the same favourites.
static func make_friends(kinds: Array) -> Array:
	var pets: Array = []
	for k in Things.SETS["pets"]:
		if not k in NOT_FRIENDS:
			pets.append(k)
	for _try in 100:
		pets.shuffle()
		var order := kinds.duplicate()
		order.shuffle()
		var out := []
		for f in 4:
			out.append({"pet": pets[f], "likes": []})
		for j in order.size():   # every food goes to someone first
			if out[j % 4]["likes"].size() < 3:
				out[j % 4]["likes"].append(order[j])
		for d in out:            # then fill up to three each
			var rest := kinds.duplicate()
			rest.shuffle()
			for k in rest:
				if d["likes"].size() >= 3:
					break
				if not k in d["likes"]:
					d["likes"].append(k)
			d["likes"].shuffle()
		var sets := {}
		for d in out:
			var key: Array = d["likes"].duplicate()
			key.sort()
			sets[str(key)] = true
		if sets.size() == 4:
			return out
	return FRIENDS.duplicate(true)


# ---------------------------------------------------------------- places

func food_pos(j: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(FOOD_ANGLES[j])) * FOOD_R


func mat_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(MAT_ANGLES[i])) * MAT_R


func tip_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(MAT_ANGLES[i])) * TIP_R


func friend_pos(f: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(FRIEND_ANGLES[f])) * FRIEND_R


func mat_at(p: Vector2) -> int:
	for i in mats.size():
		if p.distance_to(mat_pos(i)) <= MAT_SIZE + 20.0:
			return i
	return -1


## Where the k-th food on mat `i` sits (up to four, in a little square).
func on_mat_pos(i: int, k: int) -> Vector2:
	var offs := [Vector2(-30, -30), Vector2(30, -30), Vector2(-30, 30), Vector2(30, 30)]
	return mat_pos(i) + (offs[k] as Vector2).rotated(facing(mat_pos(i)))


func kinds_on(i: int) -> Array:
	var out := []
	for c in mats[i]["cards"]:
		out.append(c.item["kind"])
	return out


# ---------------------------------------------------------------- suggesting

## The food clues the robot compares (Things.features after r, g, b, size: bowl, bread, drink, cold, fruit).
static func clues(kind: String) -> PackedFloat32Array:
	return PackedFloat32Array(Things.KINDS[kind]["clues"])


static func alike(a: String, b: String) -> float:
	var x := clues(a)
	var y := clues(b)
	var d := 0.0
	for k in x.size():
		d += (x[k] - y[k]) * (x[k] - y[k])
	return -sqrt(d)   # higher is more alike


## The friend whose picnic shares the most with mat `i` (the first one on a tie), or -1 with nothing in common.
func best_friend(i: int) -> int:
	var have := kinds_on(i)
	var best := -1
	var best_n := 0
	for f in friends.size():
		var n := 0
		for k in friends[f]["likes"]:
			if k in have:
				n += 1
		if n > best_n:
			best_n = n
			best = f
	return best


## What the robot suggests for mat `i`: "" when it has nothing to go on or nothing left to suggest.
func suggestion(i: int) -> String:
	var have := kinds_on(i)
	var no: Array = mats[i]["no"]
	if have.is_empty():
		return ""
	var pool := []
	for k in edge_kinds():   # only foods on the cloth
		if not k in have and not k in no:
			pool.append(k)
	if pool.is_empty():
		return ""
	if level_no == 2:
		var f := best_friend(i)
		mats[i]["friend"] = f
		if f >= 0:
			for k in friends[f]["likes"]:
				if k in pool:
					return k
	var best := ""
	var best_s := -INF
	for k in pool:
		var s := -INF
		for h in have:
			s = maxf(s, alike(k, h))
		if level_no == 3:
			for n in no:
				s -= NO_WEIGHT * maxf(0.0, 2.0 + alike(k, n))   # close to something you said no to: less likely
		if s > best_s:
			best_s = s
			best = k
	return best


func _suggest(i: int) -> void:
	var k := suggestion(i)
	if k == "":
		return
	var c := _food_card(k, tip_pos(i))
	c.target_scale = TIP_SCALE
	c.wobble = 0.6
	mats[i]["tip"] = c
	robot.face_toward(mat_pos(i))
	robot.set_mood("think", 0.6)
	Sfx.play("pop", 1.2)


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage != "play":
		return out
	for c in foods:
		if c != null and is_instance_valid(c) and not c.tweened:
			out.append(c)
	for d in mats:
		var t: Card = d["tip"]
		if t != null and is_instance_valid(t) and not t.tweened:
			out.append(t)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	idle_time = 0.0
	var i := mat_at(c.target_pos)
	var tip_of := -1
	for m in mats.size():
		if mats[m]["tip"] == c:
			tip_of = m
	var j := foods.find(c)
	if j >= 0:
		# A food from the edge: a fresh one takes its place there.
		if i < 0:
			c.target_pos = food_pos(j)
			c.target_rot = facing(c.target_pos)
			return
		foods[j] = _food_card(c.item["kind"], food_pos(j))
		_put_on_mat(i, c)
		return
	if tip_of >= 0:
		mats[tip_of]["tip"] = null
		if i == tip_of:
			# Yes, please.
			_put_on_mat(i, c)
			mats[i]["hearts"] += 1
			yes += 1
			if mats[i]["said_no"]:
				yes_after_no += 1
			robot.set_mood("happy", 0.8)
			Sfx.play("happy")
			_check_won()
		else:
			# No, thanks: the robot remembers, and it shrinks away.
			mats[tip_of]["no"].append(c.item["kind"])
			mats[tip_of]["said_no"] = true
			mats[tip_of]["wait"] = 0.0
			robot.set_mood("think", 0.6)
			_shrink(c)


func _put_on_mat(i: int, c: Card) -> void:
	var cards: Array = mats[i]["cards"]
	if cards.size() >= MAT_HOLDS:
		_shrink(cards.pop_front())   # the mat is full: the oldest food is eaten up
	cards.append(c)
	for k in cards.size():
		var cc: Card = cards[k]
		cc.target_pos = on_mat_pos(i, k)
		cc.target_rot = facing(mat_pos(i))
		cc.target_scale = ON_MAT_SCALE
	Sfx.play("drop")
	var old: Card = mats[i]["tip"]
	if old != null and is_instance_valid(old):
		_shrink(old)   # a new food changes what the robot would suggest
		mats[i]["tip"] = null
	mats[i]["wait"] = 0.0


func _shrink(c: Card) -> void:
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.tween_callback(c.queue_free)


func _check_won() -> void:
	if yes >= YES_TO_WIN and (level_no < 3 or yes_after_no > 0):
		_level_won()


func _play_progress() -> bool:
	return yes > 0 or mats.any(func(d): return not d["cards"].is_empty())


func _play_step(delta: float) -> void:
	idle_time += delta
	for i in mats.size():
		var d: Dictionary = mats[i]
		if d["wait"] >= 0.0 and d["tip"] == null:
			d["wait"] += delta
			if d["wait"] >= SUGGEST_AFTER:
				d["wait"] = -1.0
				_suggest(i)
	hint_time += delta
	if idle_time > HINT_AFTER and hint_time > HINT_EVERY:
		hint_time = 0.0
		for d in mats:
			var t: Card = d["tip"]
			if t != null and is_instance_valid(t):
				t.wobble = 0.8   # a suggestion waiting for a yes or a no


# ---------------------------------------------------------------- drawing
# Theme (as on the start map, rim f2a649): a picnic on the lawn. The food waits on a long orange-checked picnic
# cloth round the edge, each on its own plate; four gingham mats with pom-poms, one per side; little flowers in the
# grass. Each level is a time of day (GRASS, CLOTH): morning, noon, sunset. Nothing new moves.

const ACCENT := Color("f2a649")
const CLOTH := [Color("fdf6e8"), Color("fcf1d8"), Color("f9e6d8")]   # the picnic cloth by level
const DECOR := [["daisy", "butterfly", "tulip", "daisy", "tulip", "butterfly", "daisy", "tulip"],
	["sunflower", "daisy", "bee", "sunflower", "daisy", "sunflower", "bee", "daisy"],
	["tulip", "ladybird", "mapleleaf", "tulip", "mapleleaf", "ladybird", "tulip", "mapleleaf"]]
const DECOR_R := 245.0

var _decor := {}     # per level: the flowers in the grass, made once
var _tufts := []     # grass tufts: [position, size], made once


func _lvl() -> int:
	return (level_no - 1) % GRASS.size()


func _decor_items() -> Array:
	if not _decor.has(_lvl()):
		var out := []
		for k in DECOR[_lvl()]:   # plain items (not Things.make), so drawing never uses the game's random numbers
			out.append({"kind": k, "apple": false, "colour": Things.KINDS[k]["colour"], "size": 1.0})
		_decor[_lvl()] = out
	return _decor[_lvl()]


func _tuft_list() -> Array:
	if _tufts.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 14
		while _tufts.size() < 46:
			var q := CENTRE + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(150.0, 385.0)
			_tufts.append([q, rng.randf_range(0.7, 1.2)])
	return _tufts


func _draw() -> void:
	var lv := _lvl()
	var grass: Color = GRASS[lv]
	draw_table(grass)
	for t in _tuft_list():   # a few soft grass tufts
		var q: Vector2 = t[0]
		var sz: float = t[1]
		for k in 3:
			draw_line(q + Vector2((k - 1) * 5.0, 0) * sz, q + Vector2((k - 1) * 8.0, -12.0 + absf(k - 1) * 4.0) * sz,
				grass.darkened(0.1), 3.0)
	# Little flowers and bugs in the grass, between the mats and the friends' blankets.
	var items := _decor_items()
	for k in items.size():
		var q := CENTRE + Vector2.from_angle(deg_to_rad(22.5 + 45.0 * k)) * DECOR_R
		draw_set_transform(q, facing(q), Vector2.ONE)
		Things.draw(self, items[k], Vector2.ZERO, 22.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_picnic_cloth(lv)
	for j in FOOD_ANGLES.size():   # a plate under each food
		var q := food_pos(j)
		draw_circle(q + Vector2(3, 5), 47.0, Color(0, 0, 0, 0.07))
		draw_circle(q, 47.0, Color("fffdf8"))
		draw_circle(q, 37.0, Color("f6efe2"))
		draw_arc(q, 42.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.9), 4.0)
	if level_no == 2:
		for f in friends.size():
			_draw_friend(f)
		for i in mats.size():
			var f: int = mats[i]["friend"]
			if f >= 0 and mats[i]["tip"] != null:
				_dotted(mat_pos(i), friend_pos(f))
	for i in mats.size():
		_draw_mat(i)
	draw_level_dots()
	draw_ripples()


## The picnic cloth round the edge: cream with orange checks, a soft shadow and stitched edges.
func _draw_picnic_cloth(lv: int) -> void:
	var w := 112.0
	draw_arc(CENTRE, FOOD_R + 3.0, 0, TAU, 128, Color(0, 0, 0, 0.06), w + 6.0)
	draw_arc(CENTRE, FOOD_R, 0, TAU, 128, CLOTH[lv], w)
	for k in 3:   # the bands going round
		draw_arc(CENTRE, FOOD_R - 37.0 + k * 37.0, 0, TAU, 128, Color(ACCENT, 0.13), 16.0)
	for k in 64:   # the bands going across
		var d := Vector2.from_angle(k * TAU / 64.0)
		draw_line(CENTRE + d * (FOOD_R - w * 0.5), CENTRE + d * (FOOD_R + w * 0.5), Color(ACCENT, 0.13), 13.0)
	for side in [-1.0, 1.0]:
		var r: float = FOOD_R + side * (w * 0.5 - 7.0)
		for k in 72:
			var a := k * TAU / 72.0
			draw_arc(CENTRE, r, a, a + TAU / 144.0, 4, Color(ACCENT, 0.55), 3.0)


## A picnic mat: a round gingham blanket with pom-poms, and a heart on its outer rim for every yes.
func _draw_mat(i: int) -> void:
	var p := mat_pos(i)
	var cols := [Color("e27d8c"), Color("8fbfe0"), Color("f5c242"), Color("8cc084")]
	var col: Color = cols[i % cols.size()]
	draw_circle(p + Vector2(4, 7), MAT_SIZE + 2.0, Color(0, 0, 0, 0.07))
	for k in 20:   # little pom-poms round the edge
		draw_circle(p + Vector2.from_angle(k * TAU / 20.0) * (MAT_SIZE + 3.0), 4.5, col.lerp(Color.WHITE, 0.25))
	draw_circle(p, MAT_SIZE, Color("fffaf2"))
	draw_set_transform(p, facing(p), Vector2.ONE)
	for k in range(-3, 4):   # gingham: see-through stripes both ways, clipped to the circle
		var x := k * 24.0
		var h := sqrt(maxf(0.0, MAT_SIZE * MAT_SIZE - x * x))
		draw_line(Vector2(x, -h), Vector2(x, h), Color(col, 0.22), 11.0)
		draw_line(Vector2(-h, x), Vector2(h, x), Color(col, 0.22), 11.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_arc(p, MAT_SIZE - 2.0, 0, TAU, 48, Color(col, 0.75), 6.0)
	draw_arc(p, MAT_SIZE - 14.0, PI * 1.1, PI * 1.45, 12, Color(1, 1, 1, 0.75), 5.0)   # a shine
	for h in mini(mats[i]["hearts"], 6):
		var a := deg_to_rad(MAT_ANGLES[i]) + (h - 2.5) * 0.28
		_heart(p + Vector2.from_angle(a) * (MAT_SIZE + 2.0), 9.0)


## A friend's picnic (level 2): a small dotted blanket with the pet in the middle and its three favourites round it.
func _draw_friend(f: int) -> void:
	var p := friend_pos(f)
	draw_circle(p + Vector2(3, 5), FRIEND_SIZE + 1.0, Color(0, 0, 0, 0.07))
	draw_circle(p, FRIEND_SIZE, Color("fbf3e6"))
	for k in 10:   # orange polka dots
		draw_circle(p + Vector2.from_angle(k * TAU / 10.0 + 0.3) * (FRIEND_SIZE - 12.0), 4.0, Color(ACCENT, 0.35))
	draw_arc(p, FRIEND_SIZE - 2.0, 0, TAU, 40, Color(ACCENT, 0.6), 4.0)
	Things.draw(self, {"kind": friends[f]["pet"], "colour": Things.KINDS[friends[f]["pet"]]["colour"], "size": 1.0}, p, 22.0)
	var likes: Array = friends[f]["likes"]
	for k in likes.size():
		var q := p + Vector2.from_angle(facing(p) + PI / 2.0 + k * TAU / 3.0) * 38.0
		Things.draw(self, {"kind": likes[k], "colour": Things.KINDS[likes[k]]["colour"], "size": 1.0}, q, 13.0)


func _heart(p: Vector2, r: float) -> void:
	draw_circle(p + Vector2(-r * 0.45, -r * 0.2), r * 0.55, Color("e27d8c"))
	draw_circle(p + Vector2(r * 0.45, -r * 0.2), r * 0.55, Color("e27d8c"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-r, 0), p + Vector2(r, 0), p + Vector2(0, r * 1.0)]), Color("e27d8c"))
	draw_circle(p + Vector2(-r * 0.55, -r * 0.35), r * 0.18, Color(1, 1, 1, 0.6))


func _dotted(a: Vector2, b: Vector2) -> void:
	var n := int(a.distance_to(b) / 16.0)
	for k in range(1, n):
		draw_circle(a.lerp(b, float(k) / n), 3.5, Color("c9a27a"))
