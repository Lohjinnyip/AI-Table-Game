extends "res://scripts/game_next.gd"
## World 6, "Train ride", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: every world "like sandbox but
## with tasks that is like up for the user to figureout with a little guide"). The AI idea: prediction, the robot
## guesses what comes next from what it has seen, like autocomplete.
##
## No levels and nothing to finish. The toy train goes round from the first second:
##   Play:   kids load the wagons with the shape cards any way they like: a shape let go anywhere on the train goes into
##           the first empty wagon (pop, drop). Before each wagon the robot shows its guess in a little bubble by the
##           train (a "?" while it has no idea): it counts what came after what (NextLearner, its last MEMORY_MAX
##           loads). A right guess puts a star on the wagon. Two right guesses in a row and the robot is sure: it
##           finishes the train by itself, its shapes flying out to the wagons (each robot wagon has its little face).
##           A full train toots, waits a moment, then the shapes hop off and the train comes round empty again.
##           A shape let go on a filled wagon swaps it: on a robot wagon that is a fix, the robot learns from it and
##           guesses the rest of the train again. Tap the engine: toot. Tap a loaded wagon: its shape wiggles.
##   Wish:   the robot's thought cloud (WishCloud) shows a row of shapes in a pattern (star, moon, star, moon...).
##           Kids start that pattern on the train; when the robot finishes the train in it, a dot fills. Three dots:
##           a dance, the robot's lesson, and the world grows. The patterns change every wish and slowly get harder:
##           AB, then AAB or ABB, then ABC or AABB, then ABCB / AABC / ABAC, then ABCD / AABBC / ABBCC (and after that
##           any of the harder ones), always new shapes. A pattern counts any way round (from any wagon, either way),
##           so it reads the same from every side of the table.
##   Grows:  each wish done, a new look (spring, seaside, autumn, evening, winter, fair) and, the first three times,
##           something new: a station (tap its bell: the train unloads there, for a fresh start; full trains unload
##           there too), then a tunnel (a wagon inside it is hidden: the robot guesses what's in it from the wagons
##           before, and a star pops when it comes out right; tap it: an echo), then a longer train (12 wagons).
## Never stuck: every shape of the deal is always at every seat (a fresh card pops up as one leaves), the train always
## comes back empty, the robot learns from every load and fix, so a pattern loaded on the train is always finished
## right in the end (wish_want() says the next step; the hint hand shows it).
## The guide: the hand shows the first step (a wish shape onto the train), then hints only after HINT_AFTER seconds
## with no step towards the wish and a quiet table.

const TALK_KEY := "play_next"
const RING_R := 300.0          # 1 player: the shape cards wait on a slowly turning ring this far out
const RING_SCALE := 0.85
const HOME_R := 302.0          # 2 to 4 players: each kid's own row of shapes, this far out in their slice
const HOME_SCALE := 0.8
const HOME_GAP := 8.0          # px between two cards in a row
const REST_MID_IN := 130.0     # a shape let go on open table rests between the robot and the cards
const REST_MID_OUT := 232.0
const SHAPE_R := 25.0          # a shape in a wagon
const BUBBLE_SHAPE_R := 21.0   # a shape in a guess bubble
const BUBBLE_R := 486.0        # the guess bubbles sit just outside the track, by their wagon
const SURE := 2                # right guesses in a row before the robot finishes the train by itself
const ROBOT_GAP := 0.4         # seconds between the robot's wagons
const FLY_SECONDS := 0.35      # a robot shape flies from the robot to its wagon
const POP_IN := 0.25
const FULL_WAIT := 5.0         # a full train waits this long (time to fix) before it unloads ...
const FULL_WAIT_RIGHT := 2.6   # ... and this long once it made the wish come true a step
const UNLOAD_GAP := 0.09
const UNLOAD_SECONDS := 0.4
const MEMORY_MAX := 16         # the robot remembers this many loads (the oldest goes)
const WISH_RIGHT := 3          # right finishes to make a wish come true
const CHEER_SECONDS := 2.6
const HINT_AFTER := 20.0
const WAGONS_START := 10
const WAGONS_LONG := 12
## What comes as the world grows, in order.
const TOYS: Array[String] = ["station", "tunnel", "long"]
const STATION_SLOT := 0        # the station stands in this gap of the ring of things by the rim
const STATION_R := 482.0
const TUNNEL_A := PI + 0.31    # where the tunnel sits on the track
const TUNNEL_HALF := Vector2(84, 66)
const PEEK := 0.1              # a wagon this close (radians) to the tunnel's middle is hidden in it
const CLOUD_R := 166.0
const CLOUD_SCALE := 1.0   # (WishCloud itself is drawn bigger now)
const WISH_SHOW := 5           # shapes in the wish picture
## The wish patterns, as places in the wish's shapes, by how far the world has grown (easiest first).
const RHYTHMS := [
	[[0, 1]],
	[[0, 0, 1], [0, 1, 1]],
	[[0, 1, 2], [0, 0, 1, 1]],
	[[0, 1, 2, 1], [0, 0, 1, 2], [0, 1, 0, 2]],
	[[0, 1, 2, 3], [0, 0, 1, 1, 2], [0, 1, 1, 2, 2]],
]
## The looks, one more each wish (the first, third, fourth and fifth are the levels' seasons).
const PLAY_LOOKS := [
	{"name": "spring", "grass": Color("e3edd3"), "platform": Color("f4efe2"), "bed": Color("e6d8bf"), "hill": Color("9cc483"),
		"decor": [["house", ""], ["tree", ""], ["daisy", ""], ["tulip", ""], ["tree", ""], ["daisy", ""],
			["sunflower", ""], ["tree", ""], ["tulip", ""], ["daisy", ""]]},
	{"name": "seaside", "grass": Color("f4ead2"), "platform": Color("fdf8ee"), "bed": Color("e4d6bb"), "hill": Color("9cc483"),
		"decor": [["shell", ""], ["boat", ""], ["starfish", ""], ["umbrella", ""], ["crab", ""], ["shell", "f7d46b"],
			["sun", ""], ["boat", "e27d8c"], ["starfish", "f2a649"], ["umbrella", "9ccb69"]]},
	{"name": "autumn", "grass": Color("f3e4cb"), "platform": Color("fbf3e6"), "bed": Color("e3d0b4"), "hill": Color("aebb6c"),
		"decor": [["house", ""], ["tree", "e9a04e"], ["mapleleaf", ""], ["pumpkin", ""], ["tree", "df7a55"],
			["mushroom", ""], ["mapleleaf", "eeb050"], ["tree", "e9a04e"], ["pumpkin", ""], ["mapleleaf", ""]]},
	{"name": "evening", "grass": Color("e1e4f0"), "platform": Color("f5f3fa"), "bed": Color("d9d3df"), "hill": Color("86ab9f"),
		"decor": [["house", ""], ["tree", "6f9f8c"], ["mushroom", ""], ["house", "b39ddb"], ["tree", "6f9f8c"],
			["tulip", ""], ["house", "9cc9e8"], ["tree", "6f9f8c"], ["mushroom", ""], ["tree", "6f9f8c"]]},
	{"name": "winter", "grass": Color("eef1f2"), "platform": Color("fafbfc"), "bed": Color("dcdde2"), "hill": Color("a9c3bb"),
		"decor": [["house", "e27d8c"], ["tree", "8fb3a8"], ["star", ""], ["tree", "8fb3a8"], ["house", "9cc9e8"],
			["tree", "8fb3a8"], ["star", ""], ["house", "f2a649"], ["tree", "8fb3a8"], ["tree", "8fb3a8"]]},
	{"name": "fair", "grass": Color("f6e6ec"), "platform": Color("fdf6f8"), "bed": Color("e6d6dc"), "hill": Color("9cc483"),
		"decor": [["balloon", ""], ["kite", ""], ["rainbow", ""], ["house", "9cc9e8"], ["balloon", "9ccb69"],
			["kite", "f2a649"], ["sun", ""], ["house", "f2a649"], ["balloon", "b39ddb"], ["rainbow", ""]]},
]
const LINES := {
	"goal": [
		{"en": "Can you start a pattern for me?", "ms": "Boleh kamu mulakan corak untuk saya?", "zh": "你能帮我开始一个规律吗？"},
		{"en": "Shall I finish your pattern train?", "ms": "Boleh saya habiskan kereta api corak kamu?", "zh": "我来接完你的规律火车好吗？"},
		{"en": "What comes next on the train?", "ms": "Apa seterusnya di kereta api?", "zh": "火车上接下来是什么？"}],
	"lesson": [
		{"en": "Now I know. I guess from patterns.", "ms": "Sekarang saya tahu. Saya teka dari corak.", "zh": "现在我知道了，我从规律去猜。"},
		{"en": "Now I know how to finish it.", "ms": "Sekarang saya tahu cara habiskannya.", "zh": "现在我知道怎么接完了。"},
		{"en": "Now I know what comes next.", "ms": "Sekarang saya tahu apa seterusnya.", "zh": "现在我知道接下来是什么了。"}],
}

