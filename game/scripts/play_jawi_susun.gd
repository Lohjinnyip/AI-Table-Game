extends "res://scripts/jawi_play.gd"
## Jawi game 3, "Pantai Batu Buruk": building words, at the beach (the "Susun" mission of the "Misi Jawi Terengganu"
## page, "build the Jawi word, right box first", made a play space; see jawi_play.gd).
##   Play:   word boards stand in the sand round the robot, each with a picture and two empty boxes, read right to left.
##           Word parts lie by the kids. Drag a part onto a board: if it is one of that word's parts it drops into its
##           box (the right box is the word's start). Both boxes full: the parts join into the word, the picture hops,
##           and a moment later the board gets a new word. A part that isn't in the word slides back. A tap on a
##           picture shows its word in Rumi for a moment.
##   Wish:   the robot's thought cloud shows a group of things (sea things, animals, everyday things, a new one each
##           time); the boards take words from it, and each word built fills a dot (2, then 3).
##   Grows:  a new look for the beach each wish, and the first two times something to play with: a sandcastle (tap it:
##           its flag pops up) and a wau bulan, the moon kite (tap it: it swoops).
## Never stuck: every empty box's part is on the sand (and two parts more, from other words), and boards keep taking
## new words.

## Each group's words: [picture (Things or Items kind), Malay, Jawi (PRPM), its parts, right to left]. The parts join
## into the Jawi word (checked by tests/check_play_jawi.gd).
const WORDS := {
	"laut": [["turtle", "penyu", "ڤڽو", ["ڤ", "ڽو"]], ["crab", "ketam", "کتم", ["ک", "تم"]],
		["fish", "ikan", "ايکن", ["اي", "کن"]], ["octopus", "sotong", "سوتوڠ", ["سو", "توڠ"]],
		["snail", "siput", "سيڤوت", ["سي", "ڤوت"]]],
	"haiwan": [["cat", "kucing", "کوچيڠ", ["کو", "چيڠ"]], ["bunny", "arnab", "ارنب", ["ار", "نب"]],
		["bird", "burung", "بوروڠ", ["بو", "روڠ"]], ["frog", "katak", "کاتق", ["کا", "تق"]],
		["horse", "kuda", "کودا", ["کو", "دا"]], ["cow", "lembu", "لمبو", ["لم", "بو"]],
		["hen", "ayam", "ايم", ["ا", "يم"]], ["goat", "kambing", "کمبيڠ", ["کم", "بيڠ"]]],
	"benda": [["ball", "bola", "بولا", ["بو", "لا"]], ["book", "buku", "بوکو", ["بو", "کو"]],
		["hat", "topi", "توڤي", ["تو", "ڤي"]], ["cup", "cawan", "چاون", ["چا", "ون"]],
		["key", "kunci", "کونچي", ["کون", "چي"]], ["umbrella", "payung", "ڤايوڠ", ["ڤا", "يوڠ"]],
		["house", "rumah", "رومه", ["رو", "مه"]], ["star", "bintang", "بينتڠ", ["بين", "تڠ"]],
		["moon", "bulan", "بولن", ["بو", "لن"]]],
}
const GROUP_ORDER: Array[String] = ["laut", "haiwan", "benda"]
const GROUP_PIC := {"laut": "turtle", "haiwan": "cat", "benda": "ball"}
const BOARD_HALF := Vector2(108, 92)
const BOARD_AT := 252.0        # the boards' middles, from the table's middle
const PART_R := 420.0          # the parts' band
const SLOT := Vector2(84, 58)
const NEW_AFTER := 1.6         # seconds a built word shows before its board takes a new one
const TINT := Color("6fb7c4")
## The beach (the user, 31 Dec 2026, picked "sand with sea and waves along one side, coconut trees, painted fishing
## boats, shells; the word boards are signs stuck in the sand"; on a round table the sea goes all round, as an island).
## Its looks, one per wish: [sand, sea, the towel's stripes].
const LOOKS := [[Color("f3e3bd"), Color("8fcbd6"), Color("df5454")], [Color("f6dcc0"), Color("86c3d3"), Color("e8a93a")],
	[Color("efe5cf"), Color("7fbccb"), Color("4f7fc4")], [Color("f2e0c8"), Color("9db8dc"), Color("6fa866")],
	[Color("f5e6c2"), Color("8fcfc0"), Color("e58f6a")]]
