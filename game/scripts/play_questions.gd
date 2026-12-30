extends "res://scripts/game_questions.gd"
## World 8, "Rock pool" (yes/no questions: decision trees), as a play space (docs/PLAY-SPACES.md; the user, 30 Dec
## 2026: every world "like sandbox but with tasks that is like up for the user to figureout with a little guide").
##
## No levels and nothing to finish. The rock pool flows from the first second:
##   Play:   sea animals swim out of the cave, one after another, along the channels. At each fork the question stone
##           on it decides: a yes goes the tick way, a no the cross way. A fork with no stone yet: the animals wait
##           there. Kids may drop a question stone on a fork at any time (the animals take its ways at once), or lift
##           any animal and put it in a pool themselves. An animal in the pool that wants it lives there; in another
##           pool it says "?" and hops out.
##   AI:     the robot watches who lives in which pool (its examples) and finds, by itself, the question that splits
##           them at each fork that has no kid's stone (it tries every question, keeps the one that fits its examples
##           best) and puts its own stone there (a stone with a blue rim and a little bulb). With few examples it may
##           pick a question that sends a new animal the wrong way: the animal says "?" by the wrong pool; kids carry it
##           home (or after LOST_SECONDS it hops home by itself), the robot sees one more example and picks again.
##           A kid's stone that sent two animals the wrong way rolls back home, and the robot may fill the fork.
##   Wish:   the robot's thought cloud shows the animals of this wish, each wanting its own pool ("help them home"),
##           and a dot per pool. Each pool fills (its HOME_EACH little dots on the rim) as animals swim home into it
##           through the forks; every pool full: the wish comes true.
##   Grows:  each wish done, the tide changes look (morning, midday, golden afternoon, evening, moonlit night, pink
##           sunrise), a new wish comes with other animals and other questions that work, the tree grows (1 fork and
##           2 pools, then 2 forks and 3 pools, then 3 forks and 4 pools, then a mix, left or right handed), and the first
##           three times something new comes: a bubble clam (bubbles to pop; tap the clam and it puffs some), a little
##           boat (drag it about, tap it: toot), a lighthouse on the rocks (tap it: its light sweeps slowly round).
## Never stuck: the animals each pool wants keep coming out of the cave, the kids' stones that work are always there
## (dealt again with every wish), a wrong robot learns, a wrong kid's stone gives way, so every wish can come true.
## The hand shows lifting the first waiting animal into its pool, then hints only after HINT_AFTER quiet seconds.

const TALK_KEY := "play_questions"
const LINES := {
	"goal": [
		{"en": "Which question splits them?", "ms": "Soalan mana yang asingkan mereka?", "zh": "哪个问题能分开它们？"},
		{"en": "Where does the {a} live?", "ms": "{a} tinggal di mana?", "zh": "{a}住在哪里？"},
		{"en": "Can you show me who lives where?", "ms": "Boleh kamu tunjuk siapa tinggal di mana?", "zh": "你能告诉我谁住在哪里吗？"}],
	"lesson": [
		{"en": "Now I know. Yes or no sorts them.", "ms": "Sekarang saya tahu. Ya atau tidak asingkan mereka.", "zh": "现在我知道了，是或否能分开它们。"},
		{"en": "Now I know which question splits them.", "ms": "Sekarang saya tahu soalan yang asingkan mereka.", "zh": "现在我知道哪个问题能分开它们了。"},
		{"en": "Now I know. Your examples showed me.", "ms": "Sekarang saya tahu. Contoh kamu tunjuk saya.", "zh": "现在我知道了，是你的例子教我的。"}],
}
const HOME_EACH := 2           # animals that swim home into a pool to fill it
const FLOW_GAP := 2.0          # seconds between animals coming out of the cave
const SWIM := 260.0            # px per second
const SWIM_SCALE := 0.85
const LOST_SECONDS := 5.0      # an animal in the wrong pool hops home by itself after this long
const KID_WRONGS := 2          # a kid's stone that sent this many the wrong way rolls home
const THINK_SECONDS := 0.9
const CHEER_SECONDS := 2.6
const HINT_AFTER := 20.0
const TOY_ORDER: Array[String] = ["bubbles", "boat", "lighthouse"]
const TOY_R := {"bubbles": 44.0, "boat": 52.0, "lighthouse": 40.0}
const BUBBLE_MAX := 6
const BUBBLE_LIFE := 9.0
const BEAM_SPEED := 0.45       # radians per second: a slow sweep
const CLOUD_SOLO := Vector2(390, 340)
const CLOUD_TEAM := Vector2(355, 295)
## The looks of the tide, one per wish (then round again).
const LOOKS_PLAY := [
	{"water": Color("d4ecee"), "deep": Color("c3e3e8"), "sand": Color("f1e3c6"), "rock": Color("b9aa9a")},   # morning
	{"water": Color("d0eef0"), "deep": Color("b9e2e8"), "sand": Color("f5e6c2"), "rock": Color("c2ae96")},   # midday
	{"water": Color("d3ede6"), "deep": Color("bfe3da"), "sand": Color("f6e0bd"), "rock": Color("c4a98c")},   # golden
	{"water": Color("d6e3ef"), "deep": Color("c5d6e8"), "sand": Color("e8dccb"), "rock": Color("a99f9a")},   # evening
	{"water": Color("cbd7ea"), "deep": Color("b7c6e0"), "sand": Color("dcd6d0"), "rock": Color("9d97a3")},   # night
	{"water": Color("dde9ee"), "deep": Color("cfdfe8"), "sand": Color("f6dccf"), "rock": Color("c4a49a")},   # sunrise
]

var grow := 0
var play := "play"             # "play", or "cheer" while a wish comes true
var wish_kinds: Array = []     # the animal each pool wants, in pool order
var wish_need := {}            # fork id -> a question that works there (the kids' stones include these)
var arrivals: Array[int] = []  # animals that swam home into each pool
var residents: Array[int] = [] # animals living in each pool (swum or carried): the robot's examples
var by_robot := {}             # the robot's own stones -> true
var stone_wrongs := {}         # a kid's stone -> animals it sent the wrong way since it was put on
var animals: Array = []        # {c, kind, state (swim/wait/lost/back/held/hop), path, next, via, t, rest}
var bag: Array = []            # the animals still to come out of the cave, in order
var flow_at := 0.0
var think_left := -1.0
var think_check := 0.0
var q_order: Array = []        # this wish's order the robot tries questions in (ties go to the first)
var last_kinds: Array = []
var last_need: Array = []
var forks_n := 1
var mirror := false
var toys := {}                 # name -> {pos, rot, in}
var bubble_list: Array = []    # {pos, vel, t, ph}
var puff_t := 1.0
var clam_open := 0.0
var beam_on := false
var beam_a := 0.0
var boat: Card = null
var cloud_pop := -1.0
var _visit_pics := false