var grow := 0                  # wishes come true this visit
var look_i := 0                # PLAY_LOOKS
var play := "play"             # "play", or "cheer" while a wish comes true
var train := "load"            # load (kids load, the robot guesses), robot (it finishes), full (waits), unload
var wagon_n := WAGONS_START
var toys := {}                 # toy -> when it came (time)
var seen: Array = []           # what the robot remembers: [the two shapes before, the shape] per load
var carry: Array = []          # the last shapes of the train before (what the next train's first guess goes on)
var streak := 0                # right guesses in a row on this train
var robot_from := -1           # the first wagon the robot filled on this train, or -1
var robot_at := 0.0
var full_at := 0.0
var unload_at := 0.0
var unload_n := 0              # wagons being unloaded
var unload_to := Vector2.INF   # where unloaded shapes fly (the station), or INF: they hop off and fade
var unload_popped := 0
var fresh_after_unload := false   # the world grew: the next train starts with nothing before it
var counted := false           # this train already filled a dot
var wish := 0                  # dots filled
var wish_pat: Array = []       # the pattern the robot wishes for (shape kinds)
var wish_rhythm: Array = []
var last_rhythm: Array = []
var last_shapes: Array = []
var last_match := {}           # the train that made the last dot: for the robot's thought picture
var cloud_pop := -1.0          # seconds since the cloud popped (the wish came true), or -1
var cloud_vis := 1.0           # the cloud fades while the robot's talk shows its own thought
var cloud_a := -PI / 2.0       # where the cloud floats round the robot (away from every seat)
var card_scale := RING_SCALE
var loads := 0                 # shapes kids loaded this visit
var toot_at := -10.0
var bell_at := -10.0
var echo_at := -10.0
var peek_i := -1               # the wagon hidden in the tunnel, or -1
var peek_guess := ""
var peek_star_at := -10.0
var overlay: Node2D            # over the cards: the guess bubbles, the robot's flying shapes and the wish cloud
var _play_decor := {}


func _init() -> void:
	TalkLines.add(TALK_KEY, LINES)


func _ready() -> void:
	overlay = Node2D.new()
	overlay.z_index = 5   # over resting cards (0), under a held card (10) and the robot's talk
	overlay.draw.connect(_draw_overlay)
	add_child(overlay)
	super()


func restart() -> void:
	grow = 0
	look_i = 0
	look = 0
	play = "play"
	train = "load"
	wagon_n = WAGONS_START
	toys.clear()
	seen.clear()
	memory.clear()
	carry.clear()
	streak = 0
	robot_from = -1
	counted = false
	fresh_after_unload = false
	wish = 0
	last_rhythm = []
	last_shapes = []
	last_match = {}
	cloud_pop = -1.0
	loads = 0
	peek_i = -1
	peek_guess = ""
	super()


func _start_level(_n: int) -> void:
	stage = "play"
	phase_time = 0.0
	stars.clear()
	_new_wish()
	_empty_train()
	_deal(deal)
	_update_guess()
	_make_early()
	goal_at = time


func talk_key() -> String:
	return TALK_KEY


func _talk_names() -> Dictionary:
	return {}


func _talk_later() -> Array:
	return []


# ---------------------------------------------------------------- the wish

## A new pattern for the robot to wish for: a rhythm for how far the world has grown (never the last one) and shapes
## unlike the last wish's; the deal is its shapes and one or two others.
func _new_wish() -> void:
	var pool: Array = []
	if grow < RHYTHMS.size():
		pool = RHYTHMS[grow].duplicate()
	else:
		for t in range(2, RHYTHMS.size()):
			pool.append_array(RHYTHMS[t])
	var fresh := pool.filter(func(r): return r != last_rhythm)
	if not fresh.is_empty():
		pool = fresh
	var rh: Array = pool[randi() % pool.size()]
	var d: int = rh.max() + 1
	var n := maxi(d + 1, 4 if grow < 3 else 5)
	var best: Array = []
	var best_same := 99
	for t in 8:
		var pick := pick_shapes(n)
		var same := 0
		for k in pick.slice(0, d):
			if k in last_shapes:
				same += 1
		if same < best_same:
			best_same = same
			best = pick
	var shapes := best.slice(0, d)
	wish_pat = []
	for x in rh:
		wish_pat.append(shapes[x])
	wish_rhythm = rh
	last_rhythm = rh
	last_shapes = shapes
	deal = best.duplicate()
	deal.shuffle()
	wish = 0
	counted = false


