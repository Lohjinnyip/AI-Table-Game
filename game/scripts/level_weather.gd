extends BeltLevel
## World 2, level 5: "Magic moves" (training data: the robot knows the moves you showed it, and only those).
##
## Teach: weather pictures sit round the robot (rain, sun, a rainbow, snow). One at a time glows, with faint
##        suggested moves in its empty slots (a swirl, a zigzag, an arch, a circle). Kids draw any move they like
##        anywhere on the table, twice for each weather. Each drawing shrinks into the robot's memory next to its
##        weather. Tapping another weather teaches that one instead.
## Play:  kids draw a move, and the robot makes the weather of the remembered move it looks most like: rain (soft
##        ripples all over the table), sun (a warm glow) or a rainbow (a ring of colour round the table). Nothing
##        flashes. A line shows which remembered move it matched.
##        A move unlike any it remembers gets a "?": tap a weather to teach it, and from then on that move works.
## Rounds: easy, medium, hard (README rule: a new kind of game starts easy). Round 1 has two weathers; round 2 adds a
##        third and round 3 the fourth, so there are more moves to tell apart each round. The robot keeps what it
##        learned, so a new round only asks for the new weather's moves, then play again. A round is done after
##        SPELLS_TO_FINISH weathers with each kind made at least once (or MAX_SPELLS in all); after round 3 the
##        level is done. A table left alone (restart) starts at round 1 again.
## Hard (world 2's stage 6, `hard = true`, set by world.gd before the level is added; the user, 24 Dec 2026: after the
##        last stage the game gets harder, then keeps going): one round with all four weathers from the start, three
##        moves each to teach (EACH_HARD), and more weathers to make (SPELLS_HARD, MAX_HARD). world.gd plays it again
##        and again until the house button or 10 minutes with no touches.
##
## 1 to 4 players (docs/PLAYERS-PLAN.md; Players, read at restart): one player plays as above. With 2 to 4, any finger
## still draws anywhere, and moves count from every side (MoveLearner turns them to a standard angle). While kids
## teach, each kid also gets a faint hint in front of them, upright for them: a pale round mat with the weather being
## taught and its suggested move. The weather pictures and the memory stay shared round the robot.

const MoveLearner := preload("res://scripts/move_learner.gd")

const WEATHERS: Array[String] = ["rain", "sun", "rainbow", "snow"]   # fixed = true: the order they join the rounds in
## The four picture places, on the diagonals (the bottom stays free for the "?" bubble). fixed = true: these.
const ICON_ANGLES := {"rain": -3.0 * PI / 4.0, "sun": -PI / 4.0, "rainbow": 3.0 * PI / 4.0, "snow": PI / 4.0}
## The suggested moves the empty slots show (see hint_move). fixed = true: a swirl for rain, a zigzag for sun, an
## arch for the rainbow, a circle for snow.
const MOVES: Array[String] = ["swirl", "zigzag", "arch", "circle"]
const FIXED_MOVES := {"rain": "swirl", "sun": "zigzag", "rainbow": "arch", "snow": "circle"}
const ROUND_SIZES := [2, 3, 4]       # weathers in play in each round (easy, medium, hard)
const ICON_R := 175.0        # the weather pictures, this far from the centre
const ICON_SIZE := 46.0
const MEM_R := 258.0         # the remembered moves, this far from the centre
const MEM_SIZE := 22.0
const EACH := 2              # moves to teach for each weather
const MAX_EACH := 6
const SPELLS_TO_FINISH := [4, 5, 6]   # per round
const MAX_SPELLS := [7, 8, 10]
const EACH_HARD := 3         # hard (stage 6): moves to teach for each weather
const SPELLS_HARD := 8
const MAX_HARD := 12
const ROUND_PAUSE := 2.0     # the robot dances this long between rounds (was 4: the user asked for half the wait)
const EFFECT_SECONDS := {"rain": 3.5, "sun": 3.5, "rainbow": 4.0, "snow": 4.0}
const PENDING_SECONDS := 10.0
const MATCH_SECONDS := 1.4
const DONE_SECONDS := 5.0    # (was 10: half the wait after a win)
const RAINBOW := [Color("e27d8c"), Color("f2a649"), Color("f7d46b"), Color("9ccb69"), Color("5d9fd6"), Color("a58bd6")]
const INK := Color("6b5a50")
const SEAT_HINT_R := 400.0   # 2+ players: each kid's hint mat, this far from the centre on their seat's line
const SEAT_HINT_SIZE := 46.0

## Voice line for later (same keys in every language).
const TEXT := {
	"en": {"knows": "The robot knows the moves you showed it."},
	"ms": {"knows": "Robot tahu gerakan yang kamu tunjukkan."},
	"zh": {"knows": "机器人认得你教给它的动作。"},
}

