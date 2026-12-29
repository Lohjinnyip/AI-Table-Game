extends BeltLevel
## World 5: "Test and fix", as dress for the weather (a Pok Pok-style dress-up; the user asked for less sorting).
##
## Test:  five weather days hang in windows across the top: the SAME five every run of a round, a fair test (each
##        round, and each visit, picks new ones: see make_round). Pull a lever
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

## The hand-picked rounds (fixed on, for the checks): what the robot was shown before ([kind, weather], in the kind's
## own colour) and the five test days. Round 1 (easy) was never shown snow (starts 3 of 5); round 2 (medium) was
## shown everything but snow boots (3 of 5); round 3 (hard) everything but wellies and the sun hat (2 of 5: two
## subtle misses, on two kinds of day). With fixed off, make_round builds rounds like these at random.
const VARIANTS := [
	{"seen": [["sunhat", "sun"], ["tshirt", "sun"], ["sandals", "sun"],
			["rainhat", "rain"], ["raincoat", "rain"], ["wellies", "rain"]],
		"days": ["sun", "snow", "rain", "snow", "sun"]},
	{"seen": [["sunhat", "sun"], ["tshirt", "sun"], ["sandals", "sun"],
			["rainhat", "rain"], ["raincoat", "rain"], ["wellies", "rain"],
			["woolhat", "snow"], ["puffycoat", "snow"]],
		"days": ["rain", "snow", "sun", "snow", "rain"]},
	{"seen": [["tshirt", "sun"], ["sandals", "sun"],
			["rainhat", "rain"], ["raincoat", "rain"],
			["woolhat", "snow"], ["puffycoat", "snow"], ["snowboots", "snow"]],
		"days": ["sun", "snow", "rain", "snow", "rain"]},
]
## The wardrobe shelf's pieces: every kind in its own colour and these.
const SHELF_COLOURS := ["df5454", "8fbfe0", "f7d46b", "8cc084", "b39ddb"]
## Random rounds (fixed off, see make_round). Up hill: round 1 misses a whole weather (an empty doll, easy to see);
## round 2 has seen every weather but one piece (one "?" on a doll: look closely); round 3 misses two pieces of two
## different weathers (a "?" here and a "?" there: find both). Rounds 1 and 2 start at 2 or 3 of 5, round 3 at 1 to 3.
const ROLL_TRIES := 80
const TINT_CHANCE := 0.3      # a remembered piece the robot was shown before is sometimes in a shelf colour
const EXTRA_CHANCE := 0.25    # and sometimes it was shown a second one of the same kind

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
const DONE_SECONDS := 5.0    # (was 10: the user asked for half the wait after a win)

## Each round has its own still look (one theme per world: a cosy wooden dressing room): pale floorboards (planks,
## light enough that the wooden robot stands out), the sill under the windows (band), the wooden shelves (shelf),
## and the round rag rug under the kids' doll (rug: its rings, outside in).
const LOOKS := [
	{"band": Color("ece1cf"), "rail": Color("cfae86"), "knob": Color("e27d8c"),
		"planks": [Color("f3e8d8"), Color("efe2cf")], "seam": Color("e3d2b9"), "shelf": Color("e3c9a2"),
		"rug": [Color("f6b48f"), Color("f7e3c4"), Color("9cc9e8"), Color("f7e3c4"), Color("f6b48f")]},
	{"band": Color("efdccb"), "rail": Color("c9a27a"), "knob": Color("9cc9e8"),
		"planks": [Color("efeae1"), Color("e9e2d6")], "seam": Color("dcd2c2"), "shelf": Color("dcc6a6"),
		"rug": [Color("8cc084"), Color("f5ecd0"), Color("f7d46b"), Color("f5ecd0"), Color("8cc084")]},
	{"band": Color("ebdfd3"), "rail": Color("bf9a78"), "knob": Color("b39ddb"),
		"planks": [Color("f2e9df"), Color("ede2d6")], "seam": Color("dfd0c0"), "shelf": Color("d9c2a4"),
		"rug": [Color("b39ddb"), Color("f6ecd8"), Color("f6b48f"), Color("f6ecd8"), Color("b39ddb")]},
	# The top stage: a mint room with an orange and blue rug.
	{"band": Color("e6e8d8"), "rail": Color("c9a27a"), "knob": Color("8cc084"),
		"planks": [Color("f1ece2"), Color("ebe5d8")], "seam": Color("ddd4c3"), "shelf": Color("dcc6a6"),
		"rug": [Color("f2a649"), Color("f8eed6"), Color("8fbfe0"), Color("f8eed6"), Color("f2a649")]},
]
## 2 to 4 players (docs/PLAYERS-PLAN.md; seats in this level's frame, seat 1 at the bottom). The kids' doll, its
## weather buttons and the robot stay shared. The five windows leave the top (it is another kid's slice now) for a
## ring of smaller windows round the robot, clear of the doll, each with its column of lamps beside it. Every kid gets
## their own lever and their own wardrobe shelf section in front of them, near the edge, laid out round the doll and
## the house buttons. A piece is flicked (or dragged) to the doll from any seat.
const RING_R := 192.0
const RING_SCALE := 0.62
const RING_ANGLES := [162.0, 234.0, 306.0, 18.0, 90.0]   # an even ring round the robot, day 1 lower left, over the top
const MEMORY_R_RING := 120.0         # the ring: the robot's memory sits between its mat and the windows,
const MEMORY_STEP_RING := 10.0       # in the gaps between the windows
const MEMORY_ANGLES_RING := {"sun": 198.0, "rain": 270.0, "snow": 342.0}
const SLOT_R := Card.SIZE / 2.0 + 4.0
const LEVER_HIT := LEVER_SIZE + 22.0
## 2 to 4 players ("same corner each", the user, 24 Dec 2026): every kid has the same corner at their seat, upright for
## them, with their own doll ("a doll for each kid"). Offsets from the middle for a kid at the bottom edge (y towards
## them); each corner is this turned to its seat (and nudged a little round if a house button is in the way).
const CORNER_SHELF := [Vector2(-132, 330), Vector2(0, 330), Vector2(132, 330)]   # three clothes, nearer the middle
const CORNER_BUTTONS := [Vector2(-225, 430), Vector2(-170, 430), Vector2(-115, 430)]   # sun, rain, snow
const CORNER_DOLL := Vector2(0, 455)
const CORNER_LEVER := Vector2(175, 445)
const CORNER_LIGHT := Vector2(222, 365)  # the kid's part light: lit once they have dressed their doll since the test
const RING_DOLL_R := 44.0
const RING_DOLL_HIT := 80.0
const RING_BUTTON_R := 24.0
const CORNER_NUDGE := 30.0               # degrees a corner may be turned round its seat to clear the house buttons
const RESTING_MAX := 6               # pieces let go on the open table stay there (the oldest goes back first)
const HOME_R := SLOT_R + 30.0        # a piece let go this near a shelf place goes back on the shelf
const REST_CLEAR := 110.0            # resting pieces keep this far from the middle: the robot keeps its taps, and
                                     # a piece beside it is within reach of kids on opposite sides (about 551 px)

const THEME := Color("c9a27a")   # world 5's wood (the start menu's bubble)
const PLANK := 64.0              # a floorboard's width
const RUG_AT := Vector2(540, 805)   # the rag rug under the kids' doll and its weather buttons
const RUG_R := 158.0
const ROBOT_MAT_R := 112.0       # a pale round mat under the wooden robot, so it never blends into the floor

## For the voice line later (the done screen has no words).
const TEXT := {
	"en": {"learned": "We tested the robot, fixed it, and it got better!"},
	"ms": {"learned": "Kita uji robot, baiki, dan ia jadi lebih baik!"},
	"zh": {"learned": "我们测试了机器人，修正了它，它变得更好了！"},
}

enum Phase { READY, RUN, DONE }

var phase := Phase.READY
var variant := 0                     # this round: 0 easy, 1 medium, 2 hard
## The top stage (stage 4; the user, 24 Dec 2026): after the hard round, a harder one again and again until the
## house button or 10 minutes with no touches: the robot never saw one piece for EACH weather (make_round(3)).
var top := false
var next_top := false
var _top_runs := 0     # how many times the top stage has started in a row (the first gets the newest look)
var next_round := 0                  # the round the next restart plays: only a finished round moves it on (after the
                                     # hard one, easy again), so a table left alone, or new visitors, start easy
## true: play the hand-picked VARIANTS exactly (the checks use this). false: every round is a new random set-up
## (make_round), played through first with the real dressing code and rolled again until it is fair.
var fixed := false
var setup := {}                      # this round's set-up: {seen: [[spec, weather]], items, days, missing}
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
var doll_weathers: Array[String] = ["sun"]   # per kid's doll (1 player: the one doll): its weather
var worns: Array[Dictionary] = [{}]          # and what it wears: slot -> item
var part_in: Array[bool] = [false]           # 2 to 4 players: who has dressed their doll since the last test run
var lights_hint := 0.0                       # a lever pulled before every part was in: the unlit lights glow once
var doll_weather: String:                    # the first (1 player: the only) doll's weather
	get:
		return doll_weathers[0]
	set(v):
		doll_weathers[0] = v
var worn: Dictionary:                        # and what it wears
	get:
		return worns[0]
	set(v):
		worns[0] = v