## Whether `kinds` is the wish pattern over and over, from any of its places and either way round.
func wish_match(kinds: Array) -> bool:
	var size := wish_pat.size()
	if size == 0 or kinds.is_empty():
		return false
	for o in size:
		for dir in [1, -1]:
			var ok := true
			for i in kinds.size():
				if kinds[i] != wish_pat[posmod(o + dir * i, size)]:
					ok = false
					break
			if ok:
				return true
	return false


## The next step towards the wish: {"i": a wagon, "kind": the shape it needs} (the first empty wagon, or a loaded one
## that doesn't fit the pattern the train has started), or {} when there's nothing to do now.
func wish_want() -> Dictionary:
	if play != "play" or counted or not train in ["load", "full"]:
		return {}
	if train == "full" and robot_from < 0:
		return {}   # (the kids filled it all: it comes round empty soon, for the robot to finish the next one)
	var size := wish_pat.size()
	var best_o := 0
	var best_dir := 1
	var best_hits := -1
	for o in size:
		for dir in [1, -1]:
			var hits := 0
			for i in next_i:
				if wagons[i]["kind"] == wish_pat[posmod(o + dir * i, size)]:
					hits += 1
			if hits > best_hits:
				best_hits = hits
				best_o = o
				best_dir = dir
	for i in next_i:
		var want: String = wish_pat[posmod(best_o + best_dir * i, size)]
		if wagons[i]["kind"] != want:
			return {"i": i, "kind": want}
	if train == "load" and next_i < wagon_n:
		return {"i": next_i, "kind": wish_pat[posmod(best_o + best_dir * next_i, size)]}
	return {}


# ---------------------------------------------------------------- the train

func spacing() -> float:
	return TAU / (wagon_n + 2)


func wagon_angle(i: int) -> float:
	return train_angle - (i + 1) * spacing()


func wagon_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(wagon_angle(i)) * TRACK_R


func _empty_train() -> void:
	wagons.clear()
	for i in wagon_n:
		wagons.append({})
	next_i = 0


func kinds_on_train() -> Array:
	var out := []
	for i in next_i:
		out.append(wagons[i]["kind"])
	return out


## The two shapes before wagon i (the train before it, then this train's wagons).
func _context(i: int) -> Array:
	var h := carry.duplicate()
	for j in mini(i, next_i):
		h.append(wagons[j]["kind"])
	return h.slice(-2)


func _learn(ctx: Array, kind: String) -> void:
	seen.append([ctx, kind])
	while seen.size() > MEMORY_MAX:
		seen.pop_front()
	memory.clear()
	for s in seen:
		memory.add(s[0], s[1])


func _update_guess() -> void:
	guess = memory.predict(_context(next_i)) if train == "load" and next_i < wagon_n else ""


## The wagon (or wagon_n: the engine) nearest `p`, if it is close enough to drop a shape on; else -1.
func train_hit(p: Vector2) -> int:
	var best := -1
	var best_d := DROP_R
	for i in wagon_n:
		var d := p.distance_to(wagon_pos(i))
		if d < best_d:
			best_d = d
			best = i
	if p.distance_to(engine_pos()) < best_d:
		best = wagon_n
	return best


## A kid puts `kind` on the train at `hit`. Returns whether the train took it.
func _put(kind: String, hit: int) -> bool:
	match train:
		"load":
			if hit < next_i:
				_swap(hit, kind)
			else:
				_load(kind)
			return true
		"full":
			if hit < wagon_n:
				_swap(hit, kind)
				return true
	return false


## A kid loads the first empty wagon. The robot checks its guess, remembers the load, and once sure, finishes the train.
func _load(kind: String) -> void:
	var want := wish_want()
	if want.get("i", -1) == next_i and want.get("kind", "") == kind:
		goal_at = time   # a step towards the wish
	var i := next_i
	var right := guess != "" and guess == kind
	wagons[i] = {"kind": kind, "by": "kid", "at": time}
	_learn(_context(i), kind)
	loads += 1
	Sfx.play("drop")
	robot.look_at_pos = wagon_pos(i)
	if right:
		stars.append(i)
		streak += 1
		robot.set_mood("happy", 0.6)
	else:
		streak = 0
		robot.set_mood("think", 0.5)
	next_i += 1
	if next_i >= wagon_n:
		_train_full()
	elif streak >= SURE:
		train = "robot"
		robot_from = next_i
		robot_at = time
		robot.set_mood("think", ROBOT_GAP * (wagon_n - next_i) + 0.4)
	_update_guess()


## A kid swaps the shape in a loaded wagon. On a robot wagon that's a fix: the robot learns, and guesses its wagons
## after it again.
func _swap(i: int, kind: String) -> void:
	var was: Dictionary = wagons[i]
	if was["kind"] == kind:
		return
	var want := wish_want()
	if want.get("i", -1) == i and want.get("kind", "") == kind:
		goal_at = time
	wagons[i] = {"kind": kind, "by": "kid", "at": time}
	stars.erase(i)
	_learn(_context(i), kind)
	Sfx.play("drop")
	robot.look_at_pos = wagon_pos(i)
	if was["by"] == "robot":
		robot.set_mood("oops", 0.6, "think")
		var k := 0
		for j in range(i + 1, next_i):
			if wagons[j]["by"] != "robot":
				continue
			var g := memory.predict(_context(j))
			if g != "" and g != wagons[j]["kind"]:
				wagons[j] = {"kind": g, "by": "robot", "at": time + 0.15 + k * 0.12}
				k += 1
	if train == "full":
		full_at = time
		_check_wish()
	_update_guess()


func _train_full() -> void:
	train = "full"
	full_at = time
	toot_at = time
	Sfx.play("honk", 0.75)
	_check_wish()


