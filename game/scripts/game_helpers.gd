extends "res://scripts/play_level.gd"
## Game 9: "Tiny helpers" (neural networks, ages 9–12: many tiny helpers each vote).
## Theme: a little transport station. A vehicle pulls in under the robot, and five clue lamps light up for it:
## wheels, wings, sail, water, big. Wires run from the lamps down to tiny helpers, one for each home (road, sky,
## sea). Each helper adds up the votes on its wires: a thin green wire is one vote for, a thick one two, a red one
## one vote against. With one vote or more, the helper lights, and the vehicle drives to its home.
##
## Level 1: one helper (sky). Kids tap wires to set them (none, thin, thick, red, none, ...) so only the plane
##          lights it.
## Level 2: three helpers. Every vehicle must reach its home: road, sky or sea.
## Level 3: the robot sets the wires itself. When it gets a vehicle wrong (or doesn't know), kids drag the vehicle
##          to its right home, and the robot changes its wires a little (perceptron learning): you can watch the
##          wires change. It is done when it gets every vehicle right in a row.
##
## Every run the parade is a new random pick from the 12 vehicles (the user, 23 Dec 2026: "make each level randomize
## for their challenges and increase their difficulty by level"), harder each level:
##   level 1: 4 vehicles (2 that fly, 2 that don't, at least one of them big, so a "big" wire is caught out);
##   level 2: 6 vehicles from all three homes;
##   level 3: 8 vehicles from all three homes, so the robot must get 8 right in a row.
## Never three of the same home in a row. `fixed = true` plays the old hand-made PARADE (the checks use it).

const INPUTS: Array[String] = ["wheels", "wings", "sail", "water", "big"]
const HOMES: Array[String] = ["road", "sky", "sea"]
const TRUE_HOME := {"bus": "road", "bike": "road", "tractor": "road", "train": "road", "plane": "sky", "boat": "sea",
	"scooter": "road", "firetruck": "road", "van": "road", "helicopter": "sky", "hotair": "sky", "submarine": "sea"}
const PARADE_SIZE := {1: 4, 2: 6, 3: 8}
## The old hand-made parade, played when fixed is true.
const PARADE := {1: ["plane", "bus", "boat", "bike"], 2: ["bus", "plane", "boat", "bike", "tractor", "train"],
	3: ["bus", "plane", "boat", "bike", "tractor", "train"]}
const ROBOT_AT := Vector2(540, 165)
const STATION := Vector2(540, 330)
const LAMP_Y := 425.0
const HELPER_Y := 690.0
const HOME_Y := 865.0
const SHOW_SECONDS := 1.3
const DRIVE_SECONDS := 0.7
const KNOB_HIT := 24.0
const KNOB_GAP := 40.0
const W_MIN := -1
const W_MAX := 2

const TEXT := {
	"en": {"learned": "Many tiny helpers each vote, and together they decide."},
	"ms": {"learned": "Banyak pembantu kecil mengundi, dan bersama mereka membuat keputusan."},
	"zh": {"learned": "很多小帮手各自投票，一起做决定。"},
}

var fixed := false                  # true: the old hand-made PARADE instead of a random one
var parade: Array[String] = []      # this level's vehicles, in order
var homes: Array[String] = []       # the helpers in this level
var w := {}                         # home -> Array of INPUTS.size() votes
var vehicle: Card
var parade_i := 0
var step := ""                      # show, drive, done (for the current vehicle)
var step_time := 0.0
var right_in_row := 0
var answer := ""                    # the helper that lit ("" none, "?" more than one)
var changed := {}                   # "home:input" -> time it changed (a glow)


func level_count() -> int:
	return 3


func _ready() -> void:
	super()
	robot.position = ROBOT_AT
	robot.scale = Vector2.ONE * 0.75
	robot.look_at_pos = STATION


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	homes.assign(["sky"] if n == 1 else HOMES)
	w.clear()
	for h in homes:
		var v := []
		v.resize(INPUTS.size())
		v.fill(0)
		w[h] = v
	parade.assign(PARADE[n] if fixed else make_parade(n))
	parade_i = 0
	right_in_row = 0
	changed.clear()
	_next_vehicle()