var lever_pull := 0.0
var lever_hint := 0.0
var button_hint := ""                # a weather button that glows softly: "show me this one"
var button_hint_time := 0.0
var ready_time := 0.0
var hint_time := 0.0
var taught := 0
var taught_since_run := 0
var _mat := {}
## The layout for this many players (_lay_out): 1 player is the layout above; 2 to 4 the ring.
var ring := false
var day_angles: Array[float] = []
var day_r := DAY_R
var day_scale := 1.0
var lever_spots: Array[Vector2] = []
var shelf_spots: Array[Vector2] = []
var shelf_seat: Array[int] = []      # whose shelf place each one is (the seat in front of it)
var corner_turn: Array[float] = []   # 2 to 4 players: how each kid's corner is turned (upright for them)
var _handle_look := -1          # the lever handle's stamp, for this look (_draw_lever)
var _handle_pic: Array = []     # its kept picture: [key, half, painter]
var resting: Array[Card] = []        # pieces let go on the open table: they stay, for anyone to carry on (RESTING_MAX)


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
	variant = next_round
	top = next_top
	next_round = 0
	next_top = false
	_top_runs = _top_runs + 1 if top else 0
	look = Looks.pick(variant + 1 + int(top), LOOKS.size(), _top_runs > 1, look)
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	for t in touches.values():
		t["card"] = null
	resting.clear()
	_fill_wardrobe()
	setup = VARIANTS[variant] if fixed else make_round(3 if top else variant)
	var v: Dictionary = setup
	memory.clear()
	for i in v["seen"].size():
		var it: Dictionary = v["items"][i] if v.has("items") else Clothes.plain(v["seen"][i][0])
		_remember(it, v["seen"][i][1], false)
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
	_lay_out()
	phase = Phase.READY   # before the shelf fills: a shelf never fills while a round is done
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
	# The shared touch code keeps a wobble and a "drop here" hint per target: one per doll here (up to 4).
	basket_wobble = [0.0, 0.0, 0.0, 0.0]
	basket_open = [0.0, 0.0, 0.0, 0.0]
	basket_hover = [0.0, 0.0, 0.0, 0.0]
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
	talk_pictures(_talk_key(), _talk_names())
	talk_goal(_talk_key())


## The answer names what the robot was never shown, read from what it was (so the hand-picked rounds work too):
## round 1 a whole weather ("clothes for rainy days"), round 2 one piece and its weather, round 3 its two pieces.
## The top stage misses three: no names.
func _talk_names() -> Dictionary:
	if top:
		return {}
	var seen_k := {}
	var seen_w := {}
	for s in setup.get("seen", []):
		seen_k[str(s[0]).get_slice(":", 0)] = true
		seen_w[s[1]] = true
	var miss: Array = Clothes.KINDS.keys().filter(func(k): return not seen_k.has(k))
	match variant:
		0:
			for w in Clothes.WEATHERS:
				if not seen_w.has(w):
					return {"day": "day_" + w}
		1:
			if not miss.is_empty():
				return {"piece": miss[0], "day": "day_" + Clothes.KINDS[miss[0]]["weather"]}
		_:
			if miss.size() >= 2:
				return {"piece": miss[0], "piece2": miss[1]}
	return {}


## This round's key for the robot's lines (TalkLines): rounds 1 to 3, then the top stage.
func _talk_key() -> String:
	return "testing.top" if top else "testing.%d" % (variant + 1)


## The robot's thought bubble at the win: each weather, with a piece the kids taught for it (or one it knew) below.
func _talk_thought() -> Callable:
	var cols := []   # [weather, item]
	for w in days:
		if cols.any(func(c): return c[0] == w):
			continue
		var pick: Dictionary = {}
		for m in memory:
			if m["weather"] == w and (pick.is_empty() or m["kids"]):
				pick = m["item"]
		cols.append([w, pick])
	cols = cols.slice(0, 4)
	return func(ci: CanvasItem, at: Vector2, r: float):
		var n := cols.size()
		for i in n:
			var x := at.x + (i - (n - 1) / 2.0) * r * (1.9 / maxf(n, 2.0))
			var s := r * (0.4 if n <= 2 else 0.3)
			Clothes.draw_weather(ci, cols[i][0], Vector2(x, at.y - r * 0.36), s)
			if not cols[i][1].is_empty():
				Clothes.draw(ci, cols[i][1], Vector2(x, at.y + r * 0.36), s * 1.3)


# ---------------------------------------------------------------- places

func day_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(day_angles[i])) * day_r


## Where day `i`'s doll stands (in the window's outer half, nearer the kids at that edge).
func day_doll_pos(i: int) -> Vector2:
	return day_pos(i) + (day_pos(i) - CENTRE).normalized() * DOLL_Y * day_scale


## A lamp: 1 player, in rows above the windows; the ring, in a column beside each window.
func lamp_pos(row: int, i: int) -> Vector2:
	if ring:
		var p := day_pos(i)
		return p + Vector2((WINDOW.x / 2.0 + 18.0) * day_scale + 14.0, 22.0 - row * 22.0).rotated(facing(p))
	return CENTRE + Vector2.from_angle(deg_to_rad(day_angles[i])) * (DAY_R - WINDOW.y / 2.0 - 16.0 - row * LAMP_GAP)


func lever_pos(i := 0) -> Vector2:
	return lever_spots[i]


func shelf_pos(i: int) -> Vector2:
	return shelf_spots[i]


## How a piece on shelf place `i` lies: upright for the kid whose section it is (1 player: facing out, as ever).
func shelf_rot(i: int) -> float:
	return corner_turn[shelf_seat[i]] if ring else facing(shelf_pos(i))


## Lays the level out for Players.count: 1 player exactly the layout of the constants above; 2 to 4 the ring of
## windows round the robot, and the same corner for every kid (CORNER_*).
func _lay_out() -> void:
	ring = Players.count > 1
	day_angles.assign(RING_ANGLES if ring else DAY_ANGLES)
	day_r = RING_R if ring else DAY_R
	day_scale = RING_SCALE if ring else 1.0
	lever_spots.clear()
	shelf_spots.clear()
	shelf_seat.clear()
	corner_turn.clear()
	if not ring:
		for a in LEVER_ANGLES:
			lever_spots.append(CENTRE + Vector2.from_angle(deg_to_rad(a)) * LEVER_R)
		for a in SHELF_ANGLES:
			shelf_spots.append(CENTRE + Vector2.from_angle(deg_to_rad(a)) * SHELF_R)
			shelf_seat.append(0)
		return
	for seat in Players.count:
		corner_turn.append(_corner_turn(seat))
		lever_spots.append(corner_pt(seat, CORNER_LEVER))
		for k in CORNER_SHELF.size():
			shelf_spots.append(corner_pt(seat, CORNER_SHELF[k]))
			shelf_seat.append(seat)


## A point of kid `seat`'s corner (an offset as for the kid at the bottom), on the table.
func corner_pt(seat: int, local: Vector2) -> Vector2:
	return CENTRE + local.rotated(corner_turn[seat])


## Everything in a corner: [offset, radius].
func corner_parts() -> Array:
	var out := [[CORNER_DOLL, RING_DOLL_R * 1.4], [CORNER_LEVER, LEVER_HIT], [CORNER_LIGHT, Players.LIGHT_R + 6.0]]
	for o in CORNER_SHELF:
		out.append([o, SLOT_R])
	for o in CORNER_BUTTONS:
		out.append([o, RING_BUTTON_R + 6.0])
	return out


## How kid `seat`'s corner is turned: upright for them, facing their seat, or turned a little round it (at most
## CORNER_NUDGE degrees) when that is what keeps it in their slice and clear of the house buttons and windows.
func _corner_turn(seat: int) -> float:
	var base := Players.facing(seat)
	for k in int(CORNER_NUDGE) + 1:
		for sgn in ([1.0] if k == 0 else [1.0, -1.0]):
			var t := base + deg_to_rad(k * sgn)
			if _corner_fits(seat, t):
				return t
	return base


func _corner_fits(seat: int, t: float) -> bool:
	var sl := Players.slice(seat)
	for part in corner_parts():
		var p: Vector2 = CENTRE + (part[0] as Vector2).rotated(t)
		var r: float = part[1]
		var d := p.distance_to(CENTRE)
		var a := (p - CENTRE).angle()
		var half := asin(minf(1.0, r / d)) + deg_to_rad(2.0)
		var off := angle_difference(Players.seats[seat], a)
		if absf(off) + half > PI / Players.count:
			return false
		for h in house_spots():
			if p.distance_to(h) < r + HomeButton.R + 8.0:
				return false
		for i in DAY_COUNT:
			if window_gap(i, p) < r + 4.0:
				return false
	return true


## The house buttons (game.gd, not turned with the level) where they are in this level's frame.
func house_spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for a in HomeButton.SPOT_ANGLES:
		out.append(CENTRE + Vector2.from_angle(a - board_turn) * HomeButton.SPOT_R)
	return out


## How far `p` is from window `i`'s frame (the ring: its own sill), 0 inside it.
func window_gap(i: int, p: Vector2) -> float:
	var c := day_pos(i)
	var local := (p - c).rotated(-facing(c)) / day_scale
	var half := WINDOW / 2.0 + (Vector2(18, 18) if ring else Vector2(6, 6))
	var d := Vector2(maxf(absf(local.x) - half.x, 0.0), maxf(absf(local.y) - half.y, 0.0))
	return d.length() * day_scale


