extends "res://scripts/play_level.gd"
## Game 14: "You might like" (recommendations: AI suggests things from what you, and people like you, liked).
## Theme: a picnic. Picnic food (Things set "food") waits round the edge; each side of the table has a picnic mat.
## Put food you like on your mat and the robot suggests one more, as a card beside your mat: drag it onto the mat
## for "yes, please" (a heart), or hand it back to the robot for "no, thanks" (a soft ring round the robot shows
## where, while a suggestion is carried).
##
## Things stay put (the user, 24 Dec 2026: kids are small and the table is big, "they can drag and drop on like around
## the middle to pick it up again and drag it to the other end ... it will encourage team work"): a food or a
## suggestion let go on the open grass stays there, for anyone to pick up and carry on. Food let go back on the cloth
## goes home to its plate; a suggestion let go on the cloth or on someone else's mat goes back beside its own mat.
## Resting things keep off the robot (REST_CLEAR), and at most RESTING_MAX foods lie about (the oldest goes home).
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
##
## 1 to 4 players (docs/PLAYERS-PLAN.md): with one player, four mats, one per side, as always. With 2 to 4, one mat
## per player, in front of them and upright for them; the eight food plates are shared out over the players' slices
## (none right in front of a mat); level 2's friends and the little flowers sit between the mats. Each kid's
## suggestions come to their own mat; the robot in the middle is everyone's.
## Every kid finishes their part (the user, 24 Dec 2026: a level moved on before every kid was done): with 2 to 4
## players each mat needs its own three yeses (level 3: one of them after that mat's own no), shown by a light on
## the cloth in front of the mat (Players.draw_part_lights, LIGHT_R); the level ends when every light is on. A kid
## who is done can still help: suggestions and food can be carried to any mat.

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
const YES_TO_WIN := 3              # 1 player: in all; 2 to 4: on each mat
const YES_TO_WIN_TOP := 4          # the top stage (stage 4, again and again): level 3 needing more yeses, two after a no
const LIGHT_R := 462.0             # each seat's light: on the cloth right in front of its mat (no plate there)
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
const REST_CLEAR := 140.0          # resting things keep this far from the middle (the robot takes taps and the no's)
const RESTING_MAX := 6             # foods lying on the grass at most: one more and the oldest goes home
const NO_R := Robot.BODY_R + 30.0  # a suggestion let go this close to the robot: "no, thanks"
const CLOTH_IN := FOOD_R - 60.0    # let go further out than this: on the picnic cloth (home for food)
const NOT_FRIENDS := ["goldfish"]  # pets that don't sit on a picnic blanket
const NO_WEIGHT := 0.8             # level 3: how much a "no" pushes away foods like it
const GRASS := [Color("e4efd2"), Color("eef0d0"), Color("f0e6d6"), Color("e6f0dc")]   # the lawn by level: morning, noon, sunset; top: spring blossom
## With 2 to 4 players: where each player's food plates sit, in degrees from their seat, by player count and how many
## plates they get (Players.share(8)). Never right in front of the mat, where a plate would touch it.
const FOOD_OFFSETS := {2: {4: [-60.0, -20.0, 20.0, 60.0]}, 3: {3: [-46.0, -22.0, 22.0], 2: [-22.0, 22.0]},
	4: {2: [-22.0, 22.0]}}
## Level 2's four friends with 3 players (mats at 90, 210 and 330 degrees): one in each gap, two in the widest.
const FRIEND_ANGLES_3 := [30.0, 150.0, 250.0, 290.0]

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
var mat_angles: Array = MAT_ANGLES.duplicate()        # degrees; set for the players at the start of each level
var food_angles: Array = FOOD_ANGLES.duplicate()
var friend_angles: Array = FRIEND_ANGLES.duplicate()
var decor_angles: Array = [22.5, 67.5, 112.5, 157.5, 202.5, 247.5, 292.5, 337.5]
var yes := 0
var yes_after_no := 0
var idle_time := 0.0
var hint_time := 0.0
var resting: Array[Card] = []      # foods let go on the open grass: they stay, for anyone to carry on (RESTING_MAX)
var _yes_log: Array = []           # this level's yeses, for the thought bubble: {mat, had, got, pet, likes, no}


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
	_lay_out()
	phase_time = 0.0
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	foods.clear()
	resting.clear()
	for j in food_angles.size():
		foods.append(_food_card(edge[j], food_pos(j)))
	mats.clear()
	for i in mat_angles.size():
		mats.append({"cards": [], "tip": null, "no": [], "wait": -1.0, "friend": -1, "hearts": 0, "said_no": false,
			"yes_after_no": 0})
	yes = 0
	yes_after_no = 0
	idle_time = 0.0
	hint_time = 0.0
	_yes_log.clear()


