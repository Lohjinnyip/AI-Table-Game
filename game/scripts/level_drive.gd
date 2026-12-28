extends BeltLevel
## World 2, level 4: "Copy me" (training data: the robot learns to do what it was shown).
##
## Teach:  a wiggly road goes round the table, with a little fruit cart on the start line. Kids drive the cart with
##         a finger, passing it round the table, for one lap. The robot watches: every few steps it remembers where
##         the cart was on the road, how it was moving, how the road bent, and what the kid did next.
## Robot:  the road changes shape, and the robot's own cart drives one lap of the new road by itself. At each moment
##         it does what the kid did in the most similar moment (CopyLearner). Careful driving makes a careful robot;
##         zigzags make it zigzag; driving on the grass makes it drive on the grass. Mistakes are copied too.
## Rounds 2 and 3: the robot forgets, and kids teach it again on a new road (maybe a silly way this time), then it
##         drives again. Easy, medium, hard: each round's roads wiggle more, and the robot's road is further from the
##         one it was shown. Voice line for later: "The robot copies what you show it."
##
## No belt and no baskets: this level draws its own table.
##
## 1 to 4 players (docs/PLAYERS-PLAN.md; Players, read at restart): one player plays as above. With 2 to 4, the lap
## is a relay: there is still one cart and one road, and each kid drives the cart through the slice in front of them,
## then lets go at the hand-over mark (a chalk line across the road and a little orange pennant on the inner verge)
## for the next kid. Any finger can still drive anywhere; the marks only suggest turns. The edge of the slice the
## cart is in glows softly (it fades over, never blinks), so the kid whose turn it is can see it. The robot copies
## the whole lap, whoever drove it.

const CopyLearner := preload("res://scripts/copy_learner.gd")
const CartScript := preload("res://scripts/car.gd")

const ROAD_R := 320.0        # the road's middle, on average, from the table's centre
const ROAD_W := 48.0         # half the road's width
const GRASS := 40.0          # the cart can go this far onto the grass on either side, no further
const START := PI / 2.0      # the start line (bottom of the table)
const STEP := 0.05           # radians along the road between remembered moments (about 125 a lap)
const MAX_TURN := 0.12       # radians a frame the cart can move toward the finger (it can't jump across the table)
const PAUSE := 0.5           # a step slower than this many seconds means the kid stopped: it is not remembered
const RATE_SCALE := 300.0    # sideways speed (px per radian) that counts as "1" for the robot
const BEND_LOOK := 0.35      # how far ahead (radians) the robot looks at the road's bend
const SPEED_MIN := 0.5       # the robot's cart speed, radians per second
const SPEED_MAX := 2.5
const MORPH_SECONDS := 1.2   # the road changes shape this slowly
const DONE_SECONDS := 5.0    # (was 10: the user asked for half the wait after a win)
## Road shapes [wiggles, turn, how far it wiggles]: teach 1, robot 1, teach 2, robot 2, teach 3, robot 3. The
## hand-picked roads that fixed = true plays (the checks use them). Round 3 (hard): four deep wiggles, and the robot's
## road is shifted half a wiggle, so it bends out where the kids' road bent in.
const ROADS := [[3, 0.0, 42.0], [4, 1.1, 36.0], [2, 2.0, 42.0], [4, 2.6, 38.0], [4, 0.5, 38.0], [4, 3.6, 37.0]]
const ROUNDS := 3
## Random roads (fixed = false), up hill: round 1's teach road is gentle, and the robot's road is a near copy of it
## (the same wiggles or one more, turned a little); round 2's roads wiggle more, and the robot's road is further from
## the one it was shown; round 3's (hard) wiggle most (four deep wiggles: the most that fits, see BEND_R_MIN), and
## the robot's road is furthest from the one it was shown. WIGGLE_MAX keeps the road (plus the grass) inside 450 px of the centre, clear of the house
## buttons at 492 and the robot in the middle. BEND_R_MIN keeps the tightest bend at least this round (px), so the
## road never pinches: the hand-picked roads, which drive fine, go down to about 133.
const WIGGLE_MAX := 42.0
const BEND_R_MIN := 130.0

## true: play ROADS exactly (the checks use this). false: every run gets new roads from make_roads().
var fixed := false
var roads: Array = ROADS   # this run's six road shapes (two a round)