const BOATS := [[0.9, Color("2f8f7a"), Color("f7d46b")], [2.95, Color("df5454"), Color("f2c45a")],
	[4.95, Color("4f7fc4"), Color("f6b48f")], [5.95, Color("6fa866"), Color("df5454")]]

var group := "laut"
var order: Array[String] = []
var boards: Array = []         # {word (Array, a WORDS entry), filled (Array[bool] per part), t (seconds since built, or -1),
                               #  hop, rumi (seconds its word shows)}
var parts: Array[JawiCard] = []
var built := 0
var castle_t := 0.0
var kite_t := 0.0


func _ready() -> void:
	piece_scale = 0.8
	super()


func _add_lines() -> void:
	TalkLines.add(game_id(), {
		"goal": [
			{"en": "Can we build the words?", "ms": "Boleh kita bina perkataan?", "zh": "我们能拼出这些词吗？"},
			{"en": "Which parts make this word?", "ms": "Bahagian mana jadi perkataan ini?", "zh": "哪些部分拼成这个词？"},
			{"en": "Let's build words by the sea!", "ms": "Jom bina perkataan di tepi laut!", "zh": "我们在海边拼词吧！"}],
		"lesson": [
			{"en": "Now I know. Parts join into words.", "ms": "Sekarang saya tahu. Bahagian bercantum jadi perkataan.",
				"zh": "现在我知道了，部分连起来就是词。"},
			{"en": "Right to left, the word is whole!", "ms": "Kanan ke kiri, perkataan pun lengkap!", "zh": "从右到左，词就完整了！"},
			{"en": "Now I can read these words!", "ms": "Sekarang saya boleh baca perkataan ini!", "zh": "现在我会读这些词了！"}]})


func board_count() -> int:
	return 2 if Players.count < 3 else 3


func board_pos(i: int) -> Vector2:
	var n := board_count()
	return CENTRE + Vector2.from_angle(-PI / 2.0 + (i + 0.5) * TAU / n) * BOARD_AT


func talk_keep_clear() -> Array:
	var out := super()
	for i in board_count():
		out.append([board_pos(i), 112.0])   # the board (BOARD_HALF), its picture and boxes
	return out


## Where box `k` of a board is, in the board's own frame: the first part's box on the right (Jawi reads right to left).
static func slot_at(k: int, n: int) -> Vector2:
	return Vector2(((n - 1) / 2.0 - k) * (SLOT.x + 10.0), 40)


func _setup() -> void:
	for p in parts:
		if is_instance_valid(p):
			p.queue_free()
	parts.clear()
	boards.clear()
	built = 0
	order.assign(GROUP_ORDER)
	order.shuffle()
	var items := []
	var pics := []
	var seen := {}
	for g in WORDS:
		for w in WORDS[g]:
			pics.append(["js pic " + w[0], Vector2(58, 58), _paint_pic.bind(w[0])])
			pics.append(["js word " + w[2], Vector2(96, 34), _paint_word.bind(w[2])])
			pics.append(["js rumi " + w[1], Vector2(56, 20), _paint_rumi.bind(w[1])])
			for part in w[3]:
				if not seen.has(part):
					seen[part] = true
					items.append(_part_item(part))
					pics.append(["js part " + part, SLOT / 2.0, _paint_part.bind(part)])
	premake_pieces(items)
	pics.append(["js board", BOARD_HALF + Vector2(8, 10), _paint_board])
	pics.append(["js castle", Vector2(64, 64), _paint_castle])
	pics.append(["js kite", Vector2(70, 64), _paint_kite])
	early_pics(pics)


func _part_item(part: String) -> Dictionary:
	return {"text": part, "pic": "", "tint": TINT, "text_size": 58}


func _pick_wish() -> void:
	group = order[grow % order.size()]
	wish_pic = group
	wish_total = 2 if grow < 2 else 3
	for p in parts:
		if is_instance_valid(p):
			_vanish(p)
	parts.clear()
	boards.clear()
	for i in board_count():
		boards.append(_new_board(i))
	_deal_parts()