func _food_card(kind: String, at: Vector2) -> Card:
	var c := _new_card(Things.make(kind), at)
	c.scale = Vector2.ONE * 0.1
	c.target_scale = CARD_SCALE
	return c


## Where the mats, plates, friends and flowers go for the players (read once a level, from Players).
func _lay_out() -> void:
	decor_angles = []
	if Players.count <= 1:
		mat_angles = MAT_ANGLES.duplicate()
		food_angles = FOOD_ANGLES.duplicate()
		friend_angles = FRIEND_ANGLES.duplicate()
		for k in 8:
			decor_angles.append(22.5 + 45.0 * k)
		return
	mat_angles = []
	food_angles = []
	var share := Players.share(FOOD_ANGLES.size())
	for i in Players.count:
		var seat := rad_to_deg(Players.seats[i])
		mat_angles.append(seat)
		for off in FOOD_OFFSETS[Players.count][share[i]]:
			food_angles.append(seat + off)
		decor_angles.append(seat - 22.5)
		decor_angles.append(seat + 22.5)
	friend_angles = FRIEND_ANGLES_3.duplicate() if Players.count == 3 else FRIEND_ANGLES.duplicate()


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
	return CENTRE + Vector2.from_angle(deg_to_rad(food_angles[j])) * FOOD_R


func mat_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(mat_angles[i])) * MAT_R


func tip_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(mat_angles[i])) * TIP_R


func friend_pos(f: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(friend_angles[f])) * FRIEND_R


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


## Something let go. A food: onto a mat (it goes on it, and a fresh one comes to its plate), onto the cloth (back to
## its plate), or anywhere else on the grass (it stays there). A suggestion: onto its own mat (yes, please), onto the
## robot (no, thanks), onto the cloth or another mat (back beside its mat), or anywhere else (it stays, still waiting).
func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	idle_time = 0.0
	resting.erase(c)
	var p := c.target_pos
	var i := mat_at(p)
	var tip_of := -1
	for m in mats.size():
		if mats[m]["tip"] == c:
			tip_of = m
	var j := foods.find(c)
	if j >= 0:
		if i >= 0:
			foods[j] = _food_card(c.item["kind"], food_pos(j))
			_put_on_mat(i, c)
		elif p.distance_to(CENTRE) > CLOTH_IN:
			_food_home(c)
		else:
			_rest(c)
		return
	if tip_of < 0:
		return
	if i == tip_of:
		# Yes, please.
		_log_yes(i, c.item["kind"])
		mats[tip_of]["tip"] = null
		_put_on_mat(i, c)
		mats[i]["hearts"] += 1
		yes += 1
		if mats[i]["said_no"]:
			yes_after_no += 1
			mats[i]["yes_after_no"] += 1
		robot.set_mood("happy", 0.8)
		Sfx.play("happy")
		goal_reached()
		_check_won()
	elif p.distance_to(CENTRE) <= NO_R:
		# No, thanks: handed back to the robot, which remembers; the card shrinks away.
		mats[tip_of]["tip"] = null
		mats[tip_of]["no"].append(c.item["kind"])
		mats[tip_of]["said_no"] = true
		mats[tip_of]["wait"] = 0.0
		robot.set_mood("think", 0.6)
		goal_reached()
		_shrink(c)
	elif i >= 0 or p.distance_to(CENTRE) > CLOTH_IN:
		c.target_pos = tip_pos(tip_of)   # not its mat, and not the grass: back beside its own mat
		c.target_rot = facing(c.target_pos)
		c.target_scale = TIP_SCALE
	else:
		_keep_clear(c)   # it stays where it was let go, still this mat's suggestion
		c.target_scale = TIP_SCALE