# Market-square look (world 2's fruit-stall theme; this level's own look, different from levels 1–3): a warm sandy
# road with soft grass verges, cobbles and baskets of fruit round it. All still except the carts.
const GRASS_COL := Color("d3e6bd")
const ROAD_COL := Color("e6d3b3")
const EDGE_COL := Color("cfb48f")
const LINE_COL := Color("fbf3e6")
const COBBLE_COL := Color("e8dccb")
const TUFT_COL := Color("b5cf9c")
const HANDOVER_COL := Color("f2a649")   # the hand-over pennants (2+ players)
const RELAY_GLOW_COL := Color("f7d46b")   # the soft glow at the edge of the slice the cart is in (2+ players)
const RELAY_GLOW_R := 480.0
const RELAY_FADE := 2.0                   # the glow moves over to the next slice in about half a second

var robot: Robot
var memory := CopyLearner.new()
var cart: CartScript    # the kids' cart
var bot_cart: CartScript    # the robot's cart
var stage := "teach"  # teach, lap_done, robot, after, done
var round_no := 1
var results: Array[float] = []   # per round: how much of its lap the robot's cart spent on the road (0..1)

var road: Array = ROADS[0]
var road_from: Array = ROADS[0]
var morph := 1.0       # 0..1 while the road changes from road_from to road

# The kids' cart. theta keeps counting past TAU, so a lap is START to START + TAU.
var cart_theta := START
var cart_s := 0.0      # across the road: 0 = the middle, + = outward
var have_mark := false
var mark_theta := 0.0
var mark_s := 0.0
var mark_t := 0.0
var mark_rate := 0.0
var kid_trail: Array[Vector2] = []   # (theta, s) of each remembered moment

# The robot's cart.
var bot_theta := START
var bot_s := 0.0
var bot_rate := 0.0
var bot_off := false
var bot_log: Array[float] = []       # s every STEP along the lap
var bot_trail: Array[Vector2] = []

# Players (see the top): how many, where their slices meet, and each slice's glow (0..1).
var players := 1
var borders: Array[float] = []   # angles where one kid's slice ends and the next one's begins (2+ players)
var relay_glow: Array[float] = []


func _ready() -> void:
	super()
	_road_layer = Node2D.new()
	_road_layer.show_behind_parent = true   # just over the scenery, under the level's own drawing (as before)
	_road_layer.draw.connect(_draw_road_layer)
	add_child(_road_layer)
	robot = Robot.new()
	robot.position = CENTRE
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	cart = CartScript.new()
	add_child(cart)
	bot_cart = CartScript.new()
	bot_cart.robot_cart = true
	add_child(bot_cart)
	restart()


func restart() -> void:
	round_id += 1
	round_no = 1
	results.clear()
	roads = ROADS if fixed else make_roads()
	_seat_players()
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	_start_teach()


## Reads Players: one slice per kid, and where neighbouring slices meet (the hand-over marks).
func _seat_players() -> void:
	players = Players.count
	borders.clear()
	relay_glow.clear()
	for i in players:
		relay_glow.append(0.0)
		if players >= 2:
			borders.append(Players.slice(i).x)


## The seat whose kid should drive now: the slice the cart is in (2+ players, while kids teach), or -1.
func relay_seat() -> int:
	if players < 2 or stage != "teach":
		return -1
	return Players.seat_of(cart.position)


func _update_relay(delta: float) -> void:
	var on := relay_seat()
	for i in relay_glow.size():
		relay_glow[i] = move_toward(relay_glow[i], 1.0 if i == on else 0.0, delta * RELAY_FADE)


# ---------------------------------------------------------------- the road

func _shape_r(shape: Array, theta: float) -> float:
	return ROAD_R + shape[2] * sin(shape[0] * theta + shape[1])


## The road's middle, this far from the table's centre at angle theta (while it changes shape, part way between).
func road_r(theta: float) -> float:
	var r := _shape_r(road, theta)
	if morph < 1.0:
		r = lerpf(_shape_r(road_from, theta), r, smoothstep(0.0, 1.0, morph))
	return r


## The point at angle theta, s across the road from its middle.
func point(theta: float, s: float) -> Vector2:
	return CENTRE + Vector2.from_angle(theta) * (road_r(theta) + s)


## +1 when the road ahead swings out by 40 px, -1 when it swings in.
func bend(theta: float) -> float:
	return (road_r(theta + BEND_LOOK) - road_r(theta)) / 40.0


## What the robot notices at a moment (see CopyLearner).
func features(theta: float, s: float, rate: float) -> Array:
	return [s / ROAD_W, rate / RATE_SCALE, bend(theta)]


