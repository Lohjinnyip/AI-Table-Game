extends BeltLevel
## World 5: "Test and fix", as dress for the weather (a Pok Pok-style dress-up; the user asked for less sorting).
##
## Test:  five weather days hang in windows across the top: the SAME five every time, a fair test. Pull a lever
##        (one at each end) and the robot dresses the little doll under each day from its own wardrobe, one piece
##        at a time, using what it remembers. A doll in the wrong clothes shows it gently, all still pictures: too
##        warm in the sun (rosy, a drop of sweat), soggy in the rain (drips, a puddle), chilly in the snow (pale, a
##        puff of breath). A wrong or missing piece gets a "?". Each run lights a row of lamps above the windows:
##        green for a well-dressed doll, amber for one that isn't.
## Fix:   the kids' own doll stands at the bottom with three weather buttons (sun, rain, snow). Pick a weather and
##        dress the doll from the wardrobe shelf (drag or flick a piece onto it): every piece put on is an example
##        the robot keeps ("this is for snow"), shown round the robot under that weather's picture. Tap a piece to
##        take it off (the robot still remembers it). Change the weather and the doll's clothes go back.
## Again: pull the lever again; the new row of lamps shows the score going up.
## Done:  a run with all five dolls dressed right: the robot dances, then a new round with a robot that knew other things.
##
## The robot only compares a piece with pieces for the same place (hats with hats). For a day it puts on, in each
## place, the piece from its wardrobe that it thinks is for that weather and is most sure of; if it thinks no
## piece is for that weather, the place stays empty. So a weather it was never shown gives an empty, unhappy doll.

## Each round: what the robot was shown before ([kind, weather], in the kind's own colour) and the five test days.
## Round 1 was never shown snow (starts 3 of 5); round 2 was shown everything but snow boots (3 of 5).
const VARIANTS := [
	{"seen": [["sunhat", "sun"], ["tshirt", "sun"], ["sandals", "sun"],
			["rainhat", "rain"], ["raincoat", "rain"], ["wellies", "rain"]],
		"days": ["sun", "snow", "rain", "snow", "sun"]},
	{"seen": [["sunhat", "sun"], ["tshirt", "sun"], ["sandals", "sun"],
			["rainhat", "rain"], ["raincoat", "rain"], ["wellies", "rain"],
			["woolhat", "snow"], ["puffycoat", "snow"]],
		"days": ["rain", "snow", "sun", "snow", "rain"]},
]
## The wardrobe shelf's pieces: every kind in its own colour and these.
const SHELF_COLOURS := ["df5454", "8fbfe0", "f7d46b", "8cc084", "b39ddb"]

const DAY_COUNT := 5
const DAY_R := 360.0                 # the windows, across the top
const DAY_ANGLES := [-140.0, -115.0, -90.0, -65.0, -40.0]
const WINDOW := Vector2(118, 160)    # a window's size
const DOLL_Y := 30.0                 # a test doll's place in its window, from the middle towards the edge
const DAY_DOLL := 48.0               # the test dolls' size
const LEVER_ANGLES := [-165.0, -15.0]
const LEVER_R := 400.0
const LEVER_SIZE := 34.0
const SHELF_R := 420.0               # the wardrobe shelf, along the bottom edge (clear of the house buttons)
const SHELF_ANGLES := [10.0, 32.0, 56.0, 124.0, 148.0, 170.0]
const REFILL_SECONDS := 1.0
const DOLL := Vector2(540, 830)      # the kids' doll
const DOLL_R := 72.0
const DOLL_HIT := 115.0              # a piece let go this close to the doll is put on
const WEATHER_R := 172.0             # the kids' doll's weather buttons, in a little arc above it
const WEATHER_ANGLES := [114.0, 90.0, 66.0]   # sun, rain, snow (left to right for the kids at the bottom)
const BUTTON_R := 28.0
const MEMORY_R := 150.0              # the robot's memory: one group per weather round it
const MEMORY_ANGLES := {"sun": 180.0, "rain": -90.0, "snow": 0.0}
const MEMORY_STEP := 15.0            # degrees between remembered pieces
const MEMORY_EACH := 2               # remembered pieces per weather and place (the oldest makes room)
const LAMP_ROWS := 3                 # the last 3 runs are shown above each window
const LAMP_GAP := 20.0
const LOOK_SECONDS := 0.5
const PIECE_SECONDS := 0.4
const JUDGE_SECONDS := 0.5
const HINT_AFTER := 6.0
const HINT_EVERY := 3.5
const DONE_SECONDS := 10.0

