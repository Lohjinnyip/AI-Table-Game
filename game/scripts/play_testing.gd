extends "res://scripts/level_testfix.gd"
## World 5, "Dress the doll", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: every world like the
## sandbox, "with tasks that is like up for the user to figureout with a little guide"; the robot's tasks a picture in
## its thought bubble; a done task makes the world grow). AI idea: testing and fixing. Built on level_testfix.gd.
##
## No rounds and nothing to finish. The dressing room is open from the start and never closes:
##   Play:   kids dress their doll from the wardrobe shelf (drag or flick a piece onto it) and change its weather any
##           time (sun, rain, snow: its backdrop changes and its clothes come off). A piece that doesn't suit the
##           weather shows on the doll (too warm, soggy, chilly). Every piece put on is an example the robot keeps:
##           it remembers one piece per place (head, body, feet) for each weather, the last one shown, and a piece
##           shown for a new weather is moved there ("oh, sandals are for snow"). So a silly outfit teaches it silly
##           things, and a better example puts it right.
##   Test:   pull a lever (any time; the robot pulls it by itself too once kids have shown it something new and the
##           table is quiet) and the robot dresses the five test dolls in the windows from its own wardrobe, using
##           only what it remembers. Kids see who is too warm or soggy (a "?" by each wrong piece) and the lamps.
##           The windows are the same all through a wish: a fair test.
##   Wish:   the robot's thought cloud shows a trip, as a picture: a place (park, beach, mountain, town) under the
##           weather it is least ready for, a "?" and five dots, one per test doll that has come out right (the best
##           test so far). All five right in one test: a dance, the robot's lesson line, a star in the team jar, and
##           the room grows. Each wish rolls a new trip: new days in the windows and a robot that was taught other
##           things before (first a whole weather it never saw, then one piece, then two, then one in every weather;
##           after that a mix of those).
##   Grows:  each wish done: a new room look, a new place in the windows and the cloud (beach, mountain, town), and
##           the first two times a new toy: a mirror (tap it: the doll spins in it and the mirror shows how it would
##           really feel outside, missing pieces too: kids test their own outfit) and a dress-up chest (tap it: a
##           surprise piece hops out onto the table).
## It can't get stuck: whatever is shown, the robot wears the last piece shown for each weather and place, so showing
## the right piece always puts that place right; a piece that helps is always out (a plain shelf piece is swapped for
## one if none is), and the levers are never blocked.
## The hint hand shows pulling the lever as it opens, then picking the weather and putting on a piece that helps;
## after that it hints only after PLAY_HINT_AFTER seconds with no progress and a quiet table.

const TALK_KEY := "play_testing"
## The places a trip goes to, in the order they come (the room grows a new one with each of the first wishes), and
## the weathers each can have (no snow at the beach, no rain up the mountain).
const PLACES: Array[String] = ["park", "beach", "mountain", "town"]
const PLACE_WEATHERS := {"park": ["sun", "rain", "snow"], "beach": ["sun", "rain"], "mountain": ["sun", "snow"],
	"town": ["sun", "rain", "snow"]}
## The first wishes' gaps in what the robot was taught before (0: a whole weather, 1: one piece, 2: two pieces of two
## weathers, 3: one piece in every weather of the trip); after them a random one of 1 to 3.
const STEPS := [0, 1, 2, 3]
## The toys that come as the room grows, in order.
const TOYS: Array[String] = ["mirror", "chest"]
const CHEER_SECONDS := 2.6
const PLAY_HINT_AFTER := 20.0   # after the guided round, the hand (and the soft nudges) wait this long with no progress
const AUTO_TEST := 6.0          # something new shown and the table quiet this long: the robot pulls the lever itself
const ENSURE_EVERY := 1.5       # how often it checks that a piece that helps is out
const TOY_R := 62.0             # a toy's size (its tap area and the room it keeps)
const TOY_SCALE_RING := 0.8
const MIRROR_HALF := Vector2(56, 80)
const GLASS := Vector2(40, 54)      # the mirror's glass (half sizes), round GLASS_AT
const GLASS_AT := Vector2(0, -10)
const MIRROR_DOLL := 0.58           # the doll in the mirror, against the kids' doll
const TWIRL_SECONDS := 0.9
const CHEST_HALF := Vector2(56, 58)
const CHEST_GAP := 0.7              # seconds between surprises
const CHEST_OPEN := 0.7             # seconds the lid stays up
const WISH_HALF := WishCloud.HALF
## The robot's memory: one group per weather (one piece per place each, so three at most). 1 player: down its left
## side, clear of the wish cloud over it and the toys' corner on the right; 2 to 4 players: in the gaps of the ring.
const PLAY_MEMORY_ANGLES := {"sun": 215.0, "rain": 180.0, "snow": 145.0}
const PLAY_MEMORY_ANGLES_RING := {"sun": 186.0, "rain": 120.0, "snow": 354.0}
## 2 to 4 players: the ring of windows leaves a wide gap at the top for the wish cloud.
const PLAY_RING_ANGLES := [150.0, 222.0, 318.0, 30.0, 90.0]
## 1 player: the robot's thought bubble (its lesson's picture) floats on the right, off the wish cloud.
const THOUGHT_AT_ONE := Vector2(800, 560)

var grow := 0                  # how many wishes came true this visit
var place := "park"            # this trip's place
var star := "snow"             # the weather the wish cloud shows (the one the robot is least ready for)
var best := 0                  # the most test dolls right in one test this wish (the dots)
var play := "play"             # "play", or "cheer" while a wish comes true
var cloud_pop := -1.0          # seconds since the wish cloud popped (a wish came true), or -1
var toys := {}                 # toy -> {pos, rot, in (0..1 popping in), t (seconds since tapped), seat, feel}
var chest_next := 0.0
var _ensure_t := 0.0
var _needs_sig := 0
var _needs: Array = []         # [{weather, slot, kind}] the robot gets wrong on this wish's days (see needs())


