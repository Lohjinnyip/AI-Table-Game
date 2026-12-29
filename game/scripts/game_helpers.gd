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
##   level 3: 8 vehicles from all three homes, so the robot must get 8 right in a row;
##   top stage (stage 4, again and again): 10 of the 12 vehicles, 10 right in a row.
## Never three of the same home in a row. `fixed = true` plays the old hand-made PARADE (the checks use it).
##
## 2 to 4 players (docs/PLAYERS-PLAN.md; the user, 24 Dec 2026: "same corner each" and team play "both"):
## - The middle is shared and tidy: the station (the vehicle) right in the middle, the robot just above it and the
##   helpers round it (road left, sky below, sea right), each helper sitting on its home's colour.
## - Every kid gets the same pad at their seat, upright for them, same size and same order. The five clues are dealt
##   round the kids (clue i to kid i % players): a kid's pad has a lamp for each of their clues (it lights when the
##   vehicle has that clue) and, under it, a knob for each helper. Each knob's wire runs from the pad into its helper,
##   so everyone wires part of every helper. No roadside things then.
## - Levels 1–2, everyone has a part: each kid has a light just in from their pad. When a kid thinks their wires are
##   right, they tap their light; changing one of their wires puts it out again. The vehicle only goes when every
##   light is on, so the level can't end until every kid has done their part. A vehicle that goes wrong puts every
##   light out (everyone checks again). In level 1 every kid but the "wings" kid starts with one wire set wrong, so
##   every kid has a job.
## - Level 3, pass to each other: the homes are dealt round the kids as gates on their pads (one each; two road gates
##   with 4 players, two gates for one kid with 2). When the robot gets a vehicle wrong, it parks by a kid (in turn)
##   who hasn't got the gate of its right home, so the kids always hand it over, through the middle, to the kid whose
##   pad has that gate (it stays put where it is let go).
## With 1 player nothing changes.
##
## Stays put (the user, 24 Dec 2026: small kids reach from their edge to about the middle, so things can be relayed
## across, "it will encourage team work"): in level 3 a vehicle let go on the open table, not on a home, stays
## there for anyone to pick up and carry on (nudged off the robot, the station, the homes and the house buttons).
## Let go by the station, or off the table, it goes back where it was.

const INPUTS: Array[String] = ["wheels", "wings", "sail", "water", "big"]
const HOMES: Array[String] = ["road", "sky", "sea"]
const TRUE_HOME := {"bus": "road", "bike": "road", "tractor": "road", "train": "road", "plane": "sky", "boat": "sea",
	"scooter": "road", "firetruck": "road", "van": "road", "helicopter": "sky", "hotair": "sky", "submarine": "sea"}
const PARADE_SIZE := {1: 4, 2: 6, 3: 8}
const PARADE_TOP := 10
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
const PAD_R := 435.0           # 2 to 4 players: the furthest each kid's pad sits from the middle
const PAD_EDGE := 500.0        # no corner of a pad further out than this
const PAD_HALF_Y := 54.0       # every pad is this tall (half), the same for every kid
const PAD_KNOB_R := 14.0
const PAD_KNOB_GAP := 38.0     # between a clue's knobs on a pad (one per helper)
const PAD_GATE_R := 28.0       # level 3: a home gate on a pad
const PAD_GATE_W := 68.0
const RING_R := 135.0          # 2 to 4 players: the robot and the helpers round the station in the middle
const RING_AT := {"robot": -PI / 2.0, "sea": 0.0, "sky": PI / 2.0, "road": PI}
const HOME_COL := {"road": Color("b8b2ab"), "sky": Color("cfe6f5"), "sea": Color("9ccfd8")}
const M_ROBOT_SCALE := 0.65
const M_HELPER_RING := 54.0    # the home colour round a helper in the middle
const LIGHT_GAP := 30.0        # a kid's light sits this far in from their pad
const PARK_AT := Vector2(100.0, -PAD_HALF_Y - 85.0)   # level 3: where a vehicle to fix parks, in its kid's pad frame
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
var wire_taps := 0          # knob taps this level
var seen_after_tap := false # a vehicle judged after the kids changed a wire (the guided round has taught it all)
var right_in_row := 0
var answer := ""                    # the helper that lit ("" none, "?" more than one)
var changed := {}                   # "home:input" -> time it changed (a glow)
var owners: Array[int] = []         # 2 to 4 players: the kid (seat) who wires each clue; empty with 1 player
var fixer := 0                      # 2 to 4 players, level 3: by whom the next vehicle to fix parks (in turn)
var parts_in: Array[bool] = []      # 2 to 4 players, levels 1–2: each kid's light (on: "my wires are set")
var gates: Array = []               # 2 to 4 players, level 3: [home, seat] for each home gate dealt round the kids
var _pad_r := PAD_R                 # 2 to 4 players: how far out every pad sits (the same for all, this level)


func level_count() -> int:
	return 3


func _ready() -> void:
	super()
	_place_robot()


func _place_robot() -> void:
	if robot == null:
		return
	robot.position = robot_at()
	robot.scale = Vector2.ONE * (M_ROBOT_SCALE if multi() else 0.75)
	robot.look_at_pos = station_pos()
	if talk != null:   # 1 player: the robot is at the top, so its words sit just below it, above the clue lamps
		talk.r = RobotTalk.R if multi() else TALK_R_ONE


## How far the robot's words sit from it with 1 player (RobotTalk.R would put them on the clue lamps).
const TALK_R_ONE := 150.0


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	homes.assign(["sky"] if n == 1 else HOMES)
	wire_taps = 0
	seen_after_tap = false
	w.clear()
	for h in homes:
		var v := []
		v.resize(INPUTS.size())
		v.fill(0)
		w[h] = v
	parade.assign(PARADE[n] if fixed else make_parade(n))
	owners.clear()
	parts_in.clear()
	gates.clear()
	if Players.count > 1:
		for i in INPUTS.size():
			owners.append(i % Players.count)
		for s in Players.count:
			parts_in.append(false)
		if n == 1:
			_preset_wrong()
		if n == 3:
			var hs: Array = HOMES.duplicate()
			hs.shuffle()
			if Players.count == 4:
				hs.append("road")   # the busiest home: a second gate, so every kid has one
			for j in hs.size():
				gates.append([hs[j], j % Players.count])
		_pad_r = _fit_pad_r()
	_place_robot()
	fixer = 0
	parade_i = 0
	right_in_row = 0
	changed.clear()
	_next_vehicle()


## 2 to 4 players, level 1: every kid but the one with "wings" starts with one of their sky wires set wrong (thin,
## on the clue most of this parade's ground vehicles have), so every kid has a job.
func _preset_wrong() -> void:
	var wings := INPUTS.find("wings")
	for s in Players.count:
		var mine := pad_inputs(s)
		if mine.is_empty() or mine.has(wings):
			continue
		var best: int = mine[0]
		var best_n := -1
		for i in mine:
			var c := 0
			for k in parade:
				if TRUE_HOME[k] != "sky" and inputs_of(k)[i] == 1:
					c += 1
			if c > best_n:
				best_n = c
				best = i
		w["sky"][best] = 1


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
		pick.append_array(rest.slice(0, (PARADE_TOP if top and n == 3 else PARADE_SIZE[n]) - pick.size()))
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
	if multi():
		return CENTRE + Vector2.from_angle(RING_AT[h]) * RING_R
	var i := homes.find(h)
	return Vector2(540 + (i - (homes.size() - 1) / 2.0) * 260.0, HELPER_Y)