## A random parade for level n (see the top of the file).
func make_parade(n: int) -> Array[String]:
	var by_home := {}
	for h in HOMES:
		var ks: Array[String] = []
		for k in TRUE_HOME:
			if TRUE_HOME[k] == h:
				ks.append(k)
		ks.shuffle()
		by_home[h] = ks
	var pick: Array[String] = []
	if n == 1:
		pick.append_array(by_home["sky"].slice(0, 2))
		var ground: Array[String] = []
		ground.append_array(by_home["road"])
		ground.append_array(by_home["sea"])
		ground.shuffle()
		pick.append_array(ground.slice(0, 2))
		if not pick.slice(2).any(func(k): return inputs_of(k)[4] == 1):   # one of them big
			for k in ground.slice(2):
				if inputs_of(k)[4] == 1:
					pick[3] = k
					break
	else:
		# at least one of each home, then fill from the rest
		var rest: Array[String] = []
		for h in HOMES:
			pick.append(by_home[h][0])
			rest.append_array(by_home[h].slice(1))
		rest.shuffle()
		pick.append_array(rest.slice(0, PARADE_SIZE[n] - pick.size()))
	for tries in 200:
		pick.shuffle()
		if not _three_in_a_row(pick):
			break
	return pick


func _three_in_a_row(ks: Array[String]) -> bool:
	for i in range(2, ks.size()):
		if TRUE_HOME[ks[i]] == TRUE_HOME[ks[i - 1]] and TRUE_HOME[ks[i]] == TRUE_HOME[ks[i - 2]]:
			return true
	return false


# ---------------------------------------------------------------- the helpers

func lamp_pos(i: int) -> Vector2:
	return Vector2(300 + i * 120, LAMP_Y)


func helper_pos(h: String) -> Vector2:
	var i := homes.find(h)
	return Vector2(540 + (i - (homes.size() - 1) / 2.0) * 260.0, HELPER_Y)


## Each wire has a knob in a row just above its helper: tap the knob to change the wire.
func knob_pos(h: String, i: int) -> Vector2:
	return helper_pos(h) + Vector2((i - (INPUTS.size() - 1) / 2.0) * KNOB_GAP, -92.0)


func home_pos(h: String) -> Vector2:
	return helper_pos(h) + Vector2(0, HOME_Y - HELPER_Y)


## The clue lamps for a vehicle: 1 when it clearly has the clue.
func inputs_of(kind: String) -> Array:
	var clues: Array = Things.KINDS[kind]["clues"]
	return clues.map(func(v): return 1 if v >= 0.5 else 0)


func votes(h: String, x: Array) -> int:
	var total := 0
	for i in INPUTS.size():
		total += int(w[h][i]) * int(x[i])
	return total


## Which helper lights for this vehicle: one name, "" if none, "?" if more than one.
func decide(kind: String) -> String:
	var x := inputs_of(kind)
	var lit: Array[String] = []
	for h in homes:
		if votes(h, x) >= 1:
			lit.append(h)
	if lit.size() == 1:
		return lit[0]
	return "" if lit.is_empty() else "?"


## Is this vehicle right? In level 1 there is only the sky helper: it should light for the plane and nothing else.
func is_right(kind: String, got: String) -> bool:
	var want: String = TRUE_HOME[kind]
	if level_no == 1:
		return got == ("sky" if want == "sky" else "")
	return got == want


## The robot learns from one example (level 3): every helper that was wrong moves its votes a step towards right.
func learn(kind: String, home: String) -> void:
	var x := inputs_of(kind)
	for h in homes:
		var want := 1 if h == home else 0
		var got := 1 if votes(h, x) >= 1 else 0
		if want == got:
			continue
		for i in INPUTS.size():
			if x[i] == 1:
				var old: int = w[h][i]
				w[h][i] = clampi(old + (want - got), W_MIN, W_MAX)
				if w[h][i] != old:
					changed["%s:%d" % [h, i]] = time


# ---------------------------------------------------------------- the parade

func _next_vehicle() -> void:
	if vehicle != null:
		vehicle.queue_free()
	var kind: String = parade[parade_i % parade.size()]
	parade_i += 1
	vehicle = _new_card(Items.make(kind), STATION + Vector2(0, -60))
	vehicle.target_pos = STATION
	vehicle.target_scale = 0.8
	vehicle.snap_rotation(0.0)
	vehicle.scale = Vector2.ONE * 0.1
	step = "show"
	step_time = 0.0
	answer = ""