## A train the robot finished: in the wish pattern, a dot.
func _check_wish() -> void:
	if counted or play != "play" or robot_from < 0 or train != "full":
		return
	var kinds := kinds_on_train()
	if not wish_match(kinds):
		return
	counted = true
	wish += 1
	goal_at = time
	last_match = {"wagons": kinds.slice(0, WAGONS_START), "robot_from": robot_from}
	full_at = time - (FULL_WAIT - FULL_WAIT_RIGHT)   # (it rolls on sooner)
	robot.set_mood("happy", 1.0)
	Sfx.play("sparkle")
	if wish >= WISH_RIGHT:
		_cheer()


## The shapes hop off (to the station, once there is one) and the train comes round empty.
func _unload() -> void:
	if next_i == 0:
		return
	train = "unload"
	unload_at = time
	unload_n = next_i
	unload_popped = 0
	unload_to = station_pos() if toys.has("station") else Vector2.INF
	carry = _context(next_i)
	guess = ""


func _after_unload() -> void:
	_empty_train()
	if fresh_after_unload:
		fresh_after_unload = false
		carry.clear()
	if toys.has("long") and wagon_n != WAGONS_LONG:
		wagon_n = WAGONS_LONG
		_empty_train()
	stars.clear()
	streak = 0
	robot_from = -1
	counted = false
	train = "load"
	_update_guess()


# ---------------------------------------------------------------- a wish comes true, and the world grows

func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	talk_lesson(TALK_KEY, _talk_thought())


func _grow() -> void:
	grow += 1
	look_i = grow % PLAY_LOOKS.size()
	look = look_i
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	if grow <= TOYS.size():
		toys[TOYS[grow - 1]] = time
	# A fresh start for the new pattern: the train unloads (and comes round longer, once it has grown), the robot's
	# memory starts again, new shapes are dealt.
	seen.clear()
	memory.clear()
	if next_i > 0 and train != "unload":
		_unload()
	if train == "unload":
		fresh_after_unload = true
	else:
		carry.clear()
		_after_unload()
	_new_wish()
	_deal(deal)
	_make_early_wish()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, {}, [])
	talk_goal(TALK_KEY)
	goal_at = time
	_update_guess()


## The robot's thought as it says its lesson: the train that made the last dot round its ring, its own wagons in its
## peach (game_next's picture).
func _talk_thought() -> Callable:
	if last_match.is_empty():
		return Callable()
	var data := {"wagons": last_match["wagons"], "stars": [], "robot_from": last_match["robot_from"]}
	var key := "next thought %d" % data.hash()
	var paint := _paint_thought.bind(data)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, Vector2.ONE * THINK_R, paint, at, 0.0, Color.WHITE, Vector2.ONE * (r / THINK_R))


# ---------------------------------------------------------------- the shape cards

func choice_pos(j: int, slots: int) -> Vector2:
	return CENTRE + Vector2.from_angle(ring_angle + j * TAU / slots) * RING_R


## 2 to 4 players: n places in one row across the middle of seat s's slice.
func seat_spots(n: int, s: int) -> Array:
	var out := []
	var step := (Card.SIZE * card_scale + HOME_GAP) / HOME_R
	for k in n:
		out.append(CENTRE + Vector2.from_angle(Players.seats[s] + (k - (n - 1) / 2.0) * step) * HOME_R)
	return out


## How big the cards are: with 2 to 4 players, small enough that a kid's row fits their slice.
func _card_scale_for(n: int) -> float:
	if Players.count <= 1:
		return RING_SCALE
	var room := TAU / Players.count * HOME_R - 30.0
	return minf(HOME_SCALE, (room - HOME_GAP * (n - 1)) / (Card.SIZE * n))


## Two cards of each shape on the ring (1 player), or a row of every shape for each kid in their own slice (2 to 4).
func _deal(kinds: Array) -> void:
	if hand != null and hand.move.get("card") != null:
		hand.set_move({})   # (the hand mustn't keep pointing at a card about to go: tutorial_hand reads it each frame)
		hand.showing = false
	for c in cards + resting:
		if is_instance_valid(c):
			c.queue_free()
	cards.clear()
	resting.clear()
	for t in touches.values():
		t["card"] = null
	homes.clear()
	card_scale = _card_scale_for(kinds.size())
	cloud_a = _cloud_angle()
	if Players.count > 1:
		for s in Players.count:
			var spots := seat_spots(kinds.size(), s)
			for k in kinds.size():
				var c := _new_card(Items.make(kinds[k]), spots[k])
				c.belt_angle = homes.size()
				homes.append([spots[k], Players.facing(s), s])
				c.rotation = Players.facing(s)
				c.target_rot = c.rotation
				c.scale = Vector2.ONE * 0.1
				c.target_scale = card_scale
				cards.append(c)
		return
	var slots := kinds.size() * 2
	for j in slots:
		var c := _new_card(Items.make(kinds[j % kinds.size()]), choice_pos(j, slots))
		c.belt_angle = j
		c.scale = Vector2.ONE * 0.1
		c.target_scale = card_scale
		cards.append(c)


## The wish cloud floats over the robot, away from every seat: above it with 1 or 3 players, in a gap with 2 or 4.
func _cloud_angle() -> float:
	if Players.count <= 1:
		return -PI / 2.0
	var best_a := -PI / 2.0
	var best := -1.0
	for i in 72:
		var a := -PI / 2.0 + i * TAU / 72.0
		var gap := INF
		for s in Players.seats:
			gap = minf(gap, absf(angle_difference(a, s)))
		if gap > best + 0.001:
			best = gap
			best_a = a
	return best_a


func _near_home(p: Vector2) -> bool:
	if homes.is_empty():
		return absf(p.distance_to(CENTRE) - RING_R) <= RING_BAND
	for h in homes:
		if p.distance_to(h[0]) <= HOME_NEAR:
			return true
	return false


func _rest(c: Card) -> void:
	var off := c.target_pos - CENTRE
	var dir := off.normalized() if off.length() > 1.0 else Vector2.DOWN
	c.target_pos = CENTRE + dir * clampf(off.length(), REST_MID_IN, REST_MID_OUT)
	c.target_rot = facing(c.target_pos)
	c.target_scale = card_scale
	c.state = "rest"
	resting.append(c)
	while resting.size() > RESTING_MAX:
		_go_home(resting.pop_front())


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in cards:
		if c.state == "belt" and not c.tweened:
			out.append(c)
	for c in resting:
		if not c.tweened:
			out.append(c)
	return out