## Each round has its own still look (one theme per world: a dress-up corner): a rug of big soft squares (tiles),
## the wooden sill under the windows (band), the shelf's felt (mat).
const LOOKS := [
	{"band": Color("ece1cf"), "mat": Color("e6ecdc"), "rail": Color("cfae86"), "knob": Color("e27d8c"),
		"tiles": [Color("f6b48f"), Color("9cc9e8")]},
	{"band": Color("efdccb"), "mat": Color("e4e6ef"), "rail": Color("c9a27a"), "knob": Color("9cc9e8"),
		"tiles": [Color("8cc084"), Color("f7d46b")]},
]
const TILE := 96.0

## For the voice line later (the done screen has no words).
const TEXT := {
	"en": {"learned": "We tested the robot, fixed it, and it got better!"},
	"ms": {"learned": "Kita uji robot, baiki, dan ia jadi lebih baik!"},
	"zh": {"learned": "我们测试了机器人，修正了它，它变得更好了！"},
}

enum Phase { READY, RUN, DONE }

var phase := Phase.READY
var variant := -1
var robot: Robot
## What the robot remembers: {item, weather, slot, features, kids (shown by the kids)}.
var memory: Array[Dictionary] = []
## The robot's own wardrobe for the test: each kind once, in its own colour (the same every run: a fair test).
var wardrobe: Array[Dictionary] = []
var days: Array[String] = []
var dressed: Array = []              # per day: {slot: item}
var shown: Array = []                # per day: {slot: seconds since it went on} (pieces pop on gently)
var judged: Array[bool] = []         # per day: whether this run has judged it yet
var matched: Array = []              # per day: {slot: memory index the piece was chosen by}
var runs: Array = []                 # one Array of bools per test run
var run_i := 0
var step := ""
var step_time := 0.0
var slot_i := 0
var shelf: Array = []                # one Card (or null) per shelf place
var refill_in: Array[float] = []
var doll_weather := "sun"
var worn := {}                       # the kids' doll: slot -> item
var lever_pull := 0.0
var lever_hint := 0.0
var button_hint := ""                # a weather button that glows softly: "show me this one"
var button_hint_time := 0.0
var ready_time := 0.0
var hint_time := 0.0
var taught := 0
var taught_since_run := 0
var _mat := {}


func _ready() -> void:
	super()
	show_baskets = false
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())
	robot = Robot.new()
	robot.position = CENTRE
	robot.look_at_pos = CENTRE + Vector2(0, -200)
	add_child(robot)
	restart()


func restart() -> void:
	round_id += 1
	variant = (variant + 1) % VARIANTS.size()
	look = variant % LOOKS.size()
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	var v: Dictionary = VARIANTS[variant]
	memory.clear()
	for s in v["seen"]:
		_remember(Clothes.plain(s[0]), s[1], false)
	wardrobe.clear()
	for k in Clothes.KINDS:
		wardrobe.append(Clothes.plain(k))
	days.assign(v["days"])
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
	phase = Phase.READY   # before the shelf fills: a shelf never fills while a round is done
	shelf.clear()
	refill_in.clear()
	for i in SHELF_ANGLES.size():
		shelf.append(null)
		refill_in.append(0.0)
	for i in SHELF_ANGLES.size():
		_fill_shelf(i)
	doll_weather = "sun"
	worn = {}
	phase = Phase.READY
	phase_time = 0.0
	step = ""
	ready_time = 0.0
	hint_time = 0.0
	taught = 0
	taught_since_run = 0
	button_hint = ""
	lever_hint = 2.0   # once at the start: "pull me"
	robot.celebrate = false
	robot.set_mood("idle", 0.0)