## Rotation for a cart at theta moving `rate` px per radian across the road (its front is drawn pointing up).
func heading(theta: float, s: float, rate: float) -> float:
	var dr := (road_r(theta + 0.01) - road_r(theta - 0.01)) / 0.02 + rate
	var along := Vector2.from_angle(theta) * dr + Vector2.from_angle(theta + PI / 2.0) * (road_r(theta) + s)
	return along.angle() + PI / 2.0


## How wiggly a road shape is: how far its middle swings in and out per radian, on average (wiggles x how far).
static func wiggliness(shape: Array) -> float:
	return float(shape[0]) * float(shape[2])


## How different two road shapes are: how far apart their middles are, on average round the lap (px).
static func road_gap(a: Array, b: Array) -> float:
	var sum := 0.0
	for i in 180:
		var th := i * TAU / 180.0
		sum += absf(a[2] * sin(a[0] * th + a[1]) - b[2] * sin(b[0] * th + b[1]))
	return sum / 180.0


## The road's tightest bend (px, the radius of the curve its middle makes), both where it curves round the centre
## and where it curves away. The road and grass reach 88 px either side, so this must stay well above that.
static func tightest_bend(shape: Array) -> float:
	var n := float(shape[0])
	var amp := float(shape[2])
	var least := INF
	for i in 720:
		var x := n * i * TAU / 720.0 + float(shape[1])
		var r := ROAD_R + amp * sin(x)
		var r1 := amp * n * cos(x)
		var r2 := -amp * n * n * sin(x)
		var k := (r * r + 2.0 * r1 * r1 - r * r2) / pow(r * r + r1 * r1, 1.5)
		if absf(k) > 0.0:
			least = minf(least, 1.0 / absf(k))
	return least


## Whether a road shape fits the table: inside 450 px with its grass (clear of the house buttons), clear of the
## robot, and no bend too tight.
static func road_fits(shape: Array) -> bool:
	return shape[2] <= WIGGLE_MAX and ROAD_R - shape[2] - ROAD_W - GRASS > Robot.BODY_R + 60.0 \
		and tightest_bend(shape) >= BEND_R_MIN


## This run's six roads (see WIGGLE_MAX): new every run, gentle first, then wigglier and further apart each round.
static func make_roads() -> Array:
	for attempt in 600:
		var t1 := [2 + randi() % 2, randf() * TAU, randf_range(26.0, 36.0)]
		var b1 := [t1[0] + randi() % 2, fposmod(t1[1] + randf_range(0.5, 1.2) * (1 if randf() < 0.5 else -1), TAU),
			clampf(t1[2] + randf_range(-4.0, 4.0), 24.0, WIGGLE_MAX)]
		var t2 := [3 + randi() % 2, randf() * TAU, randf_range(30.0, WIGGLE_MAX)]
		var b2 := [3 + randi() % 2, fposmod(t2[1] + randf_range(1.2, 2.6) * (1 if randf() < 0.5 else -1), TAU),
			randf_range(30.0, WIGGLE_MAX)]
		var t3 := [4, randf() * TAU, randf_range(36.0, 39.5)]
		var b3 := [4, fposmod(t3[1] + randf_range(2.6, 3.1) * (1 if randf() < 0.5 else -1), TAU), randf_range(34.0, 39.5)]
		var out := [t1, b1, t2, b2, t3, b3]
		if not out.all(func(s): return road_fits(s)):
			continue
		if wiggliness(t2) < wiggliness(t1) + 20.0 or wiggliness(b2) <= wiggliness(b1):
			continue
		if wiggliness(t3) < wiggliness(t2) + 8.0 or wiggliness(b3) <= wiggliness(b2):
			continue
		if road_gap(t2, b2) < road_gap(t1, b1) + 5.0 or road_gap(t3, b3) < road_gap(t2, b2) + 5.0:
			continue
		return out
	return ROADS


func _set_road(shape: Array) -> void:
	road_from = road
	road = shape
	morph = 0.0


# ---------------------------------------------------------------- stages

func _start_teach() -> void:
	stage = "teach"
	phase_time = 0.0
	memory.clear()
	kid_trail.clear()
	bot_trail.clear()
	_set_road(roads[(round_no - 1) * 2])
	for t in touches.values():
		t["card"] = null
	cart_theta = START
	cart_s = 0.0
	have_mark = false
	mark_rate = 0.0
	cart.state = "belt"
	cart.position = point(START, 0.0)
	cart.target_pos = cart.position
	cart.snap_rotation(heading(START, 0.0, 0.0))
	cart.scale = Vector2.ONE * 0.1
	cart.target_scale = 1.0
	bot_cart.target_scale = 0.0


