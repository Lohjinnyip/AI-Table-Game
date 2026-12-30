extends "res://scripts/game_helpers.gd"
## World 9, "Busy road", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: "make all 14 world like sandbox
## but with tasks that is like up for the user to figureout with a little guide"). AI idea: many tiny helpers each
## vote (a simple neural network); each helper adds up the votes on its wires; when the robot is wrong it changes its
## wires a little.
##
## No levels and nothing to finish. The station is busy from the start and never closes:
##   Play:   vehicles wait in a line (all 12 kinds come, in a new order each visit) and pull in at the station one by
##           one. The clue lamps light for the vehicle, the votes run down the wires and the helpers (road, sky, sea)
##           light up; the vehicle drives to the home whose helper lit. Kids can tap any knob any time (none, thin,
##           thick, red) and watch the helpers change their minds. A vehicle that went the wrong way (or that no helper
##           or two helpers wanted) waits with a "?": kids drag it to its right home, and the robot nudges the wires
##           of every helper that was wrong (the knobs glow: you see them change). A wrong home says no (a bonk) and
##           teaches nothing. A tap on any vehicle honks or toots.
##   Wish:   the robot's thought cloud shows one vehicle (later two or three, from different homes) and dots. Each
##           time the helpers send that kind home right by themselves, a dot fills. Every wish starts the robot on
##           fresh, muddled wires (it gets the wished kind wrong at first), and each wish is a different home than the
##           last; which home comes first is new each visit.
##   Grows:  each wish done: a dance, the lesson, Team.star(), a new time of day (LOOKS) and, the first three times,
##           something new: a harbour (tap the lighthouse: a boat or submarine joins the line), an airport (tap the
##           tower: something that flies joins the line), then rush hour (a longer line, a traffic light to hold a
##           vehicle at the station while kids look at the votes; it turns green by itself). Wishes grow from 3 dots
##           and one kind to 5 dots and three kinds.
## Never stuck: vehicles keep coming (the wished kinds every other vehicle), a vehicle left waiting for help drives
## off after FIX_WAIT and comes back later, and a robot that is wrong learns from every fix, so every wish ends.
## The hint hand shows the first fix as the space opens (the first vehicle is always the wished one, sent wrong),
## then only after HINT_AFTER seconds with no progress on a quiet table.
## 2 to 4 players: the base game's team layout (each kid's pad wires their own clues of every helper; the helpers sit
## round the station in the middle; a vehicle to fix parks by a kid without its home's gate, and goes home on any
## kid's gate or on its helper in the middle). Toys are placed where they are clear of every pad.

const TALK_KEY := "play_helpers"
const TOYS: Array[String] = ["harbour", "airport", "rush"]
const CHEER_SECONDS := 2.6
const HINT_AFTER := 20.0
const FIX_WAIT := 15.0         # a vehicle nobody helps drives off after this long (and comes back later)
const RED_SECONDS := 5.0       # the traffic light turns green by itself after this long
const CALL_GAP := 1.0          # seconds between vehicles a toy calls
const DECK_SCALE := 0.6
const DECK_1P: Array[Vector2] = [Vector2(412, 300), Vector2(302, 256), Vector2(205, 302)]
const DECK_MULTI_A: Array[float] = [-PI * 0.75, -PI * 0.25, PI * 0.75]
const DECK_MULTI_R := 200.0
const ENTRY_1P := Vector2(222, 190)   # where a new vehicle drives in from (1 player): the road at the top left
const CLOUD_1P := Vector2(668, 160)
const LIGHT_1P := Vector2(640, 296)
const LIGHT_MULTI := 190.0     # 2 to 4 players: the traffic light this far from the middle, down and right
const TOY_1P := {"harbour": Vector2(955, 520), "airport": Vector2(125, 520)}
const TOY_R_MULTI := 300.0
const TOY_HIT := 66.0
const LIGHT_HIT := 48.0
const HOME_CLUE := {"road": 0, "sky": 1, "sea": 3}   # the clue that alone tells each home (wheels, wings, water)
const TOY_CALLS := {"harbour": "sea", "airport": "sky"}
const VEHICLE_NAMES := {
	"bus": {"en": "bus", "pl": "buses", "ms": "bas", "zh": "巴士"},
	"bike": {"en": "bike", "ms": "basikal", "zh": "自行车"},
	"tractor": {"en": "tractor", "ms": "traktor", "zh": "拖拉机"},
	"train": {"en": "train", "ms": "kereta api", "zh": "火车"},
	"plane": {"en": "plane", "ms": "kapal terbang", "zh": "飞机"},
	"boat": {"en": "boat", "ms": "perahu", "zh": "船"},
	"scooter": {"en": "scooter", "ms": "skuter", "zh": "滑板车"},
	"firetruck": {"en": "fire engine", "ms": "kereta bomba", "zh": "消防车"},
	"van": {"en": "van", "ms": "van", "zh": "面包车"},
	"helicopter": {"en": "helicopter", "ms": "helikopter", "zh": "直升机"},
	"hotair": {"en": "hot-air balloon", "ms": "belon udara panas", "zh": "热气球"},
	"submarine": {"en": "submarine", "ms": "kapal selam", "zh": "潜水艇"},
}
const HOME_NAMES := {
	"road": {"en": "on the road", "ms": "jalan raya", "zh": "马路上"},
	"sky": {"en": "in the sky", "ms": "langit", "zh": "天上"},
	"sea": {"en": "to sea", "ms": "laut", "zh": "海里"},
}