## A shape let go: on the train it loads (or swaps) a wagon and a fresh one pops up at home; on its home it goes home;
## anywhere else it stays where it was let go, for anyone to carry on.
func _drop(c: Card, _b: int) -> void:
	var from_home := c in cards
	resting.erase(c)
	c.state = "belt" if from_home else "rest"
	var p := c.target_pos
	var hit := train_hit(p)
	if hit >= 0:
		if _put(c.item["kind"], hit):
			if from_home:
				c.position = home_pos(c)   # a fresh card pops up where this one came from
				c.scale = Vector2.ONE * 0.1
			else:
				_go_home(c)
		else:
			c.wobble = 0.4   # (the train is busy: back it goes)
			if not from_home:
				_go_home(c)
		return
	if _near_home(p):
		if not from_home:
			_go_home(c)
		return
	if from_home:
		# It leaves its home for the open table: its home gets a fresh one, so every kid always has every shape.
		var i := cards.find(c)
		var f := _new_card(Items.make(c.item["kind"]), home_pos(c))
		f.belt_angle = c.belt_angle
		f.scale = Vector2.ONE * 0.1
		f.target_scale = card_scale
		if not homes.is_empty():
			f.rotation = homes[int(c.belt_angle)][1]
			f.target_rot = f.rotation
		cards[i] = f
	_rest(c)


# ---------------------------------------------------------------- toys and taps

func station_pos() -> Vector2:
	return CENTRE + Vector2.from_angle(_decor_angle(STATION_SLOT)) * STATION_R


func tunnel_pos() -> Vector2:
	return CENTRE + Vector2.from_angle(TUNNEL_A) * TRACK_R


func _decor_angle(k: int) -> float:
	return k * TAU / 10.0 + 0.31


func _play_tap(p: Vector2) -> bool:
	if p.distance_to(engine_pos()) <= 70.0:
		toot_at = time
		Sfx.play("honk", 0.75)
		robot.look_at_pos = engine_pos()
		return true
	if toys.has("station") and p.distance_to(station_pos()) <= 78.0:
		bell_at = time
		Sfx.play("flag", 0.9)
		robot.look_at_pos = station_pos()
		if train in ["load", "full"] and next_i > 0:
			toot_at = time
			_unload()
		return true
	if toys.has("tunnel") and p.distance_to(tunnel_pos()) <= 80.0:
		echo_at = time
		Sfx.play("honk", 0.55)
		return true
	for i in next_i:
		if not wagons[i].is_empty() and p.distance_to(wagon_pos(i)) <= 56.0:
			wagons[i]["poke"] = time
			Sfx.play("poke", 1.1)
			return true
	return false


## The tunnel: the wagon inside it is hidden, and the robot guesses what's in it from the wagons before; a right
## guess pops a star as the wagon comes out.
func _step_peek() -> void:
	var under := -1
	if toys.has("tunnel") and train in ["load", "robot", "full"]:
		for i in next_i:
			if absf(angle_difference(wagon_angle(i), TUNNEL_A)) < PEEK:
				under = i
				break
	if under == peek_i:
		return
	if peek_i >= 0 and peek_i < next_i and peek_guess != "" and peek_guess == wagons[peek_i].get("kind", ""):
		peek_star_at = time
		Sfx.play("sparkle", 1.2)
	peek_i = under
	peek_guess = memory.predict(_context(under)) if under >= 0 else ""


# ---------------------------------------------------------------- play

func _play_step(delta: float) -> void:
	train_angle += TRAIN_SPEED * delta
	if homes.is_empty():
		ring_angle += RING_SPEED * delta
	for c in cards:
		if c.state == "belt":
			c.target_pos = home_pos(c)
			c.target_rot = facing(c.target_pos) if homes.is_empty() else homes[int(c.belt_angle)][1]
			c.target_scale = card_scale
	match train:
		"robot":
			if time - robot_at >= ROBOT_GAP:
				robot_at = time
				var k := memory.predict(_context(next_i))
				if k == "":
					k = deal[0]
				wagons[next_i] = {"kind": k, "by": "robot", "at": time}
				Sfx.play("plip", 1.0 + 0.06 * (next_i - robot_from))
				next_i += 1
				if next_i >= wagon_n:
					_train_full()
		"full":
			if time - full_at >= FULL_WAIT:
				_unload()
		"unload":
			var popped := mini(unload_n, int((time - unload_at) / UNLOAD_GAP) + 1)
			while unload_popped < popped:
				unload_popped += 1
				Sfx.play("pop", 0.9 + 0.04 * unload_popped)
			if time - unload_at >= unload_n * UNLOAD_GAP + UNLOAD_SECONDS:
				_after_unload()
	_step_peek()
	if cloud_pop >= 0.0:
		cloud_pop += delta
	var thinking := talk != null and talk.busy() and (talk._cur.get("thought", Callable()) as Callable).is_valid()
	cloud_vis = move_toward(cloud_vis, 0.0 if thinking else 1.0, delta * 3.0)
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading():
		_grow()


func _play_progress() -> bool:
	return grow > 0 or loads > 0


func _hand_ready() -> bool:
	return play == "play" and train in ["load", "full"]


func _tutorial_on() -> bool:
	return _hand_ready()


func _guide_taught() -> bool:
	return loads > 0 or grow > 0


## The hand: drag the shape the wish needs next onto the train (or onto the wagon that doesn't fit). The first time
## at once, then only after HINT_AFTER seconds with no step towards the wish.
func _tutorial_move() -> Dictionary:
	if _any_held() or (_guide_taught() and time - goal_at < HINT_AFTER):
		return {}
	var w := wish_want()
	if w.is_empty():
		return {}
	var to := wagon_pos(w["i"])
	var pick: Card = null
	for c in _grabbable():
		if c.item["kind"] == w["kind"] and (pick == null or c.position.distance_to(to) < pick.position.distance_to(to)):
			pick = c
	if pick == null:
		return {}
	return {"from": pick.position, "to": to, "card": pick, "carry": _tut_copy.bind(pick)}


# ---------------------------------------------------------------- pictures made early

func _shape_key(kind: String, r: float) -> String:
	return "play next shape %s %d" % [kind, int(r)]


func _shape_half(kind: String, r: float) -> Vector2:
	return Vector2.ONE * r * float(Things.KINDS[kind]["size"]) * 1.8


func _paint_shape(kind: String, r: float) -> void:
	Things.draw(cv, Things.plain(kind), Vector2.ZERO, r)


func _shape(kind: String, r: float, at: Vector2, rot: float, s := 1.0, alpha := 1.0) -> void:
	Stamp.draw(cv, _shape_key(kind, r), _shape_half(kind, r), _stamp_paint.bind(_paint_shape.bind(kind, r)), at, rot,
		Color(1, 1, 1, alpha), Vector2.ONE * s)