## A food goes back to its plate on the cloth.
func _food_home(c: Card) -> void:
	var j := foods.find(c)
	if j < 0:
		return
	resting.erase(c)
	c.target_pos = food_pos(j)
	c.target_rot = facing(c.target_pos)
	c.target_scale = CARD_SCALE


## A food stays on the grass where it was let go (nudged off the robot), the newest RESTING_MAX of them.
func _rest(c: Card) -> void:
	_keep_clear(c)
	c.target_scale = CARD_SCALE
	resting.append(c)
	while resting.size() > RESTING_MAX:
		var oldest: Card = null
		for r in resting:
			if not r.lifted:
				oldest = r
				break
		if oldest == null:
			break
		_food_home(oldest)


## Nudges a card let go on the grass off the robot, so the robot's taps and no's stay free.
func _keep_clear(c: Card) -> void:
	var off := c.target_pos - CENTRE
	if off.length() < REST_CLEAR:
		c.target_pos = CENTRE + (off.normalized() if off.length() > 1.0 else Vector2.DOWN) * REST_CLEAR
	c.target_rot = facing(c.target_pos)


## Whether a kid is carrying a suggestion right now (the robot then shows where "no, thanks" goes).
func tip_held() -> bool:
	for t in touches.values():
		var c = t["card"]
		if c != null and is_instance_valid(c) and mats.any(func(d): return d["tip"] == c):
			return true
	return false


## Level 3 still needs a "no, thanks", and the table has been quiet a while: the robot's ring shows (steady).
func no_hint() -> bool:
	if level_no != 3 or stage != "play" or idle_time <= HINT_AFTER:
		return false
	if Players.count <= 1:
		return yes_after_no == 0 and not mats.any(func(d): return d["said_no"]) \
			and mats.any(func(d): return d["tip"] != null)
	# 2 to 4 players: a mat still needs its own no, and has a suggestion waiting
	return mats.any(func(d): return d["tip"] != null and not d["said_no"] and d["yes_after_no"] == 0)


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
	goal_reached()


func _shrink(c: Card) -> void:
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.tween_callback(c.queue_free)


func _check_won() -> void:
	if Players.count <= 1:
		if yes >= yes_to_win() and (level_no < 3 or yes_after_no >= yes_after_no_needed()):
			_level_won()
	elif range(mats.size()).all(part_done):
		_level_won()


## With 2 to 4 players: mat i's part is done (its own three yeses; in level 3 one of them after its own no).
func part_done(i: int) -> bool:
	var d: Dictionary = mats[i]
	return d["hearts"] >= yes_to_win() and (level_no < 3 or d["yes_after_no"] >= yes_after_no_needed())


func yes_to_win() -> int:
	return YES_TO_WIN_TOP if top else YES_TO_WIN


## Level 3: yeses needed after a "no, thanks" (the robot really learned from the no).
func yes_after_no_needed() -> int:
	return 2 if top else 1


## Each seat's light (2 to 4 players).
func part_lights() -> Array:
	var out := []
	for i in mats.size():
		out.append(part_done(i))
	return out


# ---------------------------------------------------------------- the robot's thought bubble

const THOUGHT_INK := Color("8a7a6e")
const THOUGHT_NO := Color("d06a64")   # the cross over a "no, thanks"

## Notes a yes on mat i (the food `got`) for the thought bubble: what the mat had before, the friend whose picnic the
## suggestion came from (level 2) and the mat's "no, thanks" so far (level 3). Copies: the level clears its own.
func _log_yes(i: int, got: String) -> void:
	var f: int = mats[i]["friend"]
	var ok := f >= 0 and f < friends.size()
	_yes_log.append({"mat": i, "had": kinds_on(i), "got": got, "no": (mats[i]["no"] as Array).duplicate(),
		"pet": friends[f]["pet"] if ok else "", "likes": (friends[f]["likes"] as Array).duplicate() if ok else []})