func robot_at() -> Vector2:
	return CENTRE + Vector2.from_angle(RING_AT["robot"]) * RING_R if multi() else ROBOT_AT


func station_pos() -> Vector2:
	return CENTRE if multi() else STATION


## Each wire has a knob in a row just above its helper: tap the knob to change the wire.
func knob_pos(h: String, i: int) -> Vector2:
	return helper_pos(h) + Vector2((i - (INPUTS.size() - 1) / 2.0) * KNOB_GAP, -92.0)


## Where a vehicle drives for home h: below its helper (1 player), or onto the helper itself (2 to 4 players).
func home_pos(h: String) -> Vector2:
	if multi():
		return helper_pos(h)
	return helper_pos(h) + Vector2(0, HOME_Y - HELPER_Y)


# ---------------------------------------------------------------- 2 to 4 players: a pad for each kid

func multi() -> bool:
	return not owners.is_empty()


## The clues a kid (seat) wires.
func pad_inputs(seat: int) -> Array[int]:
	var out: Array[int] = []
	for i in owners.size():
		if owners[i] == seat:
			out.append(i)
	return out


## Every pad sits right at its kid's seat, all at the same distance (_pad_r), as far out as fits.
func pad_pos(seat: int) -> Vector2:
	return CENTRE + Vector2.from_angle(Players.seats[seat]) * _pad_r


## Upright for its kid.
func pad_rot(seat: int) -> float:
	return Players.facing(seat)


## A point on a pad, given in the pad's own frame (x to the kid's right, y towards the kid).
func pad_point(seat: int, local: Vector2) -> Vector2:
	return pad_pos(seat) + local.rotated(pad_rot(seat))


## How many clue columns a pad has room for: the most any kid has, so every pad is the same.
func pad_cols() -> int:
	return ceili(INPUTS.size() / float(maxi(1, Players.count)))


func _pad_col_w() -> float:
	return maxf(70.0, homes.size() * PAD_KNOB_GAP + 14.0)


## Level 3: how many home gates a pad has room for (the most any kid has).
func pad_gate_slots() -> int:
	if level_no != 3:
		return 0
	return ceili((HOMES.size() + (1 if Players.count == 4 else 0)) / float(maxi(1, Players.count)))


## The pad's size, half its width and height: the same for every kid.
func pad_half(_seat := 0) -> Vector2:
	return Vector2((pad_cols() * _pad_col_w() + pad_gate_slots() * PAD_GATE_W) / 2.0 + 10.0, PAD_HALF_Y)


func pad_mid_y() -> float:
	return 0.0


## The furthest out every pad fits: corners on the table, clear of the house buttons.
func _fit_pad_r() -> float:
	var r := PAD_R
	var half := pad_half()
	for k in 80:
		var ok := true
		for s in Players.count:
			var at := CENTRE + Vector2.from_angle(Players.seats[s]) * r
			for q in [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]:
				if (at + q.rotated(pad_rot(s))).distance_to(CENTRE) > PAD_EDGE:
					ok = false
			for a in HomeButton.SPOT_ANGLES:
				var l := (CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R - at).rotated(-pad_rot(s))
				var near := Vector2(clampf(l.x, -half.x, half.x), clampf(l.y, -half.y, half.y))
				if l.distance_to(near) < HomeButton.R + 10.0:
					ok = false
		if ok:
			break
		r -= 4.0
	return r


## A kid's clue columns sit in the left part of the pad, centred there (the gates, level 3, on the right).
func _pad_col_x(seat: int, i: int) -> float:
	var cols := pad_inputs(seat)
	var block := pad_cols() * _pad_col_w()
	var mid := -pad_half().x + 10.0 + block / 2.0
	return mid + (cols.find(i) - (cols.size() - 1) / 2.0) * _pad_col_w()


## The clue lamp on top of a pad column.
func pad_icon_pos(seat: int, i: int) -> Vector2:
	return pad_point(seat, Vector2(_pad_col_x(seat, i), -20.0))


## The knob for wire (h, i) on its kid's pad: under the clue, one knob per helper.
func pad_knob_pos(seat: int, h: String, i: int) -> Vector2:
	var k := homes.find(h) - (homes.size() - 1) / 2.0
	return pad_point(seat, Vector2(_pad_col_x(seat, i) + k * PAD_KNOB_GAP, 22.0))


## Level 3: the home gates on every pad: [home, where, seat].
func gate_spots() -> Array:
	var out := []
	var block := pad_cols() * _pad_col_w()
	for s in Players.count:
		var mine := gates.filter(func(g): return g[1] == s)
		var mid := -pad_half().x + 10.0 + block + pad_gate_slots() * PAD_GATE_W / 2.0
		for k in mine.size():
			out.append([mine[k][0], pad_point(s, Vector2(mid + (k - (mine.size() - 1) / 2.0) * PAD_GATE_W, 0.0)), s])
	return out


## Levels 1–2: a kid's light, just in from their pad.
func light_r() -> float:
	return _pad_r - PAD_HALF_Y - LIGHT_GAP


func light_pos(seat: int) -> Vector2:
	return Players.light_pos(seat, light_r())


## Level 3: by whom a vehicle to fix parks: the next kid in turn who hasn't got the gate of its right home, so it
## always has to be handed over (passing, the user's "both").
func _park_seat(kind: String) -> int:
	var want: String = TRUE_HOME[kind]
	for k in Players.count:
		var s := (fixer + k) % Players.count
		if not gates.any(func(g): return g[0] == want and g[1] == s):
			return s
	return fixer


## Level 3: where a vehicle to fix parks by kid `seat`.
func park_pos(seat: int) -> Vector2:
	return pad_point(seat, PARK_AT)


## Levels 1–2 with 2 to 4 players: is every kid's light on? (Always yes otherwise.)
func all_parts_in() -> bool:
	return not multi() or level_no == 3 or parts_in.all(func(on): return on)


## Where a kid taps to change wire (h, i): its knob at the helper (1 player), or on its kid's pad.
func wire_spot(h: String, i: int) -> Vector2:
	return pad_knob_pos(owners[i], h, i) if multi() else knob_pos(h, i)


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

## A card only redraws when what it shows changes, so a new card is redrawn for its first few frames, until its
## picture (a Stamp) is finished; otherwise it would stay drawn shape by shape as on its first frame.
func _new_card(item: Dictionary, at: Vector2) -> Card:
	var c := super(item, at)
	_redraw_soon(c)
	return c


func _redraw_soon(c: CanvasItem) -> void:
	for i in Stamp.READY_AFTER + 1:
		await get_tree().process_frame
		if not is_instance_valid(c):
			return
		c.queue_redraw()


