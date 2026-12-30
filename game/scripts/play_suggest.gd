extends "res://scripts/game_suggest.gd"
## World 14, "Picnic", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: every world "like sandbox but with
## tasks that is like up for the user to figureout with a little guide"; the robot's wishes as a picture in its thought
## cloud; a done wish makes the world grow, not a next level). AI idea: recommendations, the robot suggests things from
## what you, and people like you, liked. Built on game_suggest.gd: its picnic cloth, plates, mats, food clues and look.
##
## No levels and nothing to finish. The picnic is laid out from the start:
##   Play:   drag food from a plate onto a mat (the plate gets a fresh one); tap food on a mat for a nibble (three
##           nibbles and it's eaten). The robot watches every mat and suggests one more beside it: drag it onto the mat
##           for "yes, please" (a heart) or hand it back to the robot for "no, thanks" (a crossed picture of it sits
##           on the mat's edge: the robot won't push that, or things like it). It learns from what each mat has, its
##           yeses, nibbles and noes, and from mats (and, later, pet friends) who liked the same things (people like
##           you: a dotted line shows whose picnic the idea came from). Anything let go on the grass stays there for
##           anyone to carry on (game_suggest's teamwork rule).
##   Wish:   the robot's thought cloud shows a kind of food it wishes to suggest (cold, bread, hot or sweet: a picture,
##           with one of them as an example) and dots. Each "yes, please" to a suggestion of that kind fills a dot (3,
##           later 4, then 5). The robot doesn't know the kids' taste: kids teach it with what they put on their mat and
##           with their yeses and noes, until its suggestions fit. Each wish has its own cloth (the wish's 4 foods and
##           3 or 4 others, later with look-alikes) and its own looks (colours of the same food).
##   Grows:  each wish done, a dance, the lesson, then a new picnic (time of day: morning, noon, sunset, spring) and a
##           new thing: a picnic basket (tap: a food hops out; drop food in to pack it away), a lemonade jug (tap: it
##           pours a glass to give to a mat or the robot), pet friends with their own picnics (the robot also suggests
##           what a friend like you liked), ants (they carry food left on the grass home), a kite (tap: a loop).
## It can't get stuck: the cloth always holds all 4 foods of the wish and a mat holds 3, so one of them is always left
## to suggest; noes push other foods away and are forgotten after a while, so the robot always comes round.
## The hint hand walks the first round (a food onto a mat, a yes, a no), then hints only after HINT_WAIT seconds.

const TALK_KEY := "play_suggest"
const LINES := {
	"goal": [
		{"en": "What food do you like?", "ms": "Kamu suka makanan apa?", "zh": "你喜欢什么食物？"},
		{"en": "Can I suggest something you like?", "ms": "Boleh saya cadang benda yang kamu suka?", "zh": "我能推荐你喜欢的东西吗？"},
		{"en": "What shall I suggest next?", "ms": "Apa saya patut cadang lepas ini?", "zh": "下一个我推荐什么好呢？"}],
	"lesson": [
		{"en": "Now I know what you like.", "ms": "Sekarang saya tahu apa kamu suka.", "zh": "现在我知道你喜欢什么了。"},
		{"en": "Your yes and no taught me.", "ms": "Ya dan tidak kamu ajar saya.", "zh": "你的要和不要教会了我。"},
		{"en": "Friends like you helped me suggest.", "ms": "Kawan macam kamu bantu saya cadang.", "zh": "和你像的朋友帮我推荐。"}],
}
## The kinds of food the robot can wish to suggest (a picture each), and the 4 foods of each (always all on the cloth).
const CATS := {
	"cold": ["popsicle", "milk", "juice", "watermelon"],
	"bread": ["sandwich", "bun", "pizza", "dumpling"],
	"hot": ["noodles", "satay", "friedegg", "dumpling"],
	"sweet": ["popsicle", "watermelon", "juice", "bun"],
}
const CAT_ORDER := ["cold", "bread", "hot", "sweet"]
## Looks of some foods (colours of the same kind; one is picked for each wish). The rest keep their own colour.
const FOOD_LOOKS := {
	"juice": [Color("f2a649"), Color("a9c76a"), Color("8f6bb0"), Color("e27d8c")],
	"popsicle": [Color("e27d8c"), Color("9ccb69"), Color("8fbfe0"), Color("b08fd0")],
	"watermelon": [Color("e8656b"), Color("f5c242")],
	"milk": [Color("8fb6e0"), Color("f0a3b5"), Color("c79a6b")],
	"noodles": [Color("8fbfe0"), Color("e27d8c"), Color("8cc084")],
}
const NEED: Array[int] = [3, 3, 4, 4, 4, 5]   # dots for each wish, by how far the picnic has grown
const HOLDS := 3               # foods on a mat at most (one more and the oldest is eaten up)
const LIKES_MAX := 5           # what the robot remembers each mat liked (the newest count most)
const NOES_MAX := 4            # and its "no, thanks" (the oldest is forgotten)
const RECENT := 2              # it doesn't suggest the last two it suggested to a mat again straight away
const AGE_W := 0.12            # how much less an older like counts
const NO_SAME := 1.6           # a food said no to is pushed this far down ...
const NO_NEAR := 0.8           # ... and foods like it a bit
const PEER_W := 0.35           # people like you: a food liked by a mat (or friend) sharing likes with this one
const TIP_TURN := 30.0         # degrees: the suggestion sits beside its mat, this far round ...
const TIP_RAD := 230.0         # ... this far from the middle (clear of the wish cloud and the robot)
const TOY_TURN := 30.0         # the toys: beside a mat, on the other side
const TOY_RAD := 240.0
const HINT_WAIT := 20.0        # after the guided round, the hand hints only after this long with no progress
const CHEER_SECONDS := 2.6
const TOYS_IN_ORDER := ["basket", "jug", "friends", "ants", "kite"]
const BASKET_TAP := 62.0
const JUG_TAP := 58.0
const KITE_TAP := 58.0
const PET_TAP := 42.0
const BASKET_GAP := 0.7        # seconds between foods out of the basket
const EXTRAS_MAX := 4          # foods out of the basket at most (the oldest goes back in)
const POUR_SECONDS := 1.3
const GLASS_MAX := 3
const GLASS_SCALE := 0.6
const LEMON := [Color("f7e07a"), Color("f4a7b9"), Color("c6e28a"), Color("f9c98a")]   # lemonade by look
const KITE_COLS := [[Color("e27d8c"), Color("f7d46b")], [Color("8fbfe0"), Color("f6b48f")],
	[Color("8cc084"), Color("f2a649")], [Color("b08fd0"), Color("9cc9e8")]]
const ANT_SPEED := 70.0
const ANT_GAP := 7.0           # seconds between ant visits
const ANT_N := 5
const ANT_SPACE := 15.0
const WISH_HALF := WishCloud.HALF

var cats_order: Array = []
var grow := 0                  # wishes come true this visit
var cat := "cold"              # what the robot wishes to suggest now
var example := "popsicle"      # the food the wish picture shows as an example
var wish := 0                  # dots filled
var wish_got: Array = []       # the foods that filled them (for the lesson's thought picture)
var play := "play"             # "play", or "cheer" while a wish comes true
var cloud_pop := -1.0          # seconds since the wish cloud popped (a wish came true), or -1
var cloud_bump := 1.0          # seconds since a dot filled (the cloud swells a little)
var food_cols := {}            # this picnic's look of each food on the cloth
var toys := {}                 # toy -> {pos, in (0..1 popping in), ...}
var friends_on := false
var extras: Array[Card] = []   # foods out of the basket
var glasses: Array[Card] = []  # glasses of lemonade
var basket_next := 0.0
var pet_hop := {}              # friend -> seconds since tapped
var ants := {}                 # the ants' visit (see _step_ants)
var kite_spot := Vector2.ZERO
var flower_spots: Array = []


## A food card that shows nibbles (item "bites": 1 or 2).
class BiteCard extends Card:
	const BITES := [[Vector2(30, -24), 17.0], [Vector2(8, -40), 15.0]]

	func _paint_face(ci: CanvasItem, step: int) -> void:
		super(ci, step)
		var n: int = _pic().get("bites", 0)
		for k in mini(n, BITES.size()):
			ci.draw_circle(BITES[k][0], BITES[k][1], Color("fffaf2"))