# ---------------------------------------------------------------- places

func day_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(DAY_ANGLES[i])) * DAY_R


## Where day `i`'s doll stands (in the window's outer half, nearer the kids at that edge).
func day_doll_pos(i: int) -> Vector2:
	return day_pos(i) + (day_pos(i) - CENTRE).normalized() * DOLL_Y


func lamp_pos(row: int, i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(DAY_ANGLES[i])) * (DAY_R - WINDOW.y / 2.0 - 16.0 - row * LAMP_GAP)


func lever_pos(i := 0) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(LEVER_ANGLES[i])) * LEVER_R


func shelf_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(SHELF_ANGLES[i])) * SHELF_R


func button_pos(weather: String) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(WEATHER_ANGLES[Clothes.WEATHERS.find(weather)])) * WEATHER_R


## Where remembered piece `i` sits round the robot, in its weather's group.
func memory_pos(i: int) -> Vector2:
	var w: String = memory[i]["weather"]
	var rank := 0
	var n := 0
	for j in memory.size():
		if memory[j]["weather"] == w:
			if j < i:
				rank += 1
			n += 1
	var a: float = MEMORY_ANGLES[w] + (rank - (n - 1) / 2.0) * MEMORY_STEP
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * MEMORY_R


func memory_sign_pos(weather: String) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(MEMORY_ANGLES[weather])) * (MEMORY_R + 40.0)


# ---------------------------------------------------------------- the robot's thinking

## Remembers `item` as something for `weather`. Only MEMORY_EACH per weather and place: the oldest makes room.
func _remember(item: Dictionary, weather: String, kids := true) -> void:
	var slot := Clothes.slot_of(item)
	var same: Array[int] = []
	for j in memory.size():
		if memory[j]["weather"] == weather and memory[j]["slot"] == slot:
			same.append(j)
	if same.size() >= MEMORY_EACH:
		memory.remove_at(same[0])
	memory.append({"item": item, "weather": weather, "slot": slot, "features": Clothes.features(item), "kids": kids})


## What the robot thinks `item` is for, by the nearest remembered piece for the same place:
## {weather ("" if it knows no piece for that place), index, distance}.
func predict(item: Dictionary, mem: Array[Dictionary] = memory) -> Dictionary:
	var f := Clothes.features(item)
	var slot := Clothes.slot_of(item)
	var best := -1
	var best_d := INF
	for j in mem.size():
		if mem[j]["slot"] != slot:
			continue
		var d := Learner.distance(f, mem[j]["features"], [1, 1, 1, 1, 1, 1])
		if d < best_d:
			best_d = d
			best = j
	if best < 0:
		return {"weather": "", "index": -1, "distance": INF}
	return {"weather": mem[best]["weather"], "index": best, "distance": best_d}


## How the robot dresses a doll for `weather`: {slot: [item, memory index]} (a place it has nothing for is left out).
func outfit(weather: String, mem: Array[Dictionary] = memory) -> Dictionary:
	var out := {}
	for slot in Clothes.SLOTS:
		var best_d := INF
		for it in wardrobe:
			if Clothes.slot_of(it) != slot:
				continue
			var p := predict(it, mem)
			if p["weather"] == weather and p["distance"] < best_d:
				best_d = p["distance"]
				out[slot] = [it, p["index"]]
	return out


func _worn_of(o: Dictionary) -> Dictionary:
	var w := {}
	for slot in o:
		w[slot] = o[slot][0]
	return w