var grow := 0                       # how many wishes came true this visit
var play := "play"                  # "play", or "cheer" while a wish comes true
var wish_kinds: Array[String] = []  # the vehicles the robot wishes to know now
var wish_need := 3                  # dots to fill
var wish := 0                       # dots filled
var home_order: Array[String] = []  # this visit's order of homes for the wishes
var used_kinds: Array[String] = []  # kinds wished for already (so every vehicle gets a turn)
var wish_log: Array = []            # every wish this visit (for the checks)
var bag: Array[String] = []         # the shuffled vehicles still to come (all 12, then again)
var upcoming: Array[String] = []    # kinds that come next, before the stream (front first)
var stream_i := 0
var deck: Array[Card] = []          # the vehicles waiting in line, front first
var deck_n := 2
var toys := {}                      # name -> {pos, rot, in (0..1 popping in), fx (1 when tapped, fading)}
var light_red := 0.0                # seconds left on red (the traffic light)
var teach_count := 0                # vehicles the kids took home (the robot learned from each)
var robot_right := 0                # vehicles the helpers sent home right by themselves
var seen := {}                      # kind -> how many pulled in at the station this visit
var rest_pos := Vector2.ZERO        # where the station's vehicle rests now (it goes back here after a wrong drop)
var cloud_pop := -1.0
var _call_next := 0.0
var _honk_next := 0.0
var _decor_cache := {}


func restart() -> void:
	grow = 0
	play = "play"
	wish = 0
	cloud_pop = -1.0
	toys.clear()
	deck_n = 2
	light_red = 0.0
	teach_count = 0
	robot_right = 0
	stream_i = 0
	seen.clear()
	wish_log.clear()
	for c in deck:
		if is_instance_valid(c):
			c.queue_free()
	deck.clear()
	if vehicle != null and is_instance_valid(vehicle):
		vehicle.queue_free()
	vehicle = null
	home_order.assign(HOMES)
	home_order.shuffle()   # a new home first each visit
	used_kinds.clear()
	wish_kinds.clear()
	bag.clear()
	upcoming.clear()
	look = 0
	_pick_wish()
	upcoming.append(wish_kinds[0])   # the first vehicle is the wished one (sent wrong: the first fix)
	super()


## Always the whole station: three helpers, the robot setting its own wires (the base game's level 3 layout).
func _start_level(_n: int) -> void:
	level_no = 3
	top = false
	super(3)
	stage = "play"
	parade.assign(TRUE_HOME.keys())   # (every vehicle's card is made as the space opens: base _draw)
	_scramble()
	_place_toys()
	_early_all()


func talk_key() -> String:
	return TALK_KEY


func _talk_start() -> void:
	_register_lines()
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


func _talk_names() -> Dictionary:
	return {"vehicle": "veh_" + wish_kinds[0], "home": "home_" + TRUE_HOME[wish_kinds[0]]}


## The robot's lines (docs/PLAY-SPACES.md: kept here, registered before talk_pictures).
static func _register_lines() -> void:
	var names := {}
	for k in VEHICLE_NAMES:
		names["veh_" + k] = VEHICLE_NAMES[k]
	for h in HOME_NAMES:
		names["home_" + h] = HOME_NAMES[h]
	TalkLines.add_names(names)
	TalkLines.add(TALK_KEY, {
		"goal": [
			{"en": "Where do {vehicle+s} go?", "ms": "{vehicle} pergi ke mana?", "zh": "{vehicle}去哪里？"},
			{"en": "Which helper knows {vehicle+s}?", "ms": "Pembantu mana kenal {vehicle}?", "zh": "哪个小帮手认识{vehicle}？"},
			{"en": "Can my helpers spot {vehicle+s}?", "ms": "Boleh pembantu saya kenal {vehicle}?", "zh": "我的小帮手能认出{vehicle}吗？"}],
		"lesson": [
			{"en": "Now I know: {vehicle+s} go {home}.", "ms": "Sekarang saya tahu: {vehicle} pergi ke {home}.", "zh": "现在我知道了：{vehicle}去{home}。"},
			{"en": "Now I know. Tiny helpers vote together.", "ms": "Sekarang saya tahu. Pembantu kecil mengundi bersama.", "zh": "现在我知道了，小帮手一起投票。"},
			{"en": "When I was wrong, my wires changed.", "ms": "Bila saya salah, wayar saya berubah.", "zh": "我错了，我的线就变一变。"}],
	})


# ---------------------------------------------------------------- wishes

## The next wish: its first vehicle from this wish's home (a different home each time), more kinds from the other
## homes as the station grows; every kind gets a turn before one comes again.
func _pick_wish() -> void:
	var n := 1 if grow < 2 else (2 if grow < 4 else 2 + grow % 2)
	wish_need = 3 if grow < 2 else (4 if grow < 4 else 5)
	var first: String = home_order[grow % home_order.size()]
	var hs: Array[String] = [first]
	for h in home_order:
		if h != first:
			hs.append(h)
	var last: Array[String] = wish_kinds.duplicate()
	wish_kinds.clear()
	for j in n:
		wish_kinds.append(_fresh_kind(hs[j % hs.size()], last))
	wish = 0
	wish_log.append(wish_kinds.duplicate())