## A glass of lemonade (from the jug).
class GlassCard extends Card:
	func _paint_face(ci: CanvasItem, _step: int) -> void:
		var h := SIZE / 2.0
		Card._face_style.draw(ci.get_canvas_item(), Rect2(-h, -h, SIZE, SIZE))
		paint_glass(ci, item["colour"], Vector2(0, 6), 1.0, 1.0)

	## A glass filled `fill` (0..1) with lemonade `col`, round `at`: ice, a lemon slice on the rim and a straw.
	static func paint_glass(ci: CanvasItem, col: Color, at: Vector2, s: float, fill: float) -> void:
		var glass := PackedVector2Array([at + Vector2(-24, -30) * s, at + Vector2(24, -30) * s, at + Vector2(18, 34) * s,
			at + Vector2(-18, 34) * s])
		if fill >= 1.0:
			ci.draw_line(at + Vector2(8, -48) * s, at + Vector2(-2, 10) * s, Color("8fbfe0"), 6.0 * s)   # the straw
		ci.draw_colored_polygon(glass, Color(0.86, 0.94, 1.0, 0.6))
		if fill > 0.0:
			var top := lerpf(31.0, -18.0, fill)
			var w := lerpf(18.0, 22.0, (31.0 - top) / 49.0)
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-w, top) * s, at + Vector2(w, top) * s,
				at + Vector2(18, 31) * s, at + Vector2(-18, 31) * s]), col)
		if fill >= 1.0:
			for p in [Vector2(-8, -6), Vector2(7, 6)]:   # ice
				ci.draw_rect(Rect2(at + (p - Vector2(6, 6)) * s, Vector2(12, 12) * s), Color(1, 1, 1, 0.55))
			ci.draw_circle(at + Vector2(22, -30) * s, 10.0 * s, Color("f2c84b"))   # a lemon slice on the rim
			ci.draw_circle(at + Vector2(22, -30) * s, 7.0 * s, Color("fbeaa0"))
		ci.draw_polyline(PackedVector2Array([glass[0], glass[3], glass[2], glass[1]]), Color("b9cfdd"), 3.0 * s)
		ci.draw_line(at + Vector2(-14, -8) * s, at + Vector2(-11, 22) * s, Color(1, 1, 1, 0.55), 4.0 * s)


func restart() -> void:
	TalkLines.add(TALK_KEY, LINES)
	cats_order.assign(CAT_ORDER)
	cats_order.shuffle()   # a different wish first each visit
	grow = 0
	look = 0
	wish = 0
	play = "play"
	cloud_pop = -1.0
	cloud_bump = 1.0
	toys.clear()
	friends_on = false
	pet_hop.clear()
	ants = {"state": "off", "next": 0.0, "trail": [], "card": null}
	super()


func level_count() -> int:
	return 1


func has_top() -> bool:
	return false


func talk_key() -> String:
	return TALK_KEY


func _lvl() -> int:
	return look % GRASS.size()


## The picnic opens (PlayLevel.restart): the layout for the players, the first wish's cloth and empty mats.
func _start_level(_n: int) -> void:
	stage = "play"
	_lay_out()
	phase_time = 0.0
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	foods.clear()
	resting.clear()
	extras.clear()
	glasses.clear()
	yes = 0
	idle_time = 0.0
	hint_time = 0.0
	_new_picnic()


## A new wish: what to suggest, its cloth and looks, the friends' picnics, fresh mats and the plates' food.
func _new_picnic() -> void:
	cat = cats_order[grow % cats_order.size()]
	edge = make_cloth()
	food_cols.clear()
	for k in edge_kinds():
		var opts: Array = [Things.KINDS[k]["colour"]]
		opts.append_array(FOOD_LOOKS.get(k, []))
		food_cols[k] = opts.pick_random()
	var fit: Array = CATS[cat]
	example = fit.pick_random()
	friends = make_friends(edge_kinds())
	wish = 0
	wish_got.clear()
	mats.clear()
	for i in mat_angles.size():
		mats.append({"cards": [], "tip": null, "no": [], "wait": -1.0, "friend": -1, "hearts": 0, "said_no": false,
			"yes_after_no": 0, "likes": [], "recent": [], "from": -1, "via": "", "no_at": -10.0})
	foods.clear()
	for j in food_angles.size():
		foods.append(_food_card(edge[j], food_pos(j)))
	_early_for_picnic()


## The cloth for this wish: all 4 of its foods and 3 others (4 once it has grown twice; from the third wish on, two of
## them the foods most like the wish's: look-alikes), the rest of the 8 plates repeating the wish's, none side by side.
func make_cloth() -> Array:
	var fit: Array = (CATS[cat] as Array).duplicate()
	var others: Array = []
	for k in Things.SETS["food"]:
		if not k in fit:
			others.append(k)
	others.shuffle()
	if grow >= 3:
		var near := others.duplicate()
		near.sort_custom(func(a, b): return _near_fit(a, fit) > _near_fit(b, fit))
		var pick := near.slice(0, 2)
		for k in others:
			if not k in pick:
				pick.append(k)
		others = pick
	var kinds: Array = fit + others.slice(0, 3 if grow < 2 else 4)
	var places := kinds.duplicate()
	var extra := fit.duplicate()
	extra.shuffle()
	while places.size() < FOOD_ANGLES.size():
		places.append(extra[places.size() % extra.size()])
	for _try in 60:
		places.shuffle()
		var ok := true
		for j in places.size():
			if places[j] == places[(j + 1) % places.size()]:
				ok = false
		if ok:
			break
	return places


func _near_fit(k: String, fit: Array) -> float:
	var best := -INF
	for f in fit:
		best = maxf(best, alike(k, f))
	return best


func fits(kind: String) -> bool:
	return kind in CATS[cat]


func need() -> int:
	return NEED[mini(grow, NEED.size() - 1)]


func _food_card(kind: String, at: Vector2) -> Card:
	var c := BiteCard.new()
	c.item = Things.make(kind, food_cols.get(kind, Color(0, 0, 0, 0)))
	c.position = at
	c.target_pos = at
	c.snap_rotation(facing(at))
	add_child(c)
	c.scale = Vector2.ONE * 0.1
	c.target_scale = CARD_SCALE
	return c


# ---------------------------------------------------------------- places

## The suggestion sits beside its mat (clear of the wish cloud over the robot).
func tip_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(mat_angles[i] + TIP_TURN)) * TIP_RAD


## Three foods on a mat, in a little triangle.
func on_mat_pos(i: int, k: int) -> Vector2:
	var offs := [Vector2(-28, -20), Vector2(28, -20), Vector2(0, 28)]
	return mat_pos(i) + (offs[k % offs.size()] as Vector2).rotated(facing(mat_pos(i)))


## A toy's place beside mat k (on the side away from its suggestions).
func toy_spot(k: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(mat_angles[k] - TOY_TURN)) * TOY_RAD


## The mats the basket and the jug stand by: one player, the two nearest the kid; more, seat 1's and the one opposite.
func _toy_mats() -> Array:
	if Players.count <= 1:
		return [1, 2]
	return [0, Players.count / 2]


func _glass_spot() -> Vector2:
	var at := toy_spot(_toy_mats()[1])
	return CENTRE + Vector2.from_angle((at - CENTRE).angle() + deg_to_rad(8.0)) * 330.0


func _basket_spots() -> Array:
	var a := (toy_spot(_toy_mats()[0]) - CENTRE).angle()
	return [CENTRE + Vector2.from_angle(a) * 150.0, CENTRE + Vector2.from_angle(a + 0.26) * 165.0,
		CENTRE + Vector2.from_angle(a - 0.26) * 165.0]


func _lay_out() -> void:
	super()
	_pick_spots()