func _lap_done() -> void:
	stage = "lap_done"
	phase_time = 0.0
	for t in touches.values():
		if t["card"] == cart:
			t["card"] = null
			_release(cart)
	cart.state = "belt"
	robot.set_mood("happy", 1.0)


func _start_robot() -> void:
	stage = "robot"
	phase_time = 0.0
	_set_road(roads[(round_no - 1) * 2 + 1])
	cart.target_scale = 0.0
	bot_theta = START
	bot_s = 0.0
	bot_rate = 0.0
	bot_off = false
	bot_log.clear()
	bot_trail.clear()
	bot_cart.position = point(START, 0.0)
	bot_cart.target_pos = bot_cart.position
	bot_cart.snap_rotation(heading(START, 0.0, 0.0))
	bot_cart.scale = Vector2.ONE * 0.1
	bot_cart.target_scale = 1.0
	robot.set_mood("think", MORPH_SECONDS)


func _robot_done() -> void:
	stage = "after"
	phase_time = 0.0
	var on := 0
	for s in bot_log:
		if absf(s) <= ROAD_W:
			on += 1
	results.append(float(on) / maxf(bot_log.size(), 1.0))
	robot.set_mood("dance", 1.6)


func _finish() -> void:
	stage = "done"
	phase_time = 0.0
	robot.set_mood("dance", 2.0)


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage == "teach":
		out.append(cart)
	return out


func _drop(c: Card, _b: int) -> void:
	c.state = "belt"   # parked where it was let go
	have_mark = false  # the next kid starts a fresh step


## No baskets in this level.
func _update_basket_hints(_delta: float) -> void:
	pass


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) > Robot.BODY_R + 10:
		return false
	robot.set_mood("giggle", 0.6)
	if stage == "done" and phase_time > 2.0:
		_done()
	return true


func _has_progress() -> bool:
	return round_no > 1 or stage != "teach" or memory.size() > 0


func _step(delta: float) -> void:
	morph = minf(1.0, morph + delta / MORPH_SECONDS)
	_update_relay(delta)
	match stage:
		"teach":
			_drive_kid()
			if cart_theta - START >= TAU:
				_lap_done()
		"lap_done":
			if phase_time > 1.2:
				_start_robot()
		"robot":
			_drive_robot(delta)
		"after":
			if phase_time > 2.2:
				if round_no < ROUNDS:
					round_no += 1
					_start_teach()
				else:
					_finish()
		"done":
			if phase_time > DONE_SECONDS:
				_done()
	cart.target_pos = point(cart_theta, cart_s)
	bot_cart.target_pos = point(bot_theta, bot_s)
	bot_cart.target_rot = heading(bot_theta, bot_s, bot_rate)
	# A cart shrunk away still sends its shapes to the screen every frame: hide it until it grows again.
	for c: Card in [cart, bot_cart]:
		c.visible = c.target_scale > 0.0 or c.scale.x > 0.01


## Where the finger holding the cart is, or null.
func _cart_finger() -> Variant:
	for t in touches.values():
		if t["card"] == cart:
			return t["pos"]
	return null


## The cart follows the finger along the road (never jumping), and the robot remembers each step.
func _drive_kid() -> void:
	var p = _cart_finger()
	if p == null:
		return
	var d := clampf(wrapf((p - CENTRE).angle() - cart_theta, -PI, PI), -MAX_TURN, MAX_TURN)
	cart_theta += d
	cart_s = clampf((p as Vector2).distance_to(CENTRE) - road_r(cart_theta), -ROAD_W - GRASS, ROAD_W + GRASS)
	if absf(cart_s) > ROAD_W:
		cart.bumpy = 0.2
	cart.target_rot = heading(cart_theta, cart_s, mark_rate)
	robot.look_at_pos = cart.position
	_remember()


func _remember() -> void:
	if not have_mark or cart_theta < mark_theta - STEP:
		# A new kid took over, or the cart went backwards: start the next step from here.
		have_mark = true
		mark_theta = cart_theta
		mark_s = cart_s
		mark_t = time
		return
	var dtheta := cart_theta - mark_theta
	if dtheta < STEP:
		return
	var rate := (cart_s - mark_s) / dtheta
	var dt := time - mark_t
	if dt <= PAUSE:
		memory.add(features(mark_theta, mark_s, mark_rate), [rate, dtheta / maxf(dt, 0.001)])
		kid_trail.append(Vector2(cart_theta, cart_s))
	mark_theta = cart_theta
	mark_s = cart_s
	mark_t = time
	mark_rate = rate


