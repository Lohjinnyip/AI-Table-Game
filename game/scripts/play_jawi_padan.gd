extends "res://scripts/jawi_play.gd"
## Jawi game 2, "Pasar Payang": words, at the market (the "Padan" mission of the "Misi Jawi Terengganu" page, "pick the
## Jawi word for the picture", made a play space; see jawi_play.gd).
##   Play:   goods sit in the stall baskets round the robot; Jawi word tags lie by the kids. Drag a tag onto the thing
##           it names: it hangs on the basket, the thing hops, and a moment later a shopper buys it (it pops away) and
##           new goods come with their tags. A tag on the wrong thing just slides back. A quick tap on a tag makes it
##           hop; a tap on a thing makes it hop and shows its tag's word in Rumi under the basket for a moment.
##   Wish:   the robot's thought cloud shows a stall (fruit, vegetables or food, a new one each time); the stalls fill
##           with it, and each right tag fills a dot (3, then 4).
##   Grows:  a new look for the market each wish, and the first two times something to play with: a trishaw (beca;
##           tap it: its bell rings and it rocks) and a big market umbrella (tap it: it opens and closes).
## Never stuck: every untagged thing has its tag on the table (and one tag more, for something sold), and new goods
## keep coming as things are bought.

## Each stall's goods: [piece kind (Items or Things), Malay word, Jawi (PRPM)].
const STALLS := {
	"buah": [["banana", "pisang", "ڤيسڠ"], ["apple_red", "epal", "ايڤل"], ["orange", "oren", "اورين"],
		["grapes", "anggur", "اڠݢور"], ["pineapple", "nanas", "نانس"], ["mango", "mangga", "مڠݢ"],
		["rambutan", "rambutan", "رمبوتن"], ["lemon", "limau", "ليماو"]],
	"sayur": [["carrot", "lobak", "لوبق"], ["corn", "jagung", "جاݢوڠ"], ["eggplant", "terung", "تروڠ"],
		["onion", "bawang", "باوڠ"], ["cabbage", "kubis", "کوبيس"], ["pumpkin", "labu", "لابو"],
		["mushroom", "cendawan", "چنداون"], ["potato", "kentang", "کنتڠ"]],
	"makanan": [["bun", "roti", "روتي"], ["milk", "susu", "سوسو"], ["satay", "sate", "ساتي"], ["friedegg", "telur", "تلور"],
		["riceball", "nasi", "ناسي"], ["watermelon", "tembikai", "تمبيکاي"], ["tomato", "tomato", "توماتو"]],
}
const STALL_ORDER: Array[String] = ["buah", "sayur", "makanan"]
## The stall's picture in the cloud (and the robot's thought).
const STALL_PIC := {"buah": "banana", "sayur": "carrot", "makanan": "bun"}
const STALL_R := 66.0
const GOODS_R := 268.0         # the baskets' middles, from the table's middle
const TAG_R := 420.0           # the tags' band
const SOLD_AFTER := 1.6        # seconds a tagged thing waits before a shopper buys it
const TINT := Color("e58f6a")
## The market (the user, 31 Dec 2026, picked "the market floor with stalls and striped awnings round the rim, crates,
## baskets"). Its looks, one per wish: [floor tile, the other floor tile, awning colour, second awning colour].
const LOOKS := [[Color("f3e6d0"), Color("e9d6b8"), Color("e58f6a"), Color("2f8f7a")],
	[Color("eef0e6"), Color("dfe3cf"), Color("df5454"), Color("e8a93a")],
	[Color("f6e9ef"), Color("ead3dc"), Color("4f7fc4"), Color("e58f6a")],
	[Color("eef1f5"), Color("d9e0ea"), Color("6fa866"), Color("df5454")],
	[Color("fbf2dc"), Color("f0e0b4"), Color("c8553d"), Color("4f9fae")]]
const TILE := 60.0
## The goods heaped on the displays round the rim: [colour, size].
const HEAPS := [[Color("f2a649"), 9.0], [Color("8cc084"), 8.0], [Color("df5454"), 6.0], [Color("7a4a8a"), 9.0],
	[Color("f7d46b"), 8.0], [Color("c8553d"), 8.0]]