## A swimming sea animal: just the animal (no card), one picture per kind, and a "?" while it is lost.
class AnimalCard extends Card:
	const HALF := Vector2(46, 46)

	func _draw() -> void:
		var stretch := Vector2.ONE
		if _squish > 0.0:
			var k := 1.0 - _squish / SQUISH_SECONDS
			var f := sin(k * TAU) * 0.13 * _squish_amount * (1.0 - k)
			stretch = Vector2(1.0 + f, 1.0 - f)
		if _spin > 0.0:
			_draw_pop_stars()
		var kind: String = item["kind"]
		Stamp.draw(self, key(kind), HALF, paint.bind(kind), Vector2.ZERO, 0.0, Color.WHITE, stretch)
		if question:
			Stamp.draw(self, "rockpool ask", Vector2(16, 16), paint_ask, Vector2(30, -30))

	static func key(kind: String) -> String:
		return "rockpool animal " + kind

	static func paint(ci: CanvasItem, kind: String) -> void:
		ci.draw_circle(Vector2(0, 8), 30.0, Color(0, 0, 0, 0.07))
		Items.draw(ci, Things.plain(kind), Vector2.ZERO, 32.0)

	static func paint_ask(ci: CanvasItem) -> void:
		ci.draw_circle(Vector2(0, 2), 13.0, Color(0, 0, 0, 0.06))
		ci.draw_circle(Vector2.ZERO, 13.0, Color("eeb050"))
		ci.draw_string(ThemeDB.fallback_font, Vector2(-11, 8), "?", HORIZONTAL_ALIGNMENT_CENTER, 22, 22, Color.WHITE)


## The little boat: drag it anywhere on the water; a quick tap toots.
class Boat extends "res://scripts/piece.gd":
	func toy_poke() -> String:
		if tweened or not is_inside_tree():
			return ""
		squish(1.2)
		wobble = 0.4
		Sfx.play("honk", 0.8)
		return "boat"


# ---------------------------------------------------------------- start, wishes, growing

func restart() -> void:
	TalkLines.add(TALK_KEY, LINES)
	round_id += 1
	for t in touches.values():
		t["card"] = null
	level_no = 1
	top = false
	stage = "play"
	robot.z_index = 1   # the animals swim under it
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	phase_time = 0.0
	grow = 0
	look = 0
	play = "play"
	cloud_pop = -1.0
	last_kinds = []
	last_need = []
	toys.clear()
	bubble_list.clear()
	beam_on = false
	clam_open = 0.0
	if boat != null and is_instance_valid(boat):
		boat.queue_free()
	boat = null
	_clear_animals()
	_new_wish()
	if not _visit_pics:
		_visit_pics = true
		_early_visit()
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


func _start_level(_n: int) -> void:
	pass   # (no levels: restart and _grow set the pool up)


func _talk_start() -> void:
	pass


## The next wish: how many forks, which way round, which animals (other ones than last time, needing other questions
## where it can), the kids' stones (the ones that work and two more), and the animals' order out of the cave.
func _new_wish() -> void:
	forks_n = [1, 2, 3][grow] if grow < 3 else (2 if randf() < 0.35 else 3)
	mirror = randf() < 0.5
	var pick := _pick_animals(forks_n)
	wish_kinds = pick[0]
	wish_need = pick[1]
	_build_tree()
	arrivals.clear()
	residents.clear()
	for i in pools.size():
		arrivals.append(0)
		residents.append(0)
	q_order = QUESTIONS.duplicate()
	q_order.shuffle()
	stone_wrongs.clear()
	_make_stones()
	bag.clear()
	flow_at = time + 0.6
	think_left = -1.0
	_marks_sig = null
	_ring_sig = null
	last_kinds = wish_kinds.duplicate()
	last_need = wish_need.values()
	last_need.sort()
	var pics := []
	for w in pools.size() + 1:
		pics.append([_wish_key(w), WishCloud.HALF, _paint_wish.bind(wish_kinds.duplicate(), w)])
	early_pics(pics)


## Animals for n forks (n + 1 pools) that the questions can sort with no flipped stone, and a question for each fork.
## Each pick is scored: new animals and a new set of questions win.
func _pick_animals(n: int) -> Array:
	var pool := clear_kinds()
	var best: Array = []
	var best_score := -INF
	for t in 600:
		pool.shuffle()
		var pick: Array = pool.slice(0, n + 1)
		var ways := ways_for(pick, n)
		if ways.is_empty():
			continue
		var need := {}
		for id in ways:
			need[id] = ways[id][randi() % ways[id].size()]
		var qs: Array = need.values()
		qs.sort()
		var score := randf()
		for k in pick:
			if not k in last_kinds:
				score += 1.0
		if qs != last_need:
			score += 2.0
		if score > best_score:
			best_score = score
			best = [pick, need]
	if best.is_empty():
		var fall: Array = random_pools(mini(n, 2))
		best = [fall, ways_for(fall, mini(n, 2))]
		for id in best[1]:
			best[1][id] = best[1][id][0]
	return best


## Which pools each fork splits (pool numbers on its yes side, then its no side), by number of forks.
const SPLITS := {1: {"root": [[0], [1]]}, 2: {"root": [[0], [1, 2]], "b": [[1], [2]]},
	3: {"root": [[0, 1], [2, 3]], "a": [[0], [1]], "b": [[2], [3]]}}


## For these animals in pool order: fork id -> every question that sends its yes side the tick way and its no side
## the cross way; {} if some fork has none.
static func ways_for(pick: Array, n: int) -> Dictionary:
	var out := {}
	for id in SPLITS[n]:
		var ys: Array = SPLITS[n][id][0].map(func(i): return pick[i])
		var ns: Array = SPLITS[n][id][1].map(func(i): return pick[i])
		var qs := []
		for q in QUESTIONS:
			if ys.all(func(k): return answer(k, q)) and ns.all(func(k): return not answer(k, q)):
				qs.append(q)
		if qs.is_empty():
			return {}
		out[id] = qs
	return out


func _build_tree() -> void:
	forks.clear()
	var team_geo := Players.count > 1
	cave = CAVE_TEAM if team_geo else CAVE
	var lv: Dictionary = LEVELS[forks_n]
	for id in lv["forks"]:
		var f: Array = lv["forks"][id]
		var at: Vector2 = LEVELS_TEAM[forks_n]["forks"][id] if team_geo else f[0]
		if mirror:
			at.x = 2.0 * CENTRE.x - at.x
		forks[id] = {"pos": at, "yes": f[1], "no": f[2], "stone": null, "flip": false}
	pools = []
	for i in lv["pools"].size():
		var at: Vector2 = LEVELS_TEAM[forks_n]["pools"][i] if team_geo else lv["pools"][i][0]
		if mirror:
			at.x = 2.0 * CENTRE.x - at.x
		pools.append([at, wish_kinds[i]])