## Where the kite and the little flowers go: the places on the grass furthest from everything else.
func _pick_spots() -> void:
	var busy := [[CENTRE, 125.0], [CENTRE + WishCloud.AT, 120.0], [_glass_spot(), 45.0]]
	for i in mat_angles.size():
		busy.append([mat_pos(i), 100.0])
		busy.append([tip_pos(i), 52.0])
	for k in _toy_mats():
		busy.append([toy_spot(k), 65.0])
	for p in _basket_spots():
		busy.append([p, 45.0])
	for f in friend_angles.size():
		busy.append([friend_pos(f), 70.0])
	var cands := []
	for r in [175.0, 215.0, 255.0, 295.0, 335.0, 370.0]:
		for d in range(0, 360, 6):
			var p: Vector2 = CENTRE + Vector2.from_angle(deg_to_rad(d)) * r
			var room := INF
			for b in busy:
				room = minf(room, p.distance_to(b[0]) - b[1])
			cands.append([p, room])
	cands.sort_custom(func(x, y): return x[1] > y[1])
	kite_spot = cands[0][0]
	flower_spots.clear()
	for c in cands:
		if flower_spots.size() >= 6 or c[1] < 22.0:
			break
		var p: Vector2 = c[0]
		if p.distance_to(kite_spot) < 75.0 or flower_spots.any(func(q): return p.distance_to(q) < 85.0):
			continue
		flower_spots.append(p)


# ---------------------------------------------------------------- the robot learns and suggests

## What the robot suggests for mat `i`, from what it learned about that mat: foods like the ones it liked (the newest
## count most), pushed away from its noes, and helped by mats (or friends) who liked the same things (people like
## you; `from`/`via` say whose, for the dotted line). Only foods on the cloth, not already on the mat, and not the last
## two it suggested there. "" with nothing to go on yet.
func suggestion(i: int) -> String:
	var m: Dictionary = mats[i]
	var likes: Array = m["likes"]
	m["from"] = -1
	m["via"] = ""
	if likes.is_empty():
		return ""
	var have := kinds_on(i)
	var kinds := edge_kinds()
	var recent: Array = m["recent"]
	var pool := kinds.filter(func(k): return not k in have and not k in recent)
	if pool.is_empty():
		pool = kinds.filter(func(k): return not k in have)
	if pool.is_empty():
		pool = kinds.duplicate()
	var best := ""
	var best_s := -INF
	var best_peer := [0.0, -1, ""]
	for k in pool:
		var s := -INF
		for a in likes.size():
			s = maxf(s, alike(k, likes[a]) - AGE_W * (likes.size() - 1 - a))
		for n in m["no"]:
			s -= NO_SAME if n == k else NO_NEAR * maxf(0.0, 0.6 + alike(k, n))
		var peer := _peer(i, k)
		s += peer[0]
		if s > best_s:
			best_s = s
			best = k
			best_peer = peer
	m["from"] = best_peer[1]
	m["via"] = best_peer[2]
	return best


## People like you: the mat (or pet friend) sharing the most likes with mat `i` that liked `k`: [bonus, which, "mat" or
## "friend"]; [0, -1, ""] if none.
func _peer(i: int, k: String) -> Array:
	var mine: Array = mats[i]["likes"]
	var best := [0.0, -1, ""]
	var others := []
	for j in mats.size():
		if j != i:
			others.append([mats[j]["likes"], j, "mat"])
	if friends_on:
		for f in friends.size():
			others.append([friends[f]["likes"], f, "friend"])
	for o in others:
		var theirs: Array = o[0]
		if not k in theirs:
			continue
		var same := 0
		for x in theirs:
			if x != k and x in mine:
				same += 1
		if same > 0 and PEER_W * same > best[0]:
			best = [PEER_W * same, o[1], o[2]]
	return best


## Mat i likes `kind` (put on it, a yes, a nibble): the robot remembers, newest last.
func _learn_like(i: int, kind: String) -> void:
	var likes: Array = mats[i]["likes"]
	likes.erase(kind)
	likes.append(kind)
	while likes.size() > LIKES_MAX:
		likes.pop_front()
	robot.look_at_pos = mat_pos(i)
	robot.set_mood("happy", 0.5)


func _remember(i: int, kind: String) -> void:
	var recent: Array = mats[i]["recent"]
	recent.erase(kind)
	recent.append(kind)
	while recent.size() > RECENT:
		recent.pop_front()


func _say_yes(i: int, c: Card) -> void:
	var kind: String = c.item["kind"]
	mats[i]["tip"] = null
	_put_on_mat(i, c)
	_learn_like(i, kind)
	_remember(i, kind)
	mats[i]["hearts"] += 1
	yes += 1
	robot.set_mood("happy", 0.8)
	Sfx.play("happy")
	if play == "play" and fits(kind):
		wish += 1
		wish_got.append(kind)
		c.glow = 1.6
		cloud_bump = 0.0
		Sfx.play("sparkle", 1.1)
		if wish >= need():
			_cheer()