## The robot's thought bubble when a level is won (PlayLevel), from the last yes. Level 1: a food from the kid's mat,
## an arrow, and the alike food it suggested (with a heart: yes). Level 2: the kid's mat and the friend's picnic (its
## pet peeking over) with the same food on both, "=" between, and the food passed on from the friend to the kid.
## Level 3: the food handed back crossed out, an arrow, and the better one (with a heart). The top stage: every food
## the kids said yes to, round a heart.
func _talk_thought() -> Callable:
	if _yes_log.is_empty():
		return Callable()
	if top:
		var got := []
		for x in _yes_log:
			if not x["got"] in got:
				got.append(x["got"])
		got = got.slice(0, 8)
		return func(ci: CanvasItem, at: Vector2, r: float):
			_thought_heart(ci, at, 1.5)
			var n := got.size()
			var start := PI if n == 2 else -PI / 2.0   # (two: either side of the heart)
			for i in n:
				_thought_food(ci, got[i], at + Vector2.from_angle(start + i * TAU / n) * r * 0.6, 0.26 * r)
	var e: Dictionary = _yes_log[-1]
	var got: String = e["got"]
	var col: Color = MAT_COLOURS[int(e["mat"]) % MAT_COLOURS.size()]
	if level_no == 2:
		for x in _yes_log:
			if x["pet"] != "":
				e = x
		var shared: Array = (e["had"] as Array).filter(func(k): return k in e["likes"]).slice(0, 2)
		if e["pet"] != "" and not shared.is_empty():
			var pet: String = e["pet"]
			got = e["got"]
			col = MAT_COLOURS[int(e["mat"]) % MAT_COLOURS.size()]
			return func(ci: CanvasItem, at: Vector2, r: float):
				var kid := at + Vector2(-0.48, -0.2) * r
				var pal := at + Vector2(0.48, -0.2) * r
				_thought_mat(ci, kid, 0.36 * r, col)
				ci.draw_circle(pal, 0.36 * r, Color("fbf3e6"))   # the friend's picnic, as _draw_friend
				ci.draw_arc(pal, 0.34 * r, 0, TAU, 32, Color(ACCENT, 0.6), 3.0)
				Items.stamp(ci, Things.plain(pet), pal + Vector2(0.0, -0.4) * r, 0.22 * r)
				for k in shared.size():
					var dx := 0.0 if shared.size() == 1 else (k - 0.5) * 0.34 * r
					var sz := 0.24 * r if shared.size() == 1 else 0.17 * r
					_thought_food(ci, shared[k], kid + Vector2(dx, 0.0), sz)
					_thought_food(ci, shared[k], pal + Vector2(dx, 0.06 * r), sz)
				for y in [-0.05, 0.05]:   # "="
					ci.draw_line(at + Vector2(-0.07, y - 0.2) * r, at + Vector2(0.07, y - 0.2) * r, THOUGHT_INK, 3.0)
				var g := at + Vector2(0.0, 0.5) * r
				_thought_arrow(ci, at + Vector2(0.4, 0.2) * r, at + Vector2(0.24, 0.42) * r)
				_thought_food(ci, got, g, 0.28 * r)
				_thought_heart(ci, g + Vector2(0.26, 0.18) * r, 0.8)
				_thought_arrow(ci, at + Vector2(-0.24, 0.42) * r, at + Vector2(-0.4, 0.2) * r)
	elif level_no == 3:
		for x in _yes_log:
			if not (x["no"] as Array).is_empty():
				e = x
		if not (e["no"] as Array).is_empty():
			var no: String = e["no"][-1]
			got = e["got"]
			return func(ci: CanvasItem, at: Vector2, r: float):
				var n := at + Vector2(-0.5, 0.0) * r
				_thought_food(ci, no, n, 0.3 * r, Color(1, 1, 1, 0.7))
				ci.draw_line(n + Vector2(-0.26, -0.26) * r, n + Vector2(0.26, 0.26) * r, THOUGHT_NO, 3.5)
				ci.draw_line(n + Vector2(0.26, -0.26) * r, n + Vector2(-0.26, 0.26) * r, THOUGHT_NO, 3.5)
				_thought_arrow(ci, at + Vector2(-0.12, 0.0) * r, at + Vector2(0.1, 0.0) * r)
				var g := at + Vector2(0.48, 0.0) * r
				_thought_food(ci, got, g, 0.32 * r)
				_thought_heart(ci, g + Vector2(0.28, 0.26) * r, 1.0)
	# Level 1 (and a level 2 or 3 without a friend or a no to show): the kid's food most like the one suggested.
	var had: Array = e["had"]
	var base := ""
	for h in had:
		if base == "" or alike(got, h) > alike(got, base):
			base = h
	return func(ci: CanvasItem, at: Vector2, r: float):
		var m := at + Vector2(-0.48, 0.0) * r
		if base != "":
			_thought_mat(ci, m, 0.36 * r, col)
			_thought_food(ci, base, m, 0.28 * r)
		_thought_arrow(ci, at + Vector2(-0.06, 0.0) * r, at + Vector2(0.14, 0.0) * r)
		var g := at + Vector2(0.48, 0.0) * r
		_thought_food(ci, got, g, 0.32 * r)
		_thought_heart(ci, g + Vector2(0.28, 0.26) * r, 1.0)