func _play_step(delta: float) -> void:
	if vehicle == null:
		return
	if vehicle.state == "belt":
		vehicle.target_rot = 0.0
	step_time += delta
	var kind: String = vehicle.item["kind"]
	match step:
		"show":
			answer = decide(kind)
			if step_time > SHOW_SECONDS and not _any_held():
				if answer != "" and answer != "?":
					step = "drive"
					step_time = 0.0
					vehicle.target_pos = home_pos(answer)
					vehicle.target_scale = 0.6
				elif level_no < 3 or step_time > SHOW_SECONDS * 3.0:
					_judge(kind, answer)
		"drive":
			if step_time > DRIVE_SECONDS:
				_judge(kind, answer)
		"fix":
			if step_time > 1.5 and int(step_time) % 3 == 0 and vehicle.wobble <= 0.0:
				vehicle.wobble = 0.4   # a gentle nudge: "where should I go?"
		"done":
			if step_time > 0.7:
				_next_vehicle()


func _judge(kind: String, got: String) -> void:
	var ok := is_right(kind, got)
	if ok:
		right_in_row += 1
		Sfx.play("drop")
		robot.set_mood("happy", 0.5)
	else:
		right_in_row = 0
		robot.set_mood("think", 0.6)
		vehicle.wobble = 0.5
		if level_no == 3:
			step = "fix"        # wait for a kid to drag it to its right home
			step_time = 0.0
			return
	step = "done"
	step_time = 0.0
	if right_in_row >= parade.size():
		_level_won()


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if level_no == 3 and stage == "play" and step in ["show", "fix"] and vehicle != null:
		out.append(vehicle)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


## Level 3: a vehicle dragged to a home teaches the robot.
func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	var best := ""
	for h in homes:
		if c.target_pos.distance_to(home_pos(h)) <= 80.0:
			best = h
	if best == "":
		c.target_pos = STATION if step == "show" else home_pos(answer) if answer in homes else STATION
		return
	learn(c.item["kind"], best)
	right_in_row = 0
	c.target_pos = home_pos(best)
	c.target_scale = 0.6
	robot.set_mood("think", 0.8)
	step = "done"
	step_time = 0.0


## The robot sits at the top here, not in the middle.
func _tap(p: Vector2) -> bool:
	if p.distance_to(robot.position) <= Robot.BODY_R * robot.scale.x + 10:
		robot.set_mood("giggle", 0.6)
		if stage == "done" and phase_time > 2.0:
			_done()
		return true
	return _play_tap(p)


## Levels 1 and 2: tapping a wire's knob changes it: none, thin, thick, red (against), none, ...
func _play_tap(p: Vector2) -> bool:
	if level_no == 3 or stage != "play":
		return false
	var hit := _wire_at(p)
	if hit.is_empty():
		return false
	var h: String = hit[0]
	var i: int = hit[1]
	var order := [0, 1, 2, -1]
	w[h][i] = order[(order.find(w[h][i]) + 1) % order.size()]
	changed["%s:%d" % [h, i]] = time
	right_in_row = 0
	Sfx.play("poke", 1.1)
	return true


func _wire_at(p: Vector2) -> Array:
	var best := []
	var best_d := KNOB_HIT
	for h in homes:
		for i in INPUTS.size():
			var d := p.distance_to(knob_pos(h, i))
			if d < best_d:
				best_d = d
				best = [h, i]
	return best


func _play_progress() -> bool:
	return parade_i > 1


# ---------------------------------------------------------------- drawing
# Theme (as its bubble on the start map: three lamps wired to a helper that lights up, rim f5c242): a little
# transport station. A road runs round the edge with a yellow kerb, the vehicle pulls in on a platform under the
# robot, the clue lamps hang on a board, and wires run down to the tiny helpers, who wear yellow-banded caps.
# Each level is a different time of day (LOOKS), all built round the station's yellow; nothing new moves.

