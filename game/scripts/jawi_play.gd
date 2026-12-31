extends "res://scripts/play_level.gd"
## What the three Jawi games share (the Jawi side of the start screen; the user, 31 Dec 2026: "JAWI > then go to
## another game screen same rounding but different games", the games of the "Misi Jawi Terengganu" page; picked: play
## spaces, like the AI worlds (docs/PLAY-SPACES.md), and no voice yet). Each game extends this:
##   play_jawi_huruf.gd  letters: drag a letter tile onto the same letter, they pair up (a school);
##   play_jawi_padan.gd  words: put a Jawi word tag on the thing it names (Pasar Payang);
##   play_jawi_susun.gd  build a word from its parts, right to left (Pantai Batu Buruk).
##
## Like every play space: open play from the first second, nothing to finish, no wrong screens (a piece that doesn't
## fit just slides back or wiggles). The robot's thought cloud (WishCloud) shows a picture of what it wishes for, with
## a dot for each step; a wish come true is a little dance and a line from the robot, then the place grows (a new look,
## new letters or words, and for the first wishes something new to play with). The hint hand shows the first move,
## then only after HINT_AFTER seconds with no progress. 1 to 4 players: every piece turns to face the nearest edge.
##
## The robot plays along as a friend learning Jawi with the kids (it says "I'm an AI" only on the AI side).
## Every word is spelled as PRPM (DBP) gives it (scratch list, 31 Dec 2026); the parts of a word join into it.
##
## A game fills in: KEY, _add_lines(), _setup(), _pick_wish() (sets wish_pic and wish_total), _wish_picture(pic),
## _play_update(delta), _draw_play(), _paint_scenery(), _tutorial_move(), _on_grow(), _play_progress().

const CHEER_SECONDS := 2.6
const HINT_AFTER := 20.0
const JAWI_INK := Color("2f6f60")    # Jawi letters on the pieces
const INK := Color("4a3b33")
const CREAM := Color("fffaf2")
const TOY_R := 392.0                 # how far from the middle toys stand

var grow := 0                  # wishes come true this visit
var wish_done := 0             # the dots filled
var wish_total := 3
var wish_pic := ""             # what the wish cloud shows (the game's own id for it)
var play := "play"             # "play", or "cheer" while a wish comes true
var cloud_pop := -1.0          # seconds since the cloud popped (a wish came true), or -1
var toys := {}                 # toy name -> {pos, rot, in (0..1, popping in)}
var piece_scale := 1.0         # how big pieces rest (a game with many may make them a little smaller)


## One piece with Jawi on it: a letter, a word or a part of a word, and maybe a picture above it. item: {"text",
## "pic" (a Things or Items kind, or ""), "tint" (the card's rim)}. Its picture is a stamp like every card's.
class JawiCard extends Card:
	func _pic() -> Dictionary:
		return {"t": item.get("text", ""), "p": item.get("pic", ""), "c": item.get("tint", Color("e8dccb")),
			"s": item.get("text_size", 0)}

	func toy_kind() -> String:
		return "hop"

	func _paint_face(ci: CanvasItem, _step: int) -> void:
		var h := SIZE / 2.0
		Card._face_style.draw(ci.get_canvas_item(), Rect2(-h, -h, SIZE, SIZE))
		var tint: Color = item.get("tint", Color("e8dccb"))
		ci.draw_rect(Rect2(-h + 7, -h + 7, SIZE - 14, SIZE - 14), tint.lerp(Color("fffaf2"), 0.55), false, 4.0)
		var text: String = item.get("text", "")
		var pic: String = item.get("pic", "")
		if pic != "":
			draw_thing(ci, pic, Vector2(0, -18), 26.0)
			fit_text(ci, text, Vector2(0, 30), 34, SIZE - 22, JAWI_INK)
		else:
			fit_text(ci, text, Vector2(0, 2), int(item.get("text_size", 64)), SIZE - 20, JAWI_INK)

	static func fit_text(ci: CanvasItem, text: String, at: Vector2, size: int, width: float, col: Color) -> void:
		var font := ThemeDB.fallback_font
		while size > 14 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			size -= 2
		StartPick._centred(ci, text, at, size, col)

	static func draw_thing(ci: CanvasItem, kind: String, at: Vector2, r: float) -> void:
		if Items.KINDS.has(kind):
			Items.draw(ci, Items.plain(kind), at, r)
		else:
			Things.draw(ci, Things.plain(kind), at, r)