## A food as the cards show it, small (Items.stamp: one picture).
static func _thought_food(ci: CanvasItem, kind: String, at: Vector2, s: float, tint := Color.WHITE) -> void:
	Items.stamp(ci, Things.plain(kind), at, s, 0.0, tint)


## A little picnic mat (round, with its gingham colour round the edge).
static func _thought_mat(ci: CanvasItem, at: Vector2, rad: float, col: Color) -> void:
	ci.draw_circle(at, rad + 2.5, col.lerp(Color.WHITE, 0.25))
	ci.draw_circle(at, rad, Color("fffaf2"))
	ci.draw_arc(at, rad - 3.0, 0, TAU, 32, Color(col, 0.5), 4.0)


## The mats' heart (the same picture), `k` times its size.
func _thought_heart(ci: CanvasItem, at: Vector2, k: float) -> void:
	Stamp.draw(ci, "suggest heart", Vector2(9, 9), _stamp_paint.bind(_heart.bind(Vector2.ZERO, 9.0)), at, 0.0,
		Color.WHITE, Vector2.ONE * k)


static func _thought_arrow(ci: CanvasItem, a: Vector2, b: Vector2) -> void:
	var d := (b - a).normalized()
	ci.draw_line(a, b, THOUGHT_INK, 3.0)
	ci.draw_line(b, b - d.rotated(0.6) * 7.0, THOUGHT_INK, 3.0)
	ci.draw_line(b, b - d.rotated(-0.6) * 7.0, THOUGHT_INK, 3.0)


## The guided round (BeltLevel.GUIDE_QUIET) shows putting a food on a mat; when the robot suggests something, taking
## it (onto the mat: yes, please) and, for the next suggestion, giving it back (onto the robot: no, thanks). After
## that the kids choose for themselves, with a hint after 10 s.
func _guide_taught() -> bool:
	return yes > 0 and _said_no()


func _said_no() -> bool:
	return mats.any(func(d): return not (d["no"] as Array).is_empty())


