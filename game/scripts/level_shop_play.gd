extends "res://scripts/level_shop.gd"
## World 2, "Fruit shop", as a play space (the user, 30 Dec 2026, after a grown-up tester still didn't understand the
## levels but liked the sandbox: "make all 14 world like sandbox but with tasks that is like up for the user to
## figureout with a little guide ... pok pok its mostly all like sandbox but they can just play around without finishing
## the task"; picks: the robot's wishes shown as a picture in its thought bubble, "simple as a picture book"; done
## wishes make "the world grow and new things happening in the world", not a next level; Fruit shop first).
##
## No levels and nothing to finish. The shop is open from the start and never closes:
##   Play:   animal customers walk up, each with a picture of the fruit they want; kids hand it over (drag or flick).
##           Wrong fruit gets a polite no. Every fruit that changes hands is seen by the robot (teaching AI).
##   Wish:   the robot's thought cloud, over its head, shows the fruit it wants to learn this time (apple, banana,
##           grapes, pear or orange, a new one each time, in 3 to 5 looks: colours and sizes of the same kind) and
##           three dots. Once kids have served it 2 of that fruit and 2 others, the robot serves customers who want it
##           by itself (using AI), the nearest fruit it thinks fits; a "no thanks" teaches it. Each right serve fills a
##           dot. Three dots: a little party, the robot says what it learned, and the shop grows.
##   Grows:  each wish done, the shop changes look (morning, market day, evening) and something new comes to play
##           with: a juice blender (drop any fruit in: juice! hand it to a customer, or to the robot), then a fruit tree
##           (tap it: a fruit drops onto the shelf). Then the next fruit to learn.
## Kids can ignore the wish: customers, toys and the robot's learning go on anyway. It can't get stuck: customers keep
## coming, the shelf always has what a waiting customer wants (_make_sure_on_belt), and a robot that picks wrong learns
## from it and never offers that customer the same kind again, so every wish ends.
## The hint hand shows serving the first customer, then only after HINT_AFTER seconds with nobody served.

const FRUITS: Array[String] = ["apple", "banana", "grapes", "pear", "orange"]
## The looks of each fruit to learn: [colour, size]. Apples have their own kinds (Items.KINDS apple_*); the first look
## of the others is its Items.KINDS colour and size, so its card is the one every level makes.
const LOOKS := {
	"banana": [[Color("f7d46b"), 1.1], [Color("cfd36a"), 1.05], [Color("f0bd4c"), 1.15], [Color("f6dd82"), 0.85]],
	"grapes": [[Color("8f6bb0"), 1.0], [Color("a9c76a"), 1.0], [Color("b0506a"), 0.95], [Color("7a5aa0"), 0.8]],
	"pear": [[Color("bccb62"), 1.05], [Color("e3cf6a"), 1.0], [Color("c9845a"), 1.0], [Color("a7c25a"), 0.85]],
	"orange": [[Color("f2a649"), 1.0], [Color("ee8f3a"), 1.05], [Color("f5b04f"), 0.8], [Color("f4bb6a"), 0.95]],
}
const FRUIT_NAMES := {"apple": "f_apple", "banana": "banana", "grapes": "f_grapes", "pear": "f_pear", "orange": "f_orange"}
const OTHERS := 5              # other fruit on the shelf with each fruit to learn
const READY_YES := 2           # the robot serves once kids have shown it this many of the fruit ...
const READY_NO := 2            # ... and this many others
const MEMORY_MAX := 5          # it remembers at most this many of each (the oldest goes)
const WISH_RIGHT := 3          # right serves by the robot to make a wish come true
const CHEER_SECONDS := 2.6
const HINT_AFTER := 20.0       # after the first serve, the hand hints only after this long with nobody served
const TALK_KEY := "shop_play"
## The toys that come as the shop grows, in order.
const TOYS: Array[String] = ["blender", "tree"]
const TOY_R := 300.0           # how far from the middle toys stand (a crate's corner, just inside it)
const TOY_SCALE := 0.85
const BLEND := 90              # basket_at's answer for the blender
const BLEND_R := 62.0
const BLEND_SECONDS := 1.4
const JUICE_MAX := 3
const JUICE_SCALE := 0.8
const TREE_R := 70.0
const TREE_GAP := 0.6          # seconds between fruit from the tree
const BELT_MAX := 12           # the tree drops no more fruit while the shelf holds this many
const WISH_AT := WishCloud.AT