## A new word for board `i`: one of this group's not on another board.
func _new_board(i: int) -> Dictionary:
	var here := []
	for j in boards.size():
		if j != i:
			here.append(boards[j]["word"][2])
	var pick: Array = WORDS[group].filter(func(w): return not w[2] in here)
	var w: Array = pick[randi() % pick.size()]
	var filled: Array[bool] = []
	for k in w[3].size():
		filled.append(false)
	return {"word": w, "filled": filled, "t": -1.0, "hop": 0.0, "rumi": 0.0, "in": 0.0}


## Every empty box's part on the sand (as many as are needed), and two more from other words of the group.
func _deal_parts() -> void:
	parts = parts.filter(func(p): return is_instance_valid(p))
	var need := {}
	for b in boards:
		if b["t"] >= 0.0:
			continue
		for k in b["word"][3].size():
			if not b["filled"][k]:
				need[b["word"][3][k]] = need.get(b["word"][3][k], 0) + 1
	var have := {}
	for p in parts:
		have[p.item["text"]] = have.get(p.item["text"], 0) + 1
	for part in need:
		for n in maxi(0, need[part] - have.get(part, 0)):
			_deal_part(part)
	var extra := parts.size() - _needed_count(need)
	if extra < 2:
		var others := []
		for w in WORDS[group]:
			for part in w[3]:
				if not need.has(part) and not part in others:
					others.append(part)
		others.shuffle()
		for part in others.slice(0, 2 - extra):
			_deal_part(part)


func _needed_count(need: Dictionary) -> int:
	var n := 0
	for part in need:
		n += need[part]
	return n


func _deal_part(part: String) -> void:
	var taken := []
	for p in parts:
		taken.append(p.target_pos)
	for name in toys:
		taken.append(toys[name]["pos"])
	var at := free_spot(taken, PART_R - 25.0, PART_R + 20.0, 112.0)
	var p := new_piece(_part_item(part), at)
	p.set_meta("home", at)
	parts.append(p)


func _vanish(c: Card) -> void:
	c.tweened = true
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.3)
	tw.tween_callback(c.queue_free)


func _on_grow() -> void:
	look = grow % LOOKS.size()
	if grow == 1:
		add_toy("castle", 0, 410.0)
	elif grow == 2:
		add_toy("kite", 1, 400.0)
	for p in parts:   # parts where a toy has just come move along
		if is_instance_valid(p):
			for name in toys:
				if p.target_pos.distance_to(toys[name]["pos"]) < 125.0:
					var others := parts.filter(func(o): return o != p).map(func(o): return o.target_pos)
					others.append(toys[name]["pos"])
					p.target_pos = free_spot(others, PART_R - 25.0, PART_R + 20.0, 112.0)
					p.target_rot = facing(p.target_pos)
					p.set_meta("home", p.target_pos)


# ---------------------------------------------------------------- play

func board_under(p: Vector2) -> int:
	for i in boards.size():
		var q: Vector2 = (p - board_pos(i)).rotated(-facing(board_pos(i)))
		if absf(q.x) <= BOARD_HALF.x + 16.0 and absf(q.y) <= BOARD_HALF.y + 16.0:
			return i
	return -1


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for p in parts:
		if is_instance_valid(p) and p.state == "rest" and play == "play":
			out.append(p)
	return out


func _drop(c: Card, _b: int) -> void:
	var p := c as JawiCard
	if p == null or not is_instance_valid(p):
		return
	if was_tap(p):
		go_home(p)
		return
	var i := board_under(p.target_pos)
	if i >= 0 and boards[i]["t"] < 0.0:
		var b: Dictionary = boards[i]
		for k in b["word"][3].size():   # (the first empty box it fits: the right one first)
			if not b["filled"][k] and b["word"][3][k] == p.item["text"]:
				b["filled"][k] = true
				parts.erase(p)
				_vanish(p)
				Sfx.play("pop", 1.1)
				robot.look_at_pos = board_pos(i)
				if not b["filled"].has(false):
					_built(i)
				else:
					goal_at = time
				return
		b["hop"] = 0.25   # not in this word: the board gives a little shake, and the part goes back
		Sfx.play("poke", 0.8)
		go_home(p)
		return
	p.state = "rest"
	p.target_pos = keep_on_table(p.target_pos, BOARD_AT + BOARD_HALF.y + 50.0, 448.0)
	p.target_rot = facing(p.target_pos)
	p.set_meta("home", p.target_pos)