## true: play as hand-picked (ICON_ANGLES, FIXED_MOVES, the weathers join in WEATHERS order; the checks use this).
## false: every run deals the four weathers to the four picture places, gives each a different suggested move, and
## a new order to join the rounds in, so each run looks and starts differently. The kids' own moves are what the
## robot learns anyway.
var fixed := false
var angles: Dictionary = ICON_ANGLES   # weather -> angle of its picture round the robot, this run
var moves: Dictionary = FIXED_MOVES    # weather -> its suggested move, this run
var order: Array[String] = WEATHERS    # the order the weathers join the rounds in, this run
var round_i := 0             # 0 easy, 1 medium, 2 hard
var hard := false            # world 2's stage 6: the harder version (see the header)
var weathers: Array[String] = []   # the weathers in play this round (the first ROUND_SIZES[round_i] of order)
var robot: Robot
var memory := MoveLearner.new()
var stage := "teach"         # teach, play, done
var teaching := "rain"       # the weather being taught
var strokes := {}            # touch index -> {points: PackedVector2Array, weather}
var fading: Array = []       # finished moves shrinking away: {points, to (Vector2 or null), at}
var effects: Array = []      # weather happening now: {weather, at}
var spells := 0
var made := {}               # weather -> how many times it was made
## 2 to 4 players (team play, the user, 24 Dec 2026): each kid's part of a round is making at least one weather with
## a move drawn on their side (the slice it was drawn in). A round only ends once every kid's light is lit.
var part_in: Array[bool] = []
var match_i := -1            # the remembered move the last move matched, shown for a moment
var match_from := Vector2.ZERO
var match_at := -99.0
var pending: Dictionary = {} # a move the robot didn't know: {points, at}
var done_at := -1.0          # when the level becomes done (after the last weather plays)
var players := 1             # how many kids (Players.count, read at restart)


func _ready() -> void:
	super()
	_make_layers()
	robot = Robot.new()
	robot.position = CENTRE
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	restart()


func restart() -> void:
	round_id += 1
	players = Players.count
	stage = "teach"
	phase_time = 0.0
	memory.clear()
	_deal()
	round_i = ROUND_SIZES.size() - 1 if hard else 0   # hard: straight to all four weathers
	weathers.assign(order.slice(0, ROUND_SIZES[round_i]))
	teaching = weathers[0]
	strokes.clear()
	fading.clear()
	effects.clear()
	_start_round_count()
	match_i = -1
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	talk_pictures(_talk_key(), _talk_names())
	talk_goal(_talk_key())


## The lines name the first weather kids teach ("What's the move for snow?"); hard has all four from the start.
func _talk_names() -> Dictionary:
	return {} if hard else {"weather": "w_" + order[0]}


func _start_round_count() -> void:
	spells = 0
	made = {}
	for w in WEATHERS:
		made[w] = 0
	part_in.clear()
	if players >= 2:
		for i in players:
			part_in.append(false)
	pending = {}
	done_at = -1.0


## The next round: one more weather joins, and the robot asks for its moves (it keeps everything else it learned).
func _next_round() -> void:
	round_i += 1
	weathers.assign(order.slice(0, ROUND_SIZES[round_i]))
	teaching = weathers[weathers.size() - 1]
	stage = "teach"
	phase_time = 0.0
	_start_round_count()
	robot.celebrate = false
	robot.set_mood("happy", 1.0)


## This run's set-up (see fixed).
func _deal() -> void:
	if fixed:
		angles = ICON_ANGLES
		moves = FIXED_MOVES
		order = WEATHERS
		return
	var places: Array = ICON_ANGLES.values()   # (four places, four weathers)
	places.shuffle()
	var kinds: Array = MOVES.duplicate()
	kinds.shuffle()
	angles = {}
	moves = {}
	for i in WEATHERS.size():
		angles[WEATHERS[i]] = places[i]
		moves[WEATHERS[i]] = kinds[i]
	var o: Array[String] = WEATHERS.duplicate()
	o.shuffle()
	order = o


# ---------------------------------------------------------------- places

func icon_pos(w: String) -> Vector2:
	return CENTRE + Vector2.from_angle(angles[w]) * ICON_R


func icon_at(p: Vector2) -> String:
	for w in weathers:
		if p.distance_to(icon_pos(w)) <= ICON_SIZE + 14.0:
			return w
	return ""


## Where slot `rank` of `total` next to weather w's picture is.
func slot_pos(w: String, rank: int, total: int) -> Vector2:
	var gap := 0.2 if total <= 4 else 0.8 / (total - 1)
	return CENTRE + Vector2.from_angle(angles[w] + (rank - (total - 1) / 2.0) * gap) * MEM_R