var fruit := "apple"           # the fruit the robot wants to learn now
var order: Array[String] = []  # this visit's fruit, in the order they come
var grow := 0                  # how many wishes came true this visit
var wish := 0                  # the robot's right serves of this fruit (the dots)
var play := "play"             # "play", or "cheer" while a wish comes true
var toys := {}                 # toy -> {pos, rot, in (0..1 popping in)}
var blend := {}                # {colour, t} while the blender whirs
var juices: Array[Card] = []
var tree_sway := 0.0
var tree_next := 0.0
var cloud_pop := -1.0          # seconds since the wish cloud popped (a wish came true), or -1


class JuiceCard extends Card:
	func _paint_face(ci: CanvasItem, _step: int) -> void:
		var h := SIZE / 2.0
		Card._face_style.draw(ci.get_canvas_item(), Rect2(-h, -h, SIZE, SIZE))
		paint_juice(ci, item["colour"], Vector2(0, 6), 1.0)

	## A glass of juice in `col`, with a straw and a slice on the rim, round `at`.
	static func paint_juice(ci: CanvasItem, col: Color, at: Vector2, s: float) -> void:
		var glass := PackedVector2Array([at + Vector2(-24, -30) * s, at + Vector2(24, -30) * s, at + Vector2(18, 34) * s,
			at + Vector2(-18, 34) * s])
		ci.draw_line(at + Vector2(6, -46) * s, at + Vector2(-4, 10) * s, Color("f08a9b"), 6.0 * s)   # the straw
		ci.draw_colored_polygon(glass, Color(0.86, 0.94, 1.0, 0.6))
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-22, -16) * s, at + Vector2(22, -16) * s,
			at + Vector2(18, 31) * s, at + Vector2(-18, 31) * s]), col)
		ci.draw_polyline(PackedVector2Array([glass[0], glass[3], glass[2], glass[1]]), Color("b9cfdd"), 3.0 * s)
		ci.draw_line(at + Vector2(-14, -8) * s, at + Vector2(-11, 22) * s, Color(1, 1, 1, 0.55), 4.0 * s)
		ci.draw_circle(at + Vector2(22, -30) * s, 10.0 * s, col.lightened(0.15))   # a slice on the rim
		ci.draw_circle(at + Vector2(22, -30) * s, 6.0 * s, col.lightened(0.45))


func restart() -> void:
	order.assign(FRUITS)
	order.shuffle()   # a new fruit first each visit
	grow = 0
	fruit = order[0]
	look = 0
	wish = 0
	play = "play"
	cloud_pop = -1.0
	toys.clear()
	blend = {}
	for j in juices:
		if is_instance_valid(j):
			j.queue_free()
	juices.clear()
	super()
	phase = Phase.TRY   # (the shop's TRY: customers come, the shelf turns, the robot may serve; no part lights)


# ---------------------------------------------------------------- the fruit to learn

## The kinds that count as this fruit (all the apples, or the one kind).
func fruit_kinds(f := fruit) -> Array[String]:
	if f == "apple":
		return Items.kinds(true)
	var out: Array[String] = [f]
	return out


## This fruit's looks as plain pictures (Items.plain's shape, with this look's colour and size).
func fruit_plains(f := fruit) -> Array:
	var out := []
	if not LOOKS.has(f):
		for k in fruit_kinds(f):
			var p := Items.plain(k)
			p["apple"] = true
			out.append(p)
		return out
	for lk in LOOKS[f]:
		out.append({"kind": f, "apple": true, "colour": lk[0], "size": lk[1]})
	return out


## The shelf for this fruit: its kinds, and OTHERS other fruit; as the shop grows, one or two of them look a lot like
## it (a harder test for the robot), the rest clearly not.
func make_stock() -> Dictionary:
	var yes := fruit_kinds()
	var others: Array[String] = []
	for k in Items.KINDS:
		if not k in yes and k != "ball":
			others.append(k)
	others.shuffle()
	others.sort_custom(func(a, b): return apple_gap(a, yes) < apple_gap(b, yes))
	var like := mini(grow, 2)
	var pick: Array[String] = others.slice(0, like)
	var far: Array[String] = others.slice(maxi(like, others.size() / 3))
	far.shuffle()
	pick.append_array(far.slice(0, OTHERS - like))
	return {"teach_yes": yes, "teach_no": pick, "try_yes": yes, "try_no": pick}