var stall := "buah"
var order: Array[String] = []
var goods: Array = []          # per basket: {kind, word, jawi, tag (bool), t (seconds since tagged), hop, in}
var tags: Array[JawiCard] = []
var shown_word := {}           # basket -> seconds its Rumi word shows
var sold := 0
var beca_t := 0.0
var umbrella_open := true
var umbrella_t := 1.0


func _ready() -> void:
	piece_scale = 0.82
	super()


func _add_lines() -> void:
	TalkLines.add(game_id(), {
		"goal": [
			{"en": "Which word goes with which?", "ms": "Perkataan mana untuk yang mana?", "zh": "哪个词配哪个东西？"},
			{"en": "Can you tag my stall?", "ms": "Boleh kamu letak tanda di gerai saya?", "zh": "你能给我的摊位贴名牌吗？"},
			{"en": "Let's name the goods!", "ms": "Jom namakan barang!", "zh": "我们来给东西起名吧！"}],
		"lesson": [
			{"en": "Now I can read these words!", "ms": "Sekarang saya boleh baca perkataan ini!", "zh": "现在我会读这些词了！"},
			{"en": "Every thing has its word.", "ms": "Setiap barang ada perkataannya.", "zh": "每样东西都有它的词。"},
			{"en": "Now I know. You showed me.", "ms": "Sekarang saya tahu. Kamu tunjukkan.", "zh": "现在我知道了，是你教我的。"}]})


func stall_count() -> int:
	return 4 if Players.count < 3 else 6


func stall_pos(b: int) -> Vector2:
	var n := stall_count()
	return CENTRE + Vector2.from_angle(-PI / 2.0 + (b + 0.5) * TAU / n) * GOODS_R


func talk_keep_clear() -> Array:
	var out := super()
	for b in stall_count():
		out.append([stall_pos(b), 92.0])   # the stall's table and its basket
	return out


func _setup() -> void:
	for t in tags:
		if is_instance_valid(t):
			t.queue_free()
	tags.clear()
	goods.clear()
	shown_word.clear()
	sold = 0
	order.assign(STALL_ORDER)
	order.shuffle()
	var items := []
	var pics := []
	for st in STALLS:
		for g in STALLS[st]:
			items.append(_tag_item(g[2]))
			pics.append(["jp good " + g[0], Vector2(56, 56), _paint_good.bind(g[0])])
			pics.append(["jp word " + g[1], Vector2(56, 20), _paint_word.bind(g[1])])
			pics.append(["jp hung " + g[2], Vector2(46, 22), _paint_hung.bind(g[2])])
	premake_pieces(items)
	pics.append(["jp beca", Vector2(70, 56), _paint_beca])
	for o in [false, true]:
		pics.append(["jp umbrella %s" % o, Vector2(84, 84), _paint_umbrella.bind(o)])
	early_pics(pics)


func _tag_item(jawi: String) -> Dictionary:
	return {"text": jawi, "pic": "", "tint": TINT, "text_size": 44}


func _pick_wish() -> void:
	stall = order[grow % order.size()]
	wish_pic = stall
	wish_total = 3 if grow < 2 else 4
	_restock()


## The stall's goods in every basket (things kids just tagged are bought first), and their tags by the kids.
func _restock() -> void:
	for t in tags:
		if is_instance_valid(t):
			_vanish(t)
	tags.clear()
	goods.clear()
	var pick: Array = STALLS[stall].duplicate()
	pick.shuffle()
	for b in stall_count():
		var g: Array = pick[b % pick.size()]
		goods.append({"kind": g[0], "word": g[1], "jawi": g[2], "tag": false, "t": 0.0, "hop": 0.0, "in": 0.0})
	_deal_tags()


## A tag for every untagged thing that has none on the table, and one tag more (for something not here) while there
## is room.
func _deal_tags() -> void:
	tags = tags.filter(func(t): return is_instance_valid(t))
	var out := tags.map(func(t): return t.item["text"])
	for g in goods:
		if not g["tag"] and not g["jawi"] in out:
			_deal_tag(g["jawi"])
			out.append(g["jawi"])
	if tags.size() < stall_count() + 1:
		var here := goods.map(func(g): return g["jawi"])
		var spare: Array = STALLS[stall].filter(func(g): return not g[2] in here and not g[2] in out)
		if not spare.is_empty():
			_deal_tag(spare[randi() % spare.size()][2])