## Where remembered move i is drawn.
func example_pos(i: int) -> Vector2:
	var w: String = memory.examples[i]["weather"]
	var rank := 0
	for j in i:
		if memory.examples[j]["weather"] == w:
			rank += 1
	return slot_pos(w, rank, maxi(memory.count(w), each()))


## Moves to teach for each weather.
func each() -> int:
	return EACH_HARD if hard else EACH


## Where kid i's hint mat is (2+ players): in front of them, on their seat's line.
func seat_hint_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(Players.seats[i]) * SEAT_HINT_R


func pending_pos() -> Vector2:
	return CENTRE + Vector2(0, ICON_R)


# ---------------------------------------------------------------- hooks

## No cards to pick up: every finger draws.
func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	return out


func _update_basket_hints(_delta: float) -> void:
	pass


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _tap(p: Vector2) -> bool:
	var w := icon_at(p)
	if w != "":
		if not pending.is_empty():
			_teach_pending(w)
		elif stage == "teach" and memory.count(w) < MAX_EACH:
			teaching = w
			Sfx.play("pop")
		else:
			Sfx.play("poke", 1.2)
		return true
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		if stage == "done" and phase_time > 2.0:
			_end_round()
		return true
	return false


func _has_progress() -> bool:
	return stage != "teach" or memory.examples.size() > 0 or round_i > 0


## This level's key for the robot's lines (TalkLines): world 2's level 5, or its hard stage 6.
func _talk_key() -> String:
	return "training.top" if hard else "training.5"


## The robot's thought bubble when the level is won: each weather, with a move the kids taught for it under it.
func _talk_thought() -> Callable:
	var shown := []   # [weather, move points (centred, about -2..2)]
	for w in weathers:
		for e in memory.examples:
			if e["weather"] == w:
				shown.append([w, e["fwd"]["pos"]])
				break
	# Two weathers side by side; three or four in a 2 x 2 grid, each weather with its move just right of it.
	return func(ci: CanvasItem, at: Vector2, r: float):
		var n := shown.size()
		var was := cv
		cv = ci
		for i in n:
			var icon: Vector2
			var move: Vector2
			var size := r * 0.62
			var k := r * 0.16
			if n <= 2:
				var x := at.x + (i - (n - 1) / 2.0) * r * 0.95
				icon = Vector2(x, at.y - r * 0.3)
				move = Vector2(x, at.y + r * 0.48)
			else:
				var cell := at + Vector2((i % 2 - 0.5) * r * 0.98, (i / 2 - 0.5) * r * 0.9)
				icon = cell + Vector2(-r * 0.2, 0)
				move = cell + Vector2(r * 0.24, 0)
				size = r * 0.34
				k = r * 0.13
			draw_weather(shown[i][0], icon, size)
			var pts := PackedVector2Array()
			for p: Vector2 in shown[i][1]:
				pts.append(move + p * k)
			if pts.size() > 1:
				ci.draw_polyline(pts, Color("6b4f3a"), 3.0, true)
		cv = was


## A round's dance is over (or the robot was tapped): the next round, or after the hard one the level is done.
func _end_round() -> void:
	if round_i < ROUND_SIZES.size() - 1:
		_next_round()
	else:
		_done()


func _step(_delta: float) -> void:
	_track_strokes()
	fading = fading.filter(func(f): return time - f["at"] < 0.5)
	effects = effects.filter(func(e): return time - e["at"] < EFFECT_SECONDS[e["weather"]])
	if not pending.is_empty() and time - pending["at"] > PENDING_SECONDS:
		pending = {}
	if done_at >= 0.0 and time >= done_at and stage != "done":
		stage = "done"
		phase_time = 0.0
		robot.celebrate = true
		robot.set_mood("dance", 2.0)
		if round_i >= ROUND_SIZES.size() - 1:   # the level's last round: the robot's lesson
			talk_lesson(_talk_key(), _talk_thought())
	if stage == "done" and phase_time > (ROUND_PAUSE if round_i < ROUND_SIZES.size() - 1 else DONE_SECONDS):
		_end_round()


# ---------------------------------------------------------------- drawing moves

## Every finger that isn't on a card draws a move; a move ends when its finger lifts.
func _track_strokes() -> void:
	for i in touches:
		var t: Dictionary = touches[i]
		if t["ignored"]:
			strokes.erase(i)   # a cup or an elbow, not a move
			continue
		var p: Vector2 = t["pos"]
		if not strokes.has(i):
			strokes[i] = {"points": PackedVector2Array([p]), "weather": teaching}
			continue
		var pts: PackedVector2Array = strokes[i]["points"]
		if p.distance_to(pts[pts.size() - 1]) >= 6.0:
			pts.append(p)
			strokes[i]["points"] = pts
			robot.look_at_pos = p
	for i in strokes.keys():
		if not touches.has(i):
			var s: Dictionary = strokes[i]
			strokes.erase(i)
			_move_done(s["points"], s["weather"])