## Every fruit dealt is labelled for this wish (the robot's "yes": this fruit), and this fruit comes in one of its looks.
func _new_card(item: Dictionary, at: Vector2) -> Card:
	return super(dress(item), at)


func dress(item: Dictionary) -> Dictionary:
	var k: String = item.get("kind", "")
	if not Items.KINDS.has(k):
		return item
	item["apple"] = k in fruit_kinds()
	if item["apple"] and LOOKS.has(fruit):
		var lk: Array = LOOKS[fruit][randi() % LOOKS[fruit].size()]
		var col: Color = lk[0]
		item["colour"] = col.lightened(randf_range(0.0, 0.08)) if randf() < 0.5 else col.darkened(randf_range(0.0, 0.08))
		item["size"] = lk[1] * randf_range(0.93, 1.07)
		item["plain_colour"] = col
		item["plain_size"] = lk[1]
	return item


func _pick_kind(want_apple: bool, kinds_on_belt: Array) -> String:
	var pool := _shelf_kinds(want_apple)
	if pool.is_empty():
		pool = fruit_kinds() if want_apple else _typed(["orange", "kiwi", "lemon"])
	pool.shuffle()
	pool.sort_custom(func(x, y): return int(x in kinds_on_belt) < int(y in kinds_on_belt))
	return pool[0]


## Customers take turns: one wants this fruit, the next another fruit on the shelf.
func _next_wish() -> String:
	wish_i += 1
	if wish_i % 2 == 1:
		return "apple"   # (the shop's word for "the fruit the robot is learning")
	var others: Array[String] = _other_kinds()
	others.shuffle()
	for c in belt:
		if c.item["kind"] in others:
			return c.item["kind"]
	return others[0]


func _customers_open() -> bool:
	return play == "play"


func _talk_key() -> String:
	return TALK_KEY


func _talk_names() -> Dictionary:
	return {"fruit": FRUIT_NAMES[fruit]}


func _first_go_level() -> bool:
	return first_go_on


# ---------------------------------------------------------------- the robot learns, and serves

func ready_to_serve() -> bool:
	return learner.count(true) >= READY_YES and learner.count(false) >= READY_NO


## The robot sees every fruit that changes hands and remembers it (at most MEMORY_MAX of each, the oldest goes).
func _robot_sees(item: Dictionary, by_robot: bool, _r := 0) -> void:
	var label: bool = item["apple"]
	if not by_robot and learner.count(label) >= MEMORY_MAX and learner.predict(item)["label"] == label:
		return   # (it knew that one already: nothing new)
	learner.forget_wrong(item["kind"], label)
	learner.add(item, label, _hand_seat)
	while learner.count(label) > MEMORY_MAX:
		for i in learner.examples.size():
			if learner.examples[i]["label"] == label:
				learner.examples.remove_at(i)
				break
	if not by_robot:
		robot.look_at_pos = robot.position + robot.memory_pos(learner.examples.size() - 1)
		robot.set_mood("happy", 0.5)


## A right serve fills a dot; the last one makes the wish come true.
func _robot_served(_r: int, ok: bool, _first_try: bool) -> void:
	results.clear()
	if not ok or play != "play":
		return
	wish += 1
	Sfx.play("happy", 1.2)
	if wish >= WISH_RIGHT:
		_cheer()


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	_cancel_serve()
	robot.want_pulse = [false, false]
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	talk_lesson(_talk_key(), _talk_thought())


## The wish came true: the shop grows (a new look and, while there are any, a new toy) and the next fruit comes.
func _grow() -> void:
	grow += 1
	fruit = order[grow % order.size()]
	look = grow % SHOP_LOOKS.size()
	wish = 0
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	_cancel_serve()
	learner.clear()
	robot.highlight = -1
	for r in robots.size():
		robots[r].why = null
		_why_cards[r] = null
	_why_said = false
	_last_right = {}
	for b in spot_n:   # everyone goes home happy; new customers come for the new fruit
		if customers[b] != null and customers[b]["state"] != "leave":
			customers[b]["state"] = "leave"
			customers[b]["t"] = 0.0
	_reset_empty_for()
	first_go = {"step": "wait", "t": 0.0} if _first_go_level() else {"step": "done"}
	stock = make_stock()
	_clear_belt()
	for i in BELT_START:
		_spawn_belt_card(i * TAU / BELT_START)
	_place_toys()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(_talk_key(), _talk_names(), _talk_later())
	talk_goal(_talk_key())
	goal_at = time


