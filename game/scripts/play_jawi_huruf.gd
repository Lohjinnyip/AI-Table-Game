extends "res://scripts/jawi_play.gd"
## Jawi game 1, "Huruf Jawi": letters, inside a Terengganu wooden house (the "Huruf" mission of the "Misi Jawi Terengganu" page, "find the
## same letter", made a play space; see jawi_play.gd).
##   Play:   letter tiles lie round the table, always in pairs. Drag a tile onto the same letter: the two pair up with a
##           sparkle and fly to the robot, and a new pair comes. On a different letter both just wiggle. A quick tap on
##           a tile makes it hop and shows its name in a little bubble (ba, ta, wau...).
##   Wish:   the robot's thought cloud shows a letter; each pair of it made fills a dot (2, then 3).
##   Grows:  each wish, new letters join (6 to start, as on the page: ba, ta, wau, sin, kaf, pa; then 3 more each time),
##           a new look for the house (its mat and wood), more things on its floor, and the first two times something to play with: a letter box (tap it: a new
##           pair pops out) and a chalkboard (drop a tile on it: the robot writes it big in chalk, with its name).
## Never stuck: a pair of the wished letter is always on the table (a new one comes with every pair made), and every
## tile has its partner.

## [letter, its name]. The first 6 are the page's; the rest join 3 at a time as the school grows.
const LETTERS := [["ب", "ba"], ["ت", "ta"], ["و", "wau"], ["س", "sin"], ["ک", "kaf"], ["ڤ", "pa"],
	["ج", "jim"], ["د", "dal"], ["ر", "ra"],
	["م", "mim"], ["ن", "nun"], ["ل", "lam"],
	["چ", "ca"], ["ڠ", "nga"], ["ي", "ya"],
	["ڽ", "nya"], ["ه", "ha"], ["ف", "fa"]]
const START_LETTERS := 6
const MORE_LETTERS := 3
const GAP := 140.0             # tiles are dealt at least this far apart (a tile is 120 across, and turned)
const MATCH_R := 84.0          # a tile let go this near another one is put on it
const PAIR_SECONDS := 0.45     # a pair glides together this long, then flies to the robot
const NAME_SECONDS := 1.6
const TINT := Color("2f8f7a")
## The house (the user, 31 Dec 2026, picked "inside a wooden Terengganu house: plank floor, a songket mat in the middle
## where the letter tiles lie, carved window panels round the edge"). Its looks, one per wish: [the mat's dyed colour
## (its songket border and patterns), the gold woven in, the floor's wood, the walls' wood].
const LOOKS := [[Color("8e3b46"), Color("e8b84a"), Color("d9b07c"), Color("8f5d3a")],
	[Color("2f6f60"), Color("e8c05a"), Color("d6aa74"), Color("7d5a3c")],
	[Color("3f5f8f"), Color("e9c46a"), Color("dcb583"), Color("8a603f")],
	[Color("7a4a8a"), Color("efc75e"), Color("d2a670"), Color("7f5636")],
	[Color("b5523b"), Color("f0cf6a"), Color("dbb27e"), Color("8c5b38")]]
const MAT_R := 418.0            # the woven mat (tikar mengkuang) the tiles lie on
const WALL_R := 500.0           # the middle of the carved wall band (472 to 528)
const PLANK := 46.0
const STRAW := Color("ecd9ab")
## What stands on the floor round the mat, in turn: more of them as the house grows.
const FLOOR_THINGS: Array[String] = ["cushion", "lamp", "plant", "tray", "cushion", "jar", "books", "plant"]
const BOX_R := 54.0
const BOARD_HALF := Vector2(92, 62)

var tiles: Array[JawiCard] = []
var pairing: Array = []        # [tile a, tile b, seconds] gliding together
var names: Array = []          # [tile, seconds left]: a tile's name bubble
var wish_letter := ""
var last_wish := ""
var made := 0                  # pairs made this visit
var board_letter := ""         # what the chalkboard shows ("" before anything was put on it)
var board_t := 0.0
var box_t := 0.0               # the box's lid bounce
var _over: Node2D              # the name bubbles, over the tiles