func _move_done(points: PackedVector2Array, w: String) -> void:
	if not MoveLearner.is_move(points):
		return   # a tap, not a move
	match stage:
		"teach":
			if memory.count(w) >= MAX_EACH:
				w = teaching
			memory.add(points, w)
			Team.star()   # team play: a star in the jar shared with other tables (scripts/team.gd)
			fading.append({"points": points, "to": example_pos(memory.examples.size() - 1), "at": time})
			robot.set_mood("happy", 0.5)
			_next_teach()
		_:
			var r := memory.recognise(points)
			if r["weather"] == "":
				pending = {"points": points, "at": time}
				fading.append({"points": points, "to": pending_pos(), "at": time})
				robot.set_mood("think", 1.0)
			else:
				fading.append({"points": points, "to": null, "at": time})
				match_i = r["index"]
				match_from = MoveLearner.centroid(points)
				match_at = time
				_make(r["weather"])


## Teach the next weather that still needs moves, or start playing.
func _next_teach() -> void:
	if memory.count(teaching) < each():
		return
	for w in weathers:
		if memory.count(w) < each():
			teaching = w
			return
	stage = "play"
	phase_time = 0.0
	robot.set_mood("dance", 1.2)


## A kid tapped weather w while the robot was puzzled by a move: it learns the move as w, then makes it.
func _teach_pending(w: String) -> void:
	memory.add(pending["points"], w)
	pending = {}
	match_i = memory.examples.size() - 1
	match_from = pending_pos()
	match_at = time
	_make(w)


func _make(w: String) -> void:
	effects.append({"weather": w, "at": time})
	match w:
		"rain":
			robot.set_mood("giggle", 0.8)
		"sun":
			robot.set_mood("happy", 1.0)
		_:
			robot.set_mood("dance", 1.4)
	if stage != "play":
		return
	spells += 1
	made[w] += 1
	Team.star()   # team play: a star in the jar shared with other tables (scripts/team.gd)
	if not part_in.is_empty():
		part_in[Players.seat_of(match_from)] = true   # the kid on that side made one
	var all_made := true
	for x in weathers:
		if made[x] == 0:
			all_made = false
	var parts := part_in.all(func(x): return x)
	var need: int = SPELLS_HARD if hard else SPELLS_TO_FINISH[round_i]
	var most: int = MAX_HARD if hard else MAX_SPELLS[round_i]
	if done_at < 0.0 and parts and ((spells >= need and all_made) or spells >= most):
		done_at = time + EFFECT_SECONDS[w]


# ---------------------------------------------------------------- pictures

## Weather w's suggested move this run.
func hint(w: String) -> PackedVector2Array:
	return hint_move(moves[w])


## A suggested move, about 1 wide: a swirl, a zigzag, an arch or a circle.
static func hint_move(kind: String) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 25:
		var t := i / 24.0
		match kind:
			"swirl":
				pts.append(Vector2.from_angle(t * TAU * 2.0) * (0.12 + 0.38 * t))
			"zigzag":
				pts.append(Vector2(t - 0.5, (absf(fposmod(t * 4.0, 2.0) - 1.0) - 0.5) * 0.5))
			"circle":
				pts.append(Vector2.from_angle(-PI / 2.0 + t * TAU * 0.95) * 0.45)
			_:
				pts.append(Vector2(cos(PI - PI * t), -sin(PI * t) + 0.5) * 0.5)
	return pts