# ---------------------------------------------------------------- toys

func _setup_spots() -> void:
	super()
	_place_toys()


## The toys this far grown, each in a crate's corner (the crate goes), the one nearest seat 1 first; with no crate
## left, where it is furthest from the customers and the other toys.
func _place_toys() -> void:
	var n := mini(grow, TOYS.size())
	for i in n:
		var name: String = TOYS[i]
		if toys.has(name):
			continue
		var best := PI / 2.0
		var best_room := -INF
		var free: Array[float] = crate_angles.filter(func(a): return toys.values().all(
			func(t): return (CENTRE + Vector2.from_angle(a) * TOY_R).distance_to(t["pos"]) > 150.0))
		for a in free:
			var room := -absf(angle_difference(a, PI / 2.0))
			if room > best_room:
				best_room = room
				best = a
		for k in (24 if free.is_empty() else 0):
			var a := k * TAU / 24.0
			var p := CENTRE + Vector2.from_angle(a) * TOY_R
			var room := INF
			for b in spot_n:
				room = minf(room, p.distance_to(spot_pos(b)))
			for t in toys.values():
				room = minf(room, p.distance_to(t["pos"]))
			room -= absf(angle_difference(a, PI / 2.0)) * 4.0   # (a tie goes to the side nearest seat 1)
			if room > best_room:
				best_room = room
				best = a
		var at := CENTRE + Vector2.from_angle(best) * TOY_R
		toys[name] = {"pos": at, "rot": facing(at), "in": 0.0}
	var kept: Array[float] = []
	for a in crate_angles:
		var p := CENTRE + Vector2.from_angle(a) * CRATE_R
		if toys.values().all(func(t): return p.distance_to(t["pos"]) > 150.0):
			kept.append(a)
	crate_angles = kept


func toy_at(p: Vector2) -> String:
	for name in toys:
		var r := BLEND_R if name == "blender" else TREE_R
		if p.distance_to(toys[name]["pos"]) <= r:
			return name
	return ""


func basket_at(p: Vector2) -> int:
	var b := super(p)
	if b >= 0:
		return b
	return BLEND if toy_at(p) == "blender" else -1


func _grabbable() -> Array[Card]:
	var out := super()
	for j in juices:
		if is_instance_valid(j) and j.state == "juice":
			out.append(j)
	return out


func _tap(p: Vector2) -> bool:
	if super(p):
		return true
	match toy_at(p):
		"blender":
			if blend.is_empty():
				blend = {"colour": Color(0.86, 0.94, 1.0, 0.0), "t": BLEND_SECONDS * 0.55}   # an empty whirr
				Sfx.play("pour", 1.3)
			return true
		"tree":
			_shake_tree()
			return true
	return false


func _shake_tree() -> void:
	tree_sway = 1.0
	Sfx.play("poke", 0.8)
	if time < tree_next or belt.size() >= BELT_MAX or play != "play":
		return
	tree_next = time + TREE_GAP
	var t: Dictionary = toys["tree"]
	var kinds := _shelf_kinds(randf() < 0.5)
	if kinds.is_empty():
		return
	var c := _new_card(Items.make(kinds[randi() % kinds.size()]), t["pos"] + Vector2(0, -40).rotated(t["rot"]))
	c.belt_angle = (t["pos"] - CENTRE).angle()
	c.scale = Vector2.ONE * 0.3
	belt.append(c)
	Sfx.play("pop", 1.1)


func _drop(c: Card, b: int) -> void:
	if c is JuiceCard:
		_drop_juice(c, b)
		return
	if b == BLEND:
		if not blend.is_empty() or play != "play":
			_back_on_belt(c)
			return
		belt.erase(c)
		var it: Dictionary = c.item
		_fly(c, toys["blender"]["pos"] + Vector2(0, -40).rotated(toys["blender"]["rot"]), func():
			blend = {"colour": it.get("plain_colour", it["colour"]), "t": 0.0}
			robot.look_at_pos = toys["blender"]["pos"]
			Sfx.play("pour")
			c.queue_free())
		return
	super(c, b)