## Everything shown during play, made as the space opens: every shape (in wagons, bubbles and cards), the wagons, the
## engine, the bubbles, the toys in every look, and the wish cloud.
func _make_early() -> void:
	var pics := []
	var early: Array = []
	for k in Things.kinds("shapes"):
		for r in [SHAPE_R, BUBBLE_SHAPE_R]:
			pics.append([_shape_key(k, r), _shape_half(k, r), _paint_shape.bind(k, r)])
		var c := Card.new()
		c.item = Things.plain(k)
		early.append(c)
	for c in WAGON_COLS.size():
		pics.append(["next wagon %d" % c, Vector2(52, 46), _paint_wagon.bind(c)])
	pics.append(["next engine", Vector2(57, 61), _paint_engine])
	pics.append(["next star", Vector2(18, 18), _draw_star.bind(Vector2.ZERO, 15.0)])
	for unsure in [false, true]:
		pics.append(["next guess bubble %s" % unsure, Vector2(37, 40), _paint_guess_bubble.bind(unsure)])
	pics.append(["play next badge", Vector2(17, 17), _paint_badge])
	pics.append(["play next bell", Vector2(16, 22), _paint_bell])
	for l in PLAY_LOOKS.size():
		pics.append([_tunnel_key(l), TUNNEL_HALF + Vector2(6, 6), _paint_tunnel.bind(l)])
	early_pics(pics)
	early_cards(early)
	_make_early_wish()


func _make_early_wish() -> void:
	var pics := []
	for w in WISH_RIGHT + 1:
		pics.append([_wish_key(w), WishCloud.HALF, _paint_wish.bind(wish_pat.duplicate(), w)])
	early_pics(pics)


# ---------------------------------------------------------------- drawing

func _paint_scenery() -> void:
	var lk: Dictionary = PLAY_LOOKS[look_i]
	draw_table(lk["grass"])
	var items := _decor_list()
	for k in items.size():
		if k == STATION_SLOT and toys.has("station"):
			continue
		var p := CENTRE + Vector2.from_angle(_decor_angle(k)) * DECOR_R
		cv.draw_set_transform(p, facing(p), Vector2.ONE)
		Things.draw(cv, items[k], Vector2.ZERO, 33.0)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The platform ring the shapes wait on, right by the track.
	cv.draw_arc(CENTRE, RING_R, 0, TAU, 128, Color(0, 0, 0, 0.04), 118.0)
	cv.draw_arc(CENTRE, RING_R, 0, TAU, 128, lk["platform"], 110.0)
	_dashed_ring(RING_R - 50.0, Color(lk["bed"], 0.9), 3.0, 48)
	# The track: a gravel bed, rounded sleepers, two rails with a light top.
	cv.draw_arc(CENTRE, TRACK_R, 0, TAU, 160, lk["bed"], 100.0)
	for i in 60:
		var d := Vector2.from_angle(i * TAU / 60.0)
		cv.draw_line(CENTRE + d * (TRACK_R - 38), CENTRE + d * (TRACK_R + 38), Color("c9a67f"), 12.0)
		cv.draw_circle(CENTRE + d * (TRACK_R - 38), 6.0, Color("c9a67f"))
		cv.draw_circle(CENTRE + d * (TRACK_R + 38), 6.0, Color("c9a67f"))
	for side in [-1.0, 1.0]:
		cv.draw_arc(CENTRE, TRACK_R + side * 28.0, 0, TAU, 160, Color("8f7560"), 7.0)
		cv.draw_arc(CENTRE, TRACK_R + side * 28.0 - 1.5, 0, TAU, 160, Color("c2ad98"), 2.0)
	if toys.has("station"):
		var sp := station_pos()
		cv.draw_set_transform(sp, facing(sp), Vector2.ONE)
		_paint_station()
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _scenery_key() -> Array:
	return super() + [look_i, toys.has("station")]


func _decor_list() -> Array:
	if not _play_decor.has(look_i):
		var out := []
		for d in PLAY_LOOKS[look_i]["decor"]:
			out.append(Things.make(d[0], Color(d[1]) if d[1] != "" else Color(0, 0, 0, 0)))
		_play_decor[look_i] = out
	return _play_decor[look_i]


## The station, seen from above, upright for the nearest side (its platform towards the track): a platform with a
## yellow edge and a striped canopy, the building with its roof and a round clock. Still scenery; its bell is live.
func _paint_station() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-82, -46), Vector2(82, -46), Vector2(82, -18), Vector2(-82, -18)]), 6.0,
		Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-80, -48), Vector2(80, -48), Vector2(80, -20), Vector2(-80, -20)]), 6.0,
		Color("ece2d2"))
	cv.draw_line(Vector2(-76, -43), Vector2(76, -43), Color("f7d46b"), 4.0)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-52, -14), Vector2(56, -14), Vector2(56, 40), Vector2(-52, 40)]), 8.0,
		Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-54, -20), Vector2(54, -20), Vector2(54, 9), Vector2(-54, 9)]), 7.0,
		Color("e27d8c"))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-54, 7), Vector2(54, 7), Vector2(54, 36), Vector2(-54, 36)]), 7.0,
		Color("c9667a"))
	for x in [-36.0, -12.0, 12.0, 36.0]:   # roof tiles
		cv.draw_line(Vector2(x, -16), Vector2(x, 32), Color(1, 1, 1, 0.18), 3.0)
	for k in 5:   # the canopy over the platform
		var x0 := -40.0 + k * 16.0
		cv.draw_rect(Rect2(x0, -34, 16, 12), Color("fbf3e6") if k % 2 == 0 else Color("f6b48f"))
	cv.draw_circle(Vector2(0, 8), 11.0, Color("fffaf2"))   # the clock on the ridge
	cv.draw_arc(Vector2(0, 8), 11.0, 0, TAU, 20, Color("a8968a"), 2.0)
	cv.draw_line(Vector2(0, 8), Vector2(0, 1), Color("6b5a50"), 2.0)
	cv.draw_line(Vector2(0, 8), Vector2(5, 8), Color("6b5a50"), 2.0)
	cv.draw_line(Vector2(68, -20), Vector2(68, 14), WOOD, 5.0)   # the bell's post
	cv.draw_line(Vector2(60, -18), Vector2(76, -18), WOOD, 4.0)