## The kids' stones for this wish: one that works for each fork, and two others, shuffled; with one kid in the tray
## at the bottom, with more each kid's share in a row at the water's edge in front of them.
func _make_stones() -> void:
	for s in stones:
		s.queue_free()
	stones.clear()
	by_robot.clear()
	resting.clear()
	rest_at.clear()
	home_rot.clear()
	seat_of_piece.clear()
	var qs: Array = wish_need.values()
	var others: Array = QUESTIONS.filter(func(q): return not q in qs)
	others.shuffle()
	qs.append_array(others.slice(0, 2))
	qs.shuffle()
	var homes: Array[Vector2] = []
	var rots: Array[float] = []
	if Players.count == 1:
		for i in qs.size():
			homes.append(CENTRE + Vector2.from_angle(PI / 2.0 + (i - (qs.size() - 1) / 2.0) * 0.27) * TRAY_R)
			rots.append(0.0)
	else:
		var share := Players.share(qs.size())
		for seat in Players.count:
			var spots := row_spots(seat, share[seat], 1)
			for j in share[seat]:
				homes.append(spots[j])
				rots.append(Players.facing(seat))
	for i in qs.size():
		var s := PieceScript.new()
		s.kind = qs[i]
		s.painter = _paint_stone
		s.look = _stone_look
		s.slot = -1
		s.home = homes[i]
		s.position = homes[i]
		s.rotation = rots[i]
		home_rot[s] = rots[i]
		seat_of_piece[s] = Players.seat_of(homes[i])
		add_child(s)
		stones.append(s)


func _clear_animals() -> void:
	for a in animals:
		if is_instance_valid(a["c"]):
			a["c"].queue_free()
	animals.clear()


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	think_left = -1.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	talk_lesson(TALK_KEY, _talk_thought())


## The wish came true: everyone swims off, the tide changes, the tree grows, a new toy (the first three times),
## and the next wish.
func _grow() -> void:
	grow += 1
	look = grow % LOOKS_PLAY.size()
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	for a in animals:
		var c: Card = a["c"]
		if is_instance_valid(c):
			c.tweened = true
			var tw := create_tween()
			tw.tween_property(c, "scale", Vector2.ZERO, 0.4)
			tw.tween_callback(c.queue_free)
	animals.clear()
	_new_wish()
	_place_toys()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


func _talk_names() -> Dictionary:
	return {"a": wish_kinds[0]} if not wish_kinds.is_empty() else {}


func _look() -> Dictionary:
	return LOOKS_PLAY[look % LOOKS_PLAY.size()]


func cloud_at() -> Vector2:
	return CLOUD_TEAM if Players.count > 1 else CLOUD_SOLO


func _scenery_key() -> Array:
	var sig := [grow, forks_n, mirror]
	for t in toys:
		sig.append(t)
	return super() + sig


## The dips where the kids' stones wait (drawn in the scenery).
func _dips() -> Array:
	var out := []
	for s in stones:
		if by_robot.has(s):
			continue
		out.append([s.home, 46.0, Color(TEAL, 0.14)])
		out.append([s.home, 42.0, Color(1, 1, 1, 0.3)])
	return out


func basket_at(_p: Vector2) -> int:
	return -1   # (no baskets: the pools are the level's own)


# ---------------------------------------------------------------- the animals

func _in_water() -> int:
	return animals.filter(func(a): return a["state"] != "hop").size()


func _release_animal() -> void:
	if bag.is_empty():
		for p in pools.size():
			if arrivals[p] < HOME_EACH:
				bag.append_array([pools[p][1], pools[p][1]])
		bag.shuffle()
	if bag.is_empty():
		return
	var kind: String = bag.pop_back()
	var c := AnimalCard.new()
	c.item = Items.make(kind)
	c.position = cave
	c.target_pos = cave
	c.scale = Vector2.ONE * 0.2
	c.target_scale = SWIM_SCALE
	c.snap_rotation(Players.facing(Players.seat_of(cave)))
	add_child(c)
	animals.append({"c": c, "kind": kind, "state": "swim", "pos": cave, "path": [forks["root"]["pos"]], "next": "root",
		"via": [], "t": 0.0, "rest": cave})


func _info(c: Card) -> Variant:
	for a in animals:
		if a["c"] == c:
			return a
	return null


func pool_of(kind: String) -> int:
	for i in pools.size():
		if pools[i][1] == kind:
			return i
	return -1


## The stone deciding at a fork now (none while a kid holds it up).
func _fork_stone(id: String) -> Variant:
	var st = forks[id]["stone"]
	if st == null or not is_instance_valid(st) or st.state == "held":
		return null
	return st


func _fork_of(s: Card) -> String:
	for id in forks:
		if forks[id]["stone"] == s:
			return id
	return ""


func _parent(id: String) -> String:
	for k in forks:
		if forks[k]["yes"] is String and forks[k]["yes"] == id or forks[k]["no"] is String and forks[k]["no"] == id:
			return k
	return ""


func in_subtree(node, p: int) -> bool:
	if node is int:
		return node == p
	return in_subtree(forks[node]["yes"], p) or in_subtree(forks[node]["no"], p)


## Where the k-th animal waiting at a fork floats: back along the channel it came in by, then beside it.
func wait_pos(id: String, k: int) -> Vector2:
	var f: Vector2 = forks[id]["pos"]
	var par := _parent(id)
	var from: Vector2 = cave if id == "root" else forks[par]["pos"]
	var dir := (from - f).normalized()
	var length := from.distance_to(f)
	var start := Robot.BODY_R + 46.0 if id == "root" else 64.0
	var far := length - (60.0 if id == "root" or par != "root" else Robot.BODY_R + 40.0)
	var room := maxi(1, int((far - start) / 58.0) + 1)
	var side := dir.orthogonal()
	if side.dot(stone_pos(id) - f) > 0.0:
		side = -side
	return f + dir * (start + 58.0 * (k % room)) + side * 54.0 * (k / room)


func _step_animals(delta: float) -> void:
	var waiting := {}
	for a in animals.duplicate():
		var c: Card = a["c"]
		if not is_instance_valid(c):
			animals.erase(a)
			continue
		var p := c.position
		if p.distance_to(CENTRE) > 130.0:
			c.target_rot = Players.facing(Players.seat_of(p))
		match a["state"]:
			"swim":
				var target: Vector2 = a["path"][0]
				var pos: Vector2 = (a["pos"] as Vector2).move_toward(target, SWIM * delta)
				a["pos"] = pos
				c.target_pos = pos
				c.follow = 30.0
				if pos.distance_to(target) < 0.5:
					a["path"].pop_front()
					if a["path"].is_empty():
						_arrive(a)
			"wait":
				var id: String = a["next"]
				if _fork_stone(id) != null:
					a["state"] = "swim"
					a["pos"] = c.position
					a["path"] = [forks[id]["pos"]]
				else:
					var k: int = waiting.get(id, 0)
					waiting[id] = k + 1
					c.target_pos = wait_pos(id, k)
					c.follow = 4.0
			"lost":
				a["t"] += delta
				c.target_pos = a["rest"]
				c.follow = 6.0
				if a["t"] >= LOST_SECONDS:
					_hop_home(a)
			"back":
				c.target_pos = cave
				c.follow = 3.0
				if c.position.distance_to(cave) < 12.0:
					a["state"] = "swim"
					a["pos"] = c.position
					a["path"] = [forks["root"]["pos"]]
					a["next"] = "root"
					a["via"] = []