## A glass of juice let go: to a waiting customer (they love it), to the robot (it drinks it), or it stays put.
func _drop_juice(c: Card, b: int) -> void:
	if b >= 0 and b < spot_n and is_waiting(b):
		_fly(c, hand_pos(b), func():
			var cu = customers[b]
			if cu != null and is_waiting(b):
				cu["state"] = "happy"
				cu["t"] = 0.0
				Sfx.play("happy")
				goal_reached()
			_gone(c))
		return
	if c.target_pos.distance_to(CENTRE) <= Robot.BODY_R + 30.0:
		_fly(c, CENTRE, func():
			robot.set_mood("happy", 1.2)
			Sfx.play("happy", 0.9)
			_gone(c))
		return
	c.state = "juice"
	var d := clampf(c.target_pos.distance_to(CENTRE), Robot.MEMORY_R + 60.0, SHOP_FLOOR_R - 30.0)
	c.target_pos = CENTRE + (c.target_pos - CENTRE).normalized() * d


func _release(c: Card) -> void:
	super(c)
	if c is JuiceCard:
		c.target_scale = JUICE_SCALE


func _gone(c: Card) -> void:
	juices.erase(c)
	if not is_instance_valid(c):
		return
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.tween_callback(c.queue_free)


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	tree_sway = maxf(0.0, tree_sway - delta / 1.4)
	if blend.is_empty():
		return
	blend["t"] += delta
	if blend["t"] < BLEND_SECONDS:
		return
	var col: Color = blend["colour"]
	blend = {}
	if col.a == 0.0:   # (an empty whirr)
		return
	var bt: Dictionary = toys["blender"]
	var j := JuiceCard.new()
	j.item = {"kind": "juice", "colour": col, "apple": false}
	var at: Vector2 = bt["pos"] + Vector2(0, -112).rotated(bt["rot"])   # (in front of it, towards the robot)
	j.position = bt["pos"]
	j.target_pos = at
	j.snap_rotation(facing(at))
	j.scale = Vector2.ONE * 0.2
	j.target_scale = JUICE_SCALE
	j.state = "juice"
	add_child(j)
	juices.append(j)
	Sfx.play("sparkle", 1.1)
	while juices.size() > JUICE_MAX:
		_gone(juices[0])


# ---------------------------------------------------------------- play