## `text` centred on `at`, at `size` or smaller so it fits in `width`.
static func fit_text(ci: CanvasItem, text: String, at: Vector2, size: int, width: float, col: Color) -> void:
	JawiCard.fit_text(ci, text, at, size, width, col)


## A piece's picture: an Items fruit or a Things kind, in its plain look.
static func draw_thing(ci: CanvasItem, kind: String, at: Vector2, r: float) -> void:
	JawiCard.draw_thing(ci, kind, at, r)


func level_count() -> int:
	return 1


func has_top() -> bool:
	return false


func restart() -> void:
	grow = 0
	look = 0
	play = "play"
	cloud_pop = -1.0
	wish_done = 0
	for t in toys.values():
		if t.has("card") and is_instance_valid(t["card"]):
			t["card"].queue_free()
	toys.clear()
	talked[INTRO] = true   # ("I'm an AI..." is the AI side's; cleared when the menu opens again)
	_add_lines()
	super()


func _start_level(_n: int) -> void:
	stage = "play"
	phase_time = 0.0
	if talk != null:
		talk.keep_clear = talk_keep_clear
	_setup()
	_new_wish()


## What the robot's speech bubbles keep off (RobotTalk.keep_clear): its wish cloud above it, and whatever a game adds
## (its stalls or boards). With 4 players the top kid's bubble sat on the cloud and the side kids' on their stalls.
func talk_keep_clear() -> Array:
	return [[CENTRE + WishCloud.AT, WishCloud.HALF.x * 0.85]]


## The next wish: the game picks it (_pick_wish), and every picture its cloud will show is made now (a stage change).
func _new_wish() -> void:
	wish_done = 0
	_pick_wish()
	var pics := []
	for d in wish_total + 1:
		pics.append([_wish_key(d), WishCloud.HALF, _paint_wish.bind(wish_pic, d, wish_total)])
	pics.append([_thought_key(wish_pic), THOUGHT_HALF, _paint_thought.bind(wish_pic)])
	early_pics(pics)


func _wish_key(d: int) -> String:
	return "%s wish %s %d %d" % [game_id(), wish_pic, d, wish_total]


## The game's id, for its pictures' keys and its lines (its KEY).
func game_id() -> String:
	return (get_script() as Script).resource_path.get_file().get_basename()


func talk_key() -> String:
	return game_id()


## A step of the wish was done: a dot. The last one makes it come true.
func dot() -> void:
	if play != "play":
		return
	wish_done += 1
	goal_at = time
	Sfx.play("happy", 1.0 + 0.08 * wish_done)
	robot.set_mood("happy", 0.6)
	if wish_done >= wish_total:
		_cheer()


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	talk_lesson(talk_key(), _talk_thought())


## The robot's thought as the wish comes true: what it wished for (the cloud's picture), in its thought bubble. A stamp
## made as the wish started, so the moment it comes true makes no picture.
const THOUGHT_HALF := Vector2(70, 70)


func _talk_thought() -> Callable:
	var pic := wish_pic
	var key := _thought_key(pic)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, THOUGHT_HALF, _stamp_paint.bind(_paint_thought.bind(pic)), at, 0.0, Color.WHITE,
			Vector2.ONE * r / 62.0)


func _thought_key(pic: String) -> String:
	return "%s thought %s" % [game_id(), pic]


func _paint_thought(pic: String) -> void:
	_wish_picture(pic).call(cv, Vector2.ZERO, 56.0)