func _ready() -> void:
	piece_scale = 0.9
	_over = Node2D.new()
	_over.z_index = 20
	_over.draw.connect(_draw_names)
	super()
	add_child(_over)


func _add_lines() -> void:
	TalkLines.add(game_id(), {
		"goal": [
			{"en": "Which letters are the same?", "ms": "Huruf mana yang sama?", "zh": "哪些字母是一样的？"},
			{"en": "Can you find two the same?", "ms": "Boleh kamu cari dua yang sama?", "zh": "你能找到两个一样的吗？"},
			{"en": "Let's match the letters!", "ms": "Jom padankan huruf!", "zh": "我们来配对字母吧！"}],
		"lesson": [
			{"en": "Now I know this letter!", "ms": "Sekarang saya kenal huruf ini!", "zh": "现在我认识这个字母了！"},
			{"en": "Same shape, same letter.", "ms": "Bentuk sama, huruf sama.", "zh": "形状一样，字母就一样。"},
			{"en": "Now I know. You showed me.", "ms": "Sekarang saya tahu. Kamu tunjukkan.", "zh": "现在我知道了，是你教我的。"}]})


func pool() -> Array:
	return LETTERS.slice(0, mini(LETTERS.size(), START_LETTERS + MORE_LETTERS * grow))


func name_of(letter: String) -> String:
	for l in LETTERS:
		if l[0] == letter:
			return l[1]
	return ""


func tile_count() -> int:
	return 8 if Players.count < 3 else 10


func _setup() -> void:
	for t in tiles:
		if is_instance_valid(t):
			t.queue_free()
	tiles.clear()
	pairing.clear()
	names.clear()
	made = 0
	board_letter = ""
	last_wish = ""
	_premake()


## Every letter of the pool as a tile, and its name bubble, made now (opening or growing: a hitch is allowed then).
func _premake() -> void:
	var items := []
	var pics := []
	for l in pool():
		items.append(_item(l[0]))
		pics.append([_name_key(l[1]), Vector2(44, 24), _paint_name.bind(l[1])])
	premake_pieces(items)
	pics.append(["jh box %d" % look, Vector2(60, 56), _paint_box])
	pics.append(["jh board", BOARD_HALF + Vector2(8, 8), _paint_board])
	early_pics(pics)


func _item(letter: String) -> Dictionary:
	return {"text": letter, "pic": "", "tint": TINT, "text_size": 70}


func _pick_wish() -> void:
	var choice: Array = pool().map(func(l): return l[0]).filter(func(x): return x != last_wish)
	wish_letter = choice[randi() % choice.size()]
	last_wish = wish_letter
	wish_pic = wish_letter
	wish_total = 2 if grow < 2 else 3
	_fill()


func _on_grow() -> void:
	look = grow % LOOKS.size()
	if grow == 1:
		add_toy("box", 0)
	elif grow == 2:
		add_toy("board", 1, 360.0)
	_make_room()
	_premake()


## Tiles where a toy has just come glide to a free spot.
func _make_room() -> void:
	for t in tiles:
		if not is_instance_valid(t) or t.state != "rest":
			continue
		var near := false
		for name in toys:
			var reach := 170.0 if name == "board" else 120.0
			near = near or t.target_pos.distance_to(toys[name]["pos"]) < reach
		if near:
			var others := _taken().filter(func(q): return q != t.target_pos)
			t.target_pos = free_spot(others, 225.0, 425.0, GAP)
			t.target_rot = facing(t.target_pos)
			t.set_meta("home", t.target_pos)