## A weather button of kid `seat`'s doll (1 player: the doll's arc of buttons).
func button_pos(weather: String, seat := 0) -> Vector2:
	if ring:
		return corner_pt(seat, CORNER_BUTTONS[Clothes.WEATHERS.find(weather)])
	return CENTRE + Vector2.from_angle(deg_to_rad(WEATHER_ANGLES[Clothes.WEATHERS.find(weather)])) * WEATHER_R


func button_r() -> float:
	return RING_BUTTON_R if ring else BUTTON_R


## Kid `seat`'s doll (1 player: the one doll), its size, how it is turned, and where a piece goes on it.
func doll_pos(seat := 0) -> Vector2:
	return corner_pt(seat, CORNER_DOLL) if ring else DOLL


func doll_r() -> float:
	return RING_DOLL_R if ring else DOLL_R


func doll_rot(seat := 0) -> float:
	return corner_turn[seat] if ring else 0.0


func wear_pos(slot: String, seat := 0) -> Vector2:
	return doll_pos(seat) + (Clothes.WEAR[slot][0] as Vector2).rotated(doll_rot(seat)) * doll_r()


func doll_count() -> int:
	return doll_weathers.size()


func light_pos(seat: int) -> Vector2:
	return corner_pt(seat, CORNER_LIGHT)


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
	if ring:
		var ar: float = MEMORY_ANGLES_RING[w] + (rank - (n - 1) / 2.0) * MEMORY_STEP_RING
		return CENTRE + Vector2.from_angle(deg_to_rad(ar)) * MEMORY_R_RING
	var a: float = MEMORY_ANGLES[w] + (rank - (n - 1) / 2.0) * MEMORY_STEP
	return CENTRE + Vector2.from_angle(deg_to_rad(a)) * MEMORY_R


func memory_sign_pos(weather: String) -> Vector2:
	if ring:
		return CENTRE + Vector2.from_angle(deg_to_rad(MEMORY_ANGLES_RING[weather])) * (RING_R - 10.0)
	return CENTRE + Vector2.from_angle(deg_to_rad(MEMORY_ANGLES[weather])) * (MEMORY_R + 40.0)


# ---------------------------------------------------------------- the robot's thinking

## Remembers `item` as something for `weather`. Only MEMORY_EACH per weather and place: the oldest makes room.
func _remember(item: Dictionary, weather: String, kids := true) -> void:
	_remember_in(memory, item, weather, kids)


static func _remember_in(mem: Array[Dictionary], item: Dictionary, weather: String, kids := true) -> void:
	var slot := Clothes.slot_of(item)
	var same: Array[int] = []
	for j in mem.size():
		if mem[j]["weather"] == weather and mem[j]["slot"] == slot:
			same.append(j)
	if same.size() >= MEMORY_EACH:
		mem.remove_at(same[0])
	mem.append({"item": item, "weather": weather, "slot": slot, "features": Clothes.features(item), "kids": kids})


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
## Speed: the answer only depends on the weather and the memory (the wardrobe never changes), and working it out is
## costly (every wardrobe piece against every memory). A new shelf piece asks it again for every piece on the shelf, a
## ~20 ms hitch on the table; so answers are kept, each with the memory it was for (checked whole, not just by hash).
## Callers only read the answer.
var _outfits := {}   # hash -> [weather, copy of mem, answer]


func outfit(weather: String, mem: Array[Dictionary] = memory) -> Dictionary:
	var h := hash([weather, mem])
	var e: Array = _outfits.get(h, [])
	if not e.is_empty() and e[0] == weather and e[1] == mem:
		return e[2]
	var out := _work_out_outfit(weather, mem)
	if _outfits.size() > 400:
		_outfits.clear()
	_outfits[h] = [weather, mem.duplicate(true), out]
	return out


func _work_out_outfit(weather: String, mem: Array[Dictionary]) -> Dictionary:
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


## How many of the five test days (or `on_days`) the robot would dress right now.
func score_now(mem: Array[Dictionary] = memory, on_days: Array = []) -> int:
	var n := 0
	for w in (days if on_days.is_empty() else on_days):
		if Clothes.feel_for(_worn_of(outfit(w, mem)), w) == "":
			n += 1
	return n


## Per day of `on_days`: the places the robot would dress wrong (or leave empty).
func wrong_slots(mem: Array[Dictionary], on_days: Array) -> Array:
	var out := []
	for w in on_days:
		var on := _worn_of(outfit(w, mem))
		var bad: Array[String] = []
		for slot in Clothes.SLOTS:
			if not Clothes.slot_ok(on, slot, w):
				bad.append(slot)
		out.append(bad)
	return out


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


# ---------------------------------------------------------------- random rounds

## The robot's own wardrobe for the test: each kind once, in its own colour (the same every run: a fair test).
func _fill_wardrobe() -> void:
	if not wardrobe.is_empty():
		return
	for k in Clothes.KINDS:
		wardrobe.append(Clothes.plain(k))
	_outfits.clear()


## A new random set-up for round `n` (0, 1 or 2), checked by setup_ok; after ROLL_TRIES misses, the hand-picked one.
## Round 1: a whole weather the robot was never shown, on 2 or 3 of the days. Round 2 (harder, subtler): it has seen
## every weather but one piece, whose weather is on 2 or 3 of the days, and all three weathers come up. Round 3
## (hard): two pieces of two different weathers it never saw, and all three weathers come up.
func make_round(n: int) -> Dictionary:
	_fill_wardrobe()
	for attempt in ROLL_TRIES:
		var r := _roll(n)
		if setup_ok(r, n):
			return r
	if n >= VARIANTS.size():
		return make_round(VARIANTS.size() - 1)   # no top round found: a hard one
	return VARIANTS[n]


func _roll(n: int) -> Dictionary:
	var ws: Array = Clothes.WEATHERS.duplicate()
	var missing := ""   # round 1: a weather; round 2: a kind; round 3: two kinds, "a,b"; top: three, "a,b,c"
	var miss_w := ""
	var seen_kinds: Array = []
	var miss_ws: Array = []   # round 3: both missed kinds' weathers
	if n >= 2:   # round 3: two kinds it never saw, in two weathers; top: three, one in each weather
		var ks: Array = Clothes.KINDS.keys()
		ks.shuffle()
		var picked: Array = []
		for k in ks:
			if picked.size() < (3 if n >= 3 else 2) and not miss_ws.has(Clothes.KINDS[k]["weather"]):
				picked.append(k)
				miss_ws.append(Clothes.KINDS[k]["weather"])
		missing = ",".join(PackedStringArray(picked))
		for k in ks:
			if not k in picked:
				seen_kinds.append(k)
	elif n == 0:
		miss_w = ws[randi() % ws.size()]
		missing = miss_w
		for k in Clothes.KINDS:
			if Clothes.KINDS[k]["weather"] != miss_w:
				seen_kinds.append(k)
	else:
		var ks: Array = Clothes.KINDS.keys()
		missing = ks[randi() % ks.size()]
		miss_w = Clothes.KINDS[missing]["weather"]
		for k in ks:
			if k != missing:
				seen_kinds.append(k)
	var seen := []
	for k in seen_kinds:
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
	if n >= 2:   # every weather comes up; the third (the one it knows) on 1 to 3 days
		d = ws.duplicate()
		while d.size() < DAY_COUNT:
			d.append(ws[randi() % ws.size()])
	else:
		var others: Array = ws.filter(func(w): return w != miss_w)
		for i in (2 + randi() % 2):
			d.append(miss_w)
		while d.size() < DAY_COUNT:
			d.append(others[randi() % others.size()])
	d.shuffle()
	return {"seen": seen, "items": items, "days": d, "missing": missing}


## The memory set-up `r` starts with, as the game builds it.
func _start_memory(r: Dictionary) -> Array[Dictionary]:
	var mem: Array[Dictionary] = []
	for i in r["seen"].size():
		var it: Dictionary = r["items"][i] if r.has("items") else Clothes.plain(r["seen"][i][0])
		_remember_in(mem, it, r["seen"][i][1], false)
	return mem


## Whether set-up `r` plays as round `n` should, with the real dressing code: it starts at 2 to 4 of 5 (round 3: 1 to
## 3; never 5); round 1's wrong dolls miss most of an outfit, round 2's and 3's miss exactly one piece (round 3: in two
## different weathers); every test day uses at least two weathers (rounds 2 and 3: all three); and the kids putting the right pieces on a doll of each wrong weather (one example
## per wrong place, in its own colour) gets all five right.
func setup_ok(r: Dictionary, n: int) -> bool:
	var d: Array = r["days"]
	var kinds_of_day := {}
	for w in d:
		kinds_of_day[w] = true
	if kinds_of_day.size() < (3 if n > 0 else 2):
		return false
	var mem := _start_memory(r)
	var start := score_now(mem, d)
	var lo := 0 if n >= 3 else 1 if n == 2 else 2   # the top stage may start with none right
	if start < lo or start > (3 if n >= 2 else DAY_COUNT - 1):
		return false
	var bad := wrong_slots(mem, d)
	var to_fix := {}   # weather -> {slot: true}
	for i in d.size():
		var b: Array = bad[i]
		if b.is_empty():
			continue
		if (n == 0 and b.size() < 2) or (n > 0 and b.size() != 1):
			return false
		for slot in b:
			if not to_fix.has(d[i]):
				to_fix[d[i]] = {}
			to_fix[d[i]][slot] = true
	if n == 2 and to_fix.size() < 2:
		return false
	if n >= 3 and to_fix.size() < 3:
		return false   # the top stage: a piece to fix in every weather
	for w in to_fix:
		for slot in to_fix[w]:
			for k in Clothes.KINDS:
				if Clothes.KINDS[k]["slot"] == slot and Clothes.KINDS[k]["weather"] == w:
					_remember_in(mem, Clothes.plain(k), w, true)
	return score_now(mem, d) == DAY_COUNT


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in shelf:
		if c != null and is_instance_valid(c) and c.state == "shelf":
			out.append(c)
	for c in resting:
		if is_instance_valid(c) and c.state == "rest":
			out.append(c)
	return out


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