func _fresh_kind(h: String, avoid: Array[String]) -> String:
	var all: Array[String] = []
	for k in TRUE_HOME:
		if TRUE_HOME[k] == h:
			all.append(k)
	var free := all.filter(func(k): return not k in used_kinds and not k in avoid and not k in wish_kinds)
	if free.is_empty():
		for k in all:
			used_kinds.erase(k)   # every kind of this home has had a turn: round again
		free = all.filter(func(k): return not k in avoid and not k in wish_kinds)
		if free.is_empty():
			free = all.filter(func(k): return not k in wish_kinds)
	var k: String = free[randi() % free.size()]
	used_kinds.append(k)
	return k


## Fresh, muddled wires for a new wish: a few random votes, so the robot gets every wished kind wrong at first (the
## first one, if it can, sent to a wrong home: a funny mistake to fix). The changed knobs glow.
func _scramble() -> void:
	var best := {}
	for tries in 300:
		for h in homes:
			for i in INPUTS.size():
				w[h][i] = 0
		for j in 2 + randi() % 3:
			var h: String = homes[randi() % homes.size()]
			w[h][randi() % INPUTS.size()] = [1, 1, 2, -1][randi() % 4]
		if not wish_kinds.all(func(k): return decide(k) != TRUE_HOME[k]):
			continue
		best = w.duplicate(true)
		if decide(wish_kinds[0]) in homes:
			break
	if not best.is_empty():
		w = best
	for h in homes:
		for i in INPUTS.size():
			if w[h][i] != 0:
				changed["%s:%d" % [h, i]] = time


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	goal_at = time
	talk_lesson(TALK_KEY, _talk_thought())


## The wish came true: a new look and (the first three times) a new toy, then the next wish on fresh wires.
func _grow() -> void:
	grow += 1
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	look = grow % LOOKS.size()
	if grow <= TOYS.size() and TOYS[grow - 1] == "rush":
		deck_n = 3
	_pick_wish()
	upcoming.erase(wish_kinds[0])
	upcoming.push_front(wish_kinds[0])
	_scramble()
	if vehicle != null and step == "fix":   # a vehicle still waiting for help goes off happy
		_leave(vehicle)
		vehicle = null
	_place_toys()
	_fill_deck()
	_early_all()
	Sfx.play("sparkle")
	talked.erase(TALK_KEY + " goal")
	talked.erase(TALK_KEY + " lesson")
	talk_pictures(TALK_KEY, _talk_names())
	talk_goal(TALK_KEY)
	goal_at = time


# ---------------------------------------------------------------- the line of vehicles

## The next kind to join the line: a called-back or wished one first, then every other vehicle a wished kind, the
## rest from a shuffled bag of all 12.
func _next_kind() -> String:
	if not upcoming.is_empty():
		return upcoming.pop_front()
	stream_i += 1
	if stream_i % 2 == 0:
		return wish_kinds[(stream_i / 2) % wish_kinds.size()]
	if bag.is_empty():
		bag.assign(TRUE_HOME.keys())
		bag.shuffle()
	return bag.pop_back()


func deck_spot(k: int) -> Vector2:
	if multi():
		return CENTRE + Vector2.from_angle(DECK_MULTI_A[k]) * DECK_MULTI_R
	return DECK_1P[k]


func _deck_rot(p: Vector2) -> float:
	return facing(p) if multi() else 0.0


func _fill_deck() -> void:
	while deck.size() < deck_n:
		var to := deck_spot(deck.size())
		var c := _new_card(Items.make(_next_kind()), to if multi() else ENTRY_1P)
		c.target_pos = to
		c.scale = Vector2.ONE * 0.1
		c.target_scale = DECK_SCALE
		c.snap_rotation(_deck_rot(to))
		deck.append(c)


func _restack_deck() -> void:
	for i in deck.size():
		deck[i].target_pos = deck_spot(i)
		deck[i].target_rot = _deck_rot(deck_spot(i))


## The front of the line pulls in at the station.
func _next_vehicle() -> void:
	if vehicle != null and is_instance_valid(vehicle) and not vehicle.tweened:
		_leave(vehicle)
	_fill_deck()
	vehicle = deck.pop_front()
	_fill_deck()
	_restack_deck()
	vehicle.target_pos = station_pos()
	vehicle.target_scale = 0.8
	vehicle.target_rot = 0.0
	rest_pos = station_pos()
	robot.look_at_pos = station_pos()
	var k: String = vehicle.item["kind"]
	seen[k] = seen.get(k, 0) + 1
	step = "show"
	step_time = 0.0
	answer = ""


## A toy calls a vehicle of home `h` to the front of the line (a wished kind of that home if there is one).
func call_vehicle(h: String, from: Vector2) -> void:
	if time < _call_next:
		return
	_call_next = time + CALL_GAP
	var pool: Array[String] = []
	for k in wish_kinds:
		if TRUE_HOME[k] == h:
			pool.append(k)
	if pool.is_empty() or randf() < 0.35:
		for k in TRUE_HOME:
			if TRUE_HOME[k] == h:
				pool.append(k)
	var c := _new_card(Items.make(pool[randi() % pool.size()]), from)
	c.scale = Vector2.ONE * 0.1
	c.target_scale = DECK_SCALE
	deck.push_front(c)
	while deck.size() > deck_n:
		var out: Card = deck.pop_back()
		upcoming.push_front(out.item["kind"])   # (it comes back later)
		_leave(out)
	_restack_deck()