func _arrive(a: Dictionary) -> void:
	var nx = a["next"]
	if nx is String:
		var st = _fork_stone(nx)
		if st == null:
			a["state"] = "wait"
			return
		var f: Dictionary = forks[nx]
		var yes: bool = answer(a["kind"], st.kind) != f["flip"]
		var child = f["yes"] if yes else f["no"]
		a["via"].append([nx, child, st])
		a["path"] = [child_pos(child)]
		a["next"] = child
		st.squish(0.5)
		Sfx.play("tink", 1.15 if yes else 0.9)
		return
	if pools[nx][1] == a["kind"]:
		_home(a, nx, true)
	else:
		_lost(a, nx, true)


## An animal reaches the pool that wants it: it lives there now (an example the robot sees). Swum there through the
## forks, it fills a dot on the pool's rim; all full, the wish comes true.
func _home(a: Dictionary, p: int, swum: bool) -> void:
	animals.erase(a)
	residents[p] += 1
	var c: Card = a["c"]
	if is_instance_valid(c):
		c.question = false
		c.tweened = true
		c.state = "flying"
		var tw := create_tween().set_parallel()
		tw.tween_property(c, "position", pools[p][0], 0.3)
		tw.tween_property(c, "scale", Vector2.ONE * 0.3, 0.35)
		tw.chain().tween_callback(c.queue_free)
	goal_at = time
	robot.look_at_pos = pools[p][0]
	if swum and play == "play":
		arrivals[p] += 1
		Sfx.play("splash", 1.1)
		if arrivals[p] == HOME_EACH:
			Sfx.play("happy", 1.1)
		if range(pools.size()).all(func(i): return arrivals[i] >= HOME_EACH):
			_cheer()
			return
	else:
		Sfx.play("plip")
		robot.set_mood("happy", 0.5)
	_learn_soon()


## An animal in a pool that doesn't want it: "?", it hops out beside the pool and waits to be carried home. Sent there
## by a kid's stone, that stone counts a wrong way (KID_WRONGS and it rolls home).
func _lost(a: Dictionary, p: int, swum: bool) -> void:
	var c: Card = a["c"]
	var via: Array = a["via"]
	a["state"] = "lost"
	a["t"] = 0.0
	a["via"] = []
	c.question = true
	var out: Vector2 = pools[p][0] + (CENTRE - pools[p][0]).normalized() * (POOL_R + 44.0)
	var q = rest_spot(out, 34.0, c)
	a["rest"] = q if q != null else out
	robot.set_mood("oops", 0.6)
	if not swum:
		return
	var rp := pool_of(a["kind"])
	for v in via:
		if in_subtree(v[1], rp):
			continue
		var st = v[2]
		if is_instance_valid(st) and forks[v[0]]["stone"] == st and not by_robot.has(st):
			stone_wrongs[st] = stone_wrongs.get(st, 0) + 1
			if stone_wrongs[st] >= KID_WRONGS:
				forks[v[0]]["stone"] = null
				st.slot = -1
				st.wobble = 0.5
				stone_wrongs.erase(st)
				Sfx.play("back")
				_learn_soon()
		break


## Nobody carried it home: it looks round and hops over the rocks into the pool that wants it (the robot sees that
## too).
func _hop_home(a: Dictionary) -> void:
	var rp := pool_of(a["kind"])
	var c: Card = a["c"]
	a["state"] = "hop"
	c.question = false
	c.tweened = true
	c.state = "flying"
	var from := c.position
	var to: Vector2 = pools[rp][0]
	Sfx.play("boop", 1.2)
	var rid := round_id
	var tw := create_tween()
	var arc := func(k: float) -> void:
		if is_instance_valid(c):
			c.position = from.lerp(to, k) + Vector2(0, -70.0 * sin(k * PI))
	tw.tween_method(arc, 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		if rid == round_id and animals.has(a):
			_home(a, rp, false))


# ---------------------------------------------------------------- the robot learns its questions

## The pools' animals the robot has seen living below a fork's branch.
func _seen(node) -> Array:
	if node is int:
		return [pools[node][1]] if residents[node] > 0 else []
	return _seen(forks[node]["yes"]) + _seen(forks[node]["no"])


## The question that fits the robot's examples best: yes for every animal it saw on the tick side, no for the cross
## side (ties: the one already there, then this wish's order).
func best_q(ys: Array, ns: Array, cur := "") -> String:
	var order: Array = q_order.duplicate()
	if cur != "":
		order.erase(cur)
		order.push_front(cur)
	var best: String = order[0]
	var best_n := -1
	for q in order:
		var n := 0
		for k in ys:
			n += int(answer(k, q))
		for k in ns:
			n += int(not answer(k, q))
		if n > best_n:
			best_n = n
			best = q
	return best


## What the robot would change: fork id -> its question, for every fork with no kid's stone where it has seen
## animals on both sides and its best question isn't there yet.
func robot_plan() -> Dictionary:
	var plan := {}
	for id in forks:
		var st = forks[id]["stone"]
		if st != null and not by_robot.has(st):
			continue
		var ys := _seen(forks[id]["yes"])
		var ns := _seen(forks[id]["no"])
		if ys.is_empty() or ns.is_empty():
			continue
		var q := best_q(ys, ns, st.kind if st != null else "")
		if st == null or st.kind != q:
			plan[id] = q
	return plan


func _learn_soon() -> void:
	if play != "play" or think_left >= 0.0 or robot_plan().is_empty():
		return
	think_left = THINK_SECONDS
	robot.set_mood("think", THINK_SECONDS)


## The robot puts its stones out: each glides from the robot onto its fork.
func _robot_places() -> void:
	var plan := robot_plan()
	for id in plan:
		var old = forks[id]["stone"]
		if old != null:
			_take_back(old)
		var s := PieceScript.new()
		s.kind = plan[id]
		s.painter = _paint_rstone
		s.look = _rstone_look
		s.slot = -1
		s.home = CENTRE
		s.position = CENTRE
		s.scale = Vector2.ONE * 0.05
		add_child(s)
		stones.append(s)
		by_robot[s] = true
		_put(s, id)
	if not plan.is_empty():
		robot.set_mood("happy", 0.5)
		robot.look_at_pos = forks[plan.keys()[0]]["pos"]


## A robot's stone goes back into the robot (it shrinks into it).
func _take_back(s: Card) -> void:
	for id in forks:
		if forks[id]["stone"] == s:
			forks[id]["stone"] = null
	stones.erase(s)
	by_robot.erase(s)
	s.tweened = true
	var tw := create_tween().set_parallel()
	tw.tween_property(s, "position", CENTRE, 0.35)
	tw.tween_property(s, "scale", Vector2.ONE * 0.05, 0.35)
	tw.chain().tween_callback(s.queue_free)


# ---------------------------------------------------------------- touches

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if play != "play":
		return out
	for s in stones:
		if not by_robot.has(s) and not s.tweened:
			out.append(s)
	for a in animals:
		if a["state"] in ["swim", "wait", "lost", "back"] and not a["c"].tweened:
			out.append(a["c"])
	if boat != null and is_instance_valid(boat):
		out.append(boat)
	return out