## The doll a piece let go at `p` is put on (its kid's seat; 1 player: 0), or -1.
func basket_at(p: Vector2) -> int:
	if phase == Phase.DONE:
		return -1
	for seat in doll_count():
		if p.distance_to(doll_pos(seat)) <= (RING_DOLL_HIT if ring else DOLL_HIT):
			return seat
	return -1


func _flick_target(p: Vector2, vel: Vector2) -> int:
	if vel.length() < FLICK_SPEED or phase == Phase.DONE:
		return -1
	var dir := vel.normalized()
	var best := -1
	var best_off := INF
	for seat in doll_count():
		var to := doll_pos(seat) - p
		var along := to.dot(dir)
		var off := absf(to.cross(dir))
		if along > 0.0 and along < FLICK_REACH and off <= (RING_DOLL_HIT * 1.3 if ring else DOLL_HIT) and off < best_off:
			best = seat
			best_off = off
	return best


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		if phase == Phase.DONE and phase_time > 2.0:
			_done()
		return true
	for i in lever_spots.size():
		if p.distance_to(lever_pos(i)) <= LEVER_SIZE + 22.0:
			pull()
			return true
	for seat in doll_count():
		for w in Clothes.WEATHERS:
			if p.distance_to(button_pos(w, seat)) <= button_r() + 14.0:
				set_doll_weather(w, seat)
				return true
		for slot in Clothes.SLOTS:   # tap a piece on a doll to take it off
			if worns[seat].has(slot) and p.distance_to(wear_pos(slot, seat)) <= 40.0 * doll_r() / DOLL_R:
				worns[seat].erase(slot)
				Sfx.play("back")
				return true
	return false


## A finished round: the next one is harder; after the hard one comes the top stage, and then the top stage again.
func _done() -> void:
	next_top = variant >= VARIANTS.size() - 1
	next_round = mini(variant + 1, VARIANTS.size() - 1)
	super()


func _update_basket_hints(_delta: float) -> void:
	pass   # no baskets to open: a doll takes a piece as it is


func _has_progress() -> bool:
	return not runs.is_empty() or taught > 0


## The tutorial hand (round 1 only, while the kids can act, not while the robot dresses its dolls).
func _tutorial_on() -> bool:
	return variant == 0 and _hand_ready()


## (Not until every picture is made as the level opens, see _make_shelf_pics: the hand is play, so it must be smooth.
## Headless checks have no renderer, so no picture is ever ready there: they don't wait.)
func _hand_ready() -> bool:
	return phase == Phase.READY and (_pics_ready or not wait_for_pics)


static var wait_for_pics := DisplayServer.get_name() != "headless"


## Which round is being played (BeltLevel: the guided round's words), or null on the top stage.
func _demo_level() -> Variant:
	return null if top else variant


## The guided round (BeltLevel.GUIDE_QUIET) shows pulling the lever; after the robot's test run it shows picking the
## weather it got wrong and dressing the doll, then the lever again. From the second test on, the kids work out what
## the robot still gets wrong, with a hint after 10 s.
func _guide_taught() -> bool:
	return runs.size() >= 2


## What to do next: pull the lever to test the robot (first, or after showing it something new), pick the weather
## it gets wrong for the kids' doll, then put a piece that helps on the doll.
func _tutorial_move() -> Dictionary:
	if runs.is_empty():
		return {"at": lever_pos(0)}
	if ring:
		for seat in doll_count():
			if not part_in[seat]:
				return _tutorial_for(seat)
		return {"at": lever_pos(0)}
	if taught_since_run > 0:
		return {"at": lever_pos(0)}
	var ww := wrong_weathers()
	if ww.is_empty():
		return {"at": lever_pos(0)}
	if not doll_weather in ww:
		return {"at": button_pos(ww[0])}
	var best: Card = null   # the helpful piece nearest the doll (on the shelf, or resting on the table)
	for c in _grabbable():
		if helps(c.item):
			if best == null or c.position.distance_to(DOLL) < best.position.distance_to(DOLL):
				best = c
	if best != null:
		return {"from": best.position, "to": wear_pos(Clothes.slot_of(best.item)), "card": best}
	return {}


## 2 to 4 players: what kid `seat` does for their part. A helpful piece (theirs, or the nearest): pick its weather
## on their doll, then put it on. Nothing helpful anywhere: any piece of theirs on their doll still counts.
func _tutorial_for(seat: int) -> Dictionary:
	var best: Card = null
	for c in _grabbable():
		if helps(c.item):
			var mine: bool = shelf.find(c) >= 0 and shelf_seat[shelf.find(c)] == seat
			var best_mine: bool = best != null and shelf.find(best) >= 0 and shelf_seat[shelf.find(best)] == seat
			if best == null or (mine and not best_mine) or (mine == best_mine
					and c.position.distance_to(doll_pos(seat)) < best.position.distance_to(doll_pos(seat))):
				best = c
	if best == null:
		for j in shelf.size():
			var c = shelf[j]
			if shelf_seat[j] == seat and c != null and is_instance_valid(c) and c.state == "shelf":
				best = c
				break
	if best == null:
		return {}
	var w := Clothes.weather_of(best.item)
	if helps(best.item) and doll_weathers[seat] != w:
		return {"at": button_pos(w, seat)}
	return {"from": best.position, "to": wear_pos(Clothes.slot_of(best.item), seat), "card": best}


## A piece let go: onto the doll (it is put on), back on the shelf (it goes home: its own place, or, for a resting
## piece, put away), or anywhere else on the table: it stays there, for anyone to pick up and carry on (kids relay
## pieces through the middle to the doll).
func _drop(c: Card, b: int) -> void:
	var i := shelf.find(c)
	resting.erase(c)
	if b >= 0:
		_leave_shelf(i)
		_fly(c, wear_pos(Clothes.slot_of(c.item), b), func(): put_on(c, b))
		return
	var p := c.target_pos
	var home := _near_shelf(p) or p.distance_to(CENTRE) > TABLE_R - 30.0
	if i >= 0 and (home or p.distance_to(shelf_pos(i)) <= HOME_R or phase == Phase.DONE):
		c.state = "shelf"
		c.target_pos = shelf_pos(i)
		c.target_rot = shelf_rot(i)
		return
	if home or phase == Phase.DONE:
		_vanish(c)
		return
	_leave_shelf(i)
	c.state = "rest"
	c.target_pos = RestSpot.clear(p, _rest_blocks())
	c.target_rot = facing(c.target_pos)
	resting.append(c)
	while resting.size() > RESTING_MAX:
		_vanish(resting.pop_front())


## A piece left shelf place `i` (if it came from one): a new one fills it soon.
func _leave_shelf(i: int) -> void:
	if i >= 0:
		shelf[i] = null
		refill_in[i] = REFILL_SECONDS


func _near_shelf(p: Vector2) -> bool:
	return shelf_spots.any(func(s: Vector2): return p.distance_to(s) <= HOME_R)


## The spots a resting piece keeps off: the robot, the levers, the weather buttons, the windows and the house
## buttons (a piece lying on them would take their taps, or hide the test).
func _rest_blocks() -> Array:
	var half := Card.SIZE / 2.0
	var out := [[CENTRE, REST_CLEAR]]
	for i in lever_spots.size():
		out.append([lever_pos(i), LEVER_HIT + half * 0.6])
	for seat in doll_count():
		for w in Clothes.WEATHERS:
			out.append([button_pos(w, seat), button_r() + 14.0 + half * 0.6])
		if ring:
			out.append([light_pos(seat), Players.LIGHT_R + half * 0.5])
	for i in DAY_COUNT:
		out.append([day_pos(i), (WINDOW.x / 2.0 + 18.0) * day_scale + 20.0])   # its width: a piece beside the robot stays in reach
	for h in house_spots():
		out.append([h, HomeButton.R + half])
	return out


func _vanish(c: Card) -> void:
	c.tweened = true
	c.state = "flying"
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2.ZERO, 0.2)
	tw.tween_callback(c.queue_free)


## The kids' doll's weather: its clothes go back, and the robot keeps what it saw.
func set_doll_weather(w: String, seat := 0) -> void:
	if w == doll_weathers[seat]:
		return
	doll_weathers[seat] = w
	worns[seat] = {}
	goal_reached()   # a weather picked: the tutorial hand waits again
	Sfx.play("pop", 0.8)
	if button_hint == w:
		button_hint = ""


## A piece goes on the kids' doll, and the robot remembers it for the doll's weather.
## (2 to 4 players: on kid `seat`'s doll, for its weather; that kid's part light comes on.)
func put_on(c: Card, seat := 0) -> void:
	var it: Dictionary = c.item
	c.queue_free()
	worns[seat][Clothes.slot_of(it)] = it
	_remember(it, doll_weathers[seat])
	taught += 1
	taught_since_run += 1
	part_in[seat] = true
	goal_reached()   # a piece shown to the robot: the tutorial hand waits again
	robot.set_mood("happy", 0.6)
	robot.look_at_pos = doll_pos(seat)
	lever_hint = 1.2   # "test again"