func _ready() -> void:
	super()
	if Players.count == 1:
		talk.thought_at = THOUGHT_AT_ONE


func restart() -> void:
	_add_lines()
	round_id += 1
	grow = 0
	play = "play"
	cloud_pop = -1.0
	toys.clear()
	look = 0
	variant = 0
	top = false
	next_round = 0
	next_top = false
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	resting.clear()
	_fill_wardrobe()
	_lay_out()
	phase = Phase.READY
	_new_wish()
	shelf.clear()
	refill_in.clear()
	for i in shelf_spots.size():
		shelf.append(null)
		refill_in.append(0.0)
	for i in shelf_spots.size():
		_fill_shelf(i)
	doll_weathers.clear()
	worns.clear()
	part_in.clear()
	for k in (Players.count if ring else 1):
		doll_weathers.append("sun")
		worns.append({})
		part_in.append(false)
	lights_hint = 0.0
	basket_wobble = [0.0, 0.0, 0.0, 0.0]
	basket_open = [0.0, 0.0, 0.0, 0.0]
	basket_hover = [0.0, 0.0, 0.0, 0.0]
	phase_time = 0.0
	step = ""
	ready_time = 0.0
	hint_time = 0.0
	taught = 0
	taught_since_run = 0
	button_hint = ""
	lever_hint = 2.0   # once at the start: "pull me"
	chest_next = 0.0
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	_early_play_pics()
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


## The robot's lines (kept here: TalkLines.add, docs/PLAY-SPACES.md). The goal's wording i goes with the lesson's i.
static func _add_lines() -> void:
	TalkLines.add(TALK_KEY, {
		"goal": [
			{"en": "Am I ready for {day}?", "ms": "Saya sedia untuk {day}?", "zh": "我准备好过{day}了吗？"},
			{"en": "Will my dolls be cosy there?", "ms": "Anak patung saya selesa di sana?", "zh": "我的娃娃在那里会舒服吗？"},
			{"en": "Can you test what I learned?", "ms": "Boleh kamu uji apa saya belajar?", "zh": "你能测试我学到的吗？"}],
		"lesson": [
			{"en": "Now I know clothes for {day}.", "ms": "Sekarang saya tahu baju untuk {day}.", "zh": "现在我知道{day}穿什么了。"},
			{"en": "Now I know. Tests show my mistakes.", "ms": "Sekarang saya tahu. Ujian tunjuk silap saya.",
				"zh": "现在我知道了，测试能找出我的错。"},
			{"en": "Now I know. Better examples fix me.", "ms": "Sekarang saya tahu. Contoh baik betulkan saya.",
				"zh": "现在我知道了，更好的例子能改正我。"}]})


func _talk_key() -> String:
	return TALK_KEY


func _talk_names() -> Dictionary:
	return {"day": "day_" + star}


# ---------------------------------------------------------------- the wish: a trip

## A new trip: its place, the days in the windows and what the robot was taught before (its memory). The lamps and
## the dots start again.
func _new_wish() -> void:
	place = _pick_place()
	var n: int = STEPS[grow] if grow < STEPS.size() else 1 + randi() % 3
	setup = roll_wish(n, PLACE_WEATHERS[place])
	memory.clear()
	for i in setup["seen"].size():
		_remember(setup["items"][i], setup["seen"][i][1], false)
	days.assign(setup["days"])
	dressed.clear()
	shown.clear()
	judged.clear()
	matched.clear()
	for i in DAY_COUNT:
		dressed.append({})
		shown.append({})
		judged.append(false)
		matched.append({})
	runs.clear()
	best = 0
	step = ""
	star = _star_weather()


## The first trips go to each place in turn (the room grows it); after that, any place but the last one.
func _pick_place() -> String:
	if grow < PLACES.size():
		return PLACES[grow]
	var others: Array[String] = PLACES.filter(func(p): return p != place)
	return others[randi() % others.size()]


## A trip with gap `n` (see STEPS) in weathers `ws`: {seen: [[spec, weather]], items, days, missing}. Every weather of
## the place comes up at least once (a fair test); a missed piece's weather always does.
func roll_wish(n: int, ws: Array) -> Dictionary:
	var kinds: Array = Clothes.KINDS.keys()
	kinds.shuffle()
	var missing: Array = []
	var miss_w := ""
	if n == 0:
		miss_w = ws[randi() % ws.size()]
		for k in kinds:
			if Clothes.KINDS[k]["weather"] == miss_w:
				missing.append(k)
	else:
		var want := 1 if n == 1 else 2 if n == 2 else ws.size()
		var used := {}
		for k in kinds:
			var w: String = Clothes.KINDS[k]["weather"]
			if missing.size() < want and w in ws and not used.has(w):
				missing.append(k)
				used[w] = true
	var seen := []
	for k in Clothes.KINDS:
		if k in missing:
			continue
		for copy in (2 if randf() < EXTRA_CHANCE else 1):
			var spec: String = k
			if randf() < TINT_CHANCE:
				spec = k + ":" + SHELF_COLOURS[randi() % SHELF_COLOURS.size()]
			seen.append([spec, Clothes.KINDS[k]["weather"]])
	seen.shuffle()
	var items := []
	for s in seen:
		items.append(make_item(s[0]))
	var d := []
	if n == 0:
		var others: Array = ws.filter(func(w): return w != miss_w)
		for i in (2 + randi() % 2):
			d.append(miss_w)
		while d.size() < DAY_COUNT:
			d.append(others[randi() % others.size()])
	else:
		d = ws.duplicate()
		while d.size() < DAY_COUNT:
			d.append(ws[randi() % ws.size()])
	d.shuffle()
	return {"seen": seen, "items": items, "days": d, "missing": ",".join(PackedStringArray(missing))}