func _held_state(c: Card) -> String:
	var a = _info(c)
	if a != null:
		a["before"] = a["state"]
		a["picked"] = c.position
		a["state"] = "held"
	return "held"


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	_unrest(c)
	if c == boat:
		_rest_or_home(c, c.home, TOY_R["boat"])
		return
	if c is AnimalCard:
		_drop_animal(c)
		return
	if not c is PieceScript:
		return
	var s := c as PieceScript
	var id := _fork_near(c.target_pos)
	if id != "":
		var old = forks[id]["stone"]
		if old != null and old != s and by_robot.has(old):
			_take_back(old)
		_put(s, id)
		stone_wrongs.erase(s)
		goal_at = time
		robot.look_at_pos = forks[id]["pos"]
	else:
		for k in forks:
			if forks[k]["stone"] == s:
				forks[k]["stone"] = null
		s.slot = -1
		_rest_or_home(s, s.home, STONE_R)
	_learn_soon()


## An animal let go: in the pool that wants it, it lives there (an example); in another pool, "?" and out it hops;
## on the water near where it was picked up (a tap), it carries on; anywhere else it swims back to the cave.
func _drop_animal(c: Card) -> void:
	var a = _info(c)
	if a == null:
		return
	var before: String = a.get("before", "swim")
	var p := _pool_near(c.target_pos)
	if p >= 0 and pools[p][1] == a["kind"]:
		_home(a, p, false)
		return
	if p >= 0:
		_lost(a, p, false)
		return
	if before == "lost":
		a["state"] = "lost"
		return
	if before in ["swim", "wait"] and c.target_pos.distance_to(a.get("picked", c.target_pos)) < 60.0:
		a["state"] = before
		a["pos"] = c.position
		return
	a["state"] = "back"


func rest_clear(p: Vector2, r: float, c: Card) -> bool:
	if not super(p, r, c):
		return false
	for a in animals:
		if a["c"] != c and a["state"] == "lost" and (a["rest"] as Vector2).distance_to(p) < 34.0 + r + 4.0:
			return false
	for name in toys:
		if name != "boat" and (toys[name]["pos"] as Vector2).distance_to(p) < TOY_R[name] + r + 6.0:
			return false
	if boat != null and is_instance_valid(boat) and boat != c and boat.target_pos.distance_to(p) < TOY_R["boat"] + r + 4.0:
		return false
	return p.distance_to(cloud_at()) > 60.0 + r


func _play_tap(p: Vector2) -> bool:
	for b in bubble_list:
		if p.distance_to(_bubble_pos(b)) <= _bubble_r(b) + 24.0:
			_pop(b)
			return true
	if toys.has("bubbles") and p.distance_to(toys["bubbles"]["pos"]) <= TOY_R["bubbles"]:
		clam_open = 1.0
		Sfx.play("pour", 1.2)
		_puff(3)
		return true
	if toys.has("lighthouse") and p.distance_to(toys["lighthouse"]["pos"]) <= TOY_R["lighthouse"] + 14.0:
		beam_on = not beam_on
		Sfx.play("flag", 1.0 if beam_on else 0.8)
		return true
	var i := _pool_near(p)
	if i >= 0:
		ripples.append([p, 0.0])
		Sfx.play("splash", 1.3)
		return true
	return false


# ---------------------------------------------------------------- toys

## The toys this far grown, each on a clear spot of water (the lighthouse on the rocks), found again for each new
## tree so none sits on a channel, a pool or a stone's dip.
func _place_toys() -> void:
	var taken: Array[Vector2] = []
	for i in mini(grow, TOY_ORDER.size()):
		var name: String = TOY_ORDER[i]
		var at := _lighthouse_spot() if name == "lighthouse" else _toy_spot(TOY_R[name], taken)
		taken.append(at)
		var rot := facing(at) if name == "lighthouse" else Players.facing(Players.seat_of(at))
		if toys.has(name):
			toys[name]["pos"] = at
			toys[name]["rot"] = rot
		else:
			toys[name] = {"pos": at, "rot": rot, "in": 0.0}
		if name == "boat":
			if boat == null or not is_instance_valid(boat):
				boat = Boat.new()
				boat.kind = "boat"
				boat.item = {"kind": "boat"}
				boat.painter = _paint_boat
				boat.look = func(_p): return 0
				boat.position = at
				boat.scale = Vector2.ONE * 0.1
				add_child(boat)
			_unrest(boat)
			boat.home = at
			boat.target_pos = at
	bubble_list.clear()


func _toy_spot(r: float, taken: Array[Vector2]) -> Vector2:
	var best := CENTRE + Vector2(0, 300)
	var best_room := -INF
	for ring: float in [220.0, 265.0, 310.0, 355.0, 395.0]:
		var a := 0.0
		while a < TAU:
			var p := CENTRE + Vector2.from_angle(a) * ring
			a += 0.04
			if not spot_clear(p, r, 1):
				continue
			var room := p.distance_to(cloud_at()) - 70.0 - r
			for s in stones:
				if not by_robot.has(s):
					room = minf(room, p.distance_to(s.home) - STONE_R - r)
			for t in taken:
				room = minf(room, p.distance_to(t) - 2.0 * r - 10.0)
			for pl in pools:
				room = minf(room, p.distance_to(pl[0]) - POOL_R - 10.0 - r)
			for id in forks:
				room = minf(room, p.distance_to(stone_pos(id)) - STONE_R - r)
			room = minf(room, p.distance_to(cave) - 70.0 - r)
			for seat in Players.seats:   # (where the robot's speech bubble shows for each kid)
				room = minf(room, p.distance_to(CENTRE + Vector2.from_angle(seat) * 215.0) - 120.0 - r)
			if room > best_room:
				best_room = room
				best = p
	return best


## On the rock ring: clear of the house buttons, the cave, the kids' stones and the pools, nearest the bottom right.
func _lighthouse_spot() -> Vector2:
	var best := CENTRE + Vector2.from_angle(PI / 4.0) * (ROCK_RING - 14.0)
	var best_score := -INF
	var a := -PI
	while a < PI:
		var p := CENTRE + Vector2.from_angle(a) * (ROCK_RING - 14.0)
		var ok := absf(angle_difference(a, (cave - CENTRE).angle())) > 0.55
		for h in HomeButton.SPOT_ANGLES:
			ok = ok and absf(angle_difference(a, h)) > 0.32
		for s in stones:
			ok = ok and (by_robot.has(s) or p.distance_to(s.home) > 100.0)
		for pl in pools:
			ok = ok and p.distance_to(pl[0]) > POOL_R + 60.0
		var score := -absf(angle_difference(a, PI / 4.0))
		if ok and score > best_score:
			best_score = score
			best = p
		a += 0.05
	return best


func _puff(n: int) -> void:
	var t: Dictionary = toys["bubbles"]
	for i in n:
		if bubble_list.size() >= BUBBLE_MAX:
			bubble_list.pop_front()
		var dir := (CENTRE - (t["pos"] as Vector2)).normalized().rotated(randf_range(-1.4, 1.4))
		bubble_list.append({"pos": t["pos"] + dir * 26.0, "vel": dir * randf_range(16.0, 26.0), "t": 0.0,
			"ph": randf() * TAU})


func _bubble_r(b: Dictionary) -> float:
	return lerpf(4.0, 14.0, minf(1.0, b["t"] / 1.2))