func _step(delta: float) -> void:
	_step_customers(delta)
	_move_belt(delta, true)
	_step_first_go(delta)
	_step_toys(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	match play:
		"play":
			robot.want_pulse = [learner.count(true) < READY_YES, learner.count(false) < READY_NO]
			if ready_to_serve() and first_go["step"] == "done":
				_step_serve(delta)
		"cheer":
			if phase_time > CHEER_SECONDS and not talk.reading():
				_grow()


func _has_progress() -> bool:
	return grow > 0 or not learner.examples.is_empty() or not juices.is_empty()


func _tutorial_on() -> bool:
	return _hand_ready()


func _hand_ready() -> bool:
	return play == "play" and first_go["step"] == "done"


func _guide_taught() -> bool:
	return grow > 0 or not learner.examples.is_empty()


func _tutorial_move() -> Dictionary:
	if _guide_taught() and time - goal_at < HINT_AFTER:
		return {}
	return super()


# ---------------------------------------------------------------- pictures

func _early_label(k: String) -> bool:
	return k in fruit_kinds()


func _early_extra() -> String:
	return "%s %d" % [fruit, grow]


## As the shop's (cards, memories, wish bubbles), and this fruit's other looks, the juice of every fruit on the shelf,
## the toys and the wish cloud: all made as the shop opens or grows.
func _early_fruit_cards() -> void:
	super()
	var cards := []
	var pics := []
	var colours := {}
	for p in fruit_plains():
		colours[p["colour"]] = true
		var base: Dictionary = Items.KINDS[p["kind"]]
		if not LOOKS.has(fruit) or (p["colour"] == base["colour"] and p["size"] == base["size"]):
			continue   # (super made it: the kind's own look)
		var c := Card.new()
		c.item = p
		cards.append(c)
		for hl in [false, true]:
			var pic: Array = robots[0].memory_pic(p, true, hl)
			var paint: Callable = pic[2]
			pics.append([pic[0], pic[1], func(): paint.call(cv)])
	for k in stock.get("teach_no", []):
		colours[Items.KINDS[k]["colour"]] = true
	for col in colours:
		var j := JuiceCard.new()
		j.item = {"kind": "juice", "colour": col, "apple": false}
		cards.append(j)
	for w in WISH_RIGHT + 1:
		pics.append([_wish_cloud_key(w), WISH_HALF, _paint_wish.bind(fruit, w)])
	pics.append(["play blender", Vector2(56, 78), _paint_blender])
	pics.append(["play pot", Vector2(40, 36), _paint_pot])
	pics.append(["play canopy", Vector2(64, 64), _paint_canopy])
	early_cards(cards)
	early_pics(pics)


func _wish_key(want: String) -> String:
	return "fruit " + fruit if want == "apple" else want


func _draw_wish(want: String, at: Vector2) -> void:
	if want == "apple" and fruit == "apple":
		_draw_apple_sign(at + Vector2(0, -2), 0.6, true)
	elif want == "apple":
		Items.draw(cv, fruit_plains()[0].merged({"size": 1.0}, true), at + Vector2(0, 2), 22.0)
	else:
		super(want, at)


func _draw() -> void:
	super()
	for name in toys:
		_draw_toy(name)
	_draw_wish_cloud()


func _draw_toy(name: String) -> void:
	var t: Dictionary = toys[name]
	var k: float = t["in"]
	var s := 1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0   # pops in, a little big, then settles
	s *= minf(1.0, k * 3.0) * TOY_SCALE
	if s <= 0.01:
		return
	var at: Vector2 = t["pos"]
	var rot: float = t["rot"]
	if name == "tree":
		Stamp.draw(cv, "play pot", Vector2(40, 36), _stamp_paint.bind(_paint_pot), at + Vector2(0, 40).rotated(rot) * s, rot,
			Color.WHITE, Vector2.ONE * s)
		var sway := sin(time * TAU * 1.4) * 0.07 * tree_sway
		var base: Vector2 = at + Vector2(0, 20).rotated(rot) * s
		Stamp.draw(cv, "play canopy", Vector2(64, 64), _stamp_paint.bind(_paint_canopy),
			base + Vector2(0, -44).rotated(rot + sway) * s, rot + sway, Color.WHITE, Vector2.ONE * s)
		return
	# The blender, and while it whirs the juice going round inside it (a few shapes, live).
	var held := false
	for tc in touches.values():
		var c: Card = tc["card"]
		if c != null and is_instance_valid(c) and not c is JuiceCard and c.position.distance_to(at) <= BLEND_R * 1.4:
			held = true
	if held:
		cv.draw_circle(at, BLEND_R + 10.0, Color("eeb050", 0.25))
	Stamp.draw(cv, "play blender", Vector2(56, 78), _stamp_paint.bind(_paint_blender), at, rot, Color.WHITE, Vector2.ONE * s)
	if blend.is_empty():
		return
	var bt: float = blend["t"] / BLEND_SECONDS
	var col: Color = blend["colour"]
	cv.draw_set_transform(at, rot, Vector2.ONE * s)
	if col.a > 0.0:
		var lvl := 28.0 - 66.0 * minf(1.0, bt * 3.0) * (1.0 - smoothstep(0.85, 1.0, bt))
		var w := lerpf(25.0, 31.0, (30.0 - lvl) / 78.0) - 3.0
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-w, lvl), Vector2(w, lvl), Vector2(22, 27), Vector2(-22, 27)]), col)
	for i in 3:   # the swirl
		var a := time * TAU * 1.2 + i * TAU / 3.0
		cv.draw_arc(Vector2(0, -6), 14.0 + i * 4.0, a, a + 1.2, 10, Color(1, 1, 1, 0.7), 3.0)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _paint_blender() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-40, 38), Vector2(40, 38), Vector2(40, 72), Vector2(-40, 72)]), 12.0,
		Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-38, 30), Vector2(38, 30), Vector2(38, 66), Vector2(-38, 66)]), 10.0,
		SHOP_ACCENT.lerp(Color("fffaf2"), 0.3))
	cv.draw_circle(Vector2(0, 48), 8.0, Color("fffaf2"))
	cv.draw_circle(Vector2(0, 48), 4.0, SHOP_ACCENT)
	var jug := PackedVector2Array([Vector2(-31, -48), Vector2(31, -48), Vector2(25, 30), Vector2(-25, 30)])
	cv.draw_arc(Vector2(34, -10), 17.0, -PI / 2.0, PI / 2.0, 12, Color("b9cfdd"), 7.0)   # the handle
	cv.draw_colored_polygon(jug, Color(0.86, 0.94, 1.0, 0.7))
	cv.draw_polyline(PackedVector2Array([jug[0], jug[3], jug[2], jug[1]]), Color("b9cfdd"), 3.0)
	cv.draw_line(Vector2(-20, -38), Vector2(-16, 18), Color(1, 1, 1, 0.7), 4.0)   # a shine
	for y in [-24.0, -2.0, 18.0]:   # marks on the jug
		cv.draw_line(Vector2(18, y), Vector2(24, y), Color("b9cfdd"), 2.0)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-35, -62), Vector2(35, -62), Vector2(35, -48), Vector2(-35, -48)]), 6.0,
		SHOP_ACCENT)
	cv.draw_circle(Vector2(0, -66), 8.0, SHOP_ACCENT.darkened(0.1))