## Tops the table up with pairs: a pair of the wished letter first if there isn't one, then letters not out yet.
func _fill() -> void:
	tiles = tiles.filter(func(t): return is_instance_valid(t))
	while _count(wish_letter) < 2 and tiles.size() + 2 <= tile_count() + 2:
		_deal_pair(wish_letter)
	while tiles.size() + 2 <= tile_count():
		var out := tiles.map(func(t): return t.item["text"])
		var fresh: Array = pool().map(func(l): return l[0]).filter(func(x): return not x in out)
		if fresh.is_empty():
			fresh = pool().map(func(l): return l[0])
		_deal_pair(fresh[randi() % fresh.size()])


func _count(letter: String) -> int:
	var n := 0
	for t in tiles:
		if is_instance_valid(t) and t.item["text"] == letter and t.state != "pair":
			n += 1
	return n


func _deal_pair(letter: String, near := Vector2.INF) -> void:
	for k in 2:
		var at := free_spot(_taken(), 225.0, 425.0, GAP) if near == Vector2.INF else _spot_near(near)
		var t := new_piece(_item(letter), at)
		t.set_meta("home", at)
		tiles.append(t)


func _taken() -> Array:
	var out := []
	for t in tiles:
		if is_instance_valid(t):
			out.append(t.target_pos)
	for name in toys:   # (a toy takes the room of a tile or two: the board is wide)
		var t: Dictionary = toys[name]
		for x in ([-60.0, 0.0, 60.0] if name == "board" else [0.0]):
			out.append(t["pos"] + Vector2(x, 0).rotated(t["rot"]))
	return out


func _spot_near(p: Vector2) -> Vector2:
	var taken := _taken()
	for attempt in 40:
		var q := keep_on_table(p + Vector2.from_angle(randf() * TAU) * randf_range(110.0, 190.0), 230.0, 430.0)
		if taken.all(func(o): return q.distance_to(o) > GAP):
			return q
	return free_spot(taken, 225.0, 425.0, GAP)


# ---------------------------------------------------------------- play

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for t in tiles:
		if is_instance_valid(t) and t.state == "rest" and play == "play":
			out.append(t)
	return out


func _drop(c: Card, _b: int) -> void:
	var t := c as JawiCard
	if t == null or not is_instance_valid(t):
		return
	t.state = "rest"
	var from: Vector2 = t.get_meta("from", t.position)
	if t.target_pos.distance_to(from) < 24.0:   # a quick tap: its name
		t.target_pos = from
		_show_name(t)
		return
	if toys.has("board") and _on_board(t.target_pos):
		board_letter = t.item["text"]
		board_t = 0.0
		robot.look_at_pos = toys["board"]["pos"]
		robot.set_mood("happy", 0.6)
		Sfx.play("pop", 1.2)
		t.target_pos = from
		t.target_rot = facing(from)
		return
	var other := _tile_near(t)
	if other != null and other.item["text"] == t.item["text"]:
		_pair(t, other)
		return
	if other != null:   # a different letter: both wiggle, and this one moves a little off it
		other.poke()
		t.poke()
		Sfx.play("poke", 0.8)
		var away := (t.target_pos - other.target_pos).normalized()
		if away == Vector2.ZERO:
			away = Vector2.RIGHT
		t.target_pos = other.target_pos + away * (MATCH_R + 24.0)
	t.target_pos = keep_on_table(t.target_pos, 220.0, 440.0)
	t.target_rot = facing(t.target_pos)
	t.set_meta("home", t.target_pos)


func _tile_near(t: JawiCard) -> JawiCard:
	var best: JawiCard = null
	var best_d := MATCH_R
	for o in tiles:
		if o == t or not is_instance_valid(o) or o.state != "rest":
			continue
		var d := o.target_pos.distance_to(t.target_pos)
		if d < best_d:
			best_d = d
			best = o
	return best


## Two of the same letter: they glide together, then fly to the robot; a new pair comes.
func _pair(a: JawiCard, b: JawiCard) -> void:
	for t in [a, b]:
		t.state = "pair"
		t.glow = 1.2
	var mid := (a.target_pos + b.target_pos) / 2.0
	a.target_pos = mid + Vector2(-34, 0).rotated(facing(mid))
	b.target_pos = mid + Vector2(34, 0).rotated(facing(mid))
	pairing.append([a, b, 0.0])
	robot.look_at_pos = mid
	Sfx.play("sparkle", 1.1)
	made += 1
	if a.item["text"] == wish_letter:
		dot()
	else:
		goal_at = time