## How many of the five test days the robot would dress right now.
func score_now(mem: Array[Dictionary] = memory) -> int:
	var n := 0
	for w in days:
		if Clothes.feel_for(_worn_of(outfit(w, mem)), w) == "":
			n += 1
	return n


## Whether showing `item` on a doll dressed for its own weather would put right a place the robot gets wrong.
func helps(item: Dictionary) -> bool:
	var w := Clothes.weather_of(item)
	if not w in days:
		return false
	var slot := Clothes.slot_of(item)
	if Clothes.slot_ok(_worn_of(outfit(w)), slot, w):
		return false
	var mem: Array[Dictionary] = memory.duplicate()
	mem.append({"item": item, "weather": w, "slot": slot, "features": Clothes.features(item), "kids": true})
	return Clothes.slot_ok(_worn_of(outfit(w, mem)), slot, w)


## The weathers of the test days the robot gets wrong.
func wrong_weathers() -> Array[String]:
	var out: Array[String] = []
	for w in days:
		if Clothes.feel_for(_worn_of(outfit(w)), w) != "" and not w in out:
			out.append(w)
	return out


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in shelf:
		if c != null and is_instance_valid(c) and c.state == "shelf":
			out.append(c)
	return out


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func basket_at(p: Vector2) -> int:
	return 0 if p.distance_to(DOLL) <= DOLL_HIT and phase != Phase.DONE else -1


func _flick_target(p: Vector2, vel: Vector2) -> int:
	if vel.length() < FLICK_SPEED or phase == Phase.DONE:
		return -1
	var to := DOLL - p
	var dir := vel.normalized()
	var along := to.dot(dir)
	return 0 if along > 0.0 and along < FLICK_REACH and absf(to.cross(dir)) <= DOLL_HIT else -1


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		if phase == Phase.DONE and phase_time > 2.0:
			_done()
		return true
	for i in LEVER_ANGLES.size():
		if p.distance_to(lever_pos(i)) <= LEVER_SIZE + 22.0:
			pull()
			return true
	for w in Clothes.WEATHERS:
		if p.distance_to(button_pos(w)) <= BUTTON_R + 14.0:
			set_doll_weather(w)
			return true
	for slot in Clothes.SLOTS:   # tap a piece on the doll to take it off
		if worn.has(slot) and p.distance_to(Clothes.wear_pos(slot, DOLL, DOLL_R)) <= 40.0:
			worn.erase(slot)
			Sfx.play("back")
			return true
	return false


func _has_progress() -> bool:
	return not runs.is_empty() or taught > 0


func _drop(c: Card, b: int) -> void:
	var i := shelf.find(c)
	if b < 0:
		c.state = "shelf"
		if i >= 0:
			c.target_pos = shelf_pos(i)
			c.target_rot = facing(shelf_pos(i))
		return
	if i >= 0:
		shelf[i] = null
		refill_in[i] = REFILL_SECONDS
	_fly(c, Clothes.wear_pos(Clothes.slot_of(c.item), DOLL, DOLL_R), func(): put_on(c))


## The kids' doll's weather: its clothes go back, and the robot keeps what it saw.
func set_doll_weather(w: String) -> void:
	if w == doll_weather:
		return
	doll_weather = w
	worn = {}
	Sfx.play("pop", 0.8)
	if button_hint == w:
		button_hint = ""


## A piece goes on the kids' doll, and the robot remembers it for the doll's weather.
func put_on(c: Card) -> void:
	var it: Dictionary = c.item
	c.queue_free()
	worn[Clothes.slot_of(it)] = it
	_remember(it, doll_weather)
	taught += 1
	taught_since_run += 1
	robot.set_mood("happy", 0.6)
	robot.look_at_pos = DOLL
	lever_hint = 1.2   # "test again"