func _step(delta: float) -> void:
	lever_pull = maxf(0.0, lever_pull - delta)
	lever_hint = maxf(0.0, lever_hint - delta)
	button_hint_time += delta
	lights_hint = maxf(0.0, lights_hint - delta)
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


## A shelf piece's picture: the piece in its plain colour, without the small random change its item keeps for the
## robot (too small to see). So the shelf has a few pictures, all made when the level opens (_make_shelf_pics),
## instead of a new one for every piece dealt during play: each was a hitch on the table (28 Dec 2026).
func _shelf_pic(spec: String) -> Dictionary:
	return Clothes.plain(spec.get_slice(":", 0), Color(spec.get_slice(":", 1)) if spec.contains(":") else Color(0, 0, 0, 0))


var _pic_cards: Array[Card] = []   # one card (never shown) per shelf piece whose pictures are still being made
var _pics_ready := false


const SHELF_PICS_PER_FRAME := 18   # many a frame, so all 108 are made while the level opens (two a frame took ~5 s)


## Makes every shelf piece's pictures (resting and lifted; see _shelf_pic), then every other picture the level shows
## during play (_level_pics), as the level opens, SHELF_PICS_PER_FRAME a frame, and keeps them for good, so they are
## made once (the first time the world opens) and the next openings find them ready. Called from _draw until they
## are all made (opening may hitch; play may not).
func _make_shelf_pics() -> void:
	if _pics_ready:
		return
	Stamp.allow_more(SHELF_PICS_PER_FRAME)
	if _pic_cards.is_empty():
		for spec in shelf_pool():
			var c := Card.new()
			c.item = _shelf_pic(spec)
			_pic_cards.append(c)
	var started := 0
	var still: Array[Card] = []
	for c in _pic_cards:
		if started < SHELF_PICS_PER_FRAME:
			started += c.premake(cv)
		if c.premade():
			c.free()
		else:
			still.append(c)
	_pic_cards = still
	var all_made := true
	for pic in _level_pics():
		if not Stamp.has(pic[0]) and started < SHELF_PICS_PER_FRAME:
			Stamp.keep(pic[0])
			Stamp.draw(cv, pic[0], pic[1], pic[2], Vector2.ZERO, 0.0, Color(1, 1, 1, 0))   # unseen
			if Stamp.has(pic[0]):
				started += 1
		all_made = all_made and Stamp.is_ready(pic[0])
	_pics_ready = _pic_cards.is_empty() and all_made


func _exit_tree() -> void:
	for c in _pic_cards:   # the level closed before they were all made: none may stay half made
		if is_instance_valid(c):
			for key in c._premake_keys():
				if Stamp.has(key) and not Stamp.is_ready(key):
					Stamp.forget(key)
			c.free()
	_pic_cards.clear()
	for pic in _lvl_pics:   # (their painters may need this level)
		if Stamp.has(pic[0]) and not Stamp.is_ready(pic[0]):
			Stamp.forget(pic[0])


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
	var helpful_here := 0   # in this kid's own shelf section (the ring)
	for j in shelf.size():
		var c = shelf[j]
		if c != null and is_instance_valid(c):
			var mine: bool = shelf_seat[j] == shelf_seat[i]
			if mine:
				kinds_on.append(c.item["kind"])   # no two of a kind in one kid's section (1 player: the whole shelf)
			if helps(c.item):
				helpful += 1
				if mine:
					helpful_here += 1
	var wrong := score_now() < DAY_COUNT
	var pool: Array = shelf_pool()
	pool.shuffle()
	var pick: Dictionary = make_item(pool[0])
	for spec in pool:
		var it := make_item(spec)
		if it["kind"] in kinds_on:
			continue
		# Keep at least two useful pieces on the shelf while the robot still dresses a doll wrong, and with more
		# players, one in front of every kid.
		if wrong and (helpful < 2 or (ring and helpful_here < 1)) and not helps(it):
			continue
		pick = it
		break
	var c := _new_card(pick, shelf_pos(i))
	c.shown = _shelf_pic(pick["spec"])
	c.state = "shelf"
	c.snap_rotation(shelf_rot(i))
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
	if ring and not runs.is_empty() and not all_parts_in():
		lights_hint = 2.0   # not yet: the lights still out glow softly ("they haven't dressed theirs yet")
		robot.set_mood("think", 0.6)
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


## 2 to 4 players: every kid has dressed their doll since the last test (then the robot tests again).
func all_parts_in() -> bool:
	return part_in.all(func(x): return x)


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
		talk_lesson(_talk_key(), _talk_thought())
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
	if ring:
		if all_parts_in():
			lever_hint = 1.2   # every kid's part is in: test again
		elif ready_time > HINT_AFTER:
			for c in _grabbable():   # helpful pieces in front of the kids still to dress their doll
				var j := shelf.find(c)
				if helps(c.item) and (j < 0 or not part_in[shelf_seat[j]]):
					c.squish(1.2)
		return
	if taught_since_run > 0:
		lever_hint = 1.2   # something new was shown: test again
	elif ready_time > HINT_AFTER:
		var ww := wrong_weathers()
		if not ww.is_empty() and not doll_weather in ww:
			button_hint = ww[0]   # that weather's button glows: "dress the doll for this"
			button_hint_time = 0.0
		else:
			for c in _grabbable():
				if helps(c.item):
					c.squish(1.2)


# ---------------------------------------------------------------- drawing

## The still scenery, drawn once per look (BeltLevel.scenery): the floorboards, the rim, the rag rug, the robot's
## mat, the sill, every window with its weather, the wooden shelves and the pale shelf places.
func _paint_scenery() -> void:
	var lk: Dictionary = LOOKS[look]
	cv.draw_circle(CENTRE, TABLE_R, lk["planks"][0])
	for pl in _mat_squares(lk):
		if pl[2]:
			cv.draw_polyline(pl[0], pl[1], 2.0)
		else:
			cv.draw_colored_polygon(pl[0], pl[1])
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	cv.draw_arc(CENTRE, TABLE_R - 24.0, 0, TAU, 160, Color(THEME, 0.55), 4.0)   # world 5's wood, inside the rim
	if not ring:   # decorations: 1 player only ("same corner each" leaves them out)
		_draw_rug(lk)
	# The robot's pale round mat, with a soft shadow and a stitched edge.
	cv.draw_circle(CENTRE + Vector2(0, 5), ROBOT_MAT_R, Color(0.35, 0.3, 0.2, 0.06))
	cv.draw_circle(CENTRE, ROBOT_MAT_R, Color("faf5ec"))
	for k in 36:
		var a := k * TAU / 36.0
		cv.draw_arc(CENTRE, ROBOT_MAT_R - 9.0, a, a + TAU / 72.0, 3, Color("e6d9c4"), 2.5)
	if not ring:
		# The sill under the windows: a wooden band with a soft shadow. (The ring: each window has its own sill.)
		var band: Color = lk["band"]
		var a_from := deg_to_rad(DAY_ANGLES[0] - 14.0)
		var a_to := deg_to_rad(DAY_ANGLES[-1] + 14.0)
		cv.draw_arc(CENTRE + Vector2(0, 6), DAY_R + 6.0, a_from, a_to, 48, Color(0, 0, 0, 0.06), WINDOW.y + 52.0)
		cv.draw_arc(CENTRE, DAY_R + 6.0, a_from, a_to, 48, band, WINDOW.y + 52.0)
		cv.draw_arc(CENTRE, DAY_R + WINDOW.y / 2.0 + 32.0, a_from, a_to, 48, lk["rail"], 5.0)   # the sill's outer edge
	for i in DAY_COUNT:
		_draw_window(i)
	# The wardrobe shelves: 1 player, two wooden shelves along the bottom round the kids' doll; the ring, one per
	# run of shelf places in each kid's section. Each a frame with three boards (a seam between them, a nail at each
	# end) and a little grain. All still.
	if not ring:
		for part in shelf_runs():
			_draw_shelf_run(part[0], part[1], lk)
	for i in shelf_spots.size():
		cv.draw_circle(shelf_pos(i), 40.0 if not ring else SLOT_R - 6.0, Color("fbf6ee", 0.7))
	# What changes only now and then, under all the live drawing: the memory signs, the levers' bases. (The kids'
	# backdrops, weather buttons and part lights change during play, so they are stamps instead: see
	# _draw_kids_corners. Drawing the whole scenery again when a kid tapped a weather was a stutter on the table.)
	_paint_memory_signs()
	for i in lever_spots.size():
		_paint_lever_base(lever_pos(i))


## The windows show the round's weathers and the layout follows the number of kids (and the house buttons), all set
## when a round starts (restart(), which also counts round_id up), so the scenery is drawn again once a round; and
## again when a kid picks a weather for their doll or a part light goes on or off.
func _scenery_key() -> Array:
	return super() + [round_id]