## The weather the robot gets wrong on the most test days (the first of them on a tie): the wish cloud's picture.
func _star_weather() -> String:
	var count := {}
	var first := ""
	for w in days:
		if Clothes.feel_for(_worn_of(outfit(w)), w) != "":
			count[w] = count.get(w, 0) + 1
			if first == "":
				first = w
	var out := first if first != "" else days[0]
	for w in count:
		if count[w] > count.get(out, 0):
			out = w
	return out


# ---------------------------------------------------------------- the robot's memory

## The robot remembers `item` for `weather`: one piece per weather and place (the newest), and a kind only for one
## weather (shown for a new one, it moves there). So it dresses a doll for a weather in the last piece shown for each
## place (the nearest remembered piece is always the same kind), and showing the right piece always fixes that place.
func _remember(item: Dictionary, weather: String, kids := true) -> void:
	var slot := Clothes.slot_of(item)
	for j in range(memory.size() - 1, -1, -1):
		var m: Dictionary = memory[j]
		if (m["weather"] == weather and m["slot"] == slot) or (m["item"]["kind"] == item["kind"] and m["weather"] != weather):
			memory.remove_at(j)
	memory.append({"item": item, "weather": weather, "slot": slot, "features": Clothes.features(item), "kids": kids})


## What the robot gets wrong on this wish's days: [{weather, slot, kind (the piece that puts it right)}].
func needs() -> Array:
	var sig := hash([memory, days])
	if sig == _needs_sig and _needs_sig != 0:
		return _needs
	_needs_sig = sig
	_needs = []
	var ws: Array[String] = []
	for w in days:
		if not w in ws:
			ws.append(w)
	for w in ws:
		var on := _worn_of(outfit(w))
		for slot in Clothes.SLOTS:
			if Clothes.slot_ok(on, slot, w):
				continue
			for k in Clothes.KINDS:
				if Clothes.KINDS[k]["slot"] == slot and Clothes.KINDS[k]["weather"] == w:
					_needs.append({"weather": w, "slot": slot, "kind": k})
	return _needs


## Whether `item`, put on a doll dressed for its own weather, puts right a place the robot gets wrong.
func helps(item: Dictionary) -> bool:
	for nd in needs():
		if nd["kind"] == item["kind"]:
			return true
	return false


# ---------------------------------------------------------------- places

func memory_pos(i: int) -> Vector2:
	var w: String = memory[i]["weather"]
	var rank := 0
	var n := 0
	for j in memory.size():
		if memory[j]["weather"] == w:
			if j < i:
				rank += 1
			n += 1
	var a: float = (PLAY_MEMORY_ANGLES_RING if ring else PLAY_MEMORY_ANGLES)[w]
	a += (rank - (n - 1) / 2.0) * (MEMORY_STEP_RING if ring else MEMORY_STEP)
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * (MEMORY_R_RING if ring else MEMORY_R)


func memory_sign_pos(weather: String) -> Vector2:
	if ring:
		return CENTRE + Vector2.from_angle(deg_to_rad(PLAY_MEMORY_ANGLES_RING[weather])) * (MEMORY_R_RING + 52.0)
	return CENTRE + Vector2.from_angle(deg_to_rad(PLAY_MEMORY_ANGLES[weather])) * (MEMORY_R + 40.0)


func _lay_out() -> void:
	super()
	if ring:
		day_angles.assign(PLAY_RING_ANGLES)


## The scenery (the windows show the trip's place) is drawn again when the place or the room's look changes.
func _scenery_key() -> Array:
	return super() + [place, grow]


# ---------------------------------------------------------------- testing

## Pull the lever: a test run starts (unless one is running, or a wish is coming true). Never blocked otherwise.
func pull() -> void:
	lever_pull = 0.5
	Sfx.play("pop", 0.7)
	if phase != Phase.READY or play != "play":
		return
	phase = Phase.RUN
	phase_time = 0.0
	goal_reached()   # a test run started: the tutorial hand waits again
	runs.append([])
	if runs.size() > LAMP_ROWS:
		runs.pop_front()
	taught_since_run = 0
	button_hint = ""
	for k in part_in.size():
		part_in[k] = false
	for i in DAY_COUNT:
		dressed[i] = {}
		shown[i] = {}
		judged[i] = false
		matched[i] = {}
	run_i = 0
	_start_day()


func _end_run() -> void:
	step = ""
	var right := 0
	for r in runs[-1]:
		if r:
			right += 1
	phase = Phase.READY
	phase_time = 0.0
	ready_time = 0.0
	hint_time = 0.0
	if right > best:
		best = right
		if right < DAY_COUNT:
			Sfx.play("sparkle", 0.9 + 0.05 * right)
	if right == DAY_COUNT:
		_cheer()


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	talk_lesson(TALK_KEY, _talk_thought())


## The wish came true: the room grows (a new look, the next place and, while there are any, a new toy) and the next
## trip comes, with new clothes on the shelf.
func _grow() -> void:
	grow += 1
	look = grow if grow < LOOKS.size() else Looks.pick(grow + 1, LOOKS.size(), true, look)
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	robot.set_mood("happy", 0.8)
	_new_wish()
	_place_toys()
	for i in shelf.size():   # new clothes for the new trip, popping in one after another
		var c = shelf[i]
		if c != null and is_instance_valid(c) and c.state == "shelf":
			_vanish(c)
			shelf[i] = null
			refill_in[i] = 0.3 + 0.1 * i
	_early_play_pics()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