func _step(delta: float) -> void:
	lever_pull = maxf(0.0, lever_pull - delta)
	lever_hint = maxf(0.0, lever_hint - delta)
	button_hint_time += delta
	for i in refill_in.size():
		if shelf[i] == null and refill_in[i] > 0.0:
			refill_in[i] -= delta
			if refill_in[i] <= 0.0:
				_fill_shelf(i)
	for d in shown:
		for slot in d:
			d[slot] += delta
	match phase:
		Phase.READY:
			_process_ready(delta)
		Phase.RUN:
			_process_run(delta)
		Phase.DONE:
			if phase_time > DONE_SECONDS:
				_done()


# ---------------------------------------------------------------- the wardrobe shelf

## A piece ("kind" or "kind:colour"), with a small random change in colour, like every card.
func make_item(spec: String) -> Dictionary:
	var kind := spec.get_slice(":", 0)
	var it := Clothes.make(kind, Color(spec.get_slice(":", 1)) if spec.contains(":") else Color(0, 0, 0, 0))
	it["spec"] = spec
	return it


func shelf_pool() -> Array:
	var out := []
	for k in Clothes.KINDS:
		out.append(k)
		for col in SHELF_COLOURS:
			out.append(k + ":" + col)
	return out


func _fill_shelf(i: int) -> void:
	if phase == Phase.DONE:
		return
	var kinds_on := []
	var helpful := 0
	for c in shelf:
		if c != null and is_instance_valid(c):
			kinds_on.append(c.item["kind"])
			if helps(c.item):
				helpful += 1
	var wrong := score_now() < DAY_COUNT
	var pool: Array = shelf_pool()
	pool.shuffle()
	var pick: Dictionary = make_item(pool[0])
	for spec in pool:
		var it := make_item(spec)
		if it["kind"] in kinds_on:
			continue
		# Keep at least two useful pieces on the shelf while the robot still dresses a doll wrong.
		if wrong and helpful < 2 and not helps(it):
			continue
		pick = it
		break
	var c := _new_card(pick, shelf_pos(i))
	c.state = "shelf"
	c.scale = Vector2.ONE * 0.2
	c.squish(1.0)
	shelf[i] = c


# ---------------------------------------------------------------- testing

## Pull the lever: a test run starts (unless one is running, or the round is done).
func pull() -> void:
	lever_pull = 0.5
	Sfx.play("pop", 0.7)
	if phase != Phase.READY:
		return
	phase = Phase.RUN
	phase_time = 0.0
	runs.append([])
	if runs.size() > LAMP_ROWS:
		runs.pop_front()
	taught_since_run = 0
	button_hint = ""
	for i in DAY_COUNT:
		dressed[i] = {}
		shown[i] = {}
		judged[i] = false
		matched[i] = {}
	run_i = 0
	_start_day()


func _start_day() -> void:
	step = "look"
	step_time = 0.0
	slot_i = 0
	robot.look_at_pos = day_doll_pos(run_i)
	robot.set_mood("think", LOOK_SECONDS + PIECE_SECONDS * Clothes.SLOTS.size())


func _process_run(delta: float) -> void:
	step_time += delta
	match step:
		"look":
			if step_time > LOOK_SECONDS:
				step = "dress"
				step_time = PIECE_SECONDS   # the first piece goes on now
		"dress":
			if step_time >= PIECE_SECONDS:
				step_time = 0.0
				if slot_i >= Clothes.SLOTS.size():
					_judge_day()
					return
				var slot: String = Clothes.SLOTS[slot_i]
				var o := outfit(days[run_i])
				if o.has(slot):
					dressed[run_i][slot] = o[slot][0]
					shown[run_i][slot] = 0.0
					matched[run_i][slot] = o[slot][1]
					Sfx.play("pop", 0.9 + 0.1 * slot_i)
				slot_i += 1
		"judge":
			if step_time > JUDGE_SECONDS:
				run_i += 1
				if run_i >= DAY_COUNT:
					_end_run()
				else:
					_start_day()