const ACCENT := Color("f5c242")
const LOOKS := [
	{"ground": Color("f8f2df"), "road": Color("d5d2cc"), "board": Color("e9d7b9"), "pad": Color("f1e7cf"),
		"decor": [["tree", ""], ["house", ""], ["daisy", ""], ["tree", ""], ["tulip", ""]]},
	{"ground": Color("eef2e3"), "road": Color("cfccc6"), "board": Color("dbe6ec"), "pad": Color("e7ecdc"),
		"decor": [["sunflower", ""], ["tree", ""], ["kite", ""], ["house", "9cc9e8"], ["tree", ""]]},
	{"ground": Color("e7e4f0"), "road": Color("c7c5d0"), "board": Color("ddd5ea"), "pad": Color("dedbea"),
		"decor": [["star", ""], ["tree", "6f9f8c"], ["moon", ""], ["house", "b39ddb"], ["star", ""]]},
]
const DECOR_R := 432.0
const DECOR_ANGLES := [150.0, 170.0, 190.0, 210.0, 230.0]   # down the left side; mirrored on the right
const HELPER_CAP := {"road": Color("c9a27e"), "sky": Color("9cc9e8"), "sea": Color("6fb7c4")}

var _decor := {}   # per level: the decor items, made once so their small random tints stay put


func _look() -> Dictionary:
	return LOOKS[clampi(level_no - 1, 0, LOOKS.size() - 1)]


func _decor_items() -> Array:
	if not _decor.has(level_no):
		var out := []
		for d in _look()["decor"]:
			out.append(Things.make(d[0], Color(d[1]) if d[1] != "" else Color(0, 0, 0, 0)))
		_decor[level_no] = out
	return _decor[level_no]