func _deal_tag(jawi: String) -> void:
	var taken := []
	for t in tags:
		taken.append(t.target_pos)
	for name in toys:
		taken.append(toys[name]["pos"])
	var at := free_spot(taken, TAG_R - 20.0, TAG_R + 20.0, 120.0)
	var t := new_piece(_tag_item(jawi), at)
	t.set_meta("home", at)
	tags.append(t)


func _vanish(c: Card) -> void:
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.tween_callback(c.queue_free)


func _on_grow() -> void:
	look = grow % LOOKS.size()
	if grow == 1:
		add_toy("beca", 0, 400.0)
	elif grow == 2:
		add_toy("umbrella", 1, 400.0)
	for t in tags:   # tags where a toy has just come move along
		if is_instance_valid(t):
			for name in toys:
				if t.target_pos.distance_to(toys[name]["pos"]) < 130.0:
					var others := tags.filter(func(o): return o != t).map(func(o): return o.target_pos)
					others.append(toys[name]["pos"])
					t.target_pos = free_spot(others, TAG_R - 20.0, TAG_R + 20.0, 120.0)
					t.target_rot = facing(t.target_pos)
					t.set_meta("home", t.target_pos)


# ---------------------------------------------------------------- play

func basket_under(p: Vector2) -> int:
	for b in goods.size():
		if p.distance_to(stall_pos(b)) <= STALL_R + 26.0:
			return b
	return -1


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for t in tags:
		if is_instance_valid(t) and t.state == "rest" and play == "play":
			out.append(t)
	return out


func _drop(c: Card, _b: int) -> void:
	var t := c as JawiCard
	if t == null or not is_instance_valid(t):
		return
	if was_tap(t):
		go_home(t)
		return
	var b := basket_under(t.target_pos)
	if b >= 0 and not goods[b]["tag"] and goods[b]["jawi"] == t.item["text"]:
		goods[b]["tag"] = true
		goods[b]["t"] = 0.0
		goods[b]["hop"] = 0.5
		tags.erase(t)
		_vanish(t)
		robot.look_at_pos = stall_pos(b)
		Sfx.play("sparkle", 1.05)
		dot()
		return
	if b >= 0:   # not this one: the thing shakes its head a little, and the tag goes back
		goods[b]["hop"] = 0.25
		Sfx.play("poke", 0.8)
		go_home(t)
		return
	t.state = "rest"
	t.target_pos = keep_on_table(t.target_pos, GOODS_R + STALL_R + 50.0, 448.0)
	t.target_rot = facing(t.target_pos)
	t.set_meta("home", t.target_pos)


func _play_tap(p: Vector2) -> bool:
	var b := basket_under(p)
	if b >= 0:
		goods[b]["hop"] = 0.5
		shown_word[b] = 1.6
		robot.look_at_pos = stall_pos(b)
		Sfx.play("boop", 1.2)
		return true
	if toys.has("beca") and p.distance_to(toys["beca"]["pos"]) <= 70.0:
		beca_t = 1.0
		Sfx.play("flag", 1.0)
		return true
	if toys.has("umbrella") and p.distance_to(toys["umbrella"]["pos"]) <= 80.0:
		umbrella_open = not umbrella_open
		umbrella_t = 0.0
		Sfx.play("pop", 0.9 if umbrella_open else 0.7)
		return true
	return false


func _play_update(delta: float) -> void:
	beca_t = maxf(0.0, beca_t - delta)
	umbrella_t = minf(1.0, umbrella_t + delta / 0.35)
	for b in shown_word.keys():
		shown_word[b] -= delta
		if shown_word[b] <= 0.0:
			shown_word.erase(b)
	var restock := false
	for b in goods.size():
		var g: Dictionary = goods[b]
		g["hop"] = maxf(0.0, g["hop"] - delta)
		g["in"] = minf(1.0, g["in"] + delta / 0.5)
		if g["tag"]:
			g["t"] += delta
			if g["t"] >= SOLD_AFTER:   # a shopper buys it: new goods come for this basket
				sold += 1
				goods[b] = _new_good(b)
				restock = true
	if restock:
		_deal_tags()