## The wish came true: the place grows (a new look, the game's own new things), then the next wish.
func _grow() -> void:
	grow += 1
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	_on_grow()
	_new_wish()
	Sfx.play("sparkle")
	talked.erase(talk_key() + " goal")
	talked.erase(talk_key() + " lesson")
	talk_pictures(talk_key(), _talk_names(), _talk_later())
	talk_goal(talk_key())
	goal_at = time


func _play_step(delta: float) -> void:
	if cloud_pop >= 0.0:
		cloud_pop += delta
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	_play_update(delta)
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading():
		_grow()


func _has_progress() -> bool:
	return grow > 0 or _play_progress()


func _tutorial_on() -> bool:
	return _hand_ready()


func _hand_ready() -> bool:
	return play == "play"


func _guide_taught() -> bool:
	return grow > 0 or wish_done > 0


func _scenery_key() -> Array:
	return [look, lang, Players.count, Players.seats.duplicate(), mini(grow, 4), toys.keys()]


## No baskets here: a flick or a drop never goes to one.
func basket_at(_p: Vector2) -> int:
	return -1


# ---------------------------------------------------------------- toys and places

## The angle of toy place `k` (0, 1, ...): with one player, beside them (right, then left); with more, in the widest
## gaps between the seats, so no toy sits in front of a kid's hands.
func toy_angle(k: int) -> float:
	if Players.count < 2:
		return Players.seats[0] + (0.95 if k % 2 == 0 else -0.95) + 0.5 * floorf(k / 2.0)
	var s: Array[float] = []
	for a in Players.seats:
		s.append(fposmod(a, TAU))
	s.sort()
	var gaps := []
	for i in s.size():
		var a: float = s[i]
		var b: float = s[(i + 1) % s.size()] + (TAU if i == s.size() - 1 else 0.0)
		gaps.append([b - a, a + (b - a) / 2.0])
	gaps.sort_custom(func(x, y): return x[0] > y[0])
	return gaps[k % gaps.size()][1] + 0.35 * floorf(k / float(gaps.size()))


func add_toy(name: String, k: int, r := TOY_R) -> void:
	var at := CENTRE + Vector2.from_angle(toy_angle(k)) * r
	toys[name] = {"pos": at, "rot": facing(at), "in": 0.0}


## How big toy `name` is drawn now: it pops in, a little big, then settles.
func toy_scale(name: String) -> float:
	var k: float = toys[name]["in"]
	var s := 1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0
	return s * minf(1.0, k * 3.0)


## A free spot for a piece: in the band between `inner` and `outer` from the middle, at least `gap` from every point
## in `taken` (other pieces, toys), as near the kids as it can.
func free_spot(taken: Array, inner := 250.0, outer := 420.0, gap := 118.0) -> Vector2:
	var best := CENTRE + Vector2(0, outer)
	var best_room := -INF
	for attempt in 80:
		var a := randf() * TAU
		var p := CENTRE + Vector2.from_angle(a) * randf_range(inner, outer)
		var room := INF
		for q in taken:
			room = minf(room, p.distance_to(q))
		if room >= gap:
			return p
		if room > best_room:
			best_room = room
			best = p
	return best


## A new piece with `item` ({"text", "pic", "tint"}) at `at`, facing the nearest edge, popping in.
func new_piece(item: Dictionary, at: Vector2) -> JawiCard:
	var c := JawiCard.new()
	c.item = item
	c.position = at
	c.target_pos = at
	c.snap_rotation(facing(at))
	c.state = "rest"
	c.scale = Vector2.ONE * 0.2
	c.target_scale = piece_scale
	add_child(c)
	return c


func _release(c: Card) -> void:
	super(c)
	c.target_scale = piece_scale


func _held_state(c: Card) -> String:
	c.set_meta("from", c.position)
	return "held"