func _say_no(i: int, c: Card) -> void:
	var kind: String = c.item["kind"]
	mats[i]["tip"] = null
	var noes: Array = mats[i]["no"]
	noes.erase(kind)
	noes.append(kind)
	while noes.size() > NOES_MAX:
		noes.pop_front()
	(mats[i]["likes"] as Array).erase(kind)
	_remember(i, kind)
	mats[i]["said_no"] = true
	mats[i]["wait"] = 0.0
	mats[i]["no_at"] = time
	robot.face_toward(mat_pos(i))
	robot.set_mood("think", 0.7)
	Sfx.play("think")
	goal_reached()
	_unhand(c)
	c.tweened = true
	var tw := create_tween().set_parallel()
	tw.tween_property(c, "position", CENTRE, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.chain().tween_callback(c.queue_free)


func _put_on_mat(i: int, c: Card) -> void:
	var cards: Array = mats[i]["cards"]
	if cards.size() >= HOLDS:
		_shrink(cards.pop_front())   # the mat is full: the oldest food is eaten up
	cards.append(c)
	_settle_mat(i)
	Sfx.play("drop")
	var old: Variant = mats[i]["tip"]
	if old != null and is_instance_valid(old) and old != c:
		_drop_hold(old)
		_shrink(old)   # a new food changes what the robot would suggest
		mats[i]["tip"] = null
	mats[i]["wait"] = 0.0
	goal_reached()


func _settle_mat(i: int) -> void:
	var cards: Array = mats[i]["cards"]
	for k in cards.size():
		var cc: Card = cards[k]
		cc.target_pos = on_mat_pos(i, k)
		cc.target_rot = facing(mat_pos(i))
		cc.target_scale = ON_MAT_SCALE


## A tap on a food on a mat: a nibble; the third, and it's eaten (and the robot notes it was liked).
func _nibble(i: int, c: Card) -> void:
	var b: int = int(c.item.get("bites", 0)) + 1
	if b >= 3:
		(mats[i]["cards"] as Array).erase(c)
		_shrink(c)
		_settle_mat(i)
		Sfx.play("happy", 1.3)
		_learn_like(i, c.item["kind"])
		if mats[i]["tip"] == null:
			mats[i]["wait"] = 0.0
		goal_reached()
		return
	c.item["bites"] = b
	c.squish(1.2)
	Sfx.play("squish", 1.0 + 0.15 * b)


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in foods:
		if c != null and is_instance_valid(c) and not c.tweened:
			out.append(c)
	for c in extras:
		if is_instance_valid(c) and not c.tweened:
			out.append(c)
	for c in glasses:
		if is_instance_valid(c) and not c.tweened:
			out.append(c)
	for d in mats:
		var t: Variant = d["tip"]
		if t != null and is_instance_valid(t) and not t.tweened:
			out.append(t)
	return out


## Something let go. A glass: to a mat (drunk), the robot (it drinks) or anywhere (it stays). A food (from a plate or
## the basket): onto the basket (packed away), a mat (it goes on it; a plate gets a fresh one), the cloth (home) or the
## grass (it stays). A suggestion: onto its mat (yes, please), the robot (no, thanks), the cloth or another mat (back
## beside its mat) or the grass (it stays, still waiting).
func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	idle_time = 0.0
	resting.erase(c)
	var p := c.target_pos
	if c is GlassCard:
		_drop_glass(c, p)
		return
	var tip_of := -1
	for m in mats.size():
		if mats[m]["tip"] == c:
			tip_of = m
	var j := foods.find(c)
	var extra := extras.has(c)
	var i := mat_at(p)
	if j >= 0 or extra:
		if toy_at(p) == "basket":
			_into_basket(c)
		elif i >= 0:
			if j >= 0:
				foods[j] = _food_card(c.item["kind"], food_pos(j))
			else:
				extras.erase(c)
			_put_on_mat(i, c)
			_learn_like(i, c.item["kind"])
		elif p.distance_to(CENTRE) > CLOTH_IN:
			_food_home(c)
		else:
			_rest(c)
		return
	if tip_of < 0:
		return
	c.target_scale = TIP_SCALE
	if i == tip_of:
		_say_yes(i, c)
	elif p.distance_to(CENTRE) <= NO_R:
		_say_no(tip_of, c)
	elif i >= 0 or p.distance_to(CENTRE) > CLOTH_IN or toy_at(p) != "":
		c.target_pos = tip_pos(tip_of)   # back beside its own mat
		c.target_rot = facing(c.target_pos)
	else:
		_keep_clear(c)


func _food_home(c: Card) -> void:
	if extras.has(c):
		if toys.has("basket"):
			_into_basket(c)
		else:
			extras.erase(c)
			resting.erase(c)
			_shrink(c)
		return
	super(c)


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _hand_ready() -> bool:
	return play == "play"


func _guide_taught() -> bool:
	return grow > 0 or (yes > 0 and _said_no())


func _has_progress() -> bool:
	return grow > 0 or yes > 0 or mats.any(func(d): return not d["cards"].is_empty() or not d["likes"].is_empty()) \
		or not glasses.is_empty() or not extras.is_empty()


func _play_progress() -> bool:
	return _has_progress()


## The hand: in the guided round, a food onto a mat, the robot's first suggestion onto the mat (yes, please) and the
## next back to the robot (no, thanks). After that, only after HINT_WAIT seconds without progress, and with the wish
## in mind: a suggestion that fits onto its mat, one that doesn't back to the robot, or a food that fits onto a mat.
func _tutorial_move() -> Dictionary:
	if play != "play" or _any_held():
		return {}
	var teaching := not _guide_taught()
	if not teaching and time - goal_at < HINT_WAIT:
		return {}
	for i in mats.size():
		var t: Variant = mats[i]["tip"]
		if t != null and is_instance_valid(t) and not t.tweened:
			var say_no: bool = (yes > 0 and not _said_no()) if teaching else not fits(t.item["kind"])
			return {"from": t.position, "to": CENTRE if say_no else mat_pos(i), "card": t}
	for d in mats:
		if d["wait"] >= 0.0 and d["tip"] == null and not d["likes"].is_empty():
			return {}   # the robot is thinking of a suggestion
	var i := hint_mat()
	var have := kinds_on(i)
	var best: Card = null
	for c in foods:
		if c == null or not is_instance_valid(c) or c.tweened or c.item["kind"] in have:
			continue
		var f: bool = fits(c.item["kind"])
		var better: bool = best == null or (f and not fits(best.item["kind"])) or \
			(f == fits(best.item["kind"]) and c.position.distance_to(mat_pos(i)) < best.position.distance_to(mat_pos(i)))
		if better:
			best = c
	if best == null:
		return {}
	return {"from": best.position, "to": mat_pos(i), "card": best}


## The mat the hand shows: with one player the one at the bottom; with more, the first whose likes have nothing of
## the wish yet (seat 1's if all have).
func hint_mat() -> int:
	if Players.count <= 1:
		var i := 0
		for m in mat_angles.size():
			if absf(angle_difference(deg_to_rad(mat_angles[m]), PI / 2.0)) < absf(angle_difference(deg_to_rad(mat_angles[i]), PI / 2.0)):
				i = m
		return i
	for m in mats.size():
		if not (mats[m]["likes"] as Array).any(fits):
			return m
	return 0


func _play_step(delta: float) -> void:
	idle_time += delta
	var hc: Variant = hand.move.get("card") if hand != null else null
	if hc != null and not is_instance_valid(hc):
		hand.move.erase("card")
	_step_toys(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	cloud_bump += delta
	match play:
		"play":
			for i in mats.size():
				var d: Dictionary = mats[i]
				if d["wait"] >= 0.0 and d["tip"] == null:
					d["wait"] += delta
					if d["wait"] >= SUGGEST_AFTER:
						d["wait"] = -1.0
						_suggest(i)
			hint_time += delta
			if idle_time > HINT_WAIT and hint_time > HINT_EVERY:
				hint_time = 0.0
				for d in mats:
					var t: Variant = d["tip"]
					if t != null and is_instance_valid(t):
						t.wobble = 0.8   # a suggestion waiting for a yes or a no
		"cheer":
			if phase_time > CHEER_SECONDS and not talk.reading():
				_grow()


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	for d in mats:
		var t: Variant = d["tip"]
		if t != null and is_instance_valid(t):
			_drop_hold(t)
			_shrink(t)
		d["tip"] = null
		d["wait"] = -1.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	talk_lesson(TALK_KEY, _talk_thought())
	goal_reached()


## A finger holding `c` lets go of it (it is going away), and the hint hand forgets it.
func _drop_hold(c: Variant) -> void:
	for t in touches.values():
		if t["card"] == c:
			t["card"] = null
	_unhand(c)


## The hint hand forgets a card that is going away (TutorialHand reads its "card" every frame: a freed one is an error).
func _unhand(c: Variant) -> void:
	if hand != null and hand.move.get("card") == c:
		hand.move.erase("card")


func _shrink(c: Card) -> void:
	_unhand(c)
	super(c)


## The wish came true: the picnic is eaten up, a new one is laid out in a new look, something new comes (while there
## is something), and the next wish.
func _grow() -> void:
	grow += 1
	look = grow % GRASS.size()
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	var going: Array = []
	going.append_array(foods)
	going.append_array(extras)
	for d in mats:
		going.append_array(d["cards"])
		if d["tip"] != null:
			going.append(d["tip"])
	for c in going:
		if c != null and is_instance_valid(c) and not c.tweened:
			_drop_hold(c)
			_shrink(c)
	foods.clear()
	extras.clear()
	resting.clear()
	if ants.get("state", "off") in ["walk", "carry"]:
		ants["card"] = null
		ants["state"] = "leave"
		ants["to"] = _rim_point(ants["head"])
	if grow - 1 < TOYS_IN_ORDER.size():
		_add_toy(TOYS_IN_ORDER[grow - 1])
	_new_picnic()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names(), _talk_later())
	talk_goal(TALK_KEY)
	goal_at = time


# ---------------------------------------------------------------- toys

func _add_toy(name: String) -> void:
	match name:
		"basket":
			toys["basket"] = {"pos": toy_spot(_toy_mats()[0]), "in": 0.0, "open": 0.0}
		"jug":
			toys["jug"] = {"pos": toy_spot(_toy_mats()[1]), "in": 0.0, "pour": -1.0, "wig": 0.0}
		"friends":
			friends_on = true
			toys["friends"] = {"in": 0.0}
		"ants":
			toys["ants"] = {"in": 1.0}
			ants = {"state": "off", "next": time + 2.0, "trail": [], "card": null}
		"kite":
			toys["kite"] = {"pos": kite_spot, "in": 0.0, "loop": -1.0}


func toy_at(p: Vector2) -> String:
	if toys.has("basket") and p.distance_to(toys["basket"]["pos"]) <= BASKET_TAP:
		return "basket"
	if toys.has("jug") and p.distance_to(toys["jug"]["pos"]) <= JUG_TAP:
		return "jug"
	if toys.has("kite") and p.distance_to(toys["kite"]["pos"]) <= KITE_TAP:
		return "kite"
	return ""


func _play_tap(p: Vector2) -> bool:
	for i in mats.size():
		for c in mats[i]["cards"]:
			if is_instance_valid(c) and not c.tweened and p.distance_to(c.position) <= 34.0:
				_nibble(i, c)
				return true
	match toy_at(p):
		"basket":
			_open_basket()
			return true
		"jug":
			_pour()
			return true
		"kite":
			if toys["kite"]["loop"] < 0.0:
				toys["kite"]["loop"] = 0.0
				Sfx.play("sparkle", 0.9)
			return true
	if friends_on:
		for f in friends.size():
			if p.distance_to(friend_pos(f)) <= PET_TAP:
				pet_hop[f] = 0.0
				Sfx.play("boop", 1.2)
				return true
	for q in _ant_places():
		if p.distance_to(q) <= 30.0:
			ants["hop"] = 0.0
			Sfx.play("tink", 1.2)
			return true
	return false


## The basket opens and a food hops out onto the grass beside it (often one of the wish's foods).
func _open_basket() -> void:
	var t: Dictionary = toys["basket"]
	t["open"] = 1.0
	Sfx.play("poke", 0.9)
	if time < basket_next or play != "play":
		return
	basket_next = time + BASKET_GAP
	var pool: Array = edge_kinds()
	if randf() < 0.6:
		pool = pool.filter(fits)
	var c := _food_card(pool.pick_random(), t["pos"])
	extras.append(c)
	var best: Vector2 = _basket_spots()[0]
	var room := -INF
	for q in _basket_spots():   # the spot furthest from other cards
		var r := INF
		for o in _grabbable():
			if o != c:
				r = minf(r, q.distance_to(o.target_pos))
		if r > room:
			room = r
			best = q
	c.target_pos = best
	_rest(c)
	Sfx.play("pop", 1.2)
	while extras.size() > EXTRAS_MAX:
		var old: Card = null
		for e in extras:
			if not e.lifted and e != c:
				old = e
				break
		if old == null:
			break
		_into_basket(old)


## A food goes into the basket (packed away); a plate's food gets a fresh one on its plate.
func _into_basket(c: Card) -> void:
	var j := foods.find(c)
	if j >= 0:
		foods[j] = _food_card(c.item["kind"], food_pos(j))
	extras.erase(c)
	resting.erase(c)
	_drop_hold(c)
	if toys.has("basket"):
		toys["basket"]["open"] = 1.0
	_fly(c, toys["basket"]["pos"] if toys.has("basket") else c.position, func(): c.queue_free())


func _pour() -> void:
	var t: Dictionary = toys["jug"]
	if t["pour"] >= 0.0:
		return
	if glasses.size() >= GLASS_MAX or play != "play":
		t["wig"] = 0.5
		Sfx.play("poke")
		return
	t["pour"] = 0.0
	Sfx.play("pour")


func lemon_col() -> Color:
	return LEMON[look % LEMON.size()]


func _drop_glass(c: Card, p: Vector2) -> void:
	var i := mat_at(p)
	if i >= 0:
		_fly(c, mat_pos(i), func():
			Sfx.play("pour", 1.3)
			_gone(c))
		goal_reached()
		return
	if p.distance_to(CENTRE) <= NO_R:
		_fly(c, CENTRE, func():
			robot.set_mood("happy", 1.2)
			Sfx.play("happy", 0.9)
			_gone(c))
		return
	if toy_at(p) == "basket":
		_fly(c, toys["basket"]["pos"], func(): _gone(c))
		return
	c.target_scale = GLASS_SCALE
	_keep_clear(c)


func _release(c: Card) -> void:
	super(c)
	if c is GlassCard:
		c.target_scale = GLASS_SCALE


func _gone(c: Card) -> void:
	glasses.erase(c)
	_unhand(c)
	if not is_instance_valid(c):
		return
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.tween_callback(c.queue_free)


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	if toys.has("basket"):
		toys["basket"]["open"] = maxf(0.0, toys["basket"]["open"] - delta / 0.9)
	for f in pet_hop.keys():
		pet_hop[f] += delta
		if pet_hop[f] > 0.6:
			pet_hop.erase(f)
	if toys.has("kite") and toys["kite"]["loop"] >= 0.0:
		toys["kite"]["loop"] += delta / 1.8
		if toys["kite"]["loop"] >= 1.0:
			toys["kite"]["loop"] = -1.0
	if toys.has("jug"):
		var t: Dictionary = toys["jug"]
		t["wig"] = maxf(0.0, t["wig"] - delta)
		if t["pour"] >= 0.0:
			t["pour"] += delta
			if t["pour"] >= POUR_SECONDS:
				t["pour"] = -1.0
				_new_glass()
	_step_ants(delta)


func _new_glass() -> void:
	var at := _glass_spot()
	for g in glasses:   # one still waiting on the spot moves along a little
		if is_instance_valid(g) and not g.lifted and g.target_pos.distance_to(at) < 50.0:
			g.target_pos = CENTRE + Vector2.from_angle((g.target_pos - CENTRE).angle() - 0.3) * 315.0
			g.target_rot = facing(g.target_pos)
	var j := GlassCard.new()
	j.item = {"kind": "lemonade", "colour": lemon_col(), "apple": false}
	j.position = at
	j.target_pos = at
	j.snap_rotation(facing(at))
	j.scale = Vector2.ONE * 0.4
	j.target_scale = GLASS_SCALE
	add_child(j)
	glasses.append(j)
	Sfx.play("sparkle", 1.1)
	while glasses.size() > GLASS_MAX:
		_gone(glasses[0])


# ---------------------------------------------------------------- ants

## The ants (once they have come): every ANT_GAP seconds, if a food lies on the grass, a line of ants walks in from the
## cloth, picks it up and carries it home (its plate, or the basket), then goes back under the cloth. A food picked up
## by a kid while they come or carry it: they go home without it.
func _step_ants(delta: float) -> void:
	if not toys.has("ants"):
		return
	if ants.has("hop"):
		ants["hop"] += delta
		if ants["hop"] > 0.5:
			ants.erase("hop")
	var st: String = ants["state"]
	if st == "off":
		if time < ants["next"] or play != "play":
			return
		var food := _ant_food()
		if food == null:
			ants["next"] = time + 2.0
			return
		var start := _rim_point(food.position)
		ants["state"] = "walk"
		ants["card"] = food
		ants["head"] = start
		ants["trail"] = [start]
		return
	var c: Variant = ants["card"]
	var lost: bool = c == null or not is_instance_valid(c) or c.tweened or c.lifted
	if st in ["walk", "carry"] and lost:
		ants["card"] = null
		ants["state"] = "leave"
		ants["to"] = _rim_point(ants["head"])
		return
	var to: Vector2 = c.position if st == "walk" else ants.get("to", ants["head"])
	var head: Vector2 = ants["head"]
	var step := ANT_SPEED * delta
	var arrived := head.distance_to(to) <= step
	head = to if arrived else head + (to - head).normalized() * step
	ants["head"] = head
	var trail: Array = ants["trail"]
	if head.distance_to(trail[-1]) > 3.0:
		trail.append(head)
		while trail.size() > 60:
			trail.pop_front()
	if st == "carry":
		c.target_pos = head
		c.target_rot = facing(head)
	if not arrived:
		return
	match st:
		"walk":
			ants["state"] = "carry"
			resting.erase(c)
			c.target_scale = CARD_SCALE * 0.75
			var j := foods.find(c)
			ants["to"] = food_pos(j) if j >= 0 else (toys["basket"]["pos"] if toys.has("basket") else _rim_point(head))
		"carry":
			if extras.has(c):
				_into_basket(c)
			else:
				_food_home(c)
			ants["card"] = null
			ants["state"] = "leave"
			ants["to"] = _rim_point(head)
		"leave":
			ants["state"] = "off"
			ants["next"] = time + ANT_GAP
			ants["trail"] = []


## A food lying on the grass (not held): the oldest.
func _ant_food() -> Card:
	for c in resting:
		if is_instance_valid(c) and not c.lifted and not c.tweened:
			return c
	return null


## The cloth's inner edge, straight out from `p`.
func _rim_point(p: Vector2) -> Vector2:
	var d := p - CENTRE
	return CENTRE + (d.normalized() if d.length() > 1.0 else Vector2.DOWN) * (CLOTH_IN + 10.0)


## Where each ant is: along the path the line walked, ANT_SPACE apart behind the first.
func _ant_places() -> Array:
	var out := []
	if ants.get("state", "off") == "off":
		return out
	var trail: Array = ants["trail"]
	var at: Vector2 = ants["head"]
	out.append(at)
	var k := trail.size() - 1
	var left := ANT_SPACE
	while out.size() < ANT_N and k >= 0:
		var q: Vector2 = trail[k]
		var d := at.distance_to(q)
		if d >= left and d > 0.0:
			at = at + (q - at).normalized() * left
			out.append(at)
			left = ANT_SPACE
		else:
			left -= d
			at = q
			k -= 1
	return out


# ---------------------------------------------------------------- the robot's lines

## The lesson's thought picture: the foods the kids said yes to that fitted the wish, round a heart, under its picture.
func _talk_thought() -> Callable:
	var got: Array = []
	for k in wish_got:
		if not k in got:
			got.append(k)
	got = got.slice(0, 5)
	var c := cat
	var cols := food_cols.duplicate()
	return func(ci: CanvasItem, at: Vector2, r: float):
		var mid := at + Vector2(0, 0.12) * r
		_thought_heart(ci, mid, 1.5)
		_paint_icon(ci, c, at + Vector2(0, -0.6) * r, 0.2 * r)
		var n := got.size()
		for i in n:
			var a := PI / 2.0 if n == 1 else PI + 0.35 - i * (PI + 0.7) / (n - 1)
			var q: Vector2 = mid + Vector2.from_angle(a) * r * 0.58
			var col: Color = cols.get(got[i], Color.WHITE)
			Stamp.draw(ci, _food_key(got[i], col), Vector2(22, 22), _stamp_paint.bind(_paint_food.bind(got[i], col)), q, 0.0,
				Color.WHITE, Vector2.ONE * (0.26 * r / 18.0))


# ---------------------------------------------------------------- pictures made early

func _food_key(kind: String, col: Color) -> String:
	return "psug food %s %s" % [kind, col.to_html()]


func _no_key(kind: String, col: Color) -> String:
	return "psug no %s %s" % [kind, col.to_html()]


func _wish_key(w: int) -> String:
	return "psug wish %s %s %s %d %d" % [cat, example, (food_cols.get(example, Color.WHITE) as Color).to_html(), w, need()]


## Everything this picnic shows during play: its foods' cards (and nibbled), their small pictures, the wish cloud at
## each dot, the toys, the friends' pets, the lemonade: made as the picnic opens or grows (a stage change).
func _early_for_picnic() -> void:
	var cards := []
	var pics := []
	for k in edge_kinds():
		var col: Color = food_cols[k]
		for b in 3:
			var c := BiteCard.new()
			c.item = Things.plain(k, col)
			if b > 0:
				c.item["bites"] = b
			cards.append(c)
		pics.append([_food_key(k, col), Vector2(22, 22), _paint_food.bind(k, col)])
		pics.append([_no_key(k, col), Vector2(20, 20), _paint_no.bind(k, col)])
	var g := GlassCard.new()
	g.item = {"kind": "lemonade", "colour": lemon_col(), "apple": false}
	cards.append(g)
	for w in need() + 1:
		pics.append([_wish_key(w), WISH_HALF, _paint_wish.bind(cat, example, food_cols.get(example, Color.WHITE), w, need())])
	pics.append(["suggest heart", Vector2(9, 9), _heart.bind(Vector2.ZERO, 9.0)])
	pics.append(["psug basket 0", Vector2(62, 58), _paint_basket.bind(false)])
	pics.append(["psug basket 1", Vector2(62, 58), _paint_basket.bind(true)])
	pics.append(["psug jug %s" % lemon_col().to_html(), Vector2(48, 62), _paint_jug.bind(lemon_col())])
	pics.append(["psug ant", Vector2(10, 9), _paint_ant])
	pics.append(["psug kite %d" % (look % KITE_COLS.size()), Vector2(50, 78), _paint_kite.bind(look % KITE_COLS.size())])
	for f in friends:
		pics.append(["psug pet %s" % f["pet"], Vector2(30, 30), _paint_pet.bind(f["pet"])])
	early_cards(cards)
	early_pics(pics)


func _paint_food(kind: String, col: Color) -> void:
	Things.draw(cv, {"kind": kind, "apple": false, "colour": col, "size": 1.0}, Vector2.ZERO, 18.0)


## A food the robot was told "no, thanks" for, crossed out (on the mat's edge).
func _paint_no(kind: String, col: Color) -> void:
	cv.draw_circle(Vector2.ZERO, 17.0, Color("fffaf2"))
	cv.draw_arc(Vector2.ZERO, 16.0, 0, TAU, 24, Color(THOUGHT_NO, 0.6), 2.5)
	Things.draw(cv, {"kind": kind, "apple": false, "colour": col, "size": 1.0}, Vector2.ZERO, 11.0)
	cv.draw_line(Vector2(-11, -11), Vector2(11, 11), THOUGHT_NO, 3.5)
	cv.draw_line(Vector2(11, -11), Vector2(-11, 11), THOUGHT_NO, 3.5)


func _paint_pet(kind: String) -> void:
	Things.draw(cv, Things.plain(kind), Vector2.ZERO, 22.0)


## The robot's wish (WishCloud): the kind of food it wishes to suggest, a food of that kind beside it, and the dots.
func _paint_wish(c: String, ex: String, col: Color, w: int, total: int) -> void:
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, r: float):
		_paint_icon(ci, c, at + Vector2(-0.55, 0.0) * r, 0.62 * r)
		Things.draw(ci, {"kind": ex, "apple": false, "colour": col, "size": 1.0}, at + Vector2(0.55, 0.05) * r, 0.6 * r),
		w, total)