## New goods for basket `b`: a thing of this stall not in another basket.
func _new_good(b: int) -> Dictionary:
	var here := []
	for i in goods.size():
		if i != b:
			here.append(goods[i]["kind"])
	var pick: Array = STALLS[stall].filter(func(g): return not g[0] in here)
	var g: Array = pick[randi() % pick.size()]
	Sfx.play("pop", 1.15)
	return {"kind": g[0], "word": g[1], "jawi": g[2], "tag": false, "t": 0.0, "hop": 0.0, "in": 0.0}


func _play_progress() -> bool:
	return sold > 0 or goods.any(func(g): return g["tag"])


func next_move() -> Dictionary:
	for t in tags:
		if not is_instance_valid(t) or t.state != "rest":
			continue
		for b in goods.size():
			if not goods[b]["tag"] and goods[b]["jawi"] == t.item["text"]:
				return {"from": t.position, "to": stall_pos(b), "card": t}
	return {}


func wrong_move() -> Dictionary:
	for t in tags:
		if not is_instance_valid(t) or t.state != "rest":
			continue
		for b in goods.size():
			if not goods[b]["tag"] and goods[b]["jawi"] != t.item["text"]:
				return {"from": t.position, "to": stall_pos(b), "card": t}
	return {}


# ---------------------------------------------------------------- drawing

func _paint_scenery() -> void:
	var lk: Array = LOOKS[look % LOOKS.size()]
	_paint_floor(lk[0], lk[1], lk[2], lk[3])
	_paint_rim_stalls(lk[2], lk[3])
	_paint_floor_goods()
	for b in stall_count():
		_paint_stall(b, lk[2] if b % 2 == 0 else lk[3])
	paint_rim()


## The market floor: square tiles in two shades, and a mosaic round the robot.
func _paint_floor(a: Color, b: Color, awn: Color, awn2: Color) -> void:
	cv.draw_circle(CENTRE, TABLE_R, a)
	var n := int(ceil(TABLE_R / TILE))
	for i in range(-n, n):
		for j in range(-n, n):
			if (i + j) % 2 == 0:
				continue
			var c := Vector2((i + 0.5) * TILE, (j + 0.5) * TILE)
			if c.length() > 480.0:
				continue
			cv.draw_rect(Rect2(CENTRE + Vector2(i * TILE, j * TILE), Vector2(TILE, TILE)), b)
	for k in range(-n, n + 1):   # grout
		var x := k * TILE
		var half := sqrt(maxf(0.0, 470.0 * 470.0 - x * x))
		cv.draw_line(CENTRE + Vector2(x, -half), CENTRE + Vector2(x, half), Color(b.darkened(0.08), 0.6), 1.5)
		cv.draw_line(CENTRE + Vector2(-half, x), CENTRE + Vector2(half, x), Color(b.darkened(0.08), 0.6), 1.5)
	cv.draw_circle(CENTRE, 136.0, Color("eadbc0"))
	for j in 24:   # a ring of mosaic triangles in the awning colours
		var a0 := j * TAU / 24.0
		var col := awn if j % 2 == 0 else awn2
		cv.draw_colored_polygon(PackedVector2Array([CENTRE + Vector2.from_angle(a0) * 134.0,
			CENTRE + Vector2.from_angle(a0 + TAU / 24.0) * 134.0, CENTRE + Vector2.from_angle(a0 + TAU / 48.0) * 112.0]),
			Color(col, 0.55))
	cv.draw_arc(CENTRE, 136.0, 0, TAU, 96, TerengganuArt.GOLD, 3.0)
	cv.draw_arc(CENTRE, 110.0, 0, TAU, 96, Color(TerengganuArt.GOLD, 0.6), 2.0)