## The robot's cart: at each moment, do what the kid did in the most similar moment.
func _drive_robot(delta: float) -> void:
	robot.look_at_pos = bot_cart.position
	if phase_time < MORPH_SECONDS + 0.3:
		return   # the road is still changing shape
	var a := memory.act(features(bot_theta, bot_s, bot_rate))
	if a.is_empty():
		a = [0.0, 1.0]
	bot_rate = lerpf(bot_rate, a[0], 1.0 - exp(-20.0 * delta))
	var dtheta := clampf(a[1], SPEED_MIN, SPEED_MAX) * delta
	bot_theta += dtheta
	bot_s += bot_rate * dtheta
	if absf(bot_s) > ROAD_W + GRASS:
		bot_s = clampf(bot_s, -ROAD_W - GRASS, ROAD_W + GRASS)
		bot_rate = 0.0
	while bot_theta - START >= (bot_log.size() + 1) * STEP and bot_log.size() < roundi(TAU / STEP):
		bot_log.append(bot_s)
		bot_trail.append(Vector2(bot_theta, bot_s))
	var off := absf(bot_s) > ROAD_W
	if off:
		bot_cart.bumpy = 0.2
		if not bot_off:
			robot.set_mood("oops", 0.7)
	bot_off = off
	if bot_theta - START >= TAU:
		_robot_done()


# ---------------------------------------------------------------- drawing

## Speed (BeltLevel.scenery): the road is still once it has changed shape, so it goes into the scenery then; while
## it changes shape (morph < 1) it is drawn live on its own layer, and for a frame after, while the scenery is drawn
## again with it. The layer is drawn again every other frame while the road moves (it moves slowly; half the work),
## and every frame once it has stopped.
var _live_road := 2
var _road_layer: Node2D
var _road_shown := false


func _process(delta: float) -> void:
	super(delta)
	if morph < 1.0:
		_live_road = 2
	if _live_road > 0:
		if morph >= 1.0:
			_live_road -= 1
		if morph >= 1.0 or Engine.get_process_frames() % 2 == 0 or not _road_shown:
			_road_shown = true
			_road_layer.queue_redraw()
	elif _road_shown:   # once more, to clear it
		_road_shown = false
		_road_layer.queue_redraw()


func _draw_road_layer() -> void:
	if not _road_shown:
		return
	cv = _road_layer
	_draw_road()
	cv = self


## The scenery also follows the road's shape (whether it is still), and the hand-over marks (set at restart).
func _scenery_key() -> Array:
	return super() + [players, borders.duplicate(), road, morph >= 1.0]


## The still scenery, drawn once per look (BeltLevel.scenery): the table, the rim, the market square (cobbles and
## baskets) and, once it stops changing shape, the road with its start line and hand-over marks.
func _paint_scenery() -> void:
	cv.draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	for i in 48:   # the wooden rim, as in the other levels
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	_draw_square()
	if morph >= 1.0:
		_draw_road()


## What moves, every frame, over the scenery (and the moving road's layer, which it never overlaps): the relay glow
## (with the cobbles and baskets it lies under drawn again over it), the start arrows, the trail, the lap ring round
## the robot, the ripples.
func _draw() -> void:
	_draw_relay_glow()
	_draw_start_arrows()
	var trail := kid_trail if stage in ["teach", "lap_done"] else bot_trail
	var col := CartScript.body_colour(stage not in ["teach", "lap_done"])
	_draw_trail(trail, Color(col, 0.5))
	# Round the robot: how much of the lap it has watched (blue) or driven (peach).
	var done := (cart_theta - START) / TAU if stage in ["teach", "lap_done"] else (bot_theta - START) / TAU
	stamp("drive lap ring %s" % col.to_html(), Vector2.ONE * 118.0, _paint_lap_ring.bind(col), CENTRE)   # one picture (Stamp)
	if done > 0.0:
		cv.draw_arc(CENTRE, 112.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(done, 0.0, 1.0), 64, col, 10.0)
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


func _paint_lap_ring(col: Color) -> void:
	cv.draw_arc(Vector2.ZERO, 112.0, 0, TAU, 64, Color(col, 0.15), 10.0)