## The picture of a kind of food, about `s` big round `at`: cold (a snowflake), bread (a loaf), hot (a flame), sweet
## (a wrapped sweet).
static func _paint_icon(ci: CanvasItem, c: String, at: Vector2, s: float) -> void:
	match c:
		"cold":
			var col := Color("6fb0dc")
			var w := maxf(2.0, s * 0.16)
			for k in 3:
				var d := Vector2.from_angle(PI / 2.0 + k * PI / 3.0)
				ci.draw_line(at - d * s, at + d * s, col, w)
				for side in [-1.0, 1.0]:
					var b: Vector2 = at + d * s * 0.6 * side
					ci.draw_line(b, b + d.rotated(0.8) * s * 0.3 * side, col, w * 0.8)
					ci.draw_line(b, b + d.rotated(-0.8) * s * 0.3 * side, col, w * 0.8)
			ci.draw_circle(at, s * 0.16, col)
		"bread":
			var crust := Color("d99a5b")
			var body := PackedVector2Array()
			for i in 13:
				var a := lerpf(PI, TAU, i / 12.0)
				body.append(at + Vector2(cos(a) * 0.95, -0.1 + sin(a) * 0.7) * s)
			body.append(at + Vector2(0.95, 0.6) * s)
			body.append(at + Vector2(-0.95, 0.6) * s)
			ci.draw_colored_polygon(body, crust)
			for x in [-0.45, 0.0, 0.45]:
				ci.draw_line(at + Vector2(x - 0.15, -0.35) * s, at + Vector2(x + 0.15, -0.05) * s, Color("f3d6a8"), maxf(2.0, s * 0.12))
			ci.draw_circle(at + Vector2(-0.5, -0.5) * s, s * 0.12, Color(1, 1, 1, 0.4))
		"hot":
			var outer := PackedVector2Array()
			var inner := PackedVector2Array()
			for i in 17:
				var a := lerpf(-PI * 0.15, PI * 1.15, i / 16.0)
				outer.append(at + Vector2(cos(a) * 0.62, 0.28 + sin(a) * 0.62) * s)
				inner.append(at + Vector2(cos(a) * 0.34, 0.5 + sin(a) * 0.34) * s)
			outer.append(at + Vector2(0.1, -1.0) * s)
			inner.append(at + Vector2(0.05, -0.2) * s)
			ci.draw_colored_polygon(outer, Color("f0844b"))
			ci.draw_colored_polygon(inner, Color("f7d46b"))
		"sweet":
			var col := Color("e27d8c")
			for side in [-1.0, 1.0]:
				ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.45 * side, 0) * s, at + Vector2(1.0 * side, -0.45) * s,
					at + Vector2(1.0 * side, 0.45) * s]), col.lightened(0.2))
			ci.draw_circle(at, s * 0.55, col)
			ci.draw_arc(at, s * 0.32, -0.6, 2.2, 10, Color(1, 1, 1, 0.75), maxf(2.0, s * 0.12))