## What is drawn every frame, over the scenery: the day being dressed and the test dolls, the lamps, a weather
## button's glow, the kids' dolls, the part lights' hint rings, the robot's memory, the lever handles, the ripples and
## the dashed line. Each doll, lamp group, memory piece and handle is one picture (Stamp); what only changes on a tap
## (the kids' backdrops and buttons, the part lights, the memory signs, the lever bases) lies in the scenery.
func _draw() -> void:
	_make_shelf_pics()
	_draw_kids_corners()   # first: under all the rest, as when they were in the scenery
	_draw_day_ring()
	_draw_days()
	_draw_lamps()
	_draw_button_glow()
	_draw_kids_dolls()
	if ring:
		for seat in doll_count():
			_draw_part_light(seat)
	_draw_memory()
	var lk: Dictionary = LOOKS[look]
	for i in lever_spots.size():
		_draw_lever(lever_pos(i), lk, corner_turn[i] if ring else facing(lever_pos(i)))
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)
	# While the robot puts a piece on, a dashed line shows the remembered piece it chose by.
	if phase == Phase.RUN and step == "dress" and slot_i > 0:
		var slot: String = Clothes.SLOTS[slot_i - 1]
		var m: Dictionary = matched[run_i]
		if m.has(slot) and m[slot] >= 0 and m[slot] < memory.size():
			var at := day_doll_pos(run_i) + (Clothes.WEAR[slot][0] as Vector2).rotated(facing(day_pos(run_i))) * DAY_DOLL * day_scale
			_dashes(memory_pos(m[slot]), at, Color("eeb050"), 4.0)


## BeltLevel._dashed_line's dashes (the same places, sliding the same way), as one draw command instead of one per dash.
func _dashes(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	var dist := a.distance_to(b)
	var dir := (b - a) / maxf(dist, 0.001)
	var d := fmod(time * 60.0, 24.0)
	var pts := PackedVector2Array()
	while d < dist:
		pts.append(a + dir * d)
		pts.append(a + dir * minf(d + 12.0, dist))
		d += 24.0
	if not pts.is_empty():
		cv.draw_multiline(pts, col, width)


## The two wooden shelves along the bottom (1 player): [from, to] angles in degrees.
func shelf_runs() -> Array:
	return [[SHELF_ANGLES[0] - 13.0, SHELF_ANGLES[2] + 13.0], [SHELF_ANGLES[3] - 13.0, SHELF_ANGLES[5] + 13.0]]


func _draw_shelf_run(from_deg: float, to_deg: float, lk: Dictionary) -> void:
	var p_from := deg_to_rad(from_deg)
	var p_to := deg_to_rad(to_deg)
	cv.draw_arc(CENTRE + Vector2(0, 6), SHELF_R, p_from - 0.01, p_to + 0.01, 32, Color(0.35, 0.3, 0.2, 0.08), 146.0)
	cv.draw_arc(CENTRE, SHELF_R, p_from - 0.01, p_to + 0.01, 32, THEME, 146.0)          # the frame
	cv.draw_arc(CENTRE, SHELF_R, p_from + 0.012, p_to - 0.012, 32, lk["shelf"], 132.0)  # the boards
	var grain: Color = Color(lk["shelf"]).darkened(0.08)
	for b in 3:   # three boards across, with grain lines in fixed places
		var rr := SHELF_R - 44.0 + b * 44.0
		for g in 3:
			var t0 := lerpf(p_from, p_to, 0.08 + 0.3 * g + 0.05 * b)
			cv.draw_arc(CENTRE, rr + 8.0 * sin(g * 2.3 + b), t0, t0 + 0.12, 8, grain, 2.0)
	for rr in [SHELF_R - 22.0, SHELF_R + 22.0]:
		cv.draw_arc(CENTRE, rr, p_from + 0.012, p_to - 0.012, 32, Color(THEME, 0.8), 2.5)
	for a in [p_from + 0.035, p_to - 0.035]:
		for rr in [SHELF_R - 44.0, SHELF_R, SHELF_R + 44.0]:
			cv.draw_circle(CENTRE + Vector2.from_angle(a) * rr, 3.0, Color("a9795a"))


## One test day's window (still, in the scenery): the ring's own little sill, the frame, the sky and the weather.
func _draw_window(i: int) -> void:
	var p := day_pos(i)
	var w: String = days[i]
	var rect := Rect2(-WINDOW / 2.0, WINDOW)
	if ring:   # its own little sill, with a soft shadow
		cv.draw_set_transform(p + Vector2(0, 5), facing(p), Vector2.ONE * day_scale)
		Things._soft_poly(cv, _rect_pts(rect.grow(18.0)), 22.0, Color(0, 0, 0, 0.06))
		cv.draw_set_transform(p, facing(p), Vector2.ONE * day_scale)
		Things._soft_poly(cv, _rect_pts(rect.grow(18.0)), 22.0, LOOKS[look]["band"])
	cv.draw_set_transform(p, facing(p), Vector2.ONE * day_scale)
	_paint_window(w)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A window's frame, sky and weather, centred on (0, 0) (in the scenery, or a stamp).
func _paint_window(w: String) -> void:
	var rect := Rect2(-WINDOW / 2.0, WINDOW)
	Things._soft_poly(cv, _rect_pts(rect.grow(6.0)), 18.0, Color("c9a27a"))   # the frame
	Things._soft_poly(cv, _rect_pts(rect), 14.0, Clothes.SKY[w])
	Clothes.draw_weather(cv, w, Vector2(0, -52), 26.0)


## One test day, over its window: the doll the robot dresses (wrong or missing pieces get a "?") and the ring round
## the day being dressed.
## The day being dressed: its ring, and 1 player the window after it drawn again over the ring's edge (a stamp). (They
## used to be drawn just before that day's doll; nothing of them reaches another doll, so they can come first.)
func _draw_day_ring() -> void:
	if phase != Phase.RUN or run_i >= DAY_COUNT or step == "judge":
		return
	var p := day_pos(run_i)
	cv.draw_set_transform(p, facing(p), Vector2.ONE * day_scale)
	cv.draw_arc(Vector2.ZERO, WINDOW.y * 0.62, 0, TAU, 48, Color("f7d46b", 0.5), 4.0)
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 1 player: the ring is wider than a window and its edge reaches the next windows' frames. It always went over the
	# window before and under the window after, so the window after is drawn again over it.
	if not ring and run_i + 1 < DAY_COUNT:
		var q := day_pos(run_i + 1)
		var pic := _pic_window(days[run_i + 1])
		Stamp.draw(cv, pic[0], pic[1], pic[2], q, facing(q), Color.WHITE, Vector2.ONE * day_scale)


## The test dolls over their windows, as layers of kept pictures (see _level_pics), worked out again only when one
## changes.
func _draw_days() -> void:
	var mask := 0   # which pieces have popped on
	var bit := 1
	for i in DAY_COUNT:
		for slot in dressed[i]:
			if shown[i].get(slot, 1.0) >= 0.0:
				mask |= bit
			bit <<= 1
	_show_stamps("days", hash([days, dressed, judged, mask, ring]), _build_days)


func _build_days() -> Array:
	var out := []
	for i in DAY_COUNT:
		var p := day_pos(i)
		var w: String = days[i]
		var feel := Clothes.feel_for(dressed[i], w) if judged[i] else ""
		var on := {}
		for slot in dressed[i]:
			if shown[i].get(slot, 1.0) >= 0.0:
				on[slot] = dressed[i][slot]
		var xf := Transform2D(facing(p), Vector2.ONE * day_scale, 0.0, p)
		_add_doll(out, xf, Vector2(0, DOLL_Y), DAY_DOLL, on, feel)
		if judged[i] and feel != "":   # a "?" by each wrong or missing piece
			for slot in Clothes.SLOTS:
				if not Clothes.slot_ok(dressed[i], slot, w):
					_add_pic(out, _pic_ask(), xf, Vector2(0, DOLL_Y) + Clothes.WEAR[slot][0] * DAY_DOLL + Vector2(36, 0))
		if judged[i] and feel == "":   # dressed right: a tick
			_add_pic(out, _pic_tick(), xf, Vector2(40, 66))
	return out


## A doll as layers (Clothes.draw_doll's): its body, each piece it wears, the marks of its feeling. `at` and its size
## `r` are in the frame `xf` puts on the table.
func _add_doll(out: Array, xf: Transform2D, at: Vector2, r: float, worn: Dictionary, feel: String) -> void:
	_add_pic(out, _pic_body(r, feel), xf, at)
	for slot in ["feet", "body", "head"]:
		if worn.has(slot) and worn[slot] != null:
			_add_pic(out, _pic_piece(_spec_of(worn[slot]), Clothes.WEAR[slot][1] * r), xf, at + Clothes.WEAR[slot][0] * r)
	if feel != "":
		_add_pic(out, _pic_marks(r, feel), xf, at)


## One kept picture (`pic`: [key, half, painter]) at `at` in the frame `xf`, for _show_stamps.
func _add_pic(out: Array, pic: Array, xf: Transform2D, at: Vector2) -> void:
	out.append([pic[0], pic[1], pic[2], xf * at, xf.get_rotation(), xf.get_scale()])


## Speed: working out a stamp's key and painter costs more script time than showing it, so each group of stamps (the
## test dolls, the lamps, the memory, the kids' dolls) keeps its list and works it out again (`build`) only when what
## it shows changes (`sig`, a hash of that). name -> [sig, [[key, half, painter, at, rot, size], ...]]
var _stamp_sets := {}


func _show_stamps(set_name: String, sig: int, build: Callable) -> void:
	var e: Array = _stamp_sets.get(set_name, [])
	if e.is_empty() or e[0] != sig:
		e = [sig, build.call()]
		_stamp_sets[set_name] = e
	for d: Array in e[1]:
		Stamp.draw(cv, d[0], d[1], d[2], d[3], d[4], Color.WHITE, d[5])


# ---------------------------------------------------------------- kept pictures

## Every picture the level shows during play, each [key, half, painter] (the same key: the same picture), made while
## it opens (_make_shelf_pics) and kept for good. Making a new picture during play was a stutter on the table (28 Dec
## 2026: 7 slow frames of 26 to 43 ms in one test run, and more as kids dressed their doll): the test dolls, the lamps
## and the memory were each one picture of what they showed, so every new outfit, score or remembered piece was a
## new picture. Now a doll is layers (its body, each piece, the marks of its feeling), a lamp one picture per colour
## and a memory piece its disc and its piece, so these few pictures show them all.
var _lvl_pics: Array = []


func _level_pics() -> Array:
	if not _lvl_pics.is_empty():
		return _lvl_pics
	var out := []
	for r in [DAY_DOLL, doll_r()]:
		for feel in ["", "warm", "soggy", "chilly"]:
			out.append(_pic_body(r, feel))
			if feel != "":
				out.append(_pic_marks(r, feel))
	for k in Clothes.KINDS:   # the test dolls wear the robot's wardrobe: one plain piece of each kind
		out.append(_pic_piece(k, Clothes.WEAR[Clothes.KINDS[k]["slot"]][1] * DAY_DOLL))
	for spec in shelf_pool():   # the kids' dolls and the memory: every piece the shelf deals (and the plain ones)
		out.append(_pic_piece(spec, Clothes.WEAR[Clothes.KINDS[spec.get_slice(":", 0)]["slot"]][1] * doll_r()))
		out.append(_pic_mem_piece(spec))
	for lit in [false, true]:
		out.append(_pic_mem_disc(lit))
	for st in ["-", "g", "a"]:
		out.append(_pic_lamp(st))
	out.append(_pic_ask())
	out.append(_pic_tick())
	for w in Clothes.WEATHERS:
		if not ring:
			out.append(_pic_window(w))
		out.append(_pic_backdrop(w))
		for chosen in [false, true]:
			out.append(_pic_button(w, chosen))
	if ring:
		for on in [false, true]:
			out.append(_pic_light(on))
	for lk in LOOKS:
		out.append(_pic_handle(lk))
	_lvl_pics = out
	return out


## A doll's body in its feeling (Clothes.draw_doll_body), size `r`, centred on (0, 0).
func _pic_body(r: float, feel: String) -> Array:
	return ["testfix body %s %.1f" % [feel, r], Vector2(r * 0.9, r * 1.25),
		func(ci: CanvasItem): Clothes.draw_doll_body(ci, Vector2.ZERO, r, feel)]


## The marks of a doll's feeling, over its clothes (Clothes.draw_doll_marks).
func _pic_marks(r: float, feel: String) -> Array:
	return ["testfix marks %s %.1f" % [feel, r], Vector2(r * 0.9, r * 1.25),
		func(ci: CanvasItem): Clothes.draw_doll_marks(ci, Vector2.ZERO, r, feel)]


## A piece as a doll wears it, `s` its size there (Clothes.WEAR), in its spec's plain colour.
func _pic_piece(spec: String, s: float) -> Array:
	var it := _shelf_pic(spec)
	return ["testfix piece %s %.1f" % [spec, s], Vector2.ONE * s * 1.04,
		func(ci: CanvasItem): Clothes._piece(ci, it["kind"], it["colour"], Vector2.ZERO, s)]


## A memory piece's disc, its rim yellow while the robot dresses a doll of its weather.
func _pic_mem_disc(lit: bool) -> Array:
	var mr := _mem_r()
	return ["testfix memdisc %s %.0f" % [lit, mr], Vector2.ONE * (mr + 2.0), func(ci: CanvasItem):
		ci.draw_circle(Vector2.ZERO, mr, Color("fffaf2"))
		ci.draw_arc(Vector2.ZERO, mr, 0, TAU, 24, Color("f7d46b") if lit else Color("d8c8b0"), 3.0)]


## The piece on a memory disc.
func _pic_mem_piece(spec: String) -> Array:
	var mr := _mem_r()
	var it := _shelf_pic(spec)
	return ["testfix memitem %s %.0f" % [spec, mr], Vector2.ONE * mr * 0.71,
		func(ci: CanvasItem): Clothes.draw(ci, it, Vector2.ZERO, mr * 0.65)]


## A lamp: "g" green (dressed right), "a" amber (not), "-" not run yet.
func _pic_lamp(st: String) -> Array:
	return ["testfix lamp %s" % st, Vector2(12, 12), func(ci: CanvasItem):
		ci.draw_circle(Vector2.ZERO, 10.0, Color("c9ad86"))
		if st != "-":
			ci.draw_circle(Vector2.ZERO, 8.0, Color("6fa866") if st == "g" else Color("eeb050"))
			ci.draw_circle(Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.5))
		else:
			ci.draw_circle(Vector2.ZERO, 8.0, Color("efe2cc"))]