func _judge_day() -> void:
	judged[run_i] = true
	var right := Clothes.feel_for(dressed[run_i], days[run_i]) == ""
	runs[-1].append(right)
	robot.set_mood("happy" if right else "oops", 0.5 if right else 0.8)
	step = "judge"
	step_time = 0.0


func _end_run() -> void:
	step = ""
	var right := 0
	for r in runs[-1]:
		if r:
			right += 1
	if right == DAY_COUNT:
		phase = Phase.DONE
		phase_time = 0.0
		robot.set_mood("dance", 3.0)
		robot.celebrate = true
		return
	phase = Phase.READY
	phase_time = 0.0
	ready_time = 0.0
	hint_time = 0.0


func _process_ready(delta: float) -> void:
	ready_time += delta
	hint_time += delta
	if runs.is_empty() or hint_time < HINT_EVERY:
		return
	hint_time = 0.0
	if taught_since_run > 0:
		lever_hint = 1.2   # something new was shown: test again
	elif ready_time > HINT_AFTER:
		var ww := wrong_weathers()
		if not ww.is_empty() and not doll_weather in ww:
			button_hint = ww[0]   # that weather's button glows: "dress the doll for this"
			button_hint_time = 0.0
		else:
			for c in shelf:
				if c != null and is_instance_valid(c) and c.state == "shelf" and helps(c.item):
					c.squish(1.2)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var lk: Dictionary = LOOKS[look]
	draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	for sq in _mat_squares(lk):
		draw_colored_polygon(sq[0], sq[1])
	for i in 48:
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	# The sill under the windows: a wooden band with a soft shadow.
	var band: Color = lk["band"]
	var a_from := deg_to_rad(DAY_ANGLES[0] - 14.0)
	var a_to := deg_to_rad(DAY_ANGLES[-1] + 14.0)
	draw_arc(CENTRE + Vector2(0, 6), DAY_R + 6.0, a_from, a_to, 48, Color(0, 0, 0, 0.06), WINDOW.y + 52.0)
	draw_arc(CENTRE, DAY_R + 6.0, a_from, a_to, 48, band, WINDOW.y + 52.0)
	draw_arc(CENTRE, DAY_R + WINDOW.y / 2.0 + 32.0, a_from, a_to, 48, lk["rail"], 5.0)   # the sill's outer edge
	for i in DAY_COUNT:
		_draw_day(i)
	_draw_lamps()
	# The wardrobe shelf along the bottom: a felt mat with stitched edges, in two parts round the kids' doll.
	for part in [[SHELF_ANGLES[0], SHELF_ANGLES[2]], [SHELF_ANGLES[3], SHELF_ANGLES[5]]]:
		var p_from := deg_to_rad(part[0] - 13.0)
		var p_to := deg_to_rad(part[1] + 13.0)
		draw_arc(CENTRE + Vector2(0, 5), SHELF_R, p_from, p_to, 32, Color(0, 0, 0, 0.06), 132.0)
		draw_arc(CENTRE, SHELF_R, p_from, p_to, 32, lk["mat"], 132.0)
		for side in [-1.0, 1.0]:
			var n := 18
			for k in n:
				if k % 2 == 0:
					var t0 := lerpf(p_from + 0.02, p_to - 0.02, float(k) / n)
					var t1 := lerpf(p_from + 0.02, p_to - 0.02, float(k + 1) / n)
					draw_arc(CENTRE, SHELF_R + side * 54.0, t0, t1, 3, Color(lk["mat"]).darkened(0.12), 3.0)
	for i in SHELF_ANGLES.size():
		draw_circle(shelf_pos(i), 40.0, Color("fbf6ee", 0.7))
	_draw_kids_doll()
	_draw_memory()
	for i in LEVER_ANGLES.size():
		_draw_lever(lever_pos(i), lk)
	for r in ripples:
		var k: float = r[1] / 0.6
		draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)
	# While the robot puts a piece on, a dashed line shows the remembered piece it chose by.
	if phase == Phase.RUN and step == "dress" and slot_i > 0:
		var slot: String = Clothes.SLOTS[slot_i - 1]
		var m: Dictionary = matched[run_i]
		if m.has(slot) and m[slot] >= 0 and m[slot] < memory.size():
			var at := day_doll_pos(run_i) + (Clothes.WEAR[slot][0] as Vector2).rotated(facing(day_pos(run_i))) * DAY_DOLL
			_dashed_line(memory_pos(m[slot]), at, Color("eeb050"), 4.0)