## A weather picture about 2 * s wide.
func draw_weather(w: String, p: Vector2, s: float) -> void:
	var u := s / 30.0
	match w:
		"rain":
			# A soft cloud with a lighter top, and three round raindrops with pointed tops.
			for d in [Vector2(-12, 20), Vector2(1, 26), Vector2(14, 20)]:
				var drop: Vector2 = p + d * u
				cv.draw_circle(drop, 3.6 * u, Color("5d9fd6"))
				cv.draw_colored_polygon(PackedVector2Array([drop + Vector2(-3.4, 0) * u, drop + Vector2(0, -8) * u,
					drop + Vector2(3.4, 0) * u]), Color("5d9fd6"))
			var cloud := Color("c3d7e6")
			cv.draw_circle(p + Vector2(-12, 2) * u, 12 * u, cloud)
			cv.draw_circle(p + Vector2(2, -6) * u, 15 * u, cloud)
			cv.draw_circle(p + Vector2(15, 3) * u, 11 * u, cloud)
			cv.draw_rect(Rect2(p + Vector2(-12, 2) * u, Vector2(27, 12) * u), cloud)
			cv.draw_circle(p + Vector2(-2, -10) * u, 7 * u, Color("dde9f2"))
		"sun":
			# A round sun with soft, round-ended rays and a little shine.
			for k in 8:
				var a := k * TAU / 8.0
				var a0 := p + Vector2.from_angle(a) * 18 * u
				var a1 := p + Vector2.from_angle(a) * 25 * u
				cv.draw_line(a0, a1, Color("eeb050"), 4.5 * u)
				cv.draw_circle(a1, 2.25 * u, Color("eeb050"))
			cv.draw_circle(p, 13.5 * u, Robot.SUN)
			cv.draw_circle(p + Vector2(-4, -4) * u, 4 * u, Color("fbe7a6"))
		"snow":
			# A soft snowflake: six round-ended arms, each with a little V near its tip, and a round middle.
			var ice := Color("7cc4cf")
			for k in 6:
				var a := k * TAU / 6.0 - PI / 2.0
				var tip := p + Vector2.from_angle(a) * 24 * u
				cv.draw_line(p, tip, ice, 4.0 * u)
				cv.draw_circle(tip, 2.0 * u, ice)
				var mid := p + Vector2.from_angle(a) * 15 * u
				for side in [-1.0, 1.0]:
					var twig: Vector2 = mid + Vector2.from_angle(a + side * 0.75) * 7 * u
					cv.draw_line(mid, twig, ice, 3.0 * u)
					cv.draw_circle(twig, 1.5 * u, ice)
			cv.draw_circle(p, 6.0 * u, ice)
			cv.draw_circle(p, 3.0 * u, Color("e8f6f8"))
		_:
			# A rainbow with a little cloud at each end.
			for k in RAINBOW.size():
				cv.draw_arc(p + Vector2(0, 10) * u, (26 - k * 3.6) * u, PI, TAU, 24, RAINBOW[k], 3.8 * u)
			for side in [-1.0, 1.0]:
				var c: Vector2 = p + Vector2(side * 19.0, 12.0) * u
				cv.draw_circle(c + Vector2(-5, 0) * u, 6 * u, Color("fffaf2"))
				cv.draw_circle(c + Vector2(4, -2) * u, 7 * u, Color("fffaf2"))
				cv.draw_circle(c + Vector2(9, 1) * u, 5 * u, Color("fffaf2"))


## Points (about 1 wide, centred on 0) drawn as a move at p, `size` wide.
func _draw_move(pts: PackedVector2Array, p: Vector2, size: float, col: Color, width: float) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(p + q * size)
	if out.size() >= 2:
		cv.draw_polyline(out, col, width)
	for end in [out[0], out[out.size() - 1]]:
		cv.draw_circle(end, width / 2.0, col)


func _weather_colour(w: String) -> Color:
	match w:
		"rain":
			return Color("5d9fd6")
		"sun":
			return Color("eeb050")
		"snow":
			return Color("7cc4cf")
	return Color("a58bd6")


## The scenery also follows the parasol's colours (stage 6 picks them, world.gd).
func _scenery_key() -> Array:
	return super() + [parasol]


## The still scenery, drawn once per look (BeltLevel.scenery): the table, the parasol and the wooden rim.
func _paint_scenery() -> void:
	cv.draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	_draw_parasol()
	for i in 48:   # the wooden rim, as in the other levels
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)


## Speed: the level is drawn in three layers, all under the robot, in the same order as before. At the bottom, over
## the scenery, a live layer (_under) with the kids' hint mats or part lights, the weather and the glow round the
## weather being taught; then the robot's memory (the weather pictures, empty slots and remembered moves), which only
## changes on events, drawn once each time it changes (_memory, Baked); then the level's own drawing, every frame.
var _under: Node2D
var _memory: Baked
var _memory_was: Variant = null
const MEMORY_BOX := Rect2(CENTRE - Vector2(300, 300), Vector2(600, 600))   # the memory lies inside this (MEM_R + slots)


func _make_layers() -> void:
	_under = Node2D.new()
	_under.show_behind_parent = true   # behind the level's own drawing, just over the scenery
	_under.draw.connect(_draw_on.bind(_under, _draw_under))
	add_child(_under)
	_memory = Baked.new(func(ci: CanvasItem): _draw_on(ci, _draw_memory), MEMORY_BOX)
	_memory.show_behind_parent = true   # over the live layer (later in the tree), still under everything else
	add_child(_memory)


## Draws with `fn` on canvas `ci` (the helpers all draw on `cv`).
func _draw_on(ci: CanvasItem, fn: Callable) -> void:
	cv = ci
	fn.call()
	cv = self
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Everything the memory layer shows depends on: it is drawn again when this changes.
func _memory_key() -> Array:
	return [round_id, hard, weathers.duplicate(), angles, moves, teaching, stage == "teach", pending.is_empty(),
		memory.examples.size()]


func _process(delta: float) -> void:
	super(delta)
	_under.queue_redraw()
	var key := _memory_key()
	if key != _memory_was:
		if _memory_was != null:   # (the first drawing is already on its way: Baked draws when it starts)
			_memory.rebake()
		_memory_was = key