## A vehicle drives off: a little way out and smaller, then gone.
func _leave(c: Card) -> void:
	if c == null or not is_instance_valid(c):
		return
	c.tweened = true
	var out := c.position + (c.position - CENTRE).normalized() * 40.0
	var tw := create_tween().set_parallel()
	tw.tween_property(c, "position", out, 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(c, "scale", Vector2.ZERO, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(c.queue_free)


# ---------------------------------------------------------------- play

func _step(delta: float) -> void:
	_step_toys(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	_play_step(delta)
	if deck_n >= 3 and time > _honk_next and not deck.is_empty():   # rush hour: now and then a toot from the line
		_honk_next = time + randf_range(7.0, 10.0)
		var c: Card = deck[randi() % deck.size()]
		if is_instance_valid(c) and not c.tweened:
			c.squish(0.7)
			_honk(c)
	if play == "cheer" and phase_time > CHEER_SECONDS and not talk.reading():
		_grow()


func _play_step(delta: float) -> void:
	if vehicle == null or not is_instance_valid(vehicle):
		vehicle = null
		_next_vehicle()
		return
	if vehicle.state == "belt" and not vehicle.tweened:
		vehicle.target_rot = facing(vehicle.target_pos) if multi() else 0.0
	step_time += delta
	var kind: String = vehicle.item["kind"]
	match step:
		"show":
			answer = decide(kind)
			if step_time > SHOW_SECONDS and not _held(vehicle) and light_red <= 0.0:
				if answer in homes:
					step = "drive"
					step_time = 0.0
					vehicle.target_pos = home_pos(answer)
					vehicle.target_scale = 0.6
					match answer:
						"road":
							Sfx.play("putt")
						"sea":
							Sfx.play("plip", 0.8)
						_:
							Sfx.play("boop", 1.4)
				elif step_time > SHOW_SECONDS * 2.5:
					_judge(kind, answer)
		"drive":
			if step_time > DRIVE_SECONDS:
				_judge(kind, answer)
		"fix":
			if step_time > 1.5 and int(step_time) % 3 == 0 and vehicle.wobble <= 0.0:
				vehicle.wobble = 0.4   # a gentle nudge: "where should I go?"
			if step_time > FIX_WAIT and not _held(vehicle):
				upcoming.insert(mini(2, upcoming.size()), kind)   # nobody helped: it drives off, and comes back later
				_leave(vehicle)
				vehicle = null
		"done":
			if step_time > (0.45 if deck_n >= 3 else 0.8):
				_leave(vehicle)
				vehicle = null


func _held(c: Card) -> bool:
	for t in touches.values():
		if t["card"] == c:
			return true
	return false


## The helpers sent a vehicle somewhere (or nowhere): right fills a dot if it was wished for; wrong, it waits for help.
func _judge(kind: String, got: String) -> void:
	if is_right(kind, got):
		robot_right += 1
		Sfx.play("drop")
		robot.set_mood("happy", 0.5)
		step = "done"
		step_time = 0.0
		if kind in wish_kinds and play == "play":
			wish += 1
			vehicle.glow = 1.2
			Sfx.play("happy", 1.2)
			goal_at = time
			if wish >= wish_need:
				_cheer()
		return
	robot.set_mood("think", 0.6)
	Sfx.play("think")
	vehicle.wobble = 0.5
	step = "fix"
	step_time = 0.0
	if multi():
		fixer = _park_seat(kind)
		vehicle.target_pos = park_pos(fixer)   # it parks by a kid without its home's gate: someone passes it on
		vehicle.target_scale = 0.8
	rest_pos = vehicle.target_pos


## Kids took the vehicle to home `h` (its right one): the robot nudges the wires of every helper that was wrong.
func _teach(c: Card, h: String, at: Vector2) -> void:
	learn(c.item["kind"], h)
	teach_count += 1
	goal_at = time
	c.target_pos = at
	c.target_scale = 0.6
	robot.set_mood("think", 0.8)
	robot.look_at_pos = at
	Sfx.play("drop")
	step = "done"
	step_time = 0.0
	if multi():
		fixer = (fixer + 1) % Players.count


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if vehicle != null and is_instance_valid(vehicle) and not vehicle.tweened and step in ["show", "fix"]:
		out.append(vehicle)
	return out


## The home at p: [home, where the vehicle goes], or []: a home or its helper (1 player); a kid's gate or a helper in
## the middle (2 to 4 players).
func home_at(p: Vector2) -> Array:
	if multi():
		for g in gate_spots():
			if p.distance_to(g[1]) <= PAD_GATE_R + 34.0:
				return [g[0], g[1]]
		for h in homes:
			if p.distance_to(helper_pos(h)) <= M_HELPER_RING + 20.0:
				return [h, helper_pos(h)]
		return []
	for h in homes:
		if p.distance_to(home_pos(h)) <= 85.0 or p.distance_to(helper_pos(h)) <= 56.0:
			return [h, home_pos(h)]
	return []


## Where a kid takes a vehicle for home h (the hint hand, the checks).
func drop_spot(h: String) -> Vector2:
	return helper_pos(h) if multi() else home_pos(h)


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	if c != vehicle:
		return
	var hit := home_at(c.target_pos)
	if hit.is_empty():
		if multi() and step == "fix" and c.target_pos.distance_to(CENTRE) <= TABLE_R - 30.0:
			c.target_pos = clear_spot(c.target_pos)   # it stays put, for the next kid to carry on
			rest_pos = c.target_pos
			return
		c.target_pos = rest_pos
		return
	if TRUE_HOME[c.item["kind"]] != hit[0]:   # the wrong home says no; nothing learned
		Sfx.play("bonk")
		c.wobble = 0.5
		c.target_pos = rest_pos
		return
	_teach(c, hit[0], hit[1])


## A tap: a toy, or a knob (any time, every helper's wires).
func _play_tap(p: Vector2) -> bool:
	match toy_at(p):
		"harbour":
			toys["harbour"]["fx"] = 1.0
			Sfx.play("honk", 0.55)
			call_vehicle("sea", toys["harbour"]["pos"])
			return true
		"airport":
			toys["airport"]["fx"] = 1.0
			Sfx.play("sparkle", 0.9)
			call_vehicle("sky", toys["airport"]["pos"])
			return true
		"rush":
			toys["rush"]["fx"] = 1.0
			light_red = RED_SECONDS if light_red <= 0.0 else 0.0
			Sfx.play("tink" if light_red > 0.0 else "flag")
			return true
	if multi():
		for s in Players.count:
			for i in pad_inputs(s):
				for h in homes:
					if p.distance_to(pad_knob_pos(s, h, i)) <= PAD_KNOB_R + 4.0:
						_cycle_wire(h, i)
						return true
		return false
	var hit := _wire_at(p)
	if hit.is_empty():
		return false
	_cycle_wire(hit[0], hit[1])
	return true


## A tap on any vehicle honks (or toots, or putters), as well as its hop.
func _poke_at(p: Vector2) -> bool:
	var c := _nearest_card(p)
	var did := super(p)
	if did and c != null:
		_honk(c)
	return did


func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	var t: Dictionary = touches.get(index, {})
	var c: Variant = t.get("card")
	var quick: bool = c != null and not canceled and not t.get("ignored", false) \
		and time - float(t.get("down_at", -10.0)) < TOY_TAP_SECONDS and p.distance_to(t.get("toy_from", p)) < TOY_TAP_MOVE
	super(index, p, canceled)
	if quick and is_instance_valid(c):
		_honk(c)


func _nearest_card(p: Vector2) -> Card:
	var best: Card = null
	var best_d := GRAB_R
	for ch in get_children():
		var c := ch as Card
		if c == null or c.tweened:
			continue
		var d := p.distance_to(c.position)
		if d <= best_d:
			best_d = d
			best = c
	return best


func _honk(c: Card) -> void:
	var k: String = c.item.get("kind", "")
	if not TRUE_HOME.has(k):
		return
	var pitch := 1.0
	match TRUE_HOME[k]:
		"sea":
			pitch = 0.55
		"sky":
			pitch = 1.35
		_:
			pitch = 1.5 if k in ["bike", "scooter"] else (0.85 if inputs_of(k)[4] == 1 else 1.0)
	Sfx.play("honk", pitch)


func _has_progress() -> bool:
	return grow > 0 or teach_count > 0 or wire_taps > 0


func all_parts_in() -> bool:
	return true


func _tutorial_on() -> bool:
	return _hand_ready()


func _hand_ready() -> bool:
	return play == "play"


func _guide_taught() -> bool:
	return teach_count > 0 or grow > 0


## The hand: a vehicle waiting for help, taken to its right home (the first step, and later hints); with none
## waiting, a hint is a toy that calls a wished kind, or the knob of the clue that tells its home.
func _tutorial_move() -> Dictionary:
	if play != "play" or _any_held():
		return {}
	if _guide_taught() and time - goal_at < HINT_AFTER:
		return {}
	if vehicle != null and is_instance_valid(vehicle) and not vehicle.tweened and step == "fix":
		return {"from": vehicle.position, "to": drop_spot(TRUE_HOME[vehicle.item["kind"]]), "card": vehicle}
	if not _guide_taught():
		return {}
	for k in wish_kinds:
		for t in TOY_CALLS:
			if TOY_CALLS[t] == TRUE_HOME[k] and toys.has(t):
				return {"at": toys[t]["pos"]}
	var h: String = TRUE_HOME[wish_kinds[0]]
	return {"at": wire_spot(h, HOME_CLUE[h])}


# ---------------------------------------------------------------- toys

## The toys this far grown: by the station (the traffic light), at the sides (1 player), or where they are clearest
## of every pad, wire, parked vehicle and the line (2 to 4 players).
func _place_toys() -> void:
	for i in mini(grow, TOYS.size()):
		var name: String = TOYS[i]
		if toys.has(name):
			continue
		var at := _toy_spot(name)
		toys[name] = {"pos": at, "rot": facing(at) if multi() else 0.0, "in": 0.0, "fx": 0.0}


func light_spot() -> Vector2:
	return CENTRE + Vector2.from_angle(PI / 4.0) * LIGHT_MULTI if multi() else LIGHT_1P


func cloud_at() -> Vector2:
	return robot_at() + Vector2(0, -118) if multi() else CLOUD_1P


func _toy_spot(name: String) -> Vector2:
	if name == "rush":
		return light_spot()
	if not multi():
		return TOY_1P[name]
	var best := CENTRE
	var best_room := -INF
	for k in 72:
		var p := CENTRE + Vector2.from_angle(k * TAU / 72.0) * TOY_R_MULTI
		var room := toy_room(p, name)
		if room > best_room:
			best_room = room
			best = p
	return best


## How clear spot p is for a toy (2 to 4 players): the least room to anything there, past that thing's size.
func toy_room(p: Vector2, me := "") -> float:
	var spots := []   # [where, how big]
	var half := pad_half()
	for s in Players.count:
		for x in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			for y in [-1.0, 0.0, 1.0]:
				spots.append([pad_point(s, Vector2(x * half.x, y * half.y)), 8.0])
		spots.append([park_pos(s), 52.0])
	for k in DECK_MULTI_A.size():
		spots.append([deck_spot(k), 46.0])
	spots.append([cloud_at(), 70.0])
	spots.append([robot_at(), 60.0])
	if me != "rush":
		spots.append([light_spot(), 60.0])
	for h in homes:
		spots.append([helper_pos(h), 60.0])
		for i in INPUTS.size():
			var a := pad_knob_pos(owners[i], h, i)
			for f in [0.25, 0.5, 0.75]:
				spots.append([a.lerp(helper_pos(h), f), 6.0])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R + 10.0])
	for a in Team.SPOT_ANGLES:
		spots.append([CENTRE + Vector2.from_angle(a) * Team.SPOT_R, 40.0])
	for t in toys:
		if t != me:
			spots.append([toys[t]["pos"], 70.0])
	var room := INF
	for sp in spots:
		room = minf(room, p.distance_to(sp[0]) - sp[1])
	return room


func toy_at(p: Vector2) -> String:
	for name in toys:
		if p.distance_to(toys[name]["pos"]) <= (LIGHT_HIT if name == "rush" else TOY_HIT):
			return name
	return ""


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
		t["fx"] = maxf(0.0, t["fx"] - delta / 1.6)
	light_red = maxf(0.0, light_red - delta)


# ---------------------------------------------------------------- pictures

const LIGHTHOUSE_HALF := Vector2(60, 90)
const AIRPORT_HALF := Vector2(66, 66)
const TRAFFIC_HALF := Vector2(26, 72)


## Every picture shown during play, made as the space opens or grows (a wish coming true is a stage change): the wish
## cloud at each dot, the toys, the helpers lit and not, the knobs, the lamp board of this look, the pads' lamps.
func _early_all() -> void:
	var pics := []
	for d in wish_need + 1:
		pics.append([_wish_key(d), WishCloud.HALF, _paint_my_wish.bind(wish_kinds.duplicate(), d, wish_need)])
	pics.append(["play helpers lighthouse", LIGHTHOUSE_HALF, _paint_lighthouse])
	pics.append(["play helpers airport", AIRPORT_HALF, _paint_airport])
	pics.append(["play helpers traffic", TRAFFIC_HALF, _paint_traffic])
	for h in homes:
		for lit in [false, true]:
			pics.append(["helpers mhelper %s %s %.3f" % [h, lit, 0.0], Vector2(60, 60), _paint_helper_multi.bind(h, lit, 0.0)])
	if multi():
		for h in homes:
			var hp := helper_pos(h)
			var rot := facing(hp) if hp.distance_to(CENTRE) > 1.0 else 0.0
			for lit in [false, true]:
				pics.append(["helpers mhelper %s %s %.3f" % [h, lit, rot], Vector2(60, 60), _paint_helper_multi.bind(h, lit, rot)])
			var cap: Color = HELPER_CAP.get(h, Color("c9b8a4"))
			for v in [-1, 0, 1, 2]:
				pics.append(_knob_pic(v, PAD_KNOB_R, cap, cap if homes.size() > 1 else Color(0, 0, 0, 0)))
		for i in INPUTS.size():
			for on in [false, true]:
				pics.append(["helpers padlamp %d %s" % [i, on], Vector2(34, 34), _paint_pad_lamp.bind(i, on)])
	else:
		for h in homes:
			for lit in [false, true]:
				pics.append(["helpers helper %s %s" % [h, lit], Vector2(46, 50), _paint_helper.bind(h, lit)])
		for v in [-1, 0, 1, 2]:
			pics.append(_knob_pic(v, 15.0, Color("d9c6aa"), Color(0, 0, 0, 0)))
		var board: Color = _look()["board"]
		pics.append(["helpers board %s" % board.to_html(), Vector2(298, 70), _paint_board.bind(board)])
	early_pics(pics)


## A knob's picture as _knob_entry names it: [key, half, painter].
func _knob_pic(v: int, r: float, edge: Color, dot: Color) -> Array:
	var e := _knob_entry(Vector2.ZERO, v, _wire_ink(v), r, edge, 0.0, dot)
	return [e[0], e[1], _paint_knob.bind(v, _wire_ink(v), r, edge, dot)]


func _look() -> Dictionary:
	return LOOKS[look % LOOKS.size()]


## (No roadside things from the base game: this space draws its own, clear of the toys and the line.)
func _decor_items() -> Array:
	return []


func _scenery_key() -> Array:
	return super() + [toys.keys()]


func _paint_scenery() -> void:
	super()
	if multi():
		return
	# Things by the roadside (1 player), upright for the nearest side, where nothing of the station stands.
	if not _decor_cache.has(look):
		var out := []
		for d in _look()["decor"]:
			out.append(Things.make(d[0], Color(d[1]) if d[1] != "" else Color(0, 0, 0, 0)))
		_decor_cache[look] = out
	var items: Array = _decor_cache[look]
	var busy: Array[Vector2] = [CLOUD_1P, LIGHT_1P, ENTRY_1P]
	busy.append_array(DECK_1P)
	for t in toys.values():
		busy.append(t["pos"])
	for side in [1.0, -1.0]:
		for k in items.size():
			var deg: float = DECOR_ANGLES[k] if side > 0.0 else 180.0 - DECOR_ANGLES[k]
			var p: Vector2 = CENTRE + Vector2.from_angle(deg_to_rad(deg)) * DECOR_R
			if busy.any(func(q): return p.distance_to(q) < 112.0):
				continue
			cv.draw_set_transform(p, facing(p), Vector2.ONE)
			Things.draw(cv, items[(k + (2 if side < 0.0 else 0)) % items.size()], Vector2.ZERO, 33.0)
			cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## (No level dots: a play space has no levels.)
func _level_dots(_radius: float, _at: Vector2) -> void:
	pass


func _draw() -> void:
	super()
	for name in toys:
		_draw_toy(name)
	if vehicle != null and is_instance_valid(vehicle) and step == "fix" and not vehicle.tweened:
		stamp("helpers what", Vector2(16, 16), _paint_what, vehicle.position + Vector2(40, -40).rotated(vehicle.target_rot))
	_draw_wish_cloud()


func _draw_toy(name: String) -> void:
	var t: Dictionary = toys[name]
	var k: float = t["in"]
	var s := 1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0   # pops in, a little big, then settles
	s *= minf(1.0, k * 3.0) * 0.85
	if s <= 0.01:
		return
	var at: Vector2 = t["pos"]
	var rot: float = t["rot"]
	var fx: float = t["fx"]
	match name:
		"harbour":
			Stamp.draw(cv, "play helpers lighthouse", LIGHTHOUSE_HALF, _stamp_paint.bind(_paint_lighthouse), at, rot,
				Color.WHITE, Vector2.ONE * s)
			if fx > 0.0:   # the lamp glows and its beam swings once, slowly
				cv.draw_set_transform(at, rot, Vector2.ONE * s)
				var lamp := Vector2(0, -51)
				var a := lerpf(-0.6, 0.6, 1.0 - fx) - PI / 2.0
				var beam := PackedVector2Array([lamp, lamp + Vector2.from_angle(a - 0.22) * 110.0,
					lamp + Vector2.from_angle(a + 0.22) * 110.0])
				cv.draw_colored_polygon(beam, Color(1.0, 0.95, 0.6, 0.35 * fx))
				cv.draw_circle(lamp, 16.0, Color(1.0, 0.9, 0.45, 0.45 * fx))
				cv.draw_circle(lamp, 8.0, Color(1.0, 0.95, 0.7, fx))
				cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"airport":
			Stamp.draw(cv, "play helpers airport", AIRPORT_HALF, _stamp_paint.bind(_paint_airport), at, rot,
				Color.WHITE, Vector2.ONE * s)
			if fx > 0.0:   # the runway lights come on one after another, smoothly
				cv.draw_set_transform(at, rot, Vector2.ONE * s)
				var p := 1.0 - fx
				for j in 5:
					var b := clampf(1.0 - absf(p * 6.0 - j) / 1.4, 0.0, 1.0)
					if b > 0.0:
						var q := Vector2(-48 + j * 24, 58)
						cv.draw_circle(q, 10.0, Color(1.0, 0.9, 0.45, 0.35 * b))
						cv.draw_circle(q, 5.0, Color(1.0, 0.85, 0.3, b))
				cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"rush":
			Stamp.draw(cv, "play helpers traffic", TRAFFIC_HALF, _stamp_paint.bind(_paint_traffic), at, rot,
				Color.WHITE, Vector2.ONE * s)
			cv.draw_set_transform(at, rot, Vector2.ONE * s)
			var red := light_red > 0.0
			var q := Vector2(0, -38) if red else Vector2(0, 2)
			var col := Color("e8645a") if red else Color("7cc46e")
			cv.draw_circle(q, 16.0, Color(col, 0.3))
			cv.draw_circle(q, 10.0, col)
			cv.draw_circle(q + Vector2(-3, -3), 3.0, Color(1, 1, 1, 0.6))
			cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A lighthouse on a little rock in the sea, red stripes, a lamp room and a red roof; centred on (0, 0) (a stamp).
func _paint_lighthouse() -> void:
	cv.draw_circle(Vector2(0, 40), 52.0, Color(0, 0, 0, 0.06))
	cv.draw_circle(Vector2(0, 36), 50.0, HOME_COL["sea"])
	for y in [56.0, 70.0]:
		cv.draw_polyline(PackedVector2Array([Vector2(-30, y), Vector2(-20, y - 5), Vector2(-10, y), Vector2(0, y - 5),
			Vector2(10, y), Vector2(20, y - 5), Vector2(30, y)]), Color("fbf7ee"), 3.0)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-36, 44), Vector2(36, 44), Vector2(26, 20), Vector2(-26, 20)]), 8.0,
		Color("b9a89a"))
	var tower := PackedVector2Array([Vector2(-17, 26), Vector2(17, 26), Vector2(11, -40), Vector2(-11, -40)])
	Things._soft_poly(cv, tower, 4.0, Color("fffaf2"))
	for band in [[10.0, -2.0], [-18.0, -28.0]]:
		var y0: float = band[0]
		var y1: float = band[1]
		var w0 := lerpf(17.0, 11.0, (26.0 - y0) / 66.0) - 1.0
		var w1 := lerpf(17.0, 11.0, (26.0 - y1) / 66.0) - 1.0
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-w0, y0), Vector2(w0, y0), Vector2(w1, y1), Vector2(-w1, y1)]),
			Color("e27d8c"))
	cv.draw_rect(Rect2(Vector2(-16, -45), Vector2(32, 6)), Color("6b5a50"))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-10, -58), Vector2(10, -58), Vector2(10, -45), Vector2(-10, -45)]), 3.0,
		Color("fff3c4"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-15, -58), Vector2(15, -58), Vector2(0, -74)]), Color("df5454"))
	cv.draw_line(Vector2(-6, 14), Vector2(-8, -30), Color(1, 1, 1, 0.5), 3.0)