## The "?" by a test doll's wrong or missing piece.
func _pic_ask() -> Array:
	return ["testfix ask", Vector2(13, 13), func(ci: CanvasItem):
		ci.draw_circle(Vector2.ZERO, 12.0, Color("ff9f45"))
		ci.draw_string(ThemeDB.fallback_font, Vector2(-12, 7), "?", HORIZONTAL_ALIGNMENT_CENTER, 24, 20, Color.WHITE)]


## The tick by a test doll dressed right.
func _pic_tick() -> Array:
	return ["testfix tick", Vector2(12, 12), func(ci: CanvasItem):
		ci.draw_circle(Vector2.ZERO, 11.0, Color("6fa866"))
		ci.draw_polyline(PackedVector2Array([Vector2(-6, 0), Vector2(-1, 5), Vector2(7, -5)]), Color.WHITE, 3.0)]


## A window (1 player: drawn again over the ring round the day being dressed; see _draw_day_ring).
func _pic_window(w: String) -> Array:
	return ["testfix window %s %.2f" % [w, day_scale], WINDOW / 2.0 + Vector2(10, 10), _stamp_paint.bind(_paint_window.bind(w))]


## A kid's doll backdrop in its weather.
func _pic_backdrop(w0: String) -> Array:
	var r := doll_r()
	return ["testfix backdrop %s %.1f" % [w0, r], Vector2(r * 1.45 + 3.0, r * 1.42 + 7.0),
		_stamp_paint.bind(_paint_backdrop.bind(r, w0))]


## A weather button (the chosen one bigger, with a green rim).
func _pic_button(w: String, chosen: bool) -> Array:
	var br := button_r() * (1.15 if chosen else 1.0)
	return ["testfix button %s %s %.1f" % [w, chosen, br], Vector2.ONE * (br + 6.0),
		_stamp_paint.bind(_paint_weather_button.bind(w, chosen, br))]


## A part light (2 to 4 players).
func _pic_light(on: bool) -> Array:
	return ["testfix light %s" % on, Vector2.ONE * (Players.LIGHT_R * 1.9 + 3.0), _stamp_paint.bind(_paint_part_light.bind(on))]


## A lever's handle in look `lk` (each round has its look).
func _pic_handle(lk: Dictionary) -> Array:
	return ["testfix handle %s" % (lk["knob"] as Color).to_html(), Vector2(80, 80), _stamp_paint.bind(_paint_handle.bind(lk))]


## The piece an item shows as: its spec ("kind" or "kind:colour"), drawn in that plain colour (see _shelf_pic). The
## robot's wardrobe and the hand-picked rounds' memory are plain pieces with no spec: their kind.
func _spec_of(it: Dictionary) -> String:
	return it.get("spec", it["kind"])


## The score: a lamp per day per run, in rows above the windows (newest nearest the robot). Green = dressed right,
## amber = not. All still: no blinking.
## Each lamp is a kept picture, one per colour (see _level_pics).
func _draw_lamps() -> void:
	_show_stamps("lamps", hash([runs, ring]), _build_lamps)


func _build_lamps() -> Array:
	var out := []
	for row in LAMP_ROWS:
		for i in DAY_COUNT:
			_add_pic(out, _pic_lamp(_lamp_state(row, i)), Transform2D.IDENTITY, lamp_pos(row, i))
	return out


## A lamp: "g" green (dressed right), "a" amber (not), "-" not run yet.
func _lamp_state(row: int, i: int) -> String:
	var res: Array = runs[row] if row < runs.size() else []
	if i >= res.size():
		return "-"
	return "g" if res[i] else "a"


## 1 player: the weather button the robot wants shown glows softly. (Only its ring round the button shows, as the
## button lies in the scenery under it: so it is drawn as that ring.)
func _draw_button_glow() -> void:
	if button_hint == "" or ring:   # a slow, soft glow (about once every 2 seconds), never a blink
		return
	var bp := button_pos(button_hint)
	var br := button_r() * (1.15 if button_hint == doll_weathers[0] else 1.0)
	cv.draw_arc(bp, br + 5.0, 0, TAU, 32, Color("f7d46b", 0.25 + 0.2 * sin(button_hint_time * 3.0)), 10.0)


## The kids' dolls, as layers of kept pictures (see _add_doll), worked out again only when what one wears or its
## weather changes.
func _draw_kids_dolls() -> void:
	_show_stamps("dolls", hash([worns, doll_weathers, ring, corner_turn]), _build_kids_dolls)


func _build_kids_dolls() -> Array:
	var out := []
	var r := doll_r()
	for seat in doll_count():
		var feel := Clothes.feel_for(worns[seat], doll_weathers[seat], false)
		_add_doll(out, Transform2D(doll_rot(seat), doll_pos(seat)), Vector2.ZERO, r, worns[seat], feel)
	return out