## The tutorial hand (level 1): a suggestion waiting? Drag it onto its mat (yes, please; in the guided round, after
## the first yes, the next one onto the robot: no, thanks). Otherwise, unless the
## robot is about to suggest, drag a food from the cloth onto the bottom mat (seat 1's; with 2 to 4 players the first
## mat whose part isn't done yet): the nearest food not on it.
func _tutorial_move() -> Dictionary:
	if stage != "play" or _any_held():
		return {}
	for i in mats.size():
		if Players.count > 1 and part_done(i):
			continue   # 2 to 4 players: that mat has its yeses; help the others
		var t: Card = mats[i]["tip"]
		if t != null and is_instance_valid(t) and not t.tweened:
			if yes > 0 and not _said_no() and _tutorial_on():
				return {"from": t.position, "to": CENTRE, "card": t}
			return {"from": t.position, "to": mat_pos(i), "card": t}
	for m in mats.size():
		var d: Dictionary = mats[m]
		if Players.count > 1 and part_done(m):
			continue
		if d["wait"] >= 0.0 and d["tip"] == null and not d["cards"].is_empty():
			return {}   # the robot is thinking of a suggestion
	var i := 0
	for m in mat_angles.size():   # the mat at the bottom
		if absf(angle_difference(deg_to_rad(mat_angles[m]), PI / 2.0)) < absf(angle_difference(deg_to_rad(mat_angles[i]), PI / 2.0)):
			i = m
	if Players.count > 1:   # 2 to 4 players: every mat needs its own yeses, so the first mat not done yet
		for m in mats.size():
			if not part_done(m):
				i = m
				break
	var have := kinds_on(i)
	var best: Card = null
	for c in foods:
		if c == null or not is_instance_valid(c) or c.tweened or c.item["kind"] in have:
			continue
		if best == null or c.position.distance_to(mat_pos(i)) < best.position.distance_to(mat_pos(i)):
			best = c
	if best == null:
		return {}
	return {"from": best.position, "to": mat_pos(i), "card": best}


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
const CLOTH := [Color("fdf6e8"), Color("fcf1d8"), Color("f9e6d8"), Color("fdf3f0")]   # the picnic cloth by level
const DECOR := [["daisy", "butterfly", "tulip", "daisy", "tulip", "butterfly", "daisy", "tulip"],
	["sunflower", "daisy", "bee", "sunflower", "daisy", "sunflower", "bee", "daisy"],
	["tulip", "ladybird", "mapleleaf", "tulip", "mapleleaf", "ladybird", "tulip", "mapleleaf"],
	["tulip", "butterfly", "daisy", "bee", "tulip", "daisy", "butterfly", "tulip"]]
const DECOR_R := 245.0
const MAT_COLOURS := [Color("e27d8c"), Color("8fbfe0"), Color("f5c242"), Color("8cc084")]   # the mats' gingham, by mat

var _decor := {}     # per level: the flowers in the grass, made once
var _tufts := []     # grass tufts: [position, size], made once


func _lvl() -> int:
	return look_index(GRASS.size())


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


## The still scenery, drawn once per look (BeltLevel.scenery): the grass and its tufts and flowers, the picnic cloth
## and plates, the friends' picnics (level 2) and the mats.
func _paint_scenery() -> void:
	var lv := _lvl()
	var grass: Color = GRASS[lv]
	draw_table(grass)
	for t in _tuft_list():   # a few soft grass tufts
		var q: Vector2 = t[0]
		var sz: float = t[1]
		for k in 3:
			cv.draw_line(q + Vector2((k - 1) * 5.0, 0) * sz, q + Vector2((k - 1) * 8.0, -12.0 + absf(k - 1) * 4.0) * sz,
				grass.darkened(0.1), 3.0)
	# Little flowers and bugs in the grass, between the mats and the friends' blankets.
	var items := _decor_items()
	for k in mini(items.size(), decor_angles.size()):
		var q := CENTRE + Vector2.from_angle(deg_to_rad(decor_angles[k])) * DECOR_R
		cv.draw_set_transform(q, facing(q), Vector2.ONE)
		Things.draw(cv, items[k], Vector2.ZERO, 22.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_picnic_cloth(lv)
	for j in food_angles.size():   # a plate under each food
		var q := food_pos(j)
		cv.draw_circle(q + Vector2(3, 5), 47.0, Color(0, 0, 0, 0.07))
		cv.draw_circle(q, 47.0, Color("fffdf8"))
		cv.draw_circle(q, 37.0, Color("f6efe2"))
		cv.draw_arc(q, 42.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.9), 4.0)
	if level_no == 2:
		for f in friends.size():
			_draw_friend(f)
	for i in mat_angles.size():
		_draw_mat(i)
	# (Level 2's dotted lines to a friend and the kids' lights came last here; both change during play, so they are
	# drawn live, first thing in _draw.)


## The scenery also follows where things were laid out for the players and level 2's friends (both picked when a
## level starts; copies, so a change shows as a new key). (The dotted lines to the friends and the kids' lights
## change during play, so they are drawn live: see _draw.)
func _scenery_key() -> Array:
	return super() + [mat_angles.duplicate(), food_angles.duplicate(), decor_angles.duplicate(), friends.duplicate(true)]