func _built(i: int) -> void:
	var b: Dictionary = boards[i]
	b["t"] = 0.0
	b["hop"] = 0.5
	built += 1
	Sfx.play("sparkle", 1.0)
	dot()


func _play_tap(p: Vector2) -> bool:
	var i := board_under(p)
	if i >= 0:
		boards[i]["hop"] = 0.5
		boards[i]["rumi"] = 1.6
		robot.look_at_pos = board_pos(i)
		Sfx.play("boop", 1.2)
		return true
	if toys.has("castle") and p.distance_to(toys["castle"]["pos"]) <= 70.0:
		castle_t = 1.0
		Sfx.play("flag")
		return true
	if toys.has("kite") and p.distance_to(toys["kite"]["pos"]) <= 74.0:
		kite_t = 1.4
		Sfx.play("smooth", 1.2)
		return true
	return false


func _play_update(delta: float) -> void:
	castle_t = maxf(0.0, castle_t - delta)
	kite_t = maxf(0.0, kite_t - delta)
	var redeal := false
	for i in boards.size():
		var b: Dictionary = boards[i]
		b["hop"] = maxf(0.0, b["hop"] - delta)
		b["rumi"] = maxf(0.0, b["rumi"] - delta)
		b["in"] = minf(1.0, b["in"] + delta / 0.5)
		if b["t"] >= 0.0:
			b["t"] += delta
			if b["t"] >= NEW_AFTER and play == "play":
				boards[i] = _new_board(i)
				redeal = true
	if redeal:
		_deal_parts()


func _play_progress() -> bool:
	return built > 0 or boards.any(func(b): return b["filled"].has(true))


func next_move() -> Dictionary:
	for i in boards.size():
		var b: Dictionary = boards[i]
		if b["t"] >= 0.0:
			continue
		for k in b["word"][3].size():
			if b["filled"][k]:
				continue
			for p in parts:
				if is_instance_valid(p) and p.state == "rest" and p.item["text"] == b["word"][3][k]:
					return {"from": p.position, "to": board_pos(i) + slot_at(k, b["word"][3].size()).rotated(facing(board_pos(i))),
						"card": p}
	return {}


func wrong_move() -> Dictionary:
	for i in boards.size():
		var b: Dictionary = boards[i]
		if b["t"] >= 0.0:
			continue
		for p in parts:
			if is_instance_valid(p) and p.state == "rest" and not p.item["text"] in b["word"][3]:
				return {"from": p.position, "to": board_pos(i), "card": p}
	return {}


# ---------------------------------------------------------------- drawing