## A little airport: a runway with dashes and dim lights, a control tower and a windsock; centred on (0, 0) (a stamp).
func _paint_airport() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-60, 26), Vector2(60, 26), Vector2(60, 54), Vector2(-60, 54)]), 8.0,
		Color(0, 0, 0, 0.06))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-60, 22), Vector2(60, 22), Vector2(60, 50), Vector2(-60, 50)]), 8.0,
		Color("b8b2ab"))
	for x in [-44.0, -20.0, 4.0, 28.0]:
		cv.draw_line(Vector2(x, 36), Vector2(x + 12, 36), Color("fbf7ee"), 4.0)
	for j in 5:
		cv.draw_circle(Vector2(-48 + j * 24, 58), 4.5, Color("d9c6aa"))
	cv.draw_rect(Rect2(Vector2(-37, -28), Vector2(13, 50)), Color("e9d7b9"))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-50, -28), Vector2(-10, -28), Vector2(-14, -50), Vector2(-46, -50)]), 4.0,
		HOME_COL["sky"].darkened(0.08))
	cv.draw_line(Vector2(-40, -32), Vector2(-36, -46), Color(1, 1, 1, 0.6), 3.0)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-52, -56), Vector2(-8, -56), Vector2(-8, -50), Vector2(-52, -50)]), 3.0, ACCENT)
	cv.draw_line(Vector2(36, 22), Vector2(36, -40), Color("8a7a6e"), 3.0)
	cv.draw_colored_polygon(PackedVector2Array([Vector2(36, -40), Vector2(50, -38), Vector2(50, -28), Vector2(36, -26)]), Color("f2a649"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(50, -38), Vector2(62, -36), Vector2(62, -30), Vector2(50, -28)]), Color("fbf7ee"))