## The stalls round the rim: striped awnings with scalloped edges, and between them wooden displays heaped with fruit
## and vegetables.
func _paint_rim_stalls(awn: Color, awn2: Color) -> void:
	var n := 16
	for k in n:
		var a0 := k * TAU / n
		var a1 := a0 + TAU / n
		if k % 2 == 0:
			var col := awn if k % 4 == 0 else awn2
			var stripes := 6
			for j in stripes:
				var s0 := lerpf(a0, a1, j / float(stripes))
				var s1 := lerpf(a0, a1, (j + 1) / float(stripes))
				var c := col if j % 2 == 0 else TerengganuArt.CREAM
				cv.draw_arc(CENTRE, 498.0, s0, s1 + 0.002, 4, c, 64.0)
				cv.draw_circle(CENTRE + Vector2.from_angle((s0 + s1) / 2.0) * 466.0, 11.0, c)   # the scallop
			cv.draw_arc(CENTRE, 470.0, a0, a1, 12, Color(0, 0, 0, 0.05), 4.0)
		else:
			cv.draw_arc(CENTRE, 496.0, a0 + 0.01, a1 - 0.01, 12, Color(0, 0, 0, 0.07), 66.0)
			cv.draw_arc(CENTRE, 494.0, a0 + 0.015, a1 - 0.015, 12, TerengganuArt.WOOD, 60.0)
			cv.draw_arc(CENTRE, 494.0, a0 + 0.03, a1 - 0.03, 12, TerengganuArt.WOOD_LIGHT, 50.0)
			var heap: Array = HEAPS[(k / 2) % HEAPS.size()]
			var r: float = heap[1]
			for row in 3:
				var rr := 478.0 + row * r * 1.8
				var count := int((a1 - a0 - 0.08) * rr / (r * 1.9))
				for j in count:
					var a := a0 + 0.04 + (j + 0.5 + 0.5 * (row % 2)) * (a1 - a0 - 0.08) / (count + 0.5)
					var p := CENTRE + Vector2.from_angle(a) * rr
					cv.draw_circle(p, r, heap[0])
					cv.draw_circle(p + Vector2(-r * 0.3, -r * 0.3), r * 0.3, Color(1, 1, 1, 0.35))


## Sacks, crates and baskets on the floor between the stalls (more as the market grows).
func _paint_floor_goods() -> void:
	var n := stall_count()
	var count := mini(n, 2 + grow)
	for k in count:
		var a := -PI / 2.0 + (k + 1) * TAU / n
		if absf(angle_difference(a, -PI / 2.0)) < 0.5:
			continue   # (the wish cloud is there)
		var p := CENTRE + Vector2.from_angle(a) * 160.0
		var xf := Transform2D(facing(p), p)
		match k % 3:
			0:   # a rice sack, tied at the top
				Items._ellipse(cv, p + Vector2(4, 6), 22.0, 18.0, Color(0, 0, 0, 0.08))
				Items._ellipse(cv, p, 22.0, 19.0, Color("e8dcc0"), facing(p))
				cv.draw_line(xf * Vector2(-12, -4), xf * Vector2(12, -4), Color("c9b48f"), 2.0)
				cv.draw_circle(xf * Vector2(0, -18), 6.0, Color("d9c7a2"))
				cv.draw_line(xf * Vector2(-5, -14), xf * Vector2(5, -14), Color("a9795a"), 3.0)
			1:   # a crate of oranges
				cv.draw_colored_polygon(xf * PackedVector2Array([Vector2(-20, -16), Vector2(24, -12), Vector2(24, 22), Vector2(-20, 18)]),
					Color(0, 0, 0, 0.08))
				cv.draw_colored_polygon(xf * PackedVector2Array([Vector2(-22, -18), Vector2(22, -18), Vector2(22, 18), Vector2(-22, 18)]),
					TerengganuArt.WOOD)
				for c in [Vector2(-10, -7), Vector2(10, -7), Vector2(0, 0), Vector2(-10, 8), Vector2(10, 8)]:
					cv.draw_circle(xf * c, 7.5, Color("f2a649"))
				cv.draw_line(xf * Vector2(-22, -18), xf * Vector2(22, -18), TerengganuArt.WOOD_DARK, 3.0)
				cv.draw_line(xf * Vector2(-22, 18), xf * Vector2(22, 18), TerengganuArt.WOOD_DARK, 3.0)
			2:   # a basket of keropok lekor
				cv.draw_circle(p + Vector2(4, 6), 21.0, Color(0, 0, 0, 0.08))
				cv.draw_circle(p, 21.0, Color("c98f58"))
				cv.draw_circle(p, 16.0, Color("d9a866"))
				for j in 5:
					var lx := Transform2D(facing(p) + 0.3 + j * 0.15, p + Vector2.from_angle(j * 1.3) * 5.0)
					cv.draw_colored_polygon(lx * TerengganuArt.lens(11.0, 3.2, 8), Color("c6935a"))