## The trail's dots (up to ~125 a lap) as one draw call: little round fans in one triangle list, made once per dot
## (the road is still while a trail grows) and kept until the trail, the road or the colour changes.
var _dots := PackedVector2Array()
var _dot_idx := PackedInt32Array()
var _dot_cols := PackedColorArray()
var _dots_n := 0
var _dots_for: Array = []
const DOT_SIDES := 16


func _draw_trail(trail: Array[Vector2], col: Color) -> void:
	var key := [trail == kid_trail, road, road_from, morph, col]
	if key != _dots_for or trail.size() < _dots_n:
		_dots_for = key
		_dots_n = 0
		_dots.clear()
		_dot_idx.clear()
		_dot_cols.clear()
	while _dots_n < trail.size():
		var v: Vector2 = trail[_dots_n]
		var c := point(v.x, v.y)
		var first := _dots.size()
		_dots.append(c)
		for k in DOT_SIDES:
			_dots.append(c + Vector2.from_angle(k * TAU / DOT_SIDES) * 5.0)
			_dot_idx.append_array([first, first + 1 + k, first + 1 + (k + 1) % DOT_SIDES])
		for k in DOT_SIDES + 1:
			_dot_cols.append(col)
		_dots_n += 1
	if _dots_n > 0:
		RenderingServer.canvas_item_add_triangle_array(cv.get_canvas_item(), _dot_idx, _dots, _dot_cols)


## The road: grass verges with tufts, the road with its edges and dashed middle line, the chequered start line and
## the hand-over marks.
func _draw_road() -> void:
	var g := _road_points()
	var mid: PackedVector2Array = g["mid"]
	var wide := mid   # while it moves, the wide bands take every other point (half the work; no visible change)
	if morph < 1.0:
		wide = PackedVector2Array()
		for i in range(0, mid.size(), 2):
			wide.append(mid[i])
	cv.draw_polyline(wide, GRASS_COL, (ROAD_W + GRASS) * 2.0)
	cv.draw_multiline(g["tufts"], TUFT_COL, 2.5)   # little tufts on both verges, in one draw call
	cv.draw_polyline(wide, EDGE_COL, ROAD_W * 2.0 + 8.0)
	cv.draw_polyline(wide, ROAD_COL, ROAD_W * 2.0)
	cv.draw_multiline(mid.slice(0, 180), Color(LINE_COL, 0.8), 4.0)   # the dashed middle line (point pairs)
	var start: Array = g["start"]   # a chequered start line across the road (_draw_start_arrows: which way to drive)
	for k in start.size():
		cv.draw_colored_polygon(start[k], Color("6b5a50") if (int(k >= 6) + k % 6) % 2 == 0 else LINE_COL)
	# Where two kids' slices meet: a dashed chalk line across the road, and a little pennant on the inner verge.
	for h: Array in g["hand"]:
		var dash: PackedVector2Array = h[0]
		for j in 4:
			cv.draw_line(dash[j * 2], dash[j * 2 + 1], Color(LINE_COL, 0.95), 6.0)
		cv.draw_line(h[1][0], h[1][1], Color("8a6a4f"), 3.0)
		cv.draw_colored_polygon(h[2], HANDOVER_COL)


## Speed: the road's points for one shape, worked out once per shape (its middle line, the tufts, the start line's
## squares and the hand-over marks). While the road changes shape every point moves straight out or in from the
## centre by the same amount as the road's middle there, so the points part way are a plain mix of the two shapes'
## points: no road maths every frame.
var _road_cache := {}


func _road_points() -> Dictionary:
	var to := _shape_points(road)
	if morph >= 1.0:
		return to
	var from := _shape_points(road_from)
	var k := smoothstep(0.0, 1.0, morph)
	var start := []
	for i in from["start"].size():
		start.append(_mix(from["start"][i], to["start"][i], k))
	var hand := []
	for i in from["hand"].size():
		var h := []
		for j in 3:
			h.append(_mix(from["hand"][i][j], to["hand"][i][j], k))
		hand.append(h)
	return {"mid": _mix(from["mid"], to["mid"], k), "tufts": _mix(from["tufts"], to["tufts"], k), "start": start,
		"hand": hand}