## A traffic light: a pole and a box with three dim lamps (the lit one is drawn live); centred on (0, 0) (a stamp).
func _paint_traffic() -> void:
	cv.draw_circle(Vector2(0, 64), 11.0, Color(0, 0, 0, 0.08))
	cv.draw_circle(Vector2(0, 62), 10.0, Color("b8b2ab"))
	cv.draw_rect(Rect2(Vector2(-4, 18), Vector2(8, 44)), Color("8a7a6e"))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-20, -60), Vector2(20, -60), Vector2(20, 22), Vector2(-20, 22)]), 8.0,
		Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-19, -58), Vector2(19, -58), Vector2(19, 20), Vector2(-19, 20)]), 8.0,
		Color("4a3b33"))
	for l in [[-38.0, Color("8a4e48")], [-18.0, Color("8a7642")], [2.0, Color("4f7650")]]:
		cv.draw_circle(Vector2(0, l[0]), 10.0, l[1])


# ---------------------------------------------------------------- the wish cloud

func _wish_key(d: int) -> String:
	return "play helpers wish %s %d %d" % [",".join(wish_kinds), d, wish_need]


func _draw_wish_cloud() -> void:
	var at := cloud_at()
	if play == "play" and cloud_pop < 0.0:
		stamp(_wish_key(wish), WishCloud.HALF, _paint_my_wish.bind(wish_kinds.duplicate(), wish, wish_need),
			at + Vector2(0, WishCloud.bob(time)))
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():   # a wish came true: the cloud swells and fades
		Stamp.draw(cv, _wish_key(wish_need), WishCloud.HALF,
			_stamp_paint.bind(_paint_my_wish.bind(wish_kinds.duplicate(), wish_need, wish_need)), at, 0.0,
			Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])


## The robot's wish: the vehicle(s) it wants to know where they go, a "?" and a dot for each right one by itself.
func _paint_my_wish(kinds: Array, d: int, need: int) -> void:
	WishCloud.paint(cv, _paint_wish_kinds.bind(kinds), d, need)


## The wished vehicles side by side round `at`, about r big together (one, two or three).
static func _paint_wish_kinds(ci: CanvasItem, at: Vector2, r: float, kinds: Array) -> void:
	var n := kinds.size()
	var each := r * (1.0 if n == 1 else (0.68 if n == 2 else 0.52))
	for j in n:
		var x := (j - (n - 1) / 2.0) * each * 1.9
		Things.draw(ci, Things.plain(kinds[j]), at + Vector2(x - (5.0 if n > 1 else 0.0), 3.0 if n > 1 else 0.0), each)