func _step(delta: float) -> void:
	super(delta)
	_step_toys(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	match play:
		"cheer":
			if phase_time > CHEER_SECONDS and not talk.reading():
				_grow()
		"play":
			_ensure_t += delta
			if _ensure_t >= ENSURE_EVERY:
				_ensure_t = 0.0
				_make_sure_helpful()


## Never stuck: while the robot still gets something wrong, a piece that helps is always out. If none is on the shelf
## or the table (nor in a hand), a plain piece on the shelf makes way for one.
func _make_sure_helpful() -> void:
	if needs().is_empty():
		return
	for c in _grabbable():
		if helps(c.item):
			return
	for t in touches.values():
		var held = t["card"]
		if held != null and is_instance_valid(held) and helps(held.item):
			return
	var spare: Array[int] = []
	for i in shelf.size():
		var c = shelf[i]
		if c != null and is_instance_valid(c) and c.state == "shelf":
			spare.append(i)
	if spare.is_empty():
		return   # (the shelf is refilling: its new pieces are picked to help)
	var i: int = spare[randi() % spare.size()]
	_vanish(shelf[i])
	shelf[i] = null
	_fill_shelf(i)


## While nothing is happening: something new was shown, so the robot tests by itself once the table is quiet; and
## after PLAY_HINT_AFTER seconds with no progress, soft nudges (the lever, a weather button, a piece that helps).
func _process_ready(delta: float) -> void:
	ready_time += delta
	hint_time += delta
	if play != "play":
		return
	if taught_since_run > 0 and time - last_touch > AUTO_TEST and not _any_held() and time - goal_at > AUTO_TEST:
		robot.set_mood("think", 0.6)
		pull()
		return
	if runs.is_empty() or hint_time < HINT_EVERY:
		return
	hint_time = 0.0
	if taught_since_run > 0:
		lever_hint = 1.2   # something new was shown: test again
		return
	if time - goal_at < PLAY_HINT_AFTER:
		return
	var ww := wrong_weathers()
	if not ring and not ww.is_empty() and not doll_weather in ww:
		button_hint = ww[0]   # that weather's button glows softly: "dress the doll for this"
		button_hint_time = 0.0
		return
	for c in _grabbable():
		if helps(c.item):
			c.squish(1.2)


func _has_progress() -> bool:
	return grow > 0 or not runs.is_empty() or taught > 0


# ---------------------------------------------------------------- the guide

func _tutorial_on() -> bool:
	return _hand_ready()


func _hand_ready() -> bool:
	return play == "play" and super()


func _demo_level() -> Variant:
	return 0


## The guided round: the lever, then (after the robot's first test) the weather and a piece that helps, then the lever
## again. Taught once the robot has been tested twice (or a wish came true).
func _guide_taught() -> bool:
	return grow > 0 or runs.size() >= 2


func _tutorial_move() -> Dictionary:
	if play != "play":
		return {}
	if _guide_taught() and time - goal_at < PLAY_HINT_AFTER:
		return {}
	return super()


# ---------------------------------------------------------------- toys

## The toys this far grown, each where it has the most room (clear of the windows, the dolls, the shelves, the levers,
## the robot and its memory, the house buttons and the other toys).
func _place_toys() -> void:
	var n := mini(grow, TOYS.size())
	for i in n:
		var name: String = TOYS[i]
		if toys.has(name):
			continue
		var at := _find_spot(toy_r())
		toys[name] = {"pos": at, "rot": _toy_rot(at), "in": 0.0, "t": 99.0, "seat": _nearest_doll(at), "feel": ""}


func toy_scale() -> float:
	return TOY_SCALE_RING if ring else 1.0


func toy_r() -> float:
	return TOY_R * toy_scale()


## 1 player: upright for the kid at the bottom (as the doll); more: upright from the edge nearest it (it often stands
## between two seats, so both can see it).
func _toy_rot(at: Vector2) -> float:
	return facing(at) if ring else 0.0


func _nearest_doll(at: Vector2) -> int:
	var out := 0
	for seat in doll_count():
		if at.distance_to(doll_pos(seat)) < at.distance_to(doll_pos(out)):
			out = seat
	return out


## Everything a toy keeps clear of: [spot, radius].
func toy_blocks() -> Array:
	var out := [[CENTRE, Robot.BODY_R + 46.0], [CENTRE + WishCloud.AT, 100.0]]
	for w in Clothes.WEATHERS:
		var sp := memory_sign_pos(w)
		out.append([sp, 26.0])
		out.append([CENTRE + (sp - CENTRE) * 0.8, 46.0])   # its group of pieces, between the sign and the robot
	for i in DAY_COUNT:
		out.append([day_pos(i), (WINDOW.y / 2.0 + 22.0) * day_scale])
		for row in LAMP_ROWS:
			out.append([lamp_pos(row, i), 12.0])
	if not ring:   # the sill under the windows, the wooden shelves and the rug
		for k in 15:
			var a := deg_to_rad(lerpf(DAY_ANGLES[0] - 14.0, DAY_ANGLES[-1] + 14.0, k / 14.0))
			out.append([CENTRE + Vector2.from_angle(a) * (DAY_R + 6.0), (WINDOW.y + 52.0) / 2.0])
		for run in shelf_runs():
			for k in 9:
				var a := deg_to_rad(lerpf(run[0], run[1], k / 8.0))
				out.append([CENTRE + Vector2.from_angle(a) * SHELF_R, 73.0])
		out.append([RUG_AT, RUG_R])
	for i in lever_spots.size():
		out.append([lever_pos(i), LEVER_HIT])
	for i in shelf_spots.size():
		out.append([shelf_pos(i), SLOT_R + 6.0])
	for seat in doll_count():
		out.append([doll_pos(seat), doll_r() * 1.45])
		for w in Clothes.WEATHERS:
			out.append([button_pos(w, seat), button_r() + 8.0])
		if ring:
			out.append([light_pos(seat), Players.LIGHT_R * 1.9])
	for h in house_spots():
		out.append([h, HomeButton.R + 10.0])
	for t in toys.values():
		out.append([t["pos"], toy_r()])
	return out


## The spot on the table where a thing of size `r` has the most room (up to a little more than it needs; then the
## one nearer the middle, in reach from every side).
func _find_spot(r: float) -> Vector2:
	var blocks := toy_blocks()
	var best_p := CENTRE + Vector2(260, 0)
	var best_score := -INF
	for x in range(60, 1021, 20):
		for y in range(60, 1021, 20):
			var p := Vector2(x, y)
			var d := p.distance_to(CENTRE)
			if d > TABLE_R - 40.0 - r:
				continue
			var room := INF
			for b in blocks:
				room = minf(room, p.distance_to(b[0]) - b[1])
			var score := minf(room, r + 24.0) - d * 0.02
			if score > best_score:
				best_score = score
				best_p = p
	return best_p


func toy_at(p: Vector2) -> String:
	for name in toys:
		if p.distance_to(toys[name]["pos"]) <= toy_r():
			return name
	return ""


func _tap(p: Vector2) -> bool:
	if super(p):
		return true
	match toy_at(p):
		"mirror":
			tap_mirror()
			return true
		"chest":
			open_chest()
			return true
	return false


## The mirror: the doll spins in it, and it shows how the doll would really feel outside (a missing piece counts):
## dressed right, a happy chime and sparkles; not yet, a soft "oops" and its feeling's glow.
func tap_mirror() -> void:
	var m: Dictionary = toys["mirror"]
	m["t"] = 0.0
	var seat: int = m["seat"]
	m["feel"] = Clothes.feel_for(worns[seat], doll_weathers[seat])
	robot.look_at_pos = m["pos"]
	if m["feel"] == "":
		Sfx.play("happy", 1.1)
		robot.set_mood("happy", 0.8)
	else:
		Sfx.play("oops", 1.1)


## The dress-up chest: the lid opens and a surprise piece hops out onto the table (a new look; now and then one that
## helps the robot), for anyone to put on the doll.
func open_chest() -> void:
	var ch: Dictionary = toys["chest"]
	Sfx.play("poke", 0.9)
	if time < chest_next:
		return
	chest_next = time + CHEST_GAP
	ch["t"] = 0.0
	var pool := shelf_pool()
	var spec: String = pool[randi() % pool.size()]
	var nd := needs()
	if not nd.is_empty() and randf() < 0.5:
		var k: String = nd[randi() % nd.size()]["kind"]
		spec = k if randf() < 0.4 else k + ":" + SHELF_COLOURS[randi() % SHELF_COLOURS.size()]
	var from: Vector2 = ch["pos"] + Vector2(0, -20).rotated(ch["rot"])
	var c := _new_card(make_item(spec), from)
	c.shown = _shelf_pic(spec)
	c.state = "rest"
	c.scale = Vector2.ONE * 0.2
	c.squish(1.0)
	c.target_pos = _chest_landing()
	c.target_rot = facing(c.target_pos)
	resting.append(c)
	while resting.size() > RESTING_MAX:
		_vanish(resting.pop_front())
	Sfx.play("pop", 1.2)


## Where a surprise piece lands: round the chest, where it has the most room (clear of what takes taps, the shelf and
## the other pieces on the table), a little different each time.
func _chest_landing() -> Vector2:
	var ch: Dictionary = toys["chest"]
	var blocks := _rest_blocks()
	for i in shelf_spots.size():
		blocks.append([shelf_pos(i), Card.SIZE * 0.9])
	for c in resting:
		if is_instance_valid(c):
			blocks.append([c.target_pos, Card.SIZE * 0.8])
	var best_p: Vector2 = ch["pos"]
	var best_room := -INF
	var turn := randf() * TAU
	for k in 12:
		var p: Vector2 = ch["pos"] + Vector2.from_angle(turn + k * TAU / 12.0) * (toy_r() + 72.0)
		if p.distance_to(CENTRE) > RestSpot.EDGE:
			continue
		var room := INF
		for b in blocks:
			room = minf(room, p.distance_to(b[0]) - b[1])
		if room > best_room:
			best_room = room
			best_p = p
	return RestSpot.clear(best_p, _rest_blocks())


## Pieces let go on the table keep off the toys and the robot's memory too.
func _rest_blocks() -> Array:
	var out := super()
	for t in toys.values():
		out.append([t["pos"], toy_r() + Card.SIZE * 0.3])
	for w in Clothes.WEATHERS:
		out.append([memory_sign_pos(w), 22.0 + Card.SIZE * 0.35])
	for i in memory.size():
		out.append([memory_pos(i), _mem_r() + Card.SIZE * 0.35])
	return out


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
		t["t"] += delta
	if toys.has("mirror"):   # the mirror shows the doll nearest it as it is now
		var m: Dictionary = toys["mirror"]
		if m["t"] > TWIRL_SECONDS:
			m["feel"] = Clothes.feel_for(worns[m["seat"]], doll_weathers[m["seat"]])


# ---------------------------------------------------------------- pictures

## Everything this wish shows that the opening didn't make: the wish cloud for each dot count, the windows and the
## doll's backdrop at this place, and the toys. Made as the room opens or grows (a stage change), never in play.
func _early_play_pics() -> void:
	var pics := []
	for d in DAY_COUNT + 1:
		pics.append([_wish_key(d), WISH_HALF, _paint_wish.bind(place, star, d)])
	for w in Clothes.WEATHERS:
		var list := [_pic_backdrop(w)]
		if not ring:
			list.append(_pic_window(w))
		for pic in list:
			var paint: Callable = pic[2]
			pics.append([pic[0], pic[1], func(): paint.call(cv)])
	pics.append(["playtest mirror", MIRROR_HALF, _paint_mirror])
	pics.append(["playtest mirror shine", GLASS, _paint_shine])
	for open in [false, true]:
		pics.append(["playtest chest %s" % open, CHEST_HALF, _paint_chest.bind(open)])
	early_pics(pics)


func _wish_key(d: int) -> String:
	return "playtest wish %s %s %d" % [place, star, d]


func _pic_window(w: String) -> Array:
	return ["playtest window %s %s %.2f" % [place, w, day_scale], WINDOW / 2.0 + Vector2(10, 10),
		_stamp_paint.bind(_paint_window.bind(w))]


func _pic_backdrop(w0: String) -> Array:
	var r := doll_r()
	return ["playtest backdrop %s %s %.1f" % [place, w0, r], Vector2(r * 1.45 + 3.0, r * 1.42 + 7.0),
		_stamp_paint.bind(_paint_backdrop.bind(r, w0))]


func _draw_kids_corners() -> void:
	_show_stamps("corners", hash([doll_weathers, part_in, ring, round_id, corner_turn, doll_count(), place]), _build_corners)


## A window: its frame, the sky, the trip's place under that day's weather, and the weather.
func _paint_window(w: String) -> void:
	var rect := Rect2(-WINDOW / 2.0, WINDOW)
	Things._soft_poly(cv, _rect_pts(rect.grow(6.0)), 18.0, Color("c9a27a"))   # the frame
	Things._soft_poly(cv, _rect_pts(rect), 14.0, Clothes.SKY[w])
	paint_place(cv, place, w, rect, _round_rect(rect.grow(-3.0), 12.0))
	Clothes.draw_weather(cv, w, Vector2(0, -52), 26.0)


## The kids' doll's backdrop: the sky of its weather with the trip's place along the bottom.
func _paint_backdrop(r: float, w0: String) -> void:
	super(r, w0)
	var rect := Rect2(-r * 1.4, -r * 1.38, r * 2.8, r * 2.76)
	paint_place(cv, place, w0, rect, _ellipse_pts(Vector2.ZERO, r * 1.4, r * 1.38))


## Place `pl` under weather `w`, in `rect` (its ground along the bottom, a few soft things at the sides and back),
## cut to the polygon `clip`. Pale and soft, so a doll in front of it stands out.
static func paint_place(ci: CanvasItem, pl: String, w: String, rect: Rect2, clip: PackedVector2Array) -> void:
	var x0 := rect.position.x
	var y1 := rect.end.y
	var W := rect.size.x
	var H := rect.size.y
	var gy := y1 - H * 0.26   # the ground's top
	var shapes := []   # [points, colour]
	match pl:
		"park":
			shapes.append([_ellipse_pts(Vector2(x0 + W * 0.22, y1 + H * 0.06), W * 0.58, H * 0.36), Color("a9d197")])
			shapes.append([_ellipse_pts(Vector2(x0 + W * 0.86, y1 + H * 0.1), W * 0.55, H * 0.3), Color("8cc084")])
			var tree := Vector2(x0 + W * 0.14, gy - H * 0.06)
			shapes.append([_rect_poly(Rect2(tree + Vector2(-W * 0.018, 0), Vector2(W * 0.036, H * 0.1))), Color("a9795a")])
			shapes.append([_ellipse_pts(tree, W * 0.1, H * 0.075), Color("6fa866")])
		"beach":
			shapes.append([_rect_poly(Rect2(x0 - 2.0, gy - H * 0.1, W + 4.0, H * 0.14)), Color("8fc9e0")])
			shapes.append([_rect_poly(Rect2(x0 - 2.0, gy - H * 0.1, W + 4.0, H * 0.025)), Color("c3e4ef")])
			var sand := PackedVector2Array()
			for i in 9:
				var t := i / 8.0
				sand.append(Vector2(x0 - 2.0 + (W + 4.0) * t, gy + H * 0.02 * sin(t * PI * 2.0)))
			sand.append(Vector2(x0 + W + 2.0, y1 + 2.0))
			sand.append(Vector2(x0 - 2.0, y1 + 2.0))
			shapes.append([sand, Color("f3dcaa")])
			var um := Vector2(x0 + W * 0.84, gy - H * 0.08)   # a beach umbrella at the side
			shapes.append([_rect_poly(Rect2(um + Vector2(-W * 0.01, 0), Vector2(W * 0.02, H * 0.16))), Color("c99566")])
			var canopy := PackedVector2Array()
			for i in 9:
				canopy.append(um + Vector2(cos(PI + PI * i / 8.0) * W * 0.13, sin(PI + PI * i / 8.0) * H * 0.06))
			shapes.append([canopy, Color("f08a9b")])
		"mountain":
			var big := PackedVector2Array([Vector2(x0 - W * 0.05, gy), Vector2(x0 + W * 0.3, y1 - H * 0.6), Vector2(x0 + W * 0.66, gy)])
			var small := PackedVector2Array([Vector2(x0 + W * 0.45, gy), Vector2(x0 + W * 0.78, y1 - H * 0.5), Vector2(x0 + W * 1.08, gy)])
			shapes.append([big, Color("b7c3cf")])
			shapes.append([small, Color("a7b4c2")])
			for pk in [[big, 0.3], [small, 0.28]]:   # snowy tops
				var p: PackedVector2Array = pk[0]
				var k: float = pk[1]
				shapes.append([PackedVector2Array([p[1], p[1].lerp(p[2], k), p[1].lerp(p[0], k)]), Color("f7fafc")])
			shapes.append([_rect_poly(Rect2(x0 - 2.0, gy, W + 4.0, H * 0.3)), Color("a9c98f")])
		"town":
			for hs in [[0.02, 0.22, 0.2, Color("f6b48f"), Color("d9875e")], [0.74, 0.24, 0.24, Color("9cc9e8"), Color("c98f58")],
					[0.26, 0.15, 0.14, Color("f7d46b"), Color("e27d8c")]]:
				var hx: float = x0 + W * hs[0]
				var hw: float = W * hs[1]
				var hh: float = H * hs[2]
				var body := Rect2(hx, gy - hh, hw, hh)
				shapes.append([_rect_poly(body), hs[3]])
				shapes.append([PackedVector2Array([Vector2(hx - hw * 0.08, gy - hh), Vector2(hx + hw * 0.5, gy - hh - hw * 0.5),
					Vector2(hx + hw * 1.08, gy - hh)]), hs[4]])
				shapes.append([_rect_poly(Rect2(hx + hw * 0.3, gy - hh * 0.75, hw * 0.4, hh * 0.32)), Color("fffaf2")])
			shapes.append([_rect_poly(Rect2(x0 - 2.0, gy, W + 4.0, H * 0.3)), Color("d9cfc2")])
	for s in shapes:
		var col := _weather_tint(s[1], w)
		for piece in Geometry2D.intersect_polygons(s[0], clip):
			ci.draw_colored_polygon(piece, col)


## A place's colour under weather `w`: snow whitens it, rain greys it a little; all a little towards the sky, soft.
static func _weather_tint(c: Color, w: String) -> Color:
	match w:
		"snow":
			c = c.lerp(Color("f4f7fb"), 0.6)
		"rain":
			c = c.darkened(0.1).lerp(Color("b9c6d3"), 0.25)
	return c.lerp(Clothes.SKY[w], 0.2)


static func _ellipse_pts(at: Vector2, rx: float, ry: float, n := 28) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := i * TAU / n
		out.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	return out


static func _rect_poly(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


static func _round_rect(r: Rect2, rad: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var corners := [[r.end - Vector2(rad, rad), 0.0], [Vector2(r.position.x + rad, r.end.y - rad), PI / 2.0],
		[r.position + Vector2(rad, rad), PI], [Vector2(r.end.x - rad, r.position.y + rad), PI * 1.5]]
	for c in corners:
		for i in 5:
			out.append(c[0] + Vector2.from_angle(c[1] + i * PI / 8.0) * rad)
	return out


## The wish cloud (WishCloud): the trip as a little picture (its place under the weather the robot is least ready for),
## a "?" and a dot per test doll come out right.
func _paint_wish(pl: String, w: String, d: int) -> void:
	WishCloud.paint(cv, func(ci: CanvasItem, at: Vector2, r: float): paint_trip(ci, pl, w, at, r), d, DAY_COUNT)


## The trip picture: a little framed view of place `pl` under weather `w`, about `r` big round `at`.
static func paint_trip(ci: CanvasItem, pl: String, w: String, at: Vector2, r0: float) -> void:
	var r := r0 * 1.15
	var rect := Rect2(at - Vector2(r * 1.15, r * 0.95), Vector2(r * 2.3, r * 1.9))
	ci.draw_colored_polygon(_round_rect(rect.grow(3.0), 9.0), Color("c9a27a"))
	var inner := _round_rect(rect, 7.0)
	ci.draw_colored_polygon(inner, Clothes.SKY[w])
	paint_place(ci, pl, w, rect, inner)
	Clothes.draw_weather(ci, w, at + Vector2(0, -r * 0.3), r * 0.62)


func _draw() -> void:
	make_early_pics()
	super()
	for name in toys:
		_draw_toy(name)
	_draw_wish_cloud()


func _draw_wish_cloud() -> void:
	var at := CENTRE + WishCloud.AT
	if play == "play" and cloud_pop < 0.0:
		stamp(_wish_key(best), WISH_HALF, _paint_wish.bind(place, star, best), at + Vector2(0, WishCloud.bob(time)))
		return
	var sw := WishCloud.swell(cloud_pop)   # a wish came true: the cloud swells and fades
	if not sw.is_empty():
		Stamp.draw(cv, _wish_key(DAY_COUNT), WISH_HALF, _stamp_paint.bind(_paint_wish.bind(place, star, DAY_COUNT)), at,
			0.0, Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])


func _draw_toy(name: String) -> void:
	var t: Dictionary = toys[name]
	var k: float = t["in"]
	var s := 1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0   # pops in, a little big, then settles
	s *= minf(1.0, k * 3.0) * toy_scale()
	if s <= 0.01:
		return
	var at: Vector2 = t["pos"]
	var rot: float = t["rot"]
	if name == "chest":
		var open: bool = t["t"] < CHEST_OPEN
		var hop := sin(clampf(t["t"] / CHEST_OPEN, 0.0, 1.0) * PI) * 0.06 if open else 0.0
		Stamp.draw(cv, "playtest chest %s" % open, CHEST_HALF, _stamp_paint.bind(_paint_chest.bind(open)), at, rot,
			Color.WHITE, Vector2(1.0 + hop, 1.0 - hop) * s)
		return
	# The mirror: its frame, then the doll in it (as the kids' doll's own pictures, smaller), then a shine.
	var seat: int = t["seat"]
	var w: String = doll_weathers[seat]
	var feel: String = t["feel"]
	if t["t"] < 1.2 and feel != "":   # not dressed right yet: a soft glow of its feeling, fading
		cv.draw_circle(at, toy_r() + 8.0, Color(Clothes.FEEL_GLOW[feel], 0.5 * (1.0 - t["t"] / 1.2)))
	Stamp.draw(cv, "playtest mirror", MIRROR_HALF, _stamp_paint.bind(_paint_mirror), at, rot, Color.WHITE, Vector2.ONE * s)
	var glass: Vector2 = at + GLASS_AT.rotated(rot) * s
	var bd := _pic_backdrop(w)
	var r := doll_r()
	Stamp.draw(cv, bd[0], bd[1], bd[2], glass, rot, Color.WHITE, Vector2(GLASS.x / (r * 1.4), GLASS.y / (r * 1.38)) * s * 0.97)
	var spin := 1.0
	if t["t"] < TWIRL_SECONDS:   # a spin: it narrows and widens again, twice, smoothly
		spin = maxf(0.08, absf(cos(t["t"] / TWIRL_SECONDS * TAU)))
	var ds := MIRROR_DOLL * DOLL_R / r * s
	var xf := Transform2D(rot, Vector2(spin, 1.0) * ds, 0.0, glass + Vector2(0, 0.1 * r * ds).rotated(rot))
	var out := []
	_add_doll(out, xf, Vector2.ZERO, r, worns[seat], feel)
	for d: Array in out:
		Stamp.draw(cv, d[0], d[1], d[2], d[3], d[4], Color.WHITE, d[5])
	Stamp.draw(cv, "playtest mirror shine", GLASS, _stamp_paint.bind(_paint_shine), glass, rot, Color.WHITE, Vector2.ONE * s)
	if t["t"] < 1.2 and feel == "":   # dressed right: a few sparkles round the frame, rising and fading
		var f: float = t["t"] / 1.2
		for i in 5:
			var a := i * TAU / 5.0 + 0.6
			var p := at + Vector2(cos(a) * 58.0, sin(a) * 74.0 - 18.0 * f).rotated(rot) * s
			_sparkle_star(p, 9.0 * (1.0 - f * 0.5) * s, Color("f7d46b", 1.0 - f))


func _sparkle_star(p: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(p + Vector2.from_angle(i * PI / 4.0 - PI / 2.0) * (r if i % 2 == 0 else r * 0.4))
	cv.draw_colored_polygon(pts, col)


## The mirror, centred on (0, 0): an oval wooden frame on a little stand, its glass pale (the doll is drawn over).
func _paint_mirror() -> void:
	Items._ellipse(cv, Vector2(0, 70), 34.0, 7.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-26, 58), Vector2(26, 58), Vector2(30, 72), Vector2(-30, 72)]), 4.0,
		Color("c98f58"))   # the stand
	cv.draw_line(Vector2(0, GLASS_AT.y + GLASS.y), Vector2(0, 60), Color("a9795a"), 8.0)
	Items._ellipse(cv, GLASS_AT + Vector2(0, 4), GLASS.x + 12.0, GLASS.y + 12.0, Color(0, 0, 0, 0.07))
	Items._ellipse(cv, GLASS_AT, GLASS.x + 12.0, GLASS.y + 12.0, Color("c9a27a"))   # the frame
	Items._ellipse(cv, GLASS_AT, GLASS.x + 6.0, GLASS.y + 6.0, Color("e0bf94"))
	Items._ellipse(cv, GLASS_AT, GLASS.x, GLASS.y, Color("eef5f9"))   # the glass
	cv.draw_circle(GLASS_AT + Vector2(0, -GLASS.y - 9.0), 6.0, Color("e27d8c"))   # a little bow on top