func _show_name(t: JawiCard) -> void:
	names = names.filter(func(n): return n[0] != t)
	names.append([t, NAME_SECONDS])
	robot.look_at_pos = t.position


func _play_tap(p: Vector2) -> bool:
	if toys.has("box") and p.distance_to(toys["box"]["pos"]) <= BOX_R + 10.0:
		box_t = 0.6
		if tiles.size() + 2 <= tile_count() + 4 and play == "play":
			var fresh: Array = pool().map(func(l): return l[0])
			_deal_pair(fresh[randi() % fresh.size()], toys["box"]["pos"])
			Sfx.play("pop", 1.1)
		else:
			Sfx.play("poke", 0.9)
		return true
	if toys.has("board") and _on_board(p):
		board_t = 0.0
		Sfx.play("poke", 1.1)
		return true
	return false


func _on_board(p: Vector2) -> bool:
	var b: Dictionary = toys["board"]
	var q: Vector2 = (p - b["pos"]).rotated(-b["rot"])
	return absf(q.x) <= BOARD_HALF.x and absf(q.y) <= BOARD_HALF.y


func _play_update(delta: float) -> void:
	box_t = maxf(0.0, box_t - delta)
	board_t += delta
	for n in names:
		n[1] -= delta
	names = names.filter(func(n): return n[1] > 0.0 and is_instance_valid(n[0]))
	var still := []
	for pr in pairing:
		pr[2] += delta
		if pr[2] < PAIR_SECONDS:
			still.append(pr)
			continue
		for t in [pr[0], pr[1]]:
			if is_instance_valid(t):
				tiles.erase(t)
				t.tweened = true
				var tw := create_tween().set_parallel()
				tw.tween_property(t, "position", CENTRE, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.tween_property(t, "scale", Vector2.ONE * 0.1, 0.4)
				tw.chain().tween_callback(t.queue_free)
		robot.set_mood("happy", 0.5)
		if play == "play":
			_fill.call_deferred()
	pairing = still
	if play == "play" and _count(wish_letter) < 2 and pairing.is_empty():
		_fill()
	_over.queue_redraw()


func _play_progress() -> bool:
	return made > 0


## The next step toward the wish: drag one of the wished letter onto its partner (the hint hand, and the checks).
func next_move() -> Dictionary:
	var same: Array[JawiCard] = []
	for t in tiles:
		if is_instance_valid(t) and t.state == "rest" and t.item["text"] == wish_letter:
			same.append(t)
	if same.size() < 2:
		return {}
	return {"from": same[0].position, "to": same[1].position, "card": same[0]}


func wrong_move() -> Dictionary:
	for a in tiles:
		for b in tiles:
			if is_instance_valid(a) and is_instance_valid(b) and a.state == "rest" and b.state == "rest" \
					and a.item["text"] != b.item["text"]:
				return {"from": a.position, "to": b.position, "card": a}
	return {}


# ---------------------------------------------------------------- drawing

func _paint_scenery() -> void:
	var lk: Array = LOOKS[look % LOOKS.size()]
	_paint_floor(lk[2])
	_paint_mat(lk[0], lk[1])
	_paint_floor_things(lk[0], lk[1])
	_paint_wall(lk[3], lk[1])
	paint_rim()


## The plank floor: long boards side by side, their seams, staggered board ends with two nails each.
func _paint_floor(wood: Color) -> void:
	cv.draw_circle(CENTRE, TABLE_R, wood)
	var i := 0
	var y := -TABLE_R
	while y < TABLE_R:
		TerengganuArt.disc_band(cv, CENTRE, TABLE_R, y, y + PLANK, wood.darkened(0.045 * ((i * 5) % 3)))
		var half := sqrt(maxf(0.0, TABLE_R * TABLE_R - y * y))
		cv.draw_line(CENTRE + Vector2(-half, y), CENTRE + Vector2(half, y), wood.darkened(0.2), 2.0)
		var x := -TABLE_R + fmod(i * 173.0, 260.0)
		var room := sqrt(maxf(0.0, TABLE_R * TABLE_R - pow(y + PLANK / 2.0, 2.0)))
		while x < TABLE_R:
			if absf(x) < room - 20.0:
				cv.draw_line(CENTRE + Vector2(x, y + 1), CENTRE + Vector2(x, y + PLANK - 1), wood.darkened(0.16), 2.0)
				for ny in [y + 9.0, y + PLANK - 9.0]:
					cv.draw_circle(CENTRE + Vector2(x - 7, ny), 2.0, wood.darkened(0.28))
					cv.draw_circle(CENTRE + Vector2(x + 7, ny), 2.0, wood.darkened(0.28))
			x += 260.0
		y += PLANK
		i += 1


## The woven mat: straw strips crossing, a dyed pattern of diamonds, a star under the robot and a songket border.
func _paint_mat(dye: Color, gold: Color) -> void:
	cv.draw_circle(CENTRE + Vector2(0, 7), MAT_R + 4.0, Color(0, 0, 0, 0.08))
	cv.draw_circle(CENTRE, MAT_R, STRAW)
	var weave := 14.0
	for d in [Vector2(1, 1).normalized(), Vector2(1, -1).normalized()]:
		var n: Vector2 = d.orthogonal()
		var k := 0
		var o := -MAT_R
		while o < MAT_R - weave:
			if k % 2 == 0:
				var m := o + weave / 2.0
				var half := sqrt(maxf(0.0, MAT_R * MAT_R - pow(absf(m) + weave / 2.0, 2.0)))
				if half > 4.0:
					cv.draw_line(CENTRE + n * m - d * half, CENTRE + n * m + d * half, Color(STRAW.darkened(0.09), 0.6), weave * 0.86)
			o += weave
			k += 1
	var soft := Color(dye, 0.32)
	for ring in [[178.0, 24, 9.0], [352.0, 44, 8.0]]:   # rows of dyed diamonds
		for j in int(ring[1]):
			var a: float = j * TAU / ring[1]
			var c: Vector2 = CENTRE + Vector2.from_angle(a) * ring[0]
			var u: Vector2 = Vector2.from_angle(a) * ring[2]
			var v: Vector2 = u.orthogonal() * 0.8
			cv.draw_colored_polygon(PackedVector2Array([c - u, c + v, c + u, c - v]), soft)
	for ring_r in [160.0, 196.0, 334.0, 370.0]:
		cv.draw_arc(CENTRE, ring_r, 0, TAU, 128, Color(dye, 0.22), 4.0)
	# A woven flower round the robot: eight petals in the dye, a gold ring.
	cv.draw_circle(CENTRE, 134.0, Color(dye, 0.1))
	for j in 8:
		var a := j * TAU / 8.0
		var petal := Transform2D(a, CENTRE + Vector2.from_angle(a) * 112.0)
		cv.draw_colored_polygon(petal * TerengganuArt.lens(26.0, 12.0, 10), Color(dye, 0.26))
	cv.draw_arc(CENTRE, 134.0, 0, TAU, 96, Color(gold, 0.7), 3.0)
	TerengganuArt.songket_ring(cv, CENTRE, MAT_R - 16.0, 30.0, dye, gold, 72)
	cv.draw_arc(CENTRE, MAT_R, 0, TAU, 160, STRAW.darkened(0.3), 4.0)


## The carved wall round the room: panels with a carved flower each, and barred windows onto the garden.
func _paint_wall(wall: Color, gold: Color) -> void:
	cv.draw_arc(CENTRE, 466.0, 0, TAU, 160, Color(0, 0, 0, 0.07), 14.0)   # its shadow on the floor
	cv.draw_arc(CENTRE, WALL_R, 0, TAU, 160, wall, 56.0)
	var windows: Array[float] = []
	for k in 6:
		windows.append(PI / 6.0 + k * TAU / 6.0)
	var n := 48
	for k in n:
		var a0 := k * TAU / n
		var mid := a0 + TAU / n / 2.0
		var near_window := false
		for w in windows:
			near_window = near_window or absf(angle_difference(mid, w)) < 0.1
		if near_window:
			continue
		cv.draw_arc(CENTRE, WALL_R, a0 + 0.014, a0 + TAU / n - 0.014, 6, wall.lightened(0.13), 42.0)
		var c := CENTRE + Vector2.from_angle(mid) * WALL_R
		for j in 4:
			cv.draw_circle(c + Vector2.from_angle(mid + j * PI / 2.0 + PI / 4.0) * 6.5, 4.5, wall.darkened(0.1))
		cv.draw_circle(c, 3.5, gold.darkened(0.08))
	for w in windows:
		cv.draw_arc(CENTRE, WALL_R, w - 0.085, w + 0.085, 10, TerengganuArt.GRASS, 46.0)   # the garden outside
		cv.draw_arc(CENTRE, 512.0, w - 0.07, w - 0.01, 6, TerengganuArt.LEAF, 16.0)
		cv.draw_arc(CENTRE, 508.0, w + 0.02, w + 0.075, 6, TerengganuArt.LEAF_LIGHT, 18.0)
		for b in [-0.045, 0.0, 0.045]:   # the window bars
			cv.draw_line(CENTRE + Vector2.from_angle(w + b) * 477.0, CENTRE + Vector2.from_angle(w + b) * 523.0, wall, 4.0)
		cv.draw_arc(CENTRE, 474.0, w - 0.09, w + 0.09, 10, gold.darkened(0.15), 5.0)   # the sill
	cv.draw_arc(CENTRE, 472.0, 0, TAU, 160, wall.darkened(0.2), 3.0)


## Things on the floor round the mat, upright for the nearest kid, never where a toy stands.
func _paint_floor_things(dye: Color, gold: Color) -> void:
	var count := 4 + mini(grow, 4)
	for k in count:
		var a := k * TAU / count + 0.42
		var near_toy := false
		for name in toys:
			near_toy = near_toy or absf(angle_difference(a, (toys[name]["pos"] - CENTRE).angle())) < 0.36
		if near_toy:
			continue
		var p := CENTRE + Vector2.from_angle(a) * 444.0
		_paint_floor_thing(FLOOR_THINGS[k % FLOOR_THINGS.size()], p, facing(p), dye, gold)


func _paint_floor_thing(kind: String, p: Vector2, rot: float, dye: Color, gold: Color) -> void:
	var xf := Transform2D(rot, p)
	var brass := Color("d9a441")
	match kind:
		"cushion":   # a bantal covered in songket, gold tassels at its corners
			cv.draw_colored_polygon(xf * PackedVector2Array([Vector2(-26, -10), Vector2(30, -10), Vector2(30, 18), Vector2(-26, 18)]),
				Color(0, 0, 0, 0.08))
			TerengganuArt.songket_strip(cv, xf, Rect2(-30, -14, 60, 28), dye, gold)
			for c in [Vector2(-30, -14), Vector2(30, -14), Vector2(30, 14), Vector2(-30, 14)]:
				cv.draw_circle(xf * c, 4.0, gold)
		"lamp":   # a brass oil lamp (pelita), its flame glowing
			cv.draw_circle(p + Vector2(3, 5), 17.0, Color(0, 0, 0, 0.08))
			cv.draw_circle(p, 24.0, Color(1.0, 0.88, 0.5, 0.18))
			cv.draw_circle(p, 16.0, brass)
			cv.draw_arc(p, 16.0, 0, TAU, 24, brass.darkened(0.25), 2.5)
			cv.draw_circle(p, 9.0, Color(1.0, 0.98, 0.9, 0.85))
			cv.draw_circle(p, 4.5, Color("f2a649"))
			cv.draw_circle(p, 2.0, Color("fff2b8"))
		"plant":   # a leafy plant in a clay pot
			cv.draw_circle(p + Vector2(4, 6), 20.0, Color(0, 0, 0, 0.08))
			cv.draw_circle(p, 18.0, Color("c4704a"))
			cv.draw_circle(p, 13.0, Color("7a5236"))
			for j in 7:
				var leaf := TerengganuArt.lens(13.0, 5.0, 8)
				var lx := Transform2D(j * TAU / 7.0 + 0.3, p + Vector2.from_angle(j * TAU / 7.0 + 0.3) * 12.0)
				cv.draw_colored_polygon(lx * leaf, TerengganuArt.LEAF if j % 2 == 0 else TerengganuArt.LEAF_LIGHT)
		"tray":   # a brass tray (dulang) with two cups of tea and kuih
			cv.draw_circle(p + Vector2(3, 5), 26.0, Color(0, 0, 0, 0.08))
			cv.draw_circle(p, 26.0, brass)
			cv.draw_circle(p, 21.0, brass.lightened(0.18))
			for c in [Vector2(-10, -6), Vector2(10, -6)]:
				cv.draw_circle(xf * c, 7.0, Color("fffaf2"))
				cv.draw_circle(xf * c, 4.5, Color("a8713f"))
			for j in 3:
				var c := xf * Vector2(-8 + j * 8, 10)
				cv.draw_rect(Rect2(c - Vector2(3.5, 3.5), Vector2(7, 7)), [Color("8cc084"), Color("f2b7c6"), Color("f7d46b")][j])
		"jar":   # a clay water jar (tempayan) with its lid
			cv.draw_circle(p + Vector2(4, 6), 21.0, Color(0, 0, 0, 0.08))
			cv.draw_circle(p, 21.0, Color("9a6040"))
			cv.draw_circle(p, 14.0, Color("b5764e"))
			cv.draw_circle(p, 9.0, Color("8a5a36"))
			cv.draw_circle(p + Vector2(-6, -6), 4.0, Color(1, 1, 1, 0.25))
		"books":   # two books, one on the other
			for j in 2:
				var bx := Transform2D(rot + 0.25 - j * 0.4, p + Vector2(j * 4.0, -j * 4.0))
				var col: Color = [dye, Color("6fb7c4")][j]
				cv.draw_colored_polygon(bx * PackedVector2Array([Vector2(-18, -13), Vector2(18, -13), Vector2(18, 13), Vector2(-18, 13)]),
					col)
				cv.draw_colored_polygon(bx * PackedVector2Array([Vector2(-15, -10), Vector2(15, -10), Vector2(15, 10), Vector2(-15, 10)]),
					Color("fffaf2"))
				cv.draw_line(bx * Vector2(0, -10), bx * Vector2(0, 10), col, 2.0)


func _draw_play() -> void:
	if toys.has("box"):
		var b: Dictionary = toys["box"]
		var s := toy_scale("box")
		var hop := sin(box_t / 0.6 * PI) * 10.0 if box_t > 0.0 else 0.0
		Stamp.draw(cv, "jh box %d" % look, Vector2(60, 56), _stamp_paint.bind(_paint_box), b["pos"] + Vector2(0, -hop).rotated(b["rot"]),
			b["rot"], Color.WHITE, Vector2.ONE * s)
	if toys.has("board"):
		var b: Dictionary = toys["board"]
		var s := toy_scale("board")
		Stamp.draw(cv, "jh board", BOARD_HALF + Vector2(8, 8), _stamp_paint.bind(_paint_board), b["pos"], b["rot"], Color.WHITE,
			Vector2.ONE * s)
		if board_letter != "" and s > 0.95:
			cv.draw_set_transform(b["pos"], b["rot"], Vector2.ONE)
			var k := smoothstep(0.0, 0.4, board_t)   # the chalk letter fades in as the robot writes it
			StartPick._centred(cv, board_letter, Vector2(0, -12), 76, Color(0.95, 0.94, 0.88, k))
			StartPick._centred(cv, name_of(board_letter), Vector2(0, 40), 22, Color(0.95, 0.94, 0.88, k * 0.9))
			cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _paint_box() -> void:
	var lk: Array = LOOKS[look % LOOKS.size()]
	cv.draw_rect(Rect2(-50, -20, 100, 62), Color(0, 0, 0, 0.06))
	cv.draw_rect(Rect2(-48, -26, 96, 64), Color("b07a48"))
	cv.draw_rect(Rect2(-42, -18, 84, 50), Color("c98f58"))
	for x in [-24.0, 0.0, 24.0]:   # carved flowers on its front
		for j in 4:
			cv.draw_circle(Vector2(x, 16) + Vector2.from_angle(j * PI / 2.0 + PI / 4.0) * 5.0, 3.5, Color("a9724a"))
		cv.draw_circle(Vector2(x, 16), 2.5, TerengganuArt.GOLD)
	TerengganuArt.songket_strip(cv, Transform2D.IDENTITY, Rect2(-52, -38, 104, 16), lk[0], lk[1])   # the lid
	for k in 3:   # letters peeking out
		var c := Vector2(-30 + 30 * k, -40)
		cv.draw_rect(Rect2(c - Vector2(13, 13), Vector2(26, 26)), CREAM)
		StartPick._centred(cv, ["ب", "ج", "ک"][k], c, 18, TINT)
	cv.draw_line(Vector2(-40, 10), Vector2(40, 10), Color("a9795a"), 2.0)


func _paint_board() -> void:
	cv.draw_rect(Rect2(-BOARD_HALF + Vector2(3, 5), BOARD_HALF * 2.0), Color(0, 0, 0, 0.08))
	cv.draw_rect(Rect2(-BOARD_HALF, BOARD_HALF * 2.0), Color("b98552"))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:   # gold corners
		cv.draw_circle(c * (BOARD_HALF - Vector2(4, 4)), 4.0, TerengganuArt.GOLD)
	cv.draw_rect(Rect2(-BOARD_HALF + Vector2(8, 8), BOARD_HALF * 2.0 - Vector2(16, 16)), Color("3d6b5a"))
	cv.draw_rect(Rect2(Vector2(BOARD_HALF.x - 40, BOARD_HALF.y - 14), Vector2(22, 6)), Color("f3efe2"))   # a chalk


func _name_key(n: String) -> String:
	return "jh name " + n


func _paint_name(n: String) -> void:
	var w := 36.0
	cv.draw_circle(Vector2(-w / 2.0, 0), 18.0, CREAM)
	cv.draw_circle(Vector2(w / 2.0, 0), 18.0, CREAM)
	cv.draw_rect(Rect2(-w / 2.0, -18, w, 36), CREAM)
	StartPick._centred(cv, n, Vector2.ZERO, 22, INK)


## Name bubbles: over each tapped tile, towards the middle (above it for the kid it faces), fading at the end.
func _draw_names() -> void:
	for n in names:
		var t: JawiCard = n[0]
		var k: float = minf(1.0, n[1] / 0.3) * minf(1.0, (NAME_SECONDS - n[1]) / 0.15)
		var rot := facing(t.position)
		var nm := name_of(t.item["text"])
		Stamp.draw(_over, _name_key(nm), Vector2(44, 24), _stamp_paint.bind(_paint_name.bind(nm)),
			t.position + Vector2(0, -84).rotated(rot), rot, Color(1, 1, 1, k))


## The wish: its letter on a tile.
func _wish_picture(pic: String) -> Callable:
	return func(ci: CanvasItem, c: Vector2, r: float):
		ci.draw_rect(Rect2(c - Vector2.ONE * r * 1.15, Vector2.ONE * r * 2.3), CREAM)
		ci.draw_rect(Rect2(c - Vector2.ONE * r * 1.15, Vector2.ONE * r * 2.3), TINT, false, 3.0)
		StartPick._centred(ci, pic, c, int(r * 1.9), TINT)