## The live layer under the memory: the kids' hint mats or part lights, the weather, and the slow glow round the
## weather being taught (or every weather, while a move waits to be taught).
func _draw_under() -> void:
	if players >= 2 and stage == "teach":
		for i in players:
			_draw_seat_hint(i)
	if players >= 2 and stage == "play":
		_draw_part_lights(part_in, SEAT_HINT_R)   # where the hint mats were
	for e in effects:
		_draw_effect(e["weather"], time - e["at"], e["at"], e)
	for w in weathers:
		if _glows(w):   # a slow, soft pulse (no flicker)
			cv.draw_circle(icon_pos(w), ICON_SIZE + 8.0 + 3.0 * sin(time * 3.0), Color(_weather_colour(w), 0.25))


func _glows(w: String) -> bool:
	return stage == "teach" and w == teaching or not pending.is_empty()


## What moves, every frame, over the memory: a move the robot didn't know, the match line, the moves being drawn, the
## ripples.
func _draw() -> void:
	# A move the robot didn't know: it waits in a bubble, with lines to the weathers to tap.
	if not pending.is_empty():
		var pp := pending_pos()
		for w in weathers:
			_dashed_line(pp, icon_pos(w), Color(INK, 0.35), 3.0)
		cv.draw_circle(pp, 40.0, Color("fffaf2"))
		_draw_move(MoveLearner.fit(pending["points"]), pp, 50.0, INK, 4.0)
		cv.draw_circle(pp + Vector2(30, -30), 15.0, Color("eeb050"))
		cv.draw_string(ThemeDB.fallback_font, pp + Vector2(16, -21), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 24, Color.WHITE)
	# Which remembered move the last move matched.
	var mk := (time - match_at) / MATCH_SECONDS
	if match_i >= 0 and match_i < memory.examples.size() and mk < 1.0:
		_dashed_line(match_from, example_pos(match_i), Color(Robot.SUN.darkened(0.15), 1.0 - mk), 5.0)
		cv.draw_arc(example_pos(match_i), MEM_SIZE + 6.0, 0, TAU, 32, Color(Robot.SUN, 1.0 - mk), 5.0)
	# Moves being drawn, and finished ones shrinking into memory.
	for i in strokes:
		var pts: PackedVector2Array = strokes[i]["points"]
		var col := _weather_colour(strokes[i]["weather"]) if stage == "teach" else INK
		if pts.size() >= 2:
			cv.draw_polyline(pts, Color(col, 0.85), 10.0)
		cv.draw_circle(pts[pts.size() - 1], 5.0, Color(col, 0.85))
	for f in fading:
		_draw_fading(f)
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## This level's own fruit-stall look (README section 3): the table is the stall's big round parasol, seen from
## above, in cream and soft lilac panels with faint ribs and a scalloped hem. Weather happens on top of it. Still.
## The parasol's colours: [its second panel colour, its ribs]. Stage 5 uses the first (cream and lilac); stage 6,
## the top stage, uses the last the first time, then a random other one each time (world.gd picks; scripts/looks.gd).
const PARASOLS := [[Color("eee7f4"), Color("ddd2e2")], [Color("fbe3d6"), Color("ecd0c0")],
	[Color("e2f0e4"), Color("cfe0d2")], [Color("dcecf6"), Color("c8dbe8")]]
var parasol := 0


func _draw_parasol() -> void:
	var n := 16
	var hem := 494.0
	var cols := [Color("f7efe3"), PARASOLS[parasol][0]]
	for k in n:
		var a0 := k * TAU / n
		var pts := PackedVector2Array([CENTRE])
		for j in 9:
			pts.append(CENTRE + Vector2.from_angle(a0 + TAU / n * j / 8.0) * hem)
		cv.draw_colored_polygon(pts, cols[k % 2])
	for k in n:   # each panel's hem curves out a little between the ribs (drawn after all panels, so none is cut)
		var mid := k * TAU / n + TAU / n / 2.0
		Items._ellipse(cv, CENTRE + Vector2.from_angle(mid) * (hem - 3.0), hem * sin(PI / n) * 0.9, 12.0, cols[k % 2],
			mid + PI / 2.0)
	for k in n:   # the ribs
		var a := k * TAU / n
		cv.draw_line(CENTRE + Vector2.from_angle(a) * 110.0, CENTRE + Vector2.from_angle(a) * hem, PARASOLS[parasol][1], 3.0)
	cv.draw_circle(CENTRE, 104.0, Color("f7efe3"))   # the top of the parasol, where the robot sits