func _bubble_pos(b: Dictionary) -> Vector2:
	var v: Vector2 = b["vel"]
	return b["pos"] + v.orthogonal().normalized() * sin(b["t"] * 1.4 + b["ph"]) * 6.0


func _pop(b: Dictionary) -> void:
	bubble_list.erase(b)
	ripples.append([_bubble_pos(b), 0.0])
	Sfx.play("plip", randf_range(0.95, 1.3))


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	if toys.has("bubbles"):
		clam_open = maxf(0.0, clam_open - delta / 1.2)
		puff_t -= delta
		if puff_t <= 0.0:
			puff_t = 3.0
			if bubble_list.size() < BUBBLE_MAX:
				_puff(1)
		for b in bubble_list:
			b["t"] += delta
			b["pos"] += b["vel"] * delta
		bubble_list = bubble_list.filter(func(b): return b["t"] < BUBBLE_LIFE and (b["pos"] as Vector2).distance_to(CENTRE) < ROCK_RING - 30.0)
	if beam_on:
		beam_a = fmod(beam_a + delta * BEAM_SPEED, TAU)
	if boat != null and is_instance_valid(boat) and boat.state == "belt" and not boat.tweened:
		boat.target_pos = rest_at.get(boat, boat.home)
		boat.target_scale = 1.0
		boat.target_rot = toys["boat"]["rot"] + sin(time * 1.3) * 0.06


# ---------------------------------------------------------------- play

func _play_step(delta: float) -> void:
	_step_toys(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	_place_stones()
	_step_animals(delta)
	match play:
		"play":
			if think_left >= 0.0:
				think_left -= delta
				if think_left < 0.0:
					_robot_places()
			think_check -= delta
			if think_check <= 0.0:
				think_check = 0.5
				_learn_soon()
			if time >= flow_at and _in_water() < 3 + forks_n:
				flow_at = time + FLOW_GAP
				_release_animal()
		"cheer":
			if phase_time > CHEER_SECONDS and not talk.reading():
				_grow()


## Stones sit on their fork, where a kid left them, or at home.
func _place_stones() -> void:
	for s in stones:
		if s.state != "belt" or s.tweened:
			continue
		var on := _fork_of(s)
		s.target_scale = 1.0
		if on != "":
			s.target_pos = stone_pos(on)
			s.target_rot = 0.0
		elif rest_at.has(s):
			s.target_pos = rest_at[s]
			s.target_rot = facing(rest_at[s])
		else:
			s.target_pos = s.home
			s.target_rot = home_rot.get(s, 0.0)


func _has_progress() -> bool:
	return grow > 0 or residents.any(func(n): return n > 0) or forks.values().any(func(f): return f["stone"] != null)


func _hand_ready() -> bool:
	return play == "play"


func _tutorial_on() -> bool:
	return _hand_ready()


func _guide_taught() -> bool:
	if grow > 0 or residents.any(func(n): return n > 0):
		return true
	return stones.any(func(s): return not by_robot.has(s) and _fork_of(s) != "")


## The hand: a lost animal into its pool; else a waiting animal (one whose pool the robot hasn't seen yet first);
## else the stone that works onto an empty fork. After the first step, only after HINT_AFTER quiet seconds.
func _tutorial_move() -> Dictionary:
	if not _hand_ready() or _any_held():
		return {}
	if _guide_taught() and time - goal_at < HINT_AFTER:
		return {}
	for want in ["lost", "wait_new", "wait"]:
		for a in animals:
			var c: Card = a["c"]
			if c.tweened:
				continue
			var rp := pool_of(a["kind"])
			var ok: bool = a["state"] == want or (want == "wait_new" and a["state"] == "wait" and residents[rp] == 0)
			if ok and c.position.distance_to(c.target_pos) < 30.0:
				return {"from": c.position, "to": pools[rp][0], "card": c}
	for id in forks:
		if forks[id]["stone"] != null or not wish_need.has(id):
			continue
		for s in stones:
			if s.kind == wish_need[id] and not by_robot.has(s) and _fork_of(s) == "" and s.state == "belt":
				return {"from": s.position, "to": stone_pos(id), "card": s}
	return {}


# ---------------------------------------------------------------- pictures

## Everything the space may show during play, made as it opens: both kinds of stone at every lift step, every sea
## animal (swimming, small in a pool, wanted by a pool), the "?" and the toys.
func _early_visit() -> void:
	var pics := []
	for q in QUESTIONS:
		for step in Card.LIFT_STEPS + 1:
			var l := step / float(Card.LIFT_STEPS)
			pics.append(["questions stone %s %d" % [q, step], Vector2(39, 51), func(): _stone_pic(cv, q, l)])
			pics.append(["rockpool rstone %s %d" % [q, step], Vector2(39, 51), func(): _rstone_pic(cv, q, l)])
	for k in clear_kinds():
		pics.append([AnimalCard.key(k), AnimalCard.HALF, func(): AnimalCard.paint(cv, k)])
		pics.append(["rockpool small " + k, Vector2(18, 18), func(): Items.draw(cv, Things.plain(k), Vector2.ZERO, 14.0)])
		pics.append(["questions wants %s" % k, Vector2.ONE * POOL_R, _paint_want.bind(k)])
	pics.append(["rockpool ask", Vector2(16, 16), func(): AnimalCard.paint_ask(cv)])
	pics.append(["rockpool bubble", Vector2(18, 18), _paint_bubble])
	for o in [0, 1]:
		pics.append(["rockpool clam %d" % o, Vector2(48, 44), _paint_clam.bind(o == 1)])
		pics.append(["rockpool lighthouse %d" % o, Vector2(40, 78), _paint_lighthouse.bind(o == 1)])
	pics.append(["rockpool boat", Vector2(58, 50), func(): _boat_pic(cv)])
	early_pics(pics)


func _draw() -> void:
	make_early_pics()
	_draw_changing()
	for i in pools.size():
		_draw_pool_state(i)
	for id in forks:
		if forks[id]["stone"] == null:
			cv.draw_circle(stone_pos(id), 38.0, Color(1, 1, 1, 0.3))
			cv.draw_arc(stone_pos(id), 42.0 + 3.0 * sin(time * 3.0), 0, TAU, 32, Color("eeb050"), 4.0)
	_draw_toys()
	_draw_wish_cloud()
	draw_ripples()


## A pool's animals living there (up to three, small, round its lower edge) and its dots: one for each animal that
## must swim home into it, filled as they do; a soft green ring once it is full.
func _draw_pool_state(i: int) -> void:
	var p: Vector2 = pools[i][0]
	var kind: String = pools[i][1]
	for j in mini(residents[i], 3):
		var off: Vector2 = [Vector2(0, 42), Vector2(-31, 28), Vector2(31, 28)][j]
		stamp("rockpool small " + kind, Vector2(18, 18), func(): Items.draw(cv, Things.plain(kind), Vector2.ZERO, 14.0), p + off)
	var full := arrivals[i] >= HOME_EACH
	if full:
		cv.draw_arc(p, POOL_R + 14.0, 0, TAU, 48, Color("8cc084", 0.75), 5.0)
	for d in HOME_EACH:
		var at := p + Vector2((d - (HOME_EACH - 1) / 2.0) * 22.0, -POOL_R - 4.0)
		cv.draw_circle(at, 9.0, Color("fffaf2"))
		if d < arrivals[i]:
			cv.draw_circle(at, 6.5, Color("6fa866"))
		else:
			cv.draw_arc(at, 5.5, 0, TAU, 16, Color(0.42, 0.35, 0.31, 0.45), 2.0)


func _draw_toys() -> void:
	for name in toys:
		var t: Dictionary = toys[name]
		var k: float = t["in"]
		var s := (1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0) * minf(1.0, k * 3.0)
		if s <= 0.01:
			continue
		var at: Vector2 = t["pos"]
		var rot: float = t["rot"]
		match name:
			"bubbles":
				var o := 1 if clam_open > 0.0 else 0
				Stamp.draw(cv, "rockpool clam %d" % o, Vector2(48, 44), _stamp_paint.bind(_paint_clam.bind(o == 1)), at, rot,
					Color.WHITE, Vector2.ONE * s)
			"lighthouse":
				var lamp := at + Vector2(0, -52).rotated(rot) * s
				if beam_on:   # a soft beam swinging slowly to and fro over the water, stopping at the rocks
					var mid := (CENTRE - lamp).angle() + sin(beam_a) * 0.85
					var pts := PackedVector2Array([lamp])
					for e in [-0.17, 0.0, 0.17]:
						pts.append(lamp + Vector2.from_angle(mid + e) * _to_rocks(lamp, Vector2.from_angle(mid + e)))
					cv.draw_colored_polygon(pts, Color(1.0, 0.95, 0.7, 0.2))
				var on := 1 if beam_on else 0
				Stamp.draw(cv, "rockpool lighthouse %d" % on, Vector2(40, 78),
					_stamp_paint.bind(_paint_lighthouse.bind(beam_on)), at, rot, Color.WHITE, Vector2.ONE * s)
	for b in bubble_list:
		var a := minf(1.0, b["t"] / 0.4) * clampf((BUBBLE_LIFE - b["t"]) / 0.8, 0.0, 1.0)
		Stamp.draw(cv, "rockpool bubble", Vector2(18, 18), _stamp_paint.bind(_paint_bubble), _bubble_pos(b), 0.0,
			Color(1, 1, 1, a), Vector2.ONE * (_bubble_r(b) / 14.0))


## How far from `from` along `dir` the water reaches (the inside of the rocks).
func _to_rocks(from: Vector2, dir: Vector2) -> float:
	var r := ROCK_RING - 20.0
	var l := from - CENTRE
	var b := l.dot(dir)
	var c := l.length_squared() - r * r
	return maxf(0.0, -b + sqrt(maxf(0.0, b * b - c)))


# ---------------------------------------------------------------- the wish cloud

func _wish_key(w: int) -> String:
	return "rockpool wish %s %d" % [",".join(wish_kinds), w]


func done_pools() -> int:
	var n := 0
	for i in arrivals.size():
		if arrivals[i] >= HOME_EACH:
			n += 1
	return n


func _draw_wish_cloud() -> void:
	var at := cloud_at()
	if play == "play" and cloud_pop < 0.0:
		stamp(_wish_key(done_pools()), WishCloud.HALF, _paint_wish.bind(wish_kinds.duplicate(), done_pools()),
			at + Vector2(0, WishCloud.bob(time)))
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():
		Stamp.draw(cv, _wish_key(pools.size()), WishCloud.HALF,
			_stamp_paint.bind(_paint_wish.bind(wish_kinds.duplicate(), pools.size())), at, 0.0, Color(1, 1, 1, sw[1]),
			Vector2.ONE * sw[0])


## The wish: this wish's animals, each in a little pool, and a dot per pool (filled once it is full).
func _paint_wish(kinds: Array, w: int) -> void:
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, _r: float): _wish_pic(ci, kinds, at), w, kinds.size())