static func _mix(a: PackedVector2Array, b: PackedVector2Array, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(a.size())
	for i in a.size():
		out[i] = a[i].lerp(b[i], k)
	return out


func _shape_points(shape: Array) -> Dictionary:
	var key := [shape.duplicate(), borders.duplicate()]
	if _road_cache.has(key):
		return _road_cache[key]
	if _road_cache.size() >= 8:
		_road_cache.clear()
	var at := func(theta: float, s: float) -> Vector2:
		return CENTRE + Vector2.from_angle(theta) * (_shape_r(shape, theta) + s)
	var mid := PackedVector2Array()
	for i in 181:
		mid.append(at.call(i * TAU / 180.0, 0.0))
	var tufts := PackedVector2Array()
	for i in 64:
		var t := i * TAU / 64.0
		var p: Vector2 = at.call(t, (ROAD_W + GRASS * 0.55) * (1.0 if i % 2 == 0 else -1.0))
		var up := (CENTRE - p).normalized()   # upright for the kids at the nearest edge
		for k in [-1.0, 0.0, 1.0]:
			tufts.append(p)
			tufts.append(p + (up * (11.0 - absf(k) * 3.0)).rotated(k * 0.45))
	var start := []   # two rows of six squares, dark and light in turn
	var dt := 0.035
	for row in 2:
		for j in 6:
			var s0 := -ROAD_W + j * ROAD_W * 2.0 / 6.0
			var s1 := s0 + ROAD_W * 2.0 / 6.0
			var t0 := START - dt + row * dt
			var t1 := t0 + dt
			start.append(PackedVector2Array([at.call(t0, s0), at.call(t1, s0), at.call(t1, s1), at.call(t0, s1)]))
	var hand := []
	for b in borders:
		var dash := PackedVector2Array()
		for j in 4:
			var s0 := -ROAD_W + 6.0 + j * (ROAD_W * 2.0 - 12.0) / 4.0
			dash.append(at.call(b, s0 + 3.0))
			dash.append(at.call(b, s0 + (ROAD_W * 2.0 - 12.0) / 4.0 - 3.0))
		var foot: Vector2 = at.call(b, -ROAD_W - 12.0)
		var up := (CENTRE - foot).normalized()   # towards the centre: upright for the kids at that edge (as the tufts)
		var side := up.rotated(PI / 2.0)
		var top := foot + up * 26.0
		hand.append([dash, PackedVector2Array([foot, top]),
			PackedVector2Array([top, top + side * 16.0 - up * 5.0, top - up * 10.0])])
	_road_cache[key] = {"mid": mid, "tufts": tufts, "start": start, "hand": hand}
	return _road_cache[key]


## The market square round the road: faint cobbles outside it (the road never comes past 450 px) and in the middle,
## and little baskets of fruit along the edge, each upright for the kids at the nearest edge. All still.
func _draw_square() -> void:
	for i in 110:   # scattered (the same places every time): rows of cobbles looked like dotted lines going round
		_draw_cobble(i)
	for i in 10:
		if absf(wrapf(_basket_angle(i) - START, -PI, PI)) >= 0.4:   # leave the start line clear
			_draw_fruit_basket(i, true)


## Cobble i of the square (0 to 79 outside the road, 80 to 109 in the middle), drawn `o` away (see _draw_relay_glow);
## its angle round the table.
func _draw_cobble(i: int, o := Vector2.ZERO) -> void:
	var h1 := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
	var h2 := fposmod(sin(i * 78.233) * 12543.123, 1.0)
	var r := lerpf(462.0, 506.0, h2) if i < 80 else lerpf(130.0, 178.0, h2)
	Items._ellipse(cv, CENTRE + Vector2.from_angle(_cobble_angle(i)) * r - o, 10.0 + 4.0 * h1, 7.0 + 2.0 * h2, COBBLE_COL,
		h1 * TAU)


func _cobble_angle(i: int) -> float:
	var h1 := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
	return (i + h1 * 0.8) * TAU / (80.0 if i < 80 else 30.0)


func _basket_angle(i: int) -> float:
	return (i + 0.5) * TAU / 10.0


## Basket i of fruit by the edge (with its soft shadow, or without when drawn again over the relay glow), drawn `o`
## away. Its points are placed by hand (xf), not with draw_set_transform, so it can go in a stamp.
func _draw_fruit_basket(i: int, shadow: bool, o := Vector2.ZERO) -> void:
	var fruit := [Color("df5454"), Color("f2a649"), Color("9ccb69"), Color("f7d46b"), Color("8f6bb0")]
	var p := CENTRE + Vector2.from_angle(_basket_angle(i)) * 478.0
	var xf := Transform2D(facing(p), Vector2.ONE * 1.5, 0.0, p - o)
	if shadow:
		Items._ellipse(cv, xf * Vector2(0, 14), 26 * 1.5, 6 * 1.5, Color(0.35, 0.3, 0.2, 0.12), facing(p))
	for k in 3:   # three fruits peeking out of the basket
		cv.draw_circle(xf * Vector2(-11 + k * 11, -4 - 3 * (k % 2)), 8.0 * 1.5, fruit[(i + k) % fruit.size()])
	cv.draw_colored_polygon(xf * PackedVector2Array([Vector2(-22, -2), Vector2(22, -2), Vector2(17, 14), Vector2(-17, 14)]),
		Color("d9a066"))
	cv.draw_line(xf * Vector2(-22, -2), xf * Vector2(22, -2), Color("c98f58"), 4.0 * 1.5)
	cv.draw_line(xf * Vector2(-19, 6), xf * Vector2(19, 6), Color("c98f58"), 2.0 * 1.5)


## The two arrows after the start line, until the cart has set off.
func _draw_start_arrows() -> void:
	if stage == "teach" and cart_theta - START < 0.4:
		for k in 2:
			var t := START + 0.2 + k * 0.12
			var tip := point(t + 0.05, 0.0)
			cv.draw_polyline(PackedVector2Array([point(t, -18.0), tip, point(t, 18.0)]), Color(LINE_COL, 0.9), 7.0)


## 2+ players: a soft warm band along the table's edge in the slice the cart is in (under the cobbles and baskets).
## One picture a frame per glowing slice (Stamp), faded with the glow: the band and the cobbles and baskets over it.
func _draw_relay_glow() -> void:
	for i in relay_glow.size():
		if relay_glow[i] <= 0.01:
			continue
		var box := _glow_box(i)
		stamp("drive glow %d %d" % [players, i], box.size / 2.0, _paint_glow.bind(i, box.get_center()), box.get_center(), 0.0,
			Color(1, 1, 1, relay_glow[i]))


## The part of the table slice i's glow (and the cobbles and baskets over it) covers (worked out once per seat).
var _glow_boxes := {}


func _glow_box(i: int) -> Rect2:
	var key := Vector2i(players, i)
	if not _glow_boxes.has(key):
		_glow_boxes[key] = _find_glow_box(i)
	return _glow_boxes[key]


func _find_glow_box(i: int) -> Rect2:
	var sl := Players.slice(i)
	var box := Rect2(CENTRE + Vector2.from_angle(sl.x) * 440.0, Vector2.ZERO)
	for k in 41:
		var a := lerpf(sl.x - 0.15, sl.y + 0.15, k / 40.0)
		for r in [430.0, 535.0]:
			box = box.expand(CENTRE + Vector2.from_angle(a) * r)
	return box


## Slice i's glow, drawn `o` away: the band, then the cobbles and baskets it touches drawn again over it (they are in
## the scenery, under it). Their shadows stay under it: nearly the same, and not darker twice.
func _paint_glow(i: int, o: Vector2) -> void:
	var sl := Players.slice(i)
	cv.draw_arc(CENTRE - o, RELAY_GLOW_R, sl.x + 0.06, sl.y - 0.06, 48, Color(RELAY_GLOW_COL, 0.3), 36.0)
	var mid := (sl.x + sl.y) / 2.0
	var reach := (sl.y - sl.x) / 2.0 - 0.06 + 0.1   # the glow's half-width, plus a cobble or basket's own
	for c in 80:
		if absf(angle_difference(mid, _cobble_angle(c))) < reach:
			_draw_cobble(c, o)
	for b in 10:
		if absf(wrapf(_basket_angle(b) - START, -PI, PI)) >= 0.4 and absf(angle_difference(mid, _basket_angle(b))) < reach:
			_draw_fruit_basket(b, false, o)


# ---------------------------------------------------------------- the demo ("How to play")

const DEMO_REACH := 1.0   # the demo drives the cart this far along the road (radians), then lets the kids go on

## The demo (BeltLevel.DEMO_TOUCH): once, as the level opens, the hand drives the cart a little way along the road
## for real (the robot remembers it like any kid's driving), then lets go for the kids to go on.
func _hand_ready() -> bool:
	return stage == "teach" and morph >= 1.0 and cart_theta - START < 0.05 and _cart_finger() == null


func _demo_level() -> Variant:
	return 0


func _demo_move() -> Dictionary:
	var path := []
	for i in 13:
		path.append(point(START + i * DEMO_REACH / 12.0, 0.0))
	return {"path": path, "card": cart}