## The robot's memory (on its own layer, drawn again only when _memory_key changes): the weather pictures, their
## empty slots with faint suggested moves, and the remembered moves.
func _draw_memory() -> void:
	for w in weathers:
		var p := icon_pos(w)
		var glow := _glows(w)
		cv.draw_circle(p + (p - CENTRE).normalized() * 6.0, ICON_SIZE, Color(0.3, 0.3, 0.4, 0.1))   # soft shadow
		cv.draw_circle(p, ICON_SIZE, Color("fffaf2"))
		cv.draw_arc(p, ICON_SIZE - 4.0, 0, TAU, 40, Color(_weather_colour(w), 0.7), 7.0)
		draw_weather(w, p, 36.0)
		# Empty slots still to teach, each with a faint suggested move.
		var n := memory.count(w)
		for rank in range(n, each()):
			var sp := slot_pos(w, rank, each())
			cv.draw_arc(sp, MEM_SIZE, 0, TAU, 32, Color(_weather_colour(w), 0.45 if glow else 0.25), 3.0)
			if stage == "teach" and w == teaching:
				_draw_move(hint(w), sp, 30.0, Color(_weather_colour(w), 0.45), 3.0)
	for i in memory.examples.size():
		var e: Dictionary = memory.examples[i]
		var p := example_pos(i)
		cv.draw_circle(p, MEM_SIZE, Color("fffaf2"))
		cv.draw_arc(p, MEM_SIZE, 0, TAU, 32, _weather_colour(e["weather"]), 3.0)
		_draw_move(e["look"], p, 30.0, INK, 3.0)


## Kid i's hint mat (2+ players, while teaching): the weather being taught, small, and its suggested move below it,
## upright for that kid. Faint and still: one picture a frame (Stamp).
func _draw_seat_hint(i: int) -> void:
	stamp("weather hint %s %s" % [teaching, moves[teaching]], Vector2.ONE * (SEAT_HINT_SIZE + 2.0),
		_paint_seat_hint.bind(teaching), seat_hint_pos(i), Players.facing(i))


func _paint_seat_hint(w: String) -> void:
	var col := _weather_colour(w)
	cv.draw_circle(Vector2.ZERO, SEAT_HINT_SIZE, Color("fffaf2", 0.6))
	cv.draw_arc(Vector2.ZERO, SEAT_HINT_SIZE - 3.0, 0, TAU, 40, Color(col, 0.35), 4.0)
	draw_weather(w, Vector2(0, -22), 13.0)
	_draw_move(hint(w), Vector2(0, 14), 44.0, Color(col, 0.5), 4.0)


func _draw_fading(f: Dictionary) -> void:
	var k := clampf((time - f["at"]) / 0.5, 0.0, 1.0)
	var pts: PackedVector2Array = f["points"]
	var c := MoveLearner.centroid(pts)
	var out := PackedVector2Array()
	if f["to"] == null:   # it just fades where it was drawn
		out = pts
	else:
		var fitted := MoveLearner.fit(pts)
		for i in pts.size():
			out.append(pts[i].lerp(f["to"] + fitted[i] * 30.0, k))
	if out.size() >= 2:
		cv.draw_polyline(out, Color(INK, 0.8 * (1.0 - k * 0.6)), lerpf(10.0, 3.0, k))
	if f["to"] == null:
		cv.draw_circle(c, 30.0 * (1.0 - k), Color(Robot.SUN, 0.4 * (1.0 - k)))


## Weather over the table, `age` seconds in. Everything fades in and out slowly; nothing flashes.
## `e` (the effect's own dictionary) keeps where its drops and flakes fall, worked out once (see _effect_spots).
func _draw_effect(w: String, age: float, seed_t: float, e := {}) -> void:
	var length: float = EFFECT_SECONDS[w]
	var env := minf(clampf(age / 0.5, 0.0, 1.0), clampf((length - age) / 0.8, 0.0, 1.0))
	match w:
		"rain":
			cv.draw_circle(CENTRE, TABLE_R - 20.0, Color(0.36, 0.62, 0.84, 0.08 * env))
			var spots := _effect_spots(e, w, seed_t)
			var at: PackedVector2Array = spots[0]
			var starts: PackedFloat32Array = spots[1]
			for i in 46:
				var k := (age - starts[i]) / 0.8
				if k < 0.0 or k > 1.0:
					continue
				# A ripple: one picture a frame (Stamp) per whole-pixel size, faded (a live ring costs ~6-12 us).
				var rr := roundi(5.0 + 20.0 * k)
				stamp("weather ripple %d" % rr, Vector2.ONE * (rr + 3.0), _paint_ripple.bind(rr), at[i], 0.0,
					Color(1, 1, 1, 1.0 - k))
		"sun":
			cv.draw_circle(CENTRE, TABLE_R - 20.0, Color(Robot.SUN, 0.16 * env))
			var rays := PackedVector2Array()   # all in one draw call (draw_multiline)
			for k in 12:
				var a := k * TAU / 12.0 + age * 0.3
				rays.append(CENTRE + Vector2.from_angle(a) * 96.0)
				rays.append(CENTRE + Vector2.from_angle(a) * (96.0 + 34.0 * env))
			cv.draw_multiline(rays, Color(Robot.SUN.darkened(0.05), env), 8.0)
		"snow":
			# A pale hush over the table, and soft flakes that drift slowly outwards, each fading in and out.
			cv.draw_circle(CENTRE, TABLE_R - 20.0, Color(1, 1, 1, 0.22 * env))
			var spots := _effect_spots(e, w, seed_t)
			var dirs: PackedVector2Array = spots[0]
			var starts: PackedFloat32Array = spots[1]
			var dist: PackedFloat32Array = spots[2]
			for i in 40:
				var k := (age - starts[i]) / 1.6
				if k < 0.0 or k > 1.0:
					continue
				var p := CENTRE + dirs[i] * (dist[i] + 40.0 * k)
				var a := sin(k * PI)   # in and out, slowly
				stamp("weather flake", Vector2(9, 9), _paint_flake, p, 0.0, Color(1, 1, 1, a))   # the same picture, faded
		_:
			for k in RAINBOW.size():
				cv.draw_arc(CENTRE, 470.0 - k * 15.0, 0, TAU, 128, Color(RAINBOW[k], 0.7 * env), 15.0)