static func _wish_pic(ci: CanvasItem, kinds: Array, at: Vector2) -> void:
	var offs: Array = {2: [Vector2(-19, 2), Vector2(14, 2)], 3: [Vector2(-20, 7), Vector2(12, 7), Vector2(-4, -14)],
		4: [Vector2(-19, -9), Vector2(9, -9), Vector2(-19, 14), Vector2(9, 14)]}[clampi(kinds.size(), 2, 4)]
	var r := 16.0 if kinds.size() == 2 else 13.0
	for i in mini(kinds.size(), offs.size()):
		ci.draw_circle(at + offs[i] + Vector2(0, r * 0.55), r * 0.8, Color(TEAL.lightened(0.45), 0.6))   # its pool
		Items.draw(ci, Things.plain(kinds[i]), at + offs[i], r)


# ---------------------------------------------------------------- the robot's thought: its question tree

func _talk_thought() -> Callable:
	if forks.is_empty():
		return Callable()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var pts: Array = []
	for id in forks:
		pts.append(forks[id]["pos"])
	for pl in pools:
		pts.append(pl[0])
	for p in pts:
		lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
		hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))
	var mid := (lo + hi) / 2.0
	var size := hi - lo
	var k := minf(96.0 / maxf(size.x, 1.0), 70.0 / maxf(size.y, 1.0))
	var where := {}
	for id in forks:
		where[id] = (forks[id]["pos"] - mid) * k + Vector2(0, 2)
	for i in pools.size():
		where[i] = (pools[i][0] - mid) * k + Vector2(0, 2)
	var fs := {}
	for id in forks:
		var st = forks[id]["stone"]
		fs[id] = {"q": st.kind if st != null and is_instance_valid(st) else "", "yes": forks[id]["yes"], "no": forks[id]["no"]}
	var data := {"where": where, "forks": fs, "pools": pools.map(func(p): return p[1]), "rock": _look()["rock"]}
	var key := "rockpool thought %d" % data.hash()
	var paint := _paint_tree.bind(data)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, Vector2.ONE * THINK_R, paint, at, 0.0, Color.WHITE, Vector2.ONE * (r / THINK_R))


func _paint_tree(ci: CanvasItem, d: Dictionary) -> void:
	var where: Dictionary = d["where"]
	var fs: Dictionary = d["forks"]
	for w in [13.0, 8.0]:
		var col := TEAL.lightened(0.45 if w > 10.0 else 0.62)
		for id in fs:
			for side in ["yes", "no"]:
				ci.draw_line(where[id], where[fs[id][side]], col, w)
		for p in where.values():
			ci.draw_circle(p, w / 2.0, col)
	for id in fs:
		for side in ["yes", "no"]:
			var m: Vector2 = (where[id] as Vector2).lerp(where[fs[id][side]], 0.52)
			ci.draw_circle(m, 6.5, Color("fffaf2"))
			if side == "yes":
				ci.draw_polyline(PackedVector2Array([m + Vector2(-3.5, 0), m + Vector2(-1, 3), m + Vector2(4, -3)]),
					Color("6fa866"), 2.0)
			else:
				ci.draw_line(m + Vector2(-3, -3), m + Vector2(3, 3), Color("e27d8c"), 2.0)
				ci.draw_line(m + Vector2(-3, 3), m + Vector2(3, -3), Color("e27d8c"), 2.0)
	for id in fs:
		if fs[id]["q"] != "":
			_stone_face(ci, fs[id]["q"], where[id], 0.44 if id == "root" else 0.38)
	var kinds: Array = d["pools"]
	for i in kinds.size():
		var p: Vector2 = where[i]
		ci.draw_circle(p, 14.5, d["rock"])
		ci.draw_circle(p, 12.0, TEAL.lightened(0.45))
		Items.draw(ci, Things.plain(kinds[i]), p, 10.0)