## One test day: a window with its weather, and the doll the robot dresses (wrong or missing pieces get a "?").
func _draw_day(i: int) -> void:
	var p := day_pos(i)
	var w: String = days[i]
	draw_set_transform(p, facing(p), Vector2.ONE)
	var rect := Rect2(-WINDOW / 2.0, WINDOW)
	Things._soft_poly(self, _rect_pts(rect.grow(6.0)), 18.0, Color("c9a27a"))   # the frame
	Things._soft_poly(self, _rect_pts(rect), 14.0, Clothes.SKY[w])
	if phase == Phase.RUN and run_i == i and step != "judge":
		draw_arc(Vector2.ZERO, WINDOW.y * 0.62, 0, TAU, 48, Color("f7d46b", 0.5), 4.0)   # the day being dressed
	Clothes.draw_weather(self, w, Vector2(0, -52), 26.0)
	var feel := Clothes.feel_for(dressed[i], w) if judged[i] else ""
	var on := {}
	for slot in dressed[i]:
		if shown[i].get(slot, 1.0) >= 0.0:
			on[slot] = dressed[i][slot]
	# Pieces pop on: drawn a touch bigger for their first moment (no flicker, just one soft settle).
	Clothes.draw_doll(self, Vector2(0, DOLL_Y), DAY_DOLL, on, feel)
	if judged[i] and feel != "":
		for slot in Clothes.SLOTS:
			if not Clothes.slot_ok(dressed[i], slot, w):
				var q: Vector2 = Vector2(0, DOLL_Y) + Clothes.WEAR[slot][0] * DAY_DOLL + Vector2(36, 0)
				draw_circle(q, 12.0, Color("ff9f45"))
				draw_string(ThemeDB.fallback_font, q + Vector2(-12, 7), "?", HORIZONTAL_ALIGNMENT_CENTER, 24, 20, Color.WHITE)
	if judged[i] and feel == "":
		draw_circle(Vector2(40, 66), 11.0, Color("6fa866"))
		draw_polyline(PackedVector2Array([Vector2(34, 66), Vector2(39, 71), Vector2(47, 61)]), Color.WHITE, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The score: a lamp per day per run, in rows above the windows (newest nearest the robot). Green = dressed right,
## amber = not. All still: no blinking.
func _draw_lamps() -> void:
	for row in LAMP_ROWS:
		var res: Array = runs[row] if row < runs.size() else []
		for i in DAY_COUNT:
			var p := lamp_pos(row, i)
			draw_circle(p, 10.0, Color("c9ad86"))
			if i < res.size():
				draw_circle(p, 8.0, Color("6fa866") if res[i] else Color("eeb050"))
				draw_circle(p + Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.5))
			else:
				draw_circle(p, 8.0, Color("efe2cc"))