## Stall `b`: a wooden table with a woven tray (nyiru) for its goods, and a little striped awning on the robot's side.
func _paint_stall(b: int, awn: Color) -> void:
	var p := stall_pos(b)
	var xf := Transform2D(facing(p), p)
	cv.draw_colored_polygon(xf * PackedVector2Array([Vector2(-68, -48), Vector2(78, -48), Vector2(78, 78), Vector2(-68, 78)]),
		Color(0, 0, 0, 0.07))
	cv.draw_colored_polygon(xf * PackedVector2Array([Vector2(-72, -54), Vector2(72, -54), Vector2(72, 72), Vector2(-72, 72)]),
		TerengganuArt.WOOD)
	for y in [-30.0, 0.0, 30.0, 60.0]:   # its boards
		cv.draw_line(xf * Vector2(-70, y), xf * Vector2(70, y), TerengganuArt.WOOD.darkened(0.14), 2.0)
	cv.draw_circle(p + Vector2(3, 5), STALL_R + 2.0, Color(0, 0, 0, 0.08))
	cv.draw_circle(p, STALL_R, Color("d9a866"))
	for ring in [STALL_R - 10.0, STALL_R - 24.0, STALL_R - 38.0]:
		cv.draw_arc(p, ring, 0, TAU, 48, Color("c4945c"), 3.0)
	for j in 16:
		var a := j * TAU / 16.0
		cv.draw_line(p + Vector2.from_angle(a) * 20.0, p + Vector2.from_angle(a) * (STALL_R - 4.0), Color("c99a64"), 1.5)
	cv.draw_arc(p, STALL_R, 0, TAU, 48, Color("b47a46"), 4.0)
	for j in 8:   # the awning, on the robot's side
		var x0 := -72.0 + j * 18.0
		var c := awn if j % 2 == 0 else TerengganuArt.CREAM
		cv.draw_colored_polygon(xf * PackedVector2Array([Vector2(x0, -90), Vector2(x0 + 18, -90), Vector2(x0 + 18, -66),
			Vector2(x0, -66)]), c)
		cv.draw_circle(xf * Vector2(x0 + 9, -66), 9.0, c)
	cv.draw_line(xf * Vector2(-72, -90), xf * Vector2(72, -90), awn.darkened(0.25), 3.0)
	for x in [-72.0, 72.0]:
		cv.draw_circle(xf * Vector2(x, -78), 5.0, TerengganuArt.WOOD_DARK)


func _draw_play() -> void:
	for b in goods.size():
		var g: Dictionary = goods[b]
		var p := stall_pos(b)
		var rot := facing(p)
		var hop: float = sin(g["hop"] / 0.5 * PI) * 12.0 if g["hop"] > 0.0 else 0.0
		var s: float = minf(1.0, g["in"] * 1.4) * (1.0 + 0.15 * sin(minf(g["in"], 1.0) * PI))
		Stamp.draw(cv, "jp good " + g["kind"], Vector2(56, 56), _stamp_paint.bind(_paint_good.bind(g["kind"])),
			p + Vector2(0, -6 - hop).rotated(rot), rot, Color.WHITE, Vector2.ONE * s)
		if g["tag"]:   # the tag hangs on the basket's edge, towards the kid
			var k: float = minf(1.0, g["t"] / 0.25)
			Stamp.draw(cv, "jp hung " + g["jawi"], Vector2(46, 22), _stamp_paint.bind(_paint_hung.bind(g["jawi"])),
				p + Vector2(0, STALL_R - 4.0).rotated(rot), rot, Color.WHITE, Vector2.ONE * k)
		if shown_word.has(b):
			var a := clampf(shown_word[b] / 0.3, 0.0, 1.0)
			Stamp.draw(cv, "jp word " + g["word"], Vector2(56, 20), _stamp_paint.bind(_paint_word.bind(g["word"])),
				p + Vector2(0, STALL_R + (34.0 if g["tag"] else 12.0)).rotated(rot), rot, Color(1, 1, 1, a))
	if toys.has("beca"):
		var t: Dictionary = toys["beca"]
		var rock := sin(beca_t * TAU * 2.0) * 0.08 * beca_t
		Stamp.draw(cv, "jp beca", Vector2(70, 56), _stamp_paint.bind(_paint_beca), t["pos"], t["rot"] + rock, Color.WHITE,
			Vector2.ONE * toy_scale("beca"))
	if toys.has("umbrella"):
		var t: Dictionary = toys["umbrella"]
		var k := smoothstep(0.0, 1.0, umbrella_t)
		var open_k := k if umbrella_open else 1.0 - k
		Stamp.draw(cv, "jp umbrella %s" % (open_k > 0.5), Vector2(84, 84),
			_stamp_paint.bind(_paint_umbrella.bind(open_k > 0.5)), t["pos"], t["rot"], Color.WHITE,
			Vector2.ONE * toy_scale("umbrella") * (0.75 + 0.25 * absf(open_k - 0.5) * 2.0))