## The picnic basket: wicker, a gingham cloth peeking out and a handle; open, its lid back and food peeking out.
func _paint_basket(open: bool) -> void:
	var wick := Color("cf9b62")
	Things._soft_poly(cv, PackedVector2Array([Vector2(-50, 4), Vector2(50, 4), Vector2(42, 52), Vector2(-42, 52)]), 8.0,
		Color(0, 0, 0, 0.07))
	if not open:
		cv.draw_arc(Vector2(0, -6), 34.0, PI * 1.08, PI * 1.92, 16, wick.darkened(0.2), 7.0)   # the handle
	Things._soft_poly(cv, PackedVector2Array([Vector2(-48, -4), Vector2(48, -4), Vector2(40, 46), Vector2(-40, 46)]), 8.0, wick)
	for y in [8.0, 20.0, 32.0]:   # the weave
		cv.draw_line(Vector2(-44 + (y - 8.0) * 0.12, y), Vector2(44 - (y - 8.0) * 0.12, y), wick.darkened(0.15), 3.0)
	for x in [-30.0, -15.0, 0.0, 15.0, 30.0]:
		cv.draw_line(Vector2(x, -2), Vector2(x * 0.86, 44), wick.lightened(0.12), 3.0)
	if open:
		cv.draw_circle(Vector2(-18, -10), 11.0, Color("df5454"))   # food peeking out
		cv.draw_circle(Vector2(4, -14), 10.0, Color("f7d46b"))
		cv.draw_circle(Vector2(22, -9), 9.0, Color("8cc084"))
		Things._soft_poly(cv, PackedVector2Array([Vector2(-50, -30), Vector2(50, -30), Vector2(50, -44), Vector2(-50, -44)]),
			6.0, wick.darkened(0.08))   # the lid, tipped back
	else:
		Things._soft_poly(cv, PackedVector2Array([Vector2(-52, -14), Vector2(52, -14), Vector2(52, -2), Vector2(-52, -2)]),
			6.0, wick.darkened(0.08))   # the lid
	for k in 4:   # gingham cloth peeking from under the lid
		var x := -36.0 + k * 24.0
		cv.draw_colored_polygon(PackedVector2Array([Vector2(x - 9, -2), Vector2(x + 9, -2), Vector2(x, 10)]),
			Color("e27d8c") if k % 2 == 0 else Color("fffaf2"))