## Level 2: per mat, the friend its suggestion's dotted line goes to (or -1).
func _friend_lines() -> Array:
	var out := []
	if level_no == 2:
		for i in mats.size():
			var f: int = mats[i]["friend"]
			out.append(f if f >= 0 and mats[i]["tip"] != null else -1)
	return out


## What moves, every frame, over the scenery: the hearts on the mats, the "no, thanks" ring, the level dots and
## ripples.
func _draw() -> void:
	_draw_friend_dots()   # first, then the lights: the two were the last things in the scenery, in this order
	Players.stamp_part_lights(cv, part_lights(), LIGHT_R)
	for i in mats.size():
		_draw_hearts(i)
	if tip_held() or no_hint():   # where "no, thanks" goes: a soft, still ring round the robot
		cv.draw_arc(CENTRE, NO_R, 0, TAU, 64, Color(ACCENT, 0.45), 6.0)
		cv.draw_arc(CENTRE, NO_R + 9.0, 0, TAU, 64, Color(ACCENT, 0.15), 8.0)
	draw_level_dots()
	draw_ripples()


## The picnic cloth round the edge: cream with orange checks, a soft shadow and stitched edges.
func _draw_picnic_cloth(lv: int) -> void:
	var w := 112.0
	cv.draw_arc(CENTRE, FOOD_R + 3.0, 0, TAU, 128, Color(0, 0, 0, 0.06), w + 6.0)
	cv.draw_arc(CENTRE, FOOD_R, 0, TAU, 128, CLOTH[lv], w)
	for k in 3:   # the bands going round
		cv.draw_arc(CENTRE, FOOD_R - 37.0 + k * 37.0, 0, TAU, 128, Color(ACCENT, 0.13), 16.0)
	for k in 64:   # the bands going across
		var d := Vector2.from_angle(k * TAU / 64.0)
		cv.draw_line(CENTRE + d * (FOOD_R - w * 0.5), CENTRE + d * (FOOD_R + w * 0.5), Color(ACCENT, 0.13), 13.0)
	for side in [-1.0, 1.0]:
		var r: float = FOOD_R + side * (w * 0.5 - 7.0)
		for k in 72:
			var a := k * TAU / 72.0
			cv.draw_arc(CENTRE, r, a, a + TAU / 144.0, 4, Color(ACCENT, 0.55), 3.0)


## A picnic mat: a round gingham blanket with pom-poms (part of the still scenery; its hearts are _draw_hearts).
func _draw_mat(i: int) -> void:
	var p := mat_pos(i)
	var col: Color = MAT_COLOURS[i % MAT_COLOURS.size()]
	cv.draw_circle(p + Vector2(4, 7), MAT_SIZE + 2.0, Color(0, 0, 0, 0.07))
	for k in 20:   # little pom-poms round the edge
		cv.draw_circle(p + Vector2.from_angle(k * TAU / 20.0) * (MAT_SIZE + 3.0), 4.5, col.lerp(Color.WHITE, 0.25))
	cv.draw_circle(p, MAT_SIZE, Color("fffaf2"))
	cv.draw_set_transform(p, facing(p), Vector2.ONE)
	for k in range(-3, 4):   # gingham: see-through stripes both ways, clipped to the circle
		var x := k * 24.0
		var h := sqrt(maxf(0.0, MAT_SIZE * MAT_SIZE - x * x))
		cv.draw_line(Vector2(x, -h), Vector2(x, h), Color(col, 0.22), 11.0)
		cv.draw_line(Vector2(-h, x), Vector2(h, x), Color(col, 0.22), 11.0)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	cv.draw_arc(p, MAT_SIZE - 2.0, 0, TAU, 48, Color(col, 0.75), 6.0)
	cv.draw_arc(p, MAT_SIZE - 14.0, PI * 1.1, PI * 1.45, 12, Color(1, 1, 1, 0.75), 5.0)   # a shine


## Mat i's hearts on its outer rim, one for every yes (live: they come during play).
func _draw_hearts(i: int) -> void:
	var p := mat_pos(i)
	for h in mini(mats[i]["hearts"], 6):
		var a := deg_to_rad(mat_angles[i]) + (h - 2.5) * 0.28
		stamp("suggest heart", Vector2(9, 9), _heart.bind(Vector2.ZERO, 9.0), p + Vector2.from_angle(a) * (MAT_SIZE + 2.0))   # one picture (Stamp)