func _paint_scenery() -> void:
	var lk: Array = LOOKS[look % LOOKS.size()]
	var sand: Color = lk[0]
	var sea: Color = lk[1]
	cv.draw_circle(CENTRE, TABLE_R, sand)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for j in 420:   # grains of sand
		var p := CENTRE + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * 440.0
		cv.draw_circle(p, rng.randf_range(1.2, 2.4), sand.darkened(0.09) if j % 3 else sand.lightened(0.25))
	_paint_sea(sand, sea)
	_paint_towel(lk[2])
	var kinds := ["shell", "starfish", "crab", "shell", "starfish", "shell"]
	var n := board_count()
	for j in mini(2 * n, 3 + grow):   # shells, starfish and a crab in the gaps between the boards
		var a := -PI / 2.0 + (j / 2) * TAU / n + (0.0 if j % 2 == 0 else 0.12)
		if j % 2 == 0 and absf(angle_difference(a, -PI / 2.0)) < 0.45:
			continue   # (the wish cloud is there)
		var p := CENTRE + Vector2.from_angle(a) * (165.0 if j % 2 == 0 else 378.0)
		cv.draw_set_transform(p, facing(p) + 0.4 * sin(j * 2.0), Vector2.ONE)
		Things.draw(cv, Things.plain(kinds[j % kinds.size()]), Vector2.ZERO, 13.0 if kinds[j % kinds.size()] != "crab" else 16.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for a in [0.35, 2.25, 3.65, 5.35]:   # coconut palms along the shore
		var near_toy := false
		for name in toys:
			near_toy = near_toy or absf(angle_difference(a, (toys[name]["pos"] - CENTRE).angle())) < 0.35
		if not near_toy:
			TerengganuArt.palm(cv, CENTRE + Vector2.from_angle(a) * 470.0, a, 0.8)
	paint_rim()


## The shore round the island: wet sand, foam, the sea from shallow to deep, the rocks of Batu Buruk and painted
## fishing boats.
func _paint_sea(sand: Color, sea: Color) -> void:
	var n := 120
	var shore := func(a: float) -> float:
		return 458.0 + 8.0 * sin(a * 7.0) + 5.0 * sin(a * 3.0 + 1.0)
	var edge := TABLE_R + 2.0
	for j in n:
		var a0 := j * TAU / n
		var a1 := (j + 1) * TAU / n + 0.002
		var s0: float = shore.call(a0)
		var s1: float = shore.call(a1)
		var quad := func(r0a: float, r0b: float, r1a: float, r1b: float, col: Color):
			cv.draw_colored_polygon(PackedVector2Array([CENTRE + Vector2.from_angle(a0) * r0a, CENTRE + Vector2.from_angle(a1) * r0b,
				CENTRE + Vector2.from_angle(a1) * r1b, CENTRE + Vector2.from_angle(a0) * r1a]), col)
		quad.call(s0 - 22.0, s1 - 22.0, s0, s1, sand.darkened(0.07))
		quad.call(s0, s1, edge, edge, sea)
		quad.call(s0, s1, s0 + 16.0, s1 + 16.0, sea.lightened(0.22))
		quad.call(maxf(s0 + 44.0, 500.0), maxf(s1 + 44.0, 500.0), edge, edge, sea.darkened(0.08))
	var foam := PackedVector2Array()
	for j in n + 1:
		var a := j * TAU / n
		foam.append(CENTRE + Vector2.from_angle(a) * (float(shore.call(a)) + 2.0))
	cv.draw_polyline(foam, Color(1, 1, 1, 0.85), 4.0, true)
	for j in 40:   # a second, fainter line of foam, broken
		var a := j * TAU / 40.0
		cv.draw_arc(CENTRE, float(shore.call(a)) + 22.0, a, a + TAU / 110.0, 4, Color(1, 1, 1, 0.45), 2.5)
	for j in 18:   # little waves further out
		var a := j * TAU / 18.0 + 0.1
		var c := CENTRE + Vector2.from_angle(a) * 508.0
		cv.draw_arc(c, 8.0, a + PI / 2.0 + PI * 1.15, a + PI / 2.0 + PI * 1.85, 8, Color(1, 1, 1, 0.6), 2.5)
	for k in [1.9, 4.05, 5.65]:
		TerengganuArt.rocks(cv, CENTRE + Vector2.from_angle(k) * (float(shore.call(k)) - 2.0), 0.85, int(k * 3.0))
	for b in BOATS.slice(0, 2 + mini(grow, 2)):
		var a: float = b[0]
		TerengganuArt.boat(cv, CENTRE + Vector2.from_angle(a) * 500.0, a + PI / 2.0, 0.74, b[1], b[2])


## A round striped beach towel under the robot, with a fringe.
func _paint_towel(stripe: Color) -> void:
	var r := 128.0
	cv.draw_circle(CENTRE + Vector2(4, 7), r, Color(0, 0, 0, 0.07))
	cv.draw_circle(CENTRE, r, TerengganuArt.CREAM)
	var y := -r
	var k := 0
	while y < r:
		if k % 2 == 0:
			TerengganuArt.disc_band(cv, CENTRE, r, y, y + 24.0, Color(stripe, 0.75))
		y += 24.0
		k += 1
	for j in 48:
		var a := j * TAU / 48.0
		cv.draw_line(CENTRE + Vector2.from_angle(a) * r, CENTRE + Vector2.from_angle(a) * (r + 7.0), Color(stripe, 0.6), 2.0)


func _draw_play() -> void:
	for i in boards.size():
		var b: Dictionary = boards[i]
		var at := board_pos(i)
		var rot := facing(at)
		var shake: float = sin(b["hop"] * 40.0) * 0.04 * b["hop"] if b["hop"] > 0.0 and b["t"] < 0.0 else 0.0
		Stamp.draw(cv, "js board", BOARD_HALF + Vector2(8, 10), _stamp_paint.bind(_paint_board), at, rot + shake)
		var w: Array = b["word"]
		var hop: float = sin(b["hop"] / 0.5 * PI) * 12.0 if b["hop"] > 0.0 and b["t"] >= 0.0 else 0.0
		var s: float = minf(1.0, b["in"] * 1.4)
		Stamp.draw(cv, "js pic " + w[0], Vector2(58, 58), _stamp_paint.bind(_paint_pic.bind(w[0])),
			at + Vector2(0, -40 - hop).rotated(rot), rot, Color.WHITE, Vector2.ONE * s)
		if b["t"] >= 0.0:   # built: the parts joined into the word
			var k: float = minf(1.0, b["t"] / 0.3)
			Stamp.draw(cv, "js word " + w[2], Vector2(96, 34), _stamp_paint.bind(_paint_word.bind(w[2])),
				at + Vector2(0, 34).rotated(rot), rot, Color.WHITE, Vector2.ONE * (0.8 + 0.2 * k))
		else:
			for k in w[3].size():
				var sp := at + slot_at(k, w[3].size()).rotated(rot)
				if b["filled"][k]:
					Stamp.draw(cv, "js part " + w[3][k], SLOT / 2.0, _stamp_paint.bind(_paint_part.bind(w[3][k])), sp, rot)
				else:
					cv.draw_set_transform(sp, rot, Vector2.ONE)
					cv.draw_rect(Rect2(-SLOT / 2.0, SLOT), Color(1, 1, 1, 0.45))
					_dashed_box(SLOT / 2.0, Color("8fa9b0"))
					cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if b["rumi"] > 0.0:
			var a := clampf(b["rumi"] / 0.3, 0.0, 1.0)
			Stamp.draw(cv, "js rumi " + w[1], Vector2(56, 20), _stamp_paint.bind(_paint_rumi.bind(w[1])),
				at + Vector2(0, BOARD_HALF.y + 20.0).rotated(rot), rot, Color(1, 1, 1, a))
	if toys.has("castle"):
		var t: Dictionary = toys["castle"]
		var bob := sin(castle_t * PI) * 6.0
		Stamp.draw(cv, "js castle", Vector2(64, 64), _stamp_paint.bind(_paint_castle), t["pos"] + Vector2(0, -bob).rotated(t["rot"]),
			t["rot"], Color.WHITE, Vector2.ONE * toy_scale("castle"))
		if castle_t > 0.0:   # its flag pops up
			var k := sin(minf(castle_t, 1.0) * PI)
			var top: Vector2 = t["pos"] + Vector2(0, -60 - 18 * k).rotated(t["rot"])
			cv.draw_line(top, top + Vector2(0, 24).rotated(t["rot"]), Color("6b5a50"), 3.0)
			cv.draw_colored_polygon(PackedVector2Array([top, top + Vector2(22, 6).rotated(t["rot"]),
				top + Vector2(0, 12).rotated(t["rot"])]), Color("df5454"))
	if toys.has("kite"):
		var t: Dictionary = toys["kite"]
		var k := kite_t / 1.4
		var swoop := Vector2(sin(k * TAU) * 30.0, -sin(k * PI) * 24.0)
		Stamp.draw(cv, "js kite", Vector2(70, 64), _stamp_paint.bind(_paint_kite), t["pos"] + swoop.rotated(t["rot"]),
			t["rot"] + sin(k * TAU) * 0.25, Color.WHITE, Vector2.ONE * toy_scale("kite"))


func _dashed_box(h: Vector2, col: Color) -> void:
	var corners := [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)]
	for e in 4:
		var a: Vector2 = corners[e]
		var b: Vector2 = corners[(e + 1) % 4]
		var n := 6
		for j in n:
			cv.draw_line(a.lerp(b, j / float(n)), a.lerp(b, (j + 0.55) / n), col, 3.0)