## The lemonade jug: glass, lemonade `col` inside with lemon slices, and a handle.
func _paint_jug(col: Color) -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-30, 46), Vector2(30, 46), Vector2(30, 56), Vector2(-30, 56)]), 8.0,
		Color(0, 0, 0, 0.06))
	cv.draw_arc(Vector2(32, 0), 18.0, -PI / 2.0, PI / 2.0, 12, Color("b9cfdd"), 7.0)   # the handle
	var jug := PackedVector2Array([Vector2(-30, -42), Vector2(26, -42), Vector2(32, 48), Vector2(-32, 48)])
	cv.draw_colored_polygon(jug, Color(0.86, 0.94, 1.0, 0.7))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-28, -18), Vector2(27, -18), Vector2(31, 45), Vector2(-31, 45)]), col)
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-30, -42), Vector2(-42, -50), Vector2(-24, -48)]),
		Color(0.86, 0.94, 1.0, 0.8))   # the spout
	for p in [Vector2(-10, 6), Vector2(12, 24), Vector2(-6, 32)]:   # lemon slices
		cv.draw_circle(p, 9.0, Color("f2c84b"))
		cv.draw_circle(p, 6.0, Color("fbeaa0"))
	cv.draw_polyline(PackedVector2Array([jug[0], jug[3], jug[2], jug[1]]), Color("b9cfdd"), 3.0)
	cv.draw_line(Vector2(-20, -32), Vector2(-22, 36), Color(1, 1, 1, 0.6), 4.0)   # a shine


func _paint_ant() -> void:
	var ink := Color("5a4636")
	for s in [-1.0, 1.0]:   # legs
		for x in [-3.0, 0.0, 3.0]:
			cv.draw_line(Vector2(x, 0), Vector2(x + 1.0, 6.0 * s), ink, 1.3)
	cv.draw_circle(Vector2(-5, 0), 3.0, ink)
	cv.draw_circle(Vector2(0, 0), 2.4, ink)
	cv.draw_circle(Vector2(5.5, 0), 3.6, ink)


## The kite: a diamond in two colours with its sticks, and a tail of bows (pointing down).
func _paint_kite(k: int) -> void:
	var a: Color = KITE_COLS[k][0]
	var b: Color = KITE_COLS[k][1]
	var top := Vector2(0, -60)
	var right := Vector2(34, -22)
	var bottom := Vector2(0, 30)
	var left := Vector2(-34, -22)
	var mid := Vector2(0, -22)
	cv.draw_colored_polygon(PackedVector2Array([top, right, mid]), a)
	cv.draw_colored_polygon(PackedVector2Array([top, mid, left]), b)
	cv.draw_colored_polygon(PackedVector2Array([left, mid, bottom]), a)
	cv.draw_colored_polygon(PackedVector2Array([mid, right, bottom]), b)
	cv.draw_line(top, bottom, Color("c79a6b"), 2.5)
	cv.draw_line(left, right, Color("c79a6b"), 2.5)
	var tail := PackedVector2Array([bottom, Vector2(6, 42), Vector2(-4, 54), Vector2(5, 66), Vector2(0, 74)])
	cv.draw_polyline(tail, Color("8a7a6e"), 2.0)
	for i in [1, 3]:
		var p: Vector2 = tail[i]
		var col := a if i == 1 else b
		cv.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-9, -5), p + Vector2(-9, 5)]), col)
		cv.draw_colored_polygon(PackedVector2Array([p, p + Vector2(9, -5), p + Vector2(9, 5)]), col)


# ---------------------------------------------------------------- drawing