func _paint_good(kind: String) -> void:
	JawiCard.draw_thing(cv, kind, Vector2.ZERO, 42.0)


func _paint_word(word: String) -> void:
	var w := ThemeDB.fallback_font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 18.0
	cv.draw_rect(Rect2(-w / 2.0, -16, w, 32), CREAM)
	cv.draw_rect(Rect2(-w / 2.0, -16, w, 32), Color("d8c4a8"), false, 2.0)
	StartPick._centred(cv, word, Vector2.ZERO, 22, INK)


func _paint_hung(jawi: String) -> void:
	cv.draw_rect(Rect2(-42, -18, 84, 36), CREAM)
	cv.draw_rect(Rect2(-42, -18, 84, 36), TINT, false, 3.0)
	JawiCard.fit_text(cv, jawi, Vector2(0, 0), 26, 74.0, JAWI_INK)


## A Terengganu trishaw (beca): the seat up front between two wheels, the rider's saddle and wheel behind.
func _paint_beca() -> void:
	Items._ellipse(cv, Vector2(0, 40), 60.0, 12.0, Color(0, 0, 0, 0.07))
	for x in [-40.0, 40.0]:
		cv.draw_circle(Vector2(x, 26), 15.0, Color("4a3b33"))
		cv.draw_circle(Vector2(x, 26), 9.0, Color("cfc6bb"))
	cv.draw_circle(Vector2(0, -34), 13.0, Color("4a3b33"))
	cv.draw_circle(Vector2(0, -34), 8.0, Color("cfc6bb"))
	cv.draw_line(Vector2(0, -34), Vector2(0, 8), Color("6b5a50"), 5.0)
	cv.draw_rect(Rect2(-46, -4, 92, 30), Color("df5454"))   # the seat box
	cv.draw_rect(Rect2(-46, -4, 92, 8), Color("f7d46b"))
	cv.draw_arc(Vector2(0, -4), 44.0, PI, TAU, 20, Color("2f8f7a"), 8.0)   # its hood
	cv.draw_circle(Vector2(0, -16), 6.0, Color("8d7a66"))   # the saddle


func _paint_umbrella(open: bool) -> void:
	if open:
		for k in 8:
			var a0 := k * TAU / 8.0
			var pts := PackedVector2Array([Vector2.ZERO])
			for j in 7:
				pts.append(Vector2.from_angle(a0 + j * TAU / 48.0) * 60.0)
			cv.draw_colored_polygon(pts, Color("2f8f7a") if k % 2 == 0 else Color("fffaf2"))
		cv.draw_arc(Vector2.ZERO, 60.0, 0, TAU, 48, Color("24715f"), 3.0)
		cv.draw_circle(Vector2.ZERO, 7.0, Color("6b5a50"))
	else:
		cv.draw_colored_polygon(PackedVector2Array([Vector2(0, -60), Vector2(14, 30), Vector2(-14, 30)]), Color("2f8f7a"))
		cv.draw_line(Vector2(0, 30), Vector2(0, 52), Color("6b5a50"), 5.0)


## The wish: the stall's picture (a thing from it) in a little basket.
func _wish_picture(pic: String) -> Callable:
	return func(ci: CanvasItem, c: Vector2, r: float):
		ci.draw_circle(c + Vector2(0, r * 0.35), r * 0.95, Color("c98f58"))
		ci.draw_circle(c + Vector2(0, r * 0.35), r * 0.75, Color("d9a866"))
		JawiCard.draw_thing(ci, STALL_PIC[pic], c - Vector2(0, r * 0.1), r * 0.85)