## The kids' doll, its backdrop in the chosen weather, and the three weather buttons.
func _draw_kids_doll() -> void:
	Items._ellipse(self, DOLL + Vector2(0, 4), DOLL_R * 1.45, DOLL_R * 1.42, Color(0, 0, 0, 0.05))
	Items._ellipse(self, DOLL, DOLL_R * 1.4, DOLL_R * 1.38, Clothes.SKY[doll_weather])
	for w in Clothes.WEATHERS:
		var bp := button_pos(w)
		var chosen: bool = w == doll_weather
		var r := BUTTON_R * (1.15 if chosen else 1.0)
		if w == button_hint:   # a slow, soft glow (about once every 2 seconds), never a blink
			draw_circle(bp, r + 10.0, Color("f7d46b", 0.25 + 0.2 * sin(button_hint_time * 3.0)))
		draw_circle(bp + Vector2(0, 3), r, Color(0, 0, 0, 0.08))
		draw_circle(bp, r, Clothes.SKY[w])
		draw_arc(bp, r, 0, TAU, 32, Color("6fa866") if chosen else Color("d8c8b0"), 4.0 if chosen else 2.5)
		Clothes.draw_weather(self, w, bp, r * 0.7)
	Clothes.draw_doll(self, DOLL, DOLL_R, worn, Clothes.feel_for(worn, doll_weather, false))


## What the robot remembers: small pieces in three groups round it, each under its weather's picture.
func _draw_memory() -> void:
	for w in Clothes.WEATHERS:
		var sp := memory_sign_pos(w)
		draw_circle(sp, 22.0, Color(Clothes.SKY[w], 0.9))
		Clothes.draw_weather(self, w, sp, 16.0)
	var day_w: String = days[run_i] if phase == Phase.RUN and run_i < DAY_COUNT else ""
	for i in memory.size():
		var p := memory_pos(i)
		var e: Dictionary = memory[i]
		draw_circle(p, 20.0, Color("fffaf2"))
		draw_arc(p, 20.0, 0, TAU, 24, Color("f7d46b") if e["weather"] == day_w else Color("d8c8b0"), 3.0)
		draw_set_transform(p, facing(p), Vector2.ONE)
		Clothes.draw(self, e["item"], Vector2.ZERO, 13.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _rect_pts(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## The rug: every other square tinted, in the look's two tints by row, cut to the table's round edge.
func _mat_squares(lk: Dictionary) -> Array:
	if _mat.has(look):
		return _mat[look]
	var edge := PackedVector2Array()
	for i in 72:
		edge.append(CENTRE + Vector2.from_angle(i * TAU / 72.0) * (TABLE_R - 12.0))
	var out := []
	var n := int(TABLE_R / TILE) + 1
	for i in range(-n, n):
		for j in range(-n, n):
			if (i + j) % 2 != 0:
				continue
			var o := CENTRE + Vector2(i, j) * TILE
			var sq := PackedVector2Array([o, o + Vector2(TILE, 0), o + Vector2(TILE, TILE), o + Vector2(0, TILE)])
			var col: Color = lk["tiles"][absi(j) % 2]
			for piece in Geometry2D.intersect_polygons(sq, edge):
				out.append([piece, Color(col, 0.13)])
	_mat[look] = out
	return out


func _draw_lever(p: Vector2, lk: Dictionary) -> void:
	var k := sin(clampf(lever_pull / 0.5, 0.0, 1.0) * PI)   # 0 → 1 → 0 as it is pulled
	var nudge := sin(lever_hint * 6.0) * 0.18 * minf(lever_hint, 1.0)   # a slow nudge, not a shake
	draw_circle(p + Vector2(0, 5), LEVER_SIZE, Color(0, 0, 0, 0.08))
	draw_set_transform(p, facing(p), Vector2.ONE)
	draw_circle(Vector2.ZERO, LEVER_SIZE, Color("c98f58"))
	draw_circle(Vector2.ZERO, LEVER_SIZE - 9.0, Color("d9a066"))
	var handle := Vector2.from_angle(-PI / 2.0 + 0.5 - k * 1.0 + nudge) * 56.0
	draw_line(Vector2.ZERO, handle, Color("a9795a"), 9.0)
	draw_circle(handle, 17.0, lk["knob"])
	draw_circle(handle + Vector2(-5, -5), 5.0, Color(1, 1, 1, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