## The still scenery (redrawn as the picnic grows): the lawn in this look, flowers where nothing else is, the picnic
## cloth and plates, the friends' blankets (once they've come; their pets are drawn live, to hop) and the mats.
func _paint_scenery() -> void:
	var lv := _lvl()
	var grass: Color = GRASS[lv]
	draw_table(grass)
	for t in _tuft_list():
		var q: Vector2 = t[0]
		var sz: float = t[1]
		for k in 3:
			cv.draw_line(q + Vector2((k - 1) * 5.0, 0) * sz, q + Vector2((k - 1) * 8.0, -12.0 + absf(k - 1) * 4.0) * sz,
				grass.darkened(0.1), 3.0)
	var items := _decor_items()
	for k in flower_spots.size():
		var q: Vector2 = flower_spots[k]
		cv.draw_set_transform(q, facing(q), Vector2.ONE)
		Things.draw(cv, items[k % items.size()], Vector2.ZERO, 18.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_picnic_cloth(lv)
	for j in food_angles.size():
		var q := food_pos(j)
		cv.draw_circle(q + Vector2(3, 5), 47.0, Color(0, 0, 0, 0.07))
		cv.draw_circle(q, 47.0, Color("fffdf8"))
		cv.draw_circle(q, 37.0, Color("f6efe2"))
		cv.draw_arc(q, 42.0, PI * 1.1, PI * 1.45, 10, Color(1, 1, 1, 0.9), 4.0)
	if friends_on:
		for f in friends.size():
			_paint_blanket(f)
	for i in mat_angles.size():
		_draw_mat(i)


func _scenery_key() -> Array:
	return super() + [friends_on, food_cols.duplicate(), flower_spots.duplicate()]


## A friend's picnic blanket with its three favourites round where its pet sits.
func _paint_blanket(f: int) -> void:
	var p := friend_pos(f)
	cv.draw_circle(p + Vector2(3, 5), FRIEND_SIZE + 1.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(p, FRIEND_SIZE, Color("fbf3e6"))
	for k in 10:
		cv.draw_circle(p + Vector2.from_angle(k * TAU / 10.0 + 0.3) * (FRIEND_SIZE - 12.0), 4.0, Color(ACCENT, 0.35))
	cv.draw_arc(p, FRIEND_SIZE - 2.0, 0, TAU, 40, Color(ACCENT, 0.6), 4.0)
	var likes: Array = friends[f]["likes"]
	for k in likes.size():
		var q := p + Vector2.from_angle(facing(p) + PI / 2.0 + k * TAU / 3.0) * 38.0
		Things.draw(cv, {"kind": likes[k], "apple": false, "colour": food_cols.get(likes[k], Things.KINDS[likes[k]]["colour"]),
			"size": 1.0}, q, 13.0)


## What moves, every frame, over the scenery.
func _draw() -> void:
	make_early_pics()
	_draw_peer_dots()
	for i in mats.size():
		_draw_hearts(i)
		_draw_noes(i)
	if tip_held() or _glass_held():   # where "no, thanks" (or a drink for the robot) goes: a soft, still ring
		cv.draw_arc(CENTRE, NO_R, 0, TAU, 64, Color(ACCENT, 0.45), 6.0)
		cv.draw_arc(CENTRE, NO_R + 9.0, 0, TAU, 64, Color(ACCENT, 0.15), 8.0)
	_draw_toys()
	_draw_ants()
	_draw_wish_cloud()
	draw_ripples()


func _glass_held() -> bool:
	for t in touches.values():
		var c: Variant = t["card"]
		if c != null and is_instance_valid(c) and c is GlassCard:
			return true
	return false


## Mat i's last noes, crossed out, on the mat's inner edge (the newest pops in).
func _draw_noes(i: int) -> void:
	var noes: Array = mats[i]["no"]
	var n := mini(noes.size(), 3)
	var p := mat_pos(i)
	var inward := deg_to_rad(mat_angles[i]) + PI
	for k in n:
		var kind: String = noes[noes.size() - 1 - k]
		var col: Color = food_cols.get(kind, Things.KINDS[kind]["colour"])
		var s := 1.0
		if k == 0:
			var t: float = (time - float(mats[i]["no_at"])) / 0.4
			if t < 1.0:
				s = (1.0 + 0.3 * sin(clampf(t, 0.0, 1.0) * PI)) * clampf(t * 3.0, 0.0, 1.0)
		if s <= 0.01:
			continue
		var q := p + Vector2.from_angle(inward + (k - 1) * 0.42) * (MAT_SIZE + 2.0)
		Stamp.draw(cv, _no_key(kind, col), Vector2(20, 20), _stamp_paint.bind(_paint_no.bind(kind, col)), q, facing(p),
			Color.WHITE, Vector2.ONE * s)


func _pop(k: float) -> float:
	var s := 1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0
	return s * minf(1.0, k * 3.0)


func _draw_toys() -> void:
	if toys.has("basket"):
		var t: Dictionary = toys["basket"]
		var open: bool = t["open"] > 0.35
		Stamp.draw(cv, "psug basket %d" % int(open), Vector2(62, 58), _stamp_paint.bind(_paint_basket.bind(open)), t["pos"],
			facing(t["pos"]), Color.WHITE, Vector2.ONE * _pop(t["in"]) * 0.85)
	if toys.has("jug"):
		var t: Dictionary = toys["jug"]
		var tilt := 0.0
		if t["pour"] >= 0.0:
			var k: float = t["pour"] / POUR_SECONDS
			tilt = -0.55 * sin(clampf(k, 0.0, 1.0) * PI)
		tilt += sin(t["wig"] * 18.0) * 0.12 * t["wig"]
		var at: Vector2 = t["pos"]
		Stamp.draw(cv, "psug jug %s" % lemon_col().to_html(), Vector2(48, 62), _stamp_paint.bind(_paint_jug.bind(lemon_col())),
			at, facing(at) + tilt, Color.WHITE, Vector2.ONE * _pop(t["in"]) * 0.8)
		if t["pour"] >= 0.0:   # the glass filling on its spot (a few shapes, live)
			var g := _glass_spot()
			var fill := clampf((t["pour"] / POUR_SECONDS - 0.15) / 0.75, 0.0, 1.0)
			cv.draw_set_transform(g, facing(g), Vector2.ONE * GLASS_SCALE)
			GlassCard.paint_glass(cv, lemon_col(), Vector2(0, 6), 1.0, fill)
			cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if friends_on:
		var k: float = toys.get("friends", {"in": 1.0})["in"]
		for f in friends.size():
			var p := friend_pos(f)
			var s := _pop(k)
			if pet_hop.has(f):
				s *= 1.0 + 0.25 * sin(clampf(pet_hop[f] / 0.5, 0.0, 1.0) * PI)
			var pet: String = friends[f]["pet"]
			Stamp.draw(cv, "psug pet %s" % pet, Vector2(30, 30), _stamp_paint.bind(_paint_pet.bind(pet)), p, facing(p),
				Color.WHITE, Vector2.ONE * s)
	if toys.has("kite"):
		var t: Dictionary = toys["kite"]
		var sway := sin(time * 0.9) * 0.08
		var at: Vector2 = t["pos"] + Vector2(sin(time * 0.6) * 6.0, cos(time * 0.7) * 4.0)
		var spin := 0.0
		if t["loop"] >= 0.0:
			var k: float = t["loop"]
			spin = TAU * k * k * (3.0 - 2.0 * k)
		var rot := facing(at) + PI + sway
		var anchor := CENTRE + (at - CENTRE).normalized() * (CLOTH_IN + 30.0)
		cv.draw_line(at + Vector2(0, -30).rotated(rot), anchor, Color(0.42, 0.35, 0.31, 0.45), 2.0)
		var kk := look % KITE_COLS.size()
		Stamp.draw(cv, "psug kite %d" % kk, Vector2(50, 78), _stamp_paint.bind(_paint_kite.bind(kk)), at, rot + spin,
			Color.WHITE, Vector2.ONE * _pop(t["in"]) * 0.75)


func _draw_ants() -> void:
	var places := _ant_places()
	if places.is_empty():
		return
	var s := 1.0
	if ants.has("hop"):
		s = 1.0 + 0.4 * sin(clampf(ants["hop"] / 0.5, 0.0, 1.0) * PI)
	var lead: Vector2 = ants.get("to", places[0])
	if ants["state"] == "walk" and ants["card"] != null and is_instance_valid(ants["card"]):
		lead = ants["card"].position
	for k in places.size():
		var q: Vector2 = places[k]
		var ahead: Vector2 = places[k - 1] if k > 0 else lead
		var rot := (ahead - q).angle() if ahead.distance_to(q) > 0.5 else 0.0
		Stamp.draw(cv, "psug ant", Vector2(10, 9), _stamp_paint.bind(_paint_ant), q, rot, Color.WHITE, Vector2.ONE * s)


## People like you: a dotted line from the mat (or friend) a suggestion came from to the suggestion, while it waits
## beside its mat. Drawn as one list of triangles, worked out again only when the lines change (as game_suggest).
func _draw_peer_dots() -> void:
	var lines := []
	for i in mats.size():
		var t: Variant = mats[i]["tip"]
		if t != null and is_instance_valid(t) and not t.lifted and int(mats[i]["from"]) >= 0 \
				and t.target_pos.distance_to(tip_pos(i)) < 2.0:
			lines.append([i, mats[i]["from"], mats[i]["via"]])
	var sig := [lines, mat_angles, friend_angles]
	if sig != _dots_sig:
		_dots_sig = sig.duplicate(true)
		_dot_pts.clear()
		_dot_idx.clear()
		for l in lines:
			var from: Vector2 = mat_pos(l[1]) if l[2] == "mat" else friend_pos(l[1])
			var to := tip_pos(l[0])
			var d := (to - from).normalized()
			_dotted(from + d * (MAT_SIZE if l[2] == "mat" else FRIEND_SIZE), to - d * 40.0)
		_dot_cols.resize(_dot_pts.size())
		_dot_cols.fill(DOT_COLOUR)
	if not _dot_idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(cv.get_canvas_item(), _dot_idx, _dot_pts, _dot_cols)


func _draw_wish_cloud() -> void:
	var at := CENTRE + WishCloud.AT
	var total := need()
	var col: Color = food_cols.get(example, Color.WHITE)
	if play == "play" and cloud_pop < 0.0:
		var s := 1.0 + 0.12 * sin(clampf(cloud_bump / 0.4, 0.0, 1.0) * PI)
		Stamp.draw(cv, _wish_key(wish), WISH_HALF, _stamp_paint.bind(_paint_wish.bind(cat, example, col, wish, total)),
			at + Vector2(0, WishCloud.bob(time)), 0.0, Color.WHITE, Vector2.ONE * s)
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():   # a wish came true: the cloud swells and fades
		Stamp.draw(cv, _wish_key(total), WISH_HALF, _stamp_paint.bind(_paint_wish.bind(cat, example, col, total, total)), at,
			0.0, Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])
