extends BeltLevel
## World 2, level 5: "Magic moves" (training data: the robot knows the moves you showed it, and only those).
##
## Teach: three weather pictures sit round the robot: rain, sun and a rainbow. One at a time glows, with faint
##        suggested moves in its empty slots (a swirl, a zigzag, an arch). Kids draw any move they like anywhere on
##        the table, twice for each weather. Each drawing shrinks into the robot's memory next to its weather.
##        Tapping another weather teaches that one instead.
## Play:  kids draw a move, and the robot makes the weather of the remembered move it looks most like: rain (soft
##        ripples all over the table), sun (a warm glow) or a rainbow (a ring of colour round the table). Nothing
##        flashes. A line shows which remembered move it matched.
##        A move unlike any it remembers gets a "?": tap a weather to teach it, and from then on that move works.
## Done:  after 6 weathers, with each kind made at least once (or 10 in all).

const MoveLearner := preload("res://scripts/move_learner.gd")

const WEATHERS: Array[String] = ["rain", "sun", "rainbow"]
const ICON_ANGLES := {"rain": -PI / 2.0, "sun": PI / 6.0, "rainbow": 5.0 * PI / 6.0}
const ICON_R := 175.0        # the weather pictures, this far from the centre
const ICON_SIZE := 46.0
const MEM_R := 258.0         # the remembered moves, this far from the centre
const MEM_SIZE := 22.0
const EACH := 2              # moves to teach for each weather
const MAX_EACH := 6
const SPELLS_TO_FINISH := 6
const MAX_SPELLS := 10
const EFFECT_SECONDS := {"rain": 3.5, "sun": 3.5, "rainbow": 4.0}
const PENDING_SECONDS := 10.0
const MATCH_SECONDS := 1.4
const DONE_SECONDS := 10.0
const RAINBOW := [Color("e27d8c"), Color("f2a649"), Color("f7d46b"), Color("9ccb69"), Color("5d9fd6"), Color("a58bd6")]
const INK := Color("6b5a50")

## Voice line for later (same keys in every language).
const TEXT := {
	"en": {"knows": "The robot knows the moves you showed it."},
	"ms": {"knows": "Robot tahu gerakan yang kamu tunjukkan."},
	"zh": {"knows": "机器人认得你教给它的动作。"},
}

var robot: Robot
var memory := MoveLearner.new()
var stage := "teach"         # teach, play, done
var teaching := "rain"       # the weather being taught
var strokes := {}            # touch index -> {points: PackedVector2Array, weather}
var fading: Array = []       # finished moves shrinking away: {points, to (Vector2 or null), at}
var effects: Array = []      # weather happening now: {weather, at}
var spells := 0
var made := {}               # weather -> how many times it was made
var match_i := -1            # the remembered move the last move matched, shown for a moment
var match_from := Vector2.ZERO
var match_at := -99.0
var pending: Dictionary = {} # a move the robot didn't know: {points, at}
var done_at := -1.0          # when the level becomes done (after the last weather plays)


func _ready() -> void:
	super()
	robot = Robot.new()
	robot.position = CENTRE
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	restart()


func restart() -> void:
	round_id += 1
	stage = "teach"
	phase_time = 0.0
	memory.clear()
	teaching = "rain"
	strokes.clear()
	fading.clear()
	effects.clear()
	spells = 0
	made = {"rain": 0, "sun": 0, "rainbow": 0}
	match_i = -1
	pending = {}
	done_at = -1.0
	robot.celebrate = false
	robot.set_mood("idle", 0.0)


# ---------------------------------------------------------------- places

func icon_pos(w: String) -> Vector2:
	return CENTRE + Vector2.from_angle(ICON_ANGLES[w]) * ICON_R


func icon_at(p: Vector2) -> String:
	for w in WEATHERS:
		if p.distance_to(icon_pos(w)) <= ICON_SIZE + 14.0:
			return w
	return ""


## Where slot `rank` of `total` next to weather w's picture is.
func slot_pos(w: String, rank: int, total: int) -> Vector2:
	var gap := 0.2 if total <= 4 else 0.8 / (total - 1)
	return CENTRE + Vector2.from_angle(ICON_ANGLES[w] + (rank - (total - 1) / 2.0) * gap) * MEM_R


## Where remembered move i is drawn.
func example_pos(i: int) -> Vector2:
	var w: String = memory.examples[i]["weather"]
	var rank := 0
	for j in i:
		if memory.examples[j]["weather"] == w:
			rank += 1
	return slot_pos(w, rank, maxi(memory.count(w), EACH))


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
			_done()
		return true
	return false


func _has_progress() -> bool:
	return stage != "teach" or memory.examples.size() > 0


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
	if stage == "done" and phase_time > DONE_SECONDS:
		_done()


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
	if memory.count(teaching) < EACH:
		return
	for w in WEATHERS:
		if memory.count(w) < EACH:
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
	var all_made := true
	for x in WEATHERS:
		if made[x] == 0:
			all_made = false
	if done_at < 0.0 and ((spells >= SPELLS_TO_FINISH and all_made) or spells >= MAX_SPELLS):
		done_at = time + EFFECT_SECONDS[w]