# ---------------------------------------------------------------- painting

## The robot's stone: a question stone with a sky-blue rim and a little bulb, like the robot's.
func _paint_rstone(ci: CanvasItem, _lift: float) -> void:
	var piece := ci as PieceScript
	var step := roundi(piece.lift * Card.LIFT_STEPS)
	var squash := 1.0 + 0.08 * sin(piece._t * 30.0) if piece.is_squishing() else 1.0
	Stamp.draw(ci, "rockpool rstone %s %d" % [piece.kind, step], Vector2(39, 51),
		_rstone_pic.bind(piece.kind, step / float(Card.LIFT_STEPS)), Vector2.ZERO, 0.0, Color.WHITE, Vector2.ONE * squash)


func _rstone_look(piece: PieceScript) -> Variant:
	var e = Stamp._cache.get("rockpool rstone %s %d" % [piece.kind, roundi(piece.lift * Card.LIFT_STEPS)])
	return [piece.kind, e != null and Engine.get_frames_drawn() - e.made_at >= Stamp.READY_AFTER]


func _rstone_pic(ci: CanvasItem, kind: String, lift: float) -> void:
	_stone_pic(ci, kind, lift)
	ci.draw_arc(Vector2.ZERO, 35.0, 0, TAU, 32, Color("7fb0d6"), 5.0)
	ci.draw_line(Vector2(0, -36), Vector2(0, -42), Color("7fb0d6"), 3.0)
	ci.draw_circle(Vector2(0, -45), 5.0, Color("f7d46b"))


func _paint_bubble() -> void:
	cv.draw_circle(Vector2.ZERO, 14.0, Color(1, 1, 1, 0.18))
	cv.draw_arc(Vector2.ZERO, 13.0, 0, TAU, 24, Color(1, 1, 1, 0.85), 2.5)
	cv.draw_circle(Vector2(-5, -5), 3.0, Color(1, 1, 1, 0.9))


## A scalloped clam lying on the sand under the water, shut or open with a pearl.
func _paint_clam(open: bool) -> void:
	cv.draw_circle(Vector2(0, 8), 36.0, Color(0, 0, 0, 0.06))
	var base := Color("e9b9c8")
	var shell := PackedVector2Array([Vector2(0, 26)])
	for j in 11:
		shell.append(Vector2.from_angle(PI + j * PI / 10.0) * 34.0 + Vector2(0, 14))
	if open:
		var lid := PackedVector2Array([Vector2(0, -2)])
		for j in 11:
			lid.append(Vector2.from_angle(PI + j * PI / 10.0) * 30.0 * Vector2(1.0, 0.7) + Vector2(0, -6))
		cv.draw_colored_polygon(lid, base.lightened(0.15))
		cv.draw_circle(Vector2(0, 8), 18.0, Color("f8e7ee"))
		cv.draw_circle(Vector2(0, 8), 9.0, Color("fffaf2"))
		cv.draw_circle(Vector2(-3, 5), 3.0, Color(1, 1, 1, 0.9))
		var low := PackedVector2Array([Vector2(-34, 14), Vector2(34, 14), Vector2(22, 30), Vector2(-22, 30)])
		cv.draw_colored_polygon(low, base)
		return
	cv.draw_colored_polygon(shell, base)
	for j in 5:
		cv.draw_line(Vector2(0, 24), Vector2.from_angle(PI + (j + 0.5) * PI / 5.0) * 30.0 + Vector2(0, 14),
			base.darkened(0.12), 2.5)
	cv.draw_circle(Vector2(0, 25), 5.0, base.darkened(0.08))


## A little striped lighthouse standing on the rocks; its lamp glows when on.
func _paint_lighthouse(on: bool) -> void:
	cv.draw_circle(Vector2(0, 54), 30.0, Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-24, 48), Vector2(24, 48), Vector2(24, 64), Vector2(-24, 64)]), 7.0,
		Color("a99f9a"))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-14, -36), Vector2(14, -36), Vector2(20, 50), Vector2(-20, 50)]), 4.0,
		Color("fffaf2"))
	for y in [-14.0, 22.0]:
		var w0 := lerpf(14.0, 20.0, (y + 36.0) / 86.0)
		var w1 := lerpf(14.0, 20.0, (y + 50.0) / 86.0)
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-w0, y), Vector2(w0, y), Vector2(w1, y + 14.0),
			Vector2(-w1, y + 14.0)]), Color("e27d8c"))
	cv.draw_rect(Rect2(-12, 32, 8, 16), Color("8a6f5a"))
	if on:
		cv.draw_circle(Vector2(0, -50), 24.0, Color(1.0, 0.95, 0.7, 0.45))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-13, -62), Vector2(13, -62), Vector2(13, -38), Vector2(-13, -38)]),
		4.0, Color("f7d46b") if on else Color("dfe6ea"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-17, -62), Vector2(17, -62), Vector2(0, -76)]), Color("e27d8c"))
	cv.draw_rect(Rect2(-18, -40, 36, 5), Color("6b5a50"))


func _paint_boat(ci: CanvasItem, _lift: float) -> void:
	var piece := ci as Card
	var squash := 1.0 + 0.08 * sin(piece._t * 30.0) if piece.is_squishing() else 1.0
	Stamp.draw(ci, "rockpool boat", Vector2(58, 50), _boat_pic, Vector2.ZERO, 0.0, Color.WHITE, Vector2.ONE * squash)


## A little toy boat: a peach hull, a cream sail, a sky flag.
func _boat_pic(ci: CanvasItem) -> void:
	ci.draw_circle(Vector2(0, 24), 40.0, Color(0, 0, 0, 0.06))
	ci.draw_line(Vector2(0, 14), Vector2(0, -40), Color("8a6f5a"), 4.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(3, -38), Vector2(3, 8), Vector2(34, 8)]), Color("fffaf2"))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-3, -26), Vector2(-3, 8), Vector2(-24, 8)]), Color("f3ead9"))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -40), Vector2(16, -45), Vector2(0, -50)]), Color("9cc9e8"))
	Things._soft_poly(ci, PackedVector2Array([Vector2(-48, 12), Vector2(48, 12), Vector2(34, 34), Vector2(-34, 34)]), 8.0,
		Color("f6b48f"))
	ci.draw_line(Vector2(-40, 20), Vector2(40, 20), Color("e58f6a"), 3.0)
	for x in [-18.0, 0.0, 18.0]:
		ci.draw_circle(Vector2(x, 26), 3.5, Color("fffaf2"))