func _next_vehicle() -> void:
	if vehicle != null:
		vehicle.queue_free()
	var kind: String = parade[parade_i % parade.size()]
	parade_i += 1
	vehicle = _new_card(Items.make(kind), station_pos() + Vector2(0, -60))
	vehicle.target_pos = station_pos()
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
		vehicle.target_rot = facing(vehicle.target_pos) if multi() else 0.0
	step_time += delta
	var kind: String = vehicle.item["kind"]
	match step:
		"show":
			answer = decide(kind)
			if step_time > SHOW_SECONDS and not _any_held() and all_parts_in():   # 2–4 players: every light on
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
	seen_after_tap = seen_after_tap or wire_taps > 0
	if ok:
		right_in_row += 1
		Sfx.play("drop")
		robot.set_mood("happy", 0.5)
		# A vehicle went the right way: the tutorial hand waits again. On level 1 only a flyer counts: a car or boat
		# goes right with no wires at all, which would keep the hand away from kids who haven't started.
		if level_no > 1 or TRUE_HOME[kind] == "sky":
			goal_reached()
	else:
		right_in_row = 0
		robot.set_mood("think", 0.6)
		vehicle.wobble = 0.5
		if multi() and level_no < 3:
			parts_in.fill(false)   # it went wrong: everyone checks their wires again
		if level_no == 3:
			step = "fix"        # wait for a kid to drag it to its right home
			step_time = 0.0
			if multi():
				fixer = _park_seat(kind)
				vehicle.target_pos = park_pos(fixer)   # it parks by a kid without its gate: someone else must take it
				vehicle.target_scale = 0.8
			return
	step = "done"
	step_time = 0.0
	if right_in_row >= parade.size():
		_level_won()


# ---------------------------------------------------------------- hooks

func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if level_no == 3 and stage == "play" and vehicle != null and (step in ["show", "fix"] if not multi() else step == "fix"):
		out.append(vehicle)   # with 2 to 4 players only a vehicle to fix (parked by a kid) is carried, to a gate
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


## Level 3: a vehicle dragged to a home teaches the robot.
func _drop(c: Card, _b: int) -> void:
	c.state = "belt"
	if multi():
		_drop_multi(c)
		return
	var best := ""
	for h in homes:
		if c.target_pos.distance_to(home_pos(h)) <= 80.0:
			best = h
	if best == "":
		var back := STATION if step == "show" else home_pos(answer) if answer in homes else STATION
		var p := c.target_pos
		if p.distance_to(STATION) <= 80.0 or p.distance_to(CENTRE) > TABLE_R - 30.0:
			c.target_pos = back
		else:
			c.target_pos = clear_spot(p)   # it stays put, for anyone to carry on
		return
	_send_home(c, best)


## 2 to 4 players, level 3: let go on a home gate (any kid's), the robot learns that home; anywhere else on the table
## it stays put for the next kid to carry on; off the table it goes back to where it parked.
func _drop_multi(c: Card) -> void:
	var best := []
	var best_d := PAD_GATE_R + 34.0
	for g in gate_spots():
		var d: float = c.target_pos.distance_to(g[1])
		if d <= best_d:
			best_d = d
			best = g
	if not best.is_empty():
		_send_home(c, best[0], best[1])
		return
	if c.target_pos.distance_to(CENTRE) > TABLE_R - 30.0:
		c.target_pos = park_pos(fixer)
		return
	c.target_pos = clear_spot(c.target_pos)


## The spots a vehicle resting on the table keeps off: [centre, how far].
func keep_off() -> Array:
	var half := Card.SIZE * 0.8 * 0.5
	if multi():
		var m := [[robot_at(), Robot.BODY_R * M_ROBOT_SCALE + half + 10.0], [station_pos(), 58.0 + half]]
		for h in homes:
			m.append([helper_pos(h), M_HELPER_RING + half])
		for g in gate_spots():
			m.append([g[1], PAD_GATE_R + half + 6.0])
		for a in HomeButton.SPOT_ANGLES:
			m.append([CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R + half + 6.0])
		return m
	var out := [[ROBOT_AT, Robot.BODY_R * robot.scale.x + half + 10.0], [STATION, 80.0 + half]]
	for h in homes:
		out.append([home_pos(h), 80.0 + half])
	for a in HomeButton.SPOT_ANGLES:
		out.append([CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R + half + 6.0])
	return out


## The nearest spot to p that is on the table and clear of keep_off(): p itself if it is clear, else the first clear
## spot on rings round it, 8 px further out each ring.
func clear_spot(p: Vector2) -> Vector2:
	var spots := keep_off()
	var edge := TABLE_R - Card.SIZE * 0.8 * 0.75
	var ok := func(q: Vector2) -> bool:
		if q.distance_to(CENTRE) > edge:
			return false
		for o in spots:
			if q.distance_to(o[0]) < o[1]:
				return false
		return true
	if ok.call(p):
		return p
	for ring in range(1, 80):
		var best := Vector2.INF
		for k in 32:
			var q := p + Vector2.from_angle(TAU * k / 32.0) * (8.0 * ring)
			if ok.call(q) and (best == Vector2.INF or q.distance_to(CENTRE) < best.distance_to(CENTRE)):
				best = q   # of the clear spots this far away, the one nearest the middle (easiest to reach)
		if best != Vector2.INF:
			return best
	return p


## Level 3: kids say vehicle c belongs at home h: the robot learns, and it goes there.
func _send_home(c: Card, h: String, at := Vector2.INF) -> void:
	learn(c.item["kind"], h)
	right_in_row = 0
	c.target_pos = home_pos(h) if at == Vector2.INF else at
	c.target_scale = 0.6
	robot.set_mood("think", 0.8)
	step = "done"
	step_time = 0.0
	goal_reached()
	if multi():
		fixer = (fixer + 1) % Players.count   # the next vehicle to fix parks by the next kid


## The robot sits at the top here, not in the middle.
func _tap(p: Vector2) -> bool:
	if p.distance_to(robot.position) <= Robot.BODY_R * robot.scale.x + 10:
		robot.set_mood("giggle", 0.6)
		if stage == "done" and phase_time > 2.0:
			_after_last()
		return true
	return _play_tap(p)


## Levels 1 and 2: tapping a wire's knob changes it: none, thin, thick, red (against), none, ...
func _play_tap(p: Vector2) -> bool:
	if multi() and stage == "play":
		return _pad_tap(p)
	if level_no == 3 or stage != "play":
		return false
	var hit := _wire_at(p)
	if hit.is_empty():
		return false
	_cycle_wire(hit[0], hit[1])
	return true


## 2 to 4 players: a tap on a pad. Levels 1–2: a knob changes its wire, a kid's light says their part is in.
## Level 3: nothing to tap (the vehicle is carried to a gate).
func _pad_tap(p: Vector2) -> bool:
	if level_no == 3:
		return false
	for s in Players.count:
		if p.distance_to(light_pos(s)) <= Players.LIGHT_R + 14.0:
			if not parts_in[s]:
				parts_in[s] = true
				Sfx.play("pop", 1.2)
				goal_reached()
			return true
	for s in Players.count:
		for i in pad_inputs(s):
			for h in homes:
				if p.distance_to(pad_knob_pos(s, h, i)) <= PAD_KNOB_R + 1.0:
					_cycle_wire(h, i)
					return true
	return false