# ---------------------------------------------------------------- pictures

## A suggested move for each weather, about 1 wide: a swirl, a zigzag, an arch.
static func hint(w: String) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 25:
		var t := i / 24.0
		match w:
			"rain":
				pts.append(Vector2.from_angle(t * TAU * 2.0) * (0.12 + 0.38 * t))
			"sun":
				pts.append(Vector2(t - 0.5, (absf(fposmod(t * 4.0, 2.0) - 1.0) - 0.5) * 0.5))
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
				draw_circle(drop, 3.6 * u, Color("5d9fd6"))
				draw_colored_polygon(PackedVector2Array([drop + Vector2(-3.4, 0) * u, drop + Vector2(0, -8) * u,
					drop + Vector2(3.4, 0) * u]), Color("5d9fd6"))
			var cloud := Color("c3d7e6")
			draw_circle(p + Vector2(-12, 2) * u, 12 * u, cloud)
			draw_circle(p + Vector2(2, -6) * u, 15 * u, cloud)
			draw_circle(p + Vector2(15, 3) * u, 11 * u, cloud)
			draw_rect(Rect2(p + Vector2(-12, 2) * u, Vector2(27, 12) * u), cloud)
			draw_circle(p + Vector2(-2, -10) * u, 7 * u, Color("dde9f2"))
		"sun":
			# A round sun with soft, round-ended rays and a little shine.
			for k in 8:
				var a := k * TAU / 8.0
				var a0 := p + Vector2.from_angle(a) * 18 * u
				var a1 := p + Vector2.from_angle(a) * 25 * u
				draw_line(a0, a1, Color("eeb050"), 4.5 * u)
				draw_circle(a1, 2.25 * u, Color("eeb050"))
			draw_circle(p, 13.5 * u, Robot.SUN)
			draw_circle(p + Vector2(-4, -4) * u, 4 * u, Color("fbe7a6"))
		_:
			# A rainbow with a little cloud at each end.
			for k in RAINBOW.size():
				draw_arc(p + Vector2(0, 10) * u, (26 - k * 3.6) * u, PI, TAU, 24, RAINBOW[k], 3.8 * u)
			for side in [-1.0, 1.0]:
				var c: Vector2 = p + Vector2(side * 19.0, 12.0) * u
				draw_circle(c + Vector2(-5, 0) * u, 6 * u, Color("fffaf2"))
				draw_circle(c + Vector2(4, -2) * u, 7 * u, Color("fffaf2"))
				draw_circle(c + Vector2(9, 1) * u, 5 * u, Color("fffaf2"))


## Points (about 1 wide, centred on 0) drawn as a move at p, `size` wide.
func _draw_move(pts: PackedVector2Array, p: Vector2, size: float, col: Color, width: float) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(p + q * size)
	if out.size() >= 2:
		draw_polyline(out, col, width)
	for end in [out[0], out[out.size() - 1]]:
		draw_circle(end, width / 2.0, col)


func _weather_colour(w: String) -> Color:
	match w:
		"rain":
			return Color("5d9fd6")
		"sun":
			return Color("eeb050")
	return Color("a58bd6")


func _draw() -> void:
	draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	_draw_parasol()
	for i in 48:   # the wooden rim, as in the other levels
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	for e in effects:
		_draw_effect(e["weather"], time - e["at"], e["at"])
	_draw_memory()
	# A move the robot didn't know: it waits in a bubble, with lines to the weathers to tap.
	if not pending.is_empty():
		var pp := pending_pos()
		for w in WEATHERS:
			_dashed_line(pp, icon_pos(w), Color(INK, 0.35), 3.0)
		draw_circle(pp, 40.0, Color("fffaf2"))
		_draw_move(MoveLearner.fit(pending["points"]), pp, 50.0, INK, 4.0)
		draw_circle(pp + Vector2(30, -30), 15.0, Color("eeb050"))
		draw_string(ThemeDB.fallback_font, pp + Vector2(16, -21), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 24, Color.WHITE)
	# Which remembered move the last move matched.
	var mk := (time - match_at) / MATCH_SECONDS
	if match_i >= 0 and match_i < memory.examples.size() and mk < 1.0:
		_dashed_line(match_from, example_pos(match_i), Color(Robot.SUN.darkened(0.15), 1.0 - mk), 5.0)
		draw_arc(example_pos(match_i), MEM_SIZE + 6.0, 0, TAU, 32, Color(Robot.SUN, 1.0 - mk), 5.0)
	# Moves being drawn, and finished ones shrinking into memory.
	for i in strokes:
		var pts: PackedVector2Array = strokes[i]["points"]
		var col := _weather_colour(strokes[i]["weather"]) if stage == "teach" else INK
		if pts.size() >= 2:
			draw_polyline(pts, Color(col, 0.85), 10.0)
		draw_circle(pts[pts.size() - 1], 5.0, Color(col, 0.85))
	for f in fading:
		_draw_fading(f)
	for r in ripples:
		var k: float = r[1] / 0.6
		draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## This level's own fruit-stall look (README section 3): the table is the stall's big round parasol, seen from