## A kids' doll's backdrop in its weather and its three weather buttons (in the scenery: they change only when a
## button is tapped).
func _draw_kids_corners() -> void:
	_show_stamps("corners", hash([doll_weathers, part_in, ring, round_id, corner_turn, doll_count()]), _build_corners)


## Each kid's doll backdrop in its weather, its three weather buttons and (2 to 4 players) its part light, as stamps.
func _build_corners() -> Array:
	var out := []
	for seat in doll_count():
		var w0: String = doll_weathers[seat]
		_add_pic(out, _pic_backdrop(w0), Transform2D.IDENTITY, doll_pos(seat))
		for w in Clothes.WEATHERS:
			_add_pic(out, _pic_button(w, w == w0), Transform2D(doll_rot(seat), button_pos(w, seat)), Vector2.ZERO)
	if ring:
		for seat in doll_count():
			_add_pic(out, _pic_light(part_in[seat]), Transform2D.IDENTITY, light_pos(seat))
	return out


## A kid's doll backdrop in weather `w0`, centred on (0, 0).
func _paint_backdrop(r: float, w0: String) -> void:
	Items._ellipse(cv, Vector2(0, 4), r * 1.45, r * 1.42, Color(0, 0, 0, 0.05))
	Items._ellipse(cv, Vector2.ZERO, r * 1.4, r * 1.38, Clothes.SKY[w0])


## A weather button, centred on (0, 0), unturned (its stamp is turned to face the kid).
func _paint_weather_button(w: String, chosen: bool, br: float) -> void:
	cv.draw_circle(Vector2(0, 3), br, Color(0, 0, 0, 0.08))
	cv.draw_circle(Vector2.ZERO, br, Clothes.SKY[w])
	cv.draw_arc(Vector2.ZERO, br, 0, TAU, 32, Color("6fa866") if chosen else Color("d8c8b0"), 4.0 if chosen else 2.5)
	Clothes.draw_weather(cv, w, Vector2.ZERO, br * 0.7)


## Kid `seat`'s part light (2 to 4 players), drawn as Players.draw_part_lights draws them (steady: lit warm yellow
## with a soft halo, unlit a pale empty lamp), at their corner. A lever pulled too soon: the unlit ones get a soft
## warm ring that fades once (no blinking).
func _draw_part_light(seat: int) -> void:
	var p := light_pos(seat)
	if not part_in[seat] and lights_hint > 0.0:   # (the lamp is a stamp under it: only the ring round it shows)
		var lr := Players.LIGHT_R
		cv.draw_arc(p, lr * 1.55, 0, TAU, 32, Color("eeb050", 0.35 * minf(lights_hint, 1.0)), lr * 1.1)


## A part light itself, centred on (0, 0) (a stamp: it changes when a kid dresses their doll or a test runs).
func _paint_part_light(on: bool) -> void:
	var p := Vector2.ZERO
	if on:
		cv.draw_circle(p, Players.LIGHT_R * 1.9, Color(Players.LIGHT_ON, 0.25))
	cv.draw_circle(p, Players.LIGHT_R, Players.LIGHT_ON if on else Players.LIGHT_OFF)
	cv.draw_arc(p, Players.LIGHT_R, 0.0, TAU, 32, Players.LIGHT_RIM, 3.0, true)


## What the robot remembers: small pieces in three groups round it, each under its weather's picture.
## (The signs lie in the scenery.) Each piece is two kept pictures: its disc (lit or not) and the piece.
func _draw_memory() -> void:
	var day_w: String = days[run_i] if phase == Phase.RUN and run_i < DAY_COUNT else ""
	_show_stamps("memory", hash([memory, day_w, ring]), _build_memory.bind(day_w))


func _build_memory(day_w: String) -> Array:
	var out := []
	for i in memory.size():
		var p := memory_pos(i)
		var e: Dictionary = memory[i]
		var xf := Transform2D(facing(p), p)
		_add_pic(out, _pic_mem_disc(e["weather"] == day_w), xf, Vector2.ZERO)
		_add_pic(out, _pic_mem_piece(_spec_of(e["item"])), xf, Vector2.ZERO)
	return out


## A memory piece's size.
func _mem_r() -> float:
	return 15.0 if ring else 20.0


## The weather pictures over the robot's memory groups (in the scenery: they never change).
func _paint_memory_signs() -> void:
	for w in Clothes.WEATHERS:
		var sp := memory_sign_pos(w)
		var sr := 18.0 if ring else 22.0
		cv.draw_circle(sp, sr, Color(Clothes.SKY[w], 0.9))
		Clothes.draw_weather(cv, w, sp, sr * 0.72)


func _rect_pts(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## The floor: soft floorboards across the table, every other one a shade darker, with seams and staggered board
## ends, cut to the table's round edge. Worked out once per look: [points, colour, is_line].
func _mat_squares(lk: Dictionary) -> Array:
	if _mat.has(look):
		return _mat[look]
	var edge := PackedVector2Array()
	for i in 72:
		edge.append(CENTRE + Vector2.from_angle(i * TAU / 72.0) * (TABLE_R - 12.0))
	var out := []
	var n := int(TABLE_R / PLANK) + 1
	for j in range(-n, n):
		var y := CENTRE.y + j * PLANK
		var o := Vector2(CENTRE.x - TABLE_R, y)
		var strip := PackedVector2Array([o, o + Vector2(2.0 * TABLE_R, 0), o + Vector2(2.0 * TABLE_R, PLANK), o + Vector2(0, PLANK)])
		for piece in Geometry2D.intersect_polygons(strip, edge):
			out.append([piece, lk["planks"][absi(j) % 2], false])
		# The seam under this board, and where two boards meet (staggered row by row).
		var half := sqrt(maxf(0.0, pow(TABLE_R - 14.0, 2) - pow(y + PLANK - CENTRE.y, 2)))
		if half > 10.0:
			out.append([PackedVector2Array([Vector2(CENTRE.x - half, y + PLANK), Vector2(CENTRE.x + half, y + PLANK)]), lk["seam"], true])
		var mid := sqrt(maxf(0.0, pow(TABLE_R - 20.0, 2) - pow(y + PLANK / 2.0 - CENTRE.y, 2)))
		var x := CENTRE.x - TABLE_R + fposmod(j * 173.0, 300.0)
		while x < CENTRE.x + TABLE_R:
			if absf(x - CENTRE.x) < mid - 6.0:
				out.append([PackedVector2Array([Vector2(x, y + 3.0), Vector2(x, y + PLANK - 3.0)]), lk["seam"], true])
			x += 300.0
	_mat[look] = out
	return out


## The round rag rug under the kids' doll and its weather buttons: soft, hand-braided rings (a little bumpy, the
## same every time), with a stitched line between them.
func _draw_rug(lk: Dictionary) -> void:
	var rings: Array = lk["rug"]
	Items._ellipse(cv, RUG_AT + Vector2(0, 6), RUG_R + 2.0, RUG_R + 2.0, Color(0.35, 0.3, 0.2, 0.07))
	for k in rings.size():
		var rr := RUG_R - k * (RUG_R / rings.size())
		var pts := PackedVector2Array()
		for i in 64:
			var a := i * TAU / 64.0
			pts.append(RUG_AT + Vector2.from_angle(a) * (rr + 2.5 * sin(a * 9.0 + k * 1.7)))
		cv.draw_colored_polygon(pts, Color(rings[k]).lerp(Color("fbf6ee"), 0.35))
		if k > 0:
			for i in 40:
				if i % 2 == 0:
					var a0 := i * TAU / 40.0
					cv.draw_arc(RUG_AT, rr + 2.0, a0, a0 + TAU / 40.0, 3, Color(rings[k - 1]).darkened(0.08), 2.0)


## A lever (2 to 4 players: upright for its kid, so its handle leans away from their clothes).
## Its round base lies in the scenery; the handle is one picture a frame (Stamp), turned as it is pulled or nudges.
func _draw_lever(p: Vector2, lk: Dictionary, rot: float) -> void:
	var k := sin(clampf(lever_pull / 0.5, 0.0, 1.0) * PI)   # 0 → 1 → 0 as it is pulled
	var nudge := sin(lever_hint * 6.0) * 0.18 * minf(lever_hint, 1.0)   # a slow nudge, not a shake
	if _handle_look != look:
		_handle_look = look
		_handle_pic = _pic_handle(lk)
	Stamp.draw(cv, _handle_pic[0], _handle_pic[1], _handle_pic[2], p, rot - k * 1.0 + nudge)


## A lever's round base and its shadow (in the scenery).
func _paint_lever_base(p: Vector2) -> void:
	cv.draw_circle(p + Vector2(0, 5), LEVER_SIZE, Color(0, 0, 0, 0.08))
	cv.draw_circle(p, LEVER_SIZE, Color("c98f58"))
	cv.draw_circle(p, LEVER_SIZE - 9.0, Color("d9a066"))


## A lever's handle at rest, round the lever's middle (a stamp, turned as it is pulled).
func _paint_handle(lk: Dictionary) -> void:
	var handle := Vector2.from_angle(-PI / 2.0 + 0.5) * 56.0
	cv.draw_line(Vector2.ZERO, handle, Color("a9795a"), 9.0)
	cv.draw_circle(handle, 17.0, lk["knob"])
	cv.draw_circle(handle + Vector2(-5, -5), 5.0, Color(1, 1, 1, 0.45))