## Whether piece `c`, just let go, was only tapped (picked up and put down where it was).
func was_tap(c: Card) -> bool:
	return c.target_pos.distance_to(c.get_meta("from", c.target_pos)) < 24.0


## Piece `c` glides back to its place (its "home" meta), turned for the kid at that edge.
func go_home(c: Card) -> void:
	c.state = "rest"
	c.target_pos = c.get_meta("home", c.get_meta("from", c.target_pos))
	c.target_rot = facing(c.target_pos)


## Makes the pictures of pieces with these items (resting and lifted) now, unseen (a level opening or a wish: a hitch
## is allowed then), so dealing them during play makes none.
func premake_pieces(items: Array) -> void:
	var cards := []
	for it in items:
		var c := JawiCard.new()
		c.item = it
		cards.append(c)
	early_cards(cards)


## What the hint hand shows: the game's next step toward the wish (next_move), after the first one only when nobody
## has made progress for HINT_AFTER seconds.
func _tutorial_move() -> Dictionary:
	return {} if hint_waiting() else next_move()


## The next step toward the wish, as the hint hand shows it: {"from", "to", "card"} to drag, {"at"} to tap; {} if none
## right now. The checks play whole wishes with it.
func next_move() -> Dictionary:
	return {}


## A move that doesn't fit (for the checks: it must change nothing but a wiggle), or {}.
func wrong_move() -> Dictionary:
	return {}


## The hint hand waits this long after a step before it hints again (it shows the first move straight away).
func hint_waiting() -> bool:
	return _guide_taught() and time - goal_at < HINT_AFTER


## Keeps a piece let go on the table: off the robot and the rim.
func keep_on_table(p: Vector2, inner := Robot.BODY_R + 72.0, outer := 448.0) -> Vector2:
	var d := p.distance_to(CENTRE)
	if d < 1.0:
		return CENTRE + Vector2(0, inner)
	return CENTRE + (p - CENTRE) / d * clampf(d, inner, outer)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	make_early_pics()
	_draw_play()
	_draw_cloud()
	draw_ripples()


func _draw_cloud() -> void:
	var at := CENTRE + WishCloud.AT
	if play == "play" and cloud_pop < 0.0:
		Stamp.draw(cv, _wish_key(wish_done), WishCloud.HALF,
			_stamp_paint.bind(_paint_wish.bind(wish_pic, wish_done, wish_total)), at + Vector2(0, WishCloud.bob(time)))
	elif cloud_pop >= 0.0 and cloud_pop < 0.6:   # a wish came true: the cloud swells and fades
		var k := cloud_pop / 0.6
		Stamp.draw(cv, _wish_key(wish_total), WishCloud.HALF,
			_stamp_paint.bind(_paint_wish.bind(wish_pic, wish_total, wish_total)), at, 0.0, Color(1, 1, 1, 1.0 - k),
			Vector2.ONE * (1.0 + 0.5 * k))


func _paint_wish(pic: String, done: int, total: int) -> void:
	WishCloud.paint(cv, _wish_picture(pic), done, total)


## A soft table for a Jawi game: a cloth in `cloth`, a ring of `edge` near the rim, and the wooden rim.
func paint_table(cloth: Color, edge: Color) -> void:
	cv.draw_circle(CENTRE, TABLE_R, cloth)
	cv.draw_arc(CENTRE, 470.0, 0, TAU, 128, edge, 26.0)
	paint_rim()


## The table's wooden rim, as in every world.
func paint_rim() -> void:
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)


# ---------------------------------------------------------------- for each game

func _add_lines() -> void:
	pass


func _setup() -> void:
	pass


func _pick_wish() -> void:
	pass


## Callable(ci, centre, radius) drawing wish picture `pic`.
func _wish_picture(_pic: String) -> Callable:
	return func(_ci: CanvasItem, _c: Vector2, _r: float): pass


func _play_update(_delta: float) -> void:
	pass


func _draw_play() -> void:
	pass


func _on_grow() -> void:
	pass