## above, in cream and soft lilac panels with faint ribs and a scalloped hem. Weather happens on top of it. Still.
func _draw_parasol() -> void:
	var n := 16
	var hem := 494.0
	var cols := [Color("f7efe3"), Color("eee7f4")]
	for k in n:
		var a0 := k * TAU / n
		var pts := PackedVector2Array([CENTRE])
		for j in 9:
			pts.append(CENTRE + Vector2.from_angle(a0 + TAU / n * j / 8.0) * hem)
		draw_colored_polygon(pts, cols[k % 2])
	for k in n:   # each panel's hem curves out a little between the ribs (drawn after all panels, so none is cut)
		var mid := k * TAU / n + TAU / n / 2.0
		Items._ellipse(self, CENTRE + Vector2.from_angle(mid) * (hem - 3.0), hem * sin(PI / n) * 0.9, 12.0, cols[k % 2],
			mid + PI / 2.0)
	for k in n:   # the ribs
		var a := k * TAU / n
		draw_line(CENTRE + Vector2.from_angle(a) * 110.0, CENTRE + Vector2.from_angle(a) * hem, Color("ddd2e2"), 3.0)
	draw_circle(CENTRE, 104.0, Color("f7efe3"))   # the top of the parasol, where the robot sits


func _draw_memory() -> void:
	for w in WEATHERS:
		var p := icon_pos(w)
		var glow := stage == "teach" and w == teaching or not pending.is_empty()
		if glow:   # a slow, soft pulse (no flicker)
			draw_circle(p, ICON_SIZE + 8.0 + 3.0 * sin(time * 3.0), Color(_weather_colour(w), 0.25))
		draw_circle(p + (p - CENTRE).normalized() * 6.0, ICON_SIZE, Color(0.3, 0.3, 0.4, 0.1))   # soft shadow
		draw_circle(p, ICON_SIZE, Color("fffaf2"))
		draw_arc(p, ICON_SIZE - 4.0, 0, TAU, 40, Color(_weather_colour(w), 0.7), 7.0)
		draw_weather(w, p, 36.0)
		# Empty slots still to teach, each with a faint suggested move.
		var n := memory.count(w)
		for rank in range(n, EACH):
			var sp := slot_pos(w, rank, EACH)
			draw_arc(sp, MEM_SIZE, 0, TAU, 32, Color(_weather_colour(w), 0.45 if glow else 0.25), 3.0)
			if stage == "teach" and w == teaching:
				_draw_move(hint(w), sp, 30.0, Color(_weather_colour(w), 0.45), 3.0)
	for i in memory.examples.size():
		var e: Dictionary = memory.examples[i]
		var p := example_pos(i)
		draw_circle(p, MEM_SIZE, Color("fffaf2"))
		draw_arc(p, MEM_SIZE, 0, TAU, 32, _weather_colour(e["weather"]), 3.0)
		_draw_move(e["look"], p, 30.0, INK, 3.0)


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
		draw_polyline(out, Color(INK, 0.8 * (1.0 - k * 0.6)), lerpf(10.0, 3.0, k))
	if f["to"] == null:
		draw_circle(c, 30.0 * (1.0 - k), Color(Robot.SUN, 0.4 * (1.0 - k)))


## Weather over the table, `age` seconds in. Everything fades in and out slowly; nothing flashes.
func _draw_effect(w: String, age: float, seed_t: float) -> void:
	var length: float = EFFECT_SECONDS[w]
	var env := minf(clampf(age / 0.5, 0.0, 1.0), clampf((length - age) / 0.8, 0.0, 1.0))
	match w:
		"rain":
			draw_circle(CENTRE, TABLE_R - 20.0, Color(0.36, 0.62, 0.84, 0.08 * env))
			for i in 46:
				var h := fposmod(sin(i * 12.9898 + seed_t * 78.233) * 43758.5453, 1.0)
				var h2 := fposmod(sin(i * 4.1414 + seed_t * 19.19) * 24634.6345, 1.0)
				var start := fposmod(i * 0.37, 1.0) * (length - 1.0)
				var k := (age - start) / 0.8
				if k < 0.0 or k > 1.0:
					continue
				var p := CENTRE + Vector2.from_angle(h * TAU) * (110.0 + sqrt(h2) * 380.0)
				draw_arc(p, 5.0 + 20.0 * k, 0, TAU, 20, Color(0.36, 0.62, 0.84, 0.55 * (1.0 - k)), 3.0)
		"sun":
			draw_circle(CENTRE, TABLE_R - 20.0, Color(Robot.SUN, 0.16 * env))
			for k in 12:
				var a := k * TAU / 12.0 + age * 0.3
				draw_line(CENTRE + Vector2.from_angle(a) * 96.0, CENTRE + Vector2.from_angle(a) * (96.0 + 34.0 * env),
					Color(Robot.SUN.darkened(0.05), env), 8.0)
		_:
			for k in RAINBOW.size():
				draw_arc(CENTRE, 470.0 - k * 15.0, 0, TAU, 128, Color(RAINBOW[k], 0.7 * env), 15.0)