func _paint_bell() -> void:
	var gold := Color("f2b632")
	cv.draw_circle(Vector2(0, -16), 4.0, WOOD)
	var pts := PackedVector2Array()
	for j in 13:
		var a := PI + j * PI / 12.0
		pts.append(Vector2(cos(a) * 11.0, -4.0 + sin(a) * 11.0))
	pts.append(Vector2(14, 10))
	pts.append(Vector2(-14, 10))
	cv.draw_colored_polygon(pts, gold)
	cv.draw_line(Vector2(-15, 10), Vector2(15, 10), gold.darkened(0.15), 4.0)
	cv.draw_circle(Vector2(0, 15), 4.0, gold.darkened(0.25))
	cv.draw_line(Vector2(-6, -8), Vector2(-8, 5), Color(1, 1, 1, 0.5), 3.0)


func _tunnel_key(l: int) -> String:
	return "play next tunnel %d" % l


## The tunnel, seen from above: a grassy hill over the track with stone mouths where the rails go in and out.
func _paint_tunnel(l: int) -> void:
	var hill: Color = PLAY_LOOKS[l]["hill"]
	var pts := PackedVector2Array()
	for j in 32:
		var a := j * TAU / 32.0
		pts.append(Vector2(cos(a) * 70.0, sin(a) * 62.0))
	cv.draw_colored_polygon(pts, Color(0, 0, 0, 0.07))
	for j in 32:
		pts[j] = pts[j] * 0.96 + Vector2(0, -3)
	cv.draw_colored_polygon(pts, hill)
	for j in 32:
		pts[j] = pts[j] * 0.62 + Vector2(-6, -8)
	cv.draw_colored_polygon(pts, hill.lightened(0.18))
	for side in [-1.0, 1.0]:   # the stone mouths
		var x: float = side * 70.0
		Things._soft_poly(cv, PackedVector2Array([Vector2(x - 12, -42), Vector2(x + 12, -42), Vector2(x + 12, 42),
			Vector2(x - 12, 42)]), 6.0, Color("bda98f"))
		Things._soft_poly(cv, PackedVector2Array([Vector2(x - 6, -31), Vector2(x + 6, -31), Vector2(x + 6, 31),
			Vector2(x - 6, 31)]), 4.0, Color("5a4a40"))
		for y in [-36.0, 36.0]:
			cv.draw_circle(Vector2(x, y), 4.0, Color("d6c6b0"))
	for f in [[Vector2(-28, -18), 11.0], [Vector2(24, -24), 9.0], [Vector2(20, 22), 12.0]]:   # little bushes on top
		cv.draw_circle(f[0] + Vector2(0, 3), f[1], Color(0, 0, 0, 0.06))
		cv.draw_circle(f[0], f[1], hill.darkened(0.14))
		cv.draw_circle(f[0] + Vector2(-f[1] * 0.3, -f[1] * 0.3), f[1] * 0.35, hill.lightened(0.1))


func _paint_badge() -> void:
	cv.draw_circle(Vector2(0, 2), 15.5, Color(0, 0, 0, 0.08))
	cv.draw_circle(Vector2.ZERO, 15.0, Robot.PEACH)
	Mascots._rrect(cv, Rect2(Vector2(-10, -7), Vector2(20, 13)), 4.0, Robot.SCREEN)
	for sx in [-4.5, 4.5]:
		cv.draw_circle(Vector2(sx, -1.0), 2.5, Robot.GLOW)


func _wish_key(w: int) -> String:
	return "play next wish %s %d" % ["-".join(wish_pat), w]


## The robot's wish (WishCloud): its pattern, a row of shapes on a rail, with a dot for each right finish.
func _paint_wish(pat: Array, w: int) -> void:
	WishCloud.paint(cv, _wish_picture.bind(pat), w, WISH_RIGHT)


func _wish_picture(ci: CanvasItem, at: Vector2, _r: float, pat: Array) -> void:
	var gap := 21.0
	var c := at + Vector2(0, 5)
	var half := gap * WISH_SHOW / 2.0
	ci.draw_line(c + Vector2(-half, 13), c + Vector2(half, 13), Color("c2ad98"), 3.0)
	for i in WISH_SHOW:
		Things.draw(ci, Things.plain(pat[i % pat.size()]), c + Vector2((i - (WISH_SHOW - 1) / 2.0) * gap, 0), 10.5)


func _draw() -> void:
	make_early_pics()
	_draw_rails_joins()
	for i in wagon_n:
		_draw_play_wagon(i)
	_draw_play_engine()
	if toys.has("station"):
		var sp := station_pos()
		var rot := facing(sp)
		var k := clampf((time - bell_at) / 1.2, 0.0, 1.0)
		var swing := sin(k * TAU * 2.0) * 0.45 * (1.0 - k)
		stamp_xf("play next bell", Vector2(16, 22), _paint_bell, sp + Vector2(68, -12).rotated(rot), rot + swing)
	if toys.has("tunnel"):
		var k := clampf((time - echo_at) / 0.5, 0.0, 1.0)
		var s := 1.0 + 0.05 * sin(k * PI)
		var pop := clampf((time - float(toys["tunnel"])) / 0.6, 0.0, 1.0)
		s *= minf(1.0, pop * 3.0) * (1.0 + 0.2 * sin(pop * PI))
		if s > 0.01:
			Stamp.draw(cv, _tunnel_key(look_i), TUNNEL_HALF + Vector2(6, 6), _stamp_paint.bind(_paint_tunnel.bind(look_i)),
				tunnel_pos(), TUNNEL_A - PI / 2.0, Color.WHITE, Vector2.ONE * s)
	draw_ripples()


## stamp() with a size (a stamp's picture shown bigger or smaller makes no new picture).
func stamp_xf(key: String, half: Vector2, fn: Callable, at: Vector2, rot := 0.0, s := 1.0, alpha := 1.0) -> void:
	Stamp.draw(cv, key, half, _stamp_paint.bind(fn), at, rot, Color(1, 1, 1, alpha), Vector2.ONE * s)


var _join_pts := PackedVector2Array()
var _join_n := -1