func _cycle_wire(h: String, i: int) -> void:
	var order := [0, 1, 2, -1]
	w[h][i] = order[(order.find(w[h][i]) + 1) % order.size()]
	wire_taps += 1
	changed["%s:%d" % [h, i]] = time
	right_in_row = 0
	if multi():
		parts_in[owners[i]] = false   # their wires changed: their light goes out until they tap it again
	Sfx.play("poke", 1.1)


## The guided round (BeltLevel.GUIDE_QUIET) shows how a knob is tapped, and the vehicles show what the wire does;
## which wires make the helper light up for flyers only the kids work out, with a hint after 10 s. Team play: each
## kid's wire and light are shown until the first vehicle has gone by.
func _guide_taught() -> bool:
	return seen_after_tap if multi() else wire_taps > 0


## The tutorial hand (level 1): a thin wire from "wings" to the sky helper, and no other wire, lights it for exactly
## the vehicles that fly. It shows the next knob to tap towards that (a wire set wrong is tapped round to none).
func _tutorial_move() -> Dictionary:
	if stage != "play" or level_no != 1 or not w.has("sky") or _any_held():
		return {}
	var want := [0, 1, 0, 0, 0]
	if not multi() and wire_taps == 0:   # the guided round: how a knob is tapped, not which (a knob that isn't wings)
		return {"at": wire_spot("sky", want.find(0))}
	for i in INPUTS.size():
		if w["sky"][i] != want[i]:
			return {"at": wire_spot("sky", i)}
	if multi():
		for s in Players.count:   # then every kid's light
			if not parts_in[s]:
				return {"at": light_pos(s)}
	return {}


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


## What the robot learned, for its thought bubble (docs/ROBOT-TALK.md): levels 1 to 3, the five clue lamps wired to
## this level's helpers as they are now (thick or thin green, red, or none: set by the kids, or in level 3 by the
## robot); the top stage, every helper lit up. Small copies of the game's own lamp and helper pictures (made now, at
## the win, if they aren't yet: the bubble draws every frame) and a few lines.
func _talk_thought() -> Callable:
	var hs: Array = homes.duplicate()
	var ws := []   # each helper's votes
	for h in hs:
		ws.append((w[h] as Array).duplicate())
	var lit := top
	var lamps := []
	var helpers := []
	for i in INPUTS.size():
		lamps.append(["helpers lamp %d %s" % [i, false], Vector2(38, 41), _paint_lamp.bind(i, false)])
	for h in hs:
		helpers.append(["helpers mhelper %s %s %.3f" % [h, lit, 0.0], Vector2(60, 60), _paint_helper_multi.bind(h, lit, 0.0)])
	early_pics(lamps + helpers)
	return func(ci: CanvasItem, at: Vector2, r: float):
		var n := helpers.size()
		if lit:   # the top stage: every helper lit up, round the middle, each in a soft glow
			for j in n:
				var p := at + Vector2.from_angle(-PI / 2.0 + j * TAU / n) * r * 0.5
				ci.draw_circle(p, r * 0.46, Color(ACCENT, 0.3))
				_thought_stamp(ci, helpers[j], p, r * 0.008)
			return
		var lamp_at := func(i: int) -> Vector2: return at + Vector2((i - 2) * r * 0.45, -r * 0.5)
		var helper_s := r * (0.0077 if n == 1 else 0.0061)   # (a helper is 108 across at full size)
		var helper_at := func(j: int) -> Vector2: return at + Vector2((j - (n - 1) / 2.0) * r * 0.78, r * 0.52)
		var lines := {}   # vote -> points: one draw call each
		for j in n:
			for i in INPUTS.size():
				var v: int = ws[j][i]
				if v == 0 and n > 1:
					continue   # (with three helpers only the wires that vote, or it is a tangle)
				var a: Vector2 = lamp_at.call(i) + Vector2(0, r * 0.21)
				var b: Vector2 = helper_at.call(j)
				b += (a - b).normalized() * 54.0 * helper_s
				if not lines.has(v):
					lines[v] = PackedVector2Array()
				lines[v].append_array([a, b])
		for v in [0, -1, 1, 2]:
			if lines.has(v):
				ci.draw_multiline(lines[v], _wire_ink(v) if v != 0 else Color(0.42, 0.35, 0.31, 0.25),
					{0: 1.5, -1: 3.0, 1: 2.0, 2: 4.5}[v])
		for i in lamps.size():
			_thought_stamp(ci, lamps[i], lamp_at.call(i), r * 0.0058)
		for j in n:
			_thought_stamp(ci, helpers[j], helper_at.call(j), helper_s)


## One of the game's pictures ([key, half, painter], as for early_pics) drawn small in the robot's thought bubble.
func _thought_stamp(ci: CanvasItem, pic: Array, at: Vector2, size: float) -> void:
	Stamp.draw(ci, pic[0], pic[1], _stamp_paint.bind(pic[2]), at, 0.0, Color.WHITE, Vector2.ONE * size)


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
	# The top stage: autumn (orange trees, maple leaves, a pumpkin).
	{"ground": Color("f6ead8"), "road": Color("d2cdc6"), "board": Color("f0dcc6"), "pad": Color("f4e6d2"),
		"decor": [["tree", "e9a04e"], ["mapleleaf", ""], ["house", "df7a55"], ["pumpkin", ""], ["tree", "df7a55"]]},
]
const DECOR_R := 432.0
const DECOR_ANGLES := [150.0, 170.0, 190.0, 210.0, 230.0]   # down the left side; mirrored on the right
const HELPER_CAP := {"road": Color("c9a27e"), "sky": Color("9cc9e8"), "sea": Color("6fb7c4")}

var _decor := {}   # per level: the decor items, made once so their small random tints stay put


func _look() -> Dictionary:
	return LOOKS[look_index(LOOKS.size())]


func _decor_items() -> Array:
	var key := look_index(LOOKS.size())
	if not _decor.has(key):
		var out := []
		for d in _look()["decor"]:
			out.append(Things.make(d[0], Color(d[1]) if d[1] != "" else Color(0, 0, 0, 0)))
		_decor[key] = out
	return _decor[key]