func _paint_pot() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-26, 18), Vector2(26, 18), Vector2(26, 33), Vector2(-26, 33)]), 6.0,
		Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-28, -10), Vector2(28, -10), Vector2(21, 28), Vector2(-21, 28)]), 6.0,
		Color("d9875e"))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-33, -18), Vector2(33, -18), Vector2(33, -6), Vector2(-33, -6)]), 5.0,
		Color("e39a72"))
	cv.draw_line(Vector2(-16, 4), Vector2(16, 4), Color("c97650"), 3.0)


func _paint_canopy() -> void:
	cv.draw_line(Vector2(0, 46), Vector2(0, 6), Items.STEM, 10.0)   # the trunk
	cv.draw_circle(Vector2(0, 4), 52.0, Color(0, 0, 0, 0.05))
	for c in [[Vector2(-26, 4), 28.0, Color("6fa866")], [Vector2(26, 4), 28.0, Color("6fa866")],
			[Vector2(0, -18), 34.0, Color("8cc084")], [Vector2(-18, 14), 24.0, Color("8cc084")],
			[Vector2(18, 14), 24.0, Color("8cc084")]]:
		cv.draw_circle(c[0], c[1], c[2])
	cv.draw_arc(Vector2(-6, -24), 22.0, PI * 1.05, PI * 1.45, 8, Color(1, 1, 1, 0.35), 5.0)
	for f in [[Vector2(-28, 6), Color("df5454")], [Vector2(20, -22), Color("f2a649")], [Vector2(8, 16), Color("f7d46b")],
			[Vector2(-10, -34), Color("df5454")], [Vector2(32, 10), Color("8f6bb0")]]:
		cv.draw_circle(f[0], 8.0, f[1])
		cv.draw_circle(f[0] + Vector2(-2.5, -2.5), 2.5, Color(1, 1, 1, 0.6))


# ---------------------------------------------------------------- the wish cloud

const WISH_HALF := WishCloud.HALF


func _wish_cloud_key(w: int) -> String:
	return "play wish %s %d" % [fruit, w]


func _draw_wish_cloud() -> void:
	var at := CENTRE + WISH_AT
	if play == "play" and cloud_pop < 0.0:
		stamp(_wish_cloud_key(wish), WISH_HALF, _paint_wish.bind(fruit, wish), at + Vector2(0, WishCloud.bob(time)))
		return
	if cloud_pop >= 0.0 and cloud_pop < 0.6:   # a wish came true: the cloud swells and fades
		var k := cloud_pop / 0.6
		Stamp.draw(cv, _wish_cloud_key(WISH_RIGHT), WISH_HALF, _stamp_paint.bind(_paint_wish.bind(fruit, WISH_RIGHT)), at,
			0.0, Color(1, 1, 1, 1.0 - k), Vector2.ONE * (1.0 + 0.5 * k))


## The robot's wish (WishCloud): the fruit it wants to learn, a "?", and a dot for each right serve.
func _paint_wish(f: String, w: int) -> void:
	var plain: Dictionary = fruit_plains(f)[0]
	var pic := plain.merged({"size": minf(plain["size"], 1.0)}, true)
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, r: float): Items.draw(ci, pic, at, r), w, WISH_RIGHT)