## A word board: a driftwood sign stuck in the sand, its frame tied at the corners with rope.
func _paint_board() -> void:
	var h := BOARD_HALF
	cv.draw_rect(Rect2(-h + Vector2(5, 9), h * 2.0), Color(0, 0, 0, 0.09))
	cv.draw_rect(Rect2(-h, h * 2.0), TerengganuArt.WOOD)
	for y in [-h.y + 4.0, h.y - 6.0]:   # grain on the frame
		cv.draw_line(Vector2(-h.x + 12, y), Vector2(h.x - 30, y), TerengganuArt.WOOD.darkened(0.15), 1.5)
	cv.draw_rect(Rect2(-h + Vector2(10, 10), h * 2.0 - Vector2(20, 20)), Color("fffaf2"))
	cv.draw_line(Vector2(-h.x + 22, -h.y + 20), Vector2(h.x - 22, -h.y + 20), Color(TINT, 0.4), 3.0)
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:   # rope ties
		var at: Vector2 = c * (h - Vector2(5, 5))
		cv.draw_circle(at, 6.0, Color("d9c7a2"))
		cv.draw_line(at - Vector2(5, 5), at + Vector2(5, 5), Color("b49b72"), 2.0)
		cv.draw_line(at - Vector2(5, -5), at + Vector2(5, -5), Color("b49b72"), 2.0)