## A friend's picnic (level 2): a small dotted blanket with the pet in the middle and its three favourites round it.
func _draw_friend(f: int) -> void:
	var p := friend_pos(f)
	cv.draw_circle(p + Vector2(3, 5), FRIEND_SIZE + 1.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(p, FRIEND_SIZE, Color("fbf3e6"))
	for k in 10:   # orange polka dots
		cv.draw_circle(p + Vector2.from_angle(k * TAU / 10.0 + 0.3) * (FRIEND_SIZE - 12.0), 4.0, Color(ACCENT, 0.35))
	cv.draw_arc(p, FRIEND_SIZE - 2.0, 0, TAU, 40, Color(ACCENT, 0.6), 4.0)
	Things.draw(cv, {"kind": friends[f]["pet"], "colour": Things.KINDS[friends[f]["pet"]]["colour"], "size": 1.0}, p, 22.0)
	var likes: Array = friends[f]["likes"]
	for k in likes.size():
		var q := p + Vector2.from_angle(facing(p) + PI / 2.0 + k * TAU / 3.0) * 38.0
		Things.draw(cv, {"kind": likes[k], "colour": Things.KINDS[likes[k]]["colour"], "size": 1.0}, q, 13.0)


func _heart(p: Vector2, r: float) -> void:
	cv.draw_circle(p + Vector2(-r * 0.45, -r * 0.2), r * 0.55, Color("e27d8c"))
	cv.draw_circle(p + Vector2(r * 0.45, -r * 0.2), r * 0.55, Color("e27d8c"))
	cv.draw_colored_polygon(PackedVector2Array([p + Vector2(-r, 0), p + Vector2(r, 0), p + Vector2(0, r * 1.0)]), Color("e27d8c"))
	cv.draw_circle(p + Vector2(-r * 0.55, -r * 0.35), r * 0.18, Color(1, 1, 1, 0.6))


## Level 2's dotted lines from the mats to their friends, drawn live: they change when a suggestion lands on a mat,
## and drawing the whole scenery again for that was a stutter on the table. All the dots are one list of triangles,
## drawn with one draw call a frame; the list is worked out again only when the lines (or the layout) change.
const DOT_R := 3.5
const DOT_SIDES := 16
const DOT_COLOUR := Color("c9a27a")
var _dots_sig: Variant = null
var _dot_pts := PackedVector2Array()
var _dot_idx := PackedInt32Array()
var _dot_cols := PackedColorArray()


func _draw_friend_dots() -> void:
	var to := _friend_lines()
	var sig := [to, mat_angles, friend_angles]
	if sig != _dots_sig:
		_dots_sig = sig.duplicate(true)
		_dot_pts.clear()
		_dot_idx.clear()
		for i in to.size():
			if to[i] >= 0:
				_dotted(mat_pos(i), friend_pos(to[i]))
		_dot_cols.resize(_dot_pts.size())
		_dot_cols.fill(DOT_COLOUR)
	if not _dot_idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(cv.get_canvas_item(), _dot_idx, _dot_pts, _dot_cols)


## One dotted line from a mat to a friend, added to the dots' triangles. The mats lie under it, so the dots that a
## mat used to cover (wholly inside a mat's cloth) are left out.
func _dotted(a: Vector2, b: Vector2) -> void:
	var n := int(a.distance_to(b) / 16.0)
	for k in range(1, n):
		var q := a.lerp(b, float(k) / n)
		var hidden := false
		for i in mat_angles.size():
			if q.distance_to(mat_pos(i)) <= MAT_SIZE - DOT_R:
				hidden = true
		if not hidden:   # a round dot: a fan of triangles round its middle
			var c := _dot_pts.size()
			_dot_pts.append(q)
			for j in DOT_SIDES:
				_dot_pts.append(q + Vector2.from_angle(j * TAU / DOT_SIDES) * DOT_R)
				_dot_idx.append_array([c, c + 1 + j, c + 1 + (j + 1) % DOT_SIDES])