## The still scenery, drawn once per look (BeltLevel.scenery): the ground, the road round the edge, the things by
## the roadside, the robot's pad and the station's platform, and (1 player) the homes the vehicles drive to.
func _paint_scenery() -> void:
	var lk := _look()
	draw_table(lk["ground"])
	# The road round the edge: a kerb in the station's yellow, the road, and a dashed middle line.
	cv.draw_arc(CENTRE, TABLE_R - 42.0, 0, TAU, 160, Color(0, 0, 0, 0.05), 50.0)
	cv.draw_arc(CENTRE, TABLE_R - 42.0, 0, TAU, 160, lk["road"], 42.0)
	cv.draw_arc(CENTRE, TABLE_R - 64.0, 0, TAU, 160, ACCENT.lerp(lk["ground"], 0.35), 5.0)
	for i in 36:
		var a := i * TAU / 36.0
		cv.draw_arc(CENTRE, TABLE_R - 42.0, a, a + 0.06, 4, Color("fbf7ee"), 4.0)
	# Things by the roadside, on both sides of the station, upright for the nearest side (1 player only).
	var items := _decor_items() if not multi() else []
	for side in [1.0, -1.0]:
		for k in items.size():
			var deg: float = DECOR_ANGLES[k] if side > 0.0 else 180.0 - DECOR_ANGLES[k]
			var p: Vector2 = CENTRE + Vector2.from_angle(deg_to_rad(deg)) * DECOR_R
			if multi() and range(Players.count).any(func(s): return p.distance_to(pad_pos(s)) < pad_half(s).x + 40.0):
				continue   # a kid's pad stands here
			cv.draw_set_transform(p, facing(p), Vector2.ONE)
			Things.draw(cv, items[(k + (2 if side < 0.0 else 0)) % items.size()], Vector2.ZERO, 33.0)
			cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# A round pad under the robot, and the platform the vehicle pulls in on, with a dashed bay and yellow edge.
	var rp := robot_at()
	var rr := 68.0 * (M_ROBOT_SCALE / 0.75 if multi() else 1.0)
	cv.draw_circle(rp + Vector2(0, 3), rr + 2.0, Color(0, 0, 0, 0.04))
	cv.draw_circle(rp, rr, lk["pad"])
	var st := station_pos()
	cv.draw_circle(st + Vector2(0, 4), 60.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(st, 58.0, lk["road"].lightened(0.35))
	cv.draw_arc(st, 55.0, 0, TAU, 48, ACCENT, 5.0)
	for k in 16:
		var a := k * TAU / 16.0
		cv.draw_arc(st, 44.0, a, a + TAU / 32.0, 4, Color(lk["road"], 0.9), 3.0)
	# 1 player: the homes below the helpers (clear of the wires, the lamp board and the helpers, drawn live above).
	if not multi():
		for h in homes:
			_draw_home(h, home_pos(h))
	# 2 to 4 players: each kid's pad board, and in level 3 its home gates. The wires and knobs are drawn live
	# (_draw_wires): they change when a kid taps a knob or the robot learns, and drawing the whole scenery again for
	# that was a stutter on the table.
	if multi():
		_paint_pads()


## The scenery also follows the helpers and the kids' pads (all set at a level start).
func _scenery_key() -> Array:
	return super() + [homes.duplicate(), owners.duplicate(), _pad_r, gates.duplicate(true), level_no]


## The wires whose knob still glows from a change ("home:input").
func _glowing() -> Array:
	var out := []
	for k in changed:
		if time - changed[k] < 0.8:
			out.append(k)
	out.sort()
	return out


## What is drawn every frame over the scenery: the wires, the votes running down them and their knobs, the lamp
## board and lamps (over the wires' ends), the helpers lighting up, the kids' pads' lamps and lights, a "?" by a
## vehicle that went wrong, dots and ripples. The wires are a few lines each colour; the rest are stamps.
var _early_queued := false
var _early_parade: Array = []   # the parade whose vehicle pictures were queued


func _draw() -> void:
	if not _early_queued:
		# Every lamp lit and unlit and the "what?" mark, made as the level opens: a lamp lighting for the first time
		# was made during play, a missed frame on the table (29 Dec 2026).
		_early_queued = true
		var pics := [["helpers what", Vector2(16, 16), _paint_what]]
		for i in INPUTS.size():
			for on in [false, true]:
				pics.append(["helpers lamp %d %s" % [i, on], Vector2(38, 41), _paint_lamp.bind(i, on)])
		early_pics(pics)
	if parade != _early_parade:
		# Every vehicle kind in the parade, made as it is set: each new kind was made when it drove in, during play.
		_early_parade = parade.duplicate()
		var cards := []
		var seen := {}
		for k in parade:
			if not seen.has(k):
				seen[k] = true
				var c := Card.new()
				c.item = Items.plain(k)   # (no random numbers: the game's next deals stay the same)
				cards.append(c)
		early_cards(cards)
	make_early_pics()
	var lk := _look()
	var rp := robot_at()
	var x: Array = inputs_of(vehicle.item["kind"]) if vehicle != null else [0, 0, 0, 0, 0]
	# Wires under everything else.
	_draw_wires(x)
	if multi():
		_draw_middle_multi(x)
		_level_dots(78.0, rp)
		draw_ripples()
		return
	# The lamp board: a rounded board with a yellow edge, the lamps hanging on it like bulbs (one picture each).
	stamp("helpers board %s" % lk["board"].to_html(), Vector2(298, 70), _paint_board.bind(lk["board"]), Vector2(540, LAMP_Y))
	for i in INPUTS.size():
		var on: bool = x[i] == 1 and step != ""
		stamp("helpers lamp %d %s" % [i, on], Vector2(38, 41), _paint_lamp.bind(i, on), lamp_pos(i))
	for h in homes:
		var lit := votes(h, x) >= 1
		stamp("helpers helper %s %s" % [h, lit], Vector2(46, 50), _paint_helper.bind(h, lit), helper_pos(h))
	if vehicle != null and step == "done" and not is_right(vehicle.item["kind"], answer) and level_no < 3:
		stamp("helpers what", Vector2(16, 16), _paint_what, vehicle.position + Vector2(40, -40))
	_level_dots(86.0, ROBOT_AT)
	draw_ripples()


## The level dots as one picture (they change only between levels).
func _level_dots(radius: float, at: Vector2) -> void:
	var n := level_count() + (1 if has_top() else 0)
	stamp("helpers dots %d %d %s %s %.0f" % [n, stage_no(), stage in ["level_done", "done"], top, radius],
		Vector2(radius * 0.35 + 14.0, radius + 14.0), draw_level_dots.bind(radius, Vector2.ZERO), at)


## The lamp board (1 player), centred on (0, 0) (drawn once, as a stamp; its soft corners reach about 62 px up and
## down, 67 with the shadow). Slim, so the vehicle card at the station sits clear of it.
func _paint_board(board_col: Color) -> void:
	var board := PackedVector2Array([Vector2(-294, -43), Vector2(294, -43), Vector2(294, 43), Vector2(-294, 43)])
	var board_shadow := PackedVector2Array()
	for q in board:
		board_shadow.append(q + Vector2(0, 5))
	Things._soft_poly(cv, board_shadow, 22.0, Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, board, 22.0, ACCENT.lerp(board_col, 0.45))
	var inner := PackedVector2Array([Vector2(-286, -36), Vector2(286, -36), Vector2(286, 36), Vector2(-286, 36)])
	Things._soft_poly(cv, inner, 18.0, board_col)


## Clue lamp i on the board (1 player), centred on (0, 0) (a stamp, lit or not).
func _paint_lamp(i: int, on: bool) -> void:
	cv.draw_circle(Vector2(0, 3), 37.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, 37.0, Color("d9c6aa"))
	cv.draw_circle(Vector2.ZERO, 33.0, Color("fffaf2"))
	if on:
		cv.draw_circle(Vector2.ZERO, 33.0, Color(ACCENT, 0.8))
		cv.draw_circle(Vector2(-13, -13), 6.0, Color(1, 1, 1, 0.7))
	_draw_clue(INPUTS[i], Vector2.ZERO)


## A tiny helper (1 player): a round body with a cap banded in the station's yellow (the cap's colour is its home's).
## Centred on (0, 0) (a stamp, lit or not).
func _paint_helper(h: String, lit: bool) -> void:
	cv.draw_circle(Vector2(0, 4), 45.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, 44.0, Color("fffaf2"))
	if lit:
		cv.draw_circle(Vector2.ZERO, 44.0, Color(ACCENT, 0.85))
	var cap: Color = HELPER_CAP.get(h, Color("c9b8a4"))
	cv.draw_arc(Vector2.ZERO, 40.0, PI * 1.18, PI * 1.82, 16, cap, 9.0)
	cv.draw_arc(Vector2.ZERO, 34.0, PI * 1.22, PI * 1.78, 16, ACCENT, 3.0)
	cv.draw_circle(Vector2(-11, -4), 5.0, Robot.SCREEN)   # a tiny helper's face
	cv.draw_circle(Vector2(11, -4), 5.0, Robot.SCREEN)
	if lit:
		cv.draw_arc(Vector2(0, 6), 10.0, 0.3, PI - 0.3, 10, Robot.SCREEN, 3.0)
		cv.draw_circle(Vector2(-16, -18), 5.0, Color(1, 1, 1, 0.6))
	else:
		cv.draw_line(Vector2(-8, 12), Vector2(8, 12), Robot.SCREEN, 3.0)


## A "?" in an amber circle, by a vehicle that went wrong; centred on (0, 0) (a stamp).
func _paint_what() -> void:
	cv.draw_circle(Vector2.ZERO, 15.0, Color("eeb050"))
	cv.draw_string(ThemeDB.fallback_font, Vector2(-12, 9), "?", HORIZONTAL_ALIGNMENT_CENTER, 24, 24, Color.WHITE)


## 2 to 4 players: the helpers on their homes' colours round the station, the kids' pads' lamps and lights, and a "?"
## by a vehicle that went wrong.
func _draw_middle_multi(x: Array) -> void:
	for h in homes:
		var hp := helper_pos(h)
		var lit := votes(h, x) >= 1
		var rot := facing(hp) if hp.distance_to(CENTRE) > 1.0 else 0.0
		stamp("helpers mhelper %s %s %.3f" % [h, lit, rot], Vector2(60, 60), _paint_helper_multi.bind(h, lit, rot), hp, rot)
	_draw_pads(x)
	if level_no < 3:
		for s in Players.count:   # each kid's light; a lit light gets a small tick: "my part is in"
			stamp("helpers light %s" % parts_in[s], Vector2.ONE * (Players.LIGHT_R * 1.9 + 2.0), _paint_light.bind(parts_in[s]),
				light_pos(s), Players.facing(s))
	if vehicle != null and step == "done" and not is_right(vehicle.item["kind"], answer) and level_no < 3:
		stamp("helpers what", Vector2(16, 16), _paint_what, vehicle.position + Vector2(40, -40))


## A helper in the middle (2 to 4 players) on its home's colour, upright for the nearest side: centred on (0, 0) in
## its own turn `rot` (a stamp; the ring's shadow still falls straight down the table).
func _paint_helper_multi(h: String, lit: bool, rot: float) -> void:
	cv.draw_circle(Vector2(0, 4).rotated(-rot), M_HELPER_RING + 1.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(Vector2.ZERO, M_HELPER_RING, HOME_COL.get(h, Color("c9b8a4")))
	cv.draw_circle(Vector2.ZERO, 42.0, Color("fffaf2"))
	if lit:
		cv.draw_circle(Vector2.ZERO, 42.0, Color(ACCENT, 0.85))
	var cap: Color = HELPER_CAP.get(h, Color("c9b8a4"))
	cv.draw_arc(Vector2.ZERO, 38.0, PI * 1.18, PI * 1.82, 16, cap, 9.0)
	cv.draw_arc(Vector2.ZERO, 32.0, PI * 1.22, PI * 1.78, 16, ACCENT, 3.0)
	cv.draw_circle(Vector2(-10, -4), 5.0, Robot.SCREEN)
	cv.draw_circle(Vector2(10, -4), 5.0, Robot.SCREEN)
	if lit:
		cv.draw_arc(Vector2(0, 6), 10.0, 0.3, PI - 0.3, 10, Robot.SCREEN, 3.0)
	else:
		cv.draw_line(Vector2(-8, 12), Vector2(8, 12), Robot.SCREEN, 3.0)


## A kid's light (as Players.draw_part_lights draws it), with a tick when it is on; centred on (0, 0), upright for
## its kid (a stamp).
func _paint_light(on: bool) -> void:
	if on:
		cv.draw_circle(Vector2.ZERO, Players.LIGHT_R * 1.9, Color(Players.LIGHT_ON, 0.25))
	cv.draw_circle(Vector2.ZERO, Players.LIGHT_R, Players.LIGHT_ON if on else Players.LIGHT_OFF)
	cv.draw_arc(Vector2.ZERO, Players.LIGHT_R, 0.0, TAU, 32, Players.LIGHT_RIM, 3.0, true)
	if on:
		cv.draw_polyline(PackedVector2Array([Vector2(-6, 0), Vector2(-1, 5), Vector2(7, -5)]), Robot.SCREEN, 3.0)


## Speed: the wires and their knobs are drawn live, not in the scenery: they change when a kid taps a knob (or the
## robot learns), and drawing the whole scenery again for that was a stutter on the table. Their lines and the knobs'
## stamps are worked out again only when the wires (or, with 1 player, which of them glow) change; every frame they
## are then one draw_multiline per colour and width, and a stamp per knob.
var _wires_sig := 0
var _wire_lines := []    # [[points, colour, width], ...] in drawing order
var _knob_stamps := []   # [[key, half, painter, at, rot], ...]


## The wires, under everything else: the lines, then (1 player) a wire whose knob glows from a change (glow first),
## the votes running down the wires, then the knobs on top (2 to 4 players: a knob's glow under it).
func _draw_wires(x: Array) -> void:
	var glowing := [] if multi() else _glowing()
	var sig := hash([w, glowing, homes, owners, _pad_r, level_no, Players.seats])
	if sig != _wires_sig or _knob_stamps.is_empty():
		_wires_sig = sig
		_build_wires(glowing)
	for l: Array in _wire_lines:
		cv.draw_multiline(l[0], l[1], l[2])
	for key: String in glowing:   # 1 player
		var hi := key.split(":")
		var k := knob_pos(hi[0], int(hi[1]))
		cv.draw_circle(k, 26.0, Color(ACCENT, 0.6 * _glow(key)))
		_wire(hi[0], int(hi[1]))
	if step != "":
		var f := fposmod(time * 0.6, 1.0)
		for h in homes:
			for i in INPUTS.size():
				if w[h][i] == 0 or x[i] != 1:
					continue
				if not multi():   # a vote running down the wire from its lamp to its knob
					cv.draw_circle((lamp_pos(i) + Vector2(0, 34)).lerp(knob_pos(h, i), f), 5.0, Color("fffaf2"))
					continue
				var k := pad_knob_pos(owners[i], h, i)
				var at := k.lerp(helper_pos(h) + (k - helper_pos(h)).normalized() * 44.0, f)
				# The pads are in the scenery, under this: a vote shows once it has left its pad (it ran under it before).
				var lp := (at - pad_pos(owners[i])).rotated(-pad_rot(owners[i])).abs()
				if lp.x > pad_half().x + 5.0 or lp.y > PAD_HALF_Y + 5.0:
					cv.draw_circle(at, 5.0, Color("fffaf2"))
	if multi():
		for key: String in changed:
			var g := _glow(key)
			if g > 0.0:
				var hi := key.split(":")
				cv.draw_circle(wire_spot(hi[0], int(hi[1])), PAD_KNOB_R + 8.0, Color(ACCENT, 0.6 * g))
	for d: Array in _knob_stamps:
		Stamp.draw(cv, d[0], d[1], d[2], d[3], d[4])


## How strongly the knob of wire "home:input" still glows from a change (0 to 1).
func _glow(key: String) -> float:
	return clampf(1.0 - (time - changed.get(key, -9.0)) / 0.8, 0.0, 1.0)


## Works out the wires' lines, grouped by colour and width (unset wires, then the set wires' shadows, then the set
## wires, so each group is one draw call), and every knob's stamp. With 1 player a glowing wire is left out of the
## lines (drawn live over its glow); with 2 to 4 players a wire starts where it leaves its pad's board, which sits
## over it in the scenery.
func _build_wires(glowing: Array) -> void:
	var groups := {}   # order -> [points, colour, width]
	_knob_stamps.clear()
	for h in homes:
		var cap: Color = HELPER_CAP.get(h, Color("c9b8a4"))
		for i in INPUTS.size():
			var v: int = w[h][i]
			var ink := _wire_ink(v)
			var k := wire_spot(h, i)
			var b := helper_pos(h) + (k - helper_pos(h)).normalized() * (44.0 if multi() else 42.0)
			if multi():
				var s: int = owners[i]
				_knob_stamps.append(_knob_entry(k, v, ink, PAD_KNOB_R, cap, pad_rot(s), cap if homes.size() > 1 else Color(0, 0, 0, 0)))
			else:
				_knob_stamps.append(_knob_entry(k, v, ink, 15.0, Color("d9c6aa")))
				if "%s:%d" % [h, i] in glowing:
					continue
			var width := _wire_width(v)
			var line := PackedVector2Array()
			var shadow := PackedVector2Array()
			var down := Vector2(0, 3)
			if multi():
				line.append_array([_off_pad(owners[i], k, b), b])
				shadow.append_array([_off_pad(owners[i], k + down, b + down), b + down])
			else:
				var a := lamp_pos(i) + Vector2(0, 34)
				line.append_array([a, k, k, b])
				shadow.append_array([a + down, k + down, k + down, b + down])
			_add_lines(groups, (0 if v == 0 else 20 + v) * 100 + int(width), line, ink, width)
			if v != 0:   # a soft shadow under a set wire
				_add_lines(groups, 1000 + int(width), shadow, Color(0, 0, 0, 0.06), width + 2.0)
	_wire_lines.clear()
	var order := groups.keys()
	order.sort()
	for o in order:
		_wire_lines.append(groups[o])


func _add_lines(groups: Dictionary, order: int, pts: PackedVector2Array, col: Color, width: float) -> void:
	if not groups.has(order):
		groups[order] = [PackedVector2Array(), col, width]
	groups[order][0].append_array(pts)


## 2 to 4 players: where a wire from a point on kid `seat`'s pad (a) to a point off it (b) leaves the pad's board.
func _off_pad(seat: int, a: Vector2, b: Vector2) -> Vector2:
	var lo := 0.0
	var hi := 1.0
	for n in 16:
		var m := (lo + hi) / 2.0
		if _on_board(seat, a.lerp(b, m)):
			lo = m
		else:
			hi = m
	return a.lerp(b, hi)


## Whether p is on kid `seat`'s pad board, the shape Things._soft_poly paints: the corners pulled 18 px in towards
## the middle, then grown 18 px all round.
func _on_board(seat: int, p: Vector2) -> bool:
	var half := pad_half()
	var inner := half - half.normalized() * 18.0
	var q := (p - pad_pos(seat)).rotated(-pad_rot(seat)).abs() - inner
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() <= 18.0


## Wire (h, i) with 1 player, drawn live over its knob's glow: from its lamp down to its knob and on into its helper
## (its knob is a stamp, drawn over it).
func _wire(h: String, i: int) -> void:
	var a := lamp_pos(i) + Vector2(0, 34)
	var k := knob_pos(h, i)
	var b := helper_pos(h) + (k - helper_pos(h)).normalized() * 42.0
	var v: int = w[h][i]
	var ink := _wire_ink(v)
	var width := _wire_width(v)
	if v != 0:   # a soft shadow under a set wire
		cv.draw_line(a + Vector2(0, 3), k + Vector2(0, 3), Color(0, 0, 0, 0.06), width + 2.0)
		cv.draw_line(k + Vector2(0, 3), b + Vector2(0, 3), Color(0, 0, 0, 0.06), width + 2.0)
	cv.draw_line(a, k, ink, width)
	cv.draw_line(k, b, ink, width)


## A wire's width: thin unset, a thin green one vote, a thick green two (a little thinner on the pads' wires), red
## one against.
func _wire_width(v: int) -> float:
	match v:
		-1:
			return 5.0
		1:
			return 4.0
		2:
			return 8.0 if multi() else 9.0
	return 2.0


## A knob says the vote in marks too, not only colour: none, one dot, two dots, a minus. `edge`: its rim when unset.
func _draw_knob(k: Vector2, v: int, ink: Color, r: float, edge: Color, shadow := true) -> void:
	var s := r / 15.0
	if shadow:
		cv.draw_circle(k + Vector2(0, 2.5) * s, r + 1.0, Color(0, 0, 0, 0.07))
	cv.draw_circle(k, r, Color("fffaf2"))
	cv.draw_arc(k, r, 0, TAU, 24, edge if v == 0 else ink, 2.5)
	cv.draw_arc(k, 10.0 * s, PI * 1.1, PI * 1.45, 6, Color(1, 1, 1, 0.9), 2.5)
	match v:
		1:
			cv.draw_circle(k, 4.5 * s, ink)
		2:
			cv.draw_circle(k + Vector2(-5, 0) * s, 4.5 * s, ink)
			cv.draw_circle(k + Vector2(5, 0) * s, 4.5 * s, ink)
		-1:
			cv.draw_line(k + Vector2(-7, 0) * s, k + Vector2(7, 0) * s, ink, 4.0 * s)


## A knob as a stamp for _draw_wires' list: [key, half, painter, at, rot], turned by `rot`. `dot`: the small dot under
## it in its helper's colour (pads with more than one helper).
func _knob_entry(k: Vector2, v: int, ink: Color, r: float, edge: Color, rot := 0.0, dot := Color(0, 0, 0, 0)) -> Array:
	return ["helpers knob %d %s %.0f %s %s" % [v, ink.to_html(), r, edge.to_html(), dot.to_html()],
		Vector2(r + 2.0, r + 10.0), _stamp_paint.bind(_paint_knob.bind(v, ink, r, edge, dot)), k, rot]


func _paint_knob(v: int, ink: Color, r: float, edge: Color, dot: Color) -> void:
	_draw_knob(Vector2.ZERO, v, ink, r, edge)
	if dot.a > 0.0:
		cv.draw_circle(Vector2(0, r + 6.0), 3.0, dot)


func _wire_ink(v: int) -> Color:
	match v:
		-1:
			return Color("e27d8c")
		1, 2:
			return Color("6fa866")
	return Color(0.42, 0.35, 0.31, 0.16)


## 2 to 4 players: each kid's pad, upright for them, all the same: a column for each of their clues, its lamp on top
## and a knob for each helper underneath (the knob's rim and a dot in the helper's cap colour). In level 3 the knobs
## show the robot's own wires, and the pad's home gates sit on the right. The boards and gates are drawn into the
## scenery (they change only at a level start); the knobs (_draw_wires) and the lamps (_draw_pads) are drawn live.
func _paint_pads() -> void:
	var lk := _look()
	var half := pad_half()
	for s in Players.count:
		var corners := PackedVector2Array()
		var shadow := PackedVector2Array()
		for q in [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]:
			corners.append(pad_point(s, q))
			shadow.append(pad_point(s, q) + Vector2(0, 5))
		Things._soft_poly(cv, shadow, 18.0, Color(0, 0, 0, 0.07))
		Things._soft_poly(cv, corners, 18.0, ACCENT.lerp(lk["board"], 0.45))
		var inner := PackedVector2Array()
		for q in [Vector2(-half.x + 7, -half.y + 7), Vector2(half.x - 7, -half.y + 7), Vector2(half.x - 7, half.y - 7), Vector2(-half.x + 7, half.y - 7)]:
			inner.append(pad_point(s, q))
		Things._soft_poly(cv, inner, 13.0, lk["board"])
	for g in gate_spots():
		cv.draw_set_transform(g[1], pad_rot(g[2]), Vector2.ONE * (PAD_GATE_R / 58.0))
		_draw_home(g[0], Vector2.ZERO)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## 2 to 4 players, live on the pads: each clue's lamp (a stamp, lit or not; the knobs and their glows are drawn with
## the wires, _draw_wires).
func _draw_pads(x: Array) -> void:
	for s in Players.count:
		var rot := pad_rot(s)
		for i in pad_inputs(s):
			var on: bool = x[i] == 1 and step != ""
			Stamp.draw(cv, "helpers padlamp %d %s" % [i, on], Vector2(34, 34), _stamp_paint.bind(_paint_pad_lamp.bind(i, on)),
				pad_icon_pos(s, i), rot, Color.WHITE, Vector2.ONE * 0.55)


## A clue lamp on a pad, centred on (0, 0) at full size (a stamp, drawn at 0.55).
func _paint_pad_lamp(i: int, on: bool) -> void:
	cv.draw_circle(Vector2.ZERO, 33.0, Color("d9c6aa"))
	cv.draw_circle(Vector2.ZERO, 29.0, Color("fffaf2"))
	if on:
		cv.draw_circle(Vector2.ZERO, 29.0, Color(ACCENT, 0.8))
	_draw_clue(INPUTS[i], Vector2.ZERO)


func _draw_clue(c: String, p: Vector2) -> void:
	var ink := Color("6b5a50")
	match c:
		"wheels":
			for dx in [-12.0, 12.0]:
				cv.draw_circle(p + Vector2(dx, 4), 9.0, ink)
				cv.draw_circle(p + Vector2(dx, 4), 3.5, Color("d7d9de"))
		"wings":
			Things._soft_poly(cv, PackedVector2Array([p + Vector2(-22, 6), p + Vector2(0, -10), p + Vector2(22, 6), p + Vector2(0, 0)]), 2.0, Color("8fbfe0"))
		"sail":
			cv.draw_colored_polygon(PackedVector2Array([p + Vector2(-2, -18), p + Vector2(-2, 12), p + Vector2(-18, 12)]), Color("fbf7ee").darkened(0.1))
			cv.draw_colored_polygon(PackedVector2Array([p + Vector2(2, -18), p + Vector2(2, 12), p + Vector2(16, 12)]), Color("e27d8c"))
		"water":
			for k in 2:
				var y := -6.0 + k * 12.0
				cv.draw_polyline(PackedVector2Array([p + Vector2(-18, y), p + Vector2(-9, y - 5), p + Vector2(0, y), p + Vector2(9, y - 5), p + Vector2(18, y)]), Color("6f8fc4"), 4.0)
		_:
			Things._soft_poly(cv, PackedVector2Array([p + Vector2(-20, -16), p + Vector2(20, -16), p + Vector2(20, 16), p + Vector2(-20, 16)]), 5.0, Color("c9b8a4"))
			cv.draw_rect(Rect2(p + Vector2(-8, -6), Vector2(16, 12)), Color("fffaf2"))


func _draw_home(h: String, p: Vector2) -> void:
	cv.draw_circle(p + Vector2(0, 4), 59.0, Color(0, 0, 0, 0.07))
	match h:
		"road":
			cv.draw_circle(p, 58.0, Color("b8b2ab"))
			cv.draw_arc(p, 54.0, 0, TAU, 40, ACCENT.lerp(Color("b8b2ab"), 0.3), 4.0)
			cv.draw_line(p + Vector2(-40, 0), p + Vector2(-16, 0), Color("fbf7ee"), 6.0)
			cv.draw_line(p + Vector2(8, 0), p + Vector2(32, 0), Color("fbf7ee"), 6.0)
		"sky":
			cv.draw_circle(p, 58.0, Color("cfe6f5"))
			cv.draw_circle(p + Vector2(22, -24), 10.0, Color(ACCENT, 0.9))   # a little sun
			for d in [Vector2(-16, 4), Vector2(2, -6), Vector2(18, 5)]:
				cv.draw_circle(p + d, 16.0, Color("fffaf2"))
		_:
			cv.draw_circle(p, 58.0, Color("9ccfd8"))
			for k in 2:
				var y := -8.0 + k * 16.0
				cv.draw_polyline(PackedVector2Array([p + Vector2(-34, y), p + Vector2(-17, y - 7), p + Vector2(0, y), p + Vector2(17, y - 7), p + Vector2(34, y)]), Color("fbf7ee"), 4.0)
	cv.draw_arc(p, 46.0, PI * 1.1, PI * 1.4, 8, Color(1, 1, 1, 0.45), 4.0)