## The little bars between the wagons: one draw, made once per train length, turned with the train.
func _draw_rails_joins() -> void:
	if _join_n != wagon_n:
		_join_n = wagon_n
		_join_pts = PackedVector2Array()
		var half := spacing() * 0.5
		for i in wagon_n:
			var a := -(i + 1) * spacing() + half
			for k in 5:
				_join_pts.append(Vector2.from_angle(a - 0.06 + 0.024 * k) * TRACK_R)
				_join_pts.append(Vector2.from_angle(a - 0.06 + 0.024 * (k + 1)) * TRACK_R)
	cv.draw_set_transform(CENTRE, train_angle, Vector2.ONE)
	cv.draw_multiline(_join_pts, IRON, 6.0)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_play_wagon(i: int) -> void:
	var p := wagon_pos(i)
	var s := 1.0
	if toys.has("long") and i >= WAGONS_START:   # the new wagons pop on
		var k := clampf((time - float(toys["long"])) / 0.6, 0.0, 1.0)
		s = minf(1.0, k * 3.0) * (1.0 + 0.2 * sin(k * PI))
		if s <= 0.01:
			return
	var c := i % WAGON_COLS.size()
	stamp_xf("next wagon %d" % c, Vector2(52, 46), _paint_wagon.bind(c), p, (p - CENTRE).angle(), s)
	var w: Dictionary = wagons[i] if i < wagons.size() else {}
	var up := facing(p)
	if w.is_empty():
		if i == next_i and train == "load":
			cv.draw_arc(p, 40.0 + 3.0 * sin(time * 3.0), 0, TAU, 32, Color("eeb050"), 4.0)
		return
	var age: float = time - float(w["at"])
	if w["by"] == "robot" and age < FLY_SECONDS:
		return   # (still flying out from the robot: drawn over the cards)
	if train == "unload" and i < unload_n:
		var k := (time - unload_at - i * UNLOAD_GAP) / UNLOAD_SECONDS
		if k >= 0.0:
			if k >= 1.0:
				return
			var e := k * k * (3.0 - 2.0 * k)
			var to: Vector2 = unload_to if unload_to != Vector2.INF else p + (p - CENTRE).normalized() * 70.0
			_shape(w["kind"], SHAPE_R, p.lerp(to, e), up, 1.0 + 0.3 * sin(k * PI) - 0.5 * e, 1.0 - e * e)
			return
	var pop := clampf(age / POP_IN, 0.0, 1.0)
	var size := 1.0 + 0.3 * sin(pop * PI)
	var poke := clampf((time - float(w.get("poke", -10.0))) / 0.5, 0.0, 1.0)
	var turn := sin(poke * TAU * 1.5) * 0.25 * (1.0 - poke)
	_shape(w["kind"], SHAPE_R, p, up + turn, size)
	var inward := (CENTRE - p).normalized()
	if i in stars:
		stamp("next star", Vector2(18, 18), _draw_star.bind(Vector2.ZERO, 15.0), p + inward * 58.0)
	if w["by"] == "robot":
		stamp("play next badge", Vector2(17, 17), _paint_badge, p - inward * 54.0, up)


func _draw_play_engine() -> void:
	var p := engine_pos()
	var rot := (p - CENTRE).angle()
	stamp("next engine", Vector2(57, 61), _paint_engine, p, rot)
	cv.draw_set_transform(p, rot, Vector2.ONE)
	var tooting := clampf((time - toot_at) / 1.4, 0.0, 1.0)
	for k in 3:   # soft puffs drifting back from the chimney; bigger for a moment after a toot
		var f := fmod(time * 0.22 + k / 3.0, 1.0)
		var big := 1.0 + 0.6 * (1.0 - tooting)
		cv.draw_circle(Vector2(5.0 * sin(f * 3.0), 32.0 - 95.0 * f), (9.0 + 12.0 * f) * big, Color(1, 1, 1, 0.5 * (1.0 - f)))
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Over the cards: the robot's shapes flying out to its wagons, its guess bubbles, and its wish cloud.
func _draw_overlay() -> void:
	cv = overlay
	for i in mini(next_i, wagons.size()):
		var w: Dictionary = wagons[i]
		if w.is_empty() or w["by"] != "robot":
			continue
		var age: float = time - float(w["at"])
		if age < 0.0 or age >= FLY_SECONDS:
			continue
		var k := age / FLY_SECONDS
		var e := k * k * (3.0 - 2.0 * k)
		var p := wagon_pos(i)
		_shape(w["kind"], SHAPE_R, CENTRE.lerp(p, e), facing(p), 0.6 + 0.4 * e)
	if train == "load" and next_i < wagon_n:
		_draw_bubble(wagon_angle(next_i), guess)
	if peek_i >= 0:
		_draw_bubble(TUNNEL_A, peek_guess)
	var star_k := (time - peek_star_at) / 0.8
	if star_k >= 0.0 and star_k < 1.0:
		var sp := CENTRE + Vector2.from_angle(TUNNEL_A - 0.22) * TRACK_R
		stamp_xf("next star", Vector2(18, 18), _draw_star.bind(Vector2.ZERO, 15.0), sp + Vector2(0, -30.0 * star_k), 0.0,
			1.0 + 0.4 * sin(star_k * PI), 1.0 - star_k * star_k)
	_draw_wish_cloud()
	cv = self


## A guess bubble just outside the track at angle `a`: the shape the robot thinks is there, or a "?", and its face.
func _draw_bubble(a: float, kind: String) -> void:
	var b := CENTRE + Vector2.from_angle(a) * BUBBLE_R
	var up := facing(b)
	stamp("next guess bubble %s" % (kind == ""), Vector2(37, 40), _paint_guess_bubble.bind(kind == ""), b, up)
	if kind != "":
		_shape(kind, BUBBLE_SHAPE_R, b, up)
	stamp("play next badge", Vector2(17, 17), _paint_badge, b + Vector2(-30, 26).rotated(up), up)


func _draw_wish_cloud() -> void:
	var dir := Vector2.from_angle(cloud_a)
	var at := CENTRE + dir * (CLOUD_R + WishCloud.bob(time))
	var rot := cloud_a + PI / 2.0
	if play == "play" and cloud_pop < 0.0:
		if cloud_vis > 0.0:
			Stamp.draw(cv, _wish_key(wish), WishCloud.HALF, _stamp_paint.bind(_paint_wish.bind(wish_pat.duplicate(), wish)),
				at, rot, Color(1, 1, 1, cloud_vis), Vector2.ONE * CLOUD_SCALE)
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():   # the wish came true: the cloud swells and fades
		Stamp.draw(cv, _wish_key(WISH_RIGHT), WishCloud.HALF,
			_stamp_paint.bind(_paint_wish.bind(wish_pat.duplicate(), WISH_RIGHT)), at, rot, Color(1, 1, 1, sw[1]),
			Vector2.ONE * CLOUD_SCALE * sw[0])


func _process(delta: float) -> void:
	if hand != null and hand.move.has("card") and not is_instance_valid(hand.move["card"]):
		hand.set_move({})   # (its card went home: tutorial_hand would read the freed card every frame)
	super(delta)
	if overlay != null:
		overlay.queue_redraw()