func _draw() -> void:
	var lk := _look()
	draw_table(lk["ground"])
	# The road round the edge: a kerb in the station's yellow, the road, and a dashed middle line.
	draw_arc(CENTRE, TABLE_R - 42.0, 0, TAU, 160, Color(0, 0, 0, 0.05), 50.0)
	draw_arc(CENTRE, TABLE_R - 42.0, 0, TAU, 160, lk["road"], 42.0)
	draw_arc(CENTRE, TABLE_R - 64.0, 0, TAU, 160, ACCENT.lerp(lk["ground"], 0.35), 5.0)
	for i in 36:
		var a := i * TAU / 36.0
		draw_arc(CENTRE, TABLE_R - 42.0, a, a + 0.06, 4, Color("fbf7ee"), 4.0)
	# Things by the roadside, on both sides of the station, upright for the nearest side.
	var items := _decor_items()
	for side in [1.0, -1.0]:
		for k in items.size():
			var deg: float = DECOR_ANGLES[k] if side > 0.0 else 180.0 - DECOR_ANGLES[k]
			var p: Vector2 = CENTRE + Vector2.from_angle(deg_to_rad(deg)) * DECOR_R
			draw_set_transform(p, facing(p), Vector2.ONE)
			Things.draw(self, items[(k + (2 if side < 0.0 else 0)) % items.size()], Vector2.ZERO, 33.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# A round pad under the robot, and the platform the vehicle pulls in on, with a dashed bay and yellow edge.
	draw_circle(ROBOT_AT + Vector2(0, 3), 70.0, Color(0, 0, 0, 0.04))
	draw_circle(ROBOT_AT, 68.0, lk["pad"])
	draw_circle(STATION + Vector2(0, 4), 60.0, Color(0, 0, 0, 0.07))
	draw_circle(STATION, 58.0, lk["road"].lightened(0.35))
	draw_arc(STATION, 55.0, 0, TAU, 48, ACCENT, 5.0)
	for k in 16:
		var a := k * TAU / 16.0
		draw_arc(STATION, 44.0, a, a + TAU / 32.0, 4, Color(lk["road"], 0.9), 3.0)
	var x: Array = inputs_of(vehicle.item["kind"]) if vehicle != null else [0, 0, 0, 0, 0]
	# Wires under everything else.
	for h in homes:
		for i in INPUTS.size():
			_draw_wire(h, i, x)
	# The lamp board: a rounded board with a yellow edge, the lamps hanging on it like bulbs.
	var board := PackedVector2Array([Vector2(246, LAMP_Y - 43), Vector2(834, LAMP_Y - 43), Vector2(834, LAMP_Y + 43),
		Vector2(246, LAMP_Y + 43)])   # slim, so the vehicle card at the station sits clear of it
	var board_shadow := PackedVector2Array()
	for q in board:
		board_shadow.append(q + Vector2(0, 5))
	Things._soft_poly(self, board_shadow, 22.0, Color(0, 0, 0, 0.07))
	Things._soft_poly(self, board, 22.0, ACCENT.lerp(lk["board"], 0.45))
	var inner := PackedVector2Array([Vector2(254, LAMP_Y - 36), Vector2(826, LAMP_Y - 36), Vector2(826, LAMP_Y + 36),
		Vector2(254, LAMP_Y + 36)])
	Things._soft_poly(self, inner, 18.0, lk["board"])
	for i in INPUTS.size():
		var p := lamp_pos(i)
		var on: bool = x[i] == 1 and step != ""
		draw_circle(p + Vector2(0, 3), 37.0, Color(0, 0, 0, 0.07))
		draw_circle(p, 37.0, Color("d9c6aa"))
		draw_circle(p, 33.0, Color("fffaf2"))
		if on:
			draw_circle(p, 33.0, Color(ACCENT, 0.8))
			draw_circle(p + Vector2(-13, -13), 6.0, Color(1, 1, 1, 0.7))
		_draw_clue(INPUTS[i], p)
	for h in homes:
		var hp := helper_pos(h)
		var lit := votes(h, x) >= 1
		_draw_home(h, home_pos(h))
		# A tiny helper: a round body with a cap banded in the station's yellow (the cap's colour is its home's).
		draw_circle(hp + Vector2(0, 4), 45.0, Color(0, 0, 0, 0.07))
		draw_circle(hp, 44.0, Color("fffaf2"))
		if lit:
			draw_circle(hp, 44.0, Color(ACCENT, 0.85))
		var cap: Color = HELPER_CAP.get(h, Color("c9b8a4"))
		draw_arc(hp, 40.0, PI * 1.18, PI * 1.82, 16, cap, 9.0)
		draw_arc(hp, 34.0, PI * 1.22, PI * 1.78, 16, ACCENT, 3.0)
		draw_circle(hp + Vector2(-11, -4), 5.0, Robot.SCREEN)   # a tiny helper's face
		draw_circle(hp + Vector2(11, -4), 5.0, Robot.SCREEN)
		if lit:
			draw_arc(hp + Vector2(0, 6), 10.0, 0.3, PI - 0.3, 10, Robot.SCREEN, 3.0)
			draw_circle(hp + Vector2(-16, -18), 5.0, Color(1, 1, 1, 0.6))
		else:
			draw_line(hp + Vector2(-8, 12), hp + Vector2(8, 12), Robot.SCREEN, 3.0)
	if vehicle != null and step == "done" and not is_right(vehicle.item["kind"], answer) and level_no < 3:
		draw_circle(vehicle.position + Vector2(40, -40), 15.0, Color("eeb050"))
		draw_string(ThemeDB.fallback_font, vehicle.position + Vector2(28, -31), "?", HORIZONTAL_ALIGNMENT_CENTER, 24, 24, Color.WHITE)
	draw_level_dots(86.0, ROBOT_AT)
	draw_ripples()


func _draw_wire(h: String, i: int, x: Array) -> void:
	var a := lamp_pos(i) + Vector2(0, 34)
	var k := knob_pos(h, i)
	var b := helper_pos(h) + (k - helper_pos(h)).normalized() * 42.0
	var v: int = w[h][i]
	var glow: float = clampf(1.0 - (time - changed.get("%s:%d" % [h, i], -9.0)) / 0.8, 0.0, 1.0)
	var ink := Color(0.42, 0.35, 0.31, 0.16)
	var width := 2.0
	match v:
		-1:
			ink = Color("e27d8c")
			width = 5.0
		1:
			ink = Color("6fa866")
			width = 4.0
		2:
			ink = Color("6fa866")
			width = 9.0
	if glow > 0.0:
		draw_circle(k, 26.0, Color(ACCENT, 0.6 * glow))
	if v != 0:   # a soft shadow under a set wire
		draw_line(a + Vector2(0, 3), k + Vector2(0, 3), Color(0, 0, 0, 0.06), width + 2.0)
		draw_line(k + Vector2(0, 3), b + Vector2(0, 3), Color(0, 0, 0, 0.06), width + 2.0)
	draw_line(a, k, ink, width)
	draw_line(k, b, ink, width)
	# A vote running down the wire when its lamp is on.
	if v != 0 and x[i] == 1 and step != "":
		var f := fposmod(time * 0.6, 1.0)
		draw_circle(a.lerp(k, f), 5.0, Color("fffaf2"))
	# The knob says the vote in marks too, not only colour: none, one dot, two dots, a minus.
	draw_circle(k + Vector2(0, 2.5), 16.0, Color(0, 0, 0, 0.07))
	draw_circle(k, 15.0, Color("fffaf2"))
	draw_arc(k, 15.0, 0, TAU, 24, Color("d9c6aa") if v == 0 else ink, 2.5)
	draw_arc(k, 10.0, PI * 1.1, PI * 1.45, 6, Color(1, 1, 1, 0.9), 2.5)
	match v:
		1:
			draw_circle(k, 4.5, ink)
		2:
			draw_circle(k + Vector2(-5, 0), 4.5, ink)
			draw_circle(k + Vector2(5, 0), 4.5, ink)
		-1:
			draw_line(k + Vector2(-7, 0), k + Vector2(7, 0), ink, 4.0)


func _draw_clue(c: String, p: Vector2) -> void:
	var ink := Color("6b5a50")
	match c:
		"wheels":
			for dx in [-12.0, 12.0]:
				draw_circle(p + Vector2(dx, 4), 9.0, ink)
				draw_circle(p + Vector2(dx, 4), 3.5, Color("d7d9de"))
		"wings":
			Things._soft_poly(self, PackedVector2Array([p + Vector2(-22, 6), p + Vector2(0, -10), p + Vector2(22, 6), p + Vector2(0, 0)]), 2.0, Color("8fbfe0"))
		"sail":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-2, -18), p + Vector2(-2, 12), p + Vector2(-18, 12)]), Color("fbf7ee").darkened(0.1))
			draw_colored_polygon(PackedVector2Array([p + Vector2(2, -18), p + Vector2(2, 12), p + Vector2(16, 12)]), Color("e27d8c"))
		"water":
			for k in 2:
				var y := -6.0 + k * 12.0
				draw_polyline(PackedVector2Array([p + Vector2(-18, y), p + Vector2(-9, y - 5), p + Vector2(0, y), p + Vector2(9, y - 5), p + Vector2(18, y)]), Color("6f8fc4"), 4.0)
		_:
			Things._soft_poly(self, PackedVector2Array([p + Vector2(-20, -16), p + Vector2(20, -16), p + Vector2(20, 16), p + Vector2(-20, 16)]), 5.0, Color("c9b8a4"))
			draw_rect(Rect2(p + Vector2(-8, -6), Vector2(16, 12)), Color("fffaf2"))