func _paint_pic(kind: String) -> void:
	JawiCard.draw_thing(cv, kind, Vector2.ZERO, 46.0)


func _paint_part(part: String) -> void:
	cv.draw_rect(Rect2(-SLOT / 2.0, SLOT), Color("e6f3f5"))
	cv.draw_rect(Rect2(-SLOT / 2.0, SLOT), TINT, false, 3.0)
	JawiCard.fit_text(cv, part, Vector2.ZERO, 40, SLOT.x - 10.0, JAWI_INK)


func _paint_word(jawi: String) -> void:
	cv.draw_rect(Rect2(-90, -30, 180, 60), Color("dff1e5"))
	cv.draw_rect(Rect2(-90, -30, 180, 60), Color("6fa866"), false, 3.0)
	JawiCard.fit_text(cv, jawi, Vector2.ZERO, 46, 170.0, JAWI_INK)


func _paint_rumi(word: String) -> void:
	var w := ThemeDB.fallback_font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 18.0
	cv.draw_rect(Rect2(-w / 2.0, -16, w, 32), CREAM)
	cv.draw_rect(Rect2(-w / 2.0, -16, w, 32), Color("d8c4a8"), false, 2.0)
	StartPick._centred(cv, word, Vector2.ZERO, 22, INK)


func _paint_castle() -> void:
	var sand := Color("e8c98f")
	var dark := Color("d2ae6f")
	Items._ellipse(cv, Vector2(0, 46), 58.0, 12.0, Color(0, 0, 0, 0.07))
	cv.draw_rect(Rect2(-50, 0, 100, 44), sand)
	for x in [-50.0, 22.0]:
		cv.draw_rect(Rect2(x, -26, 28, 70), dark)
		for j in 3:
			cv.draw_rect(Rect2(x + j * 10, -34, 7, 9), dark)
	cv.draw_rect(Rect2(-14, -44, 28, 88), sand)
	for j in 3:
		cv.draw_rect(Rect2(-14 + j * 10, -52, 7, 9), sand)
	cv.draw_circle(Vector2(0, 24), 10.0, Color("b58d55"))   # the door
	cv.draw_rect(Rect2(-10, 24, 20, 20), Color("b58d55"))
	Things.draw(cv, Things.plain("shell"), Vector2(-34, 30), 8.0)


## A wau bulan (the moon kite of the east coast): a crescent tail, wide wings and a round head, in bright paper.
func _paint_kite() -> void:
	TerengganuArt.wau(cv, Vector2(0, 2), 0.0, 0.84, Color("df5454"), Color("2f8f7a"))


## The wish: a thing from the group, on a little board with two boxes.
func _wish_picture(pic: String) -> Callable:
	return func(ci: CanvasItem, c: Vector2, r: float):
		JawiCard.draw_thing(ci, GROUP_PIC[pic], c - Vector2(0, r * 0.25), r * 0.8)
		for k in 2:
			var q := c + Vector2((0.5 - k) * r * 0.9, r * 0.72)
			ci.draw_rect(Rect2(q - Vector2(r * 0.38, r * 0.26), Vector2(r * 0.76, r * 0.52)), Color("e6f3f5"))
			ci.draw_rect(Rect2(q - Vector2(r * 0.38, r * 0.26), Vector2(r * 0.76, r * 0.52)), TINT, false, 2.0)