## Where an effect's raindrops (their places and start times) or snowflakes (their directions, start times and
## distances) are: the same numbers the drawing used to work out every frame, now once per effect (kept in `e`).
func _effect_spots(e: Dictionary, w: String, seed_t: float) -> Array:
	if e.has("spots"):
		return e["spots"]
	var length: float = EFFECT_SECONDS[w]
	var n := 46 if w == "rain" else 40
	var a := PackedVector2Array()
	var starts := PackedFloat32Array()
	var dist := PackedFloat32Array()
	for i in n:
		var h := fposmod(sin(i * 12.9898 + seed_t * 78.233) * 43758.5453, 1.0)
		var h2 := fposmod(sin(i * 4.1414 + seed_t * 19.19) * 24634.6345, 1.0)
		if w == "rain":
			a.append(CENTRE + Vector2.from_angle(h * TAU) * (110.0 + sqrt(h2) * 380.0))
			starts.append(fposmod(i * 0.37, 1.0) * (length - 1.0))
		else:
			a.append(Vector2.from_angle(h * TAU))
			starts.append(fposmod(i * 0.41, 1.0) * (length - 1.6))
			dist.append(120.0 + sqrt(h2) * 330.0)
	e["spots"] = [a, starts, dist]
	return e["spots"]


func _paint_ripple(r: int) -> void:
	cv.draw_arc(Vector2.ZERO, r, 0, TAU, 20, Color(0.36, 0.62, 0.84, 0.55), 3.0)


func _paint_flake() -> void:
	cv.draw_circle(Vector2.ZERO, 7.0, Color(1, 1, 1, 0.9))
	cv.draw_arc(Vector2.ZERO, 7.0, 0, TAU, 16, Color(0.49, 0.77, 0.81, 0.6), 2.0)


## The dashes as one draw call (draw_multiline) instead of one per dash; same dashes as BeltLevel's.
func _dashed_line(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	var dist := a.distance_to(b)
	var dir := (b - a) / maxf(dist, 0.001)
	var d := fmod(time * 60.0, 24.0)
	var pts := PackedVector2Array()
	while d < dist:
		pts.append(a + dir * d)
		pts.append(a + dir * minf(d + 12.0, dist))
		d += 24.0
	if pts.size() >= 2:
		cv.draw_multiline(pts, col, width)

## The kids' part lights (Players.draw_part_lights, the same look), each one picture a frame (Stamp): drawn live,
## their smooth rims cost ~90 us a frame on the PC with 4 players.
func _draw_part_lights(lit: Array, r: float) -> void:
	if Players.count < 2:
		return
	for i in Players.count:
		var on: bool = i < lit.size() and lit[i]
		stamp("part light %s" % on, Vector2.ONE * (Players.LIGHT_R * 1.9 + 2.0), _paint_part_light.bind(on),
			Players.light_pos(i, r))


func _paint_part_light(on: bool) -> void:
	if on:
		cv.draw_circle(Vector2.ZERO, Players.LIGHT_R * 1.9, Color(Players.LIGHT_ON, 0.25))
	cv.draw_circle(Vector2.ZERO, Players.LIGHT_R, Players.LIGHT_ON if on else Players.LIGHT_OFF)
	cv.draw_arc(Vector2.ZERO, Players.LIGHT_R, 0.0, TAU, 32, Players.LIGHT_RIM, 3.0, true)