func _draw_home(h: String, p: Vector2) -> void:
	draw_circle(p + Vector2(0, 4), 59.0, Color(0, 0, 0, 0.07))
	match h:
		"road":
			draw_circle(p, 58.0, Color("b8b2ab"))
			draw_arc(p, 54.0, 0, TAU, 40, ACCENT.lerp(Color("b8b2ab"), 0.3), 4.0)
			draw_line(p + Vector2(-40, 0), p + Vector2(-16, 0), Color("fbf7ee"), 6.0)
			draw_line(p + Vector2(8, 0), p + Vector2(32, 0), Color("fbf7ee"), 6.0)
		"sky":
			draw_circle(p, 58.0, Color("cfe6f5"))
			draw_circle(p + Vector2(22, -24), 10.0, Color(ACCENT, 0.9))   # a little sun
			for d in [Vector2(-16, 4), Vector2(2, -6), Vector2(18, 5)]:
				draw_circle(p + d, 16.0, Color("fffaf2"))
		_:
			draw_circle(p, 58.0, Color("9ccfd8"))
			for k in 2:
				var y := -8.0 + k * 16.0
				draw_polyline(PackedVector2Array([p + Vector2(-34, y), p + Vector2(-17, y - 7), p + Vector2(0, y), p + Vector2(17, y - 7), p + Vector2(34, y)]), Color("fbf7ee"), 4.0)
	draw_arc(p, 46.0, PI * 1.1, PI * 1.4, 8, Color(1, 1, 1, 0.45), 4.0)