## The mirror's shine, over the doll in it: two soft streaks across the glass.
func _paint_shine() -> void:
	cv.draw_line(Vector2(-26, -20), Vector2(-10, -40), Color(1, 1, 1, 0.55), 6.0)
	cv.draw_line(Vector2(-28, -2), Vector2(-20, -12), Color(1, 1, 1, 0.45), 4.0)


## The dress-up chest, centred on (0, 0): a wooden box with bands; open, its lid stands up behind and colourful
## clothes peep out.
func _paint_chest(open: bool) -> void:
	Items._ellipse(cv, Vector2(0, 44), 50.0, 9.0, Color(0, 0, 0, 0.08))
	var lid := Color("b97f4c")
	if open:
		Things._soft_poly(cv, PackedVector2Array([Vector2(-46, -54), Vector2(46, -54), Vector2(44, -18), Vector2(-44, -18)]),
			8.0, lid)
		Things._soft_poly(cv, PackedVector2Array([Vector2(-40, -48), Vector2(40, -48), Vector2(38, -22), Vector2(-38, -22)]),
			6.0, Color("8a5a3a"))
		for c in [[Vector2(-22, -14), Color("e27d8c")], [Vector2(0, -18), Color("9cc9e8")], [Vector2(22, -14), Color("f7d46b")]]:
			cv.draw_circle(c[0], 13.0, c[1])   # clothes peeping out
	Things._soft_poly(cv, PackedVector2Array([Vector2(-48, -14), Vector2(48, -14), Vector2(46, 40), Vector2(-46, 40)]), 9.0,
		Color("c98f58"))   # the box
	for y in [2.0, 24.0]:
		cv.draw_line(Vector2(-46, y), Vector2(46, y), Color("b97f4c"), 3.0)
	for x in [-30.0, 30.0]:
		Things._soft_poly(cv, PackedVector2Array([Vector2(x - 6, -14), Vector2(x + 6, -14), Vector2(x + 6, 40), Vector2(x - 6, 40)]),
			2.0, Color("e0bf94"))   # bands
	if not open:
		Things._soft_poly(cv, PackedVector2Array([Vector2(-50, -36), Vector2(50, -36), Vector2(48, -12), Vector2(-48, -12)]),
			9.0, lid)   # the lid, shut
		for x in [-30.0, 30.0]:
			Things._soft_poly(cv, PackedVector2Array([Vector2(x - 6, -36), Vector2(x + 6, -36), Vector2(x + 6, -12),
				Vector2(x - 6, -12)]), 2.0, Color("e0bf94"))
	cv.draw_circle(Vector2(0, -12 if not open else -8), 7.0, Color("f2c14e"))   # the clasp
	cv.draw_circle(Vector2(0, -12 if not open else -8), 3.0, Color("c98f58"))
