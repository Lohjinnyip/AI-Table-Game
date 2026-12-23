extends BeltLevel
## World 2, level 4: "Copy me" (training data: the robot learns to do what it was shown).
##
## Teach:  a wiggly road goes round the table, with a little fruit cart on the start line. Kids drive the cart with
##         a finger, passing it round the table, for one lap. The robot watches: every few steps it remembers where
##         the cart was on the road, how it was moving, how the road bent, and what the kid did next.
## Robot:  the road changes shape, and the robot's own cart drives one lap of the new road by itself. At each moment
##         it does what the kid did in the most similar moment (CopyLearner). Careful driving makes a careful robot;
##         zigzags make it zigzag; driving on the grass makes it drive on the grass. Mistakes are copied too.
## Round 2: the robot forgets, and kids teach it again on a new road (maybe a silly way this time), then it drives
##         again. Voice line for later: "The robot copies what you show it."
##
## No belt and no baskets: this level draws its own table.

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
const DONE_SECONDS := 10.0
## Road shapes [wiggles, turn, how far it wiggles]: teach 1, robot 1, teach 2, robot 2.
const ROADS := [[3, 0.0, 42.0], [4, 1.1, 36.0], [2, 2.0, 42.0], [4, 2.6, 38.0]]

# Market-square look (world 2's fruit-stall theme; this level's own look, different from levels 1–3): a warm sandy
# road with soft grass verges, cobbles and baskets of fruit round it. All still except the carts.
const GRASS_COL := Color("d3e6bd")
const ROAD_COL := Color("e6d3b3")
const EDGE_COL := Color("cfb48f")
const LINE_COL := Color("fbf3e6")
const COBBLE_COL := Color("e8dccb")
const TUFT_COL := Color("b5cf9c")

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


func _ready() -> void:
	super()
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
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	_start_teach()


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
	_set_road(ROADS[(round_no - 1) * 2])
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
	_set_road(ROADS[(round_no - 1) * 2 + 1])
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
				if round_no == 1:
					round_no = 2
					_start_teach()
				else:
					_finish()
		"done":
			if phase_time > DONE_SECONDS:
				_done()
	cart.target_pos = point(cart_theta, cart_s)
	bot_cart.target_pos = point(bot_theta, bot_s)
	bot_cart.target_rot = heading(bot_theta, bot_s, bot_rate)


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

func _draw() -> void:
	draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	for i in 48:   # the wooden rim, as in the other levels
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	_draw_square()
	var mid := PackedVector2Array()
	for i in 181:
		mid.append(point(i * TAU / 180.0, 0.0))
	draw_polyline(mid, GRASS_COL, (ROAD_W + GRASS) * 2.0)
	for i in 64:   # little tufts on both verges
		var t := i * TAU / 64.0
		var p := point(t, (ROAD_W + GRASS * 0.55) * (1.0 if i % 2 == 0 else -1.0))
		var up := (CENTRE - p).normalized()   # upright for the kids at the nearest edge
		for k in [-1.0, 0.0, 1.0]:
			draw_line(p, p + (up * (11.0 - absf(k) * 3.0)).rotated(k * 0.45), TUFT_COL, 2.5)
	draw_polyline(mid, EDGE_COL, ROAD_W * 2.0 + 8.0)
	draw_polyline(mid, ROAD_COL, ROAD_W * 2.0)
	for i in 90:   # the dashed middle line
		draw_line(mid[i * 2], mid[i * 2 + 1], Color(LINE_COL, 0.8), 4.0)
	_draw_start_line()
	var trail := kid_trail if stage in ["teach", "lap_done"] else bot_trail
	var col := CartScript.body_colour(stage not in ["teach", "lap_done"])
	for v in trail:
		draw_circle(point(v.x, v.y), 5.0, Color(col, 0.5))
	# Round the robot: how much of the lap it has watched (blue) or driven (peach).
	var done := (cart_theta - START) / TAU if stage in ["teach", "lap_done"] else (bot_theta - START) / TAU
	draw_arc(CENTRE, 112.0, 0, TAU, 64, Color(col, 0.15), 10.0)
	if done > 0.0:
		draw_arc(CENTRE, 112.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(done, 0.0, 1.0), 64, col, 10.0)
	for r in ripples:
		var k: float = r[1] / 0.6
		draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## The market square round the road: faint cobbles outside it (the road never comes past 450 px) and in the middle,
## and little baskets of fruit along the edge, each upright for the kids at the nearest edge. All still.
func _draw_square() -> void:
	for i in 110:   # scattered (the same places every time): rows of cobbles looked like dotted lines going round
		var h1 := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
		var h2 := fposmod(sin(i * 78.233) * 12543.123, 1.0)
		var r := lerpf(462.0, 506.0, h2) if i < 80 else lerpf(130.0, 178.0, h2)
		var a := (i + h1 * 0.8) * TAU / (80.0 if i < 80 else 30.0)
		Items._ellipse(self, CENTRE + Vector2.from_angle(a) * r, 10.0 + 4.0 * h1, 7.0 + 2.0 * h2, COBBLE_COL, h1 * TAU)
	var fruit := [Color("df5454"), Color("f2a649"), Color("9ccb69"), Color("f7d46b"), Color("8f6bb0")]
	for i in 10:
		var a := (i + 0.5) * TAU / 10.0
		if absf(wrapf(a - START, -PI, PI)) < 0.4:
			continue   # leave the start line clear
		var p := CENTRE + Vector2.from_angle(a) * 478.0
		draw_set_transform(p, facing(p), Vector2.ONE * 1.5)
		Items._ellipse(self, Vector2(0, 14), 26, 6, Color(0.35, 0.3, 0.2, 0.12))   # shadow
		for k in 3:   # three fruits peeking out of the basket
			draw_circle(Vector2(-11 + k * 11, -4 - 3 * (k % 2)), 8.0, fruit[(i + k) % fruit.size()])
		draw_colored_polygon(PackedVector2Array([Vector2(-22, -2), Vector2(22, -2), Vector2(17, 14), Vector2(-17, 14)]),
			Color("d9a066"))
		draw_line(Vector2(-22, -2), Vector2(22, -2), Color("c98f58"), 4.0)
		draw_line(Vector2(-19, 6), Vector2(19, 6), Color("c98f58"), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A chequered start line across the road, and two arrows after it showing which way to drive.
func _draw_start_line() -> void:
	var dt := 0.035
	for row in 2:
		for j in 6:
			var s0 := -ROAD_W + j * ROAD_W * 2.0 / 6.0
			var s1 := s0 + ROAD_W * 2.0 / 6.0
			var t0 := START - dt + row * dt
			var t1 := t0 + dt
			var col := Color("6b5a50") if (row + j) % 2 == 0 else LINE_COL
			draw_colored_polygon(PackedVector2Array([point(t0, s0), point(t1, s0), point(t1, s1), point(t0, s1)]), col)
	if stage == "teach" and cart_theta - START < 0.4:
		for k in 2:
			var t := START + 0.2 + k * 0.12
			var tip := point(t + 0.05, 0.0)
			draw_polyline(PackedVector2Array([point(t, -18.0), tip, point(t, 18.0)]), Color(LINE_COL, 0.9), 7.0)
